vim.g.tmux_navigator_no_mappings = 1
vim.pack.add {
  'https://github.com/folke/snacks.nvim',
  'https://github.com/stevearc/oil.nvim',
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/christoomey/vim-tmux-navigator',
}

require('snacks').setup {
  picker = {
    enabled = true,
    sources = { explorer = { layout = { layout = { position = 'right' } } } },
  },
  explorer = { enabled = true, replace_netrw = false },
}


require('oil').setup {
  columns = { 'icon', 'permissions', 'size', 'mtime' },
  keymaps = { ['q'] = { 'actions.close', mode = 'n' } },
  float = { padding = 8, max_width = 0.8, mac_height = 0.8, border = 'rounded' },
}

local function map(key, fn, desc) vim.keymap.set('n', key, fn, { desc = desc }) end
map('\\', function() Snacks.explorer() end, 'File tree')
map('<leader>sf', function() Snacks.picker.files() end, 'Files')
map('<leader>sg', function() Snacks.picker.grep() end, 'Grep')
map('<leader>sw', function() Snacks.picker.grep_word() end, 'Grep word')
map('<leader>sd', function() Snacks.picker.diagnostics() end, 'Diagnostics')
map('<leader>sr', function() Snacks.picker.resume() end, 'Resume')
map('<leader>s.', function() Snacks.picker.recent() end, 'Recent files')
map('<leader>sh', function() Snacks.picker.help() end, 'Help')
map('<leader>sk', function() Snacks.picker.keymaps() end, 'Keymaps')
map('<leader>sn', function() Snacks.picker.files { cwd = vim.fn.stdpath 'config' } end, 'Neovim config')
map('<leader><leader>', function() Snacks.picker.buffers() end, 'Buffers')
map('<leader>/', function() Snacks.picker.lines() end, 'Search buffer')

for key, dir in pairs { h = 'Left', j = 'Down', k = 'Up', l = 'Right' } do
  map('<C-' .. key .. '>', '<cmd>TmuxNavigate' .. dir .. '<cr>', 'Go ' .. dir)
end
