-- Any .lua file in lua/user/plugins/ returns a plugin spec or a list of specs.
-- Using the same `src` or `name` as a core plugin merges into and overrides it.
return {
  -- Example: override oil.nvim options
  -- {
  --   src = 'stevearc/oil.nvim',
  --   opts = { view_options = { show_hidden = false } },
  -- },

  -- Example: add a lazy-loaded plugin
  -- {
  --   src = 'kylechui/nvim-surround',
  --   event = 'VeryLazy',
  --   opts = {},
  -- },
}
