---
title: LSP (nvim-lspconfig)
description: How Basalt configures Neovim 0.12 native LSP, auto-detects 29 servers, and sets up diagnostics and keymaps.
---

Basalt uses Neovim 0.12's native `vim.lsp.config()` and `vim.lsp.enable()`. The `neovim/nvim-lspconfig` plugin is included solely for its community-maintained `lsp/*.lua` server definitions.

- **Module name**: `lsp` (disable via `disable = { 'lsp' }`)
- **Plugin**: `neovim/nvim-lspconfig`
- **Loaded on**: `BufReadPre`, `BufNewFile`

## Auto-Detected Language Servers

When `lsp.auto_detect = true` (the default), Basalt checks your `$PATH` on first file open and automatically enables any of these **29 known servers** whose executable is installed:

| Server | Executable | Server | Executable |
|---|---|---|---|
| `lua_ls` | `lua-language-server` | `tailwindcss` | `tailwindcss-language-server` |
| `gopls` | `gopls` | `zls` | `zls` |
| `rust_analyzer` | `rust-analyzer` | `marksman` | `marksman` |
| `basedpyright` | `basedpyright-langserver` | `taplo` | `taplo` |
| `pyright` | `pyright-langserver` | `dockerls` | `docker-langserver` |
| `ruff` | `ruff` | `terraformls` | `terraform-ls` |
| `vtsls` | `vtsls` | `nixd` | `nixd` |
| `ts_ls` | `typescript-language-server` | `ocamllsp` | `ocamllsp` |
| `eslint` | `vscode-eslint-language-server` | `hls` | `haskell-language-server-wrapper` |
| `clangd` | `clangd` | `gleam` | `gleam` |
| `bashls` | `bash-language-server` | `ruby_lsp` | `ruby-lsp` |
| `jsonls` | `vscode-json-language-server` | `intelephense` | `intelephense` |
| `yamlls` | `yaml-language-server` | `svelte` | `svelteserver` |
| `html` | `vscode-html-language-server` | `tinymist` | `tinymist` |
| `cssls` | `vscode-css-language-server` | | |

### Automatic Preference Pairs

If two overlapping servers are both on `$PATH`, Basalt enables only the preferred one unless you explicitly configure the other in `lsp.servers`:

- `basedpyright` is preferred over `pyright`
- `vtsls` is preferred over `ts_ls`

### Built-in `lua_ls` Defaults

Basalt pre-configures `lua_ls` for Neovim config editing (`LuaJIT` runtime, `vim.env.VIMRUNTIME` in workspace library, third-party checks and telemetry disabled). Any `lsp.servers.lua_ls` table you provide is merged on top.

## Diagnostics Configuration

Diagnostics are configured lazily when the `lsp` module loads:

- `severity_sort = true`
- `update_in_insert = false`
- `underline = true`
- `virtual_text` with `●` prefix and `source = 'if_many'`
- `float` with `source = 'if_many'`
- Sign column indicator `●` for Error, Warn, Info, and Hint

## Keymaps on `LspAttach`

Basalt preserves all Neovim 0.12 built-in LSP mappings (`grn`, `grr`, `gri`, `grt`, `gra`, `gO`, `K`, `[d`, `]d`, `<C-s>`) and adds these buffer-local mappings when a client attaches:

| Key | Mode | Action |
|---|---|---|
| `gd` | `n` | Go to definition |
| `gD` | `n` | Go to declaration |
| `<leader>ca` | `n`, `x` | Code action |
| `<leader>cr` | `n` | Rename symbol |
| `<leader>cf` | `n`, `x` | Format buffer (delegates to `conform.nvim` if the `conform` extra is enabled) |
| `<leader>uh` | `n` | Toggle inlay hints (mapped when the server supports `textDocument/inlayHint`) |

## Automatic Behaviors on `LspAttach`

- **Document highlights**: If the server supports `textDocument/documentHighlight`, symbols under the cursor are highlighted on `CursorHold` / `CursorHoldI` and cleared on cursor movement or `BufLeave`.
- **Inlay hints**: Controlled by `lsp.inlay_hints` (default `false`) and toggleable per buffer with `<leader>uh`.
- **Format on save**: When `lsp.format_on_save = true` (default `false`), Basalt attaches a `BufWritePre` autocmd calling `vim.lsp.buf.format({ timeout_ms = 1500 })`. When the `conform` extra is enabled, `conform.nvim` takes over format-on-save instead.

For recipes on adding new language servers, see the [Adding & Configuring LSPs cookbook](/cookbooks/lsp/).
