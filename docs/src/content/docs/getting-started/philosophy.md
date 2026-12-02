---
title: Philosophy & Architecture
description: How Basalt stays under 30 ms at startup by leaning on Neovim 0.12 built-ins and zero eager plugins.
---

Basalt is designed around four core principles:

1. **Built-ins first.** Neovim 0.12 ships with features that used to require heavy plugin ecosystems: `vim.pack`, `vim.lsp.config` / `vim.lsp.enable`, `vim.lsp.completion`, `vim.snippet`, `vim.treesitter`, and `vim.loader`. Basalt uses them directly instead of wrapping them in third-party frameworks.
2. **Zero eager plugins.** Nothing external runs on the startup hot path. Every plugin loads only when triggered by an event, filetype, command, keymap, or `require()`.
3. **Clean updates.** Your overrides live in `lua/user/` (which is gitignored), so `git pull` never conflicts with personal configuration.
4. **Measured speed.** Startup time is budgeted at **< 30 ms** and verified with `./bench/startup.sh`.

## Startup Lifecycle

When Neovim starts, `init.lua` simply calls `require('basalt').setup()`. Here is the exact boot order in `lua/basalt/init.lua`:

```
init.lua
 └─ basalt.setup()
     ├─ 1. Verify Neovim >= 0.12
     ├─ 2. vim.loader.enable()          (Lua bytecode cache)
     ├─ 3. basalt.config.load()         (defaults + lua/user/init.lua + extras)
     ├─ 4. basalt.core.setup()          (disable unused runtime plugins & providers)
     ├─ 5. basalt.options.setup()       (vim.o + config.options; defer clipboard)
     ├─ 6. basalt.keymaps.setup()       (pure-Neovim keymaps)
     ├─ 7. basalt.autocmds.setup()      (yank highlight, cursor restore, etc.)
     ├─ 8. vim.cmd.colorscheme(...)     (load 'basalt' theme)
     ├─ 9. basalt.pack.setup()          (collect specs, vim.pack.add, arm triggers)
     └─ 10. config.after(config)        (optional user hook)
```

After `UIEnter`, Basalt schedules a `User` autocmd with pattern `VeryLazy` for deferred tasks like installing missing Treesitter parsers or loading `event = 'VeryLazy'` plugins.

## What Basalt Skips at Startup

To keep startup fast, `lua/basalt/core.lua` disables built-in runtime plugins and remote providers that are rarely needed:

- **Disabled runtime plugins**: `gzip`, `tarPlugin`, `zipPlugin`, `tutor_mode_plugin`, `remote_plugins`, `nvim_net_plugin`, `matchit`
- **`netrw`**: disabled (`loaded_netrw = 1`, `loaded_netrwPlugin = 1`) whenever the `explorer` module (`oil.nvim`) is enabled. If you disable `explorer`, `netrw` is automatically kept active.
- **Disabled providers**: `node`, `perl`, `python3`, `ruby` (`g:loaded_<provider>_provider = 0`), avoiding expensive executable probing during boot.
- **Deferred clipboard**: `vim.o.clipboard` is set inside `vim.schedule(...)` because clipboard provider detection (`pbcopy`, `wl-copy`, `xclip`) adds several milliseconds at startup.

## Repository Layout

```text
~/.config/nvim/
├── init.lua                    # Entry point: require('basalt').setup()
├── basalt-lock.json            # Pinned core plugin revisions (tracked in git)
├── nvim-pack-lock.json         # Active vim.pack lockfile (seeded from basalt-lock.json)
├── colors/basalt.lua           # Colorscheme entry point
├── bench/startup.sh            # Startup benchmark enforcing the 30 ms budget
├── user.example/               # Copy to lua/user/ to start customizing
└── lua/
    ├── basalt/
    │   ├── init.lua            # Bootstrap sequence
    │   ├── config.lua          # Defaults + user/extra merge engine
    │   ├── core.lua            # Runtime plugin & provider trimming
    │   ├── options.lua         # Editor options
    │   ├── keymaps.lua         # Plugin-free keymaps
    │   ├── autocmds.lua        # Core autocmds
    │   ├── pack.lua            # Lazy-loading layer on top of vim.pack
    │   ├── commands.lua        # :Basalt subcommands
    │   ├── health.lua          # :checkhealth basalt
    │   ├── util.lua            # Helpers (bufdelete, notify)
    │   ├── theme/              # Basalt dark colorscheme
    │   ├── plugins/            # 5 core modules (lsp, completion, treesitter, picker, explorer)
    │   └── extras/             # Opt-in tool & language extras
    └── user/                   # Your personal config (gitignored)
        ├── init.lua            # Config table overrides
        ├── plugins/*.lua       # Custom plugin specs & core overrides
        └── extras/*.lua        # Your own reusable extras
```
