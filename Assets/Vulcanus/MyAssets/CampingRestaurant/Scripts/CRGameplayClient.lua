-- Input, personal cooking panel and HUD only; authority lives in CRGameplayServer.
---@class CRGameplayClient: MetaTables
---@type CRGameplayClient: MetaTables
local this=__CREATOR__.new()
this.Server=__EX_VARIABLE__.serverScript()
this.Hud=__EX_VARIABLE__.component.text()
this.Hint=__EX_VARIABLE__.component.text()
this.Use=__EX_VARIABLE__.component.button()
this.UseText=__EX_VARIABLE__.component.text()
this.Alternate=__EX_VARIABLE__.component.button()
this.AlternateText=__EX_VARIABLE__.component.text()
this.Cancel=__EX_VARIABLE__.component.button()
this.Panel=__EX_VARIABLE__.uiEntity()
this.PanelText=__EX_VARIABLE__.component.text()
this.PanelMin=__EX_VARIABLE__.uiEntity()
this.PanelMax=__EX_VARIABLE__.uiEntity()
this.CutLines=__EX_VARIABLE__.uiEntity()
this.Customer=__EX_VARIABLE__.worldEntity()
this.FishDisplay=__EX_VARIABLE__.worldEntity()
this.HerbDisplay=__EX_VARIABLE__.worldEntity()
this.ClamDisplay=__EX_VARIABLE__.worldEntity()
this.FoodVisual=__EX_VARIABLE__.worldEntity()
this.FlowPrimary=__EX_VARIABLE__.component.button()
this.FlowPrimaryText=__EX_VARIABLE__.component.text()
this.FlowSecondary=__EX_VARIABLE__.component.button()
this.FlowSecondaryText=__EX_VARIABLE__.component.text()
this.MixFish=__EX_VARIABLE__.component.button()
this.MixFishText=__EX_VARIABLE__.component.text()
this.MixHerb=__EX_VARIABLE__.component.button()
this.MixHerbText=__EX_VARIABLE__.component.text()
this.MixClam=__EX_VARIABLE__.component.button()
this.MixClamText=__EX_VARIABLE__.component.text()
local modal,flowTarget,lastWorkId
local mix={Fish=0,Herb=0,Clam=0}
local arts={}
-- Local presentation only. Server snapshots still decide every score and reward.
local sounds,soundAt={},{}
local fx={mode="",entered=0,flipAt=-10,cutAt=-10,heat={0,0},nextBoil=0,feedbackUntil=0}
local fxNames={"CR_FxKnife","CR_FxSpoon","CR_FxSpatula","CR_FxEmbers","CR_FxGrill","CR_FxFish","CR_FxSteam1","CR_FxSteam2","CR_FxSpark","CR_HeatTrack1","CR_HeatTrack2","CR_HeatFill1","CR_HeatFill2"}
local state,json,input
local sequence,elapsed,poll,lastSample=0,0,0,0
local pointerId=nil
local pointerTask=nil
local panelOpen=false
local savedCursor=nil
local graphics={}
local touchX,touchY=.5,.5
local function setPanelMode(open)
    if panelOpen==open then return end
    panelOpen=open;pointerId=nil;pointerTask=nil
    if graphics.CR_ModalShade then graphics.CR_ModalShade:SetActive(open) end
    if not input then return end
    local gate=input.gate
    if open then
        if gate then gate:BlockAction("CR_PersonalPanel","D-padMove") end
        if input.cursor then
            savedCursor={lock=input.cursor.LockState,visible=input.cursor.isVisible}
            input.cursor:Set(sg.CursorLockMode.None,true)
        end
    else
        if gate then gate:ClearAllActionsByTag("CR_PersonalPanel") end
        if input and input.cursor and savedCursor then input.cursor:Set(savedCursor.lock,savedCursor.visible) end
        savedCursor=nil
    end
    for _,ref in ipairs(this.serviceApi.uiService:FindAll("JoyStickUI")) do ref:SetActive(not open) end
end
local function mark(name,active,x,y,width)
    local ref=graphics[name]
    if not ref then return end
    ref:SetActive(active)
    if active and x and y then width=width or 420;ref.anchoredPosition=sg.Vector2.New(-width/2+x*width,-140+y*210) end
