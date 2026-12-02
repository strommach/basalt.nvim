-- :Basalt {update|status|clean|profile|load|lock}
local M = {}

local function pack()
  return require('basalt.pack')
end

local function show(lines, title)
  vim.cmd('botright new')
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].buftype = 'nofile'
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = 'basalt'
  vim.api.nvim_buf_set_name(buf, 'basalt://' .. title)
  vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = buf, nowait = true })
end

M.subcommands = {
  update = function(args)
    vim.pack.update(#args > 0 and args or nil)
  end,

  status = function()
    vim.pack.update(nil, { offline = true })
  end,

  clean = function()
    local wanted = {}
    for name, p in pairs(pack().plugins) do
      if p._enabled and p.src then
        wanted[name] = true
      end
    end
    local stale = {}
    for _, info in ipairs(vim.pack.get(nil, { info = false })) do
      if not wanted[info.spec.name] then
        stale[#stale + 1] = info.spec.name
      end
    end
    if #stale == 0 then
      return vim.notify('Basalt: nothing to clean')
    end
    local msg = 'Delete unused plugins?\n  ' .. table.concat(stale, '\n  ')
    if vim.fn.confirm(msg, '&Yes\n&No', 2) == 1 then
      vim.pack.del(stale, { force = true })
    end
  end,

  profile = function()
    local rows, total = {}, 0
    for _, name in ipairs(pack().order) do
      local p = pack().plugins[name]
      if p._enabled then
        rows[#rows + 1] = p
        total = total + (p.load_ms or 0)
      end
    end
    table.sort(rows, function(a, b)
      return (a.load_ms or -1) > (b.load_ms or -1)
    end)
    local lines = { ('Basalt plugins: %d registered, %.2f ms spent loading'):format(#rows, total), '' }
    for _, p in ipairs(rows) do
      local state = p.loaded and ('%7.2f ms'):format(p.load_ms or 0) or '  not loaded'
      lines[#lines + 1] = ('%s  %-28s %s'):format(state, p.name, p.reason or '')
    end
    lines[#lines + 1] = ''
    lines[#lines + 1] = 'Startup time: run `nvim --startuptime /tmp/st.log +q` or bench/startup.sh'
    show(lines, 'profile')
  end,

  load = function(args)
    for _, name in ipairs(args) do
      if not pack().load(name, 'manual') then
        vim.notify('Basalt: cannot load ' .. name, vim.log.levels.WARN)
      end
    end
  end,

  -- Maintainers: write core plugin revisions from nvim-pack-lock.json to basalt-lock.json.
  lock = function()
    local dir = vim.fn.stdpath('config')
    local fd = io.open(dir .. '/nvim-pack-lock.json', 'r')
    if not fd then
      return vim.notify('Basalt: nvim-pack-lock.json not found', vim.log.levels.ERROR)
    end
    local data = vim.json.decode(fd:read('*a'))
    fd:close()
    local out = { plugins = {} }
    for name, entry in pairs(data.plugins or {}) do
      local p = pack().plugins[name]
      if p and p._core then
        out.plugins[name] = entry
      end
    end
    local wfd = assert(io.open(dir .. '/basalt-lock.json', 'w'))
    wfd:write(vim.json.encode(out, { indent = '  ', sort_keys = true }) .. '\n')
    wfd:close()
    vim.notify('Basalt: wrote basalt-lock.json')
  end,
}

function M.setup()
  vim.api.nvim_create_user_command('Basalt', function(cmd)
    local sub = table.remove(cmd.fargs, 1) or 'profile'
    local fn = M.subcommands[sub]
    if not fn then
      return vim.notify('Basalt: unknown subcommand ' .. sub, vim.log.levels.ERROR)
    end
    fn(cmd.fargs)
  end, {
    nargs = '*',
    desc = 'Basalt plugin management',
    complete = function(arg, line)
      local words = vim.split(line, '%s+', { trimempty = true })
      if #words <= 1 or (#words == 2 and arg ~= '') then
        return vim.tbl_filter(function(s)
          return s:find(arg, 1, true) == 1
        end, vim.tbl_keys(M.subcommands))
      end
      if words[2] == 'load' or words[2] == 'update' then
        return vim.tbl_filter(function(s)
          return s:find(arg, 1, true) == 1
        end, pack().order)
      end
      return {}
    end,
  })
end

return M
