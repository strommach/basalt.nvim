-- File explorer: oil.nvim (edit the filesystem like a buffer). Replaces netrw.
local function has_icons()
  local pack = require('basalt.pack')
  return (pack.plugins['mini.icons'] or pack.plugins['nvim-web-devicons'] or {})._enabled == true
end

return {
  {
    src = 'stevearc/oil.nvim',
    cmd = 'Oil',
    dependencies = { 'mini.icons', 'nvim-web-devicons' },
    keys = {
      { '-', '<cmd>Oil<cr>', desc = 'Open parent directory' },
      {
        '<leader>e',
        function()
          require('oil').toggle_float()
        end,
        desc = 'Explorer (float)',
      },
    },
    init = function(p)
      -- Load oil when a directory buffer is entered (e.g. `nvim .` or `:e src/`).
      vim.api.nvim_create_autocmd('BufEnter', {
        group = vim.api.nvim_create_augroup('basalt.explorer', { clear = true }),
        callback = function(ev)
          if p.loaded then
            return true -- delete this autocmd
          end
          if ev.file ~= '' and vim.bo[ev.buf].buftype == '' and vim.fn.isdirectory(ev.file) == 1 then
            if require('basalt.pack').load(p, 'directory ' .. ev.file) then
              require('oil').open(ev.file)
            end
            return true
          end
        end,
      })
    end,
    config = function(_, opts)
      local merge = require('basalt.config').merge
      local defaults = {
        default_file_explorer = true,
        columns = has_icons() and { 'icon' } or {},
        skip_confirm_for_simple_edits = true,
        watch_for_changes = false,
        view_options = { show_hidden = true },
        float = { max_width = 0.6, max_height = 0.7 },
        keymaps = {
          ['q'] = { 'actions.close', mode = 'n' },
          ['<C-h>'] = false, -- keep window navigation
          ['<C-l>'] = false,
          ['<C-r>'] = 'actions.refresh',
          ['<C-s>'] = { 'actions.select', opts = { vertical = true } },
        },
      }
      require('oil').setup(merge(merge(defaults, require('basalt.config').get().explorer), opts or {}))
    end,
  },
}