end
local notice="내 식당을 불러오는 중"
local reasons={NO_REGISTERED_MENU="재료를 조합해 메뉴를 먼저 등록하세요",UNKNOWN_RECIPE="생선 1 + 허브 1 / 조개 3을 조합해 보세요",
 MENU_LOCKED="영업 중에는 메뉴를 바꿀 수 없어요",SELECT_MATERIALS="재료를 확인하고 조리 시작을 누르세요",
 USE_PLATE_ACTION="조리 패널에서 접시에 담아주세요",WORK_EXISTS="이미 시작된 조리가 있어요",WRONG_STAGE="현재 조리 단계를 확인하세요",
 PROFILE_LOADING="내 식당을 불러오는 중",OUT_OF_RANGE="대상 가까이 이동하세요",BAG_FULL="가방이 찼어요. 공동 재료함에 입고하세요",
 NODE_EMPTY="오늘 채집량을 모두 사용했어요",HANDS_BUSY="손에 든 요리를 먼저 옮겨주세요",PLAYER_BUSY="작업 중입니다",
 NO_MENU_INGREDIENTS="재료를 공동 재료함에 입고하세요",MATERIALS_MISSING="조리 재료가 부족해요",MENU_DISABLED="확정한 메뉴가 아닙니다",
 BUSINESS_REQUIRED="메뉴판에서 개점하세요",HARVEST_DAY_ONLY="채집은 낮에 할 수 있어요",PREPARED_FISH_REQUIRED="손질한 생선을 먼저 가져오세요",
 BOTH_SIDES_REQUIRED="양면 모두 65 이상 구워주세요",BURNT_DISCARD="탔어요. 보조 버튼으로 정리하세요",GRILL_EMPTY="손질한 생선을 올려주세요",
 MATCHING_PLATE_REQUIRED="주문과 같은 완성 요리가 필요해요",WRONG_OR_UNREADY_FOOD="주문과 요리를 확인하세요",
 SPEAR_COOLDOWN="물고기가 돌아오면 다시 조준하세요",WORK_BUSY="다른 작업 중입니다",STALE_WORK="작업 상태를 다시 확인하세요",OWNER_ONLY_SOLO_BUILD="현재 빌드는 내 식당 1인 운영입니다"}
local labels={Herb="허브 채집",Fish="생선 잡기",Clam="조개 채집",Depot="공동 재료함",Prep="생선 손질대",Grill="생선 화구",Soup="조개탕 냄비",Table="손님 식탁",Board="메뉴판"}
local recipes={HerbGrilledFish="허브 생선구이",ClamSoup="조개탕"}
local function player() return state and state.participants[state.metadata.ownerId] end
local function nearest()
    local p=this.serviceApi.playerService.localPlayer
    if not state or not p or not p.character then return nil,math.huge end
    local at=p.character.position;local best,dist=nil,math.huge
    for key,s in pairs(state.stations) do
        local v=math.sqrt((at.x-s.x)^2+(at.z-s.z)^2)
        if v<dist then best,dist=key,v end
    end
    return best,dist
end
local function send(action,target,extra)
    if not state or not this.Server then return end
    sequence=sequence+1
    local c=extra or {}
    c.action=action;c.target=target;c.sessionId=state.sessionId;c.epoch=state.epoch;c.commandId=sequence
    this.scriptObject:CallServer(this.Server,"Command",json.encode(c))
end
local function combination()
    if mix.Fish==1 and mix.Herb==1 and mix.Clam==0 then return "HerbGrilledFish" end
    if mix.Fish==0 and mix.Herb==0 and mix.Clam==3 then return "ClamSoup" end
end
local function stationFood(key)
    local st=state and state.stations[key]
    return st and st.itemId and state.items[st.itemId]
end
function this.UseNearest()
    if panelOpen then return end
    local key,dist=nearest();if not key or dist>3.8 then return end
    local p=player();if p and p.taskId then return end
    flowTarget=key
    if key=="Board" and (state.metadata.period=="Day" or state.metadata.period=="Prepare") then
        modal="Menu";mix={Fish=0,Herb=0,Clam=0};return
    end
    if (key=="Prep" or key=="Soup") and state.metadata.period=="Business" then
        local w=stationFood(key)
        if not w then modal="Materials";return end
        if w.stage=="Prepared" then modal="Prepared";return end
        if w.stage=="SoupReady" then modal="Plating";return end
    end
    if key=="Grill" and state.metadata.period=="Business" then
        local w=stationFood(key)
        if w then modal=w.stage=="Plating" and "Plating" or "Grill";return end
        local held=p and p.slots[1] and state.items[p.slots[1]]
        if held and held.stage=="Prepared" then modal="Grill" end
    end
    send("Use",key)
end
function this.SelectFish() mix.Fish=(mix.Fish+1)%2 end
function this.SelectHerb() mix.Herb=(mix.Herb+1)%2 end
function this.SelectClam() mix.Clam=(mix.Clam+1)%4 end
function this.FlowConfirm()
    if not state then return end
    local w=stationFood(flowTarget)
    if modal=="Menu" then
        if combination() then send("RegisterMenu","Board",{ingredients={Fish=mix.Fish,Herb=mix.Herb,Clam=mix.Clam}}) end
    elseif modal=="Materials" then send("StartCooking",flowTarget)
    elseif modal=="Prepared" then send("Use","Prep");modal=nil
    elseif modal=="Grill" and w then send("FinishCooking","Grill",{workId=w.id})
    elseif modal=="Plating" and w then send("Plate",flowTarget,{workId=w.id});modal=nil end
end
function this.FlowOther()
    if modal=="Menu" then
        local reg=state.metadata.registered or {}
        if reg.HerbGrilledFish or reg.ClamSoup then send("Use","Board") end
        modal=nil;flowTarget=nil
    elseif modal=="Grill" then send("Alternate","Grill")
    else this.CancelWork() end
end
function this.AlternateNearest()
    local p=player()
    if p and p.harvest=="Fish" then send("Spear",nil,{taskId=p.taskId});return end
    if panelOpen then if modal=="Grill" then this.FlowOther() end;return end
    local key,dist=nearest();if key and dist<=3.8 then send("Alternate",key) end
