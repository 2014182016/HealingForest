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
this.SaveButton=__EX_VARIABLE__.component.button()
this.DiscardButton=__EX_VARIABLE__.component.button()
this.TableVisual=__EX_VARIABLE__.worldEntity()
this.DayLight=__EX_VARIABLE__.worldEntity()
this.NightLight=__EX_VARIABLE__.worldEntity()

-- UI keeps only selection, pointer and animation state. All game values come from snapshots.
this.Shade=__EX_VARIABLE__.component.image()
this.Camera=__EX_VARIABLE__.gameCamera()
this.OrderListText=__EX_VARIABLE__.component.text()
this.ActionNoticeText=__EX_VARIABLE__.component.text()
local modal,flowTarget,lastWorkId,resultId,discardReturn,harvestGateReason
local mix={Fish=0,Herb=0,Clam=0}
local state,json,input,camera,nameplatePolicy,ambientPrevious,ambientPeriod
local sequence,elapsed,poll,lastSample=0,0,0,0
local workCamera,campCamera,panelImage,dragVisual
local pointerId,pointerTask
local cutPoint,cutPreviewId,cutPreviewTask,plateDrag,actionReason,pendingFlow
local spoonPoint,spoonPreviewId,spoonTask,portionDrag,portionReturn
local noticeUntil=0
-- UI-only geometry. Server leaf IDs, quantities and acquisition commands are unchanged.
local herbStyle={{x=.33,y=.40,w=235,h=290,angle=42},{x=.51,y=.43,w=220,h=285,angle=-27},{x=.60,y=.20,w=220,h=285,angle=-76},{x=.135,y=.59,w=74,h=100,angle=12}}
local refNames={"CR_RefFishBackdrop","CR_RefClamBackdrop","CR_RefFish","CR_RefSpear","CR_RefClam","CR_RefBasket","CR_RefSand","CR_RefSandCover","CR_FishFooter","CR_ClamFooter"}
local clamDrag={dx=0,dy=0}
local function clamBasketHit(x,y) return ((x-.98)/.14)^2+((y-.15)/.18)^2<=1 end
local herbNames={"CR_HerbBackdrop","CR_HerbTitle","CR_HerbFooter","CR_HerbBasketLabel","CR_HerbHeld","CR_HerbHeldShadow","CR_HerbShadow1","CR_HerbShadow2","CR_HerbShadow3","CR_HerbStored1","CR_HerbStored2","CR_HerbStored3"}
local herbDrag={dx=0,dy=0}
local herbReturn,herbViewTask,herbStartRemaining
local function herbBasketHit(x,y)
    return ((x-.5)/.105)^2+((y-1.07)/.14)^2<=1
end
local function herbLeafHit(x,y,leaf,i)
    local v=herbStyle[i];if not v then return false end
    local a=v.angle*math.pi/180;local dx,dy=(x-v.x)*860,(y-v.y)*420
    local px,py=dx*math.cos(a)+dy*math.sin(a),-dx*math.sin(a)+dy*math.cos(a)
    return (px/(v.w*.36))^2+(py/(v.h*.43))^2<=1
end
local panelOpen,workPanel=false,false
local transitionUntil,pendingUntil=0,0
local savedCursor
local graphics,arts,worlds,sounds,soundAt={},{},{},{},{}
local hidden,joysticks={},{}
local touchX,touchY=.5,.5
local place={x=-5,z=-8,rotation=0,index=0}
local notice="내 캠핑 식당을 불러오는 중"
local fx={mode="",entered=0,flipAt=-10,cutAt=-10,heat={0,0},nextBoil=0,feedbackUntil=0}
local fxNames={"CR_FxKnife","CR_FxSpoon","CR_FxSpatula","CR_FxEmbers","CR_FxGrill","CR_FxFish","CR_FxSteam1","CR_FxSteam2","CR_FxSpark","CR_HeatTrack1","CR_HeatTrack2","CR_HeatFill1","CR_HeatFill2"}
local labels={Herb="허브밭",Fish="작살 낚시",Clam="해변 모래",Depot="재료 보관함",Prep="손질대",Grill="생선 화구",Soup="수프 솥",Table="손님 식탁",Board="메뉴판"}
local recipes={HerbGrilledFish="허브 생선구이",ClamSoup="조개 수프"}
local reasons={HARVEST_DAY_ONLY="채집은 낮에 할 수 있어요",WORK_BUSY="다른 작업이 진행 중이에요",OUT_OF_RANGE="대상 가까이 이동하세요",MATERIALS_MISSING="선택 수량보다 재료가 부족해요",BAG_FULL="가방이 찼어요",NODE_EMPTY="오늘 채집을 마쳤어요",HANDS_BUSY="손에 든 요리를 먼저 옮겨주세요",WORK_EXISTS="진행 중인 요리를 이어주세요",NO_MENU_INGREDIENTS="보관함에 메뉴 재료를 넣어주세요",NO_REGISTERED_MENU="오늘의 메뉴를 먼저 등록하세요",MENU_DISABLED="오늘 메뉴에 등록되지 않은 요리예요",MATCHING_PLATE_REQUIRED="주문과 같은 요리를 들고 오세요",WRONG_OR_UNREADY_FOOD="주문과 다른 요리예요. 음식은 그대로 보관했어요",ORDER_LINK_MISMATCH="이 요리와 연결된 주문의 테이블을 찾아주세요",PLATING_REQUIRED="생선과 허브를 접시에 옮겨주세요",PORTION_REMAINS="솥에 남은 수프를 모두 나눠주세요",BLOCKED_PLACEMENT="가구·바다·중앙 통행로에는 놓을 수 없어요",NOT_ENOUGH_COINS="테이블은 60 G가 필요해요",TABLE_LIMIT="테이블은 최대 3개예요",ORDERS_REMAIN="손님이 모두 퇴장한 뒤 마감하세요",CUSTOMERS_REMAIN="손님이 모두 퇴장한 뒤 마감하세요",SAVE_LOADING="저장 내용을 불러오는 중",SAVE_LOAD_FAILED="저장소 연결을 확인하세요. 기존 저장은 보호됩니다",STORE_NOT_READY="저장소 연결을 준비 중입니다",PROFILE_LOADING="계정 식당 정보를 불러오는 중",SAVE_BUSY="저장 중입니다",SPEAR_COOLDOWN="잠시 뒤 다시 찌를 수 있어요",STALE_WORK="작업 상태를 갱신했어요",OWNER_ONLY_SOLO_BUILD="싱글플레이 식당입니다"}
local function player() return state and state.participants[state.metadata.ownerId] end
local function heldFood(p)
    local id=p and (p.slots[1] or p.slots["1"])
    return id and state.items[id]
end
local function foodName(food)
    if not food then return "" end
    return food.stage=="Prepared" and "손질 생선" or recipes[food.recipeId] or "요리"
end
local function foodArtIndex(food)
    if not food then return nil end
    return food.stage=="Prepared" and 5 or (food.recipeId=="ClamSoup" and 8 or 4)
end
local function deliveryHint(food)
    if not food then return "" end
    if food.stage=="Prepared" then return "손질 생선 · 생선 화구로 옮기세요" end
    for _,oid in ipairs(food.orderIds or {}) do
        local order=state.orders[oid]
        if order and not order.rewarded and order.state=="Active" then return (order.tableId=="Table" and "1" or order.tableId:gsub("Table","")).."번 식탁에 서빙하세요" end
    end
    return "연결된 손님 입장 대기 · 보관함에 잠시 내려놓을 수 있어요"
end
reasons.NO_UNASSIGNED_ORDER="이 메뉴의 새 주문이 없어요. 진행 중인 요리를 먼저 서빙하세요"
reasons.BUSINESS_REQUIRED="메뉴를 등록하고 밤 영업을 시작하세요"
reasons.PREPARED_FISH_REQUIRED="손질대에서 손질한 생선을 먼저 가져오세요"
reasons.COUNTER_FULL="보관함 위의 음식을 먼저 가져가세요"
reasons.PLAYER_BUSY="현재 작업을 마치거나 나가기를 눌러주세요"
local function txt(ref,s)
    if ref and ref.text~=s then ref.text=s end
end
local function visible(name,on) if graphics[name] then graphics[name]:SetActive(on==true) end end
-- Shared panel-space mapping for pointer input and the cut guide.
local workArea={width=860,height=420,bottom=-220}
local cutArea={width=760,height=200,bottom=-110}
-- Panel-space art geometry from ZIP 10/11/12/16/17/18. Game state stays on the server.
local cookAssets={"CR_CookCutBG","CR_CookGrillBG","CR_CookPlateBG","CR_CookWashBG","CR_CookStirBG","CR_CookPortionBG","CR_CookKnife","CR_CookFish","CR_CookSpatula","CR_CookBrush","CR_CookLadle","CR_CookFill"}
local cookStyle={cutX={-130,0,130},cutTop=35,cutBottom=-155,
    wash={{x=-385,y=-25},{x=-320,y=-75},{x=-50,y=-35},{x=55,y=-100},{x=290,y=-20},{x=370,y=-70}},
    fish={x=-310,y=-105},herb={x=450,y=30},plate={x=205,y=-110},
    bowls={-105,150,430},bowlY=-137,ladleX=-440,ladleY=-5}
local cookInput={}
-- Spatula positions use the same panel pixels for rendering and gesture hit testing.
local grillDrag={}
local spatulaStyle={w=420,h=238,x=360,y=-170,headU=.22,headV=.72,handleU=.86,handleV=.20,
    insertX=210,insertY=-45,insertH=55,minInsertTravel=40,lift=100,liftX=230}
local function spatulaHome() return spatulaStyle.x+(spatulaStyle.headU-.5)*spatulaStyle.w,spatulaStyle.y+(spatulaStyle.headV-.5)*spatulaStyle.h end
local function spatulaHit(point)
    local hx,hy=spatulaHome();local dx,dy=point.x-hx,point.y-hy
    if (dx/72)^2+(dy/64)^2<=1 then return true end
    local ex=(spatulaStyle.handleU-spatulaStyle.headU)*spatulaStyle.w
    local ey=(spatulaStyle.handleV-spatulaStyle.headV)*spatulaStyle.h
    local t=math.max(0,math.min(1,(dx*ex+dy*ey)/(ex*ex+ey*ey)))
    return (dx-t*ex)^2+(dy-t*ey)^2<=24^2
end
local function cutCoordinates(point,line)
    return .1+(cookStyle.cutTop-point.y)/(cookStyle.cutTop-cookStyle.cutBottom)*.8,
        line*.25+(point.x-cookStyle.cutX[line])/(cookStyle.cutTop-cookStyle.cutBottom)*.8
end
-- Capture-space anchors measured from the existing Spoon/Bowl captures.
-- The ladle's round head, not the transparent image center, is the pointer hotspot.
local spoonStyle={w=330,h=296,angle=0,headX=.25,headY=.75,handleX=.87,handleY=.15}
local portionStyle={x=.18,y=.7,bowlY=.3,bowls={.4,.62,.84},bowlWidth=220,bowlHeight=230,bowlAnchorY=.69}
local function workPoint(x,y) return -workArea.width/2+x*workArea.width,workArea.bottom+y*workArea.height end
local function spoonOffset(u,v)
    local a=spoonStyle.angle*math.pi/180
    local x,y=(u-spoonStyle.headX)*spoonStyle.w,(v-spoonStyle.headY)*spoonStyle.h
    return x*math.cos(a)-y*math.sin(a),x*math.sin(a)+y*math.cos(a)
end
local function ladleHit(point)
    local hx,hy=cookStyle.ladleX,cookStyle.ladleY
    local dx,dy=point.x-hx,point.y-hy
    if dx*dx+dy*dy<=42^2 then return true end
    local ex,ey=spoonOffset(spoonStyle.handleX,spoonStyle.handleY)
    local t=math.max(0,math.min(1,(dx*ex+dy*ey)/(ex*ex+ey*ey)))
    return (dx-t*ex)^2+(dy-t*ey)^2<=22^2
end
local function portionBowl(point)
    for i,bx in ipairs(portionStyle.bowls) do
        local x,y=cookStyle.bowls[i],cookStyle.bowlY
        if ((point.x-x)/88)^2+((point.y-y)/64)^2<=1 then return i end
    end
end
local function clearSpoon()
    spoonPoint=nil;spoonPreviewId=nil;spoonTask=nil;portionDrag=nil;portionReturn=nil;cookInput={}
end

local function mark(name,on,x,y,width)
    local ref=graphics[name];if not ref then return end
    ref:SetActive(on==true)
    if on and x and y then width=width or 860;ref.anchoredPosition=sg.Vector2.New(-width/2+x*width,-220+y*420) end
