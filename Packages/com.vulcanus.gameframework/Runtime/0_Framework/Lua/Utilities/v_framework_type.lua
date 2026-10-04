local tokenIds = setmetatable({}, { __mode = "k" })

local function immutable_error()
  error("sg.Type tokens and namespace are immutable", 2)
end

local function token(canonicalId)
  local value = setmetatable({}, {
    __index = { id = canonicalId },
    __newindex = immutable_error,
    __metatable = false,
  })
  tokenIds[value] = canonicalId
  return value
end

local values = {
  int = token("int"),
  long = token("long"),
  float = token("float"),
  double = token("double"),
  bool = token("bool"),
  string = token("string"),
  vector2 = token("vector2"),
  vector3 = token("vector3"),
  vector4 = token("vector4"),
  color = token("color"),
  gradient = token("Gradient"),
  hdrGradient = token("HDRGradient"),
  entity = token("Entity"),
  gameEntity = token("GameEntity"),
  worldEntity = token("WorldEntity"),
  uiEntity = token("UIEntity"),
  player = token("Player"),
  item = token("Item"),
  script = token("ScriptObject"),
  clientScript = token("ClientScript"),
  serverScript = token("ServerScript"),
}

-- Internal identity lookup shared by Event and RPC parsers. A copied table with
-- the same id is deliberately not a token.
values.__canonicalId = function(value)
  return tokenIds[value]
end

return setmetatable({}, {
  __index = values,
  __newindex = immutable_error,
  __metatable = false,
})
