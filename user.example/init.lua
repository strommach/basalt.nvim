-- Copy user.example/ to lua/user/ to customize Basalt without touching core files.
-- Everything in lua/user/ is gitignored and survives `git pull`.
return {
  -- colorscheme = 'basalt',
  -- leader = ' ',

  -- Any vim.opt setting:
  options = {
    -- relativenumber = false,
  },

  -- Enable opt-in extras from lua/basalt/extras/:
  extras = {
    -- 'mason',
    -- 'conform',
    -- 'blink',
    -- 'gitsigns',
    -- 'icons',
    -- 'dap',
    -- 'lang.lua',
    -- 'lang.go',
    -- 'lang.rust',
    -- 'lang.python',
    -- 'lang.typescript',
  },

  -- Disable any core module: 'lsp', 'completion', 'treesitter', 'picker', 'explorer'.
  disable = {},

  lsp = {
    -- format_on_save = true,
    -- inlay_hints = true,
    servers = {
      -- lua_ls = { settings = { Lua = { diagnostics = { globals = { 'vim' } } } } },
      -- pyright = false, -- never enable even if found on $PATH
    },
  },

  -- Inline plugin specs (or add files under lua/user/plugins/*.lua):
  plugins = {},

  -- Runs at the very end of startup:
  -- after = function(config) end,
}
