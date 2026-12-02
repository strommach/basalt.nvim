---
title: Adding & Configuring LSPs
description: Step-by-step cookbook for installing language servers, configuring settings, adding custom servers, and setting up formatting.
---

Basalt uses Neovim 0.12's native `vim.lsp.config()` and `vim.lsp.enable()`, backed by `nvim-lspconfig`'s server definitions.

## 1. Adding a Standard Language Server

If the server is one of Basalt's [29 auto-detected servers](/core/lsp/#auto-detected-language-servers), you only need its binary on `$PATH`:

### Option A: Install with Mason (recommended if you don't manage servers via system packages)

1. Enable the `mason` extra in `lua/user/init.lua`:
   ```lua
   return {
     extras = { 'mason' },
   }
   ```
2. Restart Neovim and run `:Mason` (or `:MasonInstall gopls`, `:MasonInstall lua-language-server`, etc.).
3. Restart Neovim (or open a file of that type) — `mason/bin` is already on `$PATH`, so Basalt auto-detects and enables the server automatically.

### Option B: Install with your system package manager

Install via Homebrew, `pacman`, `cargo`, `npm`, etc.:

```bash
brew install lua-language-server gopls ruff
```

Basalt automatically detects and enables them the next time you open a matching file.

## 2. Enabling a Server Not in the Auto-Detect List

If `nvim-lspconfig` has a definition for a server (e.g. `elixirls`, `jdtls`, `prismals`, `pylsp`) that isn't in Basalt's 29 auto-detected servers, list it under `lsp.servers` in `lua/user/init.lua`:

```lua
return {
  lsp = {
    servers = {
      prismals = {}, -- empty table enables it with nvim-lspconfig defaults
      elixirls = {
        cmd = { 'elixir-ls' },
      },
    },
  },
}
```

## 3. Customizing Server Settings

Any table under `lsp.servers.<name>` is passed to `vim.lsp.config(name, cfg)` and merged with `nvim-lspconfig` defaults (and any enabled language extras):

```lua
return {
  lsp = {
    inlay_hints = true,
    format_on_save = true,
    servers = {
      lua_ls = {
        settings = {
          Lua = {
            diagnostics = { globals = { 'vim' } },
          },
        },
      },
      yamlls = {
        settings = {
          yaml = {
            schemas = {
              ['https://json.schemastore.org/github-workflow.json'] = '/.github/workflows/*',
            },
          },
        },
      },
    },
  },
}
```

## 4. Disabling a Specific Auto-Detected Server

Set a server to `false` to prevent Basalt (and any extras) from enabling it, even if its binary is on `$PATH`:

```lua
return {
  lsp = {
    servers = {
      pyright = false,
      ts_ls = false,
    },
  },
}
```

Or turn off auto-detection completely and opt in to servers explicitly:

```lua
return {
  lsp = {
    auto_detect = false,
    servers = {
      lua_ls = {},
      gopls = {},
    },
  },
}
```

## 5. Adding a Brand-New Custom Server (Not in `nvim-lspconfig`)

You can define a completely custom server right in `lsp.servers` — Neovim 0.12's `vim.lsp.config()` only needs `cmd`, `filetypes`, and `root_markers`:

```lua
return {
  lsp = {
    servers = {
      my_custom_ls = {
        cmd = { 'my-custom-ls', '--stdio' },
        filetypes = { 'myfiletype' },
        root_markers = { 'myproject.toml', '.git' },
      },
    },
  },
}
```

## 6. Configuring Formatting (LSP vs `conform.nvim`)

- **LSP-only formatting**: Set `lsp = { format_on_save = true }` in `lua/user/init.lua` and use `<leader>cf` for manual formatting.
- **External formatters (`stylua`, `prettierd`, `ruff_format`, `gofumpt`, etc.)**: Enable the `conform` extra and map filetypes to formatters:

```lua
return {
  extras = { 'conform', 'lang.typescript' },
  lsp = { format_on_save = true },
  formatters = {
    lua = { 'stylua' },
    markdown = { 'prettierd', 'prettier', stop_after_first = true },
  },
}
```

## Debugging LSP Issues

- Run `:checkhealth vim.lsp` to see active clients, attached buffers, and server configs.
- Run `:checkhealth basalt` to verify tools and extras.
- Check `:lua print(vim.inspect(vim.lsp.get_clients()))` inside a buffer to confirm attachment.
