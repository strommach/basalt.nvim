-- Language extra: Python (basedpyright + ruff).
return {
  treesitter = { 'python', 'toml' },
  lsp = {
    basedpyright = {
      settings = {
        basedpyright = {
          analysis = {
            typeCheckingMode = 'standard',
            autoSearchPaths = true,
            useLibraryCodeForTypes = true,
          },
        },
      },
    },
    ruff = {},
  },
  formatters = {
    python = { 'ruff_fix', 'ruff_format' },
  },
}
