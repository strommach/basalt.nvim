-- Language extra: Rust (rust_analyzer + rustfmt).
return {
  treesitter = { 'rust', 'toml' },
  lsp = {
    rust_analyzer = {
      settings = {
        ['rust-analyzer'] = {
          cargo = { allFeatures = true },
          check = { command = 'clippy' },
          procMacro = { enable = true },
        },
      },
    },
  },
  formatters = {
    rust = { 'rustfmt' },
  },
}
