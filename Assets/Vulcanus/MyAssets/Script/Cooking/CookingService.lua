-- Healing Forest framework foundation.
-- Recipe-specific task rules must define consumption and cancellation before registration.
-- Execution: Server. Factory asset; no automatic gameplay or Scene binding.
-- Dependencies are local Lua instances supplied by FrameworkBootstrap.
-- Platform adapters must be verified before live use; no remote table calls.
---@class CookingService: MetaTables
---@field GetClassName fun(): string
---@field Create fun(dependencies: table): table
---@type CookingService: MetaTables
local this = __CREATOR__.new()

---@return string
function this.GetClassName()
    return "CookingService"
end

---@param dependencies table
---@return table
function this.Create(dependencies)
    local support = dependencies.FrameworkSupport
    local registered = {}
    local api = {}
    function api.RegisterRecipe(recipe, rule)
        if type(recipe) ~= "table" or type(recipe.id) ~= "string" or recipe.consumptionPolicy == nil
            or recipe.cancellationPolicy == nil then return false, "RECIPE_POLICY_REQUIRED" end
        if registered[recipe.id] then return false, "RECIPE_ALREADY_REGISTERED" end
        local ok, reason = dependencies.ActionTaskService.Register("Cook:" .. recipe.id, rule)
        if ok then registered[recipe.id] = dependencies.FrameworkSupport.Copy(recipe) end
        return ok, reason
    end
    function api.Start(participantId, command, recipeId, stationId, duration, prepare)
        if registered[recipeId] == nil then return false, "RECIPE_RULE_NOT_REGISTERED" end
        if type(command) ~= "table" or not dependencies.FrameworkSupport.IsId(command.itemId) then return false, "ITEM_REQUIRED" end
        return dependencies.ActionTaskService.Start(participantId, command, {
            kind = "Cook:" .. recipeId, recipeId = recipeId, stationId = stationId,
            duration = duration, resources = {"station:" .. stationId, "item:" .. command.itemId}, itemId = command.itemId,
            progressCollection = "items", progressId = command.itemId
        }, prepare)
    end

    -- Data-driven kitchen configuration. The legacy RegisterRecipe/Start API above remains for mission fixtures.
    local stage,recipes,rawNames
    local function contains(list,value)
        for _,v in ipairs(list or {}) do if v==value then return true end end
        return false
    end
    local function idsAt(station)
        if station.itemIds then return support.Copy(station.itemIds) end
        return station.itemId and {station.itemId} or {}
    end
    local function placeIds(station,ids) station.itemIds=ids;station.itemId=ids[1];dependencies.StateStore.Bump(station) end
    local function findStep(state,station,ids,partial)
        if #ids==0 then return nil end
        local recipeId,counts=nil,{}
        for _,id in ipairs(ids) do
            local item=state.items[id]
            if not item or not item.token or item.missionId or item.quality=="Dirty" or item.quality=="Ready"
                or (recipeId and recipeId~=item.recipeId) then return nil end
            recipeId=item.recipeId;counts[item.token]=(counts[item.token] or 0)+1
        end
        local recipe=recipes and recipes[recipeId]
        if not recipe then return nil end
        for _,step in ipairs(recipe.steps) do
            if contains(station.operations,step.operation) then
                local valid=true
                for token,count in pairs(counts) do if not step.inputs[token] or count>step.inputs[token] then valid=false end end
                if not partial then
                    for token,count in pairs(step.inputs) do if counts[token]~=count then valid=false end end
                end
                if valid then return step,recipe end
            end
        end
        return nil
    end
    local function taskKind(recipe,step) return "Recipe:"..recipe.id..":"..step.id end
    local function validateInputs(state,task,step)
        local station=state.stations[task.stationId]
        local p=state.participants[task.participantId]
        if not p or not p.connected or p.epoch~=task.epoch or not station then return false,"COOK_CONTEXT_LOST" end
        if task.mode~="Automatic" and (p.slots[1] or p.slots["1"]) then return false,"HANDS_NOT_EMPTY" end
        if not contains(station.operations,step.operation) then return false,"STEP_STATION_UNAVAILABLE" end
        local ids=idsAt(station);table.sort(ids)
        if not support.Equal(ids,task.inputIds) then return false,"COOK_CONTEXT_LOST" end
        for _,id in ipairs(ids) do
            local item=state.items[id]
            if not item or item.ownerId or item.location~=station.id or item.recipeId~=task.recipeId
                or item.missionId or item.token~=task.progressFingerprint[id] or item.version~=task.inputVersions[id] then return false,"COOK_CONTEXT_LOST" end
        end
        local actual=findStep(state,station,ids,false)
        if not actual or actual.id~=step.id then return false,"WRONG_INGREDIENTS" end
        if task.mode=="Automatic" then return true end
        return dependencies.WorldAdapter.CanReach(task.participantId,task.stationId,1.4)
    end
    local function registerStep(recipe,step)
        return dependencies.ActionTaskService.Register(taskKind(recipe,step),{
            validate=function(state,task) return validateInputs(state,task,step) end,
            complete=function(state,task)
                local ok,why=validateInputs(state,task,step);if not ok then return false,why end
                local item=state.items[task.itemId]
                for _,id in ipairs(task.inputIds) do
                    if id~=item.id then
                        local consumed=state.items[id];consumed.location="Consumed";consumed.ownerId=nil;consumed.slot=nil
                        consumed.actionProgress=nil;dependencies.StateStore.Bump(consumed)
                    end
                end
                item.token=step.output;item.label=step.outputLabel;item.quality=step.quality
                item.stepId=step.id;item.actionProgress=nil;item.handedOff=nil;item.lastDepositor=nil
                if step.quality=="Ready" then item.preparedBy=task.participantId end
                dependencies.StateStore.Bump(item)
                local station=state.stations[task.stationId]
                if station.kind=="Pass" then item.lastDepositor=task.participantId end
                placeIds(station,{item.id})
                return true
            end})
    end
    function api.Configure(selectedStage,definitions,goldOverrides)
        if stage then return false,"COOKING_ALREADY_CONFIGURED" end
        local ok,why=dependencies.StageData.Validate(selectedStage,definitions);if not ok then return false,why end
        local snapshot=dependencies.StateStore.Read()
        if not snapshot or snapshot.phase~="Lobby" then return false,"NOT_IN_LOBBY" end
        for id in pairs(selectedStage.stations) do if not snapshot.stations[id] then return false,"STATION_REFERENCE_MISSING" end end
        for id in pairs(selectedStage.supplies) do if not snapshot.stations[id] then return false,"STATION_REFERENCE_MISSING" end end
        for _,id in ipairs(selectedStage.orderTables) do if not snapshot.stations[id] then return false,"STATION_REFERENCE_MISSING" end end
        local active={}
        for _,id in ipairs(selectedStage.recipePool) do active[id]=support.Copy(definitions[id]) end
        local prices={}
        for id,r in pairs(active) do
            prices[id]=goldOverrides and goldOverrides[id] or r.price
            if not support.IsInteger(prices[id]) or prices[id]>1000000 then return false,"INVALID_RECIPE_PRICE" end
        end
        ok,why=dependencies.GameClock.Configure(selectedStage.duration);if not ok then return false,why end
        stage=support.Copy(selectedStage);recipes=active;rawNames=dependencies.RecipeData.Ingredients()
        for _,recipe in pairs(recipes) do
            for _,step in ipairs(recipe.steps) do
                local registeredOk,reason=registerStep(recipe,step);if not registeredOk then return false,reason end
            end
        end
        return dependencies.StateStore.Commit(snapshot.revision,function(state)
            state.metadata.stage=support.Copy(stage);state.metadata.stageId=stage.id
            state.metadata.recipes=support.Copy(recipes);state.metadata.ingredients=support.Copy(rawNames)
            state.metadata.recipeGold=prices;state.metadata.orderCursor=0
            for id,spec in pairs(stage.stations) do
                local station=state.stations[id]
                station.label=spec.label;station.operations=support.Copy(spec.operations);station.capacity=spec.capacity
                station.itemIds={};dependencies.StateStore.Bump(station)
            end
            for id,list in pairs(stage.supplies) do
                state.stations[id].ingredients=support.Copy(list)
                state.stations[id].label=rawNames[list[1]].." 진열대"
            end
            -- Customer arrivals create orders during Running; the lobby starts empty.
            return true
        end)
    end
    function api.NextOrder(state,orderId)
        -- Washing frees the current visit; only the scheduler can create another order.
        return dependencies.CustomerBehavior.Cleaned(state,orderId)
    end
    -- Prefer unfinished orders; physical supplies are never reserved or exhausted.
    local function rawCount(recipe,token,wanted)
        if token==wanted then return 1 end
        for _,step in ipairs(recipe.steps) do
            if step.output==token then
                local total=0
                for input,count in pairs(step.inputs) do total=total+count*rawCount(recipe,input,wanted) end
                return total
            end
        end
        return 0
    end
    local function supplyOrder(state,token)
        local fallbackRecipe,fallbackOrder
        for _,tableId in ipairs(stage.orderTables) do
            local station=state.stations[tableId]
            local orderId=station and station.orderId
            local order=orderId and state.orders[orderId]
            local recipe=order and recipes[order.recipeId]
            if order and order.state=="Active" and recipe and contains(recipe.ingredients,token) then
                fallbackRecipe=fallbackRecipe or recipe;fallbackOrder=fallbackOrder or orderId
                local existing=0
                for _,food in pairs(state.items) do
                    if food.orderId==orderId and food.recipeId==recipe.id and not food.missionId
                        and food.location~="Consumed" and food.location~="Discarded" then
                        existing=existing+rawCount(recipe,food.token,token)
                    end
                end
                if existing<rawCount(recipe,recipe.finalToken,token) then return recipe,orderId end
            end
        end
        if fallbackRecipe then return fallbackRecipe,fallbackOrder end
        for _,recipeId in ipairs(stage.recipePool) do
            local recipe=recipes[recipeId]
            if contains(recipe.ingredients,token) then return recipe,nil end
        end
        return nil
    end
    function api.Supply(participantId,command)
        return dependencies.StateStore.Commit(nil,function(state)
            local station=state.stations[command.targetId];local p=state.participants[participantId]
            if not station or station.kind~="Supply" or not p then return false,"INVALID_STATION" end
            if p.taskId then return false,"PLAYER_BUSY" end
            local held=p.slots[1]
            local old=held and state.items[held]
            if held then
                if not old or old.ownerId~=participantId or old.location~="Carried" then return false,"ITEM_NOT_OWNED" end
                if old.missionId or old.quality~="Raw" or not rawNames[old.token] or old.stepId
                    or (old.actionProgress and next(old.actionProgress)~=nil) then return false,"PREPARED_ITEM_PRESERVED" end
                if state.locks["item:"..held] then return false,"RESOURCE_BUSY" end
            end
            local token=station.ingredients and station.ingredients[1]
            if not token then return false,"INGREDIENT_NOT_SUPPLIED" end
            if old and old.token==token then return false,"ALREADY_HOLDING_INGREDIENT" end
            local recipe,orderId=supplyOrder(state,token)
            if not recipe then return false,"INGREDIENT_NOT_SUPPLIED" end
            local id=dependencies.ActionTaskService.MakeId(participantId,command.epoch,command.commandId)..":food"
            if state.items[id] then return false,"ITEM_ALREADY_EXISTS" end
            state.items[id]={id=id,kind="Food",recipeId=recipe.id,orderId=orderId,token=token,label=rawNames[token],
                visualFamily=recipe.visualFamily,quality="Raw",ownerId=participantId,slot=1,location="Carried",version=1}
            if old then
                -- Return and replacement are committed atomically; no discarded food or duplicate ownership.
                old.ownerId=nil;old.slot=nil;old.location="Consumed";old.returnedToSupply=true
                dependencies.StateStore.Bump(old)
            end
            p.slots[1]=id;dependencies.StateStore.Bump(p)
            return true
        end)
    end
    local function deposit(state,participantId,stationId,itemId)
        local p,station=state.participants[participantId],state.stations[stationId]
        local item=state.items[itemId];local ids=idsAt(station)
        if not item or item.ownerId~=participantId or p.slots[1]~=itemId or item.missionId then return false,"ITEM_NOT_OWNED" end
        if state.locks["item:"..itemId] or state.locks["station:"..stationId] then return false,"RESOURCE_BUSY" end
        if #ids>=(station.capacity or 1) then return false,"STATION_FULL" end
        ids[#ids+1]=itemId
        -- Pass counters also hold one finished dish for teammate handoff.
        if not (#ids==1 and station.kind=="Pass") and not findStep(state,station,ids,true) then return false,"WRONG_INGREDIENTS" end
        item.ownerId=nil;item.slot=nil;item.location=stationId
        if station.kind=="Pass" then item.lastDepositor=participantId end
        p.slots[1]=nil;dependencies.StateStore.Bump(p);dependencies.StateStore.Bump(item);placeIds(station,ids)
        return true
    end
    function api.Work(participantId,command)
        local store=dependencies.StateStore
        local state=store.Read();local station=state.stations[command.targetId];local p=state.participants[participantId]
        if not station or not p or not station.operations then return false,"INVALID_STATION" end
        local ids=idsAt(station)
        local held=p.slots[1];local added=command.action=="Drop" and held
        if added then ids[#ids+1]=added end
        local step,recipe=findStep(state,station,ids,false)
        if step and (command.action=="Cook" or added) then
            table.sort(ids)
            local spec={kind=taskKind(recipe,step),recipeId=recipe.id,stepId=step.id,label=step.label,
                operation=step.operation,mode=step.mode,automatic=step.mode=="Automatic",
                stationId=station.id,itemId=ids[1],duration=step.seconds,inputIds=ids,
                resources={"station:"..station.id},progressCollection="items",progressId=ids[1],
                progressFingerprint={},inputVersions={}}
            for _,id in ipairs(ids) do
                if not state.items[id] then return false,"ITEM_MISSING" end
                spec.resources[#spec.resources+1]="item:"..id
                spec.progressFingerprint[id]=state.items[id].token
            end
            local ok,result=dependencies.ActionTaskService.Start(participantId,command,spec,function(draft)
                if added then
                    local placed,why=deposit(draft,participantId,station.id,added);if not placed then return false,why end
                end
                for _,id in ipairs(ids) do spec.inputVersions[id]=draft.items[id].version end
                return true
            end)
            return ok,result,ok and result or nil
        end
        if command.action=="Cook" then return false,"WRONG_INGREDIENTS" end
        return store.Commit(nil,function(draft)
            local current=draft.stations[station.id];local player=draft.participants[participantId]
            if draft.locks["station:"..station.id] then return false,"RESOURCE_BUSY" end
            if added then return deposit(draft,participantId,station.id,added) end
            if command.action~="Pickup" or player.slots[1] then return false,"HANDS_NOT_EMPTY" end
            local items=idsAt(current);local itemId=items[#items];local item=itemId and draft.items[itemId]
            if not item then return false,"STATION_EMPTY" end
            if command.itemId~=itemId or draft.locks["item:"..itemId] then return false,"ITEM_VERSION_CONFLICT" end
            if current.kind=="Pass" and item.quality=="Ready" and item.lastDepositor and item.lastDepositor~=participantId then item.handedOff=true end
            item.ownerId=participantId;item.slot=1;item.location="Carried";player.slots[1]=itemId
            table.remove(items);placeIds(current,items);store.Bump(item);store.Bump(player)
            return true
        end)
    end
    return api
end
