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

---lazygit "os" config. The commands are POSIX sh, so Windows keeps the snacks default.
---@return table?
function M.os_config()
  if vim.fn.has("win32") == 1 then
    return nil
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
