-- Legacy ScriptObject Inspector-event declaration preserved for source history.
-- This module is not required or registered by the active runtime.
local M = {}

local function normalize_sig(list)
  local out = {}
  for index, value in ipairs(list or {}) do
    if type(value) == "string" then
      local typeName, name = value:match("^%s*(%S+)%s*(.*)$")
      out[#out + 1] = { type = typeName, name = name ~= "" and name or ("arg" .. index) }
    elseif type(value) == "table" and value.__is_exposed then
      out[#out + 1] = { type = value._type, name = "arg" .. index }
    elseif type(value) == "table" then
      out[#out + 1] = {
        type = value.type or value[1],
        name = value.name or value[2] or ("arg" .. index),
      }
    end
  end
  return out
end

function M.event(...)
  local signature
  if select("#", ...) == 1 and type((...)) == "table" then
    signature = normalize_sig((...).__is_exposed and { ... } or (...))
  else
    signature = normalize_sig({ ... })
  end
  return { __is_exposed = true, _type = "event", _signature = signature, _returns = nil }
end

return M
