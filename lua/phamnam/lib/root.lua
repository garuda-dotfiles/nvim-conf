local M = {}

local markers = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

---Project root of the current buffer, or the working directory
---@return string
function M.get()
  local cwd = vim.uv.cwd() or vim.fn.getcwd()
  if vim.bo.buftype ~= "" then
    return cwd
  end
  return vim.fs.root(0, { markers }) or cwd
end

return M
