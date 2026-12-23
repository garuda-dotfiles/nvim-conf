-- Debug adapters installed by mason
local M = {}

local windows = vim.fn.has("win32") == 1

local windows_exe = {
  codelldb = "codelldb/extension/adapter/codelldb.exe",
  dlv = "delve/dlv.exe",
}

---Path of an adapter. On Windows mason/bin only has .cmd wrappers: Neovim crashes when it starts
---codelldb through one, and stopping a session kills the wrapper but not the adapter.
---@param name "codelldb"|"dlv"
---@return string
function M.path(name)
  return windows and vim.fs.joinpath(vim.env.MASON, "packages", windows_exe[name]) or vim.fn.exepath(name)
end

---Command that starts the JavaScript debug server
---@return table
function M.js_debug()
  if not windows then
    return { command = vim.fn.exepath("js-debug-adapter"), args = { "${port}" } }
  end
  -- The node on PATH may be a version manager's shim, which leaves the real node running when killed
  local node = vim.trim(vim.system({ "node", "-p", "process.execPath" }, { text = true }):wait().stdout or "")
  local server = vim.fs.joinpath(vim.env.MASON, "packages/js-debug-adapter/js-debug/src/dapDebugServer.js")
  return { command = node ~= "" and node or "node", args = { server, "${port}" }, detached = false }
end

return M
