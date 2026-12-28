local gh = 'https://github.com/'

vim.pack.add {
  gh .. 'nvim-lualine/lualine.nvim',
  { src = gh .. 'omacom/aether.nvim', name = 'aether', version = 'v3' },
  { src = gh .. 'catppuccin/nvim', name = 'catppuccin' },
  { src = gh .. 'rose-pine/neovim', name = 'rose-pine' },
  gh .. 'scottmckendry/cyberdream.nvim',
  gh .. 'folke/tokyonight.nvim',
  gh .. 'ellisonleao/gruvbox.nvim',
  gh .. 'rebelot/kanagawa.nvim',
  gh .. 'neanias/everforest-nvim',
  gh .. 'EdenEast/nightfox.nvim',
  gh .. 'kepano/flexoki-neovim',
  gh .. 'tahayvr/matteblack.nvim',
  gh .. 'ficcdaf/ashen.nvim',
  gh .. 'OldJobobo/retro-82.nvim',
  gh .. 'omacom-io/lumon.nvim',
  gh .. 'bjarneo/hackerman.nvim', -- needs aether
}

require 'theme'
require('lualine').setup { options = { globalstatus = false } }
