---
title: Plugin Spec (basalt.pack)
description: Complete specification reference for basalt.pack plugin specs, lazy-loading triggers, events, and lockfiles.
---

`basalt.pack` (`lua/basalt/pack.lua`) is Basalt's lightweight lazy-loading layer built directly on top of Neovim 0.12's `vim.pack`.

## Spec Fields

Every field is optional except `src` or `name` (at least one must be present).

| Field | Type | Description |
|---|---|---|
| `src` (or `[1]`) | `string` | GitHub shorthand `'owner/repo'` or any full git URL. Omit for a local virtual module. |
| `name` | `string` | Plugin name; defaults to the repository name derived from `src`. |
| `version` | `string \| vim.VersionRange` | Passed to `vim.pack` (branch, tag, commit hash, or `vim.version.range('1.*')`). |
| `enabled` | `boolean \| fun(): boolean` | Whether the plugin is installed and registered. Defaults to `true`. |
| `lazy` | `boolean` | If `true`, loads only via triggers, dependencies, or `require()`. Automatically implied whenever `event`, `ft`, `cmd`, or `keys` is set. |
| `event` | `string \| string[]` | Autocmd event(s) with optional pattern, e.g. `'BufReadPre'`, `'BufReadPost *.lua'`, or `'VeryLazy'`. |
| `ft` | `string \| string[]` | Filetype(s) that trigger loading via `FileType` autocmd. |
| `cmd` | `string \| string[]` | User command(s) stubbed with tab-completion support that load the plugin and re-execute the command. |
| `keys` | `table[]` | List of keymap specs `{ lhs, rhs?, mode = 'n', desc = ..., ... }`. Stubbed until first press, then replaced with real mappings and re-fed via `nvim_feedkeys`. |
| `dependencies` | `(string \| table)[]` | Plugins loaded before this plugin. `'owner/repo'` or spec tables are also registered lazily; bare names (like `'mini.icons'`) are optional and skipped if not registered. |
| `init` | `fun(spec)` | Runs synchronously at startup before loading (for globals, `PATH`, or lightweight lazy hooks). |
| `opts` | `table` | Passed to `require(main).setup(opts)`. Deep-merged when multiple specs register the same plugin. |
| `main` | `string` | Module name used by `opts` / `config = true`. Defaults to `name` with leading `nvim-` and trailing `.nvim`/`.lua` stripped. |
| `config` | `fun(spec, opts) \| boolean` | Runs after `vim.cmd.packadd(p.name)`. If `true` or `opts ~= nil`, calls `require(main).setup(opts or {})`. |
| `build` | `string \| fun(spec)` | Runs on `PackChanged` (`install` / `update`). Accepts `':ExCmd'`, a shell command string (run with `cwd = p.path`), or a Lua function. |

## Loading Lifecycle

1. **Collect**: Core modules (`lsp`, `completion`, `treesitter`, `picker`, `explorer`, skipping any in `config.disable`) → `config.plugins` (extras then user inline specs) → `lua/user/plugins/*.lua`.
2. **Install**: Enabled remote plugins are passed to `vim.pack.add(remote, { confirm = false, load = ... })`. `vim.pack` installs them without adding them to `runtimepath` yet — `basalt.pack` records each plugin's `p.path`.
3. **`lazy_require`**: A `package.loaders` entry is installed so calling `require('<mod>')` automatically loads the lazy plugin whose `lua/` directory provides `<mod>`.
4. **Init & Triggers**: Every enabled plugin's `init(p)` runs, then triggers (`event`, `ft`, `cmd`, `keys`) are armed. Plugins with no triggers and `lazy ~= true` load immediately (`startup`).
5. **Event Replay**: When an `event` or `ft` triggers a plugin load, `basalt.pack` replays that event for any new augroups the plugin created so its own autocmds see the triggering buffer/event.
6. **`VeryLazy`**: After `UIEnter`, Basalt schedules `User` event with pattern `VeryLazy`.

## Custom User Events

- `User VeryLazy` — Fired once via `vim.schedule` after `UIEnter`.
- `User BasaltLoad` — Fired after every plugin finishes loading, with `ev.data = plugin_name`.

## Lockfiles

- `basalt-lock.json` (tracked in git) stores pinned revisions for Basalt's core plugins.
- On first launch, if `nvim-pack-lock.json` does not exist, Basalt copies `basalt-lock.json` to `nvim-pack-lock.json` before calling `vim.pack.add()`.
- Maintainers can refresh `basalt-lock.json` from `nvim-pack-lock.json` with `:Basalt lock`.
