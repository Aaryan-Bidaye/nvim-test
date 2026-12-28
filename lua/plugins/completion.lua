vim.pack.add {
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' },
  'https://github.com/rafamadriz/friendly-snippets',
}

require('blink.cmp').setup {
  keymap = { preset = 'default' }, -- <C-y> accepts
  completion = { documentation = { auto_show = true, auto_show_delay_ms = 500 } },
  signature = { enabled = true },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'lazydev', 'buffer' },
    providers = { lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 } },
  },
}


