---
title: Custom Keymaps & Autocmds
description: How to add, override, or delete keymaps and register personal autocmds without touching Basalt core files.
---

Because `lua/user/init.lua` supports an `after = function(config)` hook that runs at the very end of `basalt.setup()`, you have a clean place to add custom keymaps, autocmds, and user commands.

## Adding Keymaps & Autocmds

For a small number of customizations, put them directly in `after` inside `lua/user/init.lua`:

```lua
-- lua/user/init.lua
return {
  after = function()
    local map = vim.keymap.set

    -- Save with Ctrl-s
    map({ 'n', 'i', 'x' }, '<C-s>', '<cmd>w<cr><esc>', { desc = 'Save file' })

    -- Center screen when jumping through search results
    map('n', 'n', 'nzzzv', { desc = 'Next search result (centered)' })
    map('n', 'N', 'Nzzzv', { desc = 'Previous search result (centered)' })

    -- Remove a Basalt default keymap
    pcall(vim.keymap.del, 'n', '<leader>q')
  end,
}
```

## Organizing Larger Personal Configs

As your configuration grows, split it into modules under `lua/user/` and require them from `after`:

```lua
-- lua/user/init.lua
return {
  extras = { 'mason', 'conform', 'gitsigns' },
  after = function()
    require('user.keymaps')
    require('user.autocmds')
  end,
}
```

```lua
-- lua/user/autocmds.lua
local group = vim.api.nvim_create_augroup('user.autocmds', { clear = true })

-- Wrap and enable spellcheck in prose filetypes
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = { 'gitcommit', 'markdown', 'text' },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})
```

## Adding Buffer-Local LSP Keymaps

Attach your own `LspAttach` autocmd in `lua/user/autocmds.lua` — it runs alongside Basalt's built-in `LspAttach` handler:

```lua
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user.lsp', { clear = true }),
  callback = function(ev)
    vim.keymap.set('n', 'K', function()
      vim.lsp.buf.hover({ border = 'rounded' })
    end, { buffer = ev.buf, desc = 'Hover docs' })
  end,
})
```

## Changing `<leader>` or `<localleader>`

Set them at the top level of `lua/user/init.lua` (they are applied before `basalt.keymaps` and `basalt.pack` run):

```lua
return {
  leader = ',',
  localleader = '\\',
}
```

## Running Code Only After a Specific Plugin Loads

`basalt.pack` fires a `User` autocmd with pattern `BasaltLoad` and `ev.data = plugin_name` whenever a plugin finishes loading:

```lua
vim.api.nvim_create_autocmd('User', {
  pattern = 'BasaltLoad',
  callback = function(ev)
    if ev.data == 'fzf-lua' then
      -- runs right after fzf-lua loads
    end
  end,
})
```
