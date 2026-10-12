-- Healing Forest framework foundation.
-- Local subscriptions only. No RPC, state mutation or durable delivery guarantee.
-- Execution: Local Server or Client. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class DomainEventBus: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type DomainEventBus: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "DomainEventBus"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    ---@type table<number, {name: string, callback: function}>
    local listeners = {}
    local sequence = 0
    local api = {}
    function api.Subscribe(eventName, listener)
        if not support.IsId(eventName) or type(listener) ~= "function" then return nil, "INVALID_LISTENER" end
        sequence = sequence + 1
        listeners[sequence] = { name = eventName, callback = listener }
        return sequence
    end
    function api.Unsubscribe(token) listeners[token] = nil end
    function api.Publish(eventName, payload)
        local pending = {}
        for token, entry in pairs(listeners) do
            if entry.name == eventName or entry.name == "*" then pending[#pending + 1] = token end
        end
        table.sort(pending)
        local failures = {}
        for _, token in ipairs(pending) do
            local entry = listeners[token]
            if entry ~= nil then
                local ok, reason = pcall(entry.callback, eventName, support.Copy(payload))
                if not ok then failures[#failures + 1] = tostring(reason) end
            end
        end
        return #failures == 0, failures
    end
    function api.Dispose() listeners = {} end
    return api
end
