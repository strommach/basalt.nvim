---
title: Commands Reference
description: All :Basalt subcommands, health checks, and lazy-loaded plugin commands.
---

## `:Basalt` Commands

`:Basalt` supports tab completion for both subcommands and registered plugin names.

| Command | Description |
|---|---|
| `:Basalt` / `:Basalt profile` | Opens a split showing every enabled plugin, its load time in milliseconds (sorted slowest first), and what triggered it (`event`, `keys`, `cmd`, `ft`, `require`, `startup`, or `not loaded`). Press `q` to close. |
| `:Basalt update [plugin...]` | Updates all installed plugins (or only the named plugins) via `vim.pack.update()`. |
| `:Basalt status` | Inspects installed plugins offline via `vim.pack.update(nil, { offline = true })`. |
| `:Basalt clean` | Finds installed plugins on disk that are no longer enabled in your config and prompts to delete them via `vim.pack.del()`. |
| `:Basalt load <plugin...>` | Manually loads one or more lazy plugins immediately. |
| `:Basalt lock` | *(Maintainers)* Copies core plugin revisions from `nvim-pack-lock.json` into `basalt-lock.json`. |

## Health Check

```vim
:checkhealth basalt
```

Reports:
- Basalt & Neovim version (`>= 0.12` check)
- External toolchain (`git`, `fzf`, `rg`, `fd`, `tree-sitter`, C compiler)
- Enabled, installed, and loaded plugin counts
- Whether `lua/user/init.lua` is present and which extras are enabled

## Core Plugin Commands

These commands work immediately and lazy-load their owning plugin on first invocation:

| Command | Plugin | Description |
|---|---|---|
| `:FzfLua [picker]` | `fzf-lua` | Open any `fzf-lua` picker |
| `:Oil [path]` | `oil.nvim` | Open directory in `oil.nvim` |
| `:TSInstall <lang...>` | `nvim-treesitter` | Install Treesitter parsers |
| `:TSUpdate [lang...]` | `nvim-treesitter` | Update installed parsers |
| `:TSUninstall <lang...>` | `nvim-treesitter` | Remove installed parsers |
| `:TSLog` | `nvim-treesitter` | View Treesitter build log |

## Opt-in Extra Commands

| Command | Extra | Description |
|---|---|---|
| `:Mason`, `:MasonInstall`, `:MasonUninstall`, `:MasonUpdate`, `:MasonLog` | `mason` | Manage LSP servers, formatters, linters, and DAP adapters |
| `:ConformInfo` | `conform` | Show active formatters and status for the current buffer |
