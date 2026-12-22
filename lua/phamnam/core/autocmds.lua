local group = vim.api.nvim_create_augroup("phamnam", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  desc = "Flash yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
  group = group,
  desc = "Show the cursorline in the active window only",
  command = "setlocal cursorline",
})
vim.api.nvim_create_autocmd("WinLeave", {
  group = group,
  command = "setlocal nocursorline",
})

vim.filetype.add({
  extension = { mdx = "mdx" },
  filename = { Podfile = "ruby" },
})
