---
title: Migrating from LazyVim
description: A practical, side-by-side guide to moving your Neovim configuration, plugins, LSPs, extras, and keymaps from LazyVim to Basalt.
---

If you're coming from **LazyVim**, Basalt will feel immediately familiar — `basalt.pack` uses a lazy-loading spec format inspired by `lazy.nvim`, `<Space>` is `<leader>`, and many keymaps match or stay close to LazyVim defaults.

The big shift is **minimalism and Neovim 0.12 built-ins**: instead of 30+ plugins managed by `lazy.nvim`, Basalt ships with 4 lazy external plugins on top of `vim.pack`, native LSP, native completion, and native Treesitter.

## Mental Model & File Structure

| LazyVim | Basalt | Notes |
|---|---|---|
| `lazy.nvim` (`:Lazy`) | Built-in `vim.pack` + `basalt.pack` (`:Basalt`) | Declarative specs, zero plugin-manager bootstrap |
| `lua/config/options.lua` | `options = { ... }` in `lua/user/init.lua` | Applied after Basalt defaults |
| `lua/config/keymaps.lua` | `after = function()` (or `require('user.keymaps')`) | Runs at the end of `basalt.setup()` |
| `lua/config/autocmds.lua` | `after = function()` (or `require('user.autocmds')`) | Same standard `vim.api.nvim_create_autocmd` |
| `lua/config/lazy.lua` | `lua/user/init.lua` | Central config table + `extras = { ... }` |
| `lua/plugins/*.lua` | `lua/user/plugins/*.lua` | Auto-discovered; gitignored so `git pull` stays clean |
| `lazyvim.json` / `:LazyExtras` | `extras = { ... }` in `lua/user/init.lua` | Opt-in tool & language extras |
| `lazy-lock.json` | `nvim-pack-lock.json` (seeded from `basalt-lock.json`) | Managed natively by `vim.pack` |

## Feature & Plugin Equivalents

| Feature | LazyVim Default | Basalt Default / Equivalent |
|---|---|---|
| Fuzzy finder | `fzf-lua` / `snacks.picker` / `telescope` | `fzf-lua` (built-in core module `picker`) |
| File explorer | `neo-tree.nvim` / `snacks.explorer` | `oil.nvim` (core module `explorer`; disable if you prefer `neo-tree`) |
| Completion | `blink.cmp` / `nvim-cmp` | Native `vim.lsp.completion` + `'autocomplete'`, or enable `extras = { 'blink' }` |
| LSP setup | `nvim-lspconfig` + `mason-lspconfig` | Native `vim.lsp.config`/`vim.lsp.enable` + 29 auto-detected servers; opt-in `mason` extra |
| Formatting | `conform.nvim` | LSP format by default, or enable `extras = { 'conform' }` |
| Git signs | `gitsigns.nvim` | Enable `extras = { 'gitsigns' }` |
| Icons | `mini.icons` | Plain Unicode by default; enable `extras = { 'icons' }` for `mini.icons` |
| Debugging | `nvim-dap` extra | Enable `extras = { 'dap' }` |
| Colorscheme | `tokyonight.nvim` | Built-in `basalt` dark theme (or install `tokyonight.nvim` in `lua/user/plugins/`) |
| Statusline / Tabline / UI | `lualine`, `bufferline`, `noice`, `snacks` | Intentionally omitted (native Neovim UI); add any you miss as plugins |
| Keymap hints | `which-key.nvim` | Optional — add `folke/which-key.nvim` in `lua/user/plugins/` if desired |

## Translating `lazy.nvim` Plugin Specs to `basalt.pack`

Most `lazy.nvim` specs work with almost no changes! Here is what maps directly and what differs:

| `lazy.nvim` field | `basalt.pack` equivalent | Notes |
|---|---|---|
| `{ 'owner/repo', ... }` | `{ src = 'owner/repo', ... }` (or `{ 'owner/repo', ... }`) | Both positional `[1]` and `src =` work |
| `name` | `name` | Defaults to repo name |
| `branch` / `tag` / `commit` / `version` | `version` | Passed directly to `vim.pack` (string or `vim.version.range()`) |
| `enabled` / `cond` | `enabled` | `boolean \| fun(): boolean` (`cond` is not used) |
| `lazy` | `lazy` | Automatically implied whenever `event`, `ft`, `cmd`, or `keys` is set |
| `event = 'LazyFile'` | `event = { 'BufReadPre', 'BufNewFile' }` | Basalt uses standard Neovim events + `'VeryLazy'` |
| `event = 'VeryLazy'` | `event = 'VeryLazy'` | Supported directly |
| `ft`, `cmd`, `keys` | `ft`, `cmd`, `keys` | Same syntax (`keys` items: `{ lhs, rhs, mode = ..., desc = ... }`) |
| `dependencies` | `dependencies` | Accepts `'owner/repo'`, spec tables, or bare optional names |
| `opts` (table) | `opts` (table) | Deep-merged across specs (note: `opts` as a function is not supported — use `config = function(spec, opts)` instead) |
| `main` | `main` | Module name for `.setup(opts)` |
| `init`, `config`, `build` | `init`, `config`, `build` | Same behavior (`build` supports `':Cmd'`, shell string, or function) |
| `priority` | *(not needed)* | Core loads first; plugin order follows `lua/user/plugins/` |

