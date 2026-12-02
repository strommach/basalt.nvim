---
title: Adding Treesitter Parsers
description: How to install Treesitter parsers, configure ensure_installed and auto_install, enable indentation, and troubleshoot builds.
---

Basalt uses Neovim 0.12's native `vim.treesitter` for syntax highlighting and folding, and lazy-loads `nvim-treesitter` (`main` branch) whenever parsers need to be installed or updated.

## Prerequisites

Compiling parsers requires two tools on `$PATH`:

1. **`tree-sitter` CLI** — e.g. `brew install tree-sitter-cli` (macOS), `cargo install tree-sitter-cli`, or your Linux package manager.
2. **A C compiler** — `cc`, `clang`, or `gcc` (on macOS, `xcode-select --install`).

Verify both with `:checkhealth basalt`.

## 1. Automatic Installation on First Open (`auto_install`)

By default, `treesitter.auto_install = true`. Whenever you open a file whose filetype has a parser available in `nvim-treesitter`, Basalt installs it in the background and enables highlighting automatically once the build finishes.

## 2. Pre-Installing Parsers (`ensure_installed`)

To guarantee a set of parsers is always installed (on `VeryLazy`), configure `treesitter.ensure_installed` in `lua/user/init.lua`:

```lua
return {
  treesitter = {
    ensure_installed = {
      'bash', 'diff', 'json', 'lua', 'markdown', 'markdown_inline',
      'query', 'regex', 'toml', 'vim', 'vimdoc', 'yaml',
      -- Your additions:
      'dockerfile', 'graphql', 'sql', 'zig',
    },
  },
}
```

:::caution
Because Basalt replaces lists during config merge, setting `treesitter.ensure_installed` in `lua/user/init.lua` **replaces** the default list. Include the default parsers if you still want them, or use a [Language Extra](/extras/languages/) (extras *append* to `ensure_installed`).
:::

## 3. Installing or Updating Manually

You can run `nvim-treesitter` commands at any time (they lazy-load `nvim-treesitter` on demand):

```vim
:TSInstall zig dockerfile sql
:TSUpdate
:TSUninstall zig
:TSLog
```

## 4. Enabling Treesitter Indentation or Disabling Folds

In `lua/user/init.lua`:

```lua
return {
  treesitter = {
    -- Disable Treesitter-based folding (enabled by default):
    folds = false,
    -- Opt in to experimental nvim-treesitter indentation:
    indent = true,
  },
}
```

## 5. Mapping a Custom Filetype to an Existing Parser

If you work with a custom file extension (e.g. `.mdx` or `.tfvars`), register the filetype and map it to a parser in `after` inside `lua/user/init.lua`:

```lua
return {
  after = function()
    vim.filetype.add({
      extension = {
        mdx = 'mdx',
      },
    })
    vim.treesitter.language.register('markdown', 'mdx')
  end,
}
```

## 6. Adding Treesitter Textobjects

Want textobjects like `af` (around function) or `ic` (inside class)? Add `nvim-treesitter-textobjects` (`main` branch) in `lua/user/plugins/treesitter-textobjects.lua`:

```lua
return {
  src = 'nvim-treesitter/nvim-treesitter-textobjects',
  version = 'main',
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    select = { lookahead = true },
  },
  config = function(_, opts)
    require('nvim-treesitter-textobjects').setup(opts)
    local select = require('nvim-treesitter-textobjects.select')
    vim.keymap.set({ 'x', 'o' }, 'af', function()
      select.select_textobject('@function.outer', 'textobjects')
    end, { desc = 'Around function' })
    vim.keymap.set({ 'x', 'o' }, 'if', function()
      select.select_textobject('@function.inner', 'textobjects')
    end, { desc = 'Inside function' })
  end,
}
```

## Troubleshooting

- **Highlighting doesn't turn on for a large file**: Basalt intentionally skips Treesitter on files larger than **1 MiB** (`MAX_FILESIZE = 1024 * 1024`).
- **"tree-sitter CLI not found" warning**: Install `tree-sitter-cli` and verify with `:checkhealth basalt`.
- **Inspecting active highlights**: Run `:Inspect` under the cursor or `:InspectTree` to view the syntax tree.
