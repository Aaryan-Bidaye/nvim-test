vim.pack.add {
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
  'https://github.com/folke/lazydev.nvim',
}

require('mason').setup { ui = { border = 'rounded' } }
require('mason-tool-installer').setup {
  ensure_installed = {
    'gopls', 'pyright', 'rust-analyzer', 'lua-language-server', 'stylua', 'prettier', 'codelldb', 'delve', 'ruff',
  },
}
require('lazydev').setup {}

vim.lsp.config('clangd', { cmd = { 'clangd', '--background-index', '--clang-tidy' } })
vim.lsp.config('lua_ls', { settings = { Lua = { completion = { callSnippet = 'Replace' } } } })
vim.lsp.enable { 'clangd', 'gopls', 'pyright', 'rust_analyzer', 'lua_ls', 'ruff', }

vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  virtual_text = { source = 'if_many', spacing = 2 },
}

-- grn (rename) and gra (code action) are already built in
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local function map(key, fn, desc) vim.keymap.set('n', key, fn, { buffer = ev.buf, desc = desc }) end
    map('grd', function() Snacks.picker.lsp_definitions() end, 'Definition')
    map('grr', function() Snacks.picker.lsp_references() end, 'References')
    map('gW', function() Snacks.picker.lsp_workspace_symbols() end, 'Workspace symbols')
  end,
})
