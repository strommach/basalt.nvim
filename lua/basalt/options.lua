-- Editor options. Only values that differ from Neovim 0.12 defaults are set.
local M = {}

function M.setup(config)
  vim.g.mapleader = config.leader
  vim.g.maplocalleader = config.localleader

  local o = vim.o

  -- UI
  o.number = true
  o.relativenumber = true
  o.signcolumn = 'yes'
  o.cursorline = true
  o.cursorlineopt = 'number'
  o.laststatus = 3
  o.wrap = false
  o.linebreak = true
  o.breakindent = true
  o.scrolloff = 8
  o.sidescrolloff = 8
  o.splitright = true
  o.splitbelow = true
  o.splitkeep = 'screen'
  o.winborder = 'rounded'
  o.pumheight = 12
  o.pummaxwidth = 60
  o.list = true
  o.listchars = 'tab:» ,trail:·,nbsp:␣,extends:›,precedes:‹'
  o.fillchars = 'eob: ,fold: ,foldopen:▾,foldclose:▸,foldsep: ,diff:╱'
  o.shortmess = o.shortmess .. 'IcC'
  o.smoothscroll = true
  o.confirm = true

  -- Editing
  o.expandtab = true
  o.shiftwidth = 2
  o.tabstop = 2
  o.softtabstop = -1
  o.shiftround = true
  o.smartindent = true
  o.virtualedit = 'block'
  o.undofile = true
  o.swapfile = false
  o.updatetime = 250
  o.timeoutlen = 400

  -- Search
  o.ignorecase = true
  o.smartcase = true
  o.inccommand = 'split'
  if vim.fn.executable('rg') == 1 then
    o.grepprg = 'rg --vimgrep --smart-case'
    o.grepformat = '%f:%l:%c:%m'
  end

  -- Completion (see basalt.plugins.completion)
  o.completeopt = 'menuone,noselect,popup,fuzzy'
  o.wildoptions = 'pum,fuzzy'

  -- Folds: open by default; treesitter sets foldexpr per buffer when available.
  o.foldlevelstart = 99
  o.foldtext = ''

  -- Diagnostics are configured lazily on first use (see basalt.plugins.lsp).

  for name, value in pairs(config.options) do
    vim.opt[name] = value
  end

  if config.clipboard then
    -- Deferred: clipboard provider detection costs several ms at startup.
    vim.schedule(function()
      vim.o.clipboard = config.clipboard
    end)
  end
end

return M
