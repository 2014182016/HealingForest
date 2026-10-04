-- Legacy generic VObject builder preserved for source history.
-- This module is not required or registered by the active runtime.
local M = { vobject = {} }

setmetatable(M.vobject, {
  __call = function()
    return { __is_exposed = true, _type = "vobject", _default = nil }
  end,
})

return M
