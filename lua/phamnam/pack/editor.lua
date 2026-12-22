require("blink.cmp").setup({
  keymap = {
    preset = "enter",
    ["<C-y>"] = { "select_and_accept" },
  },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    ghost_text = { enabled = true },
    menu = {
      border = "none",
      winblend = vim.o.pumblend,
      draw = {
        treesitter = { "lsp" },
        components = {
          kind_icon = {
            text = function(ctx)
              return (MiniIcons.get("lsp", ctx.kind)) .. ctx.icon_gap
            end,
            highlight = function(ctx)
              return (select(2, MiniIcons.get("lsp", ctx.kind)))
            end,
          },
        },
      },
    },
  },
  signature = {
    enabled = true,
    window = { winblend = vim.o.pumblend },
  },
  cmdline = {
    keymap = { preset = "cmdline", ["<Right>"] = false, ["<Left>"] = false },
    completion = {
      list = { selection = { preselect = false } },
      menu = {
        auto_show = function()
          return vim.fn.getcmdtype() == ":"
        end,
      },
    },
  },
})

require("mini.pairs").setup({ modes = { insert = true, command = true, terminal = false } })

require("mini.bracketed").setup({
  comment = { suffix = "" }, -- ]c and [c jump between git hunks
  file = { suffix = "" },
  window = { suffix = "" },
  quickfix = { suffix = "" },
  yank = { suffix = "" },
  treesitter = { suffix = "n" },
})

local augend = require("dial.augend")
require("dial.config").augends:register_group({
  default = {
    augend.integer.alias.decimal,
    augend.integer.alias.hex,
    augend.date.alias["%Y/%m/%d"],
    augend.constant.alias.bool,
    augend.semver.alias.semver,
    augend.constant.new({ elements = { "let", "const" } }),
  },
})

local web = { "oxfmt", "prettierd", "prettier", stop_after_first = true }
require("conform").setup({
  default_format_opts = { timeout_ms = 1000, lsp_format = "fallback" },
  formatters_by_ft = {
    javascript = web,
    javascriptreact = web,
    typescript = web,
    typescriptreact = web,
    json = web,
    jsonc = web,
    css = web,
    scss = web,
    less = web,
    html = web,
    markdown = web,
    mdx = web,
    yaml = web,
    go = { "goimports", "gofumpt" },
    lua = { "stylua" },
    sh = { "shfmt" },
    fish = { "fish_indent" },
  },
  -- Run only in projects that have a config for the formatter
  formatters = {
    oxfmt = { require_cwd = true },
    prettierd = { require_cwd = true },
    prettier = { require_cwd = true },
  },
  format_on_save = function(buf)
    if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then
      return
    end
    return { timeout_ms = 1000, lsp_format = "fallback" }
  end,
})

-- The directory is a buffer: edit the names, then :w
require("oil").setup({
  columns = {
    "icon",
    { "permissions", highlight = "Type" },
    { "size", highlight = "String" },
    -- Numeric date: oil can't parse month names with a space, such as "Thg 12" in the Vietnamese locale
    { "mtime", highlight = "Keyword", format = "%Y-%m-%d %H:%M" },
  },
  keymaps = {
    ["h"] = { "actions.parent", mode = "n" },
    ["q"] = { "actions.close", mode = "n" },
  },
  view_options = { show_hidden = true },
  float = { border = "rounded", max_width = 200 },
  lsp_file_methods = { enabled = true, timeout_ms = 1000, autosave_changes = true },
})

require("outline").setup()
require("persistence").setup()
