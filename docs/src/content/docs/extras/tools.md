---
title: Tool Extras
description: Detailed reference for Basalt's opt-in tool extras — mason, conform, blink, gitsigns, icons, and dap.
---

Enable any of these in `lua/user/init.lua` via `extras = { ... }`. Every tool extra is lazy-loaded so enabling them keeps startup under the 30 ms budget.

## `mason`

- **Plugin**: `mason-org/mason.nvim`
- **Loaded on**: `:Mason`, `:MasonInstall`, `:MasonUninstall`, `:MasonUpdate`, `:MasonLog`
- **Build hook**: `:MasonUpdate`

Installs LSP servers, formatters, linters, and DAP adapters from inside Neovim.

**How it stays fast**: In `init()`, Basalt prepends `vim.fn.stdpath('data') .. '/mason/bin'` to `vim.env.PATH` without loading `mason.nvim`. Because of this, Basalt's native LSP auto-detection immediately discovers any server installed by Mason on the next launch — no `mason-lspconfig` bridge needed.

---

## `conform`

- **Plugin**: `stevearc/conform.nvim`
- **Loaded on**: `BufWritePre`, `:ConformInfo`, or `<leader>cf`

Handles code formatting using external formatters (like `stylua`, `prettierd`, `gofumpt`, `ruff_format`) with LSP formatting as a fallback (`lsp_format = 'fallback'`).

- Reads `config.formatters` as `formatters_by_ft` (automatically populated by any enabled [Language Extras](/extras/languages/)).
- Reads `config.lsp.format_on_save` — when `true`, formats on save with a `1500 ms` timeout.
- Takes over `<leader>cf` (normal & visual) and format-on-save from the core `lsp` module automatically.

```lua
-- lua/user/init.lua
return {
  extras = { 'conform', 'lang.lua' },
  lsp = { format_on_save = true },
  formatters = {
    sh = { 'shfmt' },
  },
}
```

---

## `blink`

- **Plugin**: `saghen/blink.cmp` (`version = vim.version.range('1.*')`)
- **Loaded on**: `InsertEnter`, `CmdlineEnter`

Replaces Basalt's built-in `completion` module (which automatically disables itself when `'blink'` is in `extras`).

Default configuration:
- `keymap = { preset = 'default' }`
- `appearance = { nerd_font_variant = 'mono' }`
- `completion.documentation = { auto_show = true, auto_show_delay_ms = 200 }`
- `sources.default = { 'lsp', 'path', 'snippets', 'buffer' }`

Override options by adding a spec for `saghen/blink.cmp` in `lua/user/plugins/blink.lua`.

---

## `gitsigns`

- **Plugin**: `lewis6991/gitsigns.nvim`
- **Loaded on**: `BufReadPre`, `BufNewFile`

Adds git gutter signs (`▎`, `▁`, `▔`), hunk navigation, inline preview, staging, resetting, and full line blame.

### Keymaps (buffer-local on attach)

| Key | Mode | Action |
|---|---|---|
| `]h` | `n` | Next git hunk |
| `[h` | `n` | Previous git hunk |
| `<leader>ghs` | `n` | Stage hunk |
| `<leader>ghr` | `n` | Reset hunk |
| `<leader>ghp` | `n` | Preview hunk inline |
| `<leader>ghb` | `n` | Blame line (full) |

---

## `icons`

- **Plugin**: `echasnovski/mini.icons`
- **Loaded on**: Lazy (loaded as a dependency of `fzf-lua`, `oil.nvim`, or any plugin that requires `mini.icons` / `nvim-web-devicons`)

Requires a Nerd Font in your terminal. Calls `require('mini.icons').mock_nvim_web_devicons()` so plugins expecting `nvim-web-devicons` work seamlessly. Both `fzf-lua` and `oil.nvim` automatically detect when `icons` is enabled and turn on file icons.

---

## `dap`

- **Plugin**: `mfussenegger/nvim-dap`
- **Loaded on**: Lazy (triggered by `<leader>d*` keymaps or `require('dap')`)

Configures Debug Adapter Protocol keymaps and breakpoint signs (`●`, `◆`, `▶`). You will still need to configure language-specific debug adapters in `lua/user/plugins/dap.lua`.

### Keymaps

| Key | Mode | Action |
|---|---|---|
| `<leader>db` | `n` | Toggle breakpoint |
| `<leader>dB` | `n` | Set conditional breakpoint |
| `<leader>dc` | `n` | Continue / start debugging |
| `<leader>di` | `n` | Step into |
| `<leader>do` | `n` | Step over |
| `<leader>dO` | `n` | Step out |
| `<leader>dr` | `n` | Toggle REPL |
| `<leader>dl` | `n` | Run last configuration |
| `<leader>dt` | `n` | Terminate session |
