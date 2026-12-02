# Basalt

A lightweight, minimal Neovim 0.12+ distribution built around native features, lazy loading on top of `vim.pack`, and a hard startup-time budget (< 30 ms).

## Philosophy

- **Built-ins first.** Uses Neovim 0.12's `vim.pack`, `vim.lsp.config`/`vim.lsp.enable`, `vim.lsp.completion`, `vim.snippet`, `vim.treesitter`, and `vim.loader`.
- **Zero eager plugins.** Only options, keymaps, autocmds, and the `basalt` dark colorscheme run at startup. Every plugin loads on demand (event, filetype, command, keymap, or `require()`).
- **Clean updates.** Your overrides live in `lua/user/` (gitignored), so `git pull` never conflicts with personal config.
- **Measured speed.** Run `./bench/startup.sh` to verify startup time against the 30 ms budget.

## Core stack

| Feature | Implementation | Loaded on |
|---|---|---|
| Plugin management | Built-in `vim.pack` + `basalt.pack` lazy layer | — |
| Colorscheme | Custom `basalt` dark theme | startup |
| LSP | `vim.lsp.config` / `vim.lsp.enable` + `nvim-lspconfig` server defs | `BufReadPre` / `BufNewFile` |
| Completion | Native `vim.lsp.completion` + `'autocomplete'` | `InsertEnter` / `LspAttach` |
| Treesitter | Native `vim.treesitter` + `nvim-treesitter` (`main` branch) for installs | `FileType` / `:TSInstall` |
| Fuzzy finder | `fzf-lua` | `<leader>f*`, `<leader><space>`, `:FzfLua`, `vim.ui.select` |
| File explorer | `oil.nvim` (replaces netrw) | `-`, `<leader>e`, `:Oil`, opening a directory |

## Requirements

- **Neovim 0.12+**
- `git`
- `fzf` (for `fzf-lua`; `rg` and `fd` strongly recommended)
- `tree-sitter` CLI and a C compiler (`cc`/`clang`/`gcc`) for installing Treesitter parsers
- Language servers on `$PATH` (or enable the `mason` extra)

## Install

```bash
# Back up any existing config first
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null || true

git clone https://github.com/<you>/basalt ~/.config/nvim
nvim
```

Core plugins install automatically on first launch using the pinned revisions in `basalt-lock.json`. Run `:checkhealth basalt` to verify your environment.

## Customization

Copy the starter template to `lua/user/`:

```bash
cp -r ~/.config/nvim/user.example ~/.config/nvim/lua/user
```

Edit `lua/user/init.lua` to change options, toggle extras, configure LSP servers, or disable any core module:

```lua
return {
  options = { relativenumber = false },
  extras = { 'mason', 'conform', 'gitsigns', 'lang.go', 'lang.rust' },
  disable = {}, -- e.g. { 'explorer' }
  lsp = {
    format_on_save = true,
    servers = {
      lua_ls = { settings = { Lua = { diagnostics = { globals = { 'vim' } } } } },
    },
  },
}
```

Add custom plugins or override core plugin specs in `lua/user/plugins/*.lua`:

```lua
return {
  {
    src = 'kylechui/nvim-surround',
    event = 'VeryLazy',
    opts = {},
  },
}
```

### Opt-in extras

- Tools: `mason`, `conform`, `blink`, `dap`, `gitsigns`, `icons`
- Languages: `lang.lua`, `lang.go`, `lang.rust`, `lang.python`, `lang.typescript`

## Keymaps (highlights)

Leader is `<Space>`. Neovim 0.12 LSP defaults (`grn`, `grr`, `gri`, `grt`, `gra`, `gO`, `K`, `[d`, `]d`) are preserved.

| Key | Action |
|---|---|
| `<leader><space>` / `<leader>ff` | Find files (`fzf-lua`) |
| `<leader>/` / `<leader>fg` | Live grep |
| `<leader>,` / `<leader>fb` | Buffers |
| `<leader>fs` / `<leader>fS` | Document / workspace symbols |
| `-` / `<leader>e` | Parent dir / floating explorer (`oil.nvim`) |
| `gd` / `gD` | Go to definition / declaration |
| `<leader>ca` / `<leader>cr` / `<leader>cf` | Code action / rename / format |
| `<leader>cd` / `<leader>cq` | Line diagnostics / loclist |
| `<leader>bd` / `<leader>bo` | Delete buffer / delete others |
| `<leader>uw` / `us` / `un` / `ud` / `uh` | Toggle wrap / spell / numbers / diagnostics / inlay hints |

## Commands

- `:Basalt profile` — show registered plugins and load times
- `:Basalt update [plugin...]` — update plugins via `vim.pack.update()`
- `:Basalt status` — inspect installed plugins offline
- `:Basalt clean` — remove unused plugins from disk
- `:Basalt load <plugin>` — manually load a lazy plugin
- `:Basalt lock` — (maintainers) update `basalt-lock.json` from `nvim-pack-lock.json`
- `:checkhealth basalt` — verify Neovim version, tools, and plugins

## Benchmarking & testing

```bash
# Headless test suite
TMP_CFG="$(mktemp -d)" && ln -s "$PWD" "$TMP_CFG/nvim"
XDG_CONFIG_HOME="$TMP_CFG" nvim --headless -c 'luafile tests/run.lua' +qa

# Startup benchmark (enforces 30 ms budget)
./bench/startup.sh
```
