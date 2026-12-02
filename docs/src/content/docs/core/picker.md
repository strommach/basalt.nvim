---
title: Fuzzy Finder (fzf-lua)
description: Fast fuzzy finding for files, grep, buffers, LSP symbols, diagnostics, git, and vim.ui.select.
---

Basalt uses [`ibhagwan/fzf-lua`](https://github.com/ibhagwan/fzf-lua) for all fuzzy finding and `vim.ui.select` menus.

- **Module name**: `picker` (disable via `disable = { 'picker' }`)
- **Plugin**: `ibhagwan/fzf-lua`
- **Loaded on**: Any `<leader>f*` / `<leader><space>` / `<leader>/` / `<leader>,` / `<leader>gs` / `<leader>gc` keymap, `:FzfLua`, or the first call to `vim.ui.select`
- **Optional dependencies**: `mini.icons`, `nvim-web-devicons` (automatically enabled when you add the [`icons` extra](/extras/tools/#icons) or install either plugin)

## Requirements

- **`fzf`** (required)
- **`rg` (ripgrep)** and **`fd`** (strongly recommended for fast grep and file listing)

## Default Keymaps

| Key | Mode | Picker | Description |
|---|---|---|---|
| `<leader><space>` / `<leader>ff` | `n` | `files` | Find files |
| `<leader>/` / `<leader>fg` | `n` | `live_grep` | Live grep |
| `<leader>fw` | `n` | `grep_cword` | Grep word under cursor |
| `<leader>fw` | `x` | `grep_visual` | Grep visual selection |
| `<leader>,` / `<leader>fb` | `n` | `buffers` | Open buffers |
| `<leader>fr` | `n` | `oldfiles` | Recent files |
| `<leader>fh` | `n` | `helptags` | Help tags |
| `<leader>fk` | `n` | `keymaps` | Keymaps |
| `<leader>fc` | `n` | `commands` | Commands |
| `<leader>fd` | `n` | `diagnostics_document` | Document diagnostics |
| `<leader>fD` | `n` | `diagnostics_workspace` | Workspace diagnostics |
| `<leader>fs` | `n` | `lsp_document_symbols` | Document symbols |
| `<leader>fS` | `n` | `lsp_live_workspace_symbols` | Workspace symbols |
| `<leader>fR` | `n` | `lsp_references` | LSP references |
| `<leader>fq` | `n` | `quickfix` | Quickfix list |
| `<leader>f.` | `n` | `resume` | Resume last picker |
| `<leader>gs` | `n` | `git_status` | Git status |
| `<leader>gc` | `n` | `git_commits` | Git commits |

## `vim.ui.select` Integration

In `init()`, Basalt installs a tiny lazy wrapper on `vim.ui.select`. The first time Neovim or an LSP code action calls `vim.ui.select()`, Basalt loads `fzf-lua`, registers it as the `vim.ui.select` backend (`height = 0.4, width = 0.6`), and forwards the call — so `fzf-lua` never loads at startup.

## Default Settings & Customization

Basalt configures `fzf-lua` with:
- `'default-title'` profile and `fzf_colors = true` (matches your colorscheme)
- `winopts = { height = 0.85, width = 0.85, preview = { layout = 'flex', flip_columns = 120 } }`
- `file_icons` automatically enabled if `mini.icons` or `nvim-web-devicons` is enabled; `git_icons = false`
- `files = { cwd_prompt = false }`

Override any setting directly in `lua/user/init.lua`:

```lua
return {
  picker = {
    winopts = {
      height = 0.9,
      width = 0.9,
      border = 'rounded',
    },
    files = {
      fd_opts = '--color=never --type f --hidden --follow --exclude .git',
    },
  },
}
```