end
function this.CancelWork() pointerId=nil;modal=nil;flowTarget=nil;send("Cancel") end
function this.OnInput(action,buttonState)
    if buttonState~=sg.ButtonState.Press then return end
    if action=="Interaction" then this.UseNearest()
    elseif action=="Custom Interaction" then this.AlternateNearest() end
end
function this.OnPointer(action,edge,position,pid)
    if action~="Touch" then return end
    local p=player();local w=p and p.workId and state.items[p.workId]
    if modal=="Grill" and edge==sg.ButtonState.Press and this.Panel and this.Panel.rectTransform then
        local hit=this.Panel.rectTransform:ScreenToLocalPoint(position)
        if math.abs(hit.x)<=145 and math.abs(hit.y+35)<=125 then send("Alternate","Grill") end
        return
    end
    if not p or not p.taskId or (not w and not p.farming) or not this.Panel or not this.Panel.rectTransform then return end
    local kind
    if edge==sg.ButtonState.Press then kind="Press"
    elseif edge==sg.ButtonState.Release then kind="Release"
    elseif edge==sg.ButtonState.Drag then kind="Drag"
    else return end
    if pointerTask~=p.taskId then pointerId=nil;pointerTask=p.taskId end
    if kind=="Press" then
        if pointerId~=nil and pointerId~=pid then return end
    elseif pointerId~=pid then return end
    local point=this.Panel.rectTransform:ScreenToLocalPoint(position)
    local width=w and w.stage=="Soup" and 210 or 420
    local x,y=(point.x+width/2)/width,(point.y+140)/210
    if kind=="Press" then
        if x<0 or x>1 or y<0 or y>1 then return end
        pointerId=pid
    end
    x=math.max(-.1,math.min(1.1,x));y=math.max(-.1,math.min(1.1,y))
    touchX,touchY=x,y
    mark("CR_PointerMark",true,x,y,width)
    if kind=="Drag" and elapsed-lastSample<.04 then return end
    lastSample=elapsed
    local actionName=p.farming and "FarmPointer" or "Pointer"
    local function sample(k) send(actionName,nil,{workId=w and w.id,taskId=p.taskId,x=x,y=y,edge=k}) end
    -- A fast final movement may be throttled. Flush the end point before releasing.
    if kind=="Release" then sample("Drag") end
    sample(kind)
    if kind=="Release" then pointerId=nil end
end
local function sound(name,volume)
    local source=sounds[name]
    if not source or not source.clip or elapsed-(soundAt[name] or -10)<.12 then return end
    soundAt[name]=elapsed;source:PlayOneShot(source.clip,volume or 1)
end
local function celebrate(text)
    fx.feedback=text;fx.feedbackUntil=elapsed+2.2
end
local function observePresentation(nextState,previous)
    -- No catch-up sounds on initial load/reconnect, or on repeated snapshots.
    if not previous or previous.sessionId~=nextState.sessionId or nextState.revision<=previous.revision then return end
    for id,item in pairs(nextState.items) do
        local old=previous.items[id]
        if old then
            if item.cut and old.cut and item.cut.line>old.cut.line then
                fx.cutAt=elapsed;sound("Chop");celebrate("톡! 깔끔하게 손질했어요")
            end
            if item.face and old.face and item.face~=old.face then fx.flipAt=elapsed;sound("Pickup",.7) end
            if item.stage~=old.stage and (item.stage=="Plating" or item.stage=="SoupReady") then
                sound("Complete");celebrate("맛있게 완성! 손님에게 가져가세요")
            elseif item.stage=="Prepared" and old.stage=="Cut" then
                fx.cutAt=elapsed;sound("Chop");celebrate("손질 완료! 이제 불에 올려요")
            end
        end
    end
    local a,b=nextState.metadata,previous.metadata
    if a.revenue>b.revenue then sound("Complete");celebrate("서빙 완료!  +"..(a.revenue-b.revenue).." G") end
    for key,on in pairs(a.registered or {}) do
        if on and not (b.registered or {})[key] then sound("Complete",.8);celebrate("오늘의 메뉴판에 등록했어요") end
    end
    local p=nextState.participants[a.ownerId];local before=previous.participants[b.ownerId]
    if p and before and p.bag and before.bag and p.bag.Fish+p.bag.Clam+p.bag.Herb>before.bag.Fish+before.bag.Clam+before.bag.Herb then
        sound("Pickup",.8)
    end
