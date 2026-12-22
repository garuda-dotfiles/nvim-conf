-- Every keymap that uses a plugin
local function map(lhs, rhs, desc, opts)
  opts = opts or {}
  local mode = opts.mode or "n"
  opts.mode = nil
  opts.desc = desc
  vim.keymap.set(mode, lhs, rhs, opts)
end

local picker = Snacks.picker

-- Find
map(";f", picker.files, "Find files")
map(";r", picker.grep, "Live grep")
map(";;", picker.resume, "Resume picker")
map(";t", picker.help, "Help tags")
map(";s", picker.treesitter, "Treesitter symbols")
map(";e", picker.diagnostics, "Diagnostics")
map(";n", picker.notifications, "Notification history")
map(";h", picker.git_diff, "Git hunks")
map(";c", picker.lsp_incoming_calls, "Incoming calls")
map([[\\]], function()
  picker.buffers({
    -- Jump to a window that already shows the buffer
    confirm = function(p, item)
      p:close()
      if not item then
        return
      end
      vim.schedule(function()
        local win = vim.fn.win_findbuf(item.buf)[1]
        if win then
          vim.api.nvim_set_current_win(win)
        else
          vim.api.nvim_set_current_buf(item.buf)
        end
      end)
    end,
  })
end, "Buffers")
map("<leader>fP", function()
  picker.files({ cwd = vim.fn.stdpath("data") .. "/site/pack/core/opt" })
end, "Find plugin file")

map("sf", function()
  require("oil").open_float(nil, { preview = {} })
end, "File explorer")
map("<leader>e", function()
  Snacks.explorer()
end, "File tree")

-- LSP
map("gd", function()
  picker.lsp_definitions({ jump = { reuse_win = false } })
end, "Definition")
map("gD", picker.lsp_declarations, "Declaration")
map("gy", picker.lsp_type_definitions, "Type definition")
map("gr", picker.lsp_references, "References", { nowait = true })
map("gI", function()
  local client = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })[1]
  if not client then
    return picker.lsp_implementations()
  end
  -- Skips the .d.ts to reach the real code
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request("workspace/executeCommand", {
    command = "typescript.goToSourceDefinition",
    arguments = { params.textDocument.uri, params.position },
  }, function(err, result)
    if err then
      vim.notify(err.message, vim.log.levels.ERROR)
    elseif not result or not result[1] then
      vim.notify("No source definition found")
    else
      vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
    end
  end, 0)
end, "Source definition / implementation")
map("K", vim.lsp.buf.hover, "Hover")
map("gK", vim.lsp.buf.signature_help, "Signature help")
map("<C-k>", vim.lsp.buf.signature_help, "Signature help", { mode = "i" })
map("<leader>ca", vim.lsp.buf.code_action, "Code action", { mode = { "n", "x" } })
map("<leader>cr", function()
  return ":IncRename " .. vim.fn.expand("<cword>")
end, "Rename symbol", { expr = true })
map("<leader>cR", Snacks.rename.rename_file, "Rename file")
map("<leader>cl", picker.lsp_config, "LSP info")
map("<leader>cs", "<Cmd>Outline<CR>", "Symbols outline")
map("<leader>f", function()
  require("conform").format()
end, "Format", { mode = { "n", "x" } })
map("]]", function()
  Snacks.words.jump(vim.v.count1)
end, "Next reference")
map("[[", function()
  Snacks.words.jump(-vim.v.count1)
end, "Previous reference")

-- Increment/decrement
for lhs, fn in pairs({ ["+"] = "inc_normal", ["-"] = "dec_normal", ["<C-x>"] = "dec_normal" }) do
  map(lhs, function()
    return require("dial.map")[fn]()
  end, fn == "inc_normal" and "Increment" or "Decrement", { expr = true })
end

