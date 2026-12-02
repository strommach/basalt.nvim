-- Bootstrap order matters: everything here runs on the startup hot path.
local M = {}

M.version = '0.1.0'

function M.setup()
  if vim.fn.has('nvim-0.12') == 0 then
    vim.api.nvim_echo({ { 'Basalt requires Neovim 0.12 or newer.', 'ErrorMsg' } }, true, {})
    return
  end

  vim.loader.enable()

  local config = require('basalt.config').load()

  require('basalt.core').setup(config)
  require('basalt.options').setup(config)
  require('basalt.keymaps').setup(config)
  require('basalt.autocmds').setup(config)

  local ok, err = pcall(vim.cmd.colorscheme, config.colorscheme)
  if not ok then
    vim.notify('Basalt: ' .. err, vim.log.levels.WARN)
  end

  require('basalt.pack').setup(config)

  if type(config.after) == 'function' then
    config.after(config)
  end
end

return M