end
__CLIENT_CALL__(this,sg.Type.string,sg.Type.string)
function this.Snapshot(payload,resultPayload)
    local ok,s=pcall(json.decode,payload)
    if ok and s.sessionId and (not state or s.sessionId~=state.sessionId or s.revision>=state.revision) then
        if not state then notice="허브는 왼쪽 숲, 조개와 생선은 오른쪽 해변 · 채집 후 공동 입고" end
        observePresentation(s,state)
        state=s
        local p=state.participants[state.metadata.ownerId]
        if p then
            if p.workId then
                lastWorkId=p.workId;modal=nil;flowTarget=state.items[p.workId].location
            elseif lastWorkId then
                local finished=state.items[lastWorkId]
                if flowTarget and finished and finished.stage=="Prepared" then modal="Prepared"
                elseif flowTarget and finished and finished.stage=="SoupReady" then modal="Plating" end
                lastWorkId=nil
            end
            if modal=="Grill" then
                local grilled=stationFood("Grill")
                if grilled and grilled.stage=="Plating" then modal="Plating"
                elseif not grilled and not p.slots[1] then modal=nil end
            end
            if state.metadata.period=="Closed" then modal=nil;flowTarget=nil end
        end
    end
    local good,r=pcall(json.decode,resultPayload)
    if good and r.reason then notice=reasons[r.reason] or r.reason
    elseif good and r.ok then notice="완료" end
end
local function txt(ref,s) if ref and ref.text~=s then ref.text=s end end
local function art(name,index,x,y,width,height)
    local ref=graphics[name];if not ref then return end
    ref:SetActive(index~=nil)
    if not index then return end
    if x then ref.anchoredPosition=sg.Vector2.New(x,y) end
    if width then ref.sizeDelta=sg.Vector2.New(width,height) end
    local raw=arts[name]
    if raw then
        local i=index-1;raw.uvRect=sg.Rect.New((i%4)/4,i<4 and .5 or 0,.25,.5)
    end
