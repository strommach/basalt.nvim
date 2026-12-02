---
title: File Explorer (oil.nvim)
description: Edit the filesystem like a normal Neovim buffer with oil.nvim, replacing netrw.
---

Basalt uses [`stevearc/oil.nvim`](https://github.com/stevearc/oil.nvim) as its file explorer, replacing Neovim's built-in `netrw`. Instead of a permanent sidebar tree, `oil.nvim` opens directories as editable buffers — rename, copy, create, or delete files using normal Vim motions, then save with `:w`.

- **Module name**: `explorer` (disable via `disable = { 'explorer' }`)
- **Plugin**: `stevearc/oil.nvim`
- **Loaded on**: `-`, `<leader>e`, `:Oil`, or opening any directory (e.g. `nvim .` or `:e src/`)
- **Optional dependencies**: `mini.icons`, `nvim-web-devicons`

## Keymaps

### Global Triggers

| Key | Mode | Action |
|---|---|---|
| `-` | `n` | Open parent directory of the current file (`:Oil`) |
| `<leader>e` | `n` | Toggle floating file explorer (`require('oil').toggle_float()`) |

### Inside an Oil Buffer

In addition to `oil.nvim`'s built-in mappings (`<CR>` to open, `-` to go up, `g.` to toggle hidden files, `g?` for help), Basalt sets:

| Key | Action |
|---|---|
| `q` | Close Oil buffer / float |
| `<C-s>` | Open file in a vertical split |
| `<C-r>` | Refresh directory listing |
| `<C-h>` / `<C-l>` | Disabled so Basalt's window navigation (`<C-h/j/k/l>`) keeps working |

## Default Settings & Customization

Basalt configures `oil.nvim` with:
- `default_file_explorer = true`
- `columns = { 'icon' }` when the `icons` extra (or `nvim-web-devicons`) is enabled, otherwise `{}`
- `skip_confirm_for_simple_edits = true`
- `watch_for_changes = false`
- `view_options = { show_hidden = true }`
- `float = { max_width = 0.6, max_height = 0.7 }`

Override any option in `lua/user/init.lua`:

```lua
return {
  explorer = {
    view_options = {
      show_hidden = false,
    },
    float = {
      padding = 2,
      max_width = 0.8,
      max_height = 0.8,
    },
  },
}
```

Or override via a plugin spec in `lua/user/plugins/oil.lua`:

```lua
return {
  src = 'stevearc/oil.nvim',
  opts = {
    view_options = { show_hidden = false },
  },
}
```

## Restoring `netrw` or Using Another Explorer

If you prefer a sidebar tree (like `neo-tree.nvim` or `nvim-tree.lua`) or want plain `netrw`, disable the `explorer` module in `lua/user/init.lua`:

```lua
return {
  disable = { 'explorer' },
}
```

When `explorer` is disabled, `basalt.core` automatically stops disabling `netrw`.
