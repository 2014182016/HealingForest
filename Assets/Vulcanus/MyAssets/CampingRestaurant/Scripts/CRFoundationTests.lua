-- Isolated contract tests only. Do not attach to the gameplay Scene.
---@class CRFoundationTests: MetaTables
---@type CRFoundationTests: MetaTables
local this = __CREATOR__.new()

---@param _dependencies table
---@return table
function this.Create(_dependencies)
    local api = {}
    ---@param factories table
    ---@return table
    function api.Run(factories)
        local d = {}
        for _, name in ipairs({"CRDataRules", "CRRestaurantState", "CRPlayerState", "CRVisitSessionState",
            "CRWorkState", "CRActionPolicy", "CRRecipeCatalog", "CRCommandGuard", "CRServicePorts", "CRClientState"}) do
            d[name] = factories[name].Create(d)
        end
        local report = {cases={}, passed=0, failed=0}
        local function check(name, fn)
            local ok, reason = pcall(fn)
            report.cases[#report.cases+1] = {name=name, passed=ok, reason=tostring(reason)}
            if ok then report.passed=report.passed+1 else report.failed=report.failed+1 end
        end
        local function context()
            local restaurant = assert(d.CRRestaurantState.New("restaurant-A", "owner"))
            ---@type table
            local session = assert(d.CRVisitSessionState.New(restaurant, "visit-1", "day-1"))
            session.participants = {
                a={userId="owner", connected=true, commandEpoch=1},
                b={userId="visitor", connected=true, commandEpoch=2}
            }
            return restaurant, session, {userId="owner", participantId="a"}, {userId="visitor", participantId="b"}
        end
        local function command()
            return {restaurantId="restaurant-A", sessionId="visit-1", dayId="day-1", commandEpoch=2,
                commandId="cmd-1", action="Cook", expectedVersions={}}
        end
        check("Restaurant and personal ownership stay separate", function()
            local restaurant = d.CRRestaurantState.New("restaurant-A", "owner")
            local player = d.CRPlayerState.New("visitor")
            restaurant.salesBalance=46; restaurant.customerAffinity.guest=3
            assert(player.wallet==0 and next(player.appliedRewardIds)==nil)
            assert(restaurant.ownerUserId=="owner" and player.userId=="visitor")
        end)
        check("Personal ingredients never auto-share", function()
            local restaurant, session = context()
            local player = d.CRPlayerState.New("visitor")
            player.personalInventory.Herb=7
            assert(next(session.communalInventory)==nil and next(session.sessionBags)==nil)
            assert(next(restaurant.inventory)==nil and player.personalInventory.Herb==7)
        end)
        check("Drafts do not alias tables or claim saved state", function()
            local a = d.CRPlayerState.New("a")
            local b = d.CRPlayerState.New("b")
            a.personalInventory.Fish=2; a.appliedRewardIds.one=true
            assert(b.personalInventory.Fish==nil and b.appliedRewardIds.one==nil)
            assert(a.persistenceState=="UnsavedDraft")
        end)
        check("Invalid identities and non-integral epochs rejected", function()
            assert(d.CRPlayerState.New("")==nil)
            assert(d.CRRestaurantState.New("restaurant", nil)==nil)
            assert(not d.CRDataRules.IsCount(0/0) and not d.CRDataRules.IsCount(math.huge))
            assert(not d.CRDataRules.IsCount(1.5) and not d.CRDataRules.IsCount(-1))
        end)
        check("One owner can receive cooperative permissions", function()
            local r,s,a = context()
            s.participants.b=nil
            assert(d.CRActionPolicy.HasPermission(r,s,a,"Cook"))
            assert(d.CRActionPolicy.HasPermission(r,s,a,"Serve"))
        end)
        check("Visitors can farm cook serve deposit propose and donate", function()
            local r,s,_,b = context()
            for _,action in ipairs({"Farm","Cook","Serve","DepositSession","ProposeMenu","DonatePersonal"}) do
                assert(d.CRActionPolicy.HasPermission(r,s,b,action),action)
            end
        end)
        check("Visitor cannot manage by spoofing owner or role", function()
            local r,s,_,b = context()
            b.role="Owner"; b.ownerUserId="owner"
            for _,action in ipairs({"ChangeLayout","BuyFacility","ConfirmMenu","OpenBusiness"}) do
                local ok,why=d.CRActionPolicy.HasPermission(r,s,b,action)
                assert(not ok and why=="OWNER_ONLY",action)
            end
            b.userId="owner"
            assert(not d.CRActionPolicy.HasPermission(r,s,b,"ConfirmMenu"))
        end)
        check("Owner management permission and unknown action denial", function()
            local r,s,a = context()
            assert(d.CRActionPolicy.HasPermission(r,s,a,"ConfirmMenu"))
            assert(not d.CRActionPolicy.HasPermission(r,s,a,"Assassinate"))
            assert(not d.CRActionPolicy.HasPermission(r,s,a,"TradePersonal"))
        end)
        check("Restaurant mismatch and disconnected member rejected", function()
            local r,s,_,b = context()
            s.restaurantId="restaurant-B"
            assert(not d.CRActionPolicy.HasPermission(r,s,b,"Cook"))
            s.restaurantId=r.restaurantId; s.participants.b.connected=false
            assert(not d.CRActionPolicy.HasPermission(r,s,b,"Cook"))
        end)
        check("Envelope key stable and bound to authenticated participant", function()
            local _,s,_,b = context()
            local c=command()
            local ok,key=d.CRCommandGuard.ValidateEnvelope(s,b,c)
            local repeated,repeatedKey=d.CRCommandGuard.ValidateEnvelope(s,b,c)
            assert(ok and repeated and key==repeatedKey)
            c.participantId="a"
            assert(not d.CRCommandGuard.ValidateEnvelope(s,b,c))
        end)
        check("Other restaurant session day and stale epoch rejected", function()
            local _,s,_,b = context()
            for _,field in ipairs({"restaurantId","sessionId","dayId"}) do
                local c=command(); c[field]="old"
                assert(not d.CRCommandGuard.ValidateEnvelope(s,b,c),field)
            end
            local c=command(); c.commandEpoch=1
            assert(not d.CRCommandGuard.ValidateEnvelope(s,b,c))
        end)
        check("Missing version envelope and actor spoof rejected", function()
            local _,s,_,b = context()
            local c=command(); c.expectedVersions=nil
            assert(not d.CRCommandGuard.ValidateEnvelope(s,b,c))
            c=command(); c.userId="owner"
            assert(not d.CRCommandGuard.ValidateEnvelope(s,b,c))
        end)
        check("Work state separate from transient input attempt", function()
            local work=d.CRWorkState.New("work-1","HerbGrilledFish","grill-1")
            work.inputProgress.Prepare=0.6; work.mistakes.Prepare=2
            work.attempt={taskId="task-old"}
            work.attempt={taskId="task-new"}
            assert(work.inputProgress.Prepare==0.6 and work.mistakes.Prepare==2)
            assert(work.workId=="work-1" and work.finalRetrievalConfirmed==false)
        end)
        check("Recipe yields and portions use camping design", function()
            local recipes=d.CRRecipeCatalog.List()
            assert(recipes.HerbGrilledFish.ingredients.Fish==1 and recipes.HerbGrilledFish.ingredients.Herb==1)
            assert(recipes.HerbGrilledFish.portions==1 and recipes.HerbGrilledFish.basePricePerPortion==40)
            assert(recipes.ClamSoup.ingredients.Clam==3 and recipes.ClamSoup.portions==3)
            assert(recipes.ClamSoup.basicSupplies.Water and recipes.ClamSoup.sharedPotQuality)
            recipes.ClamSoup.portions=999
            assert(d.CRRecipeCatalog.List().ClamSoup.portions==3)
        end)
        check("Unimplemented ports never claim save or reward success", function()
            assert(not d.CRServicePorts.Execute("SaveRestaurant"))
            assert(not d.CRServicePorts.Execute("PayVisitorReward"))
            assert(d.CRServicePorts.Describe().VisitorRewardPolicy=="Undecided")
        end)
        check("Client starts blocked without snapshot and has isolated pending", function()
            local a=d.CRClientState.New(); local b=d.CRClientState.New()
            a.pendingCommands.one=true
            assert(not a.ready and a.publicSnapshot==nil and a.stateRevision==-1)
            assert(b.pendingCommands.one==nil)
        end)
        return report
    end
    return api
end
