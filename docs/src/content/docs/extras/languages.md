---
title: Language Extras
description: Pre-configured Treesitter parsers, LSP settings, and formatters for Lua, Go, Rust, Python, and TypeScript.
---

Language extras bundle Treesitter parsers, tuned LSP server settings, and `conform.nvim` formatters for a language. Enable them in `lua/user/init.lua`:

```lua
return {
  extras = {
    'conform', -- needed if you want the bundled formatters
    'lang.lua',
    'lang.go',
    'lang.rust',
    'lang.python',
    'lang.typescript',
  },
}
```

## Summary Table

| Extra | Treesitter Parsers | LSP Server(s) | Formatters (`conform`) |
|---|---|---|---|
| `lang.lua` | `lua`, `luadoc`, `luap` | `lua_ls` | `stylua` |
| `lang.go` | `go`, `gomod`, `gosum`, `gowork` | `gopls` | `goimports`, `gofumpt` |
| `lang.rust` | `rust`, `toml` | `rust_analyzer` | `rustfmt` |
| `lang.python` | `python`, `toml` | `basedpyright`, `ruff` | `ruff_fix`, `ruff_format` |
| `lang.typescript` | `typescript`, `tsx`, `javascript`, `jsdoc`, `json`, `css`, `html` | `vtsls` | `prettierd` / `prettier` (`stop_after_first = true`) |

## Details per Language

### `lang.lua`

- **LSP**: `lua_ls` configured with `LuaJIT` runtime, `vim.env.VIMRUNTIME` workspace library, inlay hints enabled (`hint.enable = true`), third-party checks and telemetry disabled.
- **Formatter**: `stylua` for `lua`.

### `lang.go`

- **LSP**: `gopls` with `gofumpt = true`, `staticcheck = true`, `usePlaceholders = true`, `completeUnimported = true`, `unusedparams` & `nilness` analyses, and full inlay hints (`assignVariableTypes`, `compositeLiteralFields`, `constantValues`, `parameterNames`, `rangeVariableTypes`).
- **Formatters**: `goimports`, `gofumpt` for `go`.

### `lang.rust`

- **LSP**: `rust_analyzer` with `cargo.allFeatures = true`, `check.command = 'clippy'`, and `procMacro.enable = true`.
- **Formatter**: `rustfmt` for `rust`.

### `lang.python`

- **LSP**: `basedpyright` (`typeCheckingMode = 'standard'`, `autoSearchPaths = true`, `useLibraryCodeForTypes = true`) + `ruff`.
- **Formatters**: `ruff_fix`, `ruff_format` for `python`.

### `lang.typescript`

- **LSP**: `vtsls` with TypeScript inlay hints (`parameterNames = 'literals'`, `functionLikeReturnTypes = true`, `variableTypes = false`).
- **Formatters**: `prettierd` falling back to `prettier` (`stop_after_first = true`) for `javascript`, `javascriptreact`, `typescript`, `typescriptreact`, and `json`.

## Overriding Language Extra Settings

User settings in `lua/user/init.lua` always take precedence over language extras:

```lua
return {
  extras = { 'conform', 'lang.python' },
  lsp = {
    servers = {
      basedpyright = {
        settings = {
          basedpyright = {
            analysis = { typeCheckingMode = 'strict' },
          },
        },
      },
    },
  },
  formatters = {
    python = { 'black' }, -- overrides ruff_fix / ruff_format
  },
}
```
