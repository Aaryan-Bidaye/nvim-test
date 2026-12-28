vim.pack.add { 'https://github.com/sudo-tee/opencode.nvim' }
require('opencode').setup {}
require('opencode_state').setup()
require('opencode_right').setup()

vim.g.ai_enabled = false
local loaded = false
vim.keymap.set('n', '<leader>at', function()
  if not loaded then
    vim.pack.add { 'https://github.com/zbirenbaum/copilot.lua' }
    require('copilot').setup { suggestion = { auto_trigger = true } } -- <M-l> accepts
    loaded = true
  end
  vim.g.ai_enabled = not vim.g.ai_enabled
  vim.cmd('Copilot ' .. (vim.g.ai_enabled and 'enable' or 'disable'))
  vim.notify('AI ' .. (vim.g.ai_enabled and 'on' or 'off'))
end, { desc = 'Toggle AI' })
