---@type vim.lsp.Config
return {
  -- Attach at the git root instead of the server's own root markers
  root_dir = function(buf, on_dir)
    if vim.bo[buf].filetype ~= "markdown" then
      on_dir(vim.fs.root(buf, ".git"))
    end
  end,
}
