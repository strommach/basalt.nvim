local M = {}

function M.setup()
  local group = vim.api.nvim_create_augroup('basalt', { clear = true })
  local au = function(event, opts)
    opts.group = group
    vim.api.nvim_create_autocmd(event, opts)
  end

  au('TextYankPost', {
    desc = 'Highlight yanked text',
    callback = function()
      vim.hl.on_yank({ timeout = 150 })
    end,
  })

  au('BufReadPost', {
    desc = 'Restore last cursor position',
    callback = function(ev)
      local ft = vim.bo[ev.buf].filetype
      if ft == 'gitcommit' or ft == 'gitrebase' or vim.b[ev.buf].basalt_restored then
        return
      end
      vim.b[ev.buf].basalt_restored = true
      local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
      if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
        pcall(vim.api.nvim_win_set_cursor, 0, mark)
      end
    end,
  })

  au('VimResized', {
    desc = 'Equalize splits on resize',
    command = 'wincmd =',
  })

  au({ 'FocusGained', 'TermClose', 'TermLeave' }, {
    desc = 'Reload files changed outside Neovim',
    callback = function()
      if vim.o.buftype ~= 'nofile' then
        vim.cmd.checktime()
      end
    end,
  })

  au('FileType', {
    desc = 'Close utility windows with q',
    pattern = { 'help', 'man', 'qf', 'checkhealth', 'nvim-pack', 'lspinfo', 'startuptime' },
    callback = function(ev)
      vim.bo[ev.buf].buflisted = false
      vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = ev.buf, silent = true, nowait = true })
    end,
  })

  au('BufWritePre', {
    desc = 'Create missing parent directories on save',
    callback = function(ev)
      if ev.match:match('^%w%w+:[\\/][\\/]') then
        return
      end
      local file = vim.uv.fs_realpath(ev.match) or ev.match
      vim.fn.mkdir(vim.fn.fnamemodify(file, ':p:h'), 'p')
    end,
  })
end

return M
