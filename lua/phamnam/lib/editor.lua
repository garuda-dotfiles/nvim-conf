local M = {}

---@param text string
---@param message string
local function copy(text, message)
  vim.fn.setreg("+", text)
  vim.notify(message)
end

---Copy the file path with the cursor line, e.g. lua/init.lua#L12
---@param modifier string "%:." for relative, "%:p" for absolute
function M.yank_path(modifier)
  local path = vim.fn.expand(modifier)
  if path == "" then
    return vim.notify("Buffer has no file name", vim.log.levels.WARN)
  end
  path = path .. "#L" .. vim.fn.line(".")
  copy(path, "Copied " .. path)
end

local short_lang = { typescriptreact = "tsx", javascriptreact = "jsx", typescript = "ts", javascript = "js" }

---Copy the selected lines as a Markdown code block with filename and line attributes
function M.yank_codeblock()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return vim.notify("Buffer has no file name", vim.log.levels.WARN)
  end
  local first, last = vim.fn.line("v"), vim.fn.line(".")
  if first > last then
    first, last = last, first
  end
  local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
  local lang = short_lang[vim.bo.filetype] or vim.bo.filetype
  local name = vim.fs.relpath(Phamnam.root.get(), file) or file
  table.insert(lines, 1, ('```%s filename="%s" line=%d'):format(lang, name, first))
  table.insert(lines, "```")
  copy(table.concat(lines, "\n"), ("Copied %d lines as a code block"):format(last - first + 1))
  vim.api.nvim_input("<Esc>")
end

---@param should_close fun(buf: integer): boolean
---@param kind string
local function close_buffers(should_close, kind)
  local closed, unsaved = 0, 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and #vim.fn.win_findbuf(buf) == 0 and should_close(buf) then
      if vim.bo[buf].modified then
        unsaved = unsaved + 1
      else
        vim.api.nvim_buf_delete(buf, {})
        closed = closed + 1
      end
    end
  end
  local message = ("Closed %d %s buffers"):format(closed, kind)
  vim.notify(unsaved > 0 and ("%s, kept %d unsaved"):format(message, unsaved) or message)
end

function M.close_hidden_buffers()
  close_buffers(function()
    return true
  end, "hidden")
end

function M.close_nameless_buffers()
  close_buffers(function(buf)
    return vim.api.nvim_buf_get_name(buf) == ""
  end, "nameless")
end

---Open the project's package.json in a centered float
function M.open_package_json()
  local path = vim.fs.joinpath(Phamnam.root.get(), "package.json")
  if not vim.uv.fs_stat(path) then
    return vim.notify("No package.json in " .. vim.fs.dirname(path), vim.log.levels.WARN)
  end
  local buf = vim.fn.bufadd(path)
  vim.bo[buf].buflisted = true
  local width, height = math.floor(vim.o.columns * 0.8), math.floor(vim.o.lines * 0.8)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2),
    title = " package.json ",
    title_pos = "center",
  })
  for _, lhs in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", lhs, "<Cmd>close<CR>", { buffer = buf, nowait = true })
  end
  vim.api.nvim_create_autocmd("WinClosed", {
    pattern = tostring(win),
    once = true,
    callback = function()
      for _, lhs in ipairs({ "q", "<Esc>" }) do
        pcall(vim.keymap.del, "n", lhs, { buffer = buf })
      end
    end,
  })
end

return M
