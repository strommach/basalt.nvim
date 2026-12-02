---
title: Options & Defaults Reference
description: Exact editor options, core autocmds, and disabled runtime plugins configured by Basalt.
---

Basalt only sets options that differ from Neovim 0.12 defaults (`lua/basalt/options.lua`). Any option can be overridden via `options = { ... }` in `lua/user/init.lua`.

## Editor Options

### UI

| Option | Value |
|---|---|
| `number` | `true` |
| `relativenumber` | `true` |
| `signcolumn` | `'yes'` |
| `cursorline` | `true` |
| `cursorlineopt` | `'number'` |
| `laststatus` | `3` (global statusline) |
| `wrap` | `false` |
| `linebreak` | `true` |
| `breakindent` | `true` |
| `scrolloff` | `8` |
| `sidescrolloff` | `8` |
| `splitright` | `true` |
| `splitbelow` | `true` |
| `splitkeep` | `'screen'` |
| `winborder` | `'rounded'` |
| `pumheight` | `12` |
| `pummaxwidth` | `60` |
| `list` | `true` |
| `listchars` | `'tab:» ,trail:·,nbsp:␣,extends:›,precedes:‹'` |
| `fillchars` | `'eob: ,fold: ,foldopen:▾,foldclose:▸,foldsep: ,diff:╱'` |
| `shortmess` | appends `'IcC'` |
| `smoothscroll` | `true` |
| `confirm` | `true` |

### Editing

| Option | Value |
|---|---|
| `expandtab` | `true` |
| `shiftwidth` | `2` |
| `tabstop` | `2` |
| `softtabstop` | `-1` |
| `shiftround` | `true` |
| `smartindent` | `true` |
| `virtualedit` | `'block'` |
| `undofile` | `true` |
| `swapfile` | `false` |
| `updatetime` | `250` |
| `timeoutlen` | `400` |
| `clipboard` | `'unnamedplus'` (deferred via `vim.schedule`; configurable via `config.clipboard`) |

### Search, Completion & Folds

| Option | Value |
|---|---|
| `ignorecase` | `true` |
| `smartcase` | `true` |
| `inccommand` | `'split'` |
| `grepprg` | `'rg --vimgrep --smart-case'` (when `rg` is executable) |
| `grepformat` | `'%f:%l:%c:%m'` (when `rg` is executable) |
| `completeopt` | `'menuone,noselect,popup,fuzzy'` |
| `wildoptions` | `'pum,fuzzy'` |
| `foldlevelstart` | `99` |
| `foldtext` | `''` |

## Core Autocmds

Registered in `lua/basalt/autocmds.lua` under augroup `basalt`:

- **Highlight yanked text** (`TextYankPost`): `vim.hl.on_yank({ timeout = 150 })`
- **Restore last cursor position** (`BufReadPost`): jumps to mark `"` (skips `gitcommit` and `gitrebase`)
- **Equalize splits on resize** (`VimResized`): runs `wincmd =`
- **Auto-reload external changes** (`FocusGained`, `TermClose`, `TermLeave`): runs `:checktime`
- **Close utility windows with `q`** (`FileType`): sets `buflisted = false` and maps `q` to `<cmd>close<cr>` for `help`, `man`, `qf`, `checkhealth`, `nvim-pack`, `lspinfo`, `startuptime`
- **Create missing parent directories on save** (`BufWritePre`): runs `mkdir(..., 'p')` for non-URI paths

## Disabled Built-ins & Providers

Configured in `lua/basalt/core.lua`:

- **Runtime plugins**: `gzip`, `tarPlugin`, `zipPlugin`, `tutor_mode_plugin`, `remote_plugins`, `nvim_net_plugin`, `matchit` (plus `netrw` & `netrwPlugin` unless `explorer` is disabled)
- **Providers**: `node`, `perl`, `python3`, `ruby`
