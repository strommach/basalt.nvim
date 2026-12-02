-- Default configuration and the merge of lua/user/init.lua plus enabled extras.
local M = {}

---@class basalt.Config
M.defaults = {
  colorscheme = 'basalt',
  leader = ' ',
  localleader = '\\',
  -- Any vim.opt option, applied after Basalt's defaults.
  options = {},
  -- Clipboard is set after startup because provider detection is slow. false = leave untouched.
  clipboard = 'unnamedplus',
  -- Opt-in modules from lua/basalt/extras/ (e.g. 'lang.go', 'mason', 'conform').
  extras = {},
  -- Core modules to turn off: 'lsp', 'completion', 'treesitter', 'picker', 'explorer'.
  disable = {},
  lsp = {
    -- Enable every known server whose executable is found on $PATH.
    auto_detect = true,
    -- name -> config table merged into vim.lsp.config(name), or false to never enable.
    servers = {},
    inlay_hints = false,
    format_on_save = false,
  },
  completion = {
    -- Show LSP completion while typing (not only on trigger characters).
    autotrigger = true,
    -- Buffer-word autocompletion in buffers without an LSP client.
    buffer_words = true,
  },
  treesitter = {
    ensure_installed = { 'bash', 'diff', 'json', 'lua', 'markdown', 'markdown_inline', 'query', 'regex', 'toml', 'vim', 'vimdoc', 'yaml' },
    -- Install a missing parser the first time a filetype is opened.
    auto_install = true,
    folds = true,
    -- Treesitter indentation is experimental in nvim-treesitter; off by default.
    indent = false,
  },
  -- Overrides passed to require('fzf-lua').setup().
  picker = {},
  -- Overrides passed to require('oil').setup().
  explorer = {},
  -- Formatters per filetype, used by the 'conform' extra.
  formatters = {},
  -- Additional plugin specs (also loaded from lua/user/plugins/*.lua).
  plugins = {},
  -- function(config) called at the very end of setup.
  after = nil,
}

local function is_nonempty_list(t)
  return type(t) == 'table' and #t > 0 and vim.islist(t)
end

---Deep-merge `b` into `a`. Lists are replaced, not merged by index.
local function merge(a, b)
  if type(a) ~= 'table' or type(b) ~= 'table' then
    return b
  end
  if is_nonempty_list(b) or (is_nonempty_list(a) and vim.islist(b)) then
    return b
  end
  local out = {}
  for k, v in pairs(a) do
    out[k] = v
  end
  for k, v in pairs(b) do
    out[k] = (out[k] ~= nil) and merge(out[k], v) or v
  end
  return out
end
M.merge = merge

local function append(list, items)
  for _, v in ipairs(items or {}) do
    list[#list + 1] = v
  end
end

local function load_user()
  local ok, user = pcall(require, 'user')
  if ok then
    return type(user) == 'table' and user or {}
  end
  if not tostring(user):find("module 'user' not found", 1, true) then
    vim.schedule(function()
      vim.notify('Basalt: error in lua/user/init.lua\n' .. tostring(user), vim.log.levels.ERROR)
    end)
  end
  return {}
end

---Apply an extra module (lua/basalt/extras/<name>.lua or lua/user/extras/<name>.lua).
local function apply_extra(config, name)
  local ok, extra = pcall(require, 'basalt.extras.' .. name)
  if not ok then
    ok, extra = pcall(require, 'user.extras.' .. name)
  end
  if not ok or type(extra) ~= 'table' then
    vim.schedule(function()
      vim.notify(('Basalt: unknown extra %q'):format(name), vim.log.levels.WARN)
    end)
    return
  end
  append(config.plugins, extra.plugins)
  append(config.treesitter.ensure_installed, extra.treesitter)
  for server, cfg in pairs(extra.lsp or {}) do
    local current = config.lsp.servers[server]
    if current ~= false then
      config.lsp.servers[server] = merge(cfg, type(current) == 'table' and current or {})
    end
  end
  for ft, list in pairs(extra.formatters or {}) do
    config.formatters[ft] = config.formatters[ft] or list
  end
  if type(extra.setup) == 'function' then
    extra.setup(config)
  end
end

---@return basalt.Config
function M.load()
  local user = load_user()
  local user_plugins = user.plugins
  user.plugins = nil

  -- Copy defaults so extras can mutate lists freely.
  local config = merge(vim.deepcopy(M.defaults), user)
  config.plugins = {}

  config.disabled = {}
  for _, name in ipairs(config.disable) do
    config.disabled[name] = true
  end

  config.extras_enabled = {}
  for _, name in ipairs(config.extras) do
    config.extras_enabled[name] = true
    apply_extra(config, name)
  end

  -- User specs come last so they override core and extras.
  append(config.plugins, user_plugins)

  M.options = config
  return config
end

---@return basalt.Config
function M.get()
  return M.options or M.load()
end

return M
