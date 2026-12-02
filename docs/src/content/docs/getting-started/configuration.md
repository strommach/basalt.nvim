---
title: Configuration
description: How to configure Basalt via lua/user/init.lua, merge rules, and disabling core modules.
---

All personal configuration lives under `lua/user/` (gitignored). To get started, copy the example directory:

```bash
cp -r ~/.config/nvim/user.example ~/.config/nvim/lua/user
```

## `lua/user/init.lua`

`lua/user/init.lua` returns a Lua table that is deep-merged into `basalt.config.defaults`. Every field is optional:

```lua
return {
  colorscheme = 'basalt',
  leader = ' ',
  localleader = '\\',

  -- Any vim.opt option, applied after Basalt's defaults
  options = {
    relativenumber = false,
    scrolloff = 12,
  },

  -- Set to false to leave clipboard untouched
  clipboard = 'unnamedplus',

  -- Opt-in extras from lua/basalt/extras/ or lua/user/extras/
  extras = {
    'mason',
    'conform',
    'gitsigns',
    'icons',
    'lang.lua',
    'lang.go',
  },

  -- Turn off any core module: 'lsp', 'completion', 'treesitter', 'picker', 'explorer'
  disable = {},

  lsp = {
    auto_detect = true,
    inlay_hints = false,
    format_on_save = false,
    servers = {
      lua_ls = {
        settings = {
          Lua = { diagnostics = { globals = { 'vim' } } },
        },
      },
      pyright = false, -- never enable even if found on $PATH
    },
  },

  completion = {
    autotrigger = true,
    buffer_words = true,
  },

  treesitter = {
    ensure_installed = { 'bash', 'diff', 'json', 'lua', 'markdown', 'markdown_inline', 'query', 'regex', 'toml', 'vim', 'vimdoc', 'yaml' },
    auto_install = true,
    folds = true,
    indent = false,
  },

  -- Passed to require('fzf-lua').setup()
  picker = {},

  -- Passed to require('oil').setup()
  explorer = {},

  -- Formatters per filetype (consumed by the 'conform' extra)
  formatters = {
    lua = { 'stylua' },
  },

  -- Inline plugin specs (you can also use lua/user/plugins/*.lua)
  plugins = {},

  -- Runs at the very end of basalt.setup()
  after = function(config)
    -- Custom keymaps, autocmds, or require('user.keymaps')
  end,
}
```

## Merge Rules

Understanding how Basalt merges configuration tables prevents surprises:

- **Nested tables (maps) are deep-merged.** Setting `lsp = { format_on_save = true }` keeps `lsp.auto_detect = true` and `lsp.inlay_hints = false` intact.
- **Lists are replaced, not concatenated.** Setting `treesitter = { ensure_installed = { 'lua', 'rust' } }` replaces the default `ensure_installed` list. (Extras, however, *append* their `treesitter` parsers to `config.treesitter.ensure_installed`.)
- **User settings win over extras.** If an extra sets `lsp.gopls` settings and you also set `lsp.servers.gopls`, your table is deep-merged on top of the extra's settings. Setting a server to `false` prevents extras or auto-detection from enabling it.
- **User plugin specs come last.** Plugins in `config.plugins` and `lua/user/plugins/*.lua` are registered after core modules and extras, so specifying the same `src` or `name` merges into and overrides the earlier spec.

## Disabling Core Modules

You can disable any of the five built-in core modules by adding its name to `disable`:

```lua
return {
  disable = { 'explorer', 'completion' },
}
```

| Module name | What gets disabled |
|---|---|
| `lsp` | `nvim-lspconfig`, native LSP auto-detection, diagnostics config, `LspAttach` keymaps |
| `completion` | Native `vim.lsp.completion` + `'autocomplete'` setup (automatically disabled if you enable the `blink` extra) |
| `treesitter` | `vim.treesitter` `FileType` autocmd + `nvim-treesitter` plugin |
| `picker` | `fzf-lua`, its keymaps, and the `vim.ui.select` wrapper |
| `explorer` | `oil.nvim` and directory-open autocmd (`netrw` is automatically re-enabled) |

## All Default Configuration Values

| Key | Default | Description |
|---|---|---|
| `colorscheme` | `'basalt'` | Colorscheme loaded at startup |
| `leader` | `' '` | `vim.g.mapleader` |
| `localleader` | `'\\'` | `vim.g.maplocalleader` |
| `options` | `{}` | Table of `vim.opt` overrides |
| `clipboard` | `'unnamedplus'` | Deferred clipboard setting (`false` to skip) |
| `extras` | `{}` | List of extra module names to enable |
| `disable` | `{}` | List of core module names to disable |
| `lsp.auto_detect` | `true` | Auto-enable known LSP servers found on `$PATH` |
| `lsp.servers` | `{}` | Map of `server_name -> config_table \| false` |
| `lsp.inlay_hints` | `false` | Enable inlay hints on `LspAttach` |
| `lsp.format_on_save` | `false` | Format buffers on `BufWritePre` (LSP or `conform`) |
| `completion.autotrigger` | `true` | Trigger LSP completion on every word character |
| `completion.buffer_words` | `true` | Enable `'autocomplete'` in non-LSP buffers |
| `treesitter.ensure_installed` | 12 core parsers | Parsers installed on `VeryLazy` if missing |
| `treesitter.auto_install` | `true` | Auto-install parser on first open of a filetype |
| `treesitter.folds` | `true` | Use `vim.treesitter.foldexpr()` when parser attaches |
| `treesitter.indent` | `false` | Use experimental `nvim-treesitter` `indentexpr()` |
| `picker` | `{}` | Overrides merged into `fzf-lua` setup |
| `explorer` | `{}` | Overrides merged into `oil.nvim` setup |
| `formatters` | `{}` | `filetype -> formatter_list` for `conform` extra |
| `plugins` | `{}` | Extra `basalt.pack` plugin specs |
| `after` | `nil` | `function(config)` called at the end of `basalt.setup()` |
