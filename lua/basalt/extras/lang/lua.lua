-- Language extra: Lua (lua_ls + stylua).
return {
  treesitter = { 'lua', 'luadoc', 'luap' },
  lsp = {
    lua_ls = {
      settings = {
        Lua = {
          runtime = { version = 'LuaJIT' },
          workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
          hint = { enable = true },
          telemetry = { enable = false },
        },
      },
    },
  },
  formatters = {
    lua = { 'stylua' },
  },
}
