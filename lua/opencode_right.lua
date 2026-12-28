-- Keeps the opencode panel at the right edge when other splits open past it.
-- opencode.nvim only chooses its side when it opens, so a later right-hand split
-- (like the file tree) would otherwise leave it in the middle.
local M = {}

-- Panel width while it was last in place. Neovim evens out splits as a new one
-- opens, so by the time we move the panel its current width is already wrong.
local settled = {}

-- True between moving the panel and the final pass, while the new split may still
-- be resizing itself. Widths seen then are restored, not remembered.
local moving = false

-- The panel's stacked windows, top to bottom. Floats (footer) follow on their own.
local function panel_windows(windows)
  local wins = {}
  for _, key in ipairs { 'tab_strip_win', 'output_win', 'input_win' } do
    local win = windows[key]
    if win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative == '' then
      table.insert(wins, win)
    end
  end
  table.sort(wins, function(a, b) return vim.api.nvim_win_get_position(a)[1] < vim.api.nvim_win_get_position(b)[1] end)
  return wins
end

-- Put widths back: code splits share what's left, sidebars and the panel keep theirs.
local function restore_widths(output)
  local widths = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if win ~= output and vim.api.nvim_win_get_config(win).relative == '' and vim.wo[win].winfixwidth then
      widths[win] = vim.api.nvim_win_get_width(win)
    end
  end
  for _, win in ipairs(panel_windows(require('opencode.state').windows)) do
    widths[win] = nil
  end

  if vim.o.equalalways then vim.cmd 'horizontal wincmd =' end
  for win, width in pairs(widths) do
    vim.api.nvim_win_set_width(win, width)
  end
  if settled.win == output then vim.api.nvim_win_set_width(output, settled.width) end
end

---@param final? boolean the new split is fully open, so widths can settle
function M.fix(final)
  local windows = require('opencode.state').windows
  local output = windows and windows.output_win
  if not output or windows.position ~= 'right' or not vim.api.nvim_win_is_valid(output) then
    moving = false
    return
  end
  if vim.api.nvim_win_get_tabpage(output) ~= vim.api.nvim_get_current_tabpage() then return end

  local width = vim.api.nvim_win_get_width(output)
  if vim.api.nvim_win_get_position(output)[2] + width < vim.o.columns then
    local wins = panel_windows(windows)
    local heights = vim.tbl_map(vim.api.nvim_win_get_height, wins)

    -- Move the first window to the far right, then stack the rest under it.
    moving = true
    vim.api.nvim_win_set_config(wins[1], { win = -1, split = 'right' })
    for i = 2, #wins do
      vim.api.nvim_win_set_config(wins[i], { win = wins[i - 1], split = 'below' })
    end
    restore_widths(output)
    for i, win in ipairs(wins) do
      if win ~= output then vim.api.nvim_win_set_height(win, heights[i]) end
    end
  elseif moving then
    restore_widths(output)
  elseif width < vim.o.columns then
    settled = { win = output, width = width }
  end
  if final then moving = false end
end

function M.setup()
  local group = vim.api.nvim_create_augroup('OpencodeRight', { clear = true })

  -- Move the panel as the split is created, before Neovim draws, so it never
  -- flickers through the middle. If that fails, the pass below still fixes it.
  vim.api.nvim_create_autocmd('WinNew', {
    group = group,
    callback = function()
      if vim.api.nvim_win_get_config(0).relative == '' then pcall(M.fix) end
    end,
  })

  -- The file tree shrinks after it opens, giving its spare width to the panel. It
  -- then sets up its search box and list; put the widths back before those open.
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = 'snacks_picker_*',
    callback = function()
      if moving then pcall(M.fix) end
    end,
  })

  -- Final pass once everything is open; also remembers the panel's width.
  local pending = false
  vim.api.nvim_create_autocmd({ 'WinNew', 'WinResized', 'TabEnter' }, {
    group = group,
    callback = function()
      if pending then return end
      pending = true
      vim.schedule(function()
        pending = false
        M.fix(true)
      end)
    end,
  })
end

return M
