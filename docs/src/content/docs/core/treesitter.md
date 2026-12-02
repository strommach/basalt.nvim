---
title: Treesitter
description: Native vim.treesitter highlighting and folds paired with lazy nvim-treesitter for parser installation.
---

Basalt splits Treesitter into two parts so runtime editing has zero plugin overhead:

1. **Runtime (`basalt.treesitter`)**: A tiny always-on virtual module registering a single `FileType` autocmd that calls Neovim's built-in `vim.treesitter.start()` and `vim.treesitter.foldexpr()`.
2. **Parser management (`nvim-treesitter`)**: The `main` branch of `nvim-treesitter/nvim-treesitter`, kept **lazy** and loaded only when installing, updating, or uninstalling parsers.

- **Module name**: `treesitter` (disable via `disable = { 'treesitter' }`)
- **Plugin**: `nvim-treesitter/nvim-treesitter` (`version = 'main'`)
- **Loaded on**: `:TSInstall`, `:TSUpdate`, `:TSUninstall`, `:TSLog`, or automatically when a parser needs to be installed
- **Build hook**: `:TSUpdate` (runs automatically after plugin install/update)

## Default Parsers (`ensure_installed`)

On `User VeryLazy`, Basalt checks for any missing parsers from `treesitter.ensure_installed` and installs them in the background:

```lua
ensure_installed = {
  'bash', 'diff', 'json', 'lua', 'markdown', 'markdown_inline',
  'query', 'regex', 'toml', 'vim', 'vimdoc', 'yaml',
}
```

Enabling any [Language Extra](/extras/languages/) automatically appends that language's parsers to `ensure_installed`.

## Automatic Behaviors

- **Auto-install (`auto_install = true`)**: The first time you open a filetype whose parser isn't installed yet, Basalt checks if `nvim-treesitter` provides it, installs it in the background, and attaches highlighting as soon as the build finishes.
- **Large-file guard**: Buffers with `buftype ~= ''` or files larger than **1 MiB** (`1024 * 1024` bytes) are skipped to keep editing fast on huge logs or generated files.
- **Treesitter folds (`folds = true`)**: When a parser attaches, Basalt sets `foldmethod = 'expr'` and `foldexpr = 'v:lua.vim.treesitter.foldexpr()'` on windows showing that buffer. Combined with `foldlevelstart = 99`, folds start open by default.
- **Experimental indentation (`indent = false`)**: Disabled by default because `nvim-treesitter`'s `indentexpr()` is experimental. Set `treesitter = { indent = true }` in `lua/user/init.lua` to opt in.

## Requirements for Installing Parsers

Building parsers requires:
- The `tree-sitter` CLI executable on `$PATH`
- A C compiler (`cc`, `clang`, or `gcc`)

If `tree-sitter` is missing, Basalt prints a one-time warning and continues using any parsers already bundled with Neovim. Run `:checkhealth basalt` to verify both tools.

For recipes on adding parsers and troubleshooting, see the [Adding Treesitter Parsers cookbook](/cookbooks/treesitter/).
