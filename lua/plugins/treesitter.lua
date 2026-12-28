vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
    end
  end,
})

vim.pack.add { { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' } }
require('nvim-treesitter').install {
  'bash', 'c', 'cpp', 'go', 'python', 'rust', 'lua', 'json', 'html', 'css', 'javascript', 'typescript', 'markdown', 'markdown_inline', 'vim', 'vimdoc',
}

vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
})

