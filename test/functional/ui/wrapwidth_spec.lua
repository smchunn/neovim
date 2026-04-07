local t = require('test.testutil')
local n = require('test.functional.testnvim')()
local Screen = require('test.functional.ui.screen')

local clear, command, insert = n.clear, n.command, n.insert
local api = n.api
local eq = t.eq

describe("'wrapwidth'", function()
  local screen

  before_each(function()
    clear()
    screen = Screen.new(30, 6)
    command('set laststatus=0 noruler noshowcmd wrap')
  end)

  it('caps wrapping width in a wide window and falls back in a narrow one', function()
    command('set wrapwidth=20')
    insert(('a'):rep(31))

    screen:expect([[
      aaaaaaaaaaaaaaaaaaaa          |
      aaaaaaaaaa^a                   |
      {1:~                             }|*3
                                    |
    ]])

    eq(2, api.nvim_win_text_height(0, { start_row = 0, end_row = 0 }).all)

    screen:try_resize(15, 6)

    screen:expect([[
      aaaaaaaaaaaaaaa|
      aaaaaaaaaaaaaaa|
      ^a              |
      {1:~              }|*2
                     |
    ]])

    eq(3, api.nvim_win_text_height(0, { start_row = 0, end_row = 0 }).all)
  end)

  it('counts only text columns for wrapping', function()
    command('set number numberwidth=4 wrapwidth=20')
    api.nvim_buf_set_lines(0, 0, -1, true, { ('a'):rep(21) })

    eq(2, api.nvim_win_text_height(0, { start_row = 0, end_row = 0 }).all)

    command('set wrapwidth=0')
    eq(1, api.nvim_win_text_height(0, { start_row = 0, end_row = 0 }).all)
  end)

  it('applies screen-line motions with wrapwidth', function()
    command('set wrapwidth=20')
    insert(('a'):rep(31))

    command('normal! 0gj')
    eq({ 1, 20 }, api.nvim_win_get_cursor(0))

    command('normal! g$')
    eq({ 1, 30 }, api.nvim_win_get_cursor(0))

    command('normal! g0')
    eq({ 1, 20 }, api.nvim_win_get_cursor(0))
  end)
end)
