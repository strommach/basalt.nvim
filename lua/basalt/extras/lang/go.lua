-- Language extra: Go (gopls + goimports/gofumpt).
return {
  treesitter = { 'go', 'gomod', 'gosum', 'gowork' },
  lsp = {
    gopls = {
      settings = {
        gopls = {
          gofumpt = true,
          staticcheck = true,
          usePlaceholders = true,
          completeUnimported = true,
          analyses = { unusedparams = true, nilness = true },
          hints = {
            assignVariableTypes = true,
            compositeLiteralFields = true,
            constantValues = true,
            parameterNames = true,
            rangeVariableTypes = true,
          },
        },
      },
    },
  },
  formatters = {
    go = { 'goimports', 'gofumpt' },
  },
}
