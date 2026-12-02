-- Opt-in extra: gitsigns.nvim for git hunk signs, navigation, and staging.
return {
  plugins = {
    {
      src = 'lewis6991/gitsigns.nvim',
      event = { 'BufReadPre', 'BufNewFile' },
      opts = {
        signs = {
          add = { text = '▎' },
          change = { text = '▎' },
          delete = { text = '▁' },
          topdelete = { text = '▔' },
          changedelete = { text = '▎' },
        },
        on_attach = function(buf)
          local gs = require('gitsigns')
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
          end
          map('n', ']h', function() gs.nav_hunk('next') end, 'Next git hunk')
          map('n', '[h', function() gs.nav_hunk('prev') end, 'Prev git hunk')
          map('n', '<leader>ghs', gs.stage_hunk, 'Stage hunk')
          map('n', '<leader>ghr', gs.reset_hunk, 'Reset hunk')
          map('n', '<leader>ghp', gs.preview_hunk_inline, 'Preview hunk')
          map('n', '<leader>ghb', function() gs.blame_line({ full = true }) end, 'Blame line')
        end,
      },
    },
  },
}
