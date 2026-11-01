-- Healing Forest framework foundation.
-- Effective gameplay time. Resume never consumes suspended elapsed time.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class GameClock: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type GameClock: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "GameClock"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local elapsed = 0
    local running = false
    local limit = 300
    local api = {}
    function api.Configure(duration)
        if running or elapsed ~= 0 then return false, "CLOCK_ALREADY_STARTED" end
        if not support.IsNumber(duration) or duration <= 0 then return false, "INVALID_DURATION" end
        limit = duration
        return true
    end
    function api.Advance(deltaTime)
        if not support.IsNumber(deltaTime) or deltaTime < 0 then return false, "INVALID_DELTA" end
        if running then elapsed = math.min(limit, elapsed + deltaTime) end
        return true, elapsed
    end
    function api.SetRunning(value) running = value == true and elapsed < limit end
    function api.Now() return elapsed end
    function api.Duration() return limit end
    function api.IsActionTime() return running and elapsed < limit end
    function api.IsClosed() return elapsed >= limit end
    function api.Snapshot() return { elapsed = elapsed, duration = limit, running = running } end
    return api
end
