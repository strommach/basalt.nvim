-- :checkhealth basalt
local M = {}

local function check_bin(bin, required, purpose)
  if vim.fn.executable(bin) == 1 then
    vim.health.ok(('%s found (%s)'):format(bin, purpose))
  elseif required then
    vim.health.error(('%s not found — required for %s'):format(bin, purpose))
  else
    vim.health.warn(('%s not found — recommended for %s'):format(bin, purpose))
  end
end

function M.check()
  local health = vim.health
  local cfg = require('basalt.config').get()
  local pack = require('basalt.pack')

  health.start('Basalt ' .. require('basalt').version)

  -- Neovim version
  if vim.fn.has('nvim-0.12') == 1 then
    health.ok('Neovim ' .. tostring(vim.version()))
  else
    health.error('Neovim 0.12+ required, found ' .. tostring(vim.version()))
  end

  -- Toolchain
  health.start('External tools')
  check_bin('git', true, 'vim.pack plugin installation')
  if not cfg.disabled.picker then
    check_bin('fzf', true, 'fzf-lua fuzzy finder')
    check_bin('rg', false, 'live grep & :grep')
    check_bin('fd', false, 'fast file search')
  end
  if not cfg.disabled.treesitter then
    check_bin('tree-sitter', false, 'installing Treesitter parsers')
    local cc = vim.fn.executable('cc') == 1 or vim.fn.executable('clang') == 1 or vim.fn.executable('gcc') == 1
    if cc then
      health.ok('C compiler found (Treesitter parser compilation)')
    else
      health.warn('No C compiler (cc/clang/gcc) found — needed to compile Treesitter parsers')
    end
  end

  -- Plugins
  health.start('Plugins')
  local total, installed, loaded = 0, 0, 0
  for _, name in ipairs(pack.order) do
    local p = pack.plugins[name]
    if p._enabled then
      total = total + 1
      if not p.src or p.path then
        installed = installed + 1
      else
        health.warn(('%s is not installed on disk'):format(name))
      end
      if p.loaded then
        loaded = loaded + 1
      end
    end
  end
  health.ok(('%d enabled (%d ready, %d loaded in this session)'):format(total, installed, loaded))

  -- User config & extras
  health.start('Configuration')
  local user_file = vim.fn.stdpath('config') .. '/lua/user/init.lua'
  if vim.uv.fs_stat(user_file) then
    health.ok('User config found: ' .. user_file)
  else
    health.info('No lua/user/init.lua (copy user.example/ to lua/user/ to customize)')
  end
  if #cfg.extras > 0 then
    health.ok('Enabled extras: ' .. table.concat(cfg.extras, ', '))
  else
    health.info('No extras enabled')
  end
end

return M
