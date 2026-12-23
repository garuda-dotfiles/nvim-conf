-- Pressing e in lazygit opens the file in the window lazygit was launched from
local M = {}

local origin ---@type integer?

function M.open()
  origin = vim.api.nvim_get_current_win()
  Snacks.lazygit({ cwd = Phamnam.root.get() })
end

---Called by the edit command below, through nvim --remote-send
function M.focus_origin()
  if origin and vim.api.nvim_win_is_valid(origin) then
    vim.api.nvim_set_current_win(origin)
  end
end

---Close lazygit and open a file in the window it was launched from. Called by the edit command on Windows.
---@param file string
---@param line integer 0 keeps the cursor where it was
---@return string
function M.edit(file, line)
  -- Closing the window also ends the process that is waiting for this reply, so reply first
  vim.schedule(function()
    if vim.bo.filetype == "snacks_terminal" then
      vim.cmd.stopinsert()
      vim.cmd.close()
    end
    M.focus_origin()
    vim.cmd.edit(vim.fn.fnameescape(file))
    if line > 0 then
      pcall(vim.api.nvim_win_set_cursor, 0, { line, 0 })
    end
  end)
  return ""
end

---Edit commands for cmd.exe. lazygit's own preset sends "q" with --remote-send, which hangs there.
---@return table
local function windows_config()
  -- {{filename}} comes with its own double quotes, so the ones around the expression stop before it
  local remote = [[nvim --server "%%NVIM%%" --remote-expr "v:lua.Phamnam.lazygit.edit("'{{filename}}'", %s)"]]
  local wrap = "if not defined NVIM (%s) else (%s)"
  return {
    edit = wrap:format("nvim -- {{filename}}", remote:format("0")),
    editAtLine = wrap:format("nvim +{{line}} -- {{filename}}", remote:format("{{line}}")),
    editInTerminal = false,
  }
end

---lazygit "os" config. The commands are cmd.exe on Windows and POSIX sh elsewhere.
---@return table
function M.os_config()
  if vim.fn.has("win32") == 1 then
    return windows_config()
  end
  local remote = 'nvim --server "$NVIM"'
  local open = table.concat({
    remote .. ' --remote-send "q"',
    remote .. ' --remote-send "<Cmd>lua Phamnam.lazygit.focus_origin()<CR>"',
    remote .. " --remote {{filename}}",
  }, " && ")
  local wrap = 'if [ -z "$NVIM" ]; then %s; else %s; fi'
  return {
    edit = wrap:format("nvim -- {{filename}}", open),
    editAtLine = wrap:format(
      "nvim +{{line}} -- {{filename}}",
      open .. " && " .. remote .. ' --remote-send ":{{line}}<CR>"'
    ),
  }
end

return M
