-- Startup trimming: skip runtime plugins and providers Basalt does not use.
local M = {}

-- Runtime plugins in $VIMRUNTIME/plugin/ that are skipped by default.
M.disabled_builtins = {
  'gzip',
  'tarPlugin',
  'zipPlugin',
  'tutor_mode_plugin',
  'remote_plugins',
  'nvim_net_plugin',
  'matchit',
}

function M.setup(config)
  local g = vim.g
  for _, name in ipairs(M.disabled_builtins) do
    g['loaded_' .. name] = 1
  end
  -- oil.nvim replaces netrw; keep netrw when the explorer module is disabled.
  if not config.disabled.explorer then
    g.loaded_netrw = 1
    g.loaded_netrwPlugin = 1
  end
  -- Remote-plugin providers cost a lot to probe and are rarely needed.
  for _, provider in ipairs({ 'node', 'perl', 'python3', 'ruby' }) do
    g['loaded_' .. provider .. '_provider'] = 0
  end
end

return M