### Example: Before (LazyVim) → After (Basalt)

**LazyVim (`lua/plugins/editing.lua`):**

```lua
return {
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {},
    keys = {
      { 's', mode = { 'n', 'x', 'o' }, function() require('flash').jump() end, desc = 'Flash' },
    },
  },
  {
    'neovim/nvim-lspconfig',
    opts = {
      inlay_hints = { enabled = true },
      servers = {
        gopls = {
          settings = { gopls = { staticcheck = true } },
        },
      },
    },
  },
  {
    'stevearc/conform.nvim',
    opts = {
      formatters_by_ft = { lua = { 'stylua' } },
    },
  },
}
```

**Basalt (`lua/user/init.lua` + `lua/user/plugins/flash.lua`):**

```lua
-- lua/user/init.lua
return {
  extras = { 'mason', 'conform', 'gitsigns', 'icons', 'blink', 'lang.go', 'lang.lua' },
  lsp = {
    inlay_hints = true,
    format_on_save = true,
    servers = {
      gopls = {
        settings = { gopls = { staticcheck = true } },
      },
    },
  },
  formatters = {
    lua = { 'stylua' },
  },
}
```

```lua
-- lua/user/plugins/flash.lua
return {
  src = 'folke/flash.nvim',
  event = 'VeryLazy',
  opts = {},
  keys = {
    { 's', function() require('flash').jump() end, mode = { 'n', 'x', 'o' }, desc = 'Flash' },
  },
}
```

## Keymap Differences to Know

Most muscle-memory keymaps carry straight over (`<leader><space>`, `<leader>/`, `<leader>,`, `<leader>ff`, `<leader>fg`, `<leader>fb`, `<leader>e`, `<leader>ca`, `<leader>cr`, `<leader>cf`, `<leader>bd`, `<leader>bo`, `<C-h/j/k/l>`, `<leader>-`, `<leader>|`, `]h`/`[h`, `<leader>uw`/`us`/`un`/`ud`/`uh`).

A few notable differences:

| Action | LazyVim | Basalt |
|---|---|---|
| Explorer | `<leader>e` opens sidebar tree | `<leader>e` toggles floating `oil.nvim`; `-` opens parent dir |
| Plugin manager | `:Lazy` (`<leader>l`) | `:Basalt profile` / `:Basalt update` / `:Basalt status` |
| Goto references / impl / type | `gr` / `gI` / `gy` | Neovim 0.12 defaults: `grr` / `gri` / `grt` (and `<leader>fR` in `fzf-lua`) |
| Document / workspace symbols | `<leader>ss` / `<leader>sS` | `<leader>fs` / `<leader>fS` |
| Search help / keymaps / commands | `<leader>sh` / `<leader>sk` / `<leader>sC` | `<leader>fh` / `<leader>fk` / `<leader>fc` |
| Buffer switching | `H` / `L` (`bufferline`) | Neovim 0.12 defaults `[b` / `]b`, or `<leader>,` (`fzf-lua` buffers) |

## Step-by-Step Migration Checklist

1. **Back up** `~/.config/nvim` and `~/.local/share/nvim`.
2. **Clone Basalt** to `~/.config/nvim` and run `nvim` once to install core plugins.
3. **Copy `user.example/`** to `lua/user/`.
4. **Enable the extras you want** in `lua/user/init.lua` — if you want a LazyVim-like experience right away, start with:
   ```lua
   extras = { 'mason', 'conform', 'blink', 'gitsigns', 'icons' },
   ```
   plus any language extras (`lang.lua`, `lang.go`, `lang.rust`, `lang.python`, `lang.typescript`).
5. **Move your LSP server settings** from LazyVim's `nvim-lspconfig` spec into `lsp.servers` in `lua/user/init.lua`.
6. **Move your Treesitter parsers** into `treesitter.ensure_installed` (or rely on `auto_install = true`).
7. **Port only the plugins you actively use** into `lua/user/plugins/*.lua`, replacing `event = 'LazyFile'` with `event = { 'BufReadPre', 'BufNewFile' }` and `branch`/`tag` with `version`.
8. **Run `:checkhealth basalt` and `./bench/startup.sh`** to verify everything is healthy and still under 30 ms.
