require("gitsigns").setup()
require("gitlinker").setup()

require("mini.diff").setup({
  view = { overlay_style = "hunk" }, -- option of the fork
  mappings = { goto_next = "]c", goto_prev = "[c" },
})

require("codediff").setup({
  explorer = {
    width = 50,
    auto_open_on_cursor = true,
    view_mode = "tree",
    line_stats = { enabled = true },
  },
  diff = {
    compact = true,
    compact_context_lines = 8,
    compact_sync_folds = true,
  },
})
