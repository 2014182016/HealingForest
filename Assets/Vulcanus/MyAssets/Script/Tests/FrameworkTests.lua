-- Healing Forest framework foundation.
-- Uses fake adapters and isolated registries. Does not verify Unity, RPC or mobile runtime behavior.
-- Execution: Offline test harness only. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class FrameworkTests: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type FrameworkTests: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "FrameworkTests"
end

---@param dependencies table|nil
---@return table
function this.Create(dependencies)
    local api = {}
    function api.Run(factories)
        local report = { passed = 0, failed = 0, cases = {} }
        local function expect(value, message)
            if not value then error(message or "expectation failed") end
        end
        local function test(name, body)
            local ok, reason = pcall(body)
            report.cases[#report.cases + 1] = { name = name, passed = ok, reason = ok and "" or tostring(reason) }
            if ok then report.passed = report.passed + 1 else report.failed = report.failed + 1 end
        end
        local function server()
            local root, reason = factories.FrameworkBootstrap.Create({}).Build(factories, "Server", {
                canReach = function() return true end,
                canSee = function() return true end,
                validateDangerConfirmation = function() return true end,
                authorityRetained = true,
                verifyResume = function() return true end
            })
            expect(root ~= nil, reason)
            expect(root.GameSession.Initialize("test-session"))
            expect(root.GameSession.Join("chef", "P1"))
            expect(root.GameSession.Join("runner", "P2"))
            expect(root.GameSession.SetReady("chef", true))
            expect(root.GameSession.SetReady("runner", true))
            expect(root.StageDirector.Configure({id = "ST_01", duration = 300, requiredMissionIds = {"mission"}}))
            expect(root.StateStore.Commit(nil, function(state)
                state.items.food = {id = "food", kind = "Food", recipeId = "R1", ownerId = "chef", slot = 1,
                    location = "Carried", version = 1, quality = "Ready", preparedBy = "chef",
                    missionId = "mission", attemptId = "attempt"}
                state.participants.chef.slots[1] = "food"
                state.missions.mission = {id = "mission", attemptId = "attempt", definitionId = "M1", state = "Prepare",
                    itemId = "food", targetId = "target", version = 1,
                    evidenceDefinitions = {{definitionId = "trace", cleanSeconds = 2, severity = 10}}}
                state.npcs.target = {id = "target", kind = "Target", version = 1}
                state.npcs.customer = {id = "customer", kind = "Customer", version = 1}
                state.npcs.inspector = {id = "inspector", kind = "Inspector", version = 1}
                return true
            end))
            expect(root.GameSession.Start())
            return root
        end
        local function command(id, action)
            return {sessionId = "test-session", epoch = 1, commandId = id, action = action, expectedVersions = {}}
        end
        local function transfer(root, id)
            local c = command(id or 1, "Transfer")
            c.itemId = "food"; c.receiverId = "runner"; c.itemVersion = 1
            c.expectedVersions = {{collection = "items", id = "food", version = 1}}
            return root.CommandGateway.Handle("chef", c), c
        end
        local function execute(root, target)
            local c = command(2, "ExecuteMission")
            c.itemId = "food"; c.missionId = "mission"; c.targetId = target or "target"
            local snapshot = root.StateStore.Read()
            c.expectedVersions = {{collection = "items", id = "food", version = snapshot.items.food.version},
                {collection = "missions", id = "mission", version = snapshot.missions.mission.version}}
            return root.CommandGateway.Handle("runner", c)
        end
        test("copy-on-write rejects partial mutations", function()
            local r = server()
            local before = r.StateStore.Read()
            local ok = r.StateStore.Commit(nil, function(s) s.suspicion = 77; return false, "REJECT" end)
            expect(not ok and r.StateStore.Read().suspicion == before.suspicion)
            local copy = r.StateStore.Read(); copy.items.food.ownerId = "intruder"
            expect(r.StateStore.Read().items.food.ownerId == "chef")
        end)
        test("duplicate roles and role changes denied", function()
            local r = server()
            expect(not r.GameSession.Join("other", "P1"))
            expect(r.ActionPolicy.Check(r.StateStore.Read(), "runner", command(1, "Cook")))
            expect(not r.ActionPolicy.Check(r.StateStore.Read(), "runner", command(1, "PrepareMission")))
            expect(not r.ActionPolicy.Check(r.StateStore.Read(), "chef", command(1, "ExecuteMission")))
        end)
        test("same command transfers once and changed content is rejected", function()
            local r = server()
            local first, c = transfer(r)
            expect(first.status == "Completed", first.reason)
            local revision = r.StateStore.Read().revision
            expect(r.CommandGateway.Handle("chef", c).status == "Completed")
            expect(r.StateStore.Read().revision == revision)
            c.receiverId = "chef"
            expect(r.CommandGateway.Handle("chef", c).reason == "COMMAND_CONTENT_MISMATCH")
            local s = r.StateStore.Read()
            expect(s.participants.chef.slots[1] == nil and s.participants.runner.slots[1] == "food")
        end)
        test("rejected commands also bind their original content", function()
            local r = server()
            local c = command(90, "Unknown")
            expect(r.CommandGateway.Handle("chef", c).status == "Rejected")
            c.action = "Transfer"
            expect(r.CommandGateway.Handle("chef", c).reason == "COMMAND_CONTENT_MISMATCH")
        end)
        test("full recipient inventory leaves both sides unchanged", function()
            local r = server()
            r.StateStore.Commit(nil, function(s) s.participants.runner.slots = {"other1", "other2"}; return true end)
            expect(transfer(r).status == "Rejected")
            expect(r.StateStore.Read().items.food.ownerId == "chef")
        end)
        test("inspector is rejected without fatal outcome or consumption", function()
            local r = server(); transfer(r)
            expect(execute(r, "inspector").status == "Rejected")
            local s = r.StateStore.Read()
            expect(not s.fatalTargetError and s.result == nil and s.items.food.ownerId == "runner")
        end)
        test("confirmed wrong customer causes immutable final failure", function()
            local r = server(); transfer(r)
            expect(execute(r, "customer").status == "Completed")
            local result = r.StateStore.Read().result
            expect(result.outcome == "Failure" and result.reason == "FATAL_TARGET_ERROR")
            r.SessionRecovery.Abort("DISCONNECT")
            expect(r.StateStore.Read().result.reason == "FATAL_TARGET_ERROR")
        end)
        test("C2 execution waits for cleanup and P2 can clean", function()
            local r = server(); transfer(r); expect(execute(r).status == "Completed")
            expect(r.StateStore.Read().missions.mission.state == "Cleanup")
            local c = command(3, "Cleanup"); c.targetId = "attempt:evidence:1"
            c.expectedVersions = {{collection = "evidence", id = c.targetId, version = r.StateStore.Read().evidence[c.targetId].version}}
            expect(r.CommandGateway.Handle("runner", c).status == "Started")
            expect(r.StageDirector.Tick(2))
            expect(r.StateStore.Read().missions.mission.state == "Closed")
            expect(r.StateStore.Read().result == nil)
            expect(r.StageDirector.Tick(298))
            expect(r.StateStore.Read().result.outcome == "Success")
        end)
        test("unresolved cleanup fails at close", function()
            local r = server(); transfer(r); execute(r); r.StageDirector.Tick(300)
            expect(r.StateStore.Read().result.reason == "MISSION_INCOMPLETE")
        end)
        test("explicit empty evidence closes mission", function()
            local r = server()
            r.StateStore.Commit(nil, function(s) s.missions.mission.evidenceDefinitions = {}; return true end)
            transfer(r); execute(r)
            expect(r.StateStore.Read().missions.mission.state == "Closed")
            r.SuspicionService.Apply("fatal", 100, "Test")
            expect(r.StateStore.Read().result.reason == "SUSPICION_LIMIT")
        end)
        test("missing evidence policy rejects execution", function()
            local r = server()
            r.StateStore.Commit(nil, function(s) s.missions.mission.evidenceDefinitions = nil; return true end)
            transfer(r)
            expect(execute(r).reason == "EVIDENCE_POLICY_REQUIRED")
            expect(r.StateStore.Read().items.food.ownerId == "runner")
        end)
        test("cancel arriving before start prevents resurrection", function()
            local r = server()
            local id = r.ActionTaskService.MakeId("runner", 1, 20)
            expect(r.ActionTaskService.Cancel("runner", 1, id))
            r.ActionTaskService.Register("Test", { validate = function() return true end, complete = function() return true end })
            local started, why = r.ActionTaskService.Start("runner", command(20, "Cook"), {kind = "Test", duration = 1, resources = {"station:A"}})
            expect(not started and why == "CANCELLED_BEFORE_START")
        end)
        test("completion rechecks range and releases locks", function()
            local r = server(); transfer(r); execute(r)
            local c = command(3, "Cleanup"); c.targetId = "attempt:evidence:1"
            c.expectedVersions = {{collection = "evidence", id = c.targetId, version = r.StateStore.Read().evidence[c.targetId].version}}
            expect(r.CommandGateway.Handle("runner", c).status == "Started")
            r.Adapters.canReach = function() return false, "OUT_OF_RANGE" end
            r.StageDirector.Tick(2)
            local s = r.StateStore.Read()
            expect(not s.evidence[c.targetId].cleared and next(s.locks) == nil and s.participants.runner.taskId == nil)
        end)
        test("task exactly on close is cancelled", function()
            local r = server(); transfer(r); execute(r)
            r.StageDirector.Tick(298)
            local c = command(3, "Cleanup"); c.targetId = "attempt:evidence:1"
            c.expectedVersions = {{collection = "evidence", id = c.targetId, version = r.StateStore.Read().evidence[c.targetId].version}}
            expect(r.CommandGateway.Handle("runner", c).status == "Started")
            r.StageDirector.Tick(2)
            expect(r.StateStore.Read().result.outcome == "Failure")
            expect(not r.StateStore.Read().evidence[c.targetId].cleared)
        end)
        test("long frame handles pre-close task deadline first", function()
            local r = server(); transfer(r); execute(r)
            r.StageDirector.Tick(297)
            local c = command(3, "Cleanup"); c.targetId = "attempt:evidence:1"
            c.expectedVersions = {{collection = "evidence", id = c.targetId, version = r.StateStore.Read().evidence[c.targetId].version}}
            expect(r.CommandGateway.Handle("runner", c).status == "Started")
            r.StageDirector.Tick(3)
            expect(r.StateStore.Read().result.outcome == "Success")
        end)
        test("shared pause freezes gameplay and renews epoch", function()
            local r = server()
            r.StageDirector.Tick(1); expect(r.SessionRecovery.Suspend())
            expect(not r.StageDirector.Tick(10))
            expect(r.GameClock.Now() == 1)
            r.SessionRecovery.AccumulatePause(5); expect(r.SessionRecovery.Resume())
            expect(r.StateStore.Read().participants.chef.epoch == 3)
            expect(r.CommandGateway.Handle("chef", command(1, "Transfer")).reason == "STALE_EPOCH")
        end)
        test("pause budget ends as technical abort", function()
            local r = server(); r.SessionRecovery.Suspend(); r.SessionRecovery.AccumulatePause(60)
            expect(r.StateStore.Read().result.outcome == "TechnicalAbort")
        end)
        test("witness is deduplicated and evidence alone is harmless", function()
            local r = server(); transfer(r); execute(r)
            expect(r.StateStore.Read().suspicion == 0)
            expect(r.WitnessService.Recognize("customer", "event1", "attempt:evidence:1", 10))
            expect(not r.WitnessService.Recognize("customer", "event1", "attempt:evidence:1", 10))
            expect(r.StateStore.Read().suspicion == 10)
        end)
        test("snapshot ordering and session isolation", function()
            local c = factories.FrameworkBootstrap.Create({}).Build(factories, "Client", {
                validateSnapshot = function() return true end
            })
            expect(c.ClientStateStore.AuthorizeSession("A"))
            expect(c.ClientStateStore.Apply({sessionId = "A", epoch = 1, revision = 2}))
            expect(not c.ClientStateStore.Apply({sessionId = "A", epoch = 1, revision = 1}))
            expect(not c.ClientStateStore.Apply({sessionId = "B", epoch = 1, revision = 3}))
            expect(c.ClientStateStore.Read().revision == 2)
        end)
        test("projection and reward adapters fail closed", function()
            local r = server()
            local snapshot, reason = r.SnapshotService.Build("chef")
            expect(snapshot == nil and reason == "RECIPIENT_PROJECTION_REQUIRED")
            local ok, why = r.ProgressionService.Apply({resultId = "R", outcome = "Success"})
            expect(not ok and why == "REWARD_POLICY_AND_STORAGE_UNCONFIRMED")
        end)
        test("malformed resource references are rejected without exceptions", function()
            local r = server()
            local c = command(91, "Transfer")
            c.itemId = "food"; c.itemVersion = 1; c.receiverId = "runner"
            c.expectedVersions = {42}
            expect(r.CommandGateway.Handle("chef", c).status == "Rejected")
            local ok = r.StateStore.CheckVersions(r.StateStore.Read(), {{collection = "suspicion", id = "bad", version = 1}})
            expect(not ok and r.StateStore.Read().phase == "Running")
        end)
        test("wire numeric task IDs match before-start cancellation", function()
            local r=server()
            local taskId=r.ActionTaskService.MakeId("chef",1,100)
            expect(taskId==r.ActionTaskService.MakeId("chef",1.0,100.0),"integer/float task identity differs")
            expect(r.ActionTaskService.Cancel("chef",1.0,taskId),"wire epoch rejected")
            r.ActionTaskService.Register("WireTest",{validate=function() return true end,complete=function() return true end})
            local c=command(100.0,"Cook"); c.epoch=1.0
            local ok,why=r.ActionTaskService.Start("chef",c,{kind="WireTest",duration=2,resources={"station:A"}})
            expect(not ok and why=="CANCELLED_BEFORE_START","cancelled wire start was resurrected")
        end)
        test("station has one owner and cancellation releases for the other player", function()
            local r=server()
            r.ActionTaskService.Register("Race",{validate=function() return true end,complete=function() return true end})
            local spec={kind="Race",duration=2,resources={"station:A"}}
            local ok,taskId=r.ActionTaskService.Start("chef",command(101,"Cook"),spec)
            expect(ok)
            local other,why=r.ActionTaskService.Start("runner",command(102,"Cook"),spec)
            expect(not other and why=="RESOURCE_BUSY")
            expect(r.ActionTaskService.Cancel("chef",1,taskId))
            expect(r.ActionTaskService.Start("runner",command(103,"Cook"),spec))
            expect(r.ActionTaskService.Cancel("chef",1,taskId))
            local state=r.StateStore.Read()
            expect(state.locks["station:A"]==state.participants.runner.taskId,"old cancellation released another task")
        end)
        test("duplicate task request reports running and terminal state without a second task", function()
            local r=server()
            r.ActionTaskService.Register("Repeat",{validate=function() return true end,complete=function(s)
                s.metadata.completions=(s.metadata.completions or 0)+1; return true
            end})
            r.CommandGateway.Register("Cook",function(id,c)
                local ok,taskId=r.ActionTaskService.Start(id,c,{kind="Repeat",duration=2,resources={"station:A"}})
                return {status=ok and "Started" or "Rejected",taskId=ok and taskId or nil}
            end)
            local c=command(104,"Cook")
            expect(r.CommandGateway.Handle("chef",c).status=="Started")
            expect(r.CommandGateway.Handle("chef",c).status=="Running")
            r.StageDirector.Tick(2)
            expect(r.CommandGateway.Handle("chef",c).status=="Completed")
            expect(r.StateStore.Read().metadata.completions==1)
        end)
        test("placement and automatic task start commit atomically", function()
            local r=server()
            local allow=false
            r.ActionTaskService.Register("Auto",{validate=function() return allow,"REJECTED_AFTER_PLACEMENT" end,complete=function() return true end})
            local function place(s) s.metadata.placed=true; return true end
            local spec={kind="Auto",duration=2,resources={"station:A"}}
            local before=r.StateStore.Read().revision
            local ok=r.ActionTaskService.Start("chef",command(105,"Drop"),spec,place)
            expect(not ok)
            local state=r.StateStore.Read()
            expect(state.revision==before and state.metadata.placed==nil and state.participants.chef.taskId==nil)
            allow=true
            expect(r.ActionTaskService.Start("chef",command(106,"Drop"),spec,place))
            state=r.StateStore.Read()
            expect(state.metadata.placed and state.participants.chef.taskId and state.locks["station:A"])
            expect(state.revision==before+1,"placement and start were not one revision")
        end)
        return report
    end
    return api
end
