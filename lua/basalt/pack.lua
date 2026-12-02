-- basalt.pack: plugin specs + lazy loading on top of the built-in vim.pack.
--
-- Spec fields (all optional except src or name):
--   src          'owner/repo' (GitHub) or any git URL. Omit for a local "virtual" module.
--   name         defaults to the repository name
--   version      passed to vim.pack (branch, tag, commit or vim.version.range())
--   enabled      boolean | fun(): boolean
--   lazy         load only via triggers, dependencies or require() (implied by any trigger)
--   event        'BufReadPre' | 'BufReadPost *.lua' | 'VeryLazy' | list of them
--   ft           filetype or list of filetypes
--   cmd          user command or list of them
--   keys         { { lhs, rhs?, mode = 'n', desc = ..., <keymap opts> }, ... }
--   dependencies plugin names loaded first. 'owner/repo' entries are also installed;
--                bare names are optional and skipped when not registered.
--   init         fun(spec) run at startup, before loading (set globals, lazy hooks)
--   opts         table passed to require(main).setup(opts); merged across specs
--   main         module name for opts (default: derived from name)
--   config       fun(spec, opts) | true. Runs after the plugin is added to the runtimepath
--   build        ':Cmd' | shell string | fun(spec), run after install and update
local M = {}

local api, uv = vim.api, vim.uv

---@type table<string, table>
M.plugins = {}
---@type string[]
M.order = {}

M.core_modules = { 'lsp', 'completion', 'treesitter', 'picker', 'explorer' }

local group ---@type integer
local missing_modules = {} ---@type table<string, true>

local function list(v)
  if v == nil then
    return {}
  end
  return type(v) == 'table' and v or { v }
end

local function notify(msg, level)
  vim.schedule(function()
    vim.notify('Basalt: ' .. msg, level or vim.log.levels.WARN)
  end)
end

local function normalize_src(src)
  if src:match('^[%w._-]+/[%w._-]+$') then
    return 'https://github.com/' .. src
  end
  return src
end

local function name_from_src(src)
  return (src:gsub('/$', ''):gsub('%.git$', ''):match('([^/:]+)$'))
end

