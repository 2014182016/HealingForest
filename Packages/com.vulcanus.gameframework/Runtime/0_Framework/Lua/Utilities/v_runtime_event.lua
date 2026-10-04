local Event = {}

local function normalize_signature(argumentCount, ...)
  local signature = {}
  if argumentCount == 1 and select(1, ...) == nil then
    return signature
  end
  for index = 1, argumentCount do
    local value = select(index, ...)
    local name = sg.Type.__canonicalId(value)
    if name == nil then
      local tokenId = type(value) == "table" and value.id or nil
      error("sg.Event.new argument " .. index .. " accepts only sg.Type tokens"
        .. " (luaType=" .. type(value) .. ", tokenId=" .. tostring(tokenId) .. ")", 3)
    end
    signature[index] = name
  end
  return signature
end

function Event.new(...)
  return {
    __is_exposed = true,
    _type = "runtime_event",
    _signature = normalize_signature(select("#", ...), ...),
  }
end

return Event
