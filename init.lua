vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

require 'ui'
require 'options'
require 'keymaps'
require 'autocmd'
require 'togterm'
require('coderunner').setup { terminal = 'split', set_keymaps = true }

require 'plugins.navigation'
require 'plugins.treesitter'
require 'plugins.lsp'
require 'plugins.completion'
require 'plugins.format'
require 'plugins.debug'
require 'plugins.git'
require 'plugins.ai'
require 'plugins.extras'
require 'plugins.looks'

local jt = require 'jupynvim'
jt.setup()
require('jupynvim.ipynb').setup {
  send = function(cells)
    jt.start()
    jt.send(cells)
  end,
}
