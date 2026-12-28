-- Tells the opencode agent it was launched from Neovim, and what is open here.
-- Each message gets a short note with the socket path and buffer details.
-- Buffer text is never included; the agent can read it through the socket.
--
-- Wraps ChatContext.capture_message, which is internal to opencode.nvim. If an
-- update changes it, the note disappears but chat keeps working.
local M = {}

local function describe(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  return {
    buffer = buf,
    name = name ~= '' and name or '[No Name]',
    filetype = vim.bo[buf].filetype,
    buftype = vim.bo[buf].buftype,
    lines = vim.api.nvim_buf_line_count(buf),
    unsaved_changes = vim.bo[buf].modified,
  }
end

local function is_panel(buf) return vim.bo[buf].filetype:match '^opencode' ~= nil end

-- The window being worked in: the current one, or the last one before the panel.
local function code_window(wins)
  local state = require 'opencode.state'
  for _, win in ipairs { vim.api.nvim_get_current_win(), state.last_code_win_before_opencode or -1 } do
    if vim.tbl_contains(wins, win) then return win end
  end
  return wins[1]
end

function M.collect()
  local wins = vim.tbl_filter(
    function(win) return vim.api.nvim_win_get_config(win).relative == '' and not is_panel(vim.api.nvim_win_get_buf(win)) end,
    vim.api.nvim_tabpage_list_wins(0)
  )

  local info = {
    context_type = 'nvim',
    note = 'The user is chatting from inside Neovim. This is a snapshot from when the message was sent, without buffer text. '
      .. 'To read live state or unsaved text: nvim --server <socket> --remote-expr <expr>. '
      .. 'Do not change Neovim state unless the user asks.',
    socket = vim.v.servername,
    cwd = vim.fn.getcwd(),
    other_windows = {},
  }

  local current = code_window(wins)
  if current then
    local cursor = vim.api.nvim_win_get_cursor(current)
    info.current = describe(vim.api.nvim_win_get_buf(current))
    info.current.cursor = { line = cursor[1], column = cursor[2] + 1 }
  end
  for _, win in ipairs(wins) do
    if win ~= current then table.insert(info.other_windows, describe(vim.api.nvim_win_get_buf(win))) end
  end
  return info
end

function M.setup()
  local ok, chat = pcall(require, 'opencode.context.chat_context')
  if not ok or type(chat.capture_message) ~= 'function' then
    vim.notify('opencode_state: opencode.nvim changed, Neovim details are off', vim.log.levels.WARN)
    return
  end
  if M.original then return end
  M.original = chat.capture_message

  chat.capture_message = function(...)
    local captured = M.original(...)
    pcall(function()
      if require('opencode.config').context.enabled == false then return end
      local part = { text = vim.json.encode(M.collect()), source = { kind = 'nvim' } }
      table.insert(captured.automatic, { key = 'nvim', part = part, present = true, cleared = part })
    end)
    return captured
  end
end

return M
