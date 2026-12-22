require("solarized-osaka").setup({
  style = "vivid",
  transparent = true,
  on_highlights = function(hl, c)
    -- fn (Rust), func (Go): the theme styles these as functions, not keywords, so they aren't italic
    hl["@keyword.function"] = { fg = c.green500, italic = true }
    -- The rest of Rust's keywords: these link to Statement/Operator/PreProc, which aren't italic
    hl["@keyword.conditional.rust"] = { fg = c.green500, italic = true } -- if else match
    hl["@keyword.repeat.rust"] = { fg = c.green500, italic = true } -- loop while break continue in
    hl["@keyword.operator.rust"] = { fg = c.green500, italic = true } -- as (cast)
    hl["@keyword.import.rust"] = { fg = c.red500, italic = true } -- use mod
  end,
})
vim.cmd.colorscheme("solarized-osaka")

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()

Phamnam.tabline.setup()

local logo = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝]]

require("snacks").setup({
  dashboard = {
    enabled = true,
    preset = {
      header = logo,
      -- stylua: ignore
      keys = {
        { icon = "\u{f002} ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
        { icon = "\u{f15b} ", key = "n", desc = "New File", action = ":ene | startinsert" },
        { icon = "\u{f0c5} ", key = "r", desc = "Recent Files", action = ":lua Snacks.picker.recent()" },
        { icon = "\u{f022} ", key = "g", desc = "Find Text", action = ":lua Snacks.picker.grep()" },
        { icon = "\u{f423} ", key = "c", desc = "Config", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
        { icon = "\u{e348} ", key = "s", desc = "Restore Session", action = ":lua require('persistence').load()" },
        { icon = "\u{f487} ", key = "u", desc = "Update Plugins", action = ":packupdate" },
        { icon = "\u{f426} ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    -- The default "startup" section needs lazy.nvim, so show the version instead
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 2 },
      { text = { { "Neovim " .. tostring(vim.version()), hl = "footer" } }, align = "center" },
    },
  },
  indent = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = true, timeout = 5000 },
  picker = {
    enabled = true,
    sources = {
      files = { hidden = true },
      grep = { hidden = true },
    },
    layouts = {
      default = { layout = { width = 0.9, height = 0.9 } },
    },
  },
  scroll = { enabled = false },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  lazygit = {
    configure = true,
    config = { os = Phamnam.lazygit.os_config() },
    theme = { activeBorderColor = { fg = "WarningMsg", bold = true } },
  },
})
Phamnam.desktop.setup()

-- The : box sits at the top of the screen, one row down so the tabline stays visible
require("tiny-cmdline").setup({ position = { y = 1 } })

local diagnostic_icons = {
  error = "\u{f057} ",
  warn = "\u{f071} ",
  info = "\u{f05a} ",
  hint = "\u{f0eb} ",
}

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = diagnostic_icons.error,
      [vim.diagnostic.severity.WARN] = diagnostic_icons.warn,
      [vim.diagnostic.severity.INFO] = diagnostic_icons.info,
      [vim.diagnostic.severity.HINT] = diagnostic_icons.hint,
    },
  },
})

require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
    disabled_filetypes = { statusline = { "snacks_dashboard" } },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      Phamnam.statusline.root,
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      {
        "filename",
        path = 1,
        shorting_target = 0,
        symbols = { modified = "", readonly = "\u{f033e}" },
        color = function()
          return vim.bo.modified and { fg = Snacks.util.color("MatchParen"), gui = "bold" } or { gui = "bold" }
        end,
      },
    },
    lualine_x = {
      Phamnam.statusline.macro,
      { "diagnostics", symbols = diagnostic_icons },
      {
        "diff",
        source = function()
          local status = vim.b.gitsigns_status_dict
          return status and { added = status.added, modified = status.changed, removed = status.removed }
        end,
      },
    },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
})
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  desc = "Show or hide the macro indicator at once",
  callback = function()
    vim.schedule(require("lualine").refresh)
  end,
})

local colors = require("solarized-osaka.colors").setup()
require("incline").setup({
  highlight = {
    groups = {
      InclineNormal = { guibg = colors.magenta500, guifg = colors.base04 },
      InclineNormalNC = { guifg = colors.violet500, guibg = colors.base03 },
    },
  },
  window = { margin = { vertical = 0, horizontal = 1 }, zindex = 10 },
  hide = { cursorline = "smart" }, -- only when the cursor or selection is under the label
  render = function(props)
    local name = vim.fs.basename(vim.api.nvim_buf_get_name(props.buf))
    if name == "" then
      name = "[No Name]"
    end
    local icon, hl = MiniIcons.get("file", name)
    return { { icon, group = hl }, " ", (vim.bo[props.buf].modified and "[+] " or "") .. name }
  end,
})
-- incline only rescans windows on WinNew/WinClosed, so it misses a file that replaces the dashboard
vim.api.nvim_create_autocmd("BufWinEnter", {
  desc = "Show the filename when a file replaces the dashboard",
  callback = function()
    vim.api.nvim_exec_autocmds("WinNew", { group = "incline" })
  end,
})
