-- Opt-in extra: nvim-dap for debugging.
local function dap(fn, ...)
  local args = { ... }
  return function()
    require('dap')[fn](unpack(args))
  end
end

return {
  plugins = {
    {
      src = 'mfussenegger/nvim-dap',
      lazy = true,
      keys = {
        { '<leader>db', dap('toggle_breakpoint'), desc = 'Toggle breakpoint' },
        {
          '<leader>dB',
          function()
            require('dap').set_breakpoint(vim.fn.input('Condition: '))
          end,
          desc = 'Conditional breakpoint',
        },
        { '<leader>dc', dap('continue'), desc = 'Continue / start' },
        { '<leader>di', dap('step_into'), desc = 'Step into' },
        { '<leader>do', dap('step_over'), desc = 'Step over' },
        { '<leader>dO', dap('step_out'), desc = 'Step out' },
        {
          '<leader>dr',
          function()
            require('dap').repl.toggle()
          end,
          desc = 'Toggle REPL',
        },
        { '<leader>dl', dap('run_last'), desc = 'Run last' },
        { '<leader>dt', dap('terminate'), desc = 'Terminate' },
      },
      config = function()
        vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DapBreakpoint' })
        vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DapBreakpoint' })
        vim.fn.sign_define('DapStopped', { text = '▶', texthl = 'DapStopped', linehl = 'DapStoppedLine' })
      end,
    },
  },
}
