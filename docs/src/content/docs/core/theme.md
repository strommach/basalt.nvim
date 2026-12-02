---
title: Basalt Colorscheme
description: The built-in volcanic dark colorscheme with obsidian surfaces, warm ash text, and mineral accents.
---

Basalt ships with its own zero-dependency dark colorscheme (`colors/basalt.lua` and `lua/basalt/theme/`), loaded at startup with `termguicolors = true` and `background = 'dark'`.

## Color Palette

Defined in `lua/basalt/theme/palette.lua`:

### Surfaces

| Token | Hex | Role |
|---|---|---|
| `bg0` | <span class="basalt-swatch" style="background:#121316"></span>`#121316` | Obsidian — floats, darker chrome |
| `bg1` | <span class="basalt-swatch" style="background:#17191d"></span>`#17191d` | Primary editor background |
| `bg2` | <span class="basalt-swatch" style="background:#1e2127"></span>`#1e2127` | Elevated surface — statusline, cursorline, popup menu |
| `bg3` | <span class="basalt-swatch" style="background:#282c34"></span>`#282c34` | Visual selection, active accents |
| `bg4` | <span class="basalt-swatch" style="background:#363b47"></span>`#363b47` | Borders, indent guides, inactive selection |

### Foregrounds

| Token | Hex | Role |
|---|---|---|
| `fg0` | <span class="basalt-swatch" style="background:#e6e4de"></span>`#e6e4de` | Bright ash — primary text |
| `fg1` | <span class="basalt-swatch" style="background:#c5c3bc"></span>`#c5c3bc` | Secondary text |
| `fg2` | <span class="basalt-swatch" style="background:#8c909c"></span>`#8c909c` | Muted labels, line numbers |
| `fg3` | <span class="basalt-swatch" style="background:#5d6370"></span>`#5d6370` | Comments, non-text |

### Mineral & Ember Accents

| Token | Hex | Role |
|---|---|---|
| `red` | <span class="basalt-swatch" style="background:#e06c75"></span>`#e06c75` | Errors, deletions (coral) |
| `orange` | <span class="basalt-swatch" style="background:#d99162"></span>`#d99162` | Constants, numbers (ember) |
| `yellow` | <span class="basalt-swatch" style="background:#e0bc75"></span>`#e0bc75` | Warnings, types (pyrite) |
| `green` | <span class="basalt-swatch" style="background:#8fb573"></span>`#8fb573` | Strings, additions (lichen/moss) |
| `cyan` | <span class="basalt-swatch" style="background:#70b3b3"></span>`#70b3b3` | Hints, escapes (mineral teal) |
| `blue` | <span class="basalt-swatch" style="background:#7aa2d4"></span>`#7aa2d4` | Functions, info (slate blue) |
| `purple` | <span class="basalt-swatch" style="background:#b392d4"></span>`#b392d4` | Keywords (amethyst) |

### Tinted Backgrounds

| Token | Hex | Role |
|---|---|---|
| `diff_add` | <span class="basalt-swatch" style="background:#1f2d22"></span>`#1f2d22` | Diff additions |
| `diff_change` | <span class="basalt-swatch" style="background:#202938"></span>`#202938` | Diff changes |
| `diff_delete` | <span class="basalt-swatch" style="background:#312024"></span>`#312024` | Diff deletions |
| `diff_text` | <span class="basalt-swatch" style="background:#2b3a52"></span>`#2b3a52` | Diff inline text |
| `diag_err` | <span class="basalt-swatch" style="background:#2d1e22"></span>`#2d1e22` | Error virtual/line tint |
| `diag_warn` | <span class="basalt-swatch" style="background:#2d271c"></span>`#2d271c` | Warning tint |
| `diag_info` | <span class="basalt-swatch" style="background:#1d2733"></span>`#1d2733` | Info tint |
| `diag_hint` | <span class="basalt-swatch" style="background:#1c2b2c"></span>`#1c2b2c` | Hint tint |
| `search` | <span class="basalt-swatch" style="background:#3d3523"></span>`#3d3523` | Search match |
| `inc_search` | <span class="basalt-swatch" style="background:#d99162"></span>`#d99162` | Incremental search |

The theme also sets all 16 ANSI `vim.g.terminal_color_0..15` values to match the palette.

## Switching to Another Colorscheme

For any built-in Neovim colorscheme (like `habamax`, `retrobox`, or `lunaperche`), set `colorscheme` in `lua/user/init.lua`:

```lua
-- lua/user/init.lua
return {
  colorscheme = 'retrobox',
}
```

Because `vim.cmd.colorscheme(config.colorscheme)` runs **before** `basalt.pack.setup(config)` during startup, plugin-provided colorschemes should be activated inside their plugin `config` function:

```lua
-- lua/user/plugins/colorscheme.lua
return {
  src = 'folke/tokyonight.nvim',
  opts = { style = 'night' },
  config = function(_, opts)
    require('tokyonight').setup(opts)
    vim.cmd.colorscheme('tokyonight-night')
  end,
}
```