---Register (or merge into) a spec. Later registrations override earlier ones.
---@return table? spec
function M.add(spec, extra)
  if type(spec) == 'string' then
    spec = { spec }
  end
  local s = {}
  for k, v in pairs(spec) do
    s[k] = v
  end
  for k, v in pairs(extra or {}) do
    if s[k] == nil then
      s[k] = v
    end
  end
  if s[1] then
    s.src, s[1] = s.src or s[1], nil
  end
  if s.src then
    s.src = normalize_src(s.src)
  end
  s.name = s.name or (s.src and name_from_src(s.src))
  if not s.name then
    notify('plugin spec needs `src` or `name`: ' .. vim.inspect(spec), vim.log.levels.ERROR)
    return
  end

  local existing = M.plugins[s.name]
  if not existing then
    M.plugins[s.name] = s
    M.order[#M.order + 1] = s.name
    existing = s
  else
    for k, v in pairs(s) do
      if k == 'opts' and type(v) == 'table' and type(existing.opts) == 'table' then
        existing.opts = require('basalt.config').merge(existing.opts, v)
      else
        existing[k] = v
      end
    end
  end

  for _, dep in ipairs(list(s.dependencies)) do
    if type(dep) == 'table' or dep:find('/', 1, true) then
      local d = type(dep) == 'table' and dep or { dep }
      local dsrc = normalize_src(d.src or d[1])
      local dname = d.name or name_from_src(dsrc)
      if not M.plugins[dname] then
        M.add(d, { lazy = true })
      end
    end
  end
  return existing
end

local function dep_name(dep)
  if type(dep) == 'table' then
    return dep.name or name_from_src(normalize_src(dep.src or dep[1]))
  end
  return dep:find('/', 1, true) and name_from_src(normalize_src(dep)) or dep
end

local function main_module(p)
  if p.main then
    return p.main
  end
  return (p.name:gsub('^nvim%-', ''):gsub('%.nvim$', ''):gsub('%.lua$', ''))
end

local function run_config(p)
  if type(p.config) == 'function' then
    p.config(p, p.opts or {})
  elseif p.config == true or p.opts ~= nil then
    require(main_module(p)).setup(p.opts or {})
  end
end

---Remove trigger stubs before the plugin defines the real commands/mappings.
local function clear_triggers(p)
  if p._augroup then
    pcall(api.nvim_del_augroup_by_id, p._augroup)
    p._augroup = nil
  end
  for _, cmd in ipairs(list(p.cmd)) do
    pcall(api.nvim_del_user_command, cmd)
  end
  for _, k in ipairs(list(p.keys)) do
    for _, mode in ipairs(list(k.mode or 'n')) do
      pcall(vim.keymap.del, mode, k[1])
    end
  end
end

local function set_real_keys(p)
  for _, k in ipairs(list(p.keys)) do
    if k[2] then
      local opts = {}
      for key, v in pairs(k) do
        if type(key) == 'string' and key ~= 'mode' then
          opts[key] = v
        end
      end
      vim.keymap.set(k.mode or 'n', k[1], k[2], opts)
    end
  end
end

---Load a plugin (and its dependencies) now. Safe to call repeatedly.
---@param name string|table
---@param reason? string
---@return boolean loaded
function M.load(name, reason)
  local p = type(name) == 'table' and name or M.plugins[name]
  if not p or not p._enabled then
    return false
  end
  if p.loaded then
    return true
  end
  p.loaded = true

  for _, dep in ipairs(list(p.dependencies)) do
    M.load(dep_name(dep), 'dependency of ' .. p.name)
  end

  local start = uv.hrtime()
  clear_triggers(p)
  if p.src then
    if not p.path then
      notify(('%s is not installed (see :Basalt status)'):format(p.name))
      return false
    end
    local ok, err = pcall(vim.cmd.packadd, p.name)
    if not ok then
      notify(('failed to load %s: %s'):format(p.name, err), vim.log.levels.ERROR)
      return false
    end
  end
  local ok, err = pcall(run_config, p)
  if not ok then
    notify(('config for %s failed: %s'):format(p.name, err), vim.log.levels.ERROR)
  end
  set_real_keys(p)
  p.load_ms = (uv.hrtime() - start) / 1e6
  p.reason = reason or 'manual'
  api.nvim_exec_autocmds('User', { pattern = 'BasaltLoad', data = p.name, modeline = false })
  return true
end

local function groups_for(event)
  local set = {}
  for _, au in ipairs(api.nvim_get_autocmds({ event = event })) do
    if au.group then
      set[au.group] = true
    end
  end
  return set
end

---Load from an autocmd and replay the event for autocmd groups the plugin created,
---so its own handlers see the event that triggered it.
local function load_from_event(p, ev, reason)
  if p.loaded then
    return
  end
  local before = groups_for(ev.event)
  M.load(p, reason)
  for g in pairs(groups_for(ev.event)) do
    if not before[g] then
      local run = function()
        pcall(api.nvim_exec_autocmds, ev.event, { group = g, pattern = ev.match, modeline = false, data = ev.data })
      end
      if ev.buf and api.nvim_buf_is_valid(ev.buf) then
        api.nvim_buf_call(ev.buf, run)
      else
        run()
      end
    end
  end
end

local function setup_triggers(p)
  local has_trigger = false
  local function augroup()
    p._augroup = p._augroup or api.nvim_create_augroup('basalt.pack.' .. p.name, { clear = true })
    return p._augroup
  end

  for _, e in ipairs(list(p.event)) do
    has_trigger = true
    local event, pattern = e:match('^(%S+)%s*(.*)$')
    if event == 'VeryLazy' then
      event, pattern = 'User', 'VeryLazy'
    end
    api.nvim_create_autocmd(event, {
      group = augroup(),
      pattern = pattern ~= '' and pattern or nil,
      once = true,
      callback = function(ev)
        load_from_event(p, ev, 'event ' .. e)
      end,
    })
  end

  if p.ft then
    has_trigger = true
    api.nvim_create_autocmd('FileType', {
      group = augroup(),
      pattern = list(p.ft),
      once = true,
      callback = function(ev)
        load_from_event(p, ev, 'ft ' .. ev.match)
      end,
    })
  end

  for _, cmd in ipairs(list(p.cmd)) do
    has_trigger = true
    api.nvim_create_user_command(cmd, function(args)
      M.load(p, 'cmd ' .. cmd)
      local range = args.range == 0 and '' or args.range == 1 and tostring(args.line1) or (args.line1 .. ',' .. args.line2)
      vim.cmd(('%s %s%s%s %s'):format(args.mods or '', range, cmd, args.bang and '!' or '', args.args))
    end, {
      nargs = '*',
      bang = true,
      range = true,
      desc = 'Load ' .. p.name,
      complete = function(_, line)
        M.load(p, 'cmd ' .. cmd)
        return vim.fn.getcompletion(line, 'cmdline')
      end,
    })
  end

  for _, k in ipairs(list(p.keys)) do
    has_trigger = true
    local lhs = k[1]
    for _, mode in ipairs(list(k.mode or 'n')) do
      vim.keymap.set(mode, lhs, function()
        local count = vim.v.count > 0 and tostring(vim.v.count) or ''
        M.load(p, 'keys ' .. lhs)
        local keys = api.nvim_replace_termcodes('<Ignore>' .. (mode == 'n' and count or '') .. lhs, true, true, true)
        api.nvim_feedkeys(keys, 'i', false)
      end, { desc = k.desc, silent = true })
    end
  end

  return has_trigger
end

---package.loaders entry: on a module miss, load the lazy plugin that provides it.
local function lazy_require(modname)
  local top = modname:match('^[^.]+')
  if missing_modules[top] then
    return
  end
  local rel = modname:gsub('%.', '/')
  for _, name in ipairs(M.order) do
    local p = M.plugins[name]
    if p._enabled and not p.loaded and p.path then
      local base = p.path .. '/lua/'
      if uv.fs_stat(base .. top) or uv.fs_stat(base .. top .. '.lua') then
        M.load(p, 'require ' .. modname)
        local loaded = package.loaded[modname]
        if loaded ~= nil then
          return function()
            return loaded
          end
        end
        for _, file in ipairs({ base .. rel .. '.lua', base .. rel .. '/init.lua' }) do
          if uv.fs_stat(file) then
            return assert(loadfile(file))
          end
        end
        return
      end
    end
  end
  missing_modules[top] = true
end

local function is_enabled(p)
  if type(p.enabled) == 'function' then
    local ok, res = pcall(p.enabled)
    return ok and res ~= false
  end
  return p.enabled ~= false
end

local function collect(config)
  for _, mod in ipairs(M.core_modules) do
    if not config.disabled[mod] then
      for _, spec in ipairs(require('basalt.plugins.' .. mod)) do
        local s = M.add(spec)
        if s then
          s._core = true
        end
      end
    end
  end
  for _, spec in ipairs(config.plugins) do
    M.add(spec)
  end
  -- lua/user/plugins/*.lua, each returning a spec or a list of specs.
  local dir = vim.fn.stdpath('config') .. '/lua/user/plugins'
  local handle = uv.fs_scandir(dir)
  while handle do
    local file, kind = uv.fs_scandir_next(handle)
    if not file then
      break
    end
    if (kind == 'file' or kind == 'link') and file:sub(-4) == '.lua' then
      local ok, specs = pcall(require, 'user.plugins.' .. file:sub(1, -5))
      if not ok then
        notify(('error in lua/user/plugins/%s: %s'):format(file, specs), vim.log.levels.ERROR)
      elseif type(specs) == 'table' then
        specs = (type(specs[1]) == 'table') and specs or { specs }
        for _, spec in ipairs(specs) do
          M.add(spec)
        end
      end
    end
  end
end

local function seed_lockfile()
  local dir = vim.fn.stdpath('config')
  local lock = dir .. '/nvim-pack-lock.json'
  if not uv.fs_stat(lock) then
    local seed = dir .. '/basalt-lock.json'
    if uv.fs_stat(seed) then
      uv.fs_copyfile(seed, lock)
    end
  end
end

---Run a plugin's build step.
function M.build(p)
  if not p.build then
    return
  end
  M.load(p, 'build')
  local ok, err = pcall(function()
    if type(p.build) == 'function' then
      p.build(p)
    elseif p.build:sub(1, 1) == ':' then
      vim.cmd(p.build:sub(2))
    else
      vim.system({ vim.o.shell, vim.o.shellcmdflag, p.build }, { cwd = p.path }):wait()
    end
  end)
  if not ok then
    notify(('build for %s failed: %s'):format(p.name, err), vim.log.levels.ERROR)
  end
end

function M.setup(config)
  group = api.nvim_create_augroup('basalt.pack', { clear = true })
  collect(config)

  local remote = {}
  for _, name in ipairs(M.order) do
    local p = M.plugins[name]
    p._enabled = is_enabled(p)
    if p._enabled and p.src then
      remote[#remote + 1] = { src = p.src, name = p.name, version = p.version }
    end
  end

  -- Build hooks must exist before vim.pack.add() so fresh installs trigger them.
  api.nvim_create_autocmd('PackChanged', {
    group = group,
    callback = function(ev)
      local d = ev.data
      local p = M.plugins[d.spec.name]
      if p and p.build and (d.kind == 'install' or d.kind == 'update') then
        p.path = p.path or d.path
        vim.schedule(function()
          M.build(p)
        end)
      end
    end,
  })

  if #remote > 0 then
    seed_lockfile()
    vim.pack.add(remote, {
      confirm = false,
      -- Install only; Basalt decides when each plugin is added to the runtimepath.
      load = function(data)
        local p = M.plugins[data.spec.name]
        if p then
          p.path = data.path
        end
      end,
    })
  end

  table.insert(package.loaders, lazy_require)

  local startup = {}
  for _, name in ipairs(M.order) do
    local p = M.plugins[name]
    if p._enabled then
      if type(p.init) == 'function' then
        local ok, err = pcall(p.init, p)
        if not ok then
          notify(('init for %s failed: %s'):format(name, err), vim.log.levels.ERROR)
        end
      end
      if not setup_triggers(p) and not p.lazy then
        startup[#startup + 1] = p
      end
    end
  end
  for _, p in ipairs(startup) do
    M.load(p, 'startup')
  end

  api.nvim_create_autocmd('UIEnter', {
    group = group,
    once = true,
    callback = function()
      vim.schedule(function()
        api.nvim_exec_autocmds('User', { pattern = 'VeryLazy', modeline = false })
      end)
    end,
  })

  require('basalt.commands').setup()
end

return M
