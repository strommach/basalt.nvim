---
title: Default Stack Overview
description: Every plugin and built-in module included in Basalt by default, why it is there, and when it loads.
---

Basalt ships with only **four external plugins** out of the box, paired with two lightweight virtual modules (`basalt.completion` and `basalt.treesitter`) and a custom built-in colorscheme.

**None of the four external plugins load at startup.**

## Core Modules

| Module | Plugin(s) | Repository | Loaded On | Purpose |
|---|---|---|---|---|
| [`lsp`](/core/lsp/) | `nvim-lspconfig` | `neovim/nvim-lspconfig` | `BufReadPre`, `BufNewFile` | Provides `lsp/*.lua` server definitions for Neovim's native `vim.lsp.config` / `vim.lsp.enable` |
| [`completion`](/core/completion/) | *(none — built-in)* | Virtual `basalt.completion` | `InsertEnter`, `LspAttach` | Native `vim.lsp.completion` in LSP buffers and `'autocomplete'` buffer-word completion elsewhere |
| [`treesitter`](/core/treesitter/) | `nvim-treesitter` | `nvim-treesitter/nvim-treesitter` (`main` branch) | `:TSInstall`, `:TSUpdate`, `:TSUninstall`, `:TSLog`, or missing parser | Native `vim.treesitter` handles highlighting & folds; `nvim-treesitter` is only loaded to install/update parsers |
| [`picker`](/core/picker/) | `fzf-lua` | `ibhagwan/fzf-lua` | `<leader>f*`, `<leader><space>`, `<leader>/`, `<leader>,`, `<leader>gs`, `<leader>gc`, `:FzfLua`, `vim.ui.select` | Fast fuzzy finder for files, grep, buffers, LSP symbols, diagnostics, git, and `vim.ui.select` |
| [`explorer`](/core/explorer/) | `oil.nvim` | `stevearc/oil.nvim` | `-`, `<leader>e`, `:Oil`, opening a directory | Edit the filesystem like a normal Neovim buffer; replaces `netrw` |
| [`theme`](/core/theme/) | *(none — built-in)* | `lua/basalt/theme/` | Startup | Custom volcanic dark colorscheme (`basalt`) |

## Why These Specific Choices?

- **`nvim-lspconfig` without legacy `setup()`**: In Neovim 0.12, `nvim-lspconfig` is used strictly as a data library of `lsp/<server>.lua` definitions. Basalt never calls the deprecated `require('lspconfig')[server].setup()`.
- **Native completion by default**: Neovim 0.12's `vim.lsp.completion` + `'autocomplete'` + `vim.snippet` covers everyday coding with zero external dependencies. If you want richer completion UI, fuzzy matching, and path/snippet sources, enable the [`blink` extra](/extras/tools/#blink).
- **`nvim-treesitter` on `main` branch**: Highlighting and folding run natively via `vim.treesitter.start()` and `vim.treesitter.foldexpr()` with zero plugin overhead at runtime. `nvim-treesitter` is kept strictly lazy and only loads when installing or updating parsers.
- **`fzf-lua` over Telescope**: Uses the external `fzf` binary for near-instant filtering on large repos and has minimal Lua startup footprint.
- **`oil.nvim` over file trees**: Avoids persistent sidebar windows and lets you rename, move, create, and delete files with standard Vim motions and text objects.

## Inspecting What Is Loaded

Run `:Basalt profile` at any time to see every registered plugin, whether it is loaded, how many milliseconds it took, and what triggered it:

```text
Basalt plugins: 6 registered, 1.42 ms spent loading

   0.85 ms  fzf-lua                      keys <leader><space>
   0.42 ms  nvim-lspconfig               event BufReadPre
   0.15 ms  basalt.treesitter            startup
  not loaded  basalt.completion
  not loaded  nvim-treesitter
  not loaded  oil.nvim
```
