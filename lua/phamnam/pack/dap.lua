-- Loaded by pack/keymaps.lua the first time a debug key is used
local dap, dapui = require("dap"), require("dapui")

dapui.setup()
require("nvim-dap-virtual-text").setup({})
require("dap-go").setup({ delve = { path = Phamnam.adapter.path("dlv") } })

vim.api.nvim_set_hl(0, "DapStoppedLine", { default = true, link = "Visual" })
local sign = vim.fn.sign_define
sign("DapBreakpoint", { text = "\u{f111}", texthl = "DiagnosticError" })
sign("DapBreakpointCondition", { text = "\u{f059}", texthl = "DiagnosticError" })
sign("DapBreakpointRejected", { text = "\u{f06a}", texthl = "DiagnosticError" })
sign("DapLogPoint", { text = "\u{f075}", texthl = "DiagnosticInfo" })
sign("DapStopped", { text = "\u{f061}", texthl = "DiagnosticWarn", linehl = "DapStoppedLine" })

dap.listeners.after.event_initialized["dapui"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui"] = function()
  dapui.close()
end

dap.adapters["pwa-node"] = {
  type = "server",
  host = "localhost",
  port = "${port}",
  executable = Phamnam.adapter.js_debug(),
}
for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact" }) do
  dap.configurations[ft] = {
    { type = "pwa-node", request = "launch", name = "Launch file", program = "${file}", cwd = "${workspaceFolder}" },
    {
      type = "pwa-node",
      request = "attach",
      name = "Attach",
      processId = require("dap.utils").pick_process,
      cwd = "${workspaceFolder}",
    },
  }
end

return dap
