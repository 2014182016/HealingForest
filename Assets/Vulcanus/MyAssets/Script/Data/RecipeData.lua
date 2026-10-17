-- Declarative single-serving recipe DAG. Pure server data, copied into snapshots for UI.
---@class RecipeData: MetaTables
---@type RecipeData: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "RecipeData" end
function this.Create(dependencies)
    local copy=dependencies.FrameworkSupport.Copy
    local api={}
    local function dense(list)
        if type(list)~="table" then return false end
        local count=0
        for key in pairs(list) do if type(key)~="number" or key%1~=0 or key<1 or key>#list then return false end;count=count+1 end
        return count==#list
    end
    local ingredients={Vegetables="채소 묶음",Meat="고기",DessertBase="디저트 재료",Patty="생 패티",
        Bun="번",Cheese="치즈",Dough="반죽",Sauce="피자 소스",Mushroom="버섯",
        Pepperoni="페퍼로니",Potato="감자",Cup="빈 컵",Cream="디저트 내용물",Topping="토핑"}
    local operations={Chop=true,Mix=true,Roll=true,PrepareCup=true,Pot=true,Pan=true,Oven=true,
        Assemble=true,Top=true,Plate=true,FillCup=true,Finish=true}
    local heat={Pot=true,Pan=true,Oven=true}
    local function step(id,label,operation,seconds,inputs,output,outputLabel,quality)
        return {id=id,label=label,operation=operation,seconds=seconds,inputs=inputs,output=output,
            outputLabel=outputLabel,quality=quality,mode=heat[operation] and "Automatic" or "Manual"}
    end
    local function recipe(id,label,raw,steps,family,price)
        return {id=id,label=label,ingredients=raw,steps=steps,finalToken="ready",visualFamily=family,
            price=price,consumptionPolicy="OnComplete",cancellationPolicy="PreserveProgress"}
    end
    function api.Ingredients() return copy(ingredients) end
    function api.Operations() return copy(operations) end
    function api.Builtins()
        local r={}
        local function add(v) r[v.id]=v end
        add(recipe("ForestStew","숲속 스튜",{"Vegetables"},{
            step("chop","채소 손질","Chop",2,{Vegetables=1},"chopped","손질 채소","Chopped"),
            step("boil","냄비 조리","Pot",5,{chopped=1},"stew","끓인 스튜","Cooked"),
            step("bowl","그릇에 담기","Plate",1,{stew=1},"ready","숲속 스튜","Ready")},"Stew",100))
        add(recipe("Steak","스테이크",{"Meat"},{
            step("grill","고기 굽기","Pan",5,{Meat=1},"grilled","구운 고기","Cooked"),
            step("plate","플레이팅","Plate",1,{grilled=1},"ready","스테이크","Ready")},"Steak",110))
        add(recipe("Dessert","디저트",{"DessertBase"},{
            step("mix","재료 혼합","Mix",3,{DessertBase=1},"mixed","혼합한 디저트","Chopped"),
            step("cup","컵에 담기","Plate",1,{mixed=1},"ready","디저트","Ready")},"Dessert",90))
        add(recipe("Burger","기본 버거",{"Patty","Bun"},{
            step("grill","패티 굽기","Pan",4,{Patty=1},"grilled","구운 패티","Cooked"),
            step("assemble","번과 패티 조립","Assemble",2,{grilled=1,Bun=1},"ready","기본 버거","Ready")},"Steak",110))
        add(recipe("Cheeseburger","치즈버거",{"Patty","Bun","Cheese"},{
            step("grill","패티 굽기","Pan",4,{Patty=1},"grilled","구운 패티","Cooked"),
            step("assemble","번·패티·치즈 조립","Assemble",2,{grilled=1,Bun=1,Cheese=1},"ready","치즈버거","Ready")},"Steak",120))
        add(recipe("Salad","샐러드",{"Vegetables"},{
            step("chop","채소 손질","Chop",2,{Vegetables=1},"chopped","손질 채소","Chopped"),
            step("combine","그릇에 조합","Assemble",2,{chopped=1},"ready","샐러드","Ready")},"Stew",90))
        local function pizza(id,label,extra,prepared)
            local raw={"Dough","Sauce","Cheese"};local steps={}
            steps[#steps+1]=step("roll","반죽 펴기","Roll",2,{Dough=1},"rolled","편 반죽","Chopped")
            local toppings={rolled=1,Sauce=1,Cheese=1}
            if extra then
                raw[#raw+1]=extra
                if prepared then
                    steps[#steps+1]=step("chop","버섯 손질","Chop",2,{Mushroom=1},"mushroom","손질 버섯","Chopped")
                    toppings.mushroom=1
                else toppings[extra]=1 end
            end
            steps[#steps+1]=step("top","소스와 토핑 올리기","Top",2,toppings,"topped","토핑한 피자","Chopped")
            steps[#steps+1]=step("bake","오븐 굽기","Oven",8,{topped=1},"baked","구운 피자","Cooked")
            steps[#steps+1]=step("plate","접시에 옮기기","Plate",1,{baked=1},"ready",label,"Ready")
            add(recipe(id,label,raw,steps,"Steak",140))
        end
        pizza("CheesePizza","치즈 피자")
        pizza("MushroomPizza","버섯 피자","Mushroom",true)
        pizza("PepperoniPizza","페퍼로니 피자","Pepperoni")
        add(recipe("SteakSet","스테이크 정식",{"Meat","Potato"},{
            step("grill","고기 굽기","Pan",5,{Meat=1},"grilled","구운 고기","Cooked"),
            step("chop","감자 손질","Chop",2,{Potato=1},"cutPotato","손질 감자","Chopped"),
            step("potato","감자 조리","Pot",4,{cutPotato=1},"cookedPotato","익힌 감자","Cooked"),
            step("combine","고기와 감자를 한 접시에","Assemble",2,{grilled=1,cookedPotato=1},"ready","스테이크 정식","Ready")},"Steak",160))
        add(recipe("BistroBurger","채소 버거",{"Patty","Bun","Vegetables"},{
            step("grill","패티 굽기","Pan",4,{Patty=1},"grilled","구운 패티","Cooked"),
            step("chop","채소 손질","Chop",2,{Vegetables=1},"chopped","손질 채소","Chopped"),
            step("assemble","번·패티·채소 조립","Assemble",2,{grilled=1,chopped=1,Bun=1},"ready","채소 버거","Ready")},"Steak",130))
        add(recipe("GardenSalad","정원 샐러드",{"Vegetables"},{
            step("chop","채소 손질","Chop",2,{Vegetables=1},"chopped","손질 채소","Chopped"),
            step("combine","채소 조합","Assemble",2,{chopped=1},"combined","조합한 샐러드","Chopped"),
            step("plate","그릇에 담기","Plate",1,{combined=1},"ready","정원 샐러드","Ready")},"Stew",100))
        add(recipe("CupDessert","컵 디저트",{"Cup","Cream","Topping"},{
            step("cup","컵 준비","PrepareCup",1,{Cup=1},"cup","준비한 컵","Chopped"),
            step("fill","내용물과 토핑 담기","FillCup",2,{cup=1,Cream=1,Topping=1},"filled","채운 디저트 컵","Chopped"),
            step("finish","홀 앞에서 마무리","Finish",1,{filled=1},"ready","컵 디저트","Ready")},"Dessert",110))
        local cold=copy(r.Dessert);cold.id="ColdDessert";cold.label="차가운 디저트"
        cold.steps[2].outputLabel=cold.label;add(cold)
        return r
    end
    function api.Validate(value)
        if type(value)~="table" or type(value.id)~="string" or value.id=="" or type(value.label)~="string" or value.label=="" then return false,"INVALID_RECIPE_ID" end
        if value.consumptionPolicy~="OnComplete" or value.cancellationPolicy~="PreserveProgress" then return false,"INVALID_RECIPE_POLICY" end
        if type(value.price)~="number" or value.price~=value.price or value.price<0 or value.price>1000000 or value.price%1~=0 then return false,"INVALID_RECIPE_PRICE" end
        if not dense(value.ingredients) or #value.ingredients==0 or not dense(value.steps) or #value.steps==0 then return false,"EMPTY_RECIPE" end
        if not ({Stew=true,Steak=true,Dessert=true})[value.visualFamily] then return false,"INVALID_VISUAL_FAMILY" end
        local known,used,ids,produced,signatures={},{},{},{},{}
        for _,token in ipairs(value.ingredients) do
            if not ingredients[token] or known[token] then return false,"INVALID_OR_DUPLICATE_INGREDIENT" end
            known[token]=true
        end
        for _,s in ipairs(value.steps) do
            if type(s)~="table" or type(s.id)~="string" or s.id=="" or ids[s.id] then return false,"INVALID_OR_DUPLICATE_STEP" end
            ids[s.id]=true
            if type(s.label)~="string" or s.label=="" or type(s.outputLabel)~="string" or s.outputLabel=="" then return false,"STEP_LABEL_REQUIRED" end
            if not operations[s.operation] or s.mode~=(heat[s.operation] and "Automatic" or "Manual") then return false,"INVALID_STEP_MODE" end
            if type(s.seconds)~="number" or s.seconds~=s.seconds or s.seconds<=0 or s.seconds>300 then return false,"INVALID_STEP_DURATION" end
            if type(s.inputs)~="table" or next(s.inputs)==nil then return false,"STEP_INPUTS_REQUIRED" end
            if type(s.output)~="string" or s.output=="" or known[s.output] then return false,"DUPLICATE_STEP_OUTPUT" end
            if not ({Chopped=true,Cooked=true,Ready=true})[s.quality] then return false,"INVALID_OUTPUT_QUALITY" end
            if (s.quality=="Ready")~=(s.output==value.finalToken) then return false,"INVALID_TERMINAL_STEP" end
            for token,count in pairs(s.inputs) do
                -- Topological order forbids cycles/forward references; branch order is otherwise free.
                if not known[token] then return false,"UNKNOWN_OR_FORWARD_INPUT" end
                if type(count)~="number" or count%1~=0 or count<1 or count>8 then return false,"INVALID_INPUT_QUANTITY" end
                if produced[token] and (used[token] or count~=1) then return false,"INTERMEDIATE_REUSED" end
                used[token]=true
            end
            local parts={}
            for token,count in pairs(s.inputs) do parts[#parts+1]=token..":"..tostring(count) end
            table.sort(parts)
            -- Input-equivalent steps cannot be selected deterministically at a station.
            local signature=table.concat(parts,"|")
            if signatures[signature] then return false,"AMBIGUOUS_STEP_INPUTS" end
            signatures[signature]=true
            known[s.output]=true;produced[s.output]=true
        end
        if not produced[value.finalToken] or used[value.finalToken] then return false,"FINAL_OUTPUT_REQUIRED" end
        for token in pairs(known) do if token~=value.finalToken and not used[token] then return false,"UNUSED_RECIPE_BRANCH" end end
        return true
    end
    function api.New(values)
        local v=copy(values or {})
        local ok,why=api.Validate(v);if not ok then return nil,why end
        return v
    end
    return api
end
