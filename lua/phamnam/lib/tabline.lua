-- Tabs as trapezoids: file icon and name of each tab's active window
local M = {}

local LEFT, RIGHT = "\u{e0ba}", "\u{e0b8}"
local MAX, KEEP = 20, 17

local function set_highlights()
  local c = require("solarized-osaka.colors").setup()
  local hl = vim.api.nvim_set_hl
  hl(0, "PhamnamTab", { fg = c.base0, bg = c.base02 })
  hl(0, "PhamnamTabSep", { fg = c.base02 })
  hl(0, "PhamnamTabActive", { fg = c.base4, bg = c.yellow, bold = true })
  hl(0, "PhamnamTabActiveSep", { fg = c.yellow })
  hl(0, "TabLineFill", {})
end

---@param buf integer
---@return string
local function label(buf)
  if vim.bo[buf].buftype == "terminal" then
    return "[Terminal]"
  end
  local path = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].filetype == "oil" then
    local dir = vim.fn.fnamemodify((path:gsub("^oil://", "")), ":~")
    local length = vim.fn.strchars(dir)
    return length > MAX and "…" .. vim.fn.strcharpart(dir, length - KEEP) or dir
  end
  if path == "" then
    return "[No Name]"
  end
  local name = vim.fs.basename(path)
  local icon = MiniIcons.get("file", name)
  if vim.fn.strchars(name) > MAX then
    name = vim.fn.strcharpart(name, 0, KEEP) .. "…"
  end
  return icon .. " " .. name
end

---@return string
function M.render()
  local out = {}
  for nr, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab))
    local hl = tab == vim.api.nvim_get_current_tabpage() and "PhamnamTabActive" or "PhamnamTab"
    local text = (vim.bo[buf].modified and "[+] " or "") .. label(buf):gsub("%%", "%%%%")
    out[nr] = ("%%#%sSep#%s%%#%s#   %s   %%#%sSep#%s"):format(hl, LEFT, hl, text, hl, RIGHT)
  end
  return table.concat(out) .. "%#TabLineFill#"
end

function M.setup()
  set_highlights()
  vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })
  vim.o.showtabline = 1
  vim.o.tabline = "%!v:lua.Phamnam.tabline.render()"
end

return M
