-- Opt-in extra: mini.icons (automatically picked up by oil.nvim and fzf-lua).
return {
  plugins = {
    {
      src = 'echasnovski/mini.icons',
      lazy = true,
      config = function(_, opts)
        local icons = require('mini.icons')
        icons.setup(opts or {})
        icons.mock_nvim_web_devicons()
      end,
    },
  },
}
