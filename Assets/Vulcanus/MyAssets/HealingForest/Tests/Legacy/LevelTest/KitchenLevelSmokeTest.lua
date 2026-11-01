-- Local diagnostic fixture only. Never authoritative gameplay or a network test.
-- Each check owns an isolated registry; production sessions are never touched.
---@class KitchenLevelSmokeTest: MetaTables
---@field Report table|nil
---@type KitchenLevelSmokeTest: MetaTables
local this = __CREATOR__.new()
this.SupportFactory = __EX_VARIABLE__.clientScript()
this.ClockFactory = __EX_VARIABLE__.clientScript()
this.StoreFactory = __EX_VARIABLE__.clientScript()
this.SessionFactory = __EX_VARIABLE__.clientScript()
this.PolicyFactory = __EX_VARIABLE__.clientScript()
this.ResultFactory = __EX_VARIABLE__.clientScript()
local done = false
local attempts = 0
local names = {"SupportFactory", "ClockFactory", "StoreFactory", "SessionFactory", "PolicyFactory", "ResultFactory"}
local expected = {"FrameworkSupport", "GameClock", "StateStore", "GameSession", "ActionPolicy", "ResultEvaluator"}

---@param factories table
---@return table
function this.RunChecks(factories)
    local report = {passed = 0, failed = 0, cases = {}, scope = "LOCAL_LOGIC_ONLY"}
    local function check(name, body)
        local ok, reason = pcall(body)
        report.cases[#report.cases + 1] = {name = name, passed = ok, reason = ok and "" or tostring(reason)}
        if ok then report.passed = report.passed + 1 else report.failed = report.failed + 1 end
    end
    local function fresh()
        local r = {Adapters = {}}
        for _, name in ipairs(expected) do r[name] = factories[name].Create(r) end
        assert(r.GameSession.Initialize("kitchen-smoke"))
        assert(r.GameSession.Join("chef", "P1"))
        assert(r.GameSession.Join("runner", "P2"))
        return r
    end
    local function running()
        local r = fresh()
        assert(r.GameSession.SetReady("chef", true))
        assert(r.GameSession.SetReady("runner", true))
        assert(r.GameSession.Start())
        return r
    end
    check("Two ready players required", function()
        local r = fresh()
        assert(not r.GameSession.Start())
        assert(not r.GameSession.Join("third", "P1"))
    end)
    check("Shared cooking; P1-only mission preparation", function()
        local r = running()
        assert(r.ActionPolicy.Check(r.StateStore.Read(), "runner", {action = "Cook"}))
        assert(r.ActionPolicy.Check(r.StateStore.Read(), "chef", {action = "PrepareMission"}))
        assert(not r.ActionPolicy.Check(r.StateStore.Read(), "runner", {action = "PrepareMission"}))
        assert(not r.ActionPolicy.Check(r.StateStore.Read(), "chef", {action = "ExecuteMission"}))
    end)
    check("Rejected transaction does not leak state", function()
        local r = running()
        local before = r.StateStore.Read()
        assert(not r.StateStore.Commit(nil, function(s) s.suspicion = 80; return false end))
        assert(r.StateStore.Read().revision == before.revision)
        assert(r.StateStore.Read().suspicion == 0)
    end)
    check("Paused clock stays fixed; 300 seconds closes actions", function()
        local r = running()
        assert(r.GameClock.Advance(10))
        r.GameClock.SetRunning(false)
        assert(r.GameClock.Advance(20))
        assert(r.GameClock.Now() == 10)
        r.GameClock.SetRunning(true)
        assert(r.GameClock.Advance(290))
        assert(r.GameClock.IsClosed() and not r.GameClock.IsActionTime())
    end)
    check("Unfinished cleanup fails at close", function()
        local r = running()
        assert(r.StateStore.Commit(nil, function(s)
            s.metadata.requiredMissionIds = {"C2"}
            s.missions.C2 = {state = "Cleanup"}
            return true
        end))
        r.GameClock.Advance(300)
        local ok, result = r.ResultEvaluator.Evaluate()
        assert(ok and result.reason == "MISSION_INCOMPLETE")
    end)
    check("Closed mission succeeds only at closing", function()
        local r = running()
        assert(r.StateStore.Commit(nil, function(s)
            s.metadata.requiredMissionIds = {"C2"}
            s.missions.C2 = {state = "Closed"}
            return true
        end))
        assert(not r.ResultEvaluator.Evaluate())
        r.GameClock.Advance(300)
        local ok, result = r.ResultEvaluator.Evaluate()
        assert(ok and result.outcome == "Success")
        assert(not r.StateStore.Commit(nil, function(s) s.result.outcome = "Failure"; return true end))
    end)
    check("Suspicion 100 outranks closing success", function()
        local r = running()
        assert(r.StateStore.Commit(nil, function(s)
            s.metadata.requiredMissionIds = {"C2"}
            s.missions.C2 = {state = "Closed"}
            s.suspicion = 100
            return true
        end))
        r.GameClock.Advance(300)
        local ok, result = r.ResultEvaluator.Evaluate()
        assert(ok and result.reason == "SUSPICION_LIMIT")
    end)
    return report
end

-- Resets only the isolated local diagnostic fixture.
function this.RequestChecks()
    done = false
    attempts = 0
    this.Report = nil
end

function this.OnStart()
    this.RequestChecks()
end

function this.OnUpdate()
    if done then return end
    attempts = attempts + 1
    local factories = {}
    for i, key in ipairs(names) do
        local object = this[key]
        local factory = object and object:GetLua() or nil
        if factory == nil then
            if attempts >= 120 then
                done = true
                this.scriptObject:Log("[HF Kitchen] UNVERIFIED: missing local factory " .. key)
            end
            return
        end
        if factory.GetClassName() ~= expected[i] then
            done = true
            this.scriptObject:Log("[HF Kitchen] FAIL: wrong binding " .. key)
            return
        end
        factories[expected[i]] = factory
    end
    done = true
    local ok, report = pcall(this.RunChecks, factories)
    if not ok then
        this.scriptObject:Log("[HF Kitchen] FAIL: " .. tostring(report))
        return
    end
    this.Report = report
    this.scriptObject:Log("[HF Kitchen] LOCAL LOGIC CHECKS: " .. report.passed .. " passed / " .. report.failed .. " failed. Network and station interactions are not tested.")
    for _, result in ipairs(report.cases) do
        this.scriptObject:Log("[HF Kitchen] " .. (result.passed and "PASS " or "FAIL ") .. result.name .. " " .. result.reason)
    end
end
