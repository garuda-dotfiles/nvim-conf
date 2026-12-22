return setmetatable({}, {
  __index = function(lib, name)
    local mod = require("phamnam.lib." .. name)
    rawset(lib, name, mod)
    return mod
  end,
})