end
local function setVisible(name,on) local ref=graphics[name];if ref then ref:SetActive(on) end end
local function render()
    if not state then txt(this.Hud,"HEALINGFOREST\n"..notice);return end
    local m=state.metadata;local p=player();if not p then return end;local key,dist=nearest()
    local held=p.slots[1] or p.slots["1"];local food=held and state.items[held]
    local order=m.orderId and state.orders[m.orderId]
    local phase=({Day="낮 · 채집",Prepare="메뉴 준비",Business="밤 · 영업",Closed="영업 마감"})[m.period]
    local b=m.bin
    txt(this.Hud,string.format("<b>HEALINGFOREST</b>   DAY %d · %s    <color=#916023>%d G</color>\n<size=18>공동 재료  생선 %d · 조개 %d · 허브 %d   |   가방 %d/12</size>\n<size=18>주문  %s   ·   %s</size>",
        m.day,phase,m.revenue,b.Fish,b.Clam,b.Herb,p.bag.Fish+p.bag.Clam+p.bag.Herb,
        order and recipes[order.recipeId] or (m.period=="Business" and "오늘 주문 완료" or "개점 대기"),
        food and ((recipes[food.recipeId] or "요리").." · "..(food.quality=="Ready" and "서빙 준비" or "손질 완료")) or "빈손"))
    local near=key and dist<=3.8
    local action,alt="가까이 이동","보조"
    if near then
        action=labels[key]
        if key=="Board" then
            action=({Day="재료 조합 · 메뉴 등록",Prepare="메뉴판 열기",Business="영업 마감",Closed="다음 날"})[m.period]
            alt="재료 조합으로 메뉴 등록"
        elseif key=="Depot" then action=food and "요리 잠시 놓기" or (state.stations.Depot.itemId and "보관 요리 집기" or "가방 전부 입고")
        elseif key=="Grill" then action=state.stations.Grill.itemId and "굽기 패널 열기" or "생선 올리기";alt="뒤집기 / 탄 생선 정리"
        elseif key=="Table" then action="주문 서빙"
        elseif key=="Prep" then
            local w=state.stations.Prep.itemId and state.items[state.stations.Prep.itemId]
            action=w and (w.stage=="Prepared" and "손질 생선 집기" or "손질 이어하기") or "생선 손질 시작"
        elseif key=="Soup" then
            local w=state.stations.Soup.itemId and state.items[state.stations.Soup.itemId]
            action=w and (w.stage=="SoupReady" and ("조개탕 담기 · "..w.portions.."인분") or "젓기 이어하기") or "조개탕 만들기"
        end
    end
    local w=p.workId and state.items[p.workId]
    this.Use.interactable=near==true and not p.taskId and not panelOpen
    this.Alternate.interactable=p.harvest=="Fish" or (near==true and key=="Grill" and not p.taskId)
    if p.harvest=="Fish" then alt="작살 찌르기" end
    this.Cancel.interactable=p.taskId~=nil or modal~=nil
    txt(this.UseText,action.."  [E]");txt(this.AlternateText,alt.."  [F]")
    local grill=state.stations.Grill.itemId and state.items[state.stations.Grill.itemId]
    local heat=""
    if grill then heat=string.format("   화구: 앞 %.0f / 뒤 %.0f · %d면 가열%s",grill.heat[1],grill.heat[2],grill.face,
        math.max(grill.heat[1],grill.heat[2])>=90 and "  타기 직전!" or " · 적정 65~80") end
    txt(this.Hint,(p.harvest and "개인 파밍 패널 · 취소하면 필드로 돌아갑니다" or (near and labels[key] or "WASD / 왼쪽 조이스틱 이동 · E 행동 · F 보조"))..(panelOpen and "" or heat).."\n"..(elapsed<fx.feedbackUntil and fx.feedback or notice))
    local farming=p.farming
    local open=w~=nil or farming~=nil or modal~=nil
    this.Panel:SetActive(open);setPanelMode(open)
    setVisible("CR_Alternate",farming~=nil and p.harvest=="Fish")
    this.CutLines:SetActive(w~=nil and w.stage=="Cut")
    for _,ingredient in ipairs({"Fish","Herb","Clam"}) do
        local visible=modal=="Menu" or (modal=="Materials" and ((flowTarget=="Prep" and ingredient~="Clam") or (flowTarget=="Soup" and ingredient=="Clam")))
        setVisible("CR_Mix"..ingredient,visible)
        if this["Mix"..ingredient] then this["Mix"..ingredient].interactable=modal=="Menu" end
    end
    for i=1,3 do setVisible("CR_CutLine"..i,w~=nil and w.stage=="Cut" and w.cut.line==i) end
    setVisible("CR_FlowPrimary",modal~=nil);setVisible("CR_FlowSecondary",modal~=nil)
    art("CR_FoodArt",nil)
    setVisible("CR_MenuFishArt",modal=="Menu" and m.registered and m.registered.HerbGrilledFish==true)
    setVisible("CR_MenuSoupArt",modal=="Menu" and m.registered and m.registered.ClamSoup==true)
    art("CR_OrderArt",order and (order.recipeId=="HerbGrilledFish" and 4 or 8))
    if w then art("CR_FoodArt",w.stage=="Cut" and 5 or 7,0,-35,w.stage=="Cut" and 420 or 210,210) end
    mark("CR_FarmFish",farming~=nil and p.harvest=="Fish",farming and farming.fishX,farming and farming.fishY)
    mark("CR_FarmSand",farming~=nil and p.harvest=="Clam" and farming.sand<1,.42,.5)
    if farming and p.harvest=="Clam" and graphics.CR_FarmSand then
        graphics.CR_FarmSand.sizeDelta=sg.Vector2.New(244*(1-farming.sand*.6),126)
    end
    mark("CR_FarmClam",farming~=nil and p.harvest=="Clam" and farming.sand>=.5,
        farming and (farming.clamX or .42),farming and (farming.clamY or .5))
    mark("CR_FarmBasket",farming~=nil and p.harvest=="Clam",.87,.22)
    mark("CR_StirRing",false) -- The spoon and rising steam frame the stirring area.
    mark("CR_PointerMark",open and farming~=nil and (pointerId~=nil or p.harvest=="Fish"),
        farming and p.harvest=="Fish" and farming.aimX or touchX,farming and p.harvest=="Fish" and farming.aimY or touchY,w and w.stage=="Soup" and 210 or 420)
    if farming then
        local node=state.stations[p.harvest]
        if p.harvest=="Fish" then
            txt(this.PanelText,"<b>작살 · 오늘 남은 생선 "..node.remaining.."마리</b>\n왼쪽 물속을 드래그해 + 조준 → 오른쪽 작살 [F]\n물고기가 멈출 때 노리세요 · "..(farming.result or "준비"))
            mark("CR_FarmFish",not farming.cooldownUntil or state.stageTime>=farming.cooldownUntil or farming.result=="적중! 생선 +1",farming.fishX,farming.fishY)
        else
            txt(this.PanelText,"<b>조개 · 오늘 남은 조개 "..node.remaining.."개</b>\n"..
                (farming.sand<1 and ("구멍의 모래를 좌우로 쓸기 · "..math.floor(farming.sand*100).."% 노출")
                or "드러난 조개를 누른 채 오른쪽 바구니로 옮겨 놓으세요").."\n가방 생선 "..p.bag.Fish.." · 조개 "..p.bag.Clam.." · 허브 "..p.bag.Herb)
        end
    elseif w then
        this.CutLines:SetActive(w.stage=="Cut")
        if w.stage=="Cut" then
            txt(this.PanelText,"<b>03 직접 손질 · "..w.cut.line.."/3</b>\n<color=#53964A>재료 ✓</color>   →   <color=#B96D29>손질</color>   →   가열   →   완성\n아래 선부터 왼쪽 → 오른쪽으로 따라 그리세요 · 벗어나면 감점")
        else txt(this.PanelText,string.format("<b>04 조개탕 젓기 · %.1f / 9초</b>\n중앙을 원으로 천천히 저으세요 (한 바퀴 약 2~6초)\n1초 적응 후 8초 평가 · 현재 적정 속도 %.1f초",w.elapsed,w.good)) end
    else pointerId=nil end
    if modal then
        local v=stationFood(flowTarget)
        this.FlowPrimary.interactable=true;this.FlowSecondary.interactable=true
        txt(this.FlowSecondaryText,"닫기")
        if modal=="Menu" then
            local recipe=combination();local reg=m.registered or {}
            local names=(reg.HerbGrilledFish and "허브 생선구이  " or "")..(reg.ClamSoup and "조개탕" or "")
            txt(this.PanelText,"<b>오늘의 메뉴 만들기</b>\n재료 버튼으로 수량 선택 · 조합 후 메뉴판 등록\n생선 1 + 허브 1 / 조개 3\n등록: "..(names~="" and names or "없음"))
            art("CR_FoodArt",recipe=="HerbGrilledFish" and 4 or (recipe=="ClamSoup" and 8 or 1),0,15,155,155)
            txt(this.MixFishText,"생선 "..mix.Fish);txt(this.MixHerbText,"허브 "..mix.Herb);txt(this.MixClamText,"조개 "..mix.Clam)
            txt(this.FlowPrimaryText,recipe and (reg[recipe] and "등록 완료" or "메뉴판에 등록") or "재료를 조합하세요")
            this.FlowPrimary.interactable=recipe~=nil and not reg[recipe]
            txt(this.FlowSecondaryText,names~="" and "등록 메뉴로 개점" or "닫기")
        elseif modal=="Materials" then
            local fish=flowTarget=="Prep";local recipe=fish and "HerbGrilledFish" or "ClamSoup"
            local available=fish and (b.Fish+m.reserved.Fish>=1 and b.Herb+m.reserved.Herb>=1) or (not fish and b.Clam+m.reserved.Clam>=3)
            local need=fish and ("생선 1 / 보유 "..(b.Fish+m.reserved.Fish).."    허브 1 / 보유 "..(b.Herb+m.reserved.Herb))
                or ("조개 3 / 보유 "..(b.Clam+m.reserved.Clam).." · 한 냄비 3인분")
            txt(this.PanelText,"<b>02 재료 선택 · "..recipes[recipe].."</b>\n재료 → 손질 → 가열 → 완성\n"..need.."\n조리 시작 시 공동 재료를 사용합니다")
            art("CR_FoodArt",fish and 4 or 8,0,15,155,155)
            txt(this.MixFishText,"생선 1");txt(this.MixHerbText,"허브 1");txt(this.MixClamText,"조개 3")
            txt(this.FlowPrimaryText,"조리 시작")
            this.FlowPrimary.interactable=available and m.registered and m.registered[recipe]==true and not food
        elseif modal=="Prepared" then
            txt(this.PanelText,"<b>03 손질 완료!</b>\n<color=#53964A>재료 ✓   손질 ✓</color>   →   <color=#B96D29>가열</color>   →   완성\n손질한 생선을 들고 옆 화구로 이동하세요")
            art("CR_FoodArt",5,0,-35,300,210);txt(this.FlowPrimaryText,"손질 생선 집기")
        elseif modal=="Grill" then
            art("CR_FoodArt",nil) -- Layered grate + fish + spatula are animated below.
            local a,z=v and v.heat[1] or 0,v and v.heat[2] or 0
            local ready=a>=65 and z>=65 and a<100 and z<100
            txt(this.PanelText,string.format("<b>04 뒤집어 굽기</b>\n<color=#53964A>재료 ✓   손질 ✓</color>   →   <color=#B96D29>가열</color>   →   완성\n앞면 %.0f%% / 뒷면 %.0f%% · %s\n생선을 클릭하거나 아래 버튼으로 뒤집으세요",a,z,ready and "지금 불에서 내리세요!" or "초록색 65~80%에서 뒤집고 꺼내세요"))
            txt(this.FlowPrimaryText,"불에서 내리기");this.FlowPrimary.interactable=ready
            txt(this.FlowSecondaryText,(a>=100 or z>=100) and "탄 생선 정리" or "생선 뒤집기")
        elseif modal=="Plating" then
            local fish=flowTarget=="Grill"
            txt(this.PanelText,"<b>05 맛있게 완성!</b>\n<color=#53964A>재료 ✓   손질 ✓   가열 ✓   완성 ✓</color>\n"..(fish and "양면 익힘 완료" or "조개탕 "..(v and v.portions or 0).."인분").." · 품질 "..math.floor(v and v.score or 0).."\n접시에 담아 손님에게 가져가세요")
            art("CR_FoodArt",fish and 4 or 8,0,-35,250,250);txt(this.FlowPrimaryText,fish and "접시에 담기" or "그릇에 담기")
            this.FlowPrimary.interactable=v~=nil and not food
        end
    end
    if this.Customer then this.Customer:SetActive(order~=nil) end
    if this.FishDisplay then this.FishDisplay:SetActive(state.stations.Fish.remaining>0) end
    if this.HerbDisplay then this.HerbDisplay:SetActive(state.stations.Herb.remaining>0) end
    if this.ClamDisplay then this.ClamDisplay:SetActive(state.stations.Clam.remaining>0) end
    local localPlayer=this.serviceApi.playerService.localPlayer
    if this.FoodVisual then
        this.FoodVisual:SetActive(food~=nil or state.stations.Depot.itemId~=nil)
        if food and localPlayer and localPlayer.character then
            local c=localPlayer.character;local a,f=c.position,c.forward
            this.FoodVisual:SetTransform(sg.Vector3.New(a.x+f.x*.7,a.y+1.35,a.z+f.z*.7),c.rotation)
        elseif state.stations.Depot.itemId then
            local a=state.stations.Depot
            this.FoodVisual:SetTransform(sg.Vector3.New(a.x,a.y+1.2,a.z),sg.Quaternion.New(0,0,0,1))
        end
    end
