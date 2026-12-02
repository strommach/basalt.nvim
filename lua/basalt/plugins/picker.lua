-- Fuzzy finder: fzf-lua (requires the `fzf` binary; `rg` and `fd` recommended).
local function fzf(picker, opts)
  return function()
    require('fzf-lua')[picker](opts)
  end
end

local function has_icons()
  local pack = require('basalt.pack')
  return (pack.plugins['mini.icons'] or pack.plugins['nvim-web-devicons'] or {})._enabled == true
end

return {
  {
    src = 'ibhagwan/fzf-lua',
    cmd = 'FzfLua',
    -- Optional: used only when the 'icons' extra (or a user spec) registers them.
    dependencies = { 'mini.icons', 'nvim-web-devicons' },
    keys = {
      { '<leader><space>', fzf('files'), desc = 'Find files' },
      { '<leader>ff', fzf('files'), desc = 'Find files' },
      { '<leader>fg', fzf('live_grep'), desc = 'Live grep' },
      { '<leader>/', fzf('live_grep'), desc = 'Live grep' },
      { '<leader>fw', fzf('grep_cword'), desc = 'Grep word under cursor' },
      { '<leader>fw', fzf('grep_visual'), desc = 'Grep selection', mode = 'x' },
      { '<leader>fb', fzf('buffers'), desc = 'Buffers' },
      { '<leader>,', fzf('buffers'), desc = 'Buffers' },
      { '<leader>fr', fzf('oldfiles'), desc = 'Recent files' },
      { '<leader>fh', fzf('helptags'), desc = 'Help tags' },
      { '<leader>fk', fzf('keymaps'), desc = 'Keymaps' },
      { '<leader>fc', fzf('commands'), desc = 'Commands' },
      { '<leader>fd', fzf('diagnostics_document'), desc = 'Document diagnostics' },
      { '<leader>fD', fzf('diagnostics_workspace'), desc = 'Workspace diagnostics' },
      { '<leader>fs', fzf('lsp_document_symbols'), desc = 'Document symbols' },
      { '<leader>fS', fzf('lsp_live_workspace_symbols'), desc = 'Workspace symbols' },
      { '<leader>fR', fzf('lsp_references'), desc = 'LSP references' },
      { '<leader>fq', fzf('quickfix'), desc = 'Quickfix list' },
      { '<leader>f.', fzf('resume'), desc = 'Resume last picker' },
      { '<leader>gs', fzf('git_status'), desc = 'Git status' },
      { '<leader>gc', fzf('git_commits'), desc = 'Git commits' },
    },
    init = function(p)
      -- Route vim.ui.select (code actions, etc.) through fzf-lua, loading it on first use.
      local original, wrapper = vim.ui.select, nil
      wrapper = function(...)
        require('basalt.pack').load(p, 'vim.ui.select')
        if vim.ui.select == wrapper then
          vim.ui.select = original -- fzf-lua failed to load or register
        end
        return vim.ui.select(...)
      end
      vim.ui.select = wrapper
    end,
    config = function(_, opts)
      local icons = has_icons()
      local merge = require('basalt.config').merge
      local defaults = {
        'default-title',
        fzf_colors = true,
        winopts = {
          height = 0.85,
          width = 0.85,
          preview = { layout = 'flex', flip_columns = 120 },
        },
        defaults = { file_icons = icons, git_icons = false },
        files = { cwd_prompt = false },
        ui_select = { winopts = { height = 0.4, width = 0.6 } },
      }
      require('fzf-lua').setup(merge(merge(defaults, require('basalt.config').get().picker), opts or {}))
      require('fzf-lua').register_ui_select(nil, true)
    end,
  },
}
