---
title: Profiling & Performance
description: How to measure Basalt's startup time, enforce the 30 ms budget, and keep personal plugins fast.
---

Basalt enforces a **< 30 ms** startup budget. When you add your own plugins or extras, you have built-in tools to make sure startup stays snappy.

## 1. Inspect Plugin Load Times (`:Basalt profile`)

Inside Neovim, run `:Basalt profile` (or simply `:Basalt`):

```text
Basalt plugins: 8 registered, 1.84 ms spent loading

   0.92 ms  fzf-lua                      keys <leader><space>
   0.54 ms  nvim-lspconfig               event BufReadPre
   0.23 ms  gitsigns.nvim                event BufReadPre
   0.15 ms  basalt.treesitter            startup
  not loaded  basalt.completion
  not loaded  conform.nvim
  not loaded  mason.nvim
  not loaded  nvim-treesitter
  not loaded  oil.nvim
```

Look for any plugin whose reason says `startup` — unless it is a colorscheme or an intentionally tiny virtual module, it should almost always have a lazy trigger (`event`, `ft`, `cmd`, `keys`, or `lazy = true`).

## 2. Benchmark Startup Time (`./bench/startup.sh`)

Run the included benchmark script from `~/.config/nvim`:

```bash
./bench/startup.sh
```

Or pass a custom budget in milliseconds:

```bash
./bench/startup.sh 25
```

What `./bench/startup.sh` does:
1. Isolates config to the repository while reusing your installed plugins in `XDG_DATA_HOME`.
2. Warms Neovim's `vim.loader` Lua bytecode cache.
3. Captures `nvim --headless --startuptime` and prints the top 15 slowest startup steps.
4. If [`hyperfine`](https://github.com/sharkdp/hyperfine) is installed, runs 3 warmups + 20 timed runs and checks the mean against the 30 ms budget (otherwise checks the single-run `--startuptime` total).

## 3. Rules for Staying Under 30 ms

1. **Always give plugins a trigger.** A spec with no `event`, `ft`, `cmd`, `keys`, and without `lazy = true` loads eagerly on startup.
2. **Use `event = 'VeryLazy'` for UI/editing polish** (like `nvim-surround`, `which-key.nvim`, `mini.ai`) so they load right after the first frame is drawn.
3. **Never `require()` heavy plugins inside `lua/user/init.lua` or `after`.** Calling `require('fzf-lua')` during startup triggers `basalt.pack`'s `lazy_require` loader and forces the plugin to load immediately. Wrap calls in closures inside keymaps or autocmds instead:
   ```lua
   -- Good: loads on keypress
   vim.keymap.set('n', '<leader>fz', function()
     require('fzf-lua').zoxide()
   end, { desc = 'Zoxide' })

   -- Bad: loads fzf-lua eagerly at startup
   local fzf = require('fzf-lua')
   vim.keymap.set('n', '<leader>fz', fzf.zoxide)
   ```
4. **Keep `init()` functions tiny.** `init(spec)` runs synchronously at startup for every enabled plugin. Only use it for setting `vim.g.*` globals, adjusting `vim.env.PATH`, or registering lightweight lazy hooks (like `mason` and `oil.nvim` do).
5. **Don't set `vim.o.clipboard` eagerly.** Let Basalt's `clipboard = 'unnamedplus'` option handle it — Basalt defers it inside `vim.schedule()` to avoid clipboard provider probing during boot.
