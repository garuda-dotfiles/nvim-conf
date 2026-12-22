-- Extra lualine components
local M = {}

---Project root name, shown only when it differs from the working directory
M.root = {
  function()
    return "\u{f1b2} " .. vim.fs.basename(Phamnam.root.get())
  end,
  cond = function()
    return Phamnam.root.get() ~= vim.uv.cwd()
  end,
  color = function()
    return { fg = Snacks.util.color("Special") }
  end,
}

---Register being recorded; cmdheight 0 hides the built-in message
M.macro = {
  function()
    return "\u{f111} " .. vim.fn.reg_recording()
  end,
  cond = function()
    return vim.fn.reg_recording() ~= ""
  end,
  color = function()
    return { fg = Snacks.util.color("DiagnosticError"), gui = "bold" }
  end,
}

return M
