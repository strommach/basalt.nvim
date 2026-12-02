-- Opt-in extra: conform.nvim for formatting (reads config.formatters & lsp.format_on_save).
return {
  plugins = {
    {
      src = 'stevearc/conform.nvim',
      event = 'BufWritePre',
      cmd = 'ConformInfo',
      keys = {
        {
          '<leader>cf',
          function()
            require('conform').format({ async = true, lsp_format = 'fallback' })
          end,
          mode = { 'n', 'x' },
          desc = 'Format buffer',
        },
      },
      config = function(_, opts)
        local cfg = require('basalt.config').get()
        local merge = require('basalt.config').merge
        local defaults = {
          formatters_by_ft = cfg.formatters,
          default_format_opts = { lsp_format = 'fallback' },
          format_on_save = cfg.lsp.format_on_save and { timeout_ms = 1500, lsp_format = 'fallback' } or nil,
        }
        require('conform').setup(merge(defaults, opts or {}))
      end,
    },
  },
}
