local groups = {
  'Normal',
  'NormalNC',
  'NormalFloat',
  'EndOfBuffer',
  'SignColumn',
  'FloatBorder',
  'Pmenu',
  'TelescopeNormal',
  'TelescopeBorder',
  'TelescopePromptNormal',
  'TelescopePromptBorder',
  'TelescopeResultsNormal',
  'TelescopeResultsBorder',
  'TelescopePreviewNormal',
  'TelescopePreviewBorder',
  'WhichKeyNormal',
  'WhichKeyFloat',
  'LazyNormal',
  'MasonNormal',
  'OilNormal',
  'CmpPmenu',
}

vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('ThemeTransparency', { clear = true }),
  callback = function()
    -- A border with no background inherits the popup fill. Match the editor before clearing Normal.
    local bg = vim.api.nvim_get_hl(0, { name = 'Normal', link = false }).bg
    if bg then
      for _, group in ipairs { 'BlinkCmpMenuBorder', 'BlinkCmpDocBorder', 'BlinkCmpSignatureHelpBorder' } do
        local hl = vim.api.nvim_get_hl(0, { name = group, link = false, create = false })
        if hl.bg then
          hl.bg = bg
          vim.api.nvim_set_hl(0, group, hl)
        end
      end
    end
    for _, group in ipairs(groups) do
      local hl = vim.api.nvim_get_hl(0, { name = group, link = false, create = false })
      if hl.bg or hl.ctermbg then
        hl.bg, hl.ctermbg = nil, nil
        vim.api.nvim_set_hl(0, group, hl)
      end
    end
  end,
})

require('omarchy').setup()
