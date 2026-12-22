-- stylua: ignore
local parsers = {
  "astro", "bash", "c", "cmake", "cpp", "css", "diff", "fish", "gitignore", "go", "gomod", "gosum", "gowork",
  "graphql", "html", "http", "java", "javascript", "jsdoc", "json", "lua", "luadoc", "luap", "markdown",
  "markdown_inline", "php", "printf", "python", "query", "regex", "ron", "rust", "scss", "sql", "svelte", "toml",
  "tsx", "typescript", "vim", "vimdoc", "xml", "yaml",
}

if vim.fn.executable("tree-sitter") == 1 then
  require("nvim-treesitter").install(parsers)
end

vim.treesitter.language.register("markdown", "mdx")

vim.api.nvim_create_autocmd("FileType", {
  desc = "Start Treesitter wherever a parser exists",
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end
    if pcall(vim.treesitter.start, ev.buf, lang) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("todo-comments").setup()

-- nvim-highlight-colors paints colors, so the LSP must not paint them again
vim.lsp.document_color.enable(false)
require("nvim-highlight-colors").setup({
  render = "background",
  enable_hex = true,
  enable_short_hex = true,
  enable_rgb = true,
  enable_hsl = true,
  enable_ansi = true,
  enable_var_usage = true,
  enable_tailwind = false,
})
