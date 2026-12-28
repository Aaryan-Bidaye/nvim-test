vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/rcarriga/nvim-dap-ui',
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/leoluz/nvim-dap-go',
}

local dap, ui = require 'dap', require 'dapui'
ui.setup()
require('dap-go').setup()

dap.adapters.codelldb = { type = 'executable', command = 'codelldb' }
dap.configurations.cpp = {
  {
    name = 'Launch',
    type = 'codelldb',
    request = 'launch',
    cwd = '${workspaceFolder}',
    program = function() return vim.fn.input('Program: ', vim.fn.getcwd() .. '/', 'file') end,
  },
}
dap.configurations.c = dap.configurations.cpp

dap.listeners.after.event_initialized.dapui = function() ui.open() end
dap.listeners.before.event_terminated.dapui = function() ui.close() end
dap.listeners.before.event_exited.dapui = function() ui.close() end

vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug: continue' })
vim.keymap.set('n', '<F1>', dap.step_into, { desc = 'Debug: step into' })
vim.keymap.set('n', '<F2>', dap.step_over, { desc = 'Debug: step over' })
vim.keymap.set('n', '<F3>', dap.step_out, { desc = 'Debug: step out' })
vim.keymap.set('n', '<F7>', ui.toggle, { desc = 'Debug: toggle ui' })
vim.keymap.set('n', '<leader>bb', dap.toggle_breakpoint, { desc = 'Breakpoint' })
