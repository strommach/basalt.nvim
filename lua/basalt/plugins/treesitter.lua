-- Treesitter: highlighting and folds use the built-in vim.treesitter. nvim-treesitter
-- (main branch) is loaded only to install or update parsers and queries.
local api, uv = vim.api, vim.uv

local MAX_FILESIZE = 1024 * 1024 -- skip treesitter for files larger than 1 MiB
local attempted = {} ---@type table<string, true>
local warned_cli = false

local function has_parser(lang)
  return #api.nvim_get_runtime_file('parser/' .. lang .. '.*', false) > 0
end

local function can_build()
  if vim.fn.executable('tree-sitter') == 1 then
    return true
  end
  if not warned_cli then
    warned_cli = true
    require('basalt.util').notify('tree-sitter CLI not found; cannot install parsers (see :checkhealth basalt)', vim.log.levels.WARN)
  end
  return false
end

---Install parsers in the background; `on_done` runs once they are available.
local function install(langs, on_done)
  if #langs == 0 or not can_build() then
    return
  end
  local ts = require('nvim-treesitter') -- lazy-loads the plugin
  local task = ts.install(langs, { summary = true })
  if on_done and task and task.await then
    task:await(function(err)
      if not err then
        vim.schedule(on_done)
      end
    end)
  end
end

local function attach(buf, lang, cfg)
  if vim.treesitter.highlighter.active[buf] then
    return
  end
  if not pcall(vim.treesitter.start, buf, lang) then
    return
  end
  if cfg.folds then
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
      vim.wo[win][0].foldmethod = 'expr'
      vim.wo[win][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    end
  end
  if cfg.indent then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local function on_filetype(ev)
  local buf, ft = ev.buf, ev.match
  if vim.bo[buf].buftype ~= '' then
    return
  end
  local stat = uv.fs_stat(api.nvim_buf_get_name(buf))
  if stat and stat.size > MAX_FILESIZE then
    return
  end
  local cfg = require('basalt.config').get().treesitter
  local lang = vim.treesitter.language.get_lang(ft) or ft
  if vim.treesitter.language.add(lang) then
    return attach(buf, lang, cfg)
  end
  if cfg.auto_install and not attempted[lang] then
    attempted[lang] = true
    if not can_build() then
      return
    end
    local ok, available = pcall(function()
      return require('nvim-treesitter').get_available()
    end)
    if ok and vim.list_contains(available, lang) then
      install({ lang }, function()
        if api.nvim_buf_is_valid(buf) and vim.treesitter.language.add(lang) then
          attach(buf, lang, cfg)
        end
      end)
    end
  end
end

local function setup()
  api.nvim_create_autocmd('FileType', {
    group = api.nvim_create_augroup('basalt.treesitter', { clear = true }),
    callback = on_filetype,
  })
  -- Install missing ensure_installed parsers after the UI is up.
  api.nvim_create_autocmd('User', {
    pattern = 'VeryLazy',
    once = true,
    callback = function()
      local missing = vim.tbl_filter(function(lang)
        return not has_parser(lang)
      end, require('basalt.config').get().treesitter.ensure_installed)
      install(missing)
    end,
  })
end

return {
  -- Tiny always-on module: one FileType autocmd, no plugin code.
  { name = 'basalt.treesitter', config = setup },
  {
    src = 'nvim-treesitter/nvim-treesitter',
    version = 'main',
    lazy = true,
    cmd = { 'TSInstall', 'TSUpdate', 'TSUninstall', 'TSLog' },
    build = ':TSUpdate',
  },
}
