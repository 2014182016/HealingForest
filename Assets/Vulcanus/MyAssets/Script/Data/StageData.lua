-- Six cooking curricula on logical station IDs. Scene art/layout is a separate concern.
---@class StageData: MetaTables
---@type StageData: MetaTables
local this=__CREATOR__.new()
function this.GetClassName() return "StageData" end
function this.Create(dependencies)
    local copy=dependencies.FrameworkSupport.Copy
    local api={}
    local function dense(list)
        if type(list)~="table" then return false end
        local count=0
        for key in pairs(list) do if type(key)~="number" or key%1~=0 or key<1 or key>#list then return false end;count=count+1 end
        return count==#list
    end
    local function work(label,ops) return {label=label,operations=ops,capacity=6} end
    function api.Builtins()
        local common={Prep=work("손질·혼합대",{"Chop","Mix","Roll","PrepareCup"}),
            Stove=work("화구",{"Pot","Pan"}),Plate=work("조립·플레이팅대",{"Assemble","Plate","Top"}),
            PassNorth=work("북쪽 인계대",{}),PassSouth=work("남쪽 인계대",{})}
        local function stage(id,label,lesson,menus,a,b)
            return {id=id,label=label,lesson=lesson,duration=300,recipePool=menus,
                supplies={SupplyA=a,SupplyB=b},stations=copy(common),orderTables={"Table1","Table2","Table3","Table4"},
                deliveryRoutes={"PassNorth","PassSouth"},requiredMissionIds={},missionPool={},
                nextStageId=id<6 and id+1 or nil,washSeconds=2,
                -- Six visits, at least 30 seconds apart; patience starts at the seat.
                customerFlow={schedule={10,40,70,100,130,160},maxActive=2,cutoff=260,
                    arrivalInterval=30,patienceSeconds=90,eatSeconds=5,leaveSeconds=2,
                    walkSpeed=2.8,timeoutGoldPenalty=30}}
        end
        local stages={}
        stages[1]=stage(1,"숲속 작은 식당","만들어서 넘기기 · 메뉴별 다른 순서",
            {"ForestStew","Steak","Dessert"},{"Vegetables","Meat"},{"DessertBase"})
        stages[2]=stage(2,"버거 다이너","각자 준비해서 합치기 · 중앙 조립대",
            {"Burger","Cheeseburger","Salad"},{"Patty","Vegetables"},{"Bun","Cheese"})
        stages[3]=stage(3,"피자 식당","맡겨 놓고 돌아오기 · 자동 오븐과 회수",
            {"CheesePizza","MushroomPizza","PepperoniPizza"},{"Dough","Mushroom","Pepperoni"},{"Sauce","Cheese"})
        stages[3].stations.Stove=work("자동 오븐",{"Oven"})
        stages[4]=stage(4,"그릴 비스트로","두 준비물을 한 접시에 모으기",
            {"SteakSet","BistroBurger","ForestStew"},{"Meat","Patty","Vegetables"},{"Potato","Bun"})
        stages[4].stations.Prep=work("손질·감자 조리대",{"Chop","Pot"})
        stages[5]=stage(5,"정원 카페","어느 길로 전달할지 결정하기",
            {"GardenSalad","CupDessert","ForestStew"},{"Vegetables","Cup"},{"Cream","Topping"})
        stages[5].stations.PassSouth=work("홀 앞 디저트 마무리·남쪽 인계대",{"FillCup","Finish"})
        stages[6]=stage(6,"연회 레스토랑","다음 병목을 예상하기 · 네 가지 메뉴",
            {"ForestStew","SteakSet","CheesePizza","ColdDessert"},{"Vegetables","Meat","Potato","Dough"},{"Sauce","Cheese","DessertBase"})
        stages[6].stations.Prep=work("손질·혼합·보조 화구",{"Chop","Mix","Roll","Pot"})
        stages[6].stations.Stove=work("그릴·냄비·오븐",{"Pan","Pot","Oven"})
        stages[6].variants={Burger={replace="CheesePizza",recipeId="BistroBurger",
            supplies={SupplyA={"Vegetables","Meat","Potato","Patty"},SupplyB={"Bun","DessertBase"}}}}
        return stages
    end
    function api.Get(id,variant)
        local stage=api.Builtins()[id]
        if not stage then return nil,"UNKNOWN_STAGE" end
        if variant and variant~="" then
            local v=stage.variants and stage.variants[variant]
            if not v then return nil,"UNKNOWN_STAGE_VARIANT" end
            for i,recipe in ipairs(stage.recipePool) do if recipe==v.replace then stage.recipePool[i]=v.recipeId end end
            stage.supplies=copy(v.supplies);stage.variant=variant
        end
        -- One ingredient per physical display; recipe selection never changes its contents.
        local displays,tokens={},{}
        for _,group in ipairs({"SupplyA","SupplyB"}) do
            for _,token in ipairs(stage.supplies[group] or {}) do
                if not tokens[token] then
                    tokens[token]=true
                    displays[#displays+1]=token
                end
            end
        end
        local physical={}
        for i,token in ipairs(displays) do physical["Supply"..string.char(64+i)]={token} end
        stage.supplies=physical
        return stage
    end
    function api.Validate(stage,recipes)
        if type(stage)~="table" or type(stage.id)~="number" or stage.id%1~=0 or stage.id<1
            or type(stage.label)~="string" or stage.label=="" then return false,"INVALID_STAGE" end
        if type(stage.duration)~="number" or stage.duration~=stage.duration or stage.duration<=0 or stage.duration>3600 then return false,"INVALID_STAGE_DURATION" end
        if type(stage.washSeconds)~="number" or stage.washSeconds~=stage.washSeconds or stage.washSeconds<=0 or stage.washSeconds>60 then return false,"INVALID_WASH_DURATION" end
        if not dense(stage.recipePool) or #stage.recipePool==0 or type(recipes)~="table" then return false,"STAGE_MENU_REQUIRED" end
        if type(stage.supplies)~="table" or type(stage.stations)~="table" then return false,"STAGE_STATIONS_REQUIRED" end
        local raw=dependencies.RecipeData.Ingredients()
        local operations=dependencies.RecipeData.Operations()
        local supplied,available={},{}
        for id,list in pairs(stage.supplies) do
            if not ({SupplyA=true,SupplyB=true,SupplyC=true,SupplyD=true,SupplyE=true,SupplyF=true,SupplyG=true})[id] then return false,"UNKNOWN_SUPPLY_STATION" end
            if not dense(list) or #list==0 then return false,"EMPTY_SUPPLY" end
            local seen={}
            for _,token in ipairs(list) do
                if not raw[token] or seen[token] then return false,"INVALID_SUPPLY_INGREDIENT" end
                seen[token]=true;supplied[token]=true
            end
        end
        local allowed={Prep=true,Stove=true,Plate=true,PassNorth=true,PassSouth=true}
        for id,s in pairs(stage.stations) do
            if not allowed[id] or type(s)~="table" or type(s.label)~="string" or not dense(s.operations)
                or type(s.capacity)~="number" or s.capacity%1~=0 or s.capacity<1 or s.capacity>8 then return false,"INVALID_WORK_STATION" end
            local seen={}
            for _,op in ipairs(s.operations) do
                if not operations[op] or seen[op] then return false,"INVALID_STATION_OPERATION" end
                seen[op]=true;available[op]=math.max(available[op] or 0,s.capacity)
            end
        end
        local menu={}
        for _,id in ipairs(stage.recipePool) do
            if menu[id] or not recipes[id] or recipes[id].id~=id then return false,"UNKNOWN_OR_DUPLICATE_MENU" end
            local ok,why=dependencies.RecipeData.Validate(recipes[id]);if not ok then return false,why end
            menu[id]=true
            for _,token in ipairs(recipes[id].ingredients) do if not supplied[token] then return false,"INGREDIENT_NOT_SUPPLIED" end end
            for _,s in ipairs(recipes[id].steps) do
                local count=0;for _,n in pairs(s.inputs) do count=count+n end
                if not available[s.operation] or count>available[s.operation] then return false,"STEP_STATION_UNAVAILABLE" end
            end
        end
        local flow=stage.customerFlow
        if type(flow)~="table" or not dense(flow.schedule) or #flow.schedule==0 then return false,"CUSTOMER_SCHEDULE_REQUIRED" end
        if type(flow.maxActive)~="number" or flow.maxActive%1~=0 or flow.maxActive<1 or flow.maxActive>2
            or type(flow.cutoff)~="number" or flow.cutoff<0 or flow.cutoff>=stage.duration then return false,"INVALID_CUSTOMER_FLOW" end
        for _,key in ipairs({"patienceSeconds","eatSeconds","leaveSeconds"}) do
            local value=flow[key]
            if type(value)~="number" or value~=value or value<=0 or value>stage.duration then return false,"INVALID_CUSTOMER_FLOW" end
        end
        for _,key in ipairs({"arrivalInterval","walkSpeed"}) do
            local value=flow[key]
            if type(value)~="number" or value~=value or value<=0 or value>300 then return false,"INVALID_CUSTOMER_FLOW" end
        end
        local penalty=flow.timeoutGoldPenalty
        if type(penalty)~="number" or penalty~=penalty or penalty%1~=0 or penalty<0 or penalty>1000000 then return false,"INVALID_CUSTOMER_PENALTY" end
        local previous=-1
        for _,due in ipairs(flow.schedule) do
            if type(due)~="number" or due~=due or due<=previous or due>flow.cutoff then return false,"INVALID_CUSTOMER_SCHEDULE" end
            previous=due
        end
        local tables={}
        if not dense(stage.orderTables) or #stage.orderTables==0 then return false,"ORDER_TABLES_REQUIRED" end
        for _,id in ipairs(stage.orderTables) do
            if not ({Table1=true,Table2=true,Table3=true,Table4=true})[id] or tables[id] then return false,"INVALID_ORDER_TABLE" end
            tables[id]=true
        end
        if not dense(stage.deliveryRoutes) or #stage.deliveryRoutes==0 then return false,"DELIVERY_ROUTES_REQUIRED" end
        for _,id in ipairs(stage.deliveryRoutes) do
            if (id~="Plate" and id~="PassNorth" and id~="PassSouth") or not stage.stations[id] then return false,"INVALID_DELIVERY_ROUTE" end
        end
        return true
    end
    function api.New(values,recipes)
        local stage=copy(values or {})
        local ok,why=api.Validate(stage,recipes);if not ok then return nil,why end
        return stage
    end
    return api
end