end
local function tint(name,r,g,b,a)
    local raw=arts[name];if raw then raw.color=sg.Color.New(r,g,b,a) end
end
local function pose(name,x,y,w,h,angle)
    local ref=graphics[name];if not ref then return end
    ref.anchoredPosition=sg.Vector2.New(x,y)
    ref.sizeDelta=sg.Vector2.New(w,h)
    ref.localEulerAngles=sg.Vector3.New(0,0,angle or 0)
end
local function animatePresentation(dt)
    local p=player()
    if not state or not p then return end
    local work=p.workId and state.items[p.workId]
    local mode=work and work.stage or modal or (p.farming and p.harvest) or ""
    if mode~=fx.mode then fx.mode=mode;fx.entered=elapsed;fx.heat={0,0} end
    local age=elapsed-fx.entered
    local cut=mode=="Cut";local soup=mode=="Soup";local grill=mode=="Grill"
    local plated=mode=="Plating";local hot=grill or soup or plated
    setVisible("CR_FxKnife",cut)
    setVisible("CR_FxSpoon",soup)
    setVisible("CR_FxEmbers",grill)
    setVisible("CR_FxGrill",grill)
    setVisible("CR_FxFish",grill)
    setVisible("CR_FxSpatula",grill)
    for i=1,2 do
        setVisible("CR_HeatTrack"..i,grill);setVisible("CR_HeatFill"..i,grill)
        local name="CR_FxSteam"..i;setVisible(name,hot)
        if hot then
            local t=((elapsed+i*.85)%2.3)/2.3
            pose(name,(i==1 and -50 or 54)+math.sin(elapsed*1.4+i)*9,-15+t*90,38+t*22,58+t*34,-8+math.sin(elapsed+i)*6)
            tint(name,1,.97,.9,math.sin(t*math.pi)*(plated and .45 or .64))
        end
    end
    if cut then
        local x,y=touchX,touchY
        if pointerId==nil then x=.12;y=(work.cut.line or 1)*.25 end
        local pulse=math.max(0,1-(elapsed-fx.cutAt)/.22)
        pose("CR_FxKnife",-210+x*420+27,-140+y*210+23-pulse*12,100,100,-12-pulse*13)
        tint("CR_FxKnife",1,1,1,pointerId~=nil and 1 or .76)
        setVisible("CR_PointerMark",false)
    elseif soup then
        local x,y=touchX,touchY
        if pointerId==nil then x=.5+math.cos(elapsed)*.27;y=.5+math.sin(elapsed)*.27 end
        pose("CR_FxSpoon",-105+x*210+26,-140+y*210+25,108,108,math.sin(elapsed*2)*9-12)
        tint("CR_FxSpoon",1,1,1,pointerId~=nil and 1 or .72)
        setVisible("CR_PointerMark",false)
        if pointerId~=nil and elapsed>=fx.nextBoil then sound("Boil",.55);fx.nextBoil=elapsed+1.7 end
    elseif grill then
        local v=stationFood("Grill")
        local flip=math.min(1,math.max(0,(elapsed-fx.flipAt)/.45))
        local squash=math.max(.14,math.abs(math.cos(flip*math.pi)))
        pose("CR_FxFish",0,-35+math.sin(flip*math.pi)*28,185,170*squash,math.sin(flip*math.pi)*-12)
        pose("CR_FxSpatula",142-math.sin(flip*math.pi)*60,-60+math.sin(flip*math.pi)*50,112,112,-20+math.sin(flip*math.pi)*25)
        tint("CR_FxEmbers",1,.9,.7,.68+math.sin(elapsed*7)*.1)
        if v and v.heat then
            local cooked=math.min(1,(v.heat[v.face or 1] or 0)/100)
            tint("CR_FxFish",1-cooked*.12,1-cooked*.29,1-cooked*.44,1)
            for i=1,2 do
                local value=v.heat[i] or 0
                fx.heat[i]=fx.heat[i]+(value-fx.heat[i])*math.min(1,dt*12)
                local width=math.max(2,math.min(1,fx.heat[i]/100)*240)
                pose("CR_HeatFill"..i,-120+width/2,0,width,10,0)
                if value>=90 then tint("CR_HeatFill"..i,1,.3,.2,1)
                elseif value>=65 and value<=80 then tint("CR_HeatFill"..i,.45,1,.45,1)
                else tint("CR_HeatFill"..i,1,.8,.5,1) end
            end
        end
    end
    local cutFlash=cut and elapsed-fx.cutAt<.4
    local shine=plated and age<2.1
    setVisible("CR_FxSpark",cutFlash or shine)
    if cutFlash then
        local t=(elapsed-fx.cutAt)/.4
        pose("CR_FxSpark",-210+touchX*420,-140+touchY*210,45+t*35,45+t*35,t*25)
        tint("CR_FxSpark",1,1,1,1-t)
    elseif plated then
        local ease=1-math.exp(-age*8)
        local bounce=1+.035*math.sin(age*11)*math.exp(-age*2)
        local size=(205+45*ease)*bounce
        pose("CR_FoodArt",0,-35,size,size,0)
        pose("CR_FxSpark",128+math.sin(age*2)*8,-12,68+age*12,68+age*12,age*15)
        tint("CR_FxSpark",1,1,1,math.max(0,1-age/2.1))
    end
    -- Carry the dish smoothly, instead of only at the 5 Hz snapshot UI rate.
    local held=p.slots[1] or p.slots["1"]
    local localPlayer=this.serviceApi.playerService.localPlayer
    if held and this.FoodVisual and localPlayer and localPlayer.character then
        local c=localPlayer.character;local at,f=c.position,c.forward
        this.FoodVisual:SetTransform(sg.Vector3.New(at.x+f.x*.7,at.y+1.35+math.sin(elapsed*2.2)*.012,at.z+f.z*.7),c.rotation)
    end
