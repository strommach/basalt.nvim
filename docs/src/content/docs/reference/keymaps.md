---
title: Keymaps Reference
description: Complete list of all default keymaps in Basalt, Neovim 0.12 built-ins, and opt-in extra keymaps.
---

`<leader>` is `<Space>` and `<localleader>` is `\`.

## Navigation & Windows

| Key | Mode | Action |
|---|---|---|
| `j` / `k` | `n`, `x` | Move by display lines (`gj`/`gk`) when no count is given |
| `<Esc>` | `n` | Clear search highlight (`:nohlsearch`) |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | `n` | Move to left / down / up / right window |
| `<leader>-` | `n` | Split window below (`<C-w>s`) |
| `<leader>\|` | `n` | Split window right (`<C-w>v`) |
| `q` | `n` | Close utility windows (`help`, `man`, `qf`, `checkhealth`, `nvim-pack`, `lspinfo`, `startuptime`, `basalt`) |

## Buffers, Files & Terminal

| Key | Mode | Action |
|---|---|---|
| `<leader>w` | `n` | Write buffer (`:write`) |
| `<leader>q` | `n` | Quit window (`:quit`) |
| `<leader>bd` | `n` | Delete buffer without closing window (`basalt.util.bufdelete`) |
| `<leader>bo` | `n` | Delete all other buffers |
| `<Esc><Esc>` | `t` | Exit terminal mode (`<C-\><C-n>`) |

## Editing

| Key | Mode | Action |
|---|---|---|
| `<` / `>` | `x` | Dedent / indent and reselect |
| `J` / `K` | `x` | Move selected lines down / up |
| `p` | `x` | Paste without yanking replaced selection |

## Toggles

| Key | Mode | Action |
|---|---|---|
| `<leader>uw` | `n` | Toggle line wrap |
| `<leader>us` | `n` | Toggle spell check |
| `<leader>un` | `n` | Toggle line numbers & relative numbers |
| `<leader>ud` | `n` | Toggle diagnostics |
| `<leader>uh` | `n` | Toggle LSP inlay hints (when LSP supports it) |

## LSP & Diagnostics

### Basalt Keymaps

| Key | Mode | Action |
|---|---|---|
| `gd` | `n` | Go to definition (`LspAttach`) |
| `gD` | `n` | Go to declaration (`LspAttach`) |
| `<leader>ca` | `n`, `x` | Code action (`LspAttach`) |
| `<leader>cr` | `n` | Rename symbol (`LspAttach`) |
| `<leader>cf` | `n`, `x` | Format buffer (LSP or `conform.nvim`) |
| `<leader>cd` | `n` | Open line diagnostics float |
| `<leader>cq` | `n` | Send diagnostics to loclist |

### Neovim 0.12 Built-in Defaults (Preserved)

| Key | Mode | Action |
|---|---|---|
| `grn` | `n` | LSP rename |
| `grr` | `n` | LSP references |
| `gri` | `n` | LSP implementation |
| `grt` | `n` | LSP type definition |
| `gra` | `n`, `x` | LSP code action |
| `gO` | `n` | Document symbols |
| `K` | `n` | Hover documentation |
| `<C-s>` | `i` | Signature help |
| `[d` / `]d` | `n` | Previous / next diagnostic |
| `[q` / `]q` | `n` | Previous / next quickfix item |
| `[b` / `]b` | `n` | Previous / next buffer |

## Completion (Native)

| Key | Mode | Action |
|---|---|---|
| `<Tab>` | `i`, `s` | Next completion item or next `vim.snippet` jump |
| `<S-Tab>` | `i`, `s` | Previous completion item or previous `vim.snippet` jump |
| `<CR>` | `i` | Accept selected completion item (or newline) |
| `<C-Space>` | `i` | Trigger LSP or buffer-word completion |

## Fuzzy Finder (`fzf-lua`)

| Key | Mode | Action |
|---|---|---|
| `<leader><space>` / `<leader>ff` | `n` | Find files |
| `<leader>/` / `<leader>fg` | `n` | Live grep |
| `<leader>fw` | `n`, `x` | Grep word under cursor / visual selection |
| `<leader>,` / `<leader>fb` | `n` | Buffers |
| `<leader>fr` | `n` | Recent files |
| `<leader>fh` | `n` | Help tags |
| `<leader>fk` | `n` | Keymaps |
| `<leader>fc` | `n` | Commands |
| `<leader>fd` / `<leader>fD` | `n` | Document / workspace diagnostics |
| `<leader>fs` / `<leader>fS` | `n` | Document / workspace LSP symbols |
| `<leader>fR` | `n` | LSP references |
| `<leader>fq` | `n` | Quickfix list |
| `<leader>f.` | `n` | Resume last picker |
| `<leader>gs` / `<leader>gc` | `n` | Git status / Git commits |

## File Explorer (`oil.nvim`)

| Key | Mode | Action |
|---|---|---|
| `-` | `n` | Open parent directory |
| `<leader>e` | `n` | Toggle floating explorer |
| `q` | `n` (in Oil) | Close Oil |
| `<C-s>` | `n` (in Oil) | Open in vertical split |
| `<C-r>` | `n` (in Oil) | Refresh directory |

## Opt-in Extra Keymaps

### `gitsigns` Extra

| Key | Mode | Action |
|---|---|---|
| `]h` / `[h` | `n` | Next / previous git hunk |
| `<leader>ghs` | `n` | Stage hunk |
| `<leader>ghr` | `n` | Reset hunk |
| `<leader>ghp` | `n` | Preview hunk inline |
| `<leader>ghb` | `n` | Blame line (full) |

### `dap` Extra

| Key | Mode | Action |
|---|---|---|
| `<leader>db` | `n` | Toggle breakpoint |
| `<leader>dB` | `n` | Conditional breakpoint |
| `<leader>dc` | `n` | Continue / start |
| `<leader>di` / `<leader>do` / `<leader>dO` | `n` | Step into / step over / step out |
| `<leader>dr` | `n` | Toggle REPL |
| `<leader>dl` | `n` | Run last |
| `<leader>dt` | `n` | Terminate |
