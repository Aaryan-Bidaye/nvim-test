local M = {}
local current = vim.fn.expand '~/.local/state/omarchy/current'
local enabled = true

local function apply()
  local plugin, scheme
  for _, spec in ipairs(dofile(current .. '/theme/neovim.lua')) do
    if spec[1] == 'LazyVim/LazyVim' then
      scheme = spec.opts.colorscheme
    else
      plugin = spec
    end
  end
  assert(plugin and scheme, 'Incomplete Omarchy theme')
  local name = plugin.name or plugin[1]:match '[^/]+$'

  -- Avoid reloading the previous scheme when changing background.
  vim.g.colors_name = nil
  local light = scheme == 'rose-pine-dawn' or scheme == 'catppuccin-latte' or scheme == 'flexoki-light'
  if scheme == 'aether' then
    local rgb = vim.api.nvim_get_color_by_name(plugin.opts.colors.bg)
    local r, g, b = math.floor(rgb / 65536), math.floor(rgb / 256) % 256, rgb % 256
    light = 0.299 * r + 0.587 * g + 0.114 * b > 128
  end
  vim.o.background = light and 'light' or 'dark'

  if scheme == 'aether' then
    -- Use the v3 renderer directly so Aether's own watcher cannot bypass OmarchyToggle.
    vim.api.nvim_exec_autocmds('ColorSchemePre', { pattern = scheme })
    vim.cmd 'highlight clear'
    require('aether.config').setup(plugin.opts)
    require('aether.theme').setup(plugin.opts)
    vim.api.nvim_exec_autocmds('ColorScheme', { pattern = scheme })
  else
    if plugin.config then
      plugin.config()
    elseif plugin.opts then
      require(name).setup(plugin.opts)
    end
    vim.cmd 'highlight clear'
    vim.cmd.colorscheme(scheme)
  end
  vim.cmd 'redraw!'
end

function M.sync()
  local ok, err = pcall(apply)
  if not ok then
    vim.cmd.colorscheme 'cyberdream-muted'
    if vim.uv.fs_stat(current) then
      vim.notify('Omarchy: ' .. tostring(err), vim.log.levels.WARN)
    end
  end
end

function M.setup()
  M.sync()
  vim.api.nvim_create_user_command('OmarchySync', M.sync, {})
  vim.api.nvim_create_user_command('OmarchyToggle', function()
    enabled = not enabled
    if enabled then M.sync() end
    vim.notify('Omarchy sync: ' .. (enabled and 'ON' or 'OFF'))
  end, {})

  -- Omarchy swaps the theme directory, then writes theme.generation.
  if vim.fn.isdirectory(current) == 0 then return end
  local watcher, timer = vim.uv.new_fs_event(), vim.uv.new_timer()
  watcher:start(current, {}, function(err, file)
    if err or file ~= 'theme.generation' or not enabled then return end
    timer:start(100, 0, vim.schedule_wrap(function()
      if enabled then M.sync() end
    end))
  end)
  vim.api.nvim_create_autocmd('VimLeavePre', {
    callback = function()
      watcher:close()
      timer:close()
    end,
  })
end

return M
