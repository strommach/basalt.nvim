---
title: Adding & Overriding Plugins
description: Cookbook for adding new plugins, lazy-loading them, overriding core plugins, and running build hooks with basalt.pack.
---

Basalt uses Neovim 0.12's built-in `vim.pack` wrapped by `basalt.pack` for declarative lazy loading.

## Where to Put Plugin Specs

You have two options (and can use both together):

1. **Separate files in `lua/user/plugins/*.lua`** (recommended) — Every `.lua` file in `lua/user/plugins/` is automatically discovered at startup. Each file can return a single spec table or a list of spec tables.
2. **Inline in `lua/user/init.lua`** — Add specs to the `plugins = { ... }` list.

## Basic Recipe: Add a Lazy-Loaded Plugin

Create `lua/user/plugins/surround.lua`:

```lua
return {
  src = 'kylechui/nvim-surround',
  event = 'VeryLazy',
  opts = {},
}
```

Restart Neovim — `vim.pack` automatically clones `nvim-surround`, and `basalt.pack` loads it on `VeryLazy` and calls `require('nvim-surround').setup({})`.

:::tip
`src` accepts GitHub shorthand (`'owner/repo'`) or any full git URL (`'https://codeberg.org/...'`). You can also put it in positional slot `[1]` (`{ 'kylechui/nvim-surround', event = 'VeryLazy', opts = {} }`).
:::

## Triggering Plugins Lazily

Any plugin with `event`, `ft`, `cmd`, or `keys` is automatically lazy (you don't need `lazy = true`). A plugin with **no triggers** and `lazy` unset loads at startup.

### Load on Keymap (`keys`)

```lua
-- lua/user/plugins/flash.lua
return {
  src = 'folke/flash.nvim',
  keys = {
    {
      's',
      function() require('flash').jump() end,
      mode = { 'n', 'x', 'o' },
      desc = 'Flash jump',
    },
    {
      'S',
      function() require('flash').treesitter() end,
      mode = { 'n', 'x', 'o' },
      desc = 'Flash Treesitter',
    },
  },
  opts = {},
}
```

### Load on Command (`cmd`)

```lua
-- lua/user/plugins/trouble.lua
return {
  src = 'folke/trouble.nvim',
  cmd = 'Trouble',
  keys = {
    { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
  },
  opts = {},
}
```

### Load on Filetype (`ft`)

```lua
-- lua/user/plugins/markdown.lua
return {
  src = 'MeanderingProgrammer/render-markdown.nvim',
  ft = { 'markdown' },
  dependencies = { 'nvim-treesitter/nvim-treesitter' },
  opts = {},
}
```

### Load on Event (`event`)

Supports any Neovim autocmd event (with optional pattern) plus `'VeryLazy'`:

```lua
-- lua/user/plugins/autopairs.lua
return {
  src = 'windwp/nvim-autopairs',
  event = 'InsertEnter',
  opts = {},
}
```

### Load Automatically on `require()`

`basalt.pack` registers a `package.loaders` hook. If a plugin has `lazy = true` (like a library plugin such as `plenary.nvim` or `mini.icons`), it loads automatically the first time any Lua code calls `require('plenary...')`.

## Overriding a Core Plugin or Extra

Register a spec with the **same `src` or `name`**. `basalt.pack` merges your spec on top of the core spec:
- `opts` tables are **deep-merged**.
- Other fields (`keys`, `event`, `cmd`, `config`, `enabled`) replace the earlier value.

```lua
-- lua/user/plugins/oil.lua
return {
  src = 'stevearc/oil.nvim',
  opts = {
    view_options = { show_hidden = false },
  },
}
```

## Plugins with Dependencies & Build Hooks

```lua
-- lua/user/plugins/telescope.lua
return {
  src = 'nvim-telescope/telescope-fzf-native.nvim',
  lazy = true,
  build = 'make',
}
```

`build` supports:
- A `:ExCommand` string (e.g. `':TSUpdate'`, `':MasonUpdate'`)
- A shell command string run inside the plugin directory (e.g. `'make'`)
- A Lua `function(spec)`

Build hooks run automatically via Neovim's `PackChanged` autocmd on plugin install and update.

## Pinning Versions

Pass `version` straight through to `vim.pack`:

```lua
return {
  src = 'saghen/blink.cmp',
  version = vim.version.range('1.*'), -- or a branch/tag/commit string like 'main' or 'v1.0.0'
  event = 'InsertEnter',
  opts = {},
}
```

## Multiple Plugins in One File

Return a list of spec tables:

```lua
-- lua/user/plugins/editing.lua
return {
  { src = 'kylechui/nvim-surround', event = 'VeryLazy', opts = {} },
  { src = 'windwp/nvim-autopairs', event = 'InsertEnter', opts = {} },
  { src = 'folke/which-key.nvim', event = 'VeryLazy', opts = {} },
}
```

## Virtual Modules (No Git Repo)

Omit `src` and provide `name` to create a lazy-loaded local config module:

```lua
return {
  name = 'user.my-feature',
  event = 'VeryLazy',
  config = function()
    -- runs once after UIEnter
  end,
}
```

See the full [Plugin Spec Reference](/reference/pack-spec/) for every field and lifecycle detail.
