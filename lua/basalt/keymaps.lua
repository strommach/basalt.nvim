-- Editor keymaps that need no plugins. Plugin keymaps live in their specs.
-- Neovim 0.12 already maps: grn grr gri grt gra grx gO K <C-s> [d ]d [q ]q [b ]b, etc.
local M = {}

function M.setup()
  local map = vim.keymap.set

  map('n', '<Esc>', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })

  -- Move by display lines when no count is given.
  map({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
  map({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

  -- Windows
  map('n', '<C-h>', '<C-w>h', { desc = 'Window left' })
  map('n', '<C-j>', '<C-w>j', { desc = 'Window down' })
  map('n', '<C-k>', '<C-w>k', { desc = 'Window up' })
  map('n', '<C-l>', '<C-w>l', { desc = 'Window right' })
  map('n', '<leader>-', '<C-w>s', { desc = 'Split below' })
  map('n', '<leader>|', '<C-w>v', { desc = 'Split right' })

  -- Buffers / files
  map('n', '<leader>w', '<cmd>write<cr>', { desc = 'Write buffer' })
  map('n', '<leader>q', '<cmd>quit<cr>', { desc = 'Quit window' })
  map('n', '<leader>bd', function()
    require('basalt.util').bufdelete()
  end, { desc = 'Delete buffer (keep window)' })
  map('n', '<leader>bo', '<cmd>%bdelete|edit#|bdelete#<cr>', { desc = 'Delete other buffers' })

  -- Editing
  map('x', '<', '<gv', { desc = 'Dedent and reselect' })
  map('x', '>', '>gv', { desc = 'Indent and reselect' })
  map('x', 'J', ":move '>+1<cr>gv=gv", { desc = 'Move selection down', silent = true })
  map('x', 'K', ":move '<-2<cr>gv=gv", { desc = 'Move selection up', silent = true })
  map('x', 'p', 'P', { desc = 'Paste without yanking selection' })

  -- Diagnostics (wrapped so vim.diagnostic is not required at startup)
  map('n', '<leader>cd', function()
    vim.diagnostic.open_float()
  end, { desc = 'Line diagnostics' })
  map('n', '<leader>cq', function()
    vim.diagnostic.setloclist()
  end, { desc = 'Diagnostics to loclist' })

  -- Toggles
  map('n', '<leader>uw', '<cmd>setlocal wrap!<cr>', { desc = 'Toggle wrap' })
  map('n', '<leader>us', '<cmd>setlocal spell!<cr>', { desc = 'Toggle spell' })
  map('n', '<leader>un', '<cmd>setlocal number! relativenumber!<cr>', { desc = 'Toggle line numbers' })
  map('n', '<leader>ud', function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
  end, { desc = 'Toggle diagnostics' })

  -- Terminal
  map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
end

return M
