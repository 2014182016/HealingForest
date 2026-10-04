local M = {}

UE = UE or {}
UE.networkFunctions = UE.networkFunctions or {}

local NETWORK_FUNCTIONS_KEY = "__networkFunctions"
local NETWORK_FUNCTION_DIRECTIONS_KEY = "__networkFunctionDirections"
local NETWORK_FUNCTION_SIGNATURES_KEY = "__networkFunctionSignatures"
local NETWORK_FUNCTION_DIRECTION_FIELD = "direction"
local NETWORK_FUNCTION_ARGS_FIELD = "args"

local function _collect_args(argumentCount, ...)
  local out = {}
  if argumentCount == 1 and select(1, ...) == nil then
    return out
  end
  for index = 1, argumentCount do
    local value = select(index, ...)
    local name = sg.Type.__canonicalId(value)
    if name == nil then
      local tokenId = type(value) == "table" and value.id or nil
      error("RPC argument " .. index .. " accepts only sg.Type tokens"
        .. " (luaType=" .. type(value) .. ", tokenId=" .. tostring(tokenId) .. ")", 3)
    end
    out[index] = name
  end
  return out
end

local function _join_signature(args)
  if type(args) ~= "table" or #args == 0 then
    return ""
  end

  return table.concat(args, "|")
end

local function _ensure_local_registry(target_tbl)
  local registry = rawget(target_tbl, NETWORK_FUNCTIONS_KEY)
  if type(registry) ~= "table" then
    registry = {}
    rawset(target_tbl, NETWORK_FUNCTIONS_KEY, registry)
  end

  return registry
end

local function _ensure_local_direction_registry(target_tbl)
  local registry = rawget(target_tbl, NETWORK_FUNCTION_DIRECTIONS_KEY)
  if type(registry) ~= "table" then
    registry = {}
    rawset(target_tbl, NETWORK_FUNCTION_DIRECTIONS_KEY, registry)
  end

  return registry
end

local function _ensure_local_signature_registry(target_tbl)
  local registry = rawget(target_tbl, NETWORK_FUNCTION_SIGNATURES_KEY)
  if type(registry) ~= "table" then
    registry = {}
    rawset(target_tbl, NETWORK_FUNCTION_SIGNATURES_KEY, registry)
  end

  return registry
end

local function _register_network_function(target_tbl, key, direction, args)
  local function_name = tostring(key)
  local local_registry = _ensure_local_registry(target_tbl)
  local direction_registry = _ensure_local_direction_registry(target_tbl)
  local signature_registry = _ensure_local_signature_registry(target_tbl)

  local_registry[function_name] = {
    [NETWORK_FUNCTION_DIRECTION_FIELD] = direction,
    [NETWORK_FUNCTION_ARGS_FIELD] = args
  }
  direction_registry[function_name] = direction
  signature_registry[function_name] = _join_signature(args)
  UE.networkFunctions[function_name] = {
    table = target_tbl,
    direction = direction,
    args = args
  }
end

local function _assign_with_previous_newindex(prev, t, k, v)
  if type(prev) == "function" then
    return prev(t, k, v)
  end

  if type(prev) == "table" then
    prev[k] = v
    return
  end

  return rawset(t, k, v)
end

local function _once_hook(target_tbl, direction, args)
  if type(target_tbl) ~= "table" then
    error("network function marker requires a target table", 2)
  end

  local mt = getmetatable(target_tbl) or {}
  local prev = mt.__newindex
  local done = false

  mt.__newindex = function(t, k, v)
    if not done and type(v) == "function" and rawget(t, k) == nil then
      _register_network_function(t, k, direction, args)
      done = true

      local cur = getmetatable(t) or {}
      cur.__newindex = prev
      setmetatable(t, cur)
    end

    return _assign_with_previous_newindex(prev, t, k, v)
  end

  setmetatable(target_tbl, mt)
end

function M.serverCall(target_tbl, ...)
  return _once_hook(target_tbl, "serverCall", _collect_args(select("#", ...), ...))
end

function M.serverRequest(target_tbl, ...)
  return _once_hook(target_tbl, "serverRequest", _collect_args(select("#", ...), ...))
end

function M.clientCall(target_tbl, ...)
  return _once_hook(target_tbl, "clientCall", _collect_args(select("#", ...), ...))
end

return M
