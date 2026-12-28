vim.pack.add { 'https://github.com/stevearc/conform.nvim' }

require('conform').setup {
  formatters_by_ft = {
    lua = { 'stylua' }, json = { 'prettier' }, jsonc = { 'prettier' }, css = { 'prettier' },
  },
  format_on_save = function(buf)
    if vim.tbl_contains({ 'c', 'cpp' }, vim.bo[buf].filetype) then return end
    return { timeout_ms = 500, lsp_format = 'fallback' }
  end,
}
vim.keymap.set({ 'n', 'x'}, '<leader>f', function()
  require('conform').format { async = true, lsp_format = 'fallback' }
end, { desc = 'Format' })