end
function this.OnStart()
    json=require("cjson");input=this.serviceApi.inputService
    input.OnButtonAction:AddListener(this.OnInput);input.OnActionPosition:AddListener(this.OnPointer)
    this.Use.onClick:AddListener(this.UseNearest);this.Alternate.onClick:AddListener(this.AlternateNearest);this.Cancel.onClick:AddListener(this.CancelWork)
    this.Panel:SetActive(false)
    local handlers={FlowPrimary=this.FlowConfirm,FlowSecondary=this.FlowOther,MixFish=this.SelectFish,MixHerb=this.SelectHerb,MixClam=this.SelectClam}
    for key,fn in pairs(handlers) do if this[key] and this[key].onClick then this[key].onClick:AddListener(fn) end end
    for _,name in ipairs({"CR_FarmFish","CR_FarmSand","CR_FarmClam","CR_FarmBasket","CR_PointerMark","CR_StirRing","CR_FoodArt","CR_OrderArt","CR_MenuFishArt","CR_MenuSoupArt","CR_CutLine1","CR_CutLine2","CR_CutLine3","CR_FlowPrimary","CR_FlowSecondary","CR_MixFish","CR_MixHerb","CR_MixClam"}) do
        graphics[name]=this.serviceApi.uiService:Find(name)
        if graphics[name] then graphics[name]:SetActive(false) end
    end
    graphics.CR_ModalShade=this.serviceApi.uiService:Find("CR_ModalShade")
    graphics.CR_Alternate=this.serviceApi.uiService:Find("CR_Alternate")
    if graphics.CR_ModalShade then graphics.CR_ModalShade:SetActive(false) end
    for _,name in ipairs(fxNames) do
        graphics[name]=this.serviceApi.uiService:Find(name)
        if graphics[name] then
            graphics[name]:SetActive(false)
            local found,raw=graphics[name]:GetComponentByType(typeof(sg.UI.RawImage))
            if found then arts[name]=raw end
        end
    end
    for _,name in ipairs({"Chop","Pickup","Complete","Boil"}) do
        local entity=this.serviceApi.world:Find("CR_Sfx"..name)
        local obj=entity and entity:CastByType(typeof(sg.WorldObject))
        if obj then local found,source=obj:GetComponentByType(typeof(sg.AudioSource));if found then sounds[name]=source end end
    end
    for _,name in ipairs({"CR_FoodArt","CR_OrderArt"}) do
        local ref=graphics[name]
        if ref then local found,raw=ref:GetComponentByType(typeof(sg.UI.RawImage));if found then arts[name]=raw end end
    end
    local camera=this.serviceApi.world:Find("PlayerCamera",typeof(sg.PlayerCameraController))
    if camera then
        camera:SetTopViewAngles(60,0);camera:SetTopViewDistanceRange(12,28);camera:SetTopViewDistance(20)
        camera:SetTopViewPanEnabled(false);camera:SetTopViewDeadZone(.2,.2)
        camera:SetTopViewUseBounds(false);camera:EnterTopView()
    end
