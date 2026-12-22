local function gh(repo, version)
  return { src = "https://github.com/" .. repo, version = version }
end

-- Registered before vim.pack.add, so it also sees the first install
vim.api.nvim_create_autocmd("PackChanged", {
  desc = "Keep parsers in sync with nvim-treesitter",
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      vim.schedule(function()
        vim.cmd("TSUpdate")
      end)
    end
  end,
})

vim.pack.add({
  -- UI
  gh("craftzdog/solarized-osaka.nvim"),
  gh("nvim-mini/mini.icons"),
  gh("folke/snacks.nvim"),
  gh("nvim-lualine/lualine.nvim"),
  gh("b0o/incline.nvim"),
  gh("rachartier/tiny-cmdline.nvim"),
  -- Syntax
  gh("nvim-treesitter/nvim-treesitter"),
  gh("folke/todo-comments.nvim"),
  gh("brenoprata10/nvim-highlight-colors"),
  -- Editor
  gh("saghen/blink.cmp", vim.version.range("^1")),
  gh("rafamadriz/friendly-snippets"),
  gh("nvim-mini/mini.pairs"),
  gh("nvim-mini/mini.bracketed"),
  gh("monaqa/dial.nvim"),
  gh("stevearc/conform.nvim"),
  gh("stevearc/oil.nvim"),
  gh("hedyhli/outline.nvim"),
  gh("folke/persistence.nvim"),
  -- LSP
  gh("neovim/nvim-lspconfig"),
  gh("mason-org/mason.nvim"),
  gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
  gh("b0o/SchemaStore.nvim"),
  gh("smjonas/inc-rename.nvim"),
  gh("mrcjkb/rustaceanvim"),
  gh("Saecki/crates.nvim"),
  -- Git
  gh("lewis6991/gitsigns.nvim"),
  gh("craftzdog/mini.diff", "feat/grouping"), -- fork: groups changes into whole hunks
  gh("esmuellert/codediff.nvim"),
  gh("linrongbin16/gitlinker.nvim"),
  -- Debug
  gh("mfussenegger/nvim-dap"),
  gh("nvim-neotest/nvim-nio"),
  gh("rcarriga/nvim-dap-ui"),
  gh("theHamsta/nvim-dap-virtual-text"),
  gh("leoluz/nvim-dap-go"),
}, { confirm = false })

require("phamnam.pack.ui")
require("phamnam.pack.syntax")
require("phamnam.pack.editor")
require("phamnam.pack.lsp")
require("phamnam.pack.git")
require("phamnam.pack.keymaps") -- last: every plugin is set up. It loads pack/dap.lua on first use.
