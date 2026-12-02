-- Opt-in extra: mason.nvim for installing LSP servers, formatters, linters, and DAP adapters.
-- Prepends mason/bin to $PATH in init() so native LSP auto-detection finds installed tools
-- without loading mason.nvim at startup.
return {
  plugins = {
    {
      src = 'mason-org/mason.nvim',
      cmd = { 'Mason', 'MasonInstall', 'MasonUninstall', 'MasonUpdate', 'MasonLog' },
      build = ':MasonUpdate',
      init = function()
        local bin = vim.fn.stdpath('data') .. '/mason/bin'
        if not (vim.env.PATH or ''):find(bin, 1, true) then
          vim.env.PATH = bin .. ':' .. (vim.env.PATH or '')
        end
      end,
      opts = {
        ui = { border = 'rounded' },
      },
    },
  },
}