end
local function art(name,index,x,y,width,height)
    local ref=graphics[name];if not ref then return end
    ref:SetActive(index~=nil);if not index then return end
    if x then ref.anchoredPosition=sg.Vector2.New(x,y) end
    if width then ref.sizeDelta=sg.Vector2.New(width,height) end
    local raw=arts[name];if raw then local i=index-1;raw.uvRect=sg.Rect.New((i%4)/4,i<4 and .5 or 0,.25,.5) end
end
local function setPanelMode(open,working)
    if panelOpen~=open and this.serviceApi.characterUIService then this.serviceApi.characterUIService.showLocalCharacterUI=not open end
    if workPanel~=working then
        workPanel=working;transitionUntil=elapsed+.4;pointerId=nil;dragVisual=nil;herbReturn=nil;herbDrag={dx=0,dy=0}
    end
    -- Interaction opens only the UI. Never change the camera controller, priority,
    -- target, rotation or position here (including resume, finish and close).
    for _,n in ipairs({"CR_Use","CR_Save","CR_Hud","CR_Hint"}) do visible(n,not open) end
    if panelOpen==open then return end
    panelOpen=open;clearSpoon();pointerId=nil;pointerTask=nil;cutPoint=nil;cutPreviewId=nil;cutPreviewTask=nil;transitionUntil=elapsed+.4
    visible("CR_ModalShade",open)
    if input and input.gate then
        if open then input.gate:BlockAction("CR_PersonalPanel","D-padMove") else input.gate:ClearAllActionsByTag("CR_PersonalPanel") end
    end
    if input and input.cursor then
        if open then savedCursor={lock=input.cursor.LockState,visible=input.cursor.isVisible};input.cursor:Set(sg.CursorLockMode.None,true)
        elseif savedCursor then input.cursor:Set(savedCursor.lock,savedCursor.visible);savedCursor=nil end
    end
    for _,ref in ipairs(joysticks) do ref:SetActive(not open) end
end
local function nearest()
    local p=this.serviceApi.playerService.localPlayer
    if not state or not p or not p.character then return nil,math.huge end
    local at=p.character.position;local best,dist=nil,math.huge
    for key,s in pairs(state.stations) do local v=math.sqrt((at.x-s.x)^2+(at.z-s.z)^2);if v<dist then best,dist=key,v end end
    return best,dist
end
local function send(action,target,extra)
    if not state or not this.Server then return end
    local gesture=action=="Pointer" or action=="FarmPointer"
    if not gesture and action~="Cancel" and elapsed<pendingUntil then return end
    if not gesture then pendingUntil=elapsed+.25 end
    sequence=sequence+1;local c=extra or {};c.action=action;c.target=target;c.sessionId=state.sessionId;c.epoch=state.epoch;c.commandId=sequence
    this.scriptObject:CallServer(this.Server,"Command",json.encode(c))
    return sequence
end
local function stationFood(key) local st=state and state.stations[key];return st and st.itemId and state.items[st.itemId] end
local function combination()
    if mix.Fish==1 and mix.Herb==1 and mix.Clam==0 then return "HerbGrilledFish" end
    if mix.Fish==0 and mix.Herb==0 and mix.Clam==3 then return "ClamSoup" end
