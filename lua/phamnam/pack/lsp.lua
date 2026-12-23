-- Per-server settings live in after/lsp/<name>.lua
require("mason").setup()

local windows = vim.fn.has("win32") == 1

local tools = {
  -- servers (gopls comes from "go install" and rust-analyzer from rustup, see README)
  "css-lsp",
  "eslint-lsp",
  "html-lsp",
  "json-lsp",
  "lua-language-server",
  "marksman",
  "oxlint",
  "tailwindcss-language-server",
  "vtsls",
  "yaml-language-server",
  -- formatters
  "gofumpt",
  "goimports",
  "oxfmt",
  "prettier",
  "prettierd",
  "shfmt",
  "stylua",
  -- linters
  "selene",
  "shellcheck",
  -- debuggers
  "codelldb",
  "delve",
  "js-debug-adapter",
}
local servers = {
  "cssls",
  "eslint",
  "gopls",
  "html",
  "jsonls",
  "lua_ls",
  "marksman",
  "oxlint",
  "tailwindcss",
  "vtsls",
  "yamlls",
}

-- bacon-ls hangs on initialize on Windows, so rust-analyzer runs clippy there instead
if not windows then
  vim.list_extend(tools, { "bacon", "bacon-ls" })
  table.insert(servers, "bacon_ls")
end

require("mason-tool-installer").setup({ ensure_installed = tools, auto_update = false, run_on_start = true })

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities({
    workspace = { fileOperations = { didRename = true, willRename = true } },
  }),
})
vim.lsp.enable(servers)

require("inc_rename").setup({})

-- Rust: rustaceanvim starts rust-analyzer itself, so it must not be in the list above
vim.g.rustaceanvim = function()
  local lldb = vim.env.MASON .. "/opt/lldb/"
  local library = windows and "bin/liblldb.dll"
    or vim.uv.os_uname().sysname == "Darwin" and "lib/liblldb.dylib"
    or "lib/liblldb.so"
  return {
    server = {
      default_settings = {
        ["rust-analyzer"] = {
          cargo = { allFeatures = true, loadOutDirsFromCheck = true, buildScripts = { enable = true } },
          check = { command = "clippy" },
          checkOnSave = windows,
          diagnostics = { enable = windows },
          procMacro = { enable = true },
        },
      },
    },
    dap = {
      adapter = require("rustaceanvim.config").get_codelldb_adapter(Phamnam.adapter.path("codelldb"), lldb .. library),
    },
  }
end

require("crates").setup({
  completion = { crates = { enabled = true } },
  lsp = { enabled = true, actions = true, completion = true, hover = true },
})