end
function this.OnUpdate(dt)
    elapsed=elapsed+dt;poll=poll+dt
    if poll>=.2 then
        poll=0
        if this.Server then this.scriptObject:CallServer(this.Server,"Hello") end
        if state then
            for _,name in ipairs({"CR_ProfilePanel","CR_ReloadProfile","Btn_Action_Jump","Btn_Action_Dash","QuickSlotBarUI"}) do
                for _,ref in ipairs(this.serviceApi.uiService:FindAll(name)) do ref:SetActive(false) end
            end
        end
        render()
    end
    animatePresentation(dt)
end
function this.OnDestroy()
    setPanelMode(false)
    for _,source in pairs(sounds) do source:Stop() end
    if input then input.OnButtonAction:RemoveListener(this.OnInput);input.OnActionPosition:RemoveListener(this.OnPointer) end
    if this.Use then this.Use.onClick:RemoveListener(this.UseNearest) end
    if this.Alternate then this.Alternate.onClick:RemoveListener(this.AlternateNearest) end
    if this.Cancel then this.Cancel.onClick:RemoveListener(this.CancelWork) end
    for key,fn in pairs({FlowPrimary=this.FlowConfirm,FlowSecondary=this.FlowOther,MixFish=this.SelectFish,MixHerb=this.SelectHerb,MixClam=this.SelectClam}) do
        if this[key] and this[key].onClick then this[key].onClick:RemoveListener(fn) end
    end
end
