local M = {}

---Also send notifications to the desktop while Neovim is unfocused
function M.setup()
  if vim.fn.executable("notify-send") == 0 then
    return
  end
  local focused = true
  vim.api.nvim_create_autocmd({ "FocusGained", "FocusLost" }, {
    callback = function(ev)
      focused = ev.event == "FocusGained"
    end,
  })
  local notify = vim.notify
  vim.notify = function(msg, level, opts) ---@diagnostic disable-line: duplicate-set-field
    if not focused then
      vim.system({ "notify-send", "--app-name=Neovim", "--", opts and opts.title or "Neovim", tostring(msg) })
    end
    return notify(msg, level, opts)
  end
end

return M