end
local function select(key)
    if modal=="Inventory" then local p=player();mix[key]=(mix[key]+1)%(math.max(p.bag[key],state.metadata.bin[key])+1)
    elseif modal=="Placement" then
        if key=="Fish" then place.index=(place.index+1)%(#state.metadata.tableIds+1)
        elseif key=="Herb" then place.rotation=(place.rotation+90)%360
        else place.x=-5;place.z=-8 end
    else mix[key]=(mix[key]+1)%(key=="Clam" and 4 or 2) end
end
function this.SelectFish() select("Fish") end
function this.SelectHerb() select("Herb") end
function this.SelectClam() select("Clam") end
function this.UseNearest()
    if panelOpen or elapsed<transitionUntil then return end
    local key,dist=nearest();if not key or dist>3.8 then return end
    local p=player();if not p or p.taskId then return end
    flowTarget=key;actionReason=nil;noticeUntil=0
    if key=="Herb" or key=="Fish" or key=="Clam" then
        -- Open immediately. A denied harvest must still explain why in the UI.
        modal="HarvestGate";harvestGateReason=nil
        send("Use",key);return
    end
    if key=="Board" then
        if state.metadata.period=="Closed" then modal="Summary";return end
        if state.metadata.period~="Business" then modal="Menu";mix={Fish=0,Herb=0,Clam=0};return end
    elseif key=="Depot" then modal=(heldFood(p) or stationFood("Depot")) and "Counter" or "Inventory";mix={Fish=0,Herb=0,Clam=0};return
    elseif key=="Prep" or key=="Soup" then
        if state.metadata.period=="Business" then
            local w=stationFood(key)
            if not w then modal="Materials";return end
            if w.stage=="Prepared" then modal="Prepared";return end
            if w.stage=="SoupReady" then modal="Ready";return end
        end
    elseif key=="Grill" and state.metadata.period=="Business" then
        local w=stationFood(key)
        if w and w.stage=="Grill" then modal="Grill";return end
        if w and w.stage=="Plating" and w.placed.fish and w.placed.herb then modal="Ready";return end
        local held=p.slots[1] and state.items[p.slots[1]]
        if not w and held and held.stage=="Prepared" then modal="Grill" end
    end
    send("Use",key)
end
local function transfer(direction)
    -- One server command per material; all quantities are independently validated atomically.
    for _,key in ipairs({"Fish","Herb","Clam"}) do if mix[key]>0 then pendingUntil=0;send("Transfer","Depot",{item=key,quantity=mix[key],direction=direction}) end end
    mix={Fish=0,Herb=0,Clam=0}
end
function this.FlowConfirm()
    if not state or elapsed<transitionUntil then return end
    local p=player();local w=p.workId and state.items[p.workId] or stationFood(flowTarget)
    if p.taskId and w and (w.stage=="Wash" or w.stage=="Portion") then send("FinishStage",flowTarget,{workId=w.id,taskId=p.taskId});return end
    if modal=="Menu" then if combination() then send("RegisterMenu","Board",{ingredients=mix}) end
    elseif modal=="Inventory" then transfer("Deposit")
    elseif modal=="Materials" then send("StartCooking",flowTarget)
    elseif modal=="Prepared" then pendingFlow=send("Use","Prep")
    elseif modal=="Counter" then pendingFlow=send("Use","Depot")
    elseif modal=="Grill" and w then send("FinishCooking","Grill",{workId=w.id})
    elseif modal=="Ready" and w then pendingFlow=send("Plate",flowTarget,{workId=w.id})
    elseif modal=="Summary" then send("Use","Board");modal=nil
    elseif modal=="Placement" then send("PlaceTable",nil,{tableId=state.metadata.tableIds[place.index],x=place.x,z=place.z,rotation=place.rotation})
    elseif modal=="Discard" and w then send("Discard",flowTarget,{workId=w.id});modal=nil
    elseif modal=="Result" or modal=="HarvestResult" or modal=="HarvestGate" then modal=nil end
end
function this.FlowOther()
    if not state or elapsed<transitionUntil then return end
    if modal=="Menu" then send("Use","Board");modal=nil
    elseif modal=="HarvestGate" then harvestGateReason=nil;send("Use",flowTarget)
    elseif modal=="Inventory" then transfer("Withdraw")
    elseif modal=="Counter" then modal="Inventory";mix={Fish=0,Herb=0,Clam=0}
    elseif modal=="Grill" then return -- Flipping requires the spatula gesture.
    elseif modal=="Summary" then modal="Placement";place.index=0
    elseif modal=="Placement" then modal="Summary"
    elseif modal=="Discard" then modal=discardReturn;discardReturn=nil
    else this.CancelWork() end
end
function this.AlternateNearest()
    local p=player();if p and p.harvest=="Fish" then send("Spear",nil,{taskId=p.taskId}) end
end
function this.CancelWork()
    if elapsed<transitionUntil then return end
    clearSpoon();grillDrag={};pointerId=nil;cutPoint=nil;cutPreviewId=nil;cutPreviewTask=nil;plateDrag=nil;pendingFlow=nil;lastWorkId=nil;modal=nil;flowTarget=nil;send("Cancel")
end
function this.SaveGame() local p=player();if p and not p.taskId then send("Save") end end
function this.DiscardWork()
    local p=player();local w=p and p.workId and state.items[p.workId] or stationFood(flowTarget)
    if w then grillDrag={};discardReturn=modal;modal="Discard" end
end
function this.OnInput(action,edge)
    if edge~=sg.ButtonState.Press then return end
    if action=="Interaction" then this.UseNearest() elseif action=="Custom Interaction" then this.AlternateNearest() end
end
local function spatulaPointer(p,w,kind,point,pid)
    if p.taskId or p.slots[1] or w.stage~="Grill" or not w.heating then return end
    if grillDrag.workId and (grillDrag.workId~=w.id or grillDrag.face~=w.face) then grillDrag={} end
    if kind=="Press" then
        if grillDrag.id or grillDrag.pending or elapsed<fx.flipAt+.45 or elapsed<pendingUntil or not spatulaHit(point) then return end
        local hx,hy=spatulaHome()
        grillDrag={id=pid,workId=w.id,face=w.face,dx=hx-point.x,dy=hy-point.y,x=hx,y=hy,startX=hx,startY=hy,samples=0}
        return
    end
    if grillDrag.id~=pid then return end
    local g=grillDrag;g.x=point.x+g.dx;g.y=point.y+g.dy
    if kind=="Drag" then
        g.samples=g.samples+1
        local travel=(g.x-g.startX)^2+(g.y-g.startY)^2
        if not g.inserted and travel>=spatulaStyle.minInsertTravel^2 and math.abs(g.x)<=spatulaStyle.insertX and math.abs(g.y-spatulaStyle.insertY)<=spatulaStyle.insertH then
            g.inserted=true;g.insertY=g.y
        end
    end
    if kind=="Release" then
        -- Release is required: one held gesture can never flip multiple times.
        local valid=g.inserted and g.samples>=2 and g.y-g.insertY>=spatulaStyle.lift and math.abs(g.x)<=spatulaStyle.liftX and g.y<235
        g.id=nil;g.returnAt=elapsed
        if valid then g.pending=send("Alternate","Grill",{workId=g.workId,expectedFace=g.face}) end
    end
end
local gestureSamples=0
function this.OnPointer(action,edge,position,pid)
    if action~="Touch" or elapsed<transitionUntil or not this.Panel or not this.Panel.rectTransform then return end
    local kind=edge==sg.ButtonState.Press and "Press" or (edge==sg.ButtonState.Release and "Release" or (edge==sg.ButtonState.Drag and "Drag" or nil))
    if not kind then return end
    local p=player();local w=p and p.workId and state.items[p.workId]
    local point=this.Panel.rectTransform:ScreenToLocalPoint(position)
    local area=w and w.stage=="Cut" and cutArea or workArea
    local width=w and w.stage=="Soup" and 420 or area.width
    local x,y=(point.x+width/2)/width,(point.y-area.bottom)/area.height
    if modal=="Placement" then
        if (kind=="Press" or kind=="Drag") and x>=0 and x<=1 and y>=0 and y<=1 then place.x=math.floor((-10+x*15)*2+.5)/2;place.z=math.floor((-9+y*14)*2+.5)/2 end
        return
    end
    if modal=="Grill" and p then
        local grilled=stationFood("Grill")
        if grilled then spatulaPointer(p,grilled,kind,point,pid) end
        return
    end
    if modal=="Discard" or not p or not p.taskId or (not w and not p.farming) then return end
    if w and (w.stage=="Portion" or w.stage=="Soup" or w.stage=="Wash") then
        local token=tostring(p.taskId)..":"..w.stage
        if spoonTask~=token then clearSpoon();spoonTask=token;pointerId=nil;pointerTask=p.taskId end
        if w.stage=="Portion" then
            -- Use the displayed head/handle for pickup and the displayed bowl openings for drop.
            -- Server Pointer still owns the liquid amount and the one-time release.
            if kind=="Press" then
                if portionDrag or portionReturn or w.liquid<=.001 or not ladleHit(point) then return end
                portionDrag=pid;pointerId=pid;pointerTask=p.taskId
                spoonPoint={x=point.x,y=point.y};gestureSamples=0
                send("Pointer",nil,{workId=w.id,taskId=p.taskId,x=.18,y=.7,edge="Press"})
            elseif portionDrag~=pid then return
            else spoonPoint={x=point.x,y=point.y} end
            if kind=="Drag" then gestureSamples=gestureSamples+1 end
            if kind=="Release" then
                local bowl=portionBowl(point)
                send("Pointer",nil,{workId=w.id,taskId=p.taskId,x=bowl and portionStyle.bowls[bowl] or 0,y=bowl and .3 or 0,edge="Release"})
                this.scriptObject:Log(string.format("[CR_PORTION_INPUT] samples=%d bowl=%s",gestureSamples,tostring(bowl)))
                portionReturn={x=point.x,y=point.y,at=elapsed};portionDrag=nil;pointerId=nil
            end
            return
        end
        if kind=="Press" then
            local size=this.Panel.sizeDelta
            if spoonPreviewId==nil and math.abs(point.x)<=size.x/2 and math.abs(point.y)<=size.y/2 then spoonPreviewId=pid end
        end
        if spoonPreviewId==pid then spoonPoint={x=point.x,y=point.y};if kind=="Release" then spoonPreviewId=nil end end
    end
    if w and (w.stage=="Cut" or w.stage=="Wash" or w.stage=="Soup" or w.stage=="Plating") then
        local token=tostring(p.taskId)..":"..w.stage
        if cookInput.token~=token then cookInput={token=token};pointerId=nil;cutPoint=nil end
        if kind=="Press" then
            if cookInput.id~=nil or math.abs(point.x)>640 or math.abs(point.y)>360 then return end
            cookInput.id=pid;cookInput.samples=0;pointerId=pid;pointerTask=p.taskId
            if w.stage=="Cut" then cookInput.line=math.min(3,w.cut.line);cutPreviewTask=p.taskId
            elseif w.stage=="Wash" then
                local best=math.huge
                for i,v in ipairs(cookStyle.wash) do local d=(point.x-v.x)^2+(point.y-v.y)^2;if d<best then best=d;cookInput.patch=i end end
                if best>100^2 then cookInput.patch=nil end
            elseif w.stage=="Plating" then
                local h,f=cookStyle.herb,cookStyle.fish
                if not w.placed.herb and ((point.x-h.x)/70)^2+((point.y-h.y)/60)^2<=1 then cookInput.item="herb";cookInput.dx=h.x-point.x;cookInput.dy=h.y-point.y
                elseif not w.placed.fish and ((point.x-f.x)/195)^2+((point.y-f.y)/80)^2<=1 then cookInput.item="fish";cookInput.dx=f.x-point.x;cookInput.dy=f.y-point.y end
            end
        elseif cookInput.id~=pid then return end
        cookInput.point={x=point.x,y=point.y}
        if w.stage=="Cut" then cutPoint=cookInput.point end
        if w.stage=="Wash" or w.stage=="Soup" then spoonPoint=cookInput.point end
        local sx,sy
        if w.stage=="Cut" then sx,sy=cutCoordinates(point,cookInput.line)
        elseif w.stage=="Soup" then sx,sy=.5+point.x/1000,.5+(point.y+5)/610
        elseif w.stage=="Wash" and cookInput.patch then
            local v=cookStyle.wash[cookInput.patch];local target=state.config.dirt[cookInput.patch]
            sx,sy=target.x+(point.x-v.x)/700,target.y+(point.y-v.y)/450
        elseif w.stage=="Plating" and cookInput.item then
            sx,sy=cookInput.item=="fish" and .2 or .78,cookInput.item=="fish" and .55 or .78
            if kind=="Release" then
                local px,py=point.x+cookInput.dx,point.y+cookInput.dy
                if ((px-cookStyle.plate.x)/165)^2+((py-cookStyle.plate.y)/85)^2<=1 then sx,sy=.65,.4 else sx,sy=0,0 end
            end
        end
        local submit=kind~="Drag" or elapsed-lastSample>=.04
        if sx and sy and submit then
            lastSample=elapsed;sx=math.max(-1.9,math.min(1.9,sx));sy=math.max(-1.9,math.min(1.9,sy))
            local function sample(edgeName) send("Pointer",nil,{workId=w.id,taskId=p.taskId,x=sx,y=sy,edge=edgeName}) end
            if kind=="Release" and w.stage~="Plating" then sample("Drag") end
            sample(kind)
        end
        if kind=="Drag" then cookInput.samples=cookInput.samples+1 end
        if kind=="Release" then
            this.scriptObject:Log(string.format("[CR_COOK_ART_INPUT] stage=%s samples=%d",w.stage,cookInput.samples or 0))
            cookInput.id=nil;pointerId=nil;cookInput.item=nil;cookInput.patch=nil
        end
        return
    end
    if pointerTask~=p.taskId then pointerId=nil;pointerTask=p.taskId;herbReturn=nil;herbDrag={dx=0,dy=0} end
    if kind=="Press" then if pointerId~=nil or x<0 or x>1 or y<0 or y>1 then return end;pointerId=pid;dragVisual=nil;gestureSamples=0
        if p.farming and p.harvest=="Herb" then
            if herbReturn or state.stations.Herb.remaining<=0 then pointerId=nil;return end
            herbDrag={dx=0,dy=0}
            -- Resolve the visible rotated blade, then convert the grab to the server's leaf center.
            -- The same offset is retained for all following pointer samples: no jump on pickup.
            for i=#state.config.leaves,1,-1 do
                local leaf=state.config.leaves[i]
                if not p.farming.leaves[i] and herbLeafHit(x,y,leaf,i) then
                    herbDrag.hit=i;herbDrag.dx,herbDrag.dy=herbStyle[i].x-x,herbStyle[i].y-y
                    if leaf.mature then herbDrag.index=i;dragVisual="Leaf"..i end
                    break
                end
            end
            if not herbDrag.hit then pointerId=nil;return end
        elseif p.farming and p.harvest=="Clam" and p.farming.sand>=1 then
            if ((x-.42)/.19)^2+((y-.5)/.25)^2>1 then pointerId=nil;return end
            dragVisual="Clam";clamDrag={dx=.42-x,dy=.5-y}
        elseif w and w.stage=="Plating" then
            plateDrag=nil
            -- Match the visible artwork, then keep the grab offset throughout the drag.
            if not w.placed.herb and ((x-.78)/.085)^2+((y-.78)/.19)^2<=1 then dragVisual="herb";plateDrag={dx=.78-x,dy=.78-y}
            elseif not w.placed.fish and ((x-.2)/.23)^2+((y-.55)/.30)^2<=1 then dragVisual="fish";plateDrag={dx=.2-x,dy=.55-y} end
            if not plateDrag then pointerId=nil;return end
        end
    elseif pointerId~=pid then return end
    if p.farming and p.harvest=="Herb" then x=x+herbDrag.dx;y=y+herbDrag.dy
    elseif p.farming and p.harvest=="Clam" and dragVisual=="Clam" then x=x+clamDrag.dx;y=y+clamDrag.dy
    elseif w and w.stage=="Plating" and plateDrag then x=x+plateDrag.dx;y=y+plateDrag.dy
    elseif p.farming and p.harvest=="Fish" then x=math.max(0,math.min(.75,x));y=math.max(0,math.min(1,y)) end
    x=math.max(-.1,math.min(1.1,x));y=math.max(-.1,math.min(1.1,y));touchX,touchY=x,y
    if kind=="Drag" and elapsed-lastSample<.04 then return end;lastSample=elapsed
    if kind=="Drag" then gestureSamples=gestureSamples+1 end
    local a=p.farming and "FarmPointer" or "Pointer"
    local function sample(k)
        if k=="Release" then this.scriptObject:Log(string.format("[CR_GESTURE] task=%s samples=%d end=%.3f,%.3f",p.taskId,gestureSamples,x,y)) end
        local sx,sy=x,y
        -- Project the artwork's basket opening into the existing authoritative basket zone.
        -- Only an actual release inside that opening can request a deposit.
        if p.farming and p.harvest=="Herb" then
            if k=="Press" and herbDrag.hit then local leaf=state.config.leaves[herbDrag.hit];sx,sy=leaf.x,leaf.y
            elseif k=="Release" then if herbBasketHit(x,y) then sx,sy=.87,.22 else sx,sy=.5,.5 end end
        elseif p.farming and p.harvest=="Clam" and dragVisual=="Clam" then
            if k=="Press" then sx,sy=.42,.5
            elseif k=="Release" then if clamBasketHit(x,y) then sx,sy=.87,.22 else sx,sy=.42,.5 end end
        end
        if w and w.stage=="Plating" and plateDrag then
            if k=="Press" then sx,sy=dragVisual=="fish" and .2 or .78,dragVisual=="fish" and .55 or .78
            elseif k=="Release" then
                if ((x-.65)/.27)^2+((y-.4)/.42)^2<=1 then sx,sy=.65,.4 else sx,sy=0,0 end
            end
        end
        send(a,nil,{workId=w and w.id,taskId=p.taskId,x=sx,y=sy,edge=k})
    end
    if kind=="Release" then sample("Drag") end;sample(kind)
    if kind=="Release" then
        if p.farming and p.harvest=="Herb" and herbDrag.index then
            herbReturn={index=herbDrag.index,x=x,y=y,at=elapsed,remaining=state.stations.Herb.remaining,inside=herbBasketHit(x,y)}
        end
        pointerId=nil;dragVisual=nil;herbDrag={dx=0,dy=0};plateDrag=nil
    end
end
local function sound(name,volume)
    local source=sounds[name];if not source or not source.clip or elapsed-(soundAt[name] or -10)<.12 then return end
    soundAt[name]=elapsed;source:PlayOneShot(source.clip,volume or 1)
end
local function celebrate(text) fx.feedback=text;fx.feedbackUntil=elapsed+2.2 end
__CLIENT_CALL__(this,sg.Type.string,sg.Type.string)
function this.Snapshot(payload,resultPayload)
    local ok,s=pcall(json.decode,payload)
    if ok and s.sessionId and (not state or s.sessionId~=state.sessionId or s.revision>=state.revision) then
        local previous=state;state=s;local p=player()
        if previous then
            local oldGrill=previous.stations.Grill.itemId and previous.items[previous.stations.Grill.itemId]
            local newGrill=s.stations.Grill.itemId and s.items[s.stations.Grill.itemId]
            if oldGrill and newGrill and oldGrill.id==newGrill.id and oldGrill.face~=newGrill.face then fx.flipAt=elapsed end
            if p and p.workId then
                local old,new=previous.items[p.workId],s.items[p.workId]
                if old and new and old.cut and new.cut and old.cut.line~=new.cut.line then fx.cutAt=elapsed;sound("Chop",.7) end
            end
        end
        local audit=s.metadata.lastHarvest
        if audit and (not previous or not previous.metadata.lastHarvest or audit.id~=previous.metadata.lastHarvest.id) then this.scriptObject:Log("[CR_PLAY_AUDIT] harvest="..audit.ingredient.." quantity="..audit.quantity) end
        local sale=s.metadata.lastSale
        if sale and (not previous or not previous.metadata.lastSale or sale.orderId~=previous.metadata.lastSale.orderId) then this.scriptObject:Log("[CR_PLAY_AUDIT] sale="..sale.orderId.." revenue="..sale.revenue) end
        if previous then
            local harvest=s.metadata.lastHarvest
            if harvest and (not previous.metadata.lastHarvest or harvest.id~=previous.metadata.lastHarvest.id) and p and not p.farming then modal="HarvestResult";sound("Complete") end
            local sale=s.metadata.lastSale
            if sale and (not previous.metadata.lastSale or sale.orderId~=previous.metadata.lastSale.orderId) then resultId=sale.orderId;modal="Result";sound("Complete") end
            if s.metadata.period=="Closed" and previous.metadata.period~="Closed" then modal="Summary" end
        end
        if p and p.farming and modal=="HarvestGate" then modal=nil;harvestGateReason=nil end
        if p and p.workId then
            lastWorkId=p.workId;flowTarget=state.items[p.workId].location;if modal~="Discard" then modal=nil end
        elseif lastWorkId then
            local w=state.items[lastWorkId]
            if w and w.stage=="Prepared" then modal="Prepared"
            elseif w and (w.stage=="SoupReady" or (w.stage=="Plating" and w.placed.fish and w.placed.herb)) then modal="Ready";sound("Complete") end
            lastWorkId=nil
        end
        if modal=="Grill" and not stationFood("Grill") then modal=nil end
    end
    local good,r=pcall(json.decode,resultPayload)
    if good and modal=="HarvestGate" and not r.ok and type(r.reason)=="string" then harvestGateReason=r.reason end
    if good and grillDrag.pending and r.commandId==grillDrag.pending then grillDrag={} end
    if good and pendingFlow and r.commandId==pendingFlow then
        if r.ok then modal=nil end
        pendingFlow=nil
    end
    if good and r.reason then
        notice=reasons[r.reason] or r.reason
        if not r.ok and r.commandId then actionReason=notice;noticeUntil=elapsed+6 end
    elseif good and r.ok then notice="완료";actionReason=nil end
end
local function placementValid()
    if place.x< -10 or place.x>5 or place.z< -9 or place.z>5 or math.abs(place.x)<1.7 then return false end
    local selected=state.metadata.tableIds[place.index]
    for key,s in pairs(state.stations) do if key~=selected and (s.x-place.x)^2+(s.z-place.z)^2<3.2^2 then return false end end
    for _,b in ipairs(state.config.placementBlockers or {}) do if (b.x-place.x)^2+(b.z-place.z)^2<b.radius^2 then return false end end
    return true
end
local function moveWorld(ref,x,y,z,degrees)
    if ref then local a=(degrees or 0)*math.pi/360;ref:SetTransform(sg.Vector3.New(x,y,z),sg.Quaternion.New(0,math.sin(a),0,math.cos(a))) end
end
local function project(name,x,y,z)
    local ref=graphics[name];if not ref or not this.Camera then return end
    local at=this.Camera:WorldToScreenPoint(sg.Vector3.New(x,y,z))
    if at.z<=0 then ref:SetActive(false);return end
    local localPoint=this.Panel.rectTransform:ScreenToLocalPoint(sg.Vector2.New(at.x,at.y))
    ref.anchoredPosition=localPoint
end
local function render()
    if not state then txt(this.Hud,"HEALINGFOREST\n"..notice);return end
    local m,p=state.metadata,player();if not p then return end
    local cfg=state.config or {};local key,dist=nearest();local near=key and dist<=3.8
    local b=m.bin;local food=heldFood(p)
    local w=p.workId and state.items[p.workId];local f=p.farming
    local orders={}
    for _,oid in ipairs(m.orderIds) do local o=state.orders[oid];if o.customerState~="Exited" then orders[#orders+1]=(o.tableId=="Queue" and "입장 대기" or o.tableId).." · "..recipes[o.recipeId].." · "..(({Waiting="대기 중",Cooking="조리 중",Ready="서빙 가능",Served="식사·결제",Cancelled="주문 취소"})[o.kitchenStatus] or "주문 중") end end
    local phase=({Day="낮 · 채집",Prepare="낮 · 메뉴 준비",Business="밤 · 영업",Closed="하루 정산"})[m.period]
    local save=({Saved="저장 완료",Restored="복원 완료",New="새 게임",Saving="저장 중",Unsaved="저장 대기",Unknown="저장 확인 필요",Error="저장 연결 오류"})[state.persistence and state.persistence.status] or "연결 중"
    txt(this.Hud,string.format("<b>숲과 바다 캠핑 식당</b>   %d일 · %s   %d G\n가방  생선 %d · 조개 %d · 허브 %d   |   보관함 %d / %d / %d\n%s · %s",m.day,phase,m.coins,p.bag.Fish,p.bag.Clam,p.bag.Herb,b.Fish,b.Clam,b.Herb,food and (foodName(food).." 운반 중") or "빈손",save))
    local action=near and (labels[key] or "손님 식탁") or "가까이 이동"
    if near and key=="Board" then action=m.period=="Business" and "영업 마감" or (m.period=="Closed" and "정산 · 개선" or "오늘의 메뉴")
    elseif near and key:match("^Table") then action="이 테이블에 서빙"
    elseif near and key=="Depot" and food then action="음식 잠시 내려놓기"
    elseif near and key=="Depot" and stationFood("Depot") then action="보관한 음식 집기" end
    txt(this.UseText,action);this.Use.interactable=near==true and not panelOpen and not p.taskId
    this.Alternate.interactable=f~=nil and p.harvest=="Fish";txt(this.AlternateText,"작살 찌르기")
    this.Cancel.interactable=panelOpen;this.SaveButton.interactable=not p.taskId and not (state.persistence and state.persistence.status=="Saving")
    txt(this.Hint,(panelOpen and notice or (near and ("선택 대상: "..(labels[key] or key)) or "왼쪽 조이스틱 / WASD 이동 · 오른쪽 버튼 / E 상호작용")).."\n"..(panelOpen and "나가기: 진행 보관 · 폐기: 요리 삭제" or "낮 채집 → 보관함 → 메뉴판 → 밤 조리·서빙"))
    local open=w~=nil or f~=nil or modal~=nil
    local working=f~=nil or w~=nil or modal=="Grill" or modal=="Ready" or modal=="Prepared" or modal=="Materials" or (modal=="HarvestGate")
    this.Panel:SetActive(open);setPanelMode(open,working);visible("CR_Cancel",open)
    if this.Shade then this.Shade.color=sg.Color.New(.14,.22,.22,modal=="Placement" and .28 or .34) end
    if panelImage then panelImage.color=sg.Color.New(.96,.93,.82,1) end
    visible("CR_OrderList",m.period=="Business" and not open);txt(this.OrderListText,"<b>오늘의 주문</b>\n"..table.concat(orders,"\n"))
    visible("CR_TargetBadge",near==true and not open)
    if near and not open then local st=state.stations[key];project("CR_TargetBadge",st.x,st.y+2.3,st.z) end
    for i,k in ipairs({"Fish","Herb","Clam"}) do if graphics["CR_Mix"..k] then graphics["CR_Mix"..k].anchoredPosition=sg.Vector2.New((i-2)*220,modal=="Placement" and -166 or -110);graphics["CR_Mix"..k].sizeDelta=sg.Vector2.New(200,modal=="Placement" and 40 or 70) end end
    visible("CR_Alternate",f~=nil and p.harvest=="Fish")
    visible("CR_Discard",open and (w~=nil or stationFood(flowTarget)~=nil) and modal~="Discard")
    this.CutLines:SetActive(w~=nil and w.stage=="Cut")
    for i=1,3 do visible("CR_CutLine"..i,w~=nil and w.stage=="Cut" and w.cut.line==i) end
    for _,n in ipairs({"CR_FarmFish","CR_Shadow2","CR_Shadow3","CR_FarmSand","CR_FarmClam","CR_FarmBasket","CR_PointerMark","CR_StirRing","CR_Ladle","CR_PlateZone","CR_PlateFish","CR_PlateHerb","CR_PreviewGood","CR_PreviewBad","CR_PathZone"}) do visible(n,false) end
    for i=1,6 do visible("CR_Dirt"..i,false);if i<=4 then visible("CR_Leaf"..i,false) end;if i<=3 then visible("CR_Bowl"..i,false) end end
    art("CR_FoodArt",nil);art("CR_OrderArt",nil);visible("CR_MenuFishArt",false);visible("CR_MenuSoupArt",false)
    for _,k in ipairs({"Fish","Herb","Clam"}) do visible("CR_Mix"..k,modal=="Menu" or modal=="Inventory" or modal=="Placement");this["Mix"..k].interactable=true end
    local stageButton=w and (w.stage=="Wash" or w.stage=="Portion")
    visible("CR_FlowPrimary",modal~=nil or stageButton);visible("CR_FlowSecondary",modal~=nil)
    this.FlowPrimary.interactable=true;this.FlowSecondary.interactable=true;txt(this.FlowSecondaryText,"닫기")
    if f then
        local rem=state.stations[p.harvest].remaining
        if p.harvest=="Fish" then
            for i,v in ipairs(f.fishes or {}) do mark(i==1 and "CR_FarmFish" or "CR_Shadow"..i,true,v.x,v.y) end
            mark("CR_PointerMark",true,pointerId~=nil and touchX or f.aimX,pointerId~=nil and touchY or f.aimY)
            if f.revealUntil and state.stageTime<f.revealUntil then art("CR_FoodArt",1,210,-30,140,140) end
            txt(this.PanelText,"<b>작살 낚시</b> · 남은 생선 "..rem.."\n그림자를 따라 조준하고 찌르세요 · 작살 도착 때 판정\n"..(f.result or "드래그로 조준"))
        elseif p.harvest=="Clam" then
            mark("CR_FarmSand",f.sand<1,.42,.5);if graphics.CR_FarmSand then graphics.CR_FarmSand.sizeDelta=sg.Vector2.New(460*(1-f.sand*.6),210) end
            mark("CR_FarmClam",f.sand>=.5,f.clamX or .42,f.clamY or .5);mark("CR_FarmBasket",true,.87,.22)
            txt(this.PanelText,"<b>해변 조개 채집</b> · 남은 조개 "..rem.."\n"..(f.sand<1 and ("모래 흔적을 좌우로 문질러요 · "..math.floor(f.sand*100).."%") or "드러난 조개를 바구니로 드래그하세요").."\n발견만으로는 가방에 들어가지 않아요")
        else
            for i,v in ipairs(cfg.leaves or {}) do mark("CR_Leaf"..i,not f.leaves[i],f.dragging and f.leaf==i and f.leafX or v.x,f.dragging and f.leaf==i and f.leafY or v.y) end
            mark("CR_FarmBasket",true,.87,.22)
            txt(this.PanelText,"<b>허브 잎 고르기</b> · 남은 허브 "..rem.."\n성숙한 잎을 바구니로 옮기세요\n"..(f.result or "어린잎은 그대로 자라게 두세요"))
        end
    elseif w then
        if w.stage=="Cut" then
            art("CR_FoodArt",5,0,-10,860,420)
            local progress=math.max(0,math.min(99,math.floor(((w.cut.frontier or .1)-.1)/.8*100)))
            local guidance=w.cut.down and ("손질 중 · "..progress.."% · 오른쪽 끝까지 이어주세요") or "왼쪽 시작 표시를 누른 채 오른쪽 끝까지 그리세요"
            txt(this.PanelText,"<b>생선 손질</b> · "..string.format("%.0f",w.cut.line).." / 3\n"..guidance.."\n선을 따라 그릴수록 정확도가 높아져요")
        elseif w.stage=="Wash" then
            art("CR_FoodArt",3,0,-10,760,420)
            for i,v in ipairs(cfg.dirt or {}) do mark("CR_Dirt"..i,(w.dirt[i] or 0)<1,v.x,v.y) end
            local sum=0;for _,v in ipairs(w.dirt) do sum=sum+math.min(1,v) end
            txt(this.PanelText,string.format("<b>조개 세척</b>\n갈색 오염 부위를 문질러 제거하세요 · %.0f%%\n충분히 씻은 뒤 다음 단계로 이동하세요",sum/#w.dirt*100));txt(this.FlowPrimaryText,"세척 마치기")
        elseif w.stage=="Soup" then art("CR_FoodArt",7,0,-10,420,420);txt(this.PanelText,string.format("<b>수프 끓이기 · 원으로 젓기</b>\n%.1f / %d초 · 적정 속도 %.1f초\n한 바퀴 약 2~6초 · 터치·직선 왕복은 인정되지 않아요",w.elapsed,cfg.stirSeconds or 10,w.good))
        elseif w.stage=="Portion" then
            mark("CR_Ladle",true,pointerId and touchX or .18,pointerId and touchY or .7)
            for i=1,3 do mark("CR_Bowl"..i,true,.4+(i-1)*.22,.3) end
            txt(this.PanelText,string.format("<b>세 그릇에 나눠 담기</b> · 남은 양 %.2f\n국자의 둥근 부분을 잡아 그릇 안에 놓으세요 · 한 번에 0.25\n1번 %.2f / 1   2번 %.2f / 1   3번 %.2f / 1",w.liquid,w.amounts[1],w.amounts[2],w.amounts[3]));txt(this.FlowPrimaryText,"수프 3인분 완성");this.FlowPrimary.interactable=w.liquid<.001
        elseif w.stage=="Plating" then
            mark("CR_PlateZone",true,.65,.4);mark("CR_PlateFish",not w.placed.fish,w.dragItem=="fish" and touchX or .2,w.dragItem=="fish" and touchY or .55);mark("CR_PlateHerb",not w.placed.herb,w.dragItem=="herb" and touchX or .78,w.dragItem=="herb" and touchY or .78)
            txt(this.PanelText,"<b>접시에 담기</b>\n생선과 허브를 각각 접시 영역으로 옮기세요\n배치 단계는 완료 조건이며 품질에 가산하지 않아요")
        end
    end
    if modal then
        local v=stationFood(flowTarget)
        if modal=="HarvestGate" then
            local node=state.stations[flowTarget];local remaining=node and node.remaining or 0
            local reason=harvestGateReason or (remaining<=0 and "NODE_EMPTY" or nil)
            local info=reason and (reasons[reason] or reason) or "채집을 준비하고 있어요"
            if reason=="NODE_EMPTY" then info="오늘 채집할 재료를 모두 모았어요.\n식당 영업과 정산을 마치고 다음 날 다시 찾아오세요." end
            txt(this.PanelText,string.format("<b>%s</b> · 남은 수량 %d\n%s\n가방 %d개 · 식당 보관함 %d개",labels[flowTarget] or "채집",remaining,info,p.bag[flowTarget] or 0,b[flowTarget] or 0))
            txt(this.FlowPrimaryText,"확인");txt(this.FlowSecondaryText,"다시 시도")
            visible("CR_FlowSecondary",reason~=nil and reason~="NODE_EMPTY")
        elseif modal=="Menu" then
            local r=combination();local reg=m.registered
            txt(this.PanelText,string.format("<b>오늘의 메뉴 준비</b>\n생선 1 + 허브 1 → 구이 %d개 가능 · 조개 3 → 수프 %d인분 가능\n재료 버튼으로 조합 후 등록하세요\n등록: %s %s",math.min(b.Fish,b.Herb),math.floor(b.Clam/3)*3,reg.HerbGrilledFish and "생선구이" or "",reg.ClamSoup and "수프" or ""))
            txt(this.MixFishText,"생선 "..mix.Fish);txt(this.MixHerbText,"허브 "..mix.Herb);txt(this.MixClamText,"조개 "..mix.Clam)
            txt(this.FlowPrimaryText,"메뉴 등록");this.FlowPrimary.interactable=r~=nil and not reg[r];txt(this.FlowSecondaryText,"밤 영업 시작");this.FlowSecondary.interactable=reg.HerbGrilledFish==true or reg.ClamSoup==true
        elseif modal=="Inventory" then
            txt(this.PanelText,string.format("<b>가방 ↔ 식당 보관함</b>\n가방: 생선 %d · 허브 %d · 조개 %d\n보관함: 생선 %d · 허브 %d · 조개 %d\n버튼으로 이동할 수량을 선택하세요",p.bag.Fish,p.bag.Herb,p.bag.Clam,b.Fish,b.Herb,b.Clam))
            txt(this.MixFishText,"생선 "..mix.Fish);txt(this.MixHerbText,"허브 "..mix.Herb);txt(this.MixClamText,"조개 "..mix.Clam);txt(this.FlowPrimaryText,"선택 수량 입고");txt(this.FlowSecondaryText,"선택 수량 꺼내기")
        elseif modal=="Materials" then
            local fish=flowTarget=="Prep";local recipe=fish and "HerbGrilledFish" or "ClamSoup"
            local stock={};for k in pairs(cfg.items) do stock[k]=b[k]+(m.reserved[k] or 0) end
            local missing=fish and (math.max(0,1-stock.Fish)+math.max(0,1-stock.Herb)) or math.max(0,3-stock.Clam)
            local hasOrder=false;for _,oid in ipairs(m.orderIds) do local o=state.orders[oid];if o.recipeId==recipe and not o.workId and o.state~="Served" and o.state~="Cancelled" then hasOrder=true end end
            local blocked=food and "HANDS_BUSY" or (not m.registered[recipe] and "MENU_DISABLED") or (not hasOrder and "NO_UNASSIGNED_ORDER") or (missing>0 and "MATERIALS_MISSING")
            local guidance=blocked and reasons[blocked] or "조리 시작 시 재료를 한 번만 사용합니다"
            if food then guidance="손에 든 "..foodName(food).."를 서빙하거나 보관함에 내려놓으세요" end
            txt(this.PanelText,"<b>"..recipes[recipe].." · 조리 준비</b>\n"..(fish and ("생선 1 / 보유 "..stock.Fish.." · 허브 1 / 보유 "..stock.Herb) or ("조개 3 / 보유 "..stock.Clam.." → 수프 3인분")).."\n"..guidance)
            art("CR_FoodArt",fish and 4 or 8,0,-35,210,210);txt(this.FlowPrimaryText,blocked and "시작 조건 확인" or "조리 시작");this.FlowPrimary.interactable=not blocked
        elseif modal=="Counter" then
            local waiting=stationFood("Depot");local dish=food or waiting
            txt(this.PanelText,"<b>음식 임시 보관</b>\n"..(dish and foodName(dish) or "빈 보관대").."\n"..(food and (waiting and "보관대가 차 있어요. 손에 든 요리를 먼저 서빙하세요" or "음식을 잠시 내려놓고 다른 요리를 시작할 수 있어요") or (waiting and waiting.stage=="Prepared" and "손질 생선을 집어 생선 화구로 옮기세요" or "맡겨 둔 음식을 다시 집어 서빙하세요")))
            art("CR_FoodArt",foodArtIndex(dish),0,-35,220,220)
            txt(this.FlowPrimaryText,food and "음식 내려놓기" or "보관한 음식 집기");this.FlowPrimary.interactable=dish~=nil and not (food and waiting)
            txt(this.FlowSecondaryText,"재료 보관함 열기")
        elseif modal=="Prepared" then txt(this.PanelText,"<b>손질 완료</b>\n손질한 생선을 집어 옆 화구로 옮기세요\n손질 점수 "..math.floor(v and v.prepScore or 0));art("CR_FoodArt",5,0,-35,300,210);txt(this.FlowPrimaryText,"손질 생선 집기")
        elseif modal=="Grill" then
            txt(this.PanelText,string.format("<b>양면 굽기</b>\n앞 %.0f / 뒤 %.0f · 현재 %d면 가열\n65~80에서 뒤집기 · 일찍 또는 늦게 꺼내도 요리는 완성됩니다",v and v.heat[1] or 0,v and v.heat[2] or 0,v and v.face or 1));txt(this.FlowPrimaryText,"불에서 내리기");visible("CR_FlowSecondary",false)
        elseif modal=="Ready" then txt(this.PanelText,"<b>서빙 준비 완료</b>\n"..(flowTarget=="Soup" and ("남은 수프 "..(v and v.portions or 0).."인분 · 한 번에 1인분 운반") or "허브 생선구이").."\n품질 "..math.floor(v and v.score or 0)..(food and ("\n손에 든 "..foodName(food).."를 먼저 보관함에 내려놓거나 서빙하세요") or ""));art("CR_FoodArt",flowTarget=="Soup" and 8 or 4,0,-35,220,220);txt(this.FlowPrimaryText,"완성 요리 집기");this.FlowPrimary.interactable=not food and v~=nil
        elseif modal=="Result" then
            local r=m.lastSale;local scores=r.scores or {}
            txt(this.PanelText,string.format("<b>%s · 손님 평가</b>\n%s\n최종 품질 %d + 취향 %d → 만족도 %d\n판매가 %d + 팁 %d = %d G · 친밀도 +%d",recipes[r.recipeId],r.recipeId=="HerbGrilledFish" and string.format("손질 %.0f · 굽기 %.0f",scores.cut or 0,scores.grill or 0) or string.format("세척 %.0f · 젓기 %.0f · 분배 %.0f",scores.wash or 0,scores.stir or 0,scores.portion or 0),r.quality,r.bonus,r.satisfaction,r.price,r.tip,r.revenue,r.affinity));txt(this.FlowPrimaryText,"확인")
        elseif modal=="HarvestResult" then
            local h=m.lastHarvest;txt(this.PanelText,"<b>채집 완료</b>\n"..((cfg.items or {})[h.ingredient] or h.ingredient).." +"..h.quantity.."\n가방에 보관했어요");art("CR_FoodArt",h.ingredient=="Fish" and 1 or (h.ingredient=="Clam" and 3 or 2),0,-35,210,210);txt(this.FlowPrimaryText,"확인")
        elseif modal=="Summary" then
            local s=m.summary or m.stats
            txt(this.PanelText,string.format("<b>%d일 영업 정산</b>\n판매액 %d G · 팁 %d G · 친밀도 +%d\n사용 재료: 생선 %d · 조개 %d · 허브 %d\n완성 %d인분 · 판매 %d인분 · 보유 %d G",m.day,s.sales,s.tips,s.affinity,s.used.Fish,s.used.Clam,s.used.Herb,s.completed,s.sold,m.coins));txt(this.FlowPrimaryText,"다음 날 시작");txt(this.FlowSecondaryText,"식당 개선 · 배치")
        elseif modal=="Placement" then
            local valid=placementValid();mark("CR_PathZone",true,10/15,.5);mark(valid and "CR_PreviewGood" or "CR_PreviewBad",true,(place.x+10)/15,(place.z+9)/14)
            txt(this.PanelText,string.format("<b>테이블 배치</b> · 지도 영역을 드래그하세요\n%s · x %.1f / z %.1f · %d°\n중앙 통행로·가구 주변은 비워주세요",place.index==0 and "새 테이블 60 G" or (m.tableIds[place.index].." 이동 · 무료"),place.x,place.z,place.rotation));txt(this.MixFishText,"대상 선택");txt(this.MixHerbText,"90° 회전");txt(this.MixClamText,"위치 초기화");txt(this.FlowPrimaryText,"배치 확정");txt(this.FlowSecondaryText,"배치 취소");this.FlowPrimary.interactable=valid
        elseif modal=="Discard" then txt(this.PanelText,"<b>진행 중 요리를 폐기할까요?</b>\n사용한 재료는 반환되지 않아요\n재료가 부족하면 연결된 미서빙 주문을 취소해요");txt(this.FlowPrimaryText,"요리 폐기 확정");txt(this.FlowSecondaryText,"취소") end
    end
    local status=actionReason and elapsed<noticeUntil and actionReason or (not open and food and deliveryHint(food))
    visible("CR_ActionNotice",type(status)=="string" and status~="")
    txt(this.ActionNoticeText,status or "")
    if pendingFlow then this.FlowPrimary.interactable=false end
    if this.Customer then this.Customer:SetActive(false) end
    if this.FishDisplay then this.FishDisplay:SetActive(false) end
    if this.HerbDisplay then this.HerbDisplay:SetActive(state.stations.Herb.remaining>0) end
    if this.ClamDisplay then this.ClamDisplay:SetActive(state.stations.Clam.remaining>0) end
    local guests={}
    for _,oid in ipairs(m.orderIds) do local o=state.orders[oid];if o.customerState~="Queued" and o.customerState~="Exited" then guests[#guests+1]=o end end
    for i=1,3 do
        local ref=worlds["CR_Guest"..i];local o=guests[i]
        art("CR_OrderBadge"..i,o and not open and not o.rewarded and (o.recipeId=="HerbGrilledFish" and 4 or 8) or nil)
        if ref then ref:SetActive(o~=nil);if o then local st=state.stations[o.tableId];local t=1;if o.customerState=="Entering" then t=0 elseif o.customerState=="Walking" then t=math.min(1,o.customerTime/(cfg.walkSeconds or 2)) elseif o.customerState=="Leaving" then t=1-math.min(1,o.customerTime/(cfg.exitSeconds or 2)) end;moveWorld(ref,3+(st.x-3)*t,0,-10+(st.z-1.8+10)*t,0);project("CR_OrderBadge"..i,3+(st.x-3)*t,2.7,-10+(st.z-1.8+10)*t) end end
    end
    for i=1,3 do local key2=i==1 and "Table" or "Table"..i;local ref=i==1 and worlds.Table or worlds["CR_Table"..i];local at=m.layout[key2];if ref then ref:SetActive(at~=nil);if at then moveWorld(ref,at.x,0,at.z,at.rotation) end end end
    if worlds.CR_TablePreview then worlds.CR_TablePreview:SetActive(modal=="Placement");if modal=="Placement" then moveWorld(worlds.CR_TablePreview,place.x,.12,place.z,place.rotation) end end
    if ambientPeriod~=m.period and this.serviceApi.environmentService then
        ambientPeriod=m.period;local settings=this.serviceApi.environmentService.renderSetting
        if settings then settings.ambientLight=m.period=="Business" and sg.Color.New(.34,.42,.56,1) or sg.Color.New(.72,.8,.73,1) end
    end
    if worlds.DayLight then worlds.DayLight:SetActive(m.period~="Business") end
    if worlds.NightLight then worlds.NightLight:SetActive(m.period=="Business") end
    local localPlayer=this.serviceApi.playerService.localPlayer
    if this.FoodVisual then this.FoodVisual:SetActive(food~=nil);if food and localPlayer and localPlayer.character then local c=localPlayer.character;local at,fwd=c.position,c.forward;this.FoodVisual:SetTransform(sg.Vector3.New(at.x+fwd.x*.7,at.y+1.35,at.z+fwd.z*.7),c.rotation) end end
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
-- Keep the unused close-up props hidden; gameplay is presented in the UI.
local workNames={"OpenPot","Ladle","Pan","Bench","Sand","Water","Basket","Fish","Knife","Board","Pot","Spoon","Plate","Clam1","Clam2","Clam3","Clam4","Clam5","Clam6","Leaf1","Leaf2","Leaf3","Leaf4","Shadow1","Shadow2","Shadow3","Bowl1","Bowl2","Bowl3","Spear"}

local function animatePresentation(dt)
    local p=player()
    if not state or not p then return end
    local work=p.workId and state.items[p.workId]
    local mode=work and work.stage or modal or (p.farming and p.harvest) or ""
    if mode~=fx.mode then fx.mode=mode;fx.entered=elapsed;fx.heat={0,0} end
    -- Pointer preview is local presentation; awards still come from the server.
    if pointerId~=nil then
        if dragVisual and dragVisual:match("^Leaf") then mark("CR_"..dragVisual,true,touchX,touchY)
        elseif dragVisual=="Clam" then mark("CR_FarmClam",true,touchX,touchY)
        elseif dragVisual=="fish" then mark("CR_PlateFish",true,touchX,touchY)
        elseif dragVisual=="herb" then mark("CR_PlateHerb",true,touchX,touchY) end
    end
    local age=elapsed-fx.entered
    local cut=mode=="Cut";local soup=mode=="Soup";local grill=mode=="Grill"
    local plated=mode=="Ready";local hot=grill or soup or plated
    visible("CR_FxKnife",cut)
    visible("CR_FxSpoon",soup)
    visible("CR_FxEmbers",grill)
    visible("CR_FxGrill",grill)
    visible("CR_FxFish",grill)
    visible("CR_FxSpatula",grill)
    for i=1,2 do
        visible("CR_HeatTrack"..i,grill);visible("CR_HeatFill"..i,grill)
        local name="CR_FxSteam"..i;visible(name,hot)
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
        pose("CR_FxKnife",-430+x*860+27,-220+y*420+23-pulse*12,100,100,-12-pulse*13)
        tint("CR_FxKnife",1,1,1,pointerId~=nil and 1 or .76)
        visible("CR_PointerMark",false)
    elseif soup then
        local x,y=touchX,touchY
        if pointerId==nil then x=.5+math.cos(elapsed)*.27;y=.5+math.sin(elapsed)*.27 end
        pose("CR_FxSpoon",-210+x*420+26,-220+y*420+25,108,108,math.sin(elapsed*2)*9-12)
        tint("CR_FxSpoon",1,1,1,pointerId~=nil and 1 or .72)
        visible("CR_PointerMark",false)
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
    visible("CR_FxSpark",cutFlash or shine)
    if cutFlash then
        local t=(elapsed-fx.cutAt)/.4
        pose("CR_FxSpark",-430+touchX*860,-220+touchY*420,45+t*35,45+t*35,t*25)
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

-- Close-up presentation uses bounded one-shot model captures, never the game camera.
-- Normalized gameplay coordinates are unchanged; only display layers are enlarged.
local captureCamera,captureParent,captureLight
local captures,captureProps,originalArt={},{},{}
local captureIndex,capturePending,captureDead,captureReadyAt=1,false,false,0
local captionEntity,capturePreparedAt
local pendingCaptureHandle
local closeWasOpen=false
local panelOriginal
local captureJobs={
    {key="Wood",objects={{"Bench",0,0,0,1.7}},wide=true},
    {key="Sand",objects={{"Sand",0,0,0,1.5}},wide=true},
    {key="Water",objects={{"Water",0,0,0,1.5}},wide=true},
    {key="Board",objects={{"Bench",0,-.1,0,1.7},{"Board",0,0,0,5.5}},wide=true},
    {key="Fish",objects={{"Fish",0,0,0,4.8,0}}},
    {key="Clam",objects={{"Clam1",0,0,0,4}}},
    {key="Leaf",objects={{"Leaf1",0,0,0,6.5}}},
    {key="Basket",objects={{"Basket",0,0,0,2.8}}},
    {key="Pot",objects={{"OpenPot",0,-.4,0,1}}},
    {key="Pan",objects={{"Pan",0,0,0,2.5}}},
    {key="Plate",objects={{"Plate",0,0,0,3.6}}},
    {key="Bowl",objects={{"Bowl1",0,0,0,5}}},
    {key="Knife",objects={{"Knife",0,0,0,8,30}}},
    {key="Spoon",objects={{"Ladle",0,0,0,1.6,0}}},
    {key="Spear",objects={{"Spear",0,0,0,1.2,0}}},
    {key="Shadow",objects={{"Shadow1",0,0,0,3}}},
}
local function hideCaptureProps()
    for _,ref in pairs(captureProps) do ref:SetActive(false) end
    if captureLight then captureLight:SetActive(false) end
end
local function prepareCapture(job)
    hideCaptureProps()
    if captureLight then captureLight:SetActive(true) end
    for _,v in ipairs(job.objects) do
        local ref=captureProps[v[1]]
        if ref then
            local s=v[5] or 1
            ref:SetParent(captureParent,sg.Vector3.New(1000+v[2],v[3],1000+v[4]),sg.Vector3.New(0,v[6] or 0,0),sg.Vector3.New(s,s,s))
            ref:SetActive(true)
        end
    end
end
local function tickCaptures()
    if captureDead or not captureCamera or not captureParent or capturePending or captureIndex>#captureJobs or elapsed<captureReadyAt then return end
    local job=captureJobs[captureIndex]
    if not capturePreparedAt then prepareCapture(job);capturePreparedAt=elapsed;return end
    if elapsed-capturePreparedAt<.15 then return end
    capturePending=true;capturePreparedAt=nil
    -- CaptureAsync renders immediately; only GPU readback completes asynchronously.
    local ok,err=pcall(function()
        pendingCaptureHandle=captureCamera:CaptureAsync(job.wide and 1024 or 512,job.wide and 576 or 512,function(handle,status)
            if captureDead then return end
            pendingCaptureHandle=nil
            local texture=captureCamera:GetCapturedImage(handle)
            if texture then captures[job.key]={handle=handle,texture=texture}
            else captureCamera:ReleaseCapturedImage(handle);this.scriptObject:Log("[CR_CLOSEUP] capture failed: "..job.key.." "..tostring(status)) end
            hideCaptureProps();capturePending=false;captureIndex=captureIndex+1;captureReadyAt=elapsed+.06
            if captureIndex>#captureJobs then
                local count=0;for _ in pairs(captures) do count=count+1 end
                this.scriptObject:Log("[CR_CLOSEUP] cached="..count.."/"..#captureJobs.." main camera unchanged")
            end
        end)
    end)
    if not ok then
        hideCaptureProps();capturePending=false;captureIndex=captureIndex+1;captureReadyAt=elapsed+.1
        this.scriptObject:Log("[CR_CLOSEUP] "..job.key..": "..tostring(err))
    end
end
local function closeImage(name,key,x,y,w,h,rotation,r,g,b,a)
    local raw=arts[name];local cached=captures[key]
    if not raw or not cached then return false end
    raw.texture=cached.texture;raw.uvRect=sg.Rect.New(0,0,1,1)
    tint(name,r or 1,g or 1,b or 1,a or 1);visible(name,true)
    pose(name,x,y,w,h,rotation or 0);return true
end
local function drawSpoon(px,py)
    local ox,oy=spoonOffset(.5,.5)
    local raw=arts.CR_CloseTool;local source=originalArt.CR_CookLadle
    if raw and source then raw.texture=source.texture;raw.uvRect=sg.Rect.New(0,0,1,1);tint("CR_CloseTool",1,1,1,1);visible("CR_CloseTool",true);pose("CR_CloseTool",px+ox,py+oy,spoonStyle.w,spoonStyle.h,spoonStyle.angle) end
    visible("CR_PointerMark",true);pose("CR_PointerMark",px,py,12,12,0)
end
local function closeAt(name,key,x,y,w,h,rotation,r,g,b,a)
    return closeImage(name,key,-430+x*860,-220+y*420,w,h,rotation,r,g,b,a)
end
local function restoreCloseup()
    if not closeWasOpen then return end
    closeWasOpen=false
    for name,v in pairs(originalArt) do
        local raw=arts[name];if raw then raw.texture=v.texture;raw.uvRect=v.uv;raw.color=v.color end
        local ref=graphics[name];if ref then ref.sizeDelta=v.size;ref.localEulerAngles=v.rotation end
    end
    if panelImage and panelOriginal then panelImage.texture=panelOriginal.texture;panelImage.uvRect=panelOriginal.uv;panelImage.color=panelOriginal.color end
    if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(0,225);captionEntity.sizeDelta=sg.Vector2.New(890,135) end
    this.Panel.sizeDelta=sg.Vector2.New(1060,650)
    pose("CR_Cancel",466,292,110,48);pose("CR_Discard",-430,292,160,48)
    visible("CR_CloseTool",false)
    for _,n in ipairs(herbNames) do visible(n,false) end
    for _,n in ipairs(refNames) do visible(n,false) end
    pose("CR_Alternate",460,-285,200,66)
    pose("CR_FlowPrimary",-175,-280,300,62);pose("CR_FlowSecondary",175,-280,300,62)
    for _,n in ipairs(cookAssets) do visible(n,false) end
    herbReturn=nil;herbViewTask=nil;cookInput={}
end
local function herbSprite(name,x,y,w,h,angle,alpha,shadow)
    local raw=arts[name];local source=originalArt.CR_Leaf1
    if not raw or not source then return end
    raw.texture=source.texture;raw.uvRect=sg.Rect.New(0,0,1,1)
    tint(name,shadow and .07 or 1,shadow and .13 or 1,shadow and .06 or 1,alpha or 1)
    pose(name,-430+x*860,-220+y*420,w,h,angle);visible(name,true)
end
-- Reference image textures are imported assets; no runtime texture creation or camera movement.
local function refImage(name,source,x,y,w,h,angle,alpha)
    local raw=arts[name];local asset=originalArt[source]
    if not raw or not asset then return end
    raw.texture=asset.texture;raw.uvRect=sg.Rect.New(0,0,1,1)
    tint(name,1,1,1,alpha or 1);pose(name,x,y,w,h,angle or 0);visible(name,true)
end
local function refAt(name,source,x,y,w,h,angle,alpha)
    refImage(name,source,-430+x*860,-220+y*420,w,h,angle,alpha)
end
local function farmHeader(mode)
    pose("CR_Cancel",460,301,160,54)
    pose("CR_HerbTitle",-355,289,490,88)
    if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(-355,289);captionEntity.sizeDelta=sg.Vector2.New(465,76) end
    visible("CR_HerbTitle",true)
    visible("CR_HerbFooter",mode=="Herb" and modal~="HarvestGate")
    visible("CR_FishFooter",mode=="Fish" and modal~="HarvestGate")
    visible("CR_ClamFooter",mode=="Clam" and modal~="HarvestGate")
end
local function drawHerb(p,f)
    local rem=state.stations.Herb.remaining
    pose("CR_Cancel",460,301,160,54)
    if herbViewTask~=p.taskId then herbViewTask=p.taskId;herbStartRemaining=rem;herbReturn=nil end
    if panelImage and arts.CR_HerbBackdrop then
        panelImage.texture=originalArt.CR_HerbBackdrop.texture;panelImage.uvRect=sg.Rect.New(0,0,1,1);panelImage.color=sg.Color.New(1,1,1,1)
    end
    visible("CR_FarmBasket",false);visible("CR_HerbBackdrop",false)
    farmHeader("Herb")
    refImage("CR_RefBasket","CR_RefBasket",0,228,178,178)
    pose("CR_HerbBasketLabel",0,127,138,32);visible("CR_HerbBasketLabel",true)
    visible("CR_HerbHeld",false);visible("CR_HerbHeldShadow",false)
    local message=rem==0 and "오늘의 채집을 마쳤어요" or (f.result or "밝은 큰 잎을 골라주세요")
    txt(this.PanelText,"<b>허브 채집</b>  ·  남은 "..string.format("%.0f",rem).."개\n<size=20>"..message.."</size>")
    local held=pointerId~=nil and herbDrag.index or herbReturn and herbReturn.index
    for i,v in ipairs(state.config.leaves) do
        local style=herbStyle[i];local shown=not f.leaves[i] and (not v.mature or rem>0) and held~=i
        visible("CR_Leaf"..i,shown)
        if i<=3 then visible("CR_HerbShadow"..i,shown) end
        if shown then
            -- Tiny angular sway leaves the hit geometry stable and never moves the camera.
            local angle=style.angle+math.sin(elapsed*1.3+i)*1.3
            if i<=3 then herbSprite("CR_HerbShadow"..i,style.x+.006,style.y-.018,style.w,style.h,angle,.19,true) end
            herbSprite("CR_Leaf"..i,style.x,style.y,style.w,style.h,angle,1,false)
        end
    end
    local collected=math.min(3,math.max(0,(herbStartRemaining or rem)-rem))
    for i=1,3 do
        visible("CR_HerbStored"..i,i<=collected)
        if i<=collected then herbSprite("CR_HerbStored"..i,.46+(i-1)*.038,1.04+(i%2)*.02,57,74,50-i*32,1,false) end
    end
    if held then
        local style=herbStyle[held];local x,y=touchX,touchY;local scale,alpha=1.06,1
        if herbReturn then
            local ret=herbReturn;local age=elapsed-ret.at;x,y=ret.x,ret.y
            local accepted=rem<ret.remaining
            if accepted then
                local t=math.min(1,age/.25);x=x+(.5-x)*t;y=y+(1.07-y)*t;scale=1.06-t*.65;alpha=1-t
                if age>=.25 then herbReturn=nil end
            elseif not ret.inside or age>.35 then
                local t=math.min(1,(ret.inside and age-.35 or age)/.22);local ease=1-(1-t)^3
                local v=herbStyle[held];x=x+(v.x-x)*ease;y=y+(v.y-y)*ease;scale=1.06-t*.06
                if t>=1 then herbReturn=nil end
            end
        end
        herbSprite("CR_HerbHeldShadow",x+.009,y-.03,style.w*scale,style.h*scale,style.angle,.22*alpha,true)
        herbSprite("CR_HerbHeld",x,y,style.w*scale,style.h*scale,style.angle,alpha,false)
    end
end
local function updateCloseup(dt)
    local p=player();if not p then return end
    if modal~="Grill" then grillDrag={} end
    if not workPanel or modal=="Discard" then restoreCloseup();return end
    closeWasOpen=true
    local w=p.workId and state.items[p.workId] or ((modal=="Grill" or modal=="Ready" or modal=="Prepared") and stationFood(flowTarget))
    local f=p.farming;local mode=f and p.harvest or w and w.stage
    if modal=="HarvestGate" then mode=flowTarget;f={leaves={},sand=0,fishes={},aimX=.4,aimY=.5,result=harvestGateReason and reasons[harvestGateReason]} end
    if modal=="Materials" then mode=flowTarget=="Prep" and "FishMaterials" or "SoupMaterials" end
    if not mode then return end
    if w and (mode=="Portion" or mode=="Soup" or mode=="Wash") then
        local token=tostring(p.taskId)..":"..mode
        if spoonTask~=token then clearSpoon();spoonTask=token;pointerId=nil;pointerTask=p.taskId end
    end
    if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(0,267);captionEntity.sizeDelta=sg.Vector2.New(930,108) end
    this.Panel.sizeDelta=sg.Vector2.New(1280,720)
    pose("CR_Cancel",557,320,126,48);pose("CR_Discard",-535,320,170,48)
    visible("CR_CloseTool",false)
    local bg=captures[(mode=="Fish" and "Water") or ((mode=="Clam" or mode=="Herb") and "Sand") or (mode=="Cut" and "Board") or "Wood"]
    if panelImage and bg then panelImage.texture=bg.texture;panelImage.uvRect=sg.Rect.New(0,0,1,1);panelImage.color=(mode=="Fish" and sg.Color.New(.45,.73,.8,1)) or ((mode=="Herb" or mode=="Clam") and sg.Color.New(.84,.79,.65,1)) or sg.Color.New(.7,.65,.55,1) end
    for _,n in ipairs(herbNames) do visible(n,false) end
    for _,n in ipairs(refNames) do visible(n,false) end
    if mode=="Herb" then
        drawHerb(p,f)
    elseif mode=="Clam" then
        farmHeader(mode)
        if panelImage and originalArt.CR_RefClamBackdrop then panelImage.texture=originalArt.CR_RefClamBackdrop.texture;panelImage.color=sg.Color.New(1,1,1,1) end
        visible("CR_FarmBasket",false);visible("CR_FarmSand",false);visible("CR_FarmClam",false)
        refAt("CR_RefBasket","CR_RefBasket",.98,.14,242,242)
        pose("CR_HerbBasketLabel",411,-260,160,36);visible("CR_HerbBasketLabel",true)
        local moving=pointerId~=nil and dragVisual=="Clam"
        if f.sand>0 then refAt("CR_RefClam","CR_RefClam",moving and touchX or .42,moving and touchY or .5,365,274,0,math.min(1,f.sand*2)) end
        if f.sand<1 then
            refAt("CR_RefSandCover","CR_RefSand",.42,.48,460-f.sand*100,250-f.sand*60,0,1-f.sand*.7)
            -- The rake trace follows real pointer samples; only the server removes sand.
            if pointerId~=nil then
                mark("CR_PointerMark",true,touchX,touchY)
                pose("CR_PointerMark",-430+touchX*860,-220+touchY*420,46,46)
            else
                mark("CR_PointerMark",true,.42,.51)
                pose("CR_PointerMark",-69, -6,66+math.sin(elapsed*2)*5,66+math.sin(elapsed*2)*5)
            end
        else visible("CR_PointerMark",false) end
        if modal~="HarvestGate" then txt(this.PanelText,"<b>해변 조개 채집</b> · 남은 "..string.format("%.0f",state.stations.Clam.remaining).."개\n<size=20>"..(f.sand<1 and ("좌우로 모래 털기 · "..math.floor(f.sand*100).."%") or "드러난 조개를 바구니로 옮겨요").."</size>") end
    elseif mode=="Fish" then
        farmHeader(mode)
        if panelImage and originalArt.CR_RefFishBackdrop then panelImage.texture=originalArt.CR_RefFishBackdrop.texture;panelImage.color=sg.Color.New(1,1,1,1) end
        pose("CR_Alternate",498,-240,180,76)
        for i,v in ipairs(f.fishes or {}) do closeAt(i==1 and "CR_FarmFish" or "CR_Shadow"..i,"Shadow",v.x,v.y,170,100,math.sin(elapsed+i)*9,.25,.35,.38,.87) end
        local x,y=pointerId~=nil and touchX or f.aimX,pointerId~=nil and touchY or f.aimY
        if f.strikeAt then x,y=f.strikeX or x,f.strikeY or y end
        local thrust=f.strikeAt and math.max(0,1-(f.strikeAt-state.stageTime)/(state.config.spearDelay or .3)) or 0
        -- Keep the point aimed at the reticle, with the wooden shaft entering from below.
        refAt("CR_RefSpear","CR_RefSpear",x+.12-thrust*.035,y-.66+thrust*.22,205,615,17)
        mark("CR_PointerMark",true,x,y);pose("CR_PointerMark",-430+x*860,-220+y*420,66,66)
        visible("CR_FoodArt",false)
        if f.revealUntil and state.stageTime<f.revealUntil then refImage("CR_RefFish","CR_RefFish",0,0,420,280,-10) end
        if modal~="HarvestGate" then txt(this.PanelText,"<b>작살 낚시</b> · 남은 "..string.format("%.0f",state.stations.Fish.remaining).."마리\n<size=20>"..(f.result or "물속 그림자를 따라 조준하세요").."</size>") end
    elseif mode=="Cut" or mode=="Grill" or mode=="Wash" or mode=="Soup" or mode=="Portion" or mode=="Plating" or mode=="Prepared" or mode=="SoupReady" or mode=="FishMaterials" or mode=="SoupMaterials" then
        local backgrounds={FishMaterials="CR_CookCutBG",SoupMaterials="CR_CookWashBG",Prepared="CR_CookCutBG",SoupReady="CR_CookPortionBG",Cut="CR_CookCutBG",Grill="CR_CookGrillBG",Wash="CR_CookWashBG",Soup="CR_CookStirBG",Portion="CR_CookPortionBG",Plating="CR_CookPlateBG"}
        local source=originalArt[backgrounds[mode]]
        if panelImage and source then panelImage.texture=source.texture;panelImage.uvRect=sg.Rect.New(0,0,1,1);panelImage.color=sg.Color.New(1,1,1,1) end
        visible("CR_FoodArt",false);visible("CR_FxEmbers",false);visible("CR_FxGrill",false);visible("CR_FxSpoon",false);visible("CR_FxSpatula",false)
        for i=1,2 do visible("CR_FxSteam"..i,false) end
        local compact=modal~="Ready" and modal~="Prepared" and modal~="Materials"
        visible("CR_HerbTitle",true);pose("CR_HerbTitle",-90,compact and 298 or 283,940,compact and 82 or 112)
        if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(-90,compact and 298 or 283);captionEntity.sizeDelta=sg.Vector2.New(915,compact and 70 or 100) end
        pose("CR_Cancel",455,315,150,54);pose("CR_Discard",-525,-314,180,52)
        pose("CR_FlowPrimary",400,-314,330,58);pose("CR_FlowSecondary",-275,-314,270,58)
        if mode=="Prepared" then
            visible("CR_FxKnife",false);visible("CR_CutStart",false);visible("CR_CutEnd",false)
        elseif mode=="SoupReady" then
            for i=1,3 do visible("CR_Bowl"..i,i<=(w.portions or 0));if i<=(w.portions or 0) then refImage("CR_Bowl"..i,"CR_CookFill",cookStyle.bowls[i],cookStyle.bowlY,205,150) end end
            visible("CR_CloseTool",false)
        elseif mode=="Cut" then
            this.CutLines.anchoredPosition=sg.Vector2.New(0,0);this.CutLines.sizeDelta=sg.Vector2.New(1280,720)
            local line=math.min(3,w.cut.line);local length=cookStyle.cutTop-cookStyle.cutBottom
            for i=1,3 do pose("CR_CutLine"..i,cookStyle.cutX[i],(cookStyle.cutTop+cookStyle.cutBottom)/2,7,length);visible("CR_CutLine"..i,i>=line) end
            pose("CR_CutStart",cookStyle.cutX[line],cookStyle.cutTop+20,68,38);pose("CR_CutEnd",cookStyle.cutX[line],cookStyle.cutBottom-24,68,38)
            visible("CR_CutStart",true);visible("CR_CutEnd",true)
            local px,py=cutPoint and cutPoint.x or cookStyle.cutX[line],cutPoint and cutPoint.y or cookStyle.cutTop
            -- Pixel tip measured in the original transparent PNG, bottom-origin UV.
            refImage("CR_FxKnife","CR_CookKnife",px+(.5-.10)*360,py+(.5-.944)*240,360,240)
            visible("CR_PointerMark",true);pose("CR_PointerMark",px,py,10,10)
            txt(this.PanelText,"<b>1 / 3  생선 손질</b>   ·   "..string.format("%.0f",w.cut.line).."번째 칼집\n<size=21>시작에서 끝까지 아래로 드래그하세요 · 칼끝이 커서를 따라갑니다</size>")
        elseif mode=="Grill" then
            if grillDrag.workId and (grillDrag.workId~=w.id or grillDrag.face~=w.face) then grillDrag={} end
            local g=grillDrag
            local flip=math.min(1,math.max(0,(elapsed-fx.flipAt)/.45));local squash=math.max(.15,math.abs(math.cos(flip*math.pi)))
            local lift=g.id and g.inserted and math.max(0,math.min(60,(g.y-g.insertY)*.5)) or 0
            refImage("CR_FxFish","CR_CookFish",0,12+lift+math.sin(flip*math.pi)*65,665,376*squash,math.sin(flip*math.pi)*-12)
            local burned=math.max(0,math.min(1,((w.heat[w.face or 1] or 0)-80)/35));tint("CR_FxFish",1-burned*.5,1-burned*.65,1-burned*.7,1)
            local hx,hy=spatulaHome()
            if g.id then hx,hy=g.x,g.y
            elseif g.returnAt then local t=math.min(1,(elapsed-g.returnAt)/.2);hx,hy=g.x+(hx-g.x)*t,g.y+(hy-g.y)*t end
            refImage("CR_CloseTool","CR_CookSpatula",hx+(.5-spatulaStyle.headU)*spatulaStyle.w,hy+(.5-spatulaStyle.headV)*spatulaStyle.h,spatulaStyle.w,spatulaStyle.h)
            visible("CR_FlowSecondary",false)
            visible("CR_PointerMark",g.id~=nil);if g.id then pose("CR_PointerMark",hx,hy,10,10) end
            local guide=g.pending and "뒤집는 중…" or (g.id and (g.inserted and "위로 들어 올린 뒤 놓으세요 ↑" or "뒤집개 머리를 생선 아래로 밀어 넣으세요") or "뒤집개를 잡고 생선 아래 → 위로 들어 올려 놓으세요")
            for i=1,2 do pose("CR_HeatTrack"..i,(i==1 and -145 or 145),-240,250,18) end
            txt(this.PanelText,string.format("<b>2 / 3  생선 굽기</b> · %d면 · 앞 %.0f / 뒤 %.0f (적정 65~80)\n<size=21>%s</size>",w.face or 1,w.heat[1],w.heat[2],guide))
        elseif mode=="Wash" then
            local sum=0
            for i,v in ipairs(cookStyle.wash) do
                local clean=math.min(1,w.dirt[i] or 0);sum=sum+clean
                refImage("CR_Dirt"..i,"CR_RefSand",v.x,v.y,145,95,(i%2==0 and 15 or -15),1-clean);tint("CR_Dirt"..i,.5,.36,.2,1-clean)
            end
            local px,py=spoonPoint and spoonPoint.x or -350,spoonPoint and spoonPoint.y or -50
            refImage("CR_CloseTool","CR_CookBrush",px+(.5-.32)*320,py+(.5-.65)*240,320,240)
            visible("CR_PointerMark",true);pose("CR_PointerMark",px,py,10,10)
            txt(this.PanelText,string.format("<b>1 / 3  조개 세척</b>   ·   깨끗함 %.0f%%\n<size=21>조개 위 갈색 흙을 솔로 문지른 뒤 세척을 마쳐주세요</size>",sum/6*100))
        elseif mode=="Soup" then
            visible("CR_StirRing",true);pose("CR_StirRing",0,-5,600,366);tint("CR_StirRing",1,.97,.8,.4)
            drawSpoon(spoonPoint and spoonPoint.x or 300,spoonPoint and spoonPoint.y or -5)
            txt(this.PanelText,string.format("<b>2 / 3  수프 끓이기</b>   ·   %.1f / %d초\n<size=21>솥 안의 타원을 따라 천천히 저어주세요 · 적정 속도 %.1f초</size>",w.elapsed,state.config.stirSeconds or 10,w.good))
        elseif mode=="Portion" then
            for i=1,3 do
                local amount=math.min(1,w.amounts[i] or 0)
                visible("CR_Bowl"..i,amount>0)
                if amount>0 then refImage("CR_Bowl"..i,"CR_CookFill",cookStyle.bowls[i],cookStyle.bowlY-22+amount*22,205*(.75+amount*.25),150*(.75+amount*.25)) end
            end
            visible("CR_Ladle",false)
            local px,py=cookStyle.ladleX,cookStyle.ladleY
            if portionReturn then
                local t=math.min(1,(elapsed-portionReturn.at)/.18);px,py=portionReturn.x+(px-portionReturn.x)*t,portionReturn.y+(py-portionReturn.y)*t
                if t>=1 then portionReturn=nil;spoonPoint=nil end
            elseif portionDrag and spoonPoint then px,py=spoonPoint.x,spoonPoint.y end
            drawSpoon(px,py)
            txt(this.PanelText,string.format("<b>3 / 3  수프 나눠 담기</b>   ·   남은 양 %.2f\n<size=21>국자를 그릇으로 옮기면 0.25씩 담겨요 · ① %.2f   ② %.2f   ③ %.2f / 1</size>",w.liquid,w.amounts[1],w.amounts[2],w.amounts[3]))
        elseif mode=="Plating" then
            visible("CR_PlateZone",false)
            local fp,hp=cookStyle.fish,cookStyle.herb
            local fx,fy=w.placed.fish and cookStyle.plate.x or fp.x,w.placed.fish and cookStyle.plate.y or fp.y
            local hx,hy=w.placed.herb and cookStyle.plate.x+80 or hp.x,w.placed.herb and cookStyle.plate.y+15 or hp.y
            if cookInput.id and cookInput.point and cookInput.item then
                if cookInput.item=="fish" then fx,fy=cookInput.point.x+cookInput.dx,cookInput.point.y+cookInput.dy
                else hx,hy=cookInput.point.x+cookInput.dx,cookInput.point.y+cookInput.dy end
            end
            refImage("CR_PlateFish","CR_CookFish",fx,fy,w.placed.fish and 330 or 440,w.placed.fish and 187 or 249)
            refImage("CR_PlateHerb","CR_Leaf1",hx,hy,100,125,-65)
            if modal~="Ready" then txt(this.PanelText,"<b>3 / 3  생선 담기</b>\n<size=21>왼쪽 생선과 오른쪽 허브를 흰 접시로 옮겨주세요</size>") end
        end
    end
end
local function startCloseup()
    captureCamera=this.serviceApi.world:Find("CR_WorkCapture",typeof(sg.SecondaryCamera))
    if captureCamera then captureCamera:SetCullingMask(-1) end
    captureParent=this.serviceApi.world:Find("CR_Camp",typeof(sg.WorldObject))
    captureLight=this.serviceApi.world:Find("CR_WorkKeyLight",typeof(sg.WorldObject))
    for _,name in ipairs(workNames) do captureProps[name]=this.serviceApi.world:Find("CR_Work"..name,typeof(sg.WorldObject)) end
    for name,raw in pairs(arts) do local ref=graphics[name];for _,child in ipairs(ref:GetChildren()) do child:SetActive(false) end;originalArt[name]={texture=raw.texture,uv=raw.uvRect,color=raw.color,size=ref.sizeDelta,rotation=ref.localEulerAngles} end
    if panelImage then panelOriginal={texture=panelImage.texture,uv=panelImage.uvRect,color=panelImage.color} end
    for _,child in ipairs(this.Panel:GetChildren()) do if child.name=="Text (TMP)" then captionEntity=child;break end end
    captureReadyAt=elapsed+.5;hideCaptureProps()
    if not captureCamera then this.scriptObject:Log("[CR_CLOSEUP] SecondaryCamera not bound; legacy visuals remain available") end
end
local function stopCloseup()
    captureDead=true;restoreCloseup();hideCaptureProps()
    -- Detach textures before releasing the handles that own them.
    for name,v in pairs(originalArt) do if arts[name] then arts[name].texture=v.texture end end
    if panelImage and panelOriginal then panelImage.texture=panelOriginal.texture end
    if captureCamera then
        if pendingCaptureHandle then captureCamera:ReleaseCapturedImage(pendingCaptureHandle);pendingCaptureHandle=nil end
        for _,v in pairs(captures) do captureCamera:ReleaseCapturedImage(v.handle) end
    end
    captures={}
end

local handlers
function this.OnStart()
    json=require("cjson");input=this.serviceApi.inputService
    input.OnButtonAction:AddListener(this.OnInput);input.OnActionPosition:AddListener(this.OnPointer)
    handlers={Use=this.UseNearest,Alternate=this.AlternateNearest,Cancel=this.CancelWork,FlowPrimary=this.FlowConfirm,FlowSecondary=this.FlowOther,MixFish=this.SelectFish,MixHerb=this.SelectHerb,MixClam=this.SelectClam,SaveButton=this.SaveGame,DiscardButton=this.DiscardWork}
    for key,fn in pairs(handlers) do if this[key] then this[key].onClick:AddListener(fn) end end
    local names={"CR_CarryBadge","CR_ActionNotice","CR_CloseTool","CR_Cancel","CR_Use","CR_Save","CR_Hud","CR_Hint","CR_OrderBadge1","CR_OrderBadge2","CR_OrderBadge3","CR_TargetBadge","CR_OrderList","CR_ModalShade","CR_Alternate","CR_Discard","CR_FarmFish","CR_Shadow2","CR_Shadow3","CR_FarmSand","CR_FarmClam","CR_FarmBasket","CR_PointerMark","CR_StirRing","CR_FoodArt","CR_OrderArt","CR_MenuFishArt","CR_MenuSoupArt","CR_CutLine1","CR_CutLine2","CR_CutLine3","CR_CutStart","CR_CutEnd","CR_FlowPrimary","CR_FlowSecondary","CR_MixFish","CR_MixHerb","CR_MixClam","CR_Ladle","CR_PlateZone","CR_PlateFish","CR_PlateHerb","CR_PreviewGood","CR_PreviewBad","CR_PathZone"}
    for _,n in ipairs(fxNames) do names[#names+1]=n end
    for _,n in ipairs(herbNames) do names[#names+1]=n end
    for _,n in ipairs(refNames) do names[#names+1]=n end
    for _,n in ipairs(cookAssets) do names[#names+1]=n end
    for i=1,6 do names[#names+1]="CR_Dirt"..i;if i<=4 then names[#names+1]="CR_Leaf"..i end;if i<=3 then names[#names+1]="CR_Bowl"..i end end
    for _,name in ipairs(names) do
        local ref=this.serviceApi.uiService:Find(name);graphics[name]=ref
        if ref then ref:SetActive(false);local found,raw=ref:GetComponentByType(typeof(sg.UI.RawImage));if found then arts[name]=raw end end
    end
    this.Panel:SetActive(false)
    local found,raw=this.Panel:GetComponentByType(typeof(sg.UI.RawImage));if found then panelImage=raw end
    workCamera=this.serviceApi.cameraService:FindCameraController("CR_WorkCamera")
    campCamera=this.serviceApi.cameraService:FindCameraController("CR_CampCamera")
    if workCamera then workCamera.priority=-20 end
    if campCamera then campCamera.priority=60 end
    for _,name in ipairs(workNames) do local obj=this.serviceApi.world:Find("CR_Work"..name,typeof(sg.WorldObject));if obj then obj:SetActive(false) end end
    joysticks=this.serviceApi.uiService:FindAll("JoyStickUI")
    for _,name in ipairs({"CR_ProfilePanel","CR_ReloadProfile","Btn_Action_Jump","Btn_Action_Dash","QuickSlotBarUI"}) do
        for _,ref in ipairs(this.serviceApi.uiService:FindAll(name)) do hidden[#hidden+1]=ref end
    end
    for _,name in ipairs({"CR_Guest1","CR_Guest2","CR_Guest3","CR_Table2","CR_Table3","CR_TablePreview"}) do worlds[name]=this.serviceApi.world:Find(name,typeof(sg.WorldObject)) end
    worlds.Table=this.TableVisual;worlds.DayLight=this.DayLight;worlds.NightLight=this.NightLight
    for _,name in ipairs({"Chop","Pickup","Complete","Boil"}) do
        local obj=this.serviceApi.world:Find("CR_Sfx"..name,typeof(sg.WorldObject))
        if obj then local found,source=obj:GetComponentByType(typeof(sg.AudioSource));if found then sounds[name]=source end end
    end
    camera=this.serviceApi.world:Find("PlayerCamera",typeof(sg.PlayerCameraController))
    if camera then
        camera:SetCameraRotationSpeed(0,0);camera:SetZoomSpeed(0)
        camera:SetTopViewAngles(60,0);camera:SetTopViewDistanceRange(12,28);camera:SetTopViewDistance(20)
        camera:SetTopViewPanEnabled(false);camera:SetTopViewDeadZone(.2,.2);camera:SetTopViewUseBounds(false);camera:EnterTopView()
    end
    if this.serviceApi.characterUIService then nameplatePolicy=this.serviceApi.characterUIService.showLocalCharacterUI end
    if this.serviceApi.environmentService and this.serviceApi.environmentService.renderSetting then ambientPrevious=this.serviceApi.environmentService.renderSetting.ambientLight end
    startCloseup()
    this.scriptObject:Log("[CRCAMP_UI] READY")
end
function this.OnUpdate(dt)
    elapsed=elapsed+dt;poll=poll+dt
    if poll>=.2 then
        poll=0
        if this.Server then this.scriptObject:CallServer(this.Server,"Hello") end
        if state then for _,ref in ipairs(hidden) do ref:SetActive(false) end end
        render()
    end
    animatePresentation(dt)
    updateCloseup(dt)
    local p=player();local food=heldFood(p)
    art("CR_CarryBadge",food and not panelOpen and foodArtIndex(food) or nil)
    local localPlayer=this.serviceApi.playerService.localPlayer
    if food and not panelOpen and localPlayer and localPlayer.character then
        local at=localPlayer.character.position;project("CR_CarryBadge",at.x+.8,at.y+2.4,at.z)
    end
end
function this.OnDestroy()
    stopCloseup()
    setPanelMode(false,false)
    if nameplatePolicy~=nil and this.serviceApi.characterUIService then this.serviceApi.characterUIService.showLocalCharacterUI=nameplatePolicy end
    if ambientPrevious and this.serviceApi.environmentService then this.serviceApi.environmentService.renderSetting.ambientLight=ambientPrevious end
    for _,source in pairs(sounds) do source:Stop() end
    if input then input.OnButtonAction:RemoveListener(this.OnInput);input.OnActionPosition:RemoveListener(this.OnPointer) end
    for key,fn in pairs(handlers or {}) do if this[key] then this[key].onClick:RemoveListener(fn) end end
end

