-- Native completion: vim.lsp.completion in LSP buffers, 'autocomplete' (buffer words)
-- everywhere else. No plugin. Swap for blink.cmp with the 'blink' extra.
local function setup()
  local cfg = require('basalt.config').get().completion

  if cfg.buffer_words then
    vim.o.complete = '.^10,w^5,b^5'
    vim.o.autocomplete = true
  end

  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('basalt.completion', { clear = true }),
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if not client or not client:supports_method('textDocument/completion') then
        return
      end
      if cfg.autotrigger then
        -- Request completions on every word character, not only on '.' or ':'.
        local provider = client.server_capabilities.completionProvider
        local chars = provider.triggerCharacters or {}
        local seen = {}
        for _, c in ipairs(chars) do
          seen[c] = true
        end
        for c in ('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_'):gmatch('.') do
          if not seen[c] then
            chars[#chars + 1] = c
          end
        end
        provider.triggerCharacters = chars
      end
      -- LSP drives the popup here; avoid a second buffer-word popup.
      vim.bo[ev.buf].autocomplete = false
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = cfg.autotrigger })
    end,
  })

  local pumvisible = function()
    return vim.fn.pumvisible() == 1
  end
  local map = function(lhs, rhs, desc)
    vim.keymap.set({ 'i', 's' }, lhs, rhs, { expr = true, silent = true, desc = desc })
  end

  map('<Tab>', function()
    if pumvisible() then
      return '<C-n>'
    elseif vim.snippet.active({ direction = 1 }) then
      return '<cmd>lua vim.snippet.jump(1)<cr>'
    end
    return '<Tab>'
  end, 'Next completion / snippet field')

  map('<S-Tab>', function()
    if pumvisible() then
      return '<C-p>'
    elseif vim.snippet.active({ direction = -1 }) then
      return '<cmd>lua vim.snippet.jump(-1)<cr>'
    end
    return '<S-Tab>'
  end, 'Previous completion / snippet field')

  vim.keymap.set('i', '<CR>', function()
    if pumvisible() and vim.fn.complete_info({ 'selected' }).selected ~= -1 then
      return '<C-y>'
    end
    return '<CR>'
  end, { expr = true, silent = true, desc = 'Accept completion' })

  vim.keymap.set('i', '<C-Space>', function()
    if #vim.lsp.get_clients({ bufnr = 0, method = 'textDocument/completion' }) > 0 then
      vim.lsp.completion.get()
    else
      vim.api.nvim_feedkeys(vim.keycode('<C-x><C-n>'), 'n', false)
    end
  end, { desc = 'Trigger completion' })
end

return {
  {
    name = 'basalt.completion',
    enabled = function()
      return not require('basalt.config').get().extras_enabled.blink
    end,
    -- LspAttach is replayed for this module's autocmds when it is the trigger.
    event = { 'InsertEnter', 'LspAttach' },
    config = setup,
  },
}
