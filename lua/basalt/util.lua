local M = {}

---Delete a buffer without closing its window.
---@param buf? integer
function M.bufdelete(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  if vim.bo[buf].modified then
    local choice = vim.fn.confirm(('Save changes to %q?'):format(vim.fn.bufname(buf)), '&Yes\n&No\n&Cancel')
    if choice == 1 then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd.write()
      end)
    elseif choice ~= 2 then
      return
    end
  end
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.api.nvim_win_call(win, function()
      local alt = vim.fn.bufnr('#')
      if alt > 0 and alt ~= buf and vim.bo[alt].buflisted then
        vim.api.nvim_win_set_buf(win, alt)
      elseif not pcall(vim.cmd.bprevious) or vim.api.nvim_win_get_buf(win) == buf then
        vim.api.nvim_win_set_buf(win, vim.api.nvim_create_buf(true, false))
      end
    end)
  end
  if vim.api.nvim_buf_is_valid(buf) then
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
  end
end

---@param msg string
---@param level? integer
function M.notify(msg, level)
  vim.notify('Basalt: ' .. msg, level or vim.log.levels.INFO)
end

return M
