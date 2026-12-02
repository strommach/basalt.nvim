-- Native LSP. nvim-lspconfig only provides server definitions (lsp/*.lua);
-- vim.lsp.config / vim.lsp.enable do all the work. Loaded on the first file read.
local util = require('basalt.util')

-- Server name (nvim-lspconfig) -> executable. Detected on $PATH when lsp.auto_detect is on.
local known = {
  lua_ls = 'lua-language-server',
  gopls = 'gopls',
  rust_analyzer = 'rust-analyzer',
  basedpyright = 'basedpyright-langserver',
  pyright = 'pyright-langserver',
  ruff = 'ruff',
  vtsls = 'vtsls',
  ts_ls = 'typescript-language-server',
  eslint = 'vscode-eslint-language-server',
  clangd = 'clangd',
  bashls = 'bash-language-server',
  jsonls = 'vscode-json-language-server',
  yamlls = 'yaml-language-server',
  html = 'vscode-html-language-server',
  cssls = 'vscode-css-language-server',
  tailwindcss = 'tailwindcss-language-server',
  zls = 'zls',
  marksman = 'marksman',
  taplo = 'taplo',
  dockerls = 'docker-langserver',
  terraformls = 'terraform-ls',
  nixd = 'nixd',
  ocamllsp = 'ocamllsp',
  hls = 'haskell-language-server-wrapper',
  gleam = 'gleam',
  ruby_lsp = 'ruby-lsp',
  intelephense = 'intelephense',
  svelte = 'svelteserver',
  tinymist = 'tinymist',
}
-- When both are installed, enable only the first.
local prefer = { { 'basedpyright', 'pyright' }, { 'vtsls', 'ts_ls' } }

local function on_attach(ev)
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  if not client then
    return
  end
  local buf = ev.buf
  local cfg = require('basalt.config').get()
  local map = function(lhs, rhs, desc, mode)
    vim.keymap.set(mode or 'n', lhs, rhs, { buffer = buf, desc = desc })
  end

  map('gd', vim.lsp.buf.definition, 'Go to definition')
  map('gD', vim.lsp.buf.declaration, 'Go to declaration')
  map('<leader>ca', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })
  map('<leader>cr', vim.lsp.buf.rename, 'Rename symbol')
  if not cfg.extras_enabled.conform then
    map('<leader>cf', function()
      vim.lsp.buf.format({ async = true })
    end, 'Format buffer', { 'n', 'x' })
  end

  if client:supports_method('textDocument/inlayHint') then
    vim.lsp.inlay_hint.enable(cfg.lsp.inlay_hints, { bufnr = buf })
    map('<leader>uh', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
    end, 'Toggle inlay hints')
  end

  if client:supports_method('textDocument/documentHighlight') then
    local hl = vim.api.nvim_create_augroup('basalt.lsp.highlight.' .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      group = hl,
      buffer = buf,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'BufLeave' }, {
      group = hl,
      buffer = buf,
      callback = vim.lsp.buf.clear_references,
    })
  end

  if cfg.lsp.format_on_save and not cfg.extras_enabled.conform and client:supports_method('textDocument/formatting') then
    vim.api.nvim_create_autocmd('BufWritePre', {
      group = vim.api.nvim_create_augroup('basalt.lsp.format.' .. buf, { clear = true }),
      buffer = buf,
      callback = function()
        vim.lsp.buf.format({ bufnr = buf, id = client.id, timeout_ms = 1500 })
      end,
    })
  end
end

local function setup()
  local cfg = require('basalt.config').get().lsp
  local diag = vim.diagnostic.severity

  vim.diagnostic.config({
    severity_sort = true,
    update_in_insert = false,
    underline = true,
    virtual_text = { spacing = 2, source = 'if_many', prefix = '●' },
    float = { source = 'if_many' },
    signs = {
      text = { [diag.ERROR] = '●', [diag.WARN] = '●', [diag.INFO] = '●', [diag.HINT] = '●' },
    },
  })

  -- Sensible lua_ls defaults for editing Neovim configs; user settings win.
  vim.lsp.config('lua_ls', {
    settings = {
      Lua = {
        runtime = { version = 'LuaJIT' },
        workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
        telemetry = { enable = false },
      },
    },
  })

  local enable = {}
  for name, server in pairs(cfg.servers) do
    if type(server) == 'table' then
      vim.lsp.config(name, server)
    end
    if server ~= false then
      enable[name] = true
    end
  end
  if cfg.auto_detect then
    for name, bin in pairs(known) do
      if cfg.servers[name] == nil and vim.fn.executable(bin) == 1 then
        enable[name] = true
      end
    end
    for _, pair in ipairs(prefer) do
      if enable[pair[1]] and enable[pair[2]] and cfg.servers[pair[2]] == nil then
        enable[pair[2]] = nil
      end
    end
  end

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('basalt.lsp', { clear = true }),
    callback = on_attach,
  })

  local names = vim.tbl_keys(enable)
  table.sort(names)
  local ok, err = pcall(vim.lsp.enable, names)
  if not ok then
    util.notify('vim.lsp.enable failed: ' .. err, vim.log.levels.ERROR)
  end
end

return {
  {
    src = 'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    config = setup,
  },
}
