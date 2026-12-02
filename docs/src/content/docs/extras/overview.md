---
title: How Extras Work
description: Opt-in tool and language bundles in Basalt, and how to write your own reusable extras.
---

Extras are small, opt-in configuration modules that bundle plugins, Treesitter parsers, LSP server configs, and formatters under a single name.

Enable them in `lua/user/init.lua`:

```lua
return {
  extras = {
    -- Tool extras
    'mason',
    'conform',
    'gitsigns',
    'icons',
    -- Language extras
    'lang.lua',
    'lang.go',
    'lang.rust',
  },
}
```

## Available Built-in Extras

- **Tools** ([details](/extras/tools/)): `mason`, `conform`, `blink`, `gitsigns`, `icons`, `dap`
- **Languages** ([details](/extras/languages/)): `lang.lua`, `lang.go`, `lang.rust`, `lang.python`, `lang.typescript`

## How Extras Are Merged

When `basalt.config.load()` processes each entry in `config.extras`, it tries `require('basalt.extras.' .. name)` first and falls back to `require('user.extras.' .. name)`. An extra returns a table with any combination of these keys:

| Field | How Basalt applies it |
|---|---|
| `plugins` | Appended to `config.plugins` (before user plugin specs, so user specs can override them) |
| `treesitter` | Appended to `config.treesitter.ensure_installed` |
| `lsp` | Deep-merged into `config.lsp.servers[server]` unless the user set `server = false`. User settings always win over extra settings. |
| `formatters` | Sets `config.formatters[ft]` if not already defined by the user |
| `setup` | Optional `function(config)` called during config load |

## Writing Your Own Extra

Create a module under `lua/user/extras/` — for example `lua/user/extras/lang/zig.lua`:

```lua
-- lua/user/extras/lang/zig.lua
return {
  treesitter = { 'zig' },
  lsp = {
    zls = {
      settings = {
        zls = { enable_inlay_hints = true },
      },
    },
  },
  formatters = {
    zig = { 'zigfmt' },
  },
}
```

Then enable it in `lua/user/init.lua`:

```lua
return {
  extras = { 'conform', 'lang.zig' },
}
```
