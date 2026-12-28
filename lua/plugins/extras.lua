vim.g.vimtex_view_method = 'zathura_simple'
vim.g.vimtex_imaps_enabled = 0
vim.g.vimtex_quickfix_open_on_warning = 0
vim.pack.add {
  'https://github.com/folke/which-key.nvim',
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/mbbill/undotree',
  'https://github.com/lervag/vimtex',
}

require('which-key').setup { delay = 1000 }
require('mini.ai').setup { n_lines = 500 }
require('mini.surround').setup()
require('mini.pairs').setup()
