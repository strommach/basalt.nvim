local M = {}

function M.load()
  vim.cmd.highlight('clear')
  if vim.fn.exists('syntax_on') == 1 then
    vim.cmd.syntax('reset')
  end
  vim.o.termguicolors = true
  vim.o.background = 'dark'
  vim.g.colors_name = 'basalt'

  local p = require('basalt.theme.palette')
  local groups = require('basalt.theme.groups')(p)
  local set_hl = vim.api.nvim_set_hl
  for name, spec in pairs(groups) do
    set_hl(0, name, spec)
  end

  local term = {
    [0] = p.bg0,
    p.red,
    p.green,
    p.yellow,
    p.blue,
    p.purple,
    p.cyan,
    p.fg1,
    p.bg4,
    p.red,
    p.green,
    p.yellow,
    p.blue,
    p.purple,
    p.cyan,
    p.fg0,
  }
  for i = 0, 15 do
    vim.g['terminal_color_' .. i] = term[i]
  end
end

return M
