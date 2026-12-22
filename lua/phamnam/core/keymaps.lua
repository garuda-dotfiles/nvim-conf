-- Keymaps that need no plugin. Plugin keymaps live in pack/keymaps.lua.
local map = vim.keymap.set

Phamnam.discipline.cowboy()

-- Do things without affecting the registers
map("n", "x", '"_x')
map({ "n", "v" }, "<leader>p", '"0p')
map("n", "<leader>P", '"0P')
map({ "n", "v" }, "<leader>c", '"_c')
map({ "n", "v" }, "<leader>C", '"_C')
map({ "n", "v" }, "<leader>d", '"_d')
map({ "n", "v" }, "<leader>D", '"_D')
map("n", "dw", 'vb"_d', { desc = "Delete word backwards" })

map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })

-- New line without continuing a comment
map("n", "<leader>o", "o<Esc>^Da", { silent = true })
map("n", "<leader>O", "O<Esc>^Da", { silent = true })

-- Jump forward: Tab, which terminals send for <C-i>, cycles tabs. tmux sends the same key for
-- <C-m> and Enter, so special buffers (quickfix, ...) keep the normal Enter.
map("n", "<C-m>", function()
  return vim.bo.buftype == "" and "<C-i>" or "<CR>"
end, { expr = true, desc = "Jump forward" })

-- Tabs
map("n", "te", "<Cmd>tabedit<CR>", { desc = "New tab" })
map("n", "<Tab>", "<Cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })

-- Windows
map("n", "ss", "<Cmd>split<CR>", { desc = "Split" })
map("n", "sv", "<Cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "sh", "<C-w>h")
map("n", "sj", "<C-w>j")
map("n", "sk", "<C-w>k")
map("n", "sl", "<C-w>l")
map("n", "<C-w><Left>", "<C-w><")
map("n", "<C-w><Right>", "<C-w>>")
map("n", "<C-w><Up>", "<C-w>+")
map("n", "<C-w><Down>", "<C-w>-")

-- LSP and diagnostics (]d and [d come from mini.bracketed)
---@param direction 1|-1
---@param severity? vim.diagnostic.Severity
local function jump_diagnostic(direction, severity)
  return function()
    vim.diagnostic.jump({
      count = direction * vim.v.count1,
      severity = severity,
      on_jump = function(_, buf)
        vim.diagnostic.open_float({ bufnr = buf, scope = "cursor", focus = false })
      end,
    })
  end
end
local severity = vim.diagnostic.severity
map("n", "<C-j>", jump_diagnostic(1), { desc = "Next diagnostic" })
map("n", "]e", jump_diagnostic(1, severity.ERROR), { desc = "Next error" })
map("n", "[e", jump_diagnostic(-1, severity.ERROR), { desc = "Previous error" })
map("n", "]w", jump_diagnostic(1, severity.WARN), { desc = "Next warning" })
map("n", "[w", jump_diagnostic(-1, severity.WARN), { desc = "Previous warning" })
map("n", "<leader>i", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })

map("n", "<leader>r", function()
  Phamnam.hsl.replaceHexWithHSL()
end, { desc = "Replace Hex with HSL" })

-- Buffers
for _, lhs in ipairs({ "<leader>bd", "<leader>th" }) do
  map("n", lhs, function()
    Phamnam.editor.close_hidden_buffers()
  end, { desc = "Close hidden buffers" })
end
map("n", "<leader>tu", function()
  Phamnam.editor.close_nameless_buffers()
end, { desc = "Close nameless buffers" })

-- Context for agents
map("n", "<leader>yf", function()
  Phamnam.editor.yank_path("%:.")
end, { desc = "Yank relative path with line" })
map("n", "<leader>yp", function()
  Phamnam.editor.yank_path("%:p")
end, { desc = "Yank absolute path with line" })
map("x", "<leader>cc", function()
  Phamnam.editor.yank_codeblock()
end, { desc = "Yank selection as Markdown code block" })
map("n", "<leader>j", function()
  Phamnam.editor.open_package_json()
end, { desc = "Open package.json" })
