vim.loader.enable()

-- Lazily loads lua/phamnam/lib/<name>.lua, e.g. Phamnam.editor
_G.Phamnam = require("phamnam.lib")

require("phamnam.core.options")
require("phamnam.core.keymaps")
require("phamnam.core.autocmds")
require("phamnam.core.commands")
require("phamnam.pack")

-- Debug printer
_G.dd = function(...)
  Snacks.debug.inspect(...)
end
vim.print = _G.dd
