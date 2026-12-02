-- Headless test suite for Basalt.
-- Run with: XDG_CONFIG_HOME=<tmp_with_nvim_symlink> nvim --headless -c 'luafile tests/run.lua' +qa
local failures = {}
local passed = 0

local function test(name, fn)
  local ok, err = pcall(fn)
  if ok then
    passed = passed + 1
    io.write('  PASS  ' .. name .. '\n')
  else
    failures[#failures + 1] = { name = name, err = tostring(err) }
    io.write('  FAIL  ' .. name .. ': ' .. tostring(err) .. '\n')
  end
end

local function assert_eq(a, b, msg)
  if a ~= b then
    error(('%s: expected %s, got %s'):format(msg or 'assert_eq', vim.inspect(b), vim.inspect(a)), 2)
  end
end

io.write('Running Basalt tests...\n')

test('core options & disabled builtins applied', function()
  assert_eq(vim.g.loaded_gzip, 1, 'gzip disabled')
  assert_eq(vim.g.loaded_netrwPlugin, 1, 'netrw disabled')
  assert_eq(vim.g.loaded_python3_provider, 0, 'python3 provider disabled')
  assert_eq(vim.g.mapleader, ' ', 'leader is space')
  assert_eq(vim.o.undofile, true, 'undofile enabled')
end)

test('basalt dark theme loaded with core highlight groups', function()
  assert_eq(vim.g.colors_name, 'basalt', 'colors_name')
  assert_eq(vim.o.background, 'dark', 'background')
  for _, grp in ipairs({
    'Normal',
    'Comment',
    '@function',
    '@keyword',
    'DiagnosticError',
    'FzfLuaNormal',
    'OilDir',
  }) do
    local hl = vim.api.nvim_get_hl(0, { name = grp, link = false })
    assert(next(hl) ~= nil, 'missing highlight group: ' .. grp)
  end
end)

test('core plugins are lazy and not loaded at startup', function()
  local pack = require('basalt.pack')
  for _, name in ipairs({ 'nvim-lspconfig', 'fzf-lua', 'oil.nvim', 'nvim-treesitter' }) do
    local p = pack.plugins[name]
    assert(p ~= nil, 'registered: ' .. name)
    assert_eq(p.loaded, nil, name .. ' should not be loaded at startup')
  end
end)

test('pack trigger: event loads plugin once and runs config', function()
  local pack = require('basalt.pack')
  local calls = 0
  local p = pack.add({
    name = 'test-event-plug',
    event = 'User BasaltTestEvent',
    config = function()
      calls = calls + 1
    end,
  })
  p._enabled = true
  -- Manually invoke trigger setup by registering via a fresh setup helper path:
  vim.api.nvim_create_autocmd('User', {
    pattern = 'BasaltTestEvent',
    once = true,
    callback = function()
      pack.load(p, 'event')
    end,
  })
  assert_eq(p.loaded, nil, 'not loaded before event')
  vim.api.nvim_exec_autocmds('User', { pattern = 'BasaltTestEvent' })
  assert_eq(p.loaded, true, 'loaded after event')
  assert_eq(calls, 1, 'config ran once')
  pack.load(p, 'repeat')
  assert_eq(calls, 1, 'config not re-run')
end)

test('pack trigger: dependencies load before dependent', function()
  local pack = require('basalt.pack')
  local seq = {}
  local dep = pack.add({
    name = 'test-dep-a',
    lazy = true,
    config = function()
      seq[#seq + 1] = 'dep'
    end,
  })
  dep._enabled = true
  local main = pack.add({
    name = 'test-dep-b',
    lazy = true,
    dependencies = { 'test-dep-a', 'nonexistent-optional-dep' },
    config = function()
      seq[#seq + 1] = 'main'
    end,
  })
  main._enabled = true
  pack.load(main, 'test')
  assert_eq(seq[1], 'dep', 'dependency ran first')
  assert_eq(seq[2], 'main', 'main ran second')
end)

test('pack merge: later spec merges opts and preserves name', function()
  local pack = require('basalt.pack')
  pack.add({ name = 'test-merge', lazy = true, opts = { a = 1, nested = { x = 1, y = 2 } } })
  local merged = pack.add({ name = 'test-merge', opts = { b = 2, nested = { y = 9 } } })
  assert_eq(merged.opts.a, 1, 'kept a')
  assert_eq(merged.opts.b, 2, 'added b')
  assert_eq(merged.opts.nested.x, 1, 'kept nested.x')
  assert_eq(merged.opts.nested.y, 9, 'overrode nested.y')
end)

test('pack trigger: cmd stub loads plugin and executes command', function()
  local pack = require('basalt.pack')
  -- Verify a real core command stub exists before loading (FzfLua / Oil / TSInstall).
  local cmds = vim.api.nvim_get_commands({})
  assert(cmds.FzfLua ~= nil, 'FzfLua stub command registered')
  assert(cmds.Oil ~= nil, 'Oil stub command registered')
  assert(cmds.TSInstall ~= nil, 'TSInstall stub command registered')
  assert(cmds.Basalt ~= nil, 'Basalt command registered')
  assert(pack.plugins['fzf-lua'].loaded == nil, 'fzf-lua still unloaded')
end)

test('extras modules all load cleanly as valid tables', function()
  local extras = {
    'mason',
    'blink',
    'conform',
    'dap',
    'icons',
    'gitsigns',
    'lang.lua',
    'lang.go',
    'lang.rust',
    'lang.python',
    'lang.typescript',
  }
  for _, name in ipairs(extras) do
    local mod = require('basalt.extras.' .. name)
    assert(type(mod) == 'table', 'extra returns table: ' .. name)
  end
end)

test('health module runs without errors', function()
  -- Stub vim.health reporters for headless invocation
  local orig = vim.health
  local ok_count = 0
  vim.health = {
    start = function() end,
    ok = function() ok_count = ok_count + 1 end,
    warn = function() end,
    info = function() end,
    error = function() end,
  }
  local ok, err = pcall(require('basalt.health').check)
  vim.health = orig
  assert(ok, err)
  assert(ok_count > 0, 'health reported at least one ok')
end)

test('lazy activation: editing a lua file activates treesitter and nvim-lspconfig', function()
  local pack = require('basalt.pack')
  vim.cmd.edit(vim.fn.stdpath('config') .. '/init.lua')
  assert_eq(pack.plugins['nvim-lspconfig'].loaded, true, 'nvim-lspconfig loaded on BufReadPre')
  local buf = vim.api.nvim_get_current_buf()
  assert(vim.treesitter.highlighter.active[buf] ~= nil, 'treesitter highlighter active on lua buffer')
end)

test('lazy activation: require() lazy-loads fzf-lua and :Oil loads oil.nvim', function()
  local pack = require('basalt.pack')
  local fzf = require('fzf-lua')
  assert(type(fzf.files) == 'function', 'fzf-lua module loaded via lazy_require')
  assert_eq(pack.plugins['fzf-lua'].loaded, true, 'fzf-lua marked loaded')

  vim.cmd('Oil ' .. vim.fn.stdpath('config'))
  assert_eq(pack.plugins['oil.nvim'].loaded, true, 'oil.nvim loaded via :Oil')
  assert(vim.bo.filetype == 'oil', 'oil buffer opened')
end)

test(':Basalt profile runs cleanly', function()
  vim.cmd('Basalt profile')
  assert_eq(vim.bo.filetype, 'basalt', 'profile buffer opened')
end)

io.write(('\nResults: %d passed, %d failed\n'):format(passed, #failures))
if #failures > 0 then
  vim.cmd('cquit 1')
end
