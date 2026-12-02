---
title: Completion (Native)
description: Zero-plugin autocompletion using Neovim 0.12's vim.lsp.completion, 'autocomplete', and vim.snippet.
---

Basalt provides out-of-the-box autocompletion with **no external plugin**, using Neovim 0.12's native `vim.lsp.completion`, `'autocomplete'`, and `vim.snippet`.

- **Module name**: `completion` (disable via `disable = { 'completion' }`)
- **Plugin**: Virtual module `basalt.completion` (no external repo)
- **Loaded on**: `InsertEnter`, `LspAttach`

## How It Works

1. **In buffers with an LSP client** that supports `textDocument/completion`:
   - Basalt disables buffer-word `'autocomplete'` for that buffer (to avoid duplicate popups) and calls `vim.lsp.completion.enable(true, client.id, buf, { autotrigger = cfg.autotrigger })`.
   - When `completion.autotrigger = true` (the default), Basalt adds ASCII word characters (`a-z`, `A-Z`, `_`) to the client's `triggerCharacters` so completions appear as you type — not only after `.` or `:`.
2. **In buffers without an LSP client** (e.g. Markdown, plain text, shell scripts without `bashls`):
   - When `completion.buffer_words = true` (the default), Basalt sets `vim.o.complete = '.^10,w^5,b^5'` and `vim.o.autocomplete = true`, giving you fuzzy buffer-word completion automatically.
3. **Popup menu options** (set in `basalt.options`):
   - `completeopt = 'menuone,noselect,popup,fuzzy'`
   - `pumheight = 12`, `pummaxwidth = 60`

## Keymaps

| Key | Mode | Action |
|---|---|---|
| `<Tab>` | `i`, `s` | Select next completion item, jump to next `vim.snippet` field, or insert `<Tab>` |
| `<S-Tab>` | `i`, `s` | Select previous completion item, jump to previous `vim.snippet` field, or insert `<S-Tab>` |
| `<CR>` | `i` | Accept the selected completion item (`<C-y>`) if one is selected; otherwise insert a newline |
| `<C-Space>` | `i` | Manually trigger LSP completion (or `<C-x><C-n>` buffer-word completion if no LSP is attached) |

## Configuration

Configure in `lua/user/init.lua`:

```lua
return {
  completion = {
    -- Trigger LSP completion only on server trigger chars (e.g. '.' or ':') instead of every letter:
    autotrigger = false,
    -- Disable buffer-word autocomplete in non-LSP buffers:
    buffer_words = false,
  },
}
```

## Switching to `blink.cmp`

If you prefer a full-featured completion engine with documentation popups, path completion, command-line completion, and custom sources, enable the [`blink` extra](/extras/tools/#blink):

```lua
return {
  extras = { 'blink' },
}
```

`basalt.completion` automatically disables itself whenever the `blink` extra is enabled — you do not need to add `'completion'` to `disable`.