-- Git
local gitsigns = require("gitsigns")
map(";g", Phamnam.lazygit.open, "Lazygit")
map("<leader>gb", gitsigns.blame_line, "Blame line")
map("<leader>gB", gitsigns.blame, "Blame buffer")
map("<leader>go", function()
  Snacks.gitbrowse()
end, "Open on the Git host", { mode = { "n", "x" } })
map("<leader>gO", function()
  local file, line = vim.api.nvim_buf_get_name(0), vim.fn.line(".")
  local out = vim
    .system(
      { "git", "blame", "--porcelain", "-L", line .. "," .. line, "--", file },
      { cwd = vim.fs.dirname(file), text = true }
    )
    :wait()
  local sha, orig_line = (out.stdout or ""):match("^(%x+) (%d+)")
  if out.code ~= 0 or not sha then
    return vim.notify("No blame for this line", vim.log.levels.WARN)
  elseif sha:match("^0+$") then
    return vim.notify("Line is not committed yet", vim.log.levels.WARN)
  end
  -- The path at that commit, so renamed files open too
  local path = out.stdout:match("\nfilename ([^\n]+)")
  gitsigns.show(sha .. ":" .. path, { open = "tabnew" }, function()
    pcall(vim.api.nvim_win_set_cursor, 0, { tonumber(orig_line), 0 })
  end)
end, "Open file at the blamed commit")
map("<leader>gs", function()
  if #(gitsigns.get_hunks() or {}) > 0 then
    gitsigns.stage_buffer()
  else
    gitsigns.reset_buffer_index()
  end
end, "Stage / unstage buffer")
map("<leader>gh", gitsigns.stage_hunk, "Stage / unstage hunk")
map("<leader>gd", function()
  MiniDiff.toggle_overlay()
end, "Diff overlay")
map("<leader>dv", "<Cmd>CodeDiff<CR>", "Diff view")
map("<leader>dh", "<Cmd>CodeDiff history %<CR>", "File history")
map("<leader>dH", "<Cmd>CodeDiff history<CR>", "Repo history")

-- Debug
local function dap(method, ...)
  local args = { ... }
  return function()
    require("phamnam.pack.dap")[method](unpack(args))
  end
end
map("<leader>db", dap("toggle_breakpoint"), "Toggle breakpoint")
map("<leader>dB", function()
  vim.ui.input({ prompt = "Breakpoint condition: " }, function(condition)
    if condition then
      dap("set_breakpoint", condition)()
    end
  end)
end, "Conditional breakpoint")
map("<leader>dc", dap("continue"), "Run / continue")
map("<leader>dC", dap("run_to_cursor"), "Run to cursor")
map("<leader>di", dap("step_into"), "Step into")
map("<leader>do", dap("step_out"), "Step out")
map("<leader>dO", dap("step_over"), "Step over")
map("<leader>dl", dap("run_last"), "Run last")
map("<leader>dt", dap("terminate"), "Terminate")
map("<leader>du", function()
  require("phamnam.pack.dap")
  require("dapui").toggle()
end, "Debugger UI")
map("<leader>de", function()
  require("phamnam.pack.dap")
  require("dapui").eval()
end, "Evaluate", { mode = { "n", "x" } })

-- Terminals: Alt+i floats, Ctrl+/ opens at the bottom. The counts keep them separate shells.
map("<A-i>", function()
  Snacks.terminal.toggle(nil, {
    cwd = Phamnam.root.get(),
    count = 9,
    win = {
      position = "float",
      border = "rounded",
      width = 0.8,
      height = 0.8,
      keys = { hide_alt_i = { "<A-i>", "hide", desc = "Hide terminal", mode = { "n", "t" } } },
    },
  })
end, "Terminal (float)", { mode = { "n", "t" } })
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do -- some terminals send <C-_> for Ctrl+/
  map(lhs, function()
    Snacks.terminal.toggle(nil, {
      cwd = Phamnam.root.get(),
      count = 1,
      win = {
        -- Inside the terminal the project root is unknown, so toggling there would open another one
        keys = {
          hide_slash = { "<C-/>", "hide", desc = "Hide terminal", mode = { "n", "t" } },
          hide_underscore = { "<C-_>", "hide", desc = "Hide terminal", mode = { "n", "t" } },
        },
      },
    })
  end, "Terminal (bottom)", { mode = { "n", "t" } })
end

map("<leader>z", function()
  Snacks.zen()
end, "Zen mode")
map("<leader>qs", function()
  require("persistence").load()
end, "Restore session")
