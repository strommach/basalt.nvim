-- Language extra: TypeScript / JavaScript (vtsls + prettier/biome).
return {
  treesitter = { 'typescript', 'tsx', 'javascript', 'jsdoc', 'json', 'css', 'html' },
  lsp = {
    vtsls = {
      settings = {
        typescript = {
          inlayHints = {
            parameterNames = { enabled = 'literals' },
            functionLikeReturnTypes = { enabled = true },
            variableTypes = { enabled = false },
          },
        },
      },
    },
  },
  formatters = {
    javascript = { 'prettierd', 'prettier', stop_after_first = true },
    javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
    typescript = { 'prettierd', 'prettier', stop_after_first = true },
    typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
    json = { 'prettierd', 'prettier', stop_after_first = true },
  },
}
