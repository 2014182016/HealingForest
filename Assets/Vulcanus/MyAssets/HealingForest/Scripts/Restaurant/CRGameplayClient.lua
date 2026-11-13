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
this.ActionNoticeText=__EX_VARIABLE__.component.text()
-- Extra wild node visuals (GDD V4 0.6); FishDisplay/HerbDisplay/ClamDisplay above are node 1.
this.Fish2Display=__EX_VARIABLE__.worldEntity()
this.Clam2Display=__EX_VARIABLE__.worldEntity()
this.Clam3Display=__EX_VARIABLE__.worldEntity()
this.Herb2Display=__EX_VARIABLE__.worldEntity()
this.Herb3Display=__EX_VARIABLE__.worldEntity()
-- "처음부터" button (CR_Reset): start over from day 1 after a confirmation.
this.ResetButton=__EX_VARIABLE__.component.button()
-- Stage 1 remainder sounds (17 3.2): CR_SfxChop copies, each with its own clip and pitch.
this.SfxWarning=__EX_VARIABLE__.worldEntity()
this.SfxWash=__EX_VARIABLE__.worldEntity()
this.SfxSizzle=__EX_VARIABLE__.worldEntity()
this.SfxPop=__EX_VARIABLE__.worldEntity()
this.SfxSlice=__EX_VARIABLE__.worldEntity()
this.SfxPick=__EX_VARIABLE__.worldEntity()
-- Night sky (user request 2026-11-05): DemoNight's skybox Material (KawaiiLand CloudNight) during Business; the day keeps the scene's own sky.
this.NightSky=__EX_VARIABLE__.asset.material()
-- New outline icon atlas (user request 2026-11-08): a hidden RawImage (CR_IconAtlas) holding UI/Icons/cr_icon_atlas.png.
-- Only its texture is used, by the ingredient icons (storage slots, menu cards, box badges); order badges keep theirs.
this.IconAtlas=__EX_VARIABLE__.uiEntity()
-- Soup pot in the world (rattles while foam waits) and each wild node's home transform / empty look.
local potFx,nodeLook={},{}
local modal,flowTarget,lastWorkId,resultId,discardReturn,harvestGateReason
local mix={Fish=0,Herb=0,Clam=0}
local state,json,input,camera,nameplatePolicy,ambientPrevious,ambientPeriod
local sequence,elapsed,poll,lastSample=0,0,0,0
local workCamera,campCamera,panelImage,dragVisual
local pointerId,pointerTask
local cutPoint,cutPreviewId,cutPreviewTask,cutRelease,plateDrag,actionReason,pendingFlow
local spoonPoint,spoonPreviewId,spoonTask,portionDrag,portionReturn
local noticeUntil=0
-- UI-only geometry. Server leaf IDs, quantities and acquisition commands are unchanged.
local herbStyle={{x=.33,y=.40,w=235,h=290,angle=42},{x=.51,y=.43,w=220,h=285,angle=-27},{x=.60,y=.20,w=220,h=285,angle=-76},{x=.135,y=.59,w=74,h=100,angle=12}}
local refNames={"CR_RefFishBackdrop","CR_RefClamBackdrop","CR_RefFish","CR_RefSpear","CR_RefClam","CR_RefBasket","CR_RefSand","CR_RefSandCover","CR_FishFooter","CR_ClamFooter",
    "CR_RefTrunk","CR_RefAxe","CR_RefRock","CR_RefDirt","CR_RefChip",
    "CR_RefLog","CR_RefSaw","CR_RefBlock","CR_RefChisel","CR_RefCrack1","CR_RefCrack2","CR_RefCrack3","CR_RefMark","CR_RefCarrot","CR_RefMushroom",
    "CR_RefCan","CR_RefSprout1","CR_RefSprout2","CR_RefSprout3","CR_RefSkewer","CR_RefPan","CR_RefLid","CR_RefMallow",
    -- First-person backdrops of the growth panels (2026-11-11); a Scene without them keeps the tinted herb backdrop.
    "CR_RefTreeBackdrop","CR_RefRockBackdrop","CR_RefGardenBackdrop","CR_RefMushroomBackdrop","CR_RefBenchBackdrop","CR_RefFireBackdrop"}
-- 1-D clam dig presentation: step/dip changes seen locally (pop bounce, duck) and the clam flying to the basket.
local clamView,clamFly={},nil
local herbNames={"CR_HerbBackdrop","CR_HerbTitle","CR_HerbFooter","CR_HerbBasketLabel","CR_HerbHeld","CR_HerbHeldShadow","CR_HerbShadow1","CR_HerbShadow2","CR_HerbShadow3","CR_HerbStored1","CR_HerbStored2","CR_HerbStored3"}
local herbDrag={dx=0,dy=0}
local herbReturn,herbViewTask,herbStartRemaining,herbShake
local function herbLeafHit(x,y,leaf,i)
    local v=herbStyle[i];if not v then return false end
    local a=v.angle*math.pi/180;local dx,dy=(x-v.x)*860,(y-v.y)*420
    local px,py=dx*math.cos(a)+dy*math.sin(a),-dx*math.sin(a)+dy*math.cos(a)
    return (px/(v.w*.36))^2+(py/(v.h*.43))^2<=1
end
local panelOpen,workPanel=false,false
local transitionUntil,pendingUntil=0,0
-- 17 3.4 panel switching: render on the next frame after a tap or snapshot (dirty), a short input
-- guard after opening, local close before the server reply (closedTask), at most one in-flight
-- copy of the same command (inflight), and the "Opening" wait panel for server-approved resumes.
local transitionGuard=.15
local dirty,closedTask,closedUntil,resumeUntil,openingCommand,openingUntil=false,nil,0,0,nil,0
local inflight={}
local saleChip
local savedCursor
local graphics,arts,worlds,sounds,soundAt={},{},{},{},{}
-- Level shots (18-LEVEL_AND_CAMERA_DESIGN 4.1~4.3, L-3/L-4). One FreeCamera is active (priority 60), the rest idle (30).
-- The camp zone is a client-local ellipse with an inner (enter) and outer (leave) boundary. Values are [가설];
-- they mirror the Scene markers CR_ZoneCampInner/Outer. The server keeps its own rule (ZoneManager, L-5).
-- 2nd-stage shots (user request 2026-11-01): beach and forest use the same 55° / ~17 m framing as the camp, so the
-- character keeps its size between areas. The overview is left for the paths between areas and the day-start cue.
-- follow (user request 2026-11-02): PlayerCamera priority between idle and active. It keeps the character centred;
-- zone shots stay idle and only time-of-day cue shots (active) take over for a moment.
-- badges: world points of the screen-projected badges (target, order, carry), re-projected every frame
-- because the follow camera moves (kept here instead of a new top-level local: the 200 limit is close).
local shotConfig={active=60,idle=30,follow=45,names={"CR_CampCamera","CR_CloseCamera","CR_OpenCamera","CR_RestCamera","CR_BeachCamera","CR_ForestCamera"},overview="CR_CampCamera",camp="CR_CloseCamera",beach="CR_BeachCamera",forest="CR_ForestCamera",badges={}}
-- Concept-01 framing (45 deg, FOV 35, camera x 0.5) shows about x -9..9 mid-camp, so the camp ellipse is narrower and centred 1.5 m east.
-- The beach was pulled 6 m toward the camp (sand from x 4, water from x 10) so the sea shows in the camp shot.
-- Zone shapes are read from Scene markers at start (zoneConfig.read) and never typed here: CR_ZoneCampInner/Outer are
-- ellipses (position = centre, scale x/z = radii in metres), CR_ZoneBeach/CR_ZoneForest are boxes (scale = size).
local zoneConfig={exitDwell=.4,repeatWindow=2.5,regionMargin=1,regions={}}
local shots,currentShot,pendingShot={},nil,nil
local zoneInside,zoneExitSince,zoneRegion,lastShotChange=nil,nil,nil,nil
local applyShot,updateZone,periodCue,updateSceneCue
-- L-6: timed shot cues (day-start overview, opening cut, closing rest view) and a 2 s ambient blend (18 5절).
local cueShot,cueStart,cueUntil,zoneHoldUntil=nil,0,0,0
local cueConfig={dayStart=2,openingCut=2.5,openingCutLater=1.5,skipAfter=.5}
-- Ambient blend state in one table: the main chunk is close to Lua's 200-local limit.
local amb={day={.72,.8,.73},night={.34,.42,.56},blend=2,from=nil,to=nil,start=0}
-- Light-ring lanterns (L-6, 18 4.4): emission level per lamp, lit one by one at opening and dimmed at closing.
local lanterns,setLanterns={},nil
local lanternConfig={lit=10,onInterval=.3,offInterval=.35,fade=.4}
local hidden,joysticks={},{}
local touchX,touchY=.5,.5
-- Table placement cursor: a cell of the hall grid the server sends (state.layout). tiles = cell-board UI CR_Cell1..n.
local place={col=1,row=1,rotation=0,index=0,tiles={}}
local notice="내 캠핑 식당을 불러오는 중"
local fx={mode="",entered=0,flipAt=-10,cutAt=-10,heat={0,0},nextBoil=0,feedbackUntil=0}
local fxNames={"CR_FxKnife","CR_FxSpoon","CR_FxSpatula","CR_FxEmbers","CR_FxGrill","CR_FxFish","CR_FxSteam1","CR_FxSteam2","CR_FxSpark","CR_HeatTrack1","CR_HeatTrack2","CR_HeatFill1","CR_HeatFill2"}
local labels={Herb="허브밭",Fish="작살 낚시",Clam="해변 모래",Depot="재료 보관함",Prep="손질대",Grill="생선 화구",Soup="수프 솥",Kettle="찻주전자",Table="손님 식탁",Board="메뉴판",Market="입구 광장 시장",Plate="플레이팅 테이블"}
-- Wild nodes are named by place and show what is left there, e.g. "조개밭 · 2개".
local nodeLabels={Fish="얕은 물",Clam="조개밭",Herb="허브 덤불",Tree="나무",Rock="바위",Carrot="당근밭",Mushroom="버섯 원목"}
local function nodeKind(key) local st=state and key and state.stations[key];return st and st.remaining~=nil and nodeLabels[st.kind] and st.kind or nil end
local function nodeLeft(p) local st=state.stations[p.node or p.harvest];return st and st.remaining or 0 end
local function targetLabel(key)
    local st=state and key and state.stations[key]
    if st and st.kind=="Box" then return st.item and ("재료 상자 · "..(((state.config or {}).items or {})[st.item] or st.item).." "..(st.count or 0).."개") or "빈 재료 상자" end
    if type(key)=="string" and key:match("^Table") then return "손님 의자 "..(key=="Table" and "1" or (key:gsub("Table",""))) end
    if st and (st.gives or st.kind=="Workshop" or st.kind=="Market") then return fx.matLabel(key,st) end
    local kind=nodeKind(key);if not kind then return labels[key] end
    return nodeLabels[kind].." · "..state.stations[key].remaining..(kind=="Fish" and "마리" or "개")
end
local recipes={HerbGrilledFish="허브 생선구이",ClamSoup="조개 수프",HerbTea="허브차",SeafoodSoup="해물 수프",HerbCarrot="허브 당근구이",MushroomSkewer="버섯꼬치",MushroomRice="버섯 솥밥"}
local reasons={HARVEST_DAY_ONLY="채집은 낮에 할 수 있어요",WORK_BUSY="다른 작업이 진행 중이에요",OUT_OF_RANGE="대상 가까이 이동하세요",MATERIALS_MISSING="선택 수량보다 재료가 부족해요",BAG_FULL="가방이 찼어요",NODE_EMPTY="오늘 채집을 마쳤어요",HANDS_BUSY="손에 든 요리를 먼저 옮겨주세요",WORK_EXISTS="진행 중인 요리를 이어주세요",NO_MENU_INGREDIENTS="보관함에 메뉴 재료를 넣어주세요",NO_REGISTERED_MENU="오늘의 메뉴를 먼저 등록하세요",MENU_DISABLED="오늘 메뉴에 등록되지 않은 요리예요",MATCHING_PLATE_REQUIRED="주문과 같은 요리를 들고 오세요",WRONG_OR_UNREADY_FOOD="주문과 다른 요리예요. 음식은 그대로 보관했어요",ORDER_LINK_MISMATCH="이 요리와 연결된 주문의 테이블을 찾아주세요",PLATING_REQUIRED="생선과 허브를 접시에 옮겨주세요",PORTION_REMAINS="솥에 남은 수프를 모두 나눠주세요",BLOCKED_PLACEMENT="가구·바다·중앙 통행로에는 놓을 수 없어요",NOT_ENOUGH_COINS="테이블을 살 돈이 부족해요",TABLE_LIMIT="테이블은 최대 4개예요",ORDERS_REMAIN="손님이 모두 퇴장한 뒤 마감하세요",CUSTOMERS_REMAIN="손님이 모두 퇴장한 뒤 마감하세요",SAVE_LOADING="저장 내용을 불러오는 중",SAVE_LOAD_FAILED="저장소 연결을 확인하세요. 기존 저장은 보호됩니다",STORE_NOT_READY="저장소 연결을 준비 중입니다",PROFILE_LOADING="계정 식당 정보를 불러오는 중",SAVE_BUSY="저장 중입니다",SPEAR_COOLDOWN="잠시 뒤 다시 찌를 수 있어요",STALE_WORK="작업 상태를 갱신했어요",OWNER_ONLY_SOLO_BUILD="싱글플레이 식당입니다"}
-- Plating table, continuous guests and storage slots (2026-11-08).
reasons.GRILLED_DISH_REQUIRED="구운 요리를 들고 와서 접시에 올려요";reasons.PLATE_EMPTY="접시에 올린 요리가 없어요";reasons.TOPPING_MISSING="보관함에서 허브를 들고 와 접시 요리에 얹어요"
reasons.INGREDIENT_LOADED="이미 넣은 재료예요";reasons.WRONG_INGREDIENT="여기에 넣는 재료가 아니에요";reasons.PREPARED_FISH_REQUIRED="손질한 재료를 들고 오세요";reasons.USE_PLATE_ACTION="아래 버튼으로 진행하세요"
reasons.BAD_SLOT="그 칸으로 옮길 수 없어요";reasons.TABLE_LIMIT="의자 한도예요 · 평판 별과 데크로 늘어나요";reasons.GRILL_EMPTY="화구가 비어 있어요"
local function player() return state and state.participants[state.metadata.ownerId] end
local function heldFood(p)
    local id=p and (p.slots[1] or p.slots["1"])
    return id and state.items[id]
end
-- Growth slice dishes borrow the fish art (the CR_FoodArt atlas has no pictures for them yet): board dishes show the
-- grilled plate (4), pot dishes the bowl (8). Their own art is a later step.
local function foodName(food)
    if not food then return "" end
    if food.stage=="Prepared" then return food.recipeId=="HerbCarrot" and "손질 당근" or (food.recipeId=="MushroomSkewer" and "꿴 버섯꼬치" or "손질 생선") end
    if food.stage=="Grilled" then return ({HerbGrilledFish="구운 생선",HerbCarrot="구운 당근",MushroomSkewer="구운 버섯꼬치"})[food.recipeId] or "구운 요리" end
    return recipes[food.recipeId] or "요리"
end
local function foodArtIndex(food)
    if not food then return nil end
    local def=((state and state.config or {}).recipes or {})[food.recipeId] or {}
    return food.stage=="Prepared" and 5 or ((def.station=="Soup" or food.recipeId=="ClamSoup" or food.recipeId=="SeafoodSoup") and 8 or (food.recipeId=="HerbTea" and 2 or 4))
end
local function deliveryHint(food)
    if not food then return "" end
    if food.stage=="Prepared" then return "손질 생선 · 생선 화구로 옮기세요" end
    if food.stage=="Grilled" then return "구운 요리 · 플레이팅 테이블로 옮기세요" end
    for _,oid in ipairs(food.orderIds or {}) do
        local order=state.orders[oid]
        if order and not order.rewarded and order.state=="Active" then return (order.tableId=="Table" and "1" or order.tableId:gsub("Table","")).."번 의자 손님에게 서빙하세요" end
    end
    return "연결된 손님 입장 대기 · 보관함에 잠시 내려놓을 수 있어요"
end
reasons.NO_UNASSIGNED_ORDER="이 메뉴의 새 주문이 없어요. 진행 중인 요리를 먼저 서빙하세요"
reasons.BUSINESS_REQUIRED="메뉴를 등록하고 밤 영업을 시작하세요"
reasons.PREPARED_FISH_REQUIRED="손질대에서 손질한 생선을 먼저 가져오세요"
reasons.COUNTER_FULL="보관함 위의 음식을 먼저 가져가세요"
reasons.PLAYER_BUSY="현재 작업을 마치거나 나가기를 눌러주세요"
reasons.BURNT_FOOD="탄 생선은 팔 수 없어요. 폐기하고 다시 조리하세요"
reasons.UNDERCOOKED="양면이 알맞게 익을 때까지 더 구워 주세요"
-- Harvest is open day and night now; only the closed summary blocks it.
reasons.HARVEST_DAY_ONLY="정산 중에는 채집할 수 없어요 · 다음 날을 시작하세요"
reasons.NODE_EMPTY="다 캐어요 · 조금 뒤 다시 자라요"
-- GDD V4 0.7 E5: the menu board has menuSlots places (basic 2).
reasons.MENU_SLOTS_FULL="메뉴판 칸이 다 찼어요 · 평판 별을 받으면 칸이 늘어요(★2·★3)"
-- 17 5.4 sinks bought at the closed summary.
reasons.MENU_SLOT_LIMIT="메뉴판 칸은 최대 4개예요"
reasons.RECIPE_LOCKED="평판 별을 올려야 열리는 요리예요 · 오른쪽 위 '평판'에서 조건을 확인하세요"
reasons.STAR_NOT_READY="다음 별의 조건을 아직 다 채우지 못했어요"
reasons.STAR_MAX="모든 별을 모았어요"
reasons.CLOSED_REQUIRED="하루 정산 화면에서 살 수 있어요"
reasons.BUSINESS_OPEN="영업 중에는 테이블을 옮길 수 없어요"
reasons.BLOCKED_PLACEMENT="그 자리에는 놓을 수 없어요"
reasons.PLACEMENT_UNAVAILABLE="이 캠핑장에는 배치 칸이 없어요"
reasons.TABLE_LIMIT="테이블을 더 늘릴 수 없어요"
reasons.NOT_ENOUGH_COINS="식당 금고의 돈이 부족해요"
-- Edit view and ingredient boxes (user request 2026-11-06).
reasons.BUSINESS_OPEN="영업 중에는 배치를 바꿀 수 없어요"
-- Carrying ingredients (user request 2026-11-08): one at a time from the Depot to the station that needs it.
reasons.MATERIALS_MISSING="재료가 부족해요 · 보관함에서 하나씩 들고 와 조리대에 넣어 주세요"
reasons.HANDS_BUSY="손에 든 것을 먼저 내려놓으세요"
reasons.CLOSED_PERIOD="정산 중에는 재료를 옮길 수 없어요"
reasons.STATION_BUSY="조리 중인 조리대에는 재료를 넣을 수 없어요"
reasons.WRONG_INGREDIENT="이 조리대에는 필요 없는 재료예요"
reasons.INGREDIENT_LOADED="이 재료는 이미 넣었어요"
reasons.NOTHING_LOADED="돌려받을 재료가 없어요"
reasons.BAG_EMPTY="가방에 넣을 재료가 없어요"
reasons.UNKNOWN_TABLE="옮길 수 없는 대상이에요"
-- Zones (user request 2026-11-06): cooking pieces only in the cooking zone, tables and the bonfire only in the hall.
reasons.KITCHEN_ONLY="조리대·보관함은 조리 구역(주황 칸)에만 놓을 수 있어요"
reasons.HALL_ONLY="의자·모닥불은 홀(밝은 칸)에만 놓을 수 있어요"
labels.Fire="모닥불"
-- Chairs (user request 2026-11-06): the placed piece is a chair for one guest; keys stay "Table", "Table2"...
labels.Table="손님 의자"
reasons.TABLE_LIMIT="의자를 더 늘릴 수 없어요"
-- Building materials and the workshop repair (2026-11-08).
reasons.PICKED_UP="이미 주웠어요";reasons.USE_WORKSHOP="목공소 창에서 자재를 넣어요";reasons.BUILD_STARTED="이미 수리 중이거나 완성됐어요"
reasons.NODE_LOCKED="시설을 지어야 채집할 수 있어요";reasons.MARKET_LOCKED="평판 ★4부터 시장이 열려요";reasons.USE_MARKET="시장 창에서 쌀을 사요"
reasons.ROLL_MORE="당근을 한 번 더 굴려요"
reasons.WORKSHOP_BROKEN="먼저 목공소를 고쳐야 해요";reasons.UNKNOWN_BLUEPRINT="설계도를 골라요";reasons.BLUEPRINT_LOCKED="평판 별이 더 필요해요";reasons.WORKSHOP_BUSINESS="영업 중에는 목공소가 쉬어요"
reasons.UNKNOWN_PART="만들 수 없는 부품이에요";reasons.PARTS_MISSING="부품이 부족해요";reasons.WORKSHOP_BUSY="목공소는 한 번에 한 건만 지어요";reasons.USE_SITE="목공소에서 건설을 준비해요"
labels.Workshop="목공소"
local function txt(ref,s)
    if ref and ref.text~=s then ref.text=s end
end
local function visible(name,on) if graphics[name] then graphics[name]:SetActive(on==true) end end
-- Shared panel-space mapping for pointer input and the cut marks.
local workArea={width=860,height=420,bottom=-220}
-- Panel-space art geometry from ZIP 10/11/12/16/17/18. Game state stays on the server.
-- CR_CookBoardBG / CR_CookFireBG (2026-11-11): an empty board and a grate over embers for the carrot and the skewer.
local cookAssets={"CR_CookCutBG","CR_CookGrillBG","CR_CookPlateBG","CR_CookWashBG","CR_CookStirBG","CR_CookPortionBG","CR_CookKnife","CR_CookFish","CR_CookSpatula","CR_CookBrush","CR_CookLadle","CR_CookFill","CR_CookBoardBG","CR_CookFireBG"}
-- knifeX/Y: where the knife tip rests on the board before the head cut picks it up.
local cookStyle={knifeX=330,knifeY=-200,
    fish={x=-310,y=-105},herb={x=450,y=30},plate={x=205,y=-110},
    bowls={-105,150,430},bowlY=-137,ladleX=-440,ladleY=-5}
local cookInput={}
-- Flick-to-flip (GDD 0.6): one quick upward swipe over the fish, in panel pixels, flips once.
-- The server still guards every flip with workId + expectedFace. The spatula image is decoration.
local grillDrag={}
local spatulaStyle={w=420,h=238,x=360,y=-170,headU=.22,headV=.72}
-- Any steady upward drag of `distance` px flips (no time limit); pendingTimeout frees a lost reply.
local flickStyle={halfWidth=600,bottom=-250,top=250,distance=80,pendingTimeout=1.5}
local function spatulaHome() return spatulaStyle.x+(spatulaStyle.headU-.5)*spatulaStyle.w,spatulaStyle.y+(spatulaStyle.headV-.5)*spatulaStyle.h end
local function grillLimits()
    local c=state and state.config or {}
    return c.grillReady or 60,c.grillPerfectMax or 85,c.grillWarn or 90,c.grillBurnt or 100
end
-- GDD 6.4: while cooking, show doneness as words and colour instead of the raw number.
local function doneness(h)
    local ready,perfect,warn,burnt=grillLimits()
    if h>=burnt then return "<color=#6B2A1E>탔어요</color>" end
    if h>=warn then return "<color=#E0482F>타기 직전!</color>" end
    if h>perfect then return "<color=#C98018>조금 지남</color>" end
    if h>=ready then return "<color=#2F8F45>알맞음</color>" end
    return "덜 익음"
end
-- Pan (2026-11-08): a pan stuck fast (stick 100) is as unsellable as a burnt fish.
local function grillVerdict(v)
    local ready,_,_,burnt=grillLimits();local a,b=v.heat[1] or 0,v.heat[2] or 0
    if a>=burnt or b>=burnt or (v.pan and (v.pan.stick or 0)>=100) then return "Burnt" end
    if a<ready or b<ready then return "Under" end
    return "Ready"
end
-- Doneness of both faces plus the pan's measured numbers (reference sites 2026-11-08: show the units, not a score).
local function grillLine(v) local pan=v.pan or {};return "앞면 "..doneness(v.heat[1] or 0).." · 뒷면 "..doneness(v.heat[2] or 0)..string.format(" · 눌어붙음 %d%%",math.floor((pan.stick or 0)+.5)) end
local function grillGuide(v,g)
    if not v or not v.heat then return "손질한 생선을 화구에 올려 주세요" end
    local verdict=grillVerdict(v);local pan=v.pan or {}
    if verdict=="Burnt" then return (pan.stick or 0)>=100 and "팬에 눌어붙어 팔 수 없어요 · 폐기하고 다시 조리해요" or "탄 생선은 팔 수 없어요 · 폐기하고 다시 조리해요" end
    if verdict=="Ready" then return "양면이 알맞아요 · 불에서 내리세요" end
    if g and g.pending then return "뒤집는 중…" end
    if (pan.stick or 0)>=30 then return "눌어붙고 있어요! 팬을 좌우로 흔들어요" end
    if (v.heat[v.face or 1] or 0)>=grillLimits() then return "이 면은 알맞아요 · 생선을 위로 튕겨 뒤집어요 ↑" end
    return "팬을 계속 흔들어요 · 멈추면 눌어붙어요"
end
-- Tea steep phase from the server's steep seconds (17 5.2): Early (weak), Ready (in the band), Late (bitter).
local function steepPhase(w)
    local tea=state and state.config and state.config.tea or {bandMin=5.5,bandMax=6.5};local t=w and w.steep or 0
    return t<tea.bandMin and "Early" or (t>tea.bandMax and "Late" or "Ready")
end
-- Clam soup (2026-11-08): the fire in words and numbers, the clams taken, the cook seconds, and what to do now.
local function soupLine(w)
    local sp=w.soup;if not sp then return "솥을 데우는 중…" end
    local g=state.config.soup or {bandMin=.4,bandMax=.7,clams=3};local fire=sp.fire or .5
    local fireWord=fire>g.bandMax and "<color=#E0482F>불이 세요 · 거품이 넘쳐요</color>" or (fire<g.bandMin and "<color=#4A7FB5>불이 약해요 · 조개가 안 벌어져요</color>" or "<color=#2F8F45>잔잔히 끓어요</color>")
    local open=0;for _,cl in ipairs(sp.clams or {}) do if cl.open and not cl.score then open=open+1 end end
    local line=string.format("불 %d%% %s · 조개 %d / %d 건짐 · 익힘 %.1f초",math.floor(fire*100+.5),fireWord,sp.taken or 0,g.clams or 3,sp.cook or 0)
    if open>0 then line=line.."\n<color=#E0A43A>조개가 벌어졌어요! 국자로 톡 건져요</color>"
    elseif sp.result then line=line.."\n"..sp.result
    else line=line.."\n아래 장작을 끌어 불을 초록 띄 안에 두고 조개가 벌어지는 순간을 기다려요" end
    return line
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
    -- The harvest result or a dish without its own picture may have put the icon atlas on this image (carrot /
    -- mushroom / rice); its own atlas comes back here.
    if raw then fx.artTex=fx.artTex or {};if not fx.artTex[name] then fx.artTex[name]=raw.texture else raw.texture=fx.artTex[name] end end
end
local function setPanelMode(open,working)
    if panelOpen~=open and this.serviceApi.characterUIService then this.serviceApi.characterUIService.showLocalCharacterUI=not open end
    if workPanel~=working then
        workPanel=working;transitionUntil=elapsed+transitionGuard;pointerId=nil;dragVisual=nil;herbReturn=nil;herbDrag={dx=0,dy=0}
    end
    -- Interaction opens only the UI. Never change the camera controller, priority,
    -- target, rotation or position here (including resume, finish and close).
    -- Merge 2026-11-10: the teammate's Book button and mobile HUD (no fixed hint) plus our reputation button.
    for _,n in ipairs({"CR_Use","CR_Save","CR_Reset","CR_Edit","CR_Book","CR_Reputation"}) do visible(n,not open) end
    -- Mobile HUD (user request 2026-11-08): no fixed hint line; the action button names the target.
    visible("CR_Hint",false)
    if panelOpen==open then return end
    panelOpen=open;clearSpoon();pointerId=nil;pointerTask=nil;cutPoint=nil;cutPreviewId=nil;cutPreviewTask=nil;transitionUntil=elapsed+transitionGuard
    -- A shot change requested while the panel was open is applied once it closes (18 4.2).
    if not open and pendingShot then local name=pendingShot;pendingShot=nil;applyShot(name) end
    visible("CR_ModalShade",open)
    if input and input.gate then
        if open then input.gate:BlockAction("CR_PersonalPanel","D-padMove") else input.gate:ClearAllActionsByTag("CR_PersonalPanel") end
    end
    if input and input.cursor then
        if open then savedCursor={lock=input.cursor.LockState,visible=input.cursor.isVisible};input.cursor:Set(sg.CursorLockMode.None,true)
        elseif savedCursor then input.cursor:Set(savedCursor.lock,savedCursor.visible);savedCursor=nil end
    end
    for _,ref in ipairs(joysticks) do ref:SetActive(not open and not cueShot) end
end
local function nearest()
    local p=this.serviceApi.playerService.localPlayer
    if not state or not p or not p.character then return nil,math.huge end
    local at=p.character.position;local best,dist=nil,math.huge
    -- Fixed map (2026-11-11): the tapped pin is the target, whatever else stands closer.
    if fx.goalKey and state.stations[fx.goalKey] then local s=state.stations[fx.goalKey];return fx.goalKey,math.sqrt((at.x-s.x)^2+(at.z-s.z)^2) end
    for key,s in pairs(state.stations) do
        -- An emptied node is no longer a target; the next nearest station is offered instead.
        -- The bonfire is furniture only: it can be moved in the edit view but is never an interaction target.
        -- A picked-up twig or stone (st.gone) is no target either (building materials, 2026-11-08).
        if not (nodeKind(key) and s.remaining<=0) and s.kind~="Fire" and not s.gone then local v=math.sqrt((at.x-s.x)^2+(at.z-s.z)^2);if v<dist then best,dist=key,v end end
    end
    return best,dist
end
-- Fixed-map camp (2026-11-13): a Scene with the marker FM_Mark runs the one-screen game (FMClient.lua) on top of this
-- one; this script then draws nothing, reads no input and sends nothing. Without the marker nothing changes.
function fx.fmOn()
    if fx.fm==nil then fx.fm=this.serviceApi.world:Find("FM_Mark",typeof(sg.WorldObject))~=nil end
    return fx.fm
end
local function send(action,target,extra)
    if not state or not this.Server or fx.fmOn() then return end
    local gesture=action=="Pointer" or action=="FarmPointer"
    if not gesture and action~="Cancel" and elapsed<pendingUntil then return end
    -- Repeated taps on the same target are ignored until that command's reply (or 1.5 s).
    local key=not gesture and action~="Cancel" and (action..":"..tostring(target)..":"..tostring(extra and extra.item or "")) or nil
    if key and inflight[key] and elapsed<inflight[key].at+1.5 then return end
    if not gesture then pendingUntil=elapsed+.25 end
    sequence=sequence+1;local c=extra or {};c.action=action;c.target=target;c.sessionId=state.sessionId;c.epoch=state.epoch;c.commandId=sequence
    if key then inflight[key]={id=sequence,at=elapsed} end
    if not gesture then dirty=true end
    this.scriptObject:CallServer(this.Server,"Command",json.encode(c))
    return sequence
end
local function stationFood(key) local st=state and state.stations[key];return st and st.itemId and state.items[st.itemId] end
local function combination()
    -- The registered dish is the recipe whose needs equal the chosen mix exactly (server: CRCookingRules.RecipeFor).
    local cfg=state and state.config;local items=cfg and cfg.items or {Fish=1,Herb=1,Clam=1}
    for id2,r in pairs(cfg and cfg.recipes or {}) do
        local match=true;for k in pairs(items) do if (mix[k] or 0)~=((r.needs or {})[k] or 0) then match=false end end
        if match then return id2 end
    end
end
local function select(key)
    -- Depot (user request 2026-11-08): an ingredient button picks one of that ingredient up.
    -- Market (growth slice): the three buttons buy 1 / 5 / 10 rice with restaurant money.
    if modal=="Market" then send("BuyRice","Market",{quantity=key=="Fish" and 1 or (key=="Herb" and 5 or 10)});return end
    if modal=="Inventory" then send("TakeIngredient","Depot",{item=key});modal=nil
    elseif modal=="Box" then
        -- One kind per box: only the kind already inside (any kind for an empty box), one kind at a time.
        local p=player();local st=state.stations[flowTarget] or {}
        if st.item and st.item~=key then return end
        for k in pairs(mix) do if k~=key then mix[k]=0 end end
        mix[key]=(mix[key]+1)%(math.max(p.bag[key],st.item==key and (st.count or 0) or 0)+1)
    elseif modal=="Placement" then
        -- Buttons of the edit view (2026-11-08): buy a new chair (carried until put down), turn the piece in hand, put it back.
        if key=="Fish" then if #state.metadata.tableIds<fx.tableCap() then place.index=0;place.reset() end
        elseif key=="Herb" then place.rotation=(place.rotation+90)%360;place.clamp()
        else place.index=nil end
    elseif modal=="Upgrade" then
        -- 17 5.4 improvement counter: tables go to the placement map, a menu board slot is bought here.
        if key=="Fish" then modal="Placement";place.index=0;place.reset()
        -- Menu board slots open with reputation stars now (2026-11-10); the middle button only shows them.
        -- The old options window is gone (2026-11-08): starting over lives here, behind its own confirmation.
        elseif key=="Clam" then modal="Reset" end
    elseif modal=="Workshop" then fx.boardPick(key=="Fish" and 1 or (key=="Herb" and 2 or 3))
    else mix[key]=(mix[key]+1)%2 end
end
function this.SelectFish() select("Fish") end
function this.SelectHerb() select("Herb") end
function this.SelectClam() select("Clam") end
function this.UseNearest()
    if panelOpen or elapsed<transitionUntil then return end
    local key,dist=nearest();if not key or dist>3.8 then return end
    local p=player();if not p or p.taskId then return end
    flowTarget=key;actionReason=nil;noticeUntil=0;dirty=true
    -- Building materials (2026-11-08): a loose piece is picked up at once; the workshop opens its repair panel.
    -- Trees and rocks are wild nodes (nodeKind) and open their panel below like the herb bush.
    local mst=state.stations[key]
    if mst.kind=="Pickup" then send("Use",key);return end
    if mst.kind=="Workshop" then modal="Workshop";return end
    if mst.kind=="Site" then modal="Site";return end
    if mst.kind=="Market" then modal="Market";return end
    if nodeKind(key) then
        -- Open immediately. A denied harvest must still explain why in the UI.
        modal="HarvestGate";harvestGateReason=nil
        send("Use",key);return
    end
    if key=="Board" then
        if state.metadata.period=="Closed" then modal="Summary";return end
        if state.metadata.period~="Business" then modal="Menu";mix={Fish=0,Herb=0,Clam=0};return end
    elseif state.stations[key].kind=="Box" then modal="Box";mix={Fish=0,Herb=0,Clam=0};return
    elseif key=="Depot" then
        -- A carried ingredient goes straight back into the Depot (user request 2026-11-08).
        if p.carry then send("Use","Depot");return end
        modal=(heldFood(p) or stationFood("Depot")) and "Counter" or "Inventory";mix={Fish=0,Herb=0,Clam=0};return
    elseif key=="Prep" or key=="Soup" or key=="Kettle" then
        -- A carried ingredient is loaded onto the station; an empty station shows what it still needs (any time
        -- but the closed summary, so stations can be filled before opening).
        -- Fish-only prep (user request 2026-11-09): once the carried ingredient completes the dish at the board during
        -- business, cooking starts by itself when the load is confirmed (Snapshot -> fx.autoStart).
        if p.carry then local cid=send("Use",key);if key=="Prep" and cid then fx.autoStart={id=cid,key=key} end;return end
        local w=stationFood(key)
        if not w and state.metadata.period~="Closed" then modal="Materials";return end
        if w and state.metadata.period=="Business" then
            if w.stage=="Prepared" then modal="Prepared";return end
            if w.stage=="SoupReady" or w.stage=="TeaReady" then modal="Ready";return end
        end
    elseif key=="Grill" and state.metadata.period=="Business" then
        local w=stationFood(key)
        if w and w.stage=="Grill" then modal="Grill";return end
        if w and w.stage=="Plating" and w.placed.fish and w.placed.herb then modal="Ready";return end
        local held=p.slots[1] and state.items[p.slots[1]]
        if not w and held and held.stage=="Prepared" then modal="Grill" end
    elseif key=="Plate" and state.metadata.period=="Business" then
        -- Plating table (2026-11-08): a carried herb goes onto the dish; a finished plate is picked up; a dish still
        -- waiting for its herb explains itself; otherwise Use puts the grilled dish down or opens the herb panel.
        if p.carry then send("Use",key);return end
        local w=stationFood(key)
        if w and w.stage=="Plating" and w.placed.fish and w.placed.herb then modal="Ready";return end
        if w and w.stage=="Plating" and not fx.toppingsFull(w) then modal="PlateInfo";return end
    elseif key:match("^Table") and state.metadata.period~="Business" then
        -- Tables are moved from the edit view (HUD 편집 button), not by using them (user request 2026-11-06).
        -- A Scene without that button (CR_Edit) keeps the old way: using a table opens the edit view on it.
        if not place.editButton then
            for i,id2 in ipairs(state.metadata.tableIds) do if id2==key then place.index=i end end
            modal="Placement";place.reset();return
        end
        actionReason="영업 전이에요 · 배치는 편집 버튼으로 바꿔요";noticeUntil=elapsed+4;return
    end
    local resume=modal==nil and (key=="Prep" or key=="Soup" or key=="Kettle" or key=="Grill" or key=="Plate") and state.metadata.period=="Business" and stationFood(key)~=nil
    local id=send("Use",key)
    -- Resuming work needs the server's approval: open now and show a wait mark until it answers.
    if resume and id then modal="Opening";openingCommand=id;openingUntil=elapsed+2 end
end
local function transfer(direction)
    -- One server command per material; all quantities are independently validated atomically.
    for _,key in ipairs({"Fish","Herb","Clam"}) do if mix[key]>0 then pendingUntil=0;send("Transfer",modal=="Box" and flowTarget or "Depot",{item=key,quantity=mix[key],direction=direction}) end end
    mix={Fish=0,Herb=0,Clam=0}
end
-- Returns true only when a flip request was actually sent.
local function flipFish(v)
    local p=player()
    if not p or p.taskId or p.slots[1] or v.stage~="Grill" or not v.heating then return false end
    -- A reply that never came must not block flipping for the rest of this fish.
    if grillDrag.pending and elapsed-(grillDrag.pendingAt or 0)>flickStyle.pendingTimeout then grillDrag.pending=nil end
    if grillDrag.pending or elapsed<fx.flipAt+.45 or elapsed<pendingUntil then return false end
    grillDrag.workId=v.id;grillDrag.face=v.face
    grillDrag.pending=send("Alternate","Grill",{workId=v.id,expectedFace=v.face});grillDrag.pendingAt=elapsed
    return grillDrag.pending~=nil
end
function this.FlowConfirm()
    if not state or elapsed<transitionUntil then return end
    dirty=true
    local p=player();local w=p.workId and state.items[p.workId] or stationFood(flowTarget)
    if modal=="Reputation" then send("ClaimStar")
    elseif modal=="Workshop" then if fx.shopState().stage=="Built" then fx.boardPrimary() else send("BuildDeposit","Workshop") end
    elseif modal=="Menu" then if combination() then send("RegisterMenu","Board",{ingredients=mix}) end
    -- DepositBag only stores the bag; Use Depot would pick up a dish parked on the counter first.
    elseif modal=="Inventory" then pendingFlow=send("DepositBag","Depot")
    elseif modal=="Box" then transfer("Deposit")
    elseif modal=="Materials" then send("StartCooking",flowTarget)
    elseif modal=="Prepared" then pendingFlow=send("Use","Prep")
    elseif modal=="Counter" then pendingFlow=send("Use","Depot")
    elseif modal=="Grill" and w then
        -- A burnt fish cannot be sold: the primary button leads to the discard confirmation.
        if w.stage=="Grill" and w.heat and grillVerdict(w)=="Burnt" then grillDrag={};discardReturn=modal;modal="Discard"
        else send("FinishCooking","Grill",{workId=w.id}) end
    elseif modal=="Ready" and w then pendingFlow=send("Plate",flowTarget,{workId=w.id})
    elseif modal=="Ending" then fx.endingNext(false)
    elseif modal=="Summary" then send("Use","Board");modal=nil
    elseif modal=="Upgrade" then modal="Summary"
    -- Index 0 buys a new table; any other index must name a piece, or nothing is sent (never a purchase by mistake).
    elseif modal=="Placement" then if place.index==0 or place.key() then place.pending=send("PlaceTable",nil,{tableId=place.key(),col=place.col,row=place.row,rotation=place.rotation}) end
    elseif modal=="Discard" and w then send("Discard",flowTarget,{workId=w.id});modal=nil
    elseif modal=="Reset" then send("Reset");modal=nil
    elseif modal=="Result" or modal=="HarvestResult" or modal=="HarvestGate" or modal=="PlateInfo" then modal=nil end
end
function this.FlowOther()
    if not state or elapsed<transitionUntil then return end
    dirty=true
    if modal=="Reputation" or modal=="Workshop" or modal=="Site" or modal=="Market" or modal=="PlateInfo" then modal=nil
    elseif modal=="Ending" then fx.endingNext(true)
    elseif modal=="Menu" then send("Use","Board");modal=nil
    elseif modal=="HarvestGate" then harvestGateReason=nil;send("Use",flowTarget)
    elseif modal=="Inventory" then modal=nil
    elseif modal=="Book" then modal=nil
    elseif modal=="Materials" then if #((state.stations[flowTarget] or {}).loadOrder or {})>0 then send("UnloadIngredient",flowTarget) else modal=nil end
    elseif modal=="Box" then if (state.stations[flowTarget] or {}).item then transfer("Withdraw") else modal=nil end
    elseif modal=="Counter" then if place.boxes() then modal=nil else modal="Inventory";mix={Fish=0,Herb=0,Clam=0} end
    elseif modal=="Grill" then
        -- Tap alternative to the flick gesture (17 3.4 accessibility).
        local v=stationFood("Grill");if v then flipFish(v) end
    elseif modal=="Summary" then modal="Upgrade"
    elseif modal=="Upgrade" then modal="Summary"
    elseif modal=="Placement" then modal=state.metadata.period=="Closed" and "Upgrade" or nil
    elseif modal=="Discard" then modal=discardReturn;discardReturn=nil
    elseif modal=="Reset" then modal=nil
    else this.CancelWork() end
end
function this.AlternateNearest()
    local p=player();if p and p.harvest=="Fish" then send("Spear",nil,{taskId=p.taskId}) end
end
function this.CancelWork()
    if modal=="Book" then modal=nil;dirty=true;return end
    if elapsed<transitionUntil then return end
    -- Close locally at once; the server keeps the progress, so say it can be picked up again.
    local p=player();if p and p.taskId then closedTask=p.taskId;closedUntil=elapsed+2;resumeUntil=elapsed+1 end
    clearSpoon();grillDrag={};pointerId=nil;cutPoint=nil;cutPreviewId=nil;cutPreviewTask=nil;plateDrag=nil;pendingFlow=nil;lastWorkId=nil;modal=nil;flowTarget=nil;openingCommand=nil;dirty=true;send("Cancel")
end
function this.SaveGame() local p=player();if p and not p.taskId then send("Save") end end
-- Opens the confirmation only; the server performs the reset.
function this.ResetGame() local p=player();if p and not p.taskId and not panelOpen then modal="Reset" end end
-- Edit view (user request 2026-11-06): the HUD 편집 button or the B key opens the placement top view on the first
-- table whenever the restaurant is not open; the same button/key closes it. Pieces are then chosen and moved by
-- touch or by keys (place.keys).
-- HUD "평판" button (CR_Reputation): opens the reputation stars panel when the player is free.
function this.OpenReputation()
    local p=player();if not state or not p or p.taskId or panelOpen or place.menuUp then return end
    modal="Reputation";dirty=true
end
function this.EditLayout()
    if not state or elapsed<transitionUntil then return end
    if modal=="Placement" then this.FlowOther();return end
    if place.menuUp then return end
    local p=player();if panelOpen or not p or p.taskId then return end
    dirty=true
    if state.metadata.period=="Business" then actionReason=reasons.BUSINESS_OPEN;noticeUntil=elapsed+4;return end
    if not (state.layout and state.layout.grid) then actionReason=reasons.PLACEMENT_UNAVAILABLE;noticeUntil=elapsed+4;return end
    actionReason=nil;modal="Placement";place.index=nil;place.reset()
 end
-- Keys of the edit view: arrows move the cursor one cell (screen up = +z in the top view), Q next piece, F turn,
-- E confirm, B close.
function place.keyInput(cmd)
    if not state or elapsed<transitionUntil then return end
    dirty=true
    if cmd=="Next" then place.step(1);return end
    if cmd=="Confirm" then this.FlowConfirm();return end
    if cmd=="Close" then this.FlowOther();return end
    if cmd=="Up" then place.row=place.row+1 elseif cmd=="Down" then place.row=place.row-1
    elseif cmd=="Left" then place.col=place.col-1 elseif cmd=="Right" then place.col=place.col+1
    elseif cmd=="Rotate" then place.rotation=(place.rotation+90)%360 end
    place.clamp()
end
function this.DiscardWork()
    local p=player();local w=p and p.workId and state.items[p.workId] or stationFood(flowTarget)
    if w then grillDrag={};discardReturn=modal;modal="Discard";dirty=true end
end
function this.OnInput(action,edge)
    if edge~=sg.ButtonState.Press or fx.fmOn() then return end
    -- A timed cue can be skipped by a tap after skipAfter seconds (18 5절); the closing rest view is not timed.
    if cueShot and action=="Interaction" and cueUntil<math.huge and elapsed>=cueStart+cueConfig.skipAfter then updateSceneCue(true);return end
    if modal=="Placement" and place.keys and place.keys[action] then place.keyInput(place.keys[action]);return end
    if action=="StarExchange7" then this.EditLayout();return end
    if action=="Interaction" then this.UseNearest() elseif action=="Custom Interaction" then this.AlternateNearest() end
end
local function flickPointer(p,w,kind,point,pid)
    if p.taskId or p.slots[1] or w.stage~="Grill" or not w.heating then return end
    if grillDrag.workId and (grillDrag.workId~=w.id or grillDrag.face~=w.face) then grillDrag={} end
    local g=grillDrag
    if kind=="Press" then
        -- A new press always starts over, so a Release lost to an input lock cannot block later flips.
        if math.abs(point.x)>flickStyle.halfWidth or point.y<flickStyle.bottom or point.y>flickStyle.top then return end
        g.id=pid;g.workId=w.id;g.face=w.face;g.startX=point.x;g.startY=point.y;g.x=point.x;g.y=point.y;g.startAt=elapsed;g.fired=false
        return
    end
    if g.id~=pid then return end
    g.x=point.x;g.y=point.y
    local dx,dy=g.x-g.startX,g.y-g.startY
    -- One press flips at most once; a sideways drag is not a flip. If the flip is refused for now
    -- (cooldown or a pending reply) the same drag keeps trying instead of being used up.
    -- A fish or skewer flips on an upward flick; a carrot (three faces, growth mini-games) rolls on a sideways swipe.
    if w.recipeId=="HerbCarrot" then
        -- Carrot on the grate (2026-11-11): a tap rolls it to the next face; a sideways swipe still works.
        if not g.fired and math.abs(dx)>=flickStyle.distance and math.abs(dx)>=math.abs(dy)*1.2 then g.fired=flipFish(w);g.rollDir=dx>0 and 1 or -1
        elseif not g.fired and kind=="Release" and math.abs(dx)<flickStyle.distance*.5 and math.abs(dy)<flickStyle.distance*.5 then g.fired=flipFish(w);g.rollDir=1 end
    elseif not g.fired and dy>=flickStyle.distance and dy>=math.abs(dx)*.8 then g.fired=flipFish(w) end
    if kind=="Release" then g.id=nil end
end
local gestureSamples=0
function this.OnPointer(action,edge,position,pid)
    if action~="Touch" or elapsed<transitionUntil or not this.Panel or not this.Panel.rectTransform or fx.fmOn() then return end
    local kind=edge==sg.ButtonState.Press and "Press" or (edge==sg.ButtonState.Release and "Release" or (edge==sg.ButtonState.Drag and "Drag" or nil))
    if not kind then return end
    local p=player();local w=p and p.workId and state.items[p.workId]
    if p and closedTask and p.taskId==closedTask then return end
    -- Fixed map: a tap on a field pin sends the character there (fx.fixedTap); panels keep their own input below.
    if fx.fixedTap and fx.fixedTap(kind,position) then return end
    local point=this.Panel.rectTransform:ScreenToLocalPoint(position)
    local area=workArea
    local width=area.width
    local x,y=(point.x+width/2)/width,(point.y-area.bottom)/area.height
    if modal=="Ending" then fx.endingPointer(kind,x,y);return end
    if modal=="Book" then place.bookPointer(kind,point);return end
    if modal=="Inventory" then place.invPointer(kind,point,p);return end
    if modal=="Menu" and place.cardsPointer(kind,point) then return end
    if modal=="Placement" then
        -- Edit view (user request 2026-11-08): a press on a piece picks it up, a press on a cell puts the piece in
        -- hand there (place.tap); a drag only moves the piece in hand over the board.
        local grid=state.layout and state.layout.grid
        if grid and (kind=="Press" or kind=="Drag") then
            local sx,sy,left,bottom=place.board(grid)
            local col,row=math.floor((point.x-left)/sx)+1,math.floor((point.y-bottom)/sy)+1
            if col>=1 and col<=grid.cols and row>=1 and row<=grid.rows then
                if kind=="Press" then place.tap(grid,col,row) elseif place.index~=nil then place.col,place.row=col,row;place.clamp() end
                dirty=true
            end
        end
        return
    end
    if modal=="Grill" and p then
        local grilled=stationFood("Grill")
        if grilled then flickPointer(p,grilled,kind,point,pid);fx.panPointer(grilled,kind,point,pid) end
        return
    end
    if modal=="Discard" or not p or not p.taskId or (not w and not p.farming) then return end
    if w and (w.stage=="Portion" or w.stage=="Soup" or w.stage=="Wash") then
        local token=tostring(p.taskId)..":"..w.stage
        if spoonTask~=token then clearSpoon();spoonTask=token;pointerId=nil;pointerTask=p.taskId end
        if w.stage=="Portion" then
            -- Hold anywhere on the panel to pour one bowl. The server measures the pour
            -- over its own ticks and fills the bowl on release.
            if kind=="Press" then
                if portionDrag then return end
                portionDrag=pid;pointerId=pid;pointerTask=p.taskId
                send("Pointer",nil,{workId=w.id,taskId=p.taskId,x=.5,y=.5,edge="Press"})
            elseif kind=="Release" and portionDrag==pid then
                send("Pointer",nil,{workId=w.id,taskId=p.taskId,x=.5,y=.5,edge="Release"})
                portionDrag=nil;pointerId=nil
            end
            return
        end
        if kind=="Press" then
            local size=this.Panel.sizeDelta
            if spoonPreviewId==nil and math.abs(point.x)<=size.x/2 and math.abs(point.y)<=size.y/2 then spoonPreviewId=pid end
        end
        if spoonPreviewId==pid then spoonPoint={x=point.x,y=point.y};if kind=="Release" then spoonPreviewId=nil end end
    end
    if w and (w.stage=="Cut" or w.stage=="Wash" or w.stage=="Soup" or w.stage=="Plating" or w.stage=="Fry" or w.stage=="Boil") then
        local token=tostring(p.taskId)..":"..w.stage
        if cookInput.token~=token then cookInput={token=token};pointerId=nil;cutPoint=nil end
        if kind=="Press" then
            if cookInput.id~=nil or math.abs(point.x)>640 or math.abs(point.y)>360 then return end
            cookInput.id=pid;cookInput.samples=0;pointerId=pid;pointerTask=p.taskId
            if w.stage=="Cut" then cutPreviewTask=p.taskId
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
        if w.stage=="Cut" or w.stage=="Fry" or w.stage=="Boil" then sx,sy=x,y
        elseif w.stage=="Soup" then sx,sy=(point.x+640)/1280,(point.y+360)/720
        elseif w.stage=="Wash" then sx,sy=x,y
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
            if w.stage=="Cut" then cutRelease=cookInput.point end
            cookInput.id=nil;pointerId=nil;cookInput.item=nil;cookInput.patch=nil
        end
        return
    end
    if pointerTask~=p.taskId then pointerId=nil;pointerTask=p.taskId;herbReturn=nil;herbDrag={dx=0,dy=0} end
    if kind=="Press" then if pointerId~=nil or x<0 or x>1 or y<0 or y>1 then return end;pointerId=pid;dragVisual=nil;gestureSamples=0
        if p.farming and p.harvest=="Herb" then
            if herbReturn or nodeLeft(p)<=0 then pointerId=nil;return end
            herbDrag={dx=0,dy=0}
            -- Resolve the visible rotated blade; the server then judges that leaf's center (1-D tap).
            for i=#state.config.leaves,1,-1 do
                local leaf=state.config.leaves[i]
                if not p.farming.leaves[i] and herbLeafHit(x,y,leaf,i) then
                    -- A mature leaf is picked on release; a young one only shakes "not yet".
                    herbDrag.hit=i
                    if leaf.mature then herbDrag.index=i else herbShake={index=i,at=elapsed} end
                    break
                end
            end
            if not herbDrag.hit then pointerId=nil;return end
        elseif p.farming and p.harvest=="Clam" and p.farming.step=="Pop" then
            -- The popped clam answers only inside its large touch area (same ellipse as the server).
            if ((x-.42)/.19)^2+((y-.5)/.25)^2>1 then pointerId=nil;return end
        elseif w and w.stage=="Plating" then
            plateDrag=nil
            -- Match the visible artwork, then keep the grab offset throughout the drag.
            if not w.placed.herb and ((x-.78)/.085)^2+((y-.78)/.19)^2<=1 then dragVisual="herb";plateDrag={dx=.78-x,dy=.78-y}
            elseif not w.placed.fish and ((x-.2)/.23)^2+((y-.55)/.30)^2<=1 then dragVisual="fish";plateDrag={dx=.2-x,dy=.55-y} end
            if not plateDrag then pointerId=nil;return end
        end
    elseif pointerId~=pid then return end
    if p.farming and p.harvest=="Herb" then x=x+herbDrag.dx;y=y+herbDrag.dy
    elseif w and w.stage=="Plating" and plateDrag then x=x+plateDrag.dx;y=y+plateDrag.dy
    elseif p.farming and p.harvest=="Fish" then x=math.max(0,math.min(.75,x));y=math.max(0,math.min(1,y)) end
    x=math.max(-.1,math.min(1.1,x));y=math.max(-.1,math.min(1.1,y));touchX,touchY=x,y
    if kind=="Drag" and elapsed-lastSample<.04 then return end;lastSample=elapsed
    if kind=="Drag" then gestureSamples=gestureSamples+1 end
    local a=p.farming and "FarmPointer" or "Pointer"
    local function sample(k)
        if k=="Release" then this.scriptObject:Log(string.format("[CR_GESTURE] task=%s samples=%d end=%.3f,%.3f",p.taskId,gestureSamples,x,y)) end
        local sx,sy=x,y
        -- Herb taps send the tapped leaf's center on every edge, so the server judges the leaf the
        -- player saw. Clam coordinates go as they are (bubble, sweep and clam use the same space).
        if p.farming and p.harvest=="Herb" and herbDrag.hit then
            local leaf=state.config.leaves[herbDrag.hit];sx,sy=leaf.x,leaf.y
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
            local v=herbStyle[herbDrag.index];herbReturn={index=herbDrag.index,x=v.x,y=v.y,at=elapsed,remaining=nodeLeft(p),inside=true}
        elseif p.farming and p.harvest=="Clam" and p.farming.step=="Pop" then
            clamFly={task=p.taskId,at=elapsed,remaining=nodeLeft(p)}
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
            -- 1-A remainder: the face on the fire sizzles once when it turns ready and the warning rings once at h>=90.
            if oldGrill and newGrill and oldGrill.id==newGrill.id and oldGrill.face==newGrill.face and newGrill.heating and oldGrill.heat and newGrill.heat then
                local ready,_,warn=grillLimits();local f=newGrill.face or 1;local a,b=oldGrill.heat[f] or 0,newGrill.heat[f] or 0
                if a<ready and b>=ready then fx.readyAt=elapsed;sound("Sizzle",.8) end
                if a<warn and b>=warn then sound("Warning",.7) end
            end
            -- Every judged cut (the last one too, after the work is released) chops once.
            local cutId=p and (p.workId or lastWorkId)
            if cutId then
                local old,new=previous.items[cutId],s.items[cutId]
                if old and new and old.cut and new.cut and (new.cut.judged or 0)>(old.cut.judged or 0) then
                    -- Each cut sounds different on the board: head chop, belly slice, a tweezer pick per bone.
                    local step=old.cut.step or 1
                    fx.cutAt=elapsed;fx.cutScore=new.cut.lastScore;sound(step==1 and "Chop" or (step==2 and "Slice" or "Pick"),step==1 and .7 or .8)
                end
                -- Wash: a squeak each time the one stroke covers another dirt mark.
                if old and new and type(old.dirt)=="table" and type(new.dirt)=="table" then
                    local before,after=0,0
                    for i=1,math.max(#old.dirt,#new.dirt) do if (old.dirt[i] or 0)>=1 then before=before+1 end;if (new.dirt[i] or 0)>=1 then after=after+1 end end
                    if after>before then sound("Wash",.75) end
                end
            end
            -- Foam rising on the pot sounds once wherever the player is; each finished round shows a short word.
            local oldPot=previous.stations.Soup and previous.stations.Soup.itemId and previous.items[previous.stations.Soup.itemId]
            local newPot=s.stations.Soup and s.stations.Soup.itemId and s.items[s.stations.Soup.itemId]
            -- Pan (2026-11-08): each pinch of salt and each shake sounds once.
            if oldGrill and newGrill and oldGrill.id==newGrill.id and oldGrill.pan and newGrill.pan then
                if (newGrill.pan.shakes or 0)>(oldGrill.pan.shakes or 0) then fx.shakeAt=elapsed;sound("Sizzle",.35) end
            end
            -- Clam soup (2026-11-08): a boil-over rings the warning, a clam popping open pops, a ladled clam shows its word.
            if oldPot and newPot and oldPot.id==newPot.id and oldPot.soup and newPot.soup then
                if (newPot.soup.over or 0)>(oldPot.soup.over or 0) then fx.boilAt=elapsed;sound("Warning",.7) end
                if (newPot.soup.serial or 0)>(oldPot.soup.serial or 0) then fx.soupAt=elapsed;fx.soupScore=newPot.soup.lastScore end
                local openOld,openNew=0,0
                for _,cl in ipairs(oldPot.soup.clams or {}) do if cl.open then openOld=openOld+1 end end
                for _,cl in ipairs(newPot.soup.clams or {}) do if cl.open then openNew=openNew+1 end end
                if openNew>openOld then fx.clamPopAt=elapsed;sound("Pop",.85) end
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
            -- A sale no longer opens a blocking window: a short chip at the top instead (1-E, user choice).
            if sale and (not previous.metadata.lastSale or sale.orderId~=previous.metadata.lastSale.orderId) then resultId=sale.orderId;saleChip={text=string.format("%s 판매 +%d G · 만족 %d",recipes[sale.recipeId] or "",sale.revenue or 0,sale.satisfaction or 0),untilAt=elapsed+2.5};sound("Complete") end
            -- A guest whose wait ran out left unpaid (GDD V4 7.1): a short chip, like a sale.
            local gone=s.metadata.lastLeft
            if gone and (not previous.metadata.lastLeft or gone.orderId~=previous.metadata.lastLeft.orderId) then saleChip={text="손님이 기다리다 돌아갔어요 · "..(recipes[gone.recipeId] or "").." 주문",untilAt=elapsed+3};sound("Warning",.5) end
            if s.metadata.period=="Closed" and previous.metadata.period~="Closed" then modal="Summary" end
            if s.metadata.period~=previous.metadata.period then periodCue(previous.metadata.period,s.metadata.period,s.metadata.day or 1) end
        end
        if p and p.farming and modal=="HarvestGate" then modal=nil;harvestGateReason=nil end
        if p and p.workId then
            lastWorkId=p.workId;flowTarget=state.items[p.workId].location;if modal~="Discard" then modal=nil end
        elseif lastWorkId then
            local w=state.items[lastWorkId]
            if w and w.stage=="Prepared" then modal="Prepared"
            elseif w and (w.stage=="SoupReady" or w.stage=="TeaReady") and p and heldFood(p) then modal=nil;sound("Complete")
            elseif w and (w.stage=="SoupReady" or w.stage=="TeaReady" or (w.stage=="Plating" and w.placed.fish and w.placed.herb)) then modal="Ready";sound("Complete") end
            lastWorkId=nil
        end
        if modal=="Grill" and not stationFood("Grill") then modal=nil end
    end
    local good,r=pcall(json.decode,resultPayload)
    dirty=true
    if good and r.commandId then for k,v in pairs(inflight) do if v.id==r.commandId then inflight[k]=nil end end end
    if good and modal=="Opening" and openingCommand and r.commandId==openingCommand and not r.ok then modal=nil;openingCommand=nil end
    if good and modal=="HarvestGate" and not r.ok and type(r.reason)=="string" then harvestGateReason=r.reason end
    if good and grillDrag.pending and r.commandId==grillDrag.pending then grillDrag={} end
    -- A piece put down (PlaceTable accepted) leaves the hand; a refused spot keeps it in hand with the reason shown.
    if good and place.pending and r.commandId==place.pending then place.pending=nil;if r.ok then place.index=nil end end
    if good and pendingFlow and r.commandId==pendingFlow then
        if r.ok then modal=nil end
        pendingFlow=nil
    end
    -- The load that completed a board dish starts cutting at once (the server still checks menu, order and stock).
    if good and fx.autoStart and r.commandId==fx.autoStart.id then
        local key=fx.autoStart.key;fx.autoStart=nil
        if r.ok and state and state.metadata.period=="Business" and not stationFood(key) and fx.loadedFull(key) then flowTarget=key;send("StartCooking",key) end
    end
    if good and r.reason then
        notice=reasons[r.reason] or r.reason
        if not r.ok and r.commandId then actionReason=notice;noticeUntil=elapsed+6 end
    elseif good and r.ok then notice="완료";actionReason=nil end
end
-- Cell placement helpers. They mirror CRCookingRules.TableCells/PlacementOk for the preview only; the server
-- judges the command. Kept as fields of `place` because the main chunk is close to Lua's 200-local limit.
function place.cellIndex(grid,col,row) if col<1 or row<1 or col>grid.cols or row>grid.rows then return nil end;return (row-1)*grid.cols+col end
-- World centre of a table spot and its footprint size in cells (lengthwise at 0/180 degrees).
-- Edit targets (2026-11-06): index 0 = a new table, then every owned table, then the movable pieces of this Scene
-- (stations, bonfire, ingredient boxes: state.layout.movable). Anything but a table takes one cell and has no seats.
function place.list()
    local list={};for _,key in ipairs(state.metadata.tableIds) do list[#list+1]=key end
    local movable=state.layout and state.layout.movable or {}
    for _,key in ipairs(state.config.movable or {}) do if movable[key] and state.stations[key] then list[#list+1]=key end end
    return list
end
function place.key() return place.list()[place.index] end
function place.single(key) return key~=nil and key:match("^Table%d*$")==nil end
function place.boxes() for _,st in pairs(state.stations) do if st.kind=="Box" then return true end end;return false end
-- Storage window (user request 2026-11-08): the Depot bin and the bag as two rows of slots in the panel.
-- Drag a slot onto the other row to move that whole stack (bag room permitting); tap a Depot slot to carry one.
-- Slots are runtime clones: CR_Cell (slot plate), CR_OrderBadge1 (icon atlas 1 fish, 2 herb, 3 clam), CR_Hint (text).
-- Six ingredient slots since the growth slice (carrot, mushroom, rice); icons 9-11 live on the 4x4 icon atlas.
-- Free slot order (user request 2026-11-08, reference screen: two rows of slots with icon + count badge): the kind in each
-- slot follows metadata.binOrder / participant.bagOrder (ArrangeSlot); an empty slot stays empty.
place.inv={rows={},labels={},slots=6,icon={Fish=1,Herb=2,Clam=3,Carrot=9,Mushroom=10,Rice=11},slotX={-325,-195,-65,65,195,325},rowY={Bin=70,Bag=-120},w=122,h=150}
function place.invClone(source)
    local made,copy=pcall(function() local c=this.serviceApi.uiService:Instantiate(source);if c then c:SetParent(this.Panel,sg.Vector3.New(0,0,0)) end;return c end)
    return made and copy or nil
end
function place.invText()
    local c=graphics.CR_Hint and place.invClone(graphics.CR_Hint);if not c then return nil end
    local okRaw,raw=c:GetComponentByType(typeof(sg.UI.RawImage));if okRaw and raw then raw.color=sg.Color.New(1,1,1,0) end
    local child=c:GetChild(0);local okText,label=false,nil
    if child then okText,label=child:GetComponentByType(typeof(sg.TextMeshProUGUI)) end
    return {ref=c,label=okText and label or nil}
end
function place.invBuild()
    local v=place.inv;if v.built or v.failed then return v.built==true end
    local cell=place.tiles[1] and place.tiles[1].ref;local badge=graphics.CR_OrderBadge1
    if not cell or not badge or not graphics.CR_Hint or not this.Panel then v.failed=true;this.scriptObject:Log("[CR_INV] slot templates missing");return false end
    -- One clone set per slot index: the kind shown in a slot follows the saved order.
    for _,row in ipairs({"Bin","Bag"}) do
        v.rows[row]={}
        for i=1,v.slots do
            local bg,icon,count=place.invClone(cell),place.invClone(badge),place.invText()
            if not bg or not icon or not count then v.failed=true;this.scriptObject:Log("[CR_INV] slot clone failed");return false end
            local _,bgRaw=bg:GetComponentByType(typeof(sg.UI.RawImage));local _,iconRaw=icon:GetComponentByType(typeof(sg.UI.RawImage))
            if iconRaw and fx.iconTexture then iconRaw.texture=fx.iconTexture end
            v.rows[row][i]={bg=bg,bgRaw=bgRaw,icon=icon,iconRaw=iconRaw,count=count}
        end
        v.labels[row]=place.invText()
    end
    v.ghost=place.invClone(badge);if v.ghost then local _,raw=v.ghost:GetComponentByType(typeof(sg.UI.RawImage));v.ghostRaw=raw;if raw and fx.iconTexture then raw.texture=fx.iconTexture end end
    v.built=true;this.scriptObject:Log("[CR_INV] slots ready text="..tostring(v.labels.Bin and v.labels.Bin.label~=nil))
    return true
end
local function invIcon(raw,item,alpha) if raw then local k=(place.inv.icon[item] or 1)-1;raw.uvRect=sg.Rect.New((k%4)/4,.75-math.floor(k/4)*.25,.25,.25);raw.color=sg.Color.New(1,1,1,alpha) end end
-- Slot order of a row: the Depot bin order lives in metadata.binOrder, the bag order on the participant; both are six
-- entries of an ingredient kind or false (empty). Mirrors CRCookingRules.NormalizeOrder for saves without them.
function place.invOrder(row,p)
    local src=row=="Bin" and state.metadata.binOrder or (p and p.bagOrder)
    local out,seen={},{}
    for i=1,place.inv.slots do local k=type(src)=="table" and src[i] or nil;if type(k)=="string" and not seen[k] then out[i]=k;seen[k]=true else out[i]=false end end
    for _,k in ipairs((state.config or {}).itemOrder or {"Fish","Clam","Herb","Carrot","Mushroom","Rice"}) do
        if not seen[k] then for i=1,place.inv.slots do if out[i]==false then out[i]=k;seen[k]=true;break end end end
    end
    return out
end
function place.invDraw(open,bin,bag,p)
    local v=place.inv
    if not open then
        if v.built then
            for _,slots in pairs(v.rows) do for _,s in pairs(slots) do s.bg:SetActive(false);s.icon:SetActive(false);s.count.ref:SetActive(false) end end
            for _,l in pairs(v.labels) do l.ref:SetActive(false) end
            if v.ghost then v.ghost:SetActive(false) end
        end
        v.drag=nil;return
    end
    if not place.invBuild() then return end
    -- The text template (CR_Hint) keeps its bottom anchor inside the panel: lift it by half the panel height.
    local lift=this.Panel.sizeDelta.y/2
    for row,slots in pairs(v.rows) do
        local stock=row=="Bin" and bin or bag;local y=v.rowY[row];local order=place.invOrder(row,p)
        for i=1,v.slots do
            local s=slots[i];local item=order[i];local n=item and (stock[item] or 0) or 0;local x=v.slotX[i]
            local held=v.drag~=nil and item~=false and v.drag.row==row and v.drag.item==item
            local target=v.drag~=nil and v.drag.moved==true and v.drag.overRow==row and v.drag.overSlot==i
            s.bg:SetActive(true);s.bg.anchoredPosition=sg.Vector2.New(x,y);s.bg.sizeDelta=sg.Vector2.New(v.w,v.h)
            if s.bgRaw then local c=row=="Bin" and {.84,.7,.5} or {.72,.86,.66};if target then c={.96,.86,.46} end;s.bgRaw.color=sg.Color.New(c[1],c[2],c[3],held and .5 or .95) end
            s.icon:SetActive(item~=false and n>0)
            if item then s.icon.anchoredPosition=sg.Vector2.New(x,y+14);s.icon.sizeDelta=sg.Vector2.New(88,88);invIcon(s.iconRaw,item,held and .35 or 1) end
            -- Count badge at the slot's lower right (reference screen 2026-11-08): the number only, none on an empty slot.
            s.count.ref:SetActive(n>0);s.count.ref.anchoredPosition=sg.Vector2.New(x+34,y-50+lift);s.count.ref.sizeDelta=sg.Vector2.New(54,36)
            if s.count.label then txt(s.count.label,"<b>"..math.floor(n+.5).."</b>") end
        end
        local l=v.labels[row]
        if l then l.ref:SetActive(true);l.ref.anchoredPosition=sg.Vector2.New(-430,y+lift);l.ref.sizeDelta=sg.Vector2.New(140,60);if l.label then txt(l.label,row=="Bin" and "창고" or "가방") end end
    end
    local d=v.drag
    if v.ghost then
        v.ghost:SetActive(d~=nil and d.moved==true)
        if d and d.moved then v.ghost.anchoredPosition=sg.Vector2.New(d.x,d.y);v.ghost.sizeDelta=sg.Vector2.New(110,110);invIcon(v.ghostRaw,d.item,.9) end
    end
end
-- Press on a slot with stock starts a drag. A release on another slot of the same row moves the kind there (ArrangeSlot,
-- swapping with whatever was there); a release on the other row moves the stack (Transfer); a release without moving on a
-- Depot slot carries one of that ingredient (TakeIngredient) and closes the window.
function place.invPointer(kind,point,p)
    local v=place.inv;if not v.built or not p then return end
    local function slotAt(px,py)
        for row,y in pairs(v.rowY) do
            if math.abs(py-y)<=v.h/2+30 and math.abs(px)<=430 then
                for i=1,v.slots do if math.abs(px-v.slotX[i])<=65 then return row,i end end
                return row,nil
            end
        end
    end
    if kind=="Press" then
        v.drag=nil
        local row,i=slotAt(point.x,point.y)
        if row and i then
            local item=place.invOrder(row,p)[i];local stock=row=="Bin" and state.metadata.bin or p.bag
            if item and (stock[item] or 0)>0 then v.drag={row=row,slot=i,item=item,x=point.x,y=point.y,sx=point.x,sy=point.y} end
        end
    elseif v.drag then
        local d=v.drag;d.x,d.y=point.x,point.y
        if math.abs(point.x-d.sx)+math.abs(point.y-d.sy)>24 then d.moved=true end
        d.overRow,d.overSlot=slotAt(point.x,point.y)
        if kind=="Release" then
            v.drag=nil
            local target,slot=d.overRow,d.overSlot
            if not d.moved then
                if d.row=="Bin" then send("TakeIngredient","Depot",{item=d.item});if not p.carry and not heldFood(p) then modal=nil end end
            elseif target==d.row then
                if slot and slot~=d.slot then send("ArrangeSlot",nil,{scope=d.row,item=d.item,slot=slot}) end
            elseif target then
                local n=d.row=="Bin" and (state.metadata.bin[d.item] or 0) or (p.bag[d.item] or 0)
                if d.row=="Bin" then n=math.min(n,((state.config or {}).bagCapacity or 12)+(((state.metadata.rep or {}).perks or {}).bag or 0)-fx.bagCount(p)) end
                if n>0 then send("Transfer","Depot",{item=d.item,quantity=n,direction=d.row=="Bin" and "Withdraw" or "Deposit"})
                else actionReason=reasons.BAG_FULL;noticeUntil=elapsed+3 end
            end
        end
    end
    dirty=true
end
-- Menu board cards (user request 2026-11-08, reference: daily menu cards): one card per dish with its picture, the
-- ingredients one serving needs (outline icons) and how many the Depot holds. Tapping a card registers that dish.
-- Runtime clones like the storage slots: CR_Cell (card plate), CR_OrderBadge1 (icon), CR_Hint (text).
-- Four dishes since the seafood soup (2026-11-08): cards are centred around mid (2.5).
-- Two rows of four cards since the growth slice (seven dishes); the icon atlas is 4x4 (new dishes 12-14).
place.cards={list={},ids={},w=205,h=215,y=95,y2=-140,gap=220,mid=2.5,dish={HerbGrilledFish=4,ClamSoup=8,HerbTea=6,SeafoodSoup=7,HerbCarrot=12,MushroomSkewer=13,MushroomRice=14},icon={Fish=1,Herb=2,Clam=3,Carrot=9,Mushroom=10,Rice=11}}
function place.cardIcon(raw,index,alpha) if raw then local k=index-1;raw.uvRect=sg.Rect.New((k%4)/4,.75-math.floor(k/4)*.25,.25,.25);raw.color=sg.Color.New(1,1,1,alpha) end end
function place.cardAt(i) local v=place.cards;local col,row=(i-1)%4+1,math.floor((i-1)/4);return (col-v.mid)*v.gap,row==0 and v.y or v.y2 end
function place.cardsBuild()
    local v=place.cards;if v.built or v.failed then return v.built==true end
    local cell=place.tiles[1] and place.tiles[1].ref;local badge=graphics.CR_OrderBadge1
    if not cell or not badge or not graphics.CR_Hint or not this.Panel then v.failed=true;this.scriptObject:Log("[CR_MENU] card templates missing");return false end
    for i=1,8 do
        local c={bg=place.invClone(cell),dish=place.invClone(badge),name=place.invText(),note=place.invText(),parts={}}
        for j=1,4 do c.parts[j]={icon=place.invClone(badge),count=place.invText()} end
        local ok=c.bg and c.dish and c.name and c.note
        for _,part in ipairs(c.parts) do ok=ok and part.icon and part.count end
        if not ok then v.failed=true;this.scriptObject:Log("[CR_MENU] card clone failed");return false end
        local _,bgRaw=c.bg:GetComponentByType(typeof(sg.UI.RawImage));c.bgRaw=bgRaw
        local _,dishRaw=c.dish:GetComponentByType(typeof(sg.UI.RawImage));c.dishRaw=dishRaw
        if dishRaw and fx.iconTexture then dishRaw.texture=fx.iconTexture end
        for _,part in ipairs(c.parts) do local _,raw=part.icon:GetComponentByType(typeof(sg.UI.RawImage));part.raw=raw;if raw and fx.iconTexture then raw.texture=fx.iconTexture end end
        v.list[i]=c
    end
    v.built=true;this.scriptObject:Log("[CR_MENU] cards ready atlas="..tostring(fx.iconTexture~=nil))
    return true
end
function place.cardsDraw(open)
    local v=place.cards
    if not open then
        if v.built then for _,c in ipairs(v.list) do c.bg:SetActive(false);c.dish:SetActive(false);c.name.ref:SetActive(false);c.note.ref:SetActive(false);for _,part in ipairs(c.parts) do part.icon:SetActive(false);part.count.ref:SetActive(false) end end end
        return
    end
    if not state or not place.cardsBuild() then return end
    local cfg=state.config or {};local m=state.metadata;local bin=m.bin or {}
    -- Text clones keep CR_Hint's bottom anchor inside the panel: lift them by half the panel height.
    local lift=this.Panel.sizeDelta.y/2
    for i,c in ipairs(v.list) do
        local id2=(cfg.menuOrder or {})[i];local r=id2 and (cfg.recipes or {})[id2] or nil
        v.ids[i]=r and id2 or nil
        c.bg:SetActive(r~=nil);c.dish:SetActive(r~=nil);c.name.ref:SetActive(r~=nil);c.note.ref:SetActive(r~=nil)
        local parts={};for _,k in ipairs(cfg.itemOrder or {"Fish","Clam","Herb"}) do if r and (r.needs or {})[k] then parts[#parts+1]=k end end
        local x,y=place.cardAt(i)
        if r then
            -- x,y: card centre (two rows of four).
            local locked=r.unlockStar~=nil and not ((((m.rep or {}).perks or {}).recipes or {})[id2]);local reg=m.registered and m.registered[id2]
            local can=nil;for k,n in pairs(r.needs or {}) do local each=math.floor((bin[k] or 0)/n);can=can and math.min(can,each) or each end
            c.bg.anchoredPosition=sg.Vector2.New(x,y);c.bg.sizeDelta=sg.Vector2.New(v.w,v.h)
            if c.bgRaw then local col=reg and {.72,.86,.66} or (locked and {.72,.7,.66} or {.98,.9,.74});c.bgRaw.color=sg.Color.New(col[1],col[2],col[3],.97) end
            c.dish.anchoredPosition=sg.Vector2.New(x,y+42);c.dish.sizeDelta=sg.Vector2.New(136,136);place.cardIcon(c.dishRaw,v.dish[id2] or 4,locked and .45 or 1)
            c.name.ref.anchoredPosition=sg.Vector2.New(x,y+v.h/2-24+lift);c.name.ref.sizeDelta=sg.Vector2.New(v.w,36);txt(c.name.label,"<b>"..(recipes[id2] or r.name or id2).."</b>")
            c.note.ref.anchoredPosition=sg.Vector2.New(x,y-v.h/2+18+lift);c.note.ref.sizeDelta=sg.Vector2.New(v.w,32)
            txt(c.note.label,locked and ("평판 ★"..(r.unlockStar or 2).." 보상") or (reg and "등록됨" or ((can or 0)>0 and ("눌러서 등록 · "..can.."인분") or "재료 부족")))
        end
        for j,part in ipairs(c.parts) do
            local k=parts[j];part.icon:SetActive(k~=nil);part.count.ref:SetActive(k~=nil)
            if k then
                local wide=#parts>2;local px,py=x+(j-(#parts+1)/2)*(wide and 48 or 90),y-48
                part.icon.anchoredPosition=sg.Vector2.New(px,py);part.icon.sizeDelta=sg.Vector2.New(wide and 44 or 72,wide and 44 or 72);place.cardIcon(part.raw,v.icon[k] or 1,1)
                part.count.ref.anchoredPosition=sg.Vector2.New(px,py-40+lift);part.count.ref.sizeDelta=sg.Vector2.New(90,30)
                local have,need=math.floor((bin[k] or 0)+.5),math.floor(r.needs[k]+.5)
                txt(part.count.label,have>=need and (have.." / "..need) or ("<color=#c0392b>"..have.." / "..need.."</color>"))
            end
        end
    end
end
-- A release on a card registers that dish (mix = its needs); the server keeps every check (slots, unlock, stock).
function place.cardsPointer(kind,point)
    local v=place.cards;if kind~="Release" or not v.built or not state then return false end
    for i,id2 in pairs(v.ids) do
        local cx,cy=place.cardAt(i)
        if math.abs(point.x-cx)<=v.w/2 and math.abs(point.y-cy)<=v.h/2 then
            local r=((state.config or {}).recipes or {})[id2]
            if r and not (state.metadata.registered or {})[id2] then
                local ing={};for k,n in pairs(r.needs or {}) do ing[k]=n end
                send("RegisterMenu","Board",{ingredients=ing})
            end
            dirty=true;return true
        end
    end
    return false
end
-- Book window (user request 2026-11-09): the book button (CR_Book, left of the edit button) opens one window with three
-- tabs: guide (day flow + Scene screenshots), inventory (everything the player holds) and reputation (stars) with the
-- recipe list. Display only: no server command. Layout follows the user's reference (Cozy GUI Pack "Equipment" window):
-- tabs on top (blue = open), a left info column (ribbon + framed summary), a vertical divider and a right area with a
-- pill row on top and brown item slots below, a red round close button. Pieces are runtime clones of Scene templates:
-- CR_BookPanel (Fit_CR_BookPanel.png, 1000x540), CR_BookKit (Fit_CR_BookKit.png 1024x1024 atlas cut by uvRect),
-- CR_Cell (plate), CR_OrderBadge1 (icon atlas), CR_Hint(Clone) (text) and CR_GuideShot1..6 (optional). Art is Cozy GUI Pack only (no hand-drawn pieces).
-- Reputation (user choice 2026-11-09): points = cumulative sales + regular-guest affinity x affinityWeight; stars are the
-- thresholds reached. The server still unlocks recipes by day only (unlockDay); the list shows both.
place.book={tab=1,topic=1,all={},tabs={"인벤토리","평판·레시피","가이드"},starCount=5,thresholds={0,150,400,800,1400},affinityWeight=15,
    items={"Fish","Herb","Clam"},itemIcon={Fish=1,Herb=2,Clam=3},
    panelY=-5,tabX=-340,tabStep=210,tabY=294,closeX=470,closeY=278,chipY=200,chipX=-54,chipStep=92,
    leftX=-310,rightX=180,gridX={-40,70,180,290,400},gridY={100,-20,-140},
    kit={tabOff={0,0,256,132},tabOn={256,0,256,132},close={512,0,128,128},banner={660,0,326,75},slot={0,170,160,160},slotCream={170,170,160,160},pill={440,170,425,65},sepV={990,90,12,420},frame={0,350,292,435},
        pin={320,350,128,128},badge={460,350,128,128},iconGuide={600,350,128,128},iconInv={740,350,128,128},iconRep={620,500,128,128}},
    tabIcons={"iconInv","iconRep","iconGuide"},
    topics={
        {name="흐름",title="하루의 흐름",body="낮 · 채집  생선·허브·조개를 모아 가방에 담아요\n보관함  식당 보관함에 재료를 넣어요\n메뉴판  오늘 팔 메뉴를 골라요\n밤 · 영업  주문에 맞춰 조리하고 서빙해요\n마감  하루 정산을 보고 다음 날 낮으로"},
        {name="채집",title="채집하기",body="낮에 채집 지점 가까이에서 상호작용 버튼을 눌러요\n조개 · 모래를 쓸고 튀어나온 조개를 톡\n허브 · 잘 자란 잎만 톡 (어린잎은 그대로)\n가방이 차면 식당 보관함에 넣어요"},
        {name="낚시",title="작살 낚시",body="물가 낚시 지점에서 작살 낚시가 시작돼요\n그림자를 따라 드래그로 조준해요\n작살 찌르기 버튼을 누르면 작살이 날아가요\n작살이 도착할 때 판정되니 그림자를 잘 봐요"},
        {name="요리",title="요리하기",body="생선구이 · 손질 → 굽기(뒤집기) → 접시 담기\n조개 수프 · 세척 → 젓기 → 그릇에 나누기\n허브차 · 허브를 넣고 우려서 제때 건지기\n솜씨가 좋을수록 만족도와 팁이 올라가요"},
        {name="개업",title="레스토랑 개업",body="메뉴판에서 오늘 팔 메뉴를 등록해요\n밤 영업 시작을 누르면 가게가 문을 열어요\n손님이 의자에 앉으면 주문이 떠요\n완성한 음식을 그 손님에게 서빙하면 매출이 쌓여요"},
        {name="낮밤",title="낮과 밤",body="낮 · 채집과 준비, 밤 · 영업\n영업 마감 뒤에는 하루 정산을 확인해요\n영업 중에는 배치를 바꿀 수 없어요\n낮에 편집 버튼으로 의자와 설비를 옮겨요"}
    }}
function place.bookBuild()
    local v=place.book;if v.built or v.failed then return v.built==true end
    local cell=place.tiles[1] and place.tiles[1].ref;local badge=graphics.CR_OrderBadge1
    if not cell or not badge or not graphics["CR_Hint(Clone)"] or not this.Panel or not graphics.CR_BookPanel or not graphics.CR_BookKit then v.failed=true;this.scriptObject:Log("[CR_BOOK] templates missing");return false end
    local function add(ref) if ref then v.all[#v.all+1]=ref end;return ref end
    local function raw(c) if not c then return nil end;local _,r=c:GetComponentByType(typeof(sg.UI.RawImage));return r end
    local function plate() local c=add(place.invClone(cell));if not c then return nil end;return {ref=c,raw=raw(c)} end
    local function kit() local c=add(place.invClone(graphics.CR_BookKit));if not c then return nil end;return {ref=c,raw=raw(c)} end
    local function label() local c=add(place.invClone(graphics["CR_Hint(Clone)"]));if not c then return nil end;local r=raw(c);if r then r.color=sg.Color.New(1,1,1,0) end;local child=c:GetChild(0);local ok,l=false,nil;if child then ok,l=child:GetComponentByType(typeof(sg.TextMeshProUGUI)) end;return {ref=c,label=ok and l or nil} end
    local function icon() local c=add(place.invClone(badge));if not c then return nil end;local r=raw(c);if r and fx.iconTexture then r.texture=fx.iconTexture end;return {ref=c,raw=r} end
    local function star() return kit() end
    -- Draw order = creation order: tabs first so the panel edge covers their feet, then the panel, then the contents.
    v.tabBtn={};for i=1,#v.tabs do v.tabBtn[i]={bg=kit(),text=label(),icon=kit()} end
    v.panel=add(place.invClone(graphics.CR_BookPanel))
    v.closeBtn=kit();v.pin=kit();v.banner=kit();v.bannerText=label();v.badge=kit();v.badgeText=label();v.frame=kit();v.sep=kit();v.pill=kit()
    v.leftText=label();v.leftStar=star()
    v.chip={};for i=1,#v.topics do v.chip[i]={bg=plate(),text=label()} end
    v.guideText=label()
    v.shots={};for i=1,#v.topics do local src=graphics["CR_GuideShot"..i];if src then v.shots[i]=add(place.invClone(src)) end end
    -- 5 x 3 slots like the reference: columns 1-3 hold items (bag / Depot / dishes rows, or the recipes in row 1) with an
    -- icon, a count line and a note line; columns 4-5 are empty brown slots. Index = (row-1)*5+col.
    v.slots={};for i=1,15 do local col=(i-1)%5+1;local full=col<=3;v.slots[i]={bg=kit(),icon=full and icon() or nil,count=full and label() or nil,note=full and label() or nil,full=full} end
    v.starImg={};for i=1,v.starCount do v.starImg[i]=star() end
    v.repHeader=label()
    local function good(t,...) if not t then return false end;for _,k in ipairs({...}) do if not t[k] then return false end end;return true end
    local ok=v.panel and good(v.closeBtn,"raw") and good(v.pin,"raw") and good(v.banner,"raw") and v.bannerText and good(v.badge,"raw") and v.badgeText and good(v.frame,"raw") and good(v.sep,"raw") and good(v.pill,"raw") and v.leftText and v.guideText and v.repHeader
    for _,t in ipairs(v.tabBtn) do ok=ok and good(t,"bg","text","icon") and t.bg.raw and t.icon.raw end
    for _,t in ipairs(v.chip) do ok=ok and good(t,"bg","text") end
    for _,t in ipairs(v.slots) do ok=ok and good(t,"bg") and t.bg.raw and (not t.full or good(t,"icon","count","note")) end
    for _,r in ipairs(v.all) do r:SetActive(false) end
    if not ok then v.failed=true;this.scriptObject:Log("[CR_BOOK] clone failed");return false end
    v.built=true;this.scriptObject:Log("[CR_BOOK] ready stars="..tostring(v.leftStar~=nil).." shots="..tostring(#v.shots))
    return true
end
-- Text clones are centred (CR_Hint(Clone): centre anchor, middle/centre alignment, fixed size 22, no auto size).
function place.bookText(t,x,y,w,h,s)
    t.ref:SetActive(true);t.ref.anchoredPosition=sg.Vector2.New(x,y);t.ref.sizeDelta=sg.Vector2.New(w,h);txt(t.label,s)
end
function place.bookPlate(t,x,y,w,h,c,a)
    t.ref:SetActive(true);t.ref.anchoredPosition=sg.Vector2.New(x,y);t.ref.sizeDelta=sg.Vector2.New(w,h)
    if t.raw then t.raw.color=sg.Color.New(c[1],c[2],c[3],a or .96) end
end
-- A piece of the kit atlas (1024x1024, pixel rect from the top-left) at a spot; tint is white unless given.
function place.bookKit(t,name,x,y,w,h,tint)
    local r=place.book.kit[name];t.ref:SetActive(true);t.ref.anchoredPosition=sg.Vector2.New(x,y);t.ref.sizeDelta=sg.Vector2.New(w,h)
    t.raw.uvRect=sg.Rect.New(r[1]/1024,1-(r[2]+r[4])/1024,r[3]/1024,r[4]/1024)
    t.raw.color=tint and sg.Color.New(tint[1],tint[2],tint[3],1) or sg.Color.New(1,1,1,1)
end
function place.bookIcon(t,index,x,y,size,alpha)
    t.ref:SetActive(true);t.ref.anchoredPosition=sg.Vector2.New(x,y);t.ref.sizeDelta=sg.Vector2.New(size,size);place.cardIcon(t.raw,index,alpha or 1)
end
-- Stars are the Cozy star icon of the kit; empty ones are the same icon tinted dark.
function place.bookStar(t,filled,x,y,size) place.bookKit(t,"iconRep",x,y,size,size,filled and nil or {.45,.4,.38}) end
function place.bookReputation(m)
    local v=place.book;local points=math.floor((m.revenue or 0)+(m.affinity or 0)*v.affinityWeight)
    local stars=0;for i,need in ipairs(v.thresholds) do if points>=need then stars=i end end
    return points,stars,v.thresholds[stars+1]
end
-- One slot of the 3 x 3 grid: filled slots are cream with a bright icon, empty ones stay brown with a dim icon.
function place.bookSlot(s,col,row,index,n,name,note,tint)
    local x,y=place.book.gridX[col],place.book.gridY[row]
    place.bookKit(s.bg,n>0 and "slotCream" or "slot",x,y,100,100,n>0 and tint or nil)
    place.bookIcon(s.icon,index,x,y+10,56,n>0 and 1 or .3)
    place.bookText(s.count,x,y-34,100,26,n>0 and name or ("<color=#f6e3c6>"..name.."</color>"))
    if note then place.bookText(s.note,x,y-64,120,26,note) end
end
-- An empty brown slot (columns 4-5, and unused cells).
function place.bookEmpty(s,col,row)
    place.bookKit(s.bg,"slot",place.book.gridX[col],place.book.gridY[row],100,100)
end
function place.bookDraw(open)
    local v=place.book
    if not open then
        if v.shown then for _,r in ipairs(v.all) do r:SetActive(false) end;v.shown=false;v.sig=nil end
        return
    end
    if not state or not place.bookBuild() then return end
    local m=state.metadata;local p=player();local cfg=state.config or {};local bag=p and p.bag or {};local bin=m.bin or {}
    local food=p and heldFood(p);local parked=stationFood("Depot")
    local sig=table.concat({v.tab,v.topic,m.day or 0,m.coins or 0,m.revenue or 0,m.affinity or 0,bag.Fish or 0,bag.Herb or 0,bag.Clam or 0,bin.Fish or 0,bin.Herb or 0,bin.Clam or 0,tostring(p and p.carry),tostring(food~=nil),tostring(parked~=nil)},"|")
    if v.shown and v.sig==sig then return end
    v.shown=true;v.sig=sig
    for _,r in ipairs(v.all) do r:SetActive(false) end
    for i,t in ipairs(v.tabBtn) do
        local on=v.tab==i;local x=v.tabX+(i-1)*v.tabStep
        -- Icon and label share one centre line inside the visible part of the tab (above the panel edge), icon left of the label.
        local cy=on and v.tabY+12 or v.tabY+8
        place.bookKit(t.bg,on and "tabOn" or "tabOff",x,on and v.tabY+4 or v.tabY,200,on and 82 or 74)
        place.bookKit(t.icon,v.tabIcons[i],x-64,cy,40,40)
        place.bookText(t.text,x+18,cy,124,44,"<size=20>"..(on and ("<b>"..v.tabs[i].."</b>") or v.tabs[i]).."</size>")
    end
    v.panel:SetActive(true);v.panel.anchoredPosition=sg.Vector2.New(0,v.panelY);v.panel.sizeDelta=sg.Vector2.New(1000,540)
    place.bookKit(v.closeBtn,"close",v.closeX,v.closeY,70,80)
    -- The pin holds the panel's top-left corner, left of the first tab (not over its icon).
    place.bookKit(v.pin,"pin",-492,284,52,52)
    -- Left info column and the divider, shared by all tabs.
    place.bookKit(v.frame,"frame",v.leftX,-55,300,400)
    place.bookKit(v.sep,"sepV",-135,-40,10,420)
    place.bookKit(v.banner,"banner",v.leftX,200,300,64)
    local names=cfg.items or {}
    local points,stars,nextNeed=place.bookReputation(m)
    -- Level badge of the reference = the restaurant's star count.
    place.bookKit(v.badge,"badge",-440,204,76,76)
    place.bookText(v.badgeText,-440,214,60,36,"<size=26><b>"..stars.."</b></size>")
    if v.tab==3 then
        local t=v.topics[v.topic]
        place.bookText(v.bannerText,v.leftX+22,200,230,44,"<b>하루의 흐름</b>")
        place.bookText(v.leftText,v.leftX,-55,270,370,"<size=22>"..v.topics[1].body.."</size>")
        place.bookKit(v.pill,"pill",v.rightX,v.chipY,570,56)
        for i,c in ipairs(v.chip) do
            local on=v.topic==i;local x=v.chipX+(i-1)*v.chipStep
            place.bookPlate(c.bg,x,v.chipY,86,40,on and {1,.88,.6} or {.86,.78,.68},on and 1 or .85)
            place.bookText(c.text,x,v.chipY,86,40,on and ("<b>"..v.topics[i].name.."</b>") or v.topics[i].name)
        end
        local shot=v.shots[v.topic]
        local body=string.format("<size=28><b>%s</b></size>\n\n<size=23>%s</size>",t.title,t.body)
        if shot then
            shot:SetActive(true);shot.anchoredPosition=sg.Vector2.New(30,35);shot.sizeDelta=sg.Vector2.New(300,169)
            place.bookText(v.guideText,330,35,250,320,body)
        else place.bookText(v.guideText,v.rightX,20,540,320,body) end
    elseif v.tab==1 then
        local hand=food and foodName(food) or (p and p.carry and (names[p.carry] or p.carry)) or "없음"
        local cap=cfg.bagCapacity or 12;local used=(bag.Fish or 0)+(bag.Herb or 0)+(bag.Clam or 0)
        place.bookText(v.bannerText,v.leftX+22,200,230,44,"<b>내 소지품</b>")
        place.bookText(v.leftText,v.leftX,-55,270,370,string.format("<size=26><b>%d G</b></size>\n식당 돈\n\n<size=22>손에 든 것\n<b>%s</b>\n\n보관해 둔 음식\n<b>%s</b>\n\n가방 %d / %d</size>",m.coins or 0,hand,parked and foodName(parked) or "없음",math.floor(used+.5),cap))
        place.bookKit(v.pill,"pill",v.rightX,v.chipY,570,56)
        place.bookText(v.repHeader,v.rightX,v.chipY,540,40,"<size=24><b>가방 · 보관함 · 음식</b></size>")
        local tints={{.86,.96,.8},{1,.94,.82}}
        for row=1,2 do
            local stock=row==1 and bag or bin
            for c,k in ipairs(v.items) do
                local n=math.floor((stock[k] or 0)+.5)
                place.bookSlot(v.slots[(row-1)*5+c],c,row,v.itemIcon[k],n,(names[k] or k).." "..n,row==1 and "가방" or "보관함",tints[row])
            end
        end
        -- Dishes row: the dish in hand and the dish parked on the counter.
        local dishes={food,parked}
        for c=1,3 do
            local d=dishes[c];local id2=d and d.recipeId
            place.bookSlot(v.slots[10+c],c,3,place.cards.dish[id2] or 4,d and 1 or 0,d and foodName(d) or (c==1 and "손" or (c==2 and "카운터" or "비어 있음")),c==1 and "손에 든 음식" or (c==2 and "보관 중" or nil),{1,.94,.82})
        end
        for row=1,3 do for c=4,5 do place.bookEmpty(v.slots[(row-1)*5+c],c,row) end end
    else
        place.bookText(v.bannerText,v.leftX+22,200,230,44,"<b>식당 평판</b>")
        if v.leftStar then place.bookStar(v.leftStar,true,v.leftX,95,120) end
        place.bookText(v.leftText,v.leftX,-65,270,300,string.format("<size=28><b>별 %d개 / %d개</b></size>\n\n<size=22>누적 매출 %d G\n단골 호감도 %d × %d\n= %d점\n\n%s</size>",stars,v.starCount,m.revenue or 0,m.affinity or 0,v.affinityWeight,points,nextNeed and ("다음 별까지 "..(nextNeed-points).."점") or "최고 평판이에요"))
        place.bookKit(v.pill,"pill",v.rightX,v.chipY,570,56)
        for i,s in ipairs(v.starImg) do if s then place.bookStar(s,i<=stars,v.rightX+(i-3)*80,v.chipY,46) end end
        -- Recipes fill row 1; every other cell stays an empty brown slot (new menus open as stars and days pass).
        for row=1,3 do for c=1,5 do
            local id2=row==1 and c<=3 and (cfg.menuOrder or {})[c] or nil;local r=id2 and (cfg.recipes or {})[id2] or nil
            if r then
                local day=r.unlockDay or 1;local locked=day>(m.day or 1)
                place.bookSlot(v.slots[c],c,1,place.cards.dish[id2] or 4,locked and 0 or 1,"<b>"..(recipes[id2] or r.name or id2).."</b>",locked and ("<size=18><color=#a05a2c>별 "..math.max(1,day).."개 · "..day.."일차</color></size>") or "<size=18><color=#3a7d2c><b>열림</b></color></size>",{1,.94,.82})
            else place.bookEmpty(v.slots[(row-1)*5+c],c,row) end
        end end
    end
end
-- Tabs sit above the panel, the guide topics in the pill row; a release on one selects it. The red button closes.
function place.bookPointer(kind,point)
    -- The tap that opened the window also arrives here (its release lands on the book button, next to the close
    -- button): only a press made after the window is open arms the following release.
    local v=place.book;if not v.built then return end
    if kind=="Press" then v.armed=true;return end
    if kind~="Release" or not v.armed then return end
    v.armed=false
    if math.abs(point.x-v.closeX)<=44 and math.abs(point.y-v.closeY)<=50 then modal=nil;dirty=true;return end
    if math.abs(point.y-v.tabY)<=40 then
        for i=1,#v.tabs do if math.abs(point.x-(v.tabX+(i-1)*v.tabStep))<=100 and v.tab~=i then v.tab=i;v.sig=nil;dirty=true end end
    elseif v.tab==3 and math.abs(point.y-v.chipY)<=24 then
        for i=1,#v.topics do if math.abs(point.x-(v.chipX+(i-1)*v.chipStep))<=44 and v.topic~=i then v.topic=i;v.sig=nil;dirty=true end end
    end
end
-- The book button toggles the window. It never opens over another window or while a task (farming, cooking) runs,
-- and never when its pieces could not be built (an invisible modal would block the screen).
function this.OpenBook()
    if not state or elapsed<transitionUntil then return end
    if modal=="Book" then modal=nil;dirty=true;return end
    local p=player();if not p or p.taskId or modal~=nil or panelOpen then return end
    if not place.bookBuild() then return end
    place.book.sig=nil;place.book.armed=false;modal="Book";dirty=true
end
-- Date and to-do HUD (user request 2026-11-09): replaces the text HUD (CR_Hud: day, coins, bag counts). Cozy GUI Pack only:
-- a ribbon with the calendar icon (day + phase) and a card with checkbox rows (what to do next). Pieces are clones of
-- CR_BookKit (kit atlas, see place.book.kit), CR_Hint(Clone) (centred text) and CR_Hint(Clone)(Clone) (left-aligned text)
-- under the pin layer (JoyStickUI: canvas-centred coordinates, drawn below the HUD buttons). Display only.
for name,r in pairs({calendar={320,500,128,128},checkOn={460,500,64,64},checkOff={540,500,64,64},card={320,650,600,280}}) do place.book.kit[name]=r end
place.hud={all={},rowCount=3}
function place.hudClone(src)
    local made,c=pcall(function() local c=this.serviceApi.uiService:Instantiate(src);local layer=place.pinLayer();if c and layer then c:SetParent(layer,sg.Vector3.New(0,0,0)) end;return c end)
    return made and c or nil
end
function place.hudBuild()
    local v=place.hud;if v.built or v.failed then return v.built==true end
    local kitSrc,centre,left=graphics.CR_BookKit,graphics["CR_Hint(Clone)"],graphics["CR_Hint(Clone)(Clone)"]
    if not kitSrc or not centre or not left then v.failed=true;this.scriptObject:Log("[CR_HUD] templates missing");return false end
    if not place.pinLayer() then return false end
    local function add(ref) if ref then v.all[#v.all+1]=ref end;return ref end
    local function raw(c) local _,r=c:GetComponentByType(typeof(sg.UI.RawImage));return r end
    local function kit() local c=add(place.hudClone(kitSrc));if not c then return nil end;return {ref=c,raw=raw(c)} end
    local function label(src) local c=add(place.hudClone(src));if not c then return nil end;local r=raw(c);if r then r.color=sg.Color.New(1,1,1,0) end
        local child=c:GetChild(0);local ok,l=false,nil;if child then ok,l=child:GetComponentByType(typeof(sg.TextMeshProUGUI)) end;return {ref=c,label=ok and l or nil} end
    -- Card first so the ribbon overlaps its top edge.
    v.card=kit();v.ribbon=kit();v.calendar=kit();v.date=label(centre);v.title=label(centre)
    v.rows={};for i=1,v.rowCount do v.rows[i]={box=kit(),text=label(left)} end
    local ok=v.card and v.card.raw and v.ribbon and v.ribbon.raw and v.calendar and v.calendar.raw and v.date and v.title
    for _,row in ipairs(v.rows) do ok=ok and row.box and row.box.raw and row.text end
    for _,r in ipairs(v.all) do r:SetActive(false) end
    if not ok then v.failed=true;this.scriptObject:Log("[CR_HUD] clone failed");return false end
    v.built=true;this.scriptObject:Log("[CR_HUD] ready")
    return true
end
-- Phase name and the three things to do next; done = true shows a checked box.
function place.hudTasks(m,p)
    local bag,bin=p.bag or {},m.bin or {}
    local carried=(bag.Fish or 0)+(bag.Herb or 0)+(bag.Clam or 0);local stored=(bin.Fish or 0)+(bin.Herb or 0)+(bin.Clam or 0)
    local regs=0;for _,on in pairs(m.registered or {}) do if on then regs=regs+1 end end
    if m.period=="Business" then
        local issued,served=m.issued or 0,m.served or 0
        return "밤 · 영업",{{"손님 주문 확인하기",issued>0},{string.format("요리해서 서빙하기 %d/%d",served,issued),issued>0 and served>=issued},{"끝나면 메뉴판에서 마감",false}}
    elseif m.period=="Closed" then
        return "하루 정산",{{"메뉴판에서 정산 확인",false},{"편집 버튼으로 배치 바꾸기",false},{"다음 날 낮으로",false}}
    end
    return m.period=="Prepare" and "낮 · 준비" or "낮 · 채집",{{string.format("재료 모으기 (%d개)",carried+stored),carried+stored>=3},{"보관함에 재료 넣기",stored>0 and carried==0},{"메뉴판에서 메뉴 정하기",regs>0}}
end
function place.hudText(t,x,y,w,h,s) t.ref:SetActive(true);t.ref.anchoredPosition=sg.Vector2.New(x,y);t.ref.sizeDelta=sg.Vector2.New(w,h);txt(t.label,s) end
function place.hudDraw(show)
    local v=place.hud
    if not show then
        if v.shown then for _,r in ipairs(v.all) do r:SetActive(false) end;v.shown=false;v.sig=nil end
        return
    end
    if not state or not place.hudBuild() then return end
    local p=player();if not p then return end
    local m=state.metadata;local phase,tasks=place.hudTasks(m,p)
    local parts={m.day or 1,phase};for _,t in ipairs(tasks) do parts[#parts+1]=t[1];parts[#parts+1]=tostring(t[2]) end
    local sig=table.concat(parts,"|")
    if v.shown and v.sig==sig then return end
    v.shown=true;v.sig=sig
    for _,r in ipairs(v.all) do r:SetActive(false) end
    local cx,top=-462,320
    local h=56+#tasks*34;local cardTop=top-29-6
    place.bookKit(v.card,"card",cx,cardTop-h/2,300,h)
    place.bookKit(v.ribbon,"banner",cx,top,300,58)
    place.bookKit(v.calendar,"calendar",cx-136,top+2,48,48)
    -- Saved days come back as floats (6.0): show the whole day number.
    place.hudText(v.date,cx+16,top+1,210,40,"<b>"..math.floor((m.day or 1)+.5).."일차 · "..phase.."</b>")
    place.hudText(v.title,cx,cardTop-24,260,32,"<b>해야 할 일</b>")
    for i,row in ipairs(v.rows) do
        local t=tasks[i]
        if t then
            local y=cardTop-60-(i-1)*34
            place.bookKit(row.box,t[2] and "checkOn" or "checkOff",cx-126,y,26,26)
            place.hudText(row.text,cx+8,y,236,30,t[2] and ("<color=#a79a8a>"..t[1].."</color>") or t[1])
        end
    end
end
-- Carried dish as a 3D model (user request 2026-11-08): CR_FoodGrill/Prepared/Soup/Tea under CR_Camp (fx.foods), held in
-- front of the character. The old single plate (FoodVisual) is only the fallback when a model is missing.
-- Reputation stars (user request 2026-11-08). Chairs the restaurant may own now (base cap + star rewards).
function fx.tableCap()
    local cfg=state and state.config or {};local pk=((state and state.metadata.rep) or {}).perks or {}
    return math.min(cfg.maxTables or 4,(cfg.tableCap or cfg.maxTables or 4)+(pk.tables or 0))
end
function fx.repReward(r)
    if r.kind=="recipe" then return "새 레시피 "..(recipes[r.id] or r.id)
    elseif r.kind=="tables" then return string.format("의자 한도 +%d",math.floor(r.n+.5))
    elseif r.kind=="bag" then return string.format("가방 +%d칸",math.floor(r.n+.5))
    elseif r.kind=="ride" then return string.format("탈 것(달리기 +%d%%)",math.floor((r.speed-1)*100+.5))
    elseif r.kind=="patience" then return string.format("손님 인내 +%d초",math.floor(r.n+.5))
    elseif r.kind=="tips" then return string.format("팁 +%d%%",math.floor(r.n*100+.5))
    elseif r.kind=="menu" then return string.format("메뉴판 +%d칸",math.floor(r.n+.5)) end
    return r.kind
end
-- One goal line: done mark, label, a 12-block bar and have / need.
function fx.repLine(label,have,need)
    local fill=math.floor(math.min(1,have/math.max(1,need))*12+.5);local done=have>=need
    return string.format("%s %s  <color=#%s>%s</color><color=#d8c9b0>%s</color>  %d / %d",done and "<color=#4f9a43>●</color>" or "○",label,done and "6aa84f" or "e0a43a",string.rep("■",fill),string.rep("■",12-fill),math.floor(have+.5),need)
end
-- Panel: star row, the three goals of the next star with progress, its rewards; the main button claims it.
function fx.repDraw()
    local m=state.metadata;local rep=m.rep or {star=1,points=0,served={},bestShift=0}
    local stars=(state.config or {}).stars or {};local row={}
    for i=1,#stars+1 do row[i]=i<=rep.star and "<color=#e8a33a>★</color>" or "<color=#cdbfa6>☆</color>" end
    local g;for _,v in ipairs(stars) do if v.star==rep.star+1 then g=v end end
    local text="<b>식당 평판</b>  "..table.concat(row," ")..string.format("   <size=75%%>캠핑장 등급 %d · 분위기 %d (팁 +%d%%p) · 선물 %d / 7</size>",fx.campGrade(),math.floor((m.mood or 0)+.5),math.floor(fx.moodTip()*100+.5),fx.giftCount())
    local ready=false
    if g then
        local served=(rep.served or {})[g.dish] or 0
        ready=(rep.points or 0)>=g.rep and served>=g.serve and (rep.bestShift or 0)>=g.shift
        local rw={};for _,r in ipairs(g.rewards) do rw[#rw+1]=fx.repReward(r) end
        text=text..string.format("\n<size=90%%><b>★%d 조건</b>\n%s\n%s\n%s\n<b>보상</b>  %s</size>",g.star,
            fx.repLine("레스토랑 평점",rep.points or 0,g.rep),fx.repLine((recipes[g.dish] or g.dish).." 서빙",served,g.serve),
            fx.repLine("한 영업 매출(G)",rep.bestShift or 0,g.shift),table.concat(rw," · "))
    else text=text.."\n모든 별을 모았어요! 숲에서 가장 유명한 캐핑 식당이에요." end
    txt(this.PanelText,text)
    visible("CR_FlowPrimary",g~=nil);txt(this.FlowPrimaryText,ready and "별 받기" or "조건을 채워 주세요");this.FlowPrimary.interactable=ready
    txt(this.FlowSecondaryText,"닫기")
end
-- Every frame: HUD button label, the claimed-star notice (only for a star taken during this play) and the ride.
function fx.starTick()
    local rep=state and state.metadata.rep
    if fx.repLabel and rep then txt(fx.repLabel,string.format("평판 ★%d",math.floor(rep.star+.5))) end
    local ls=state and state.metadata.lastStar;local serial=ls and ls.serial or 0
    if state and fx.starSeen==nil then fx.starSeen=serial
    elseif state and serial~=fx.starSeen then
        fx.starSeen=serial;actionReason=string.format("★%d 달성! 보상을 받았어요",math.floor(ls.star+.5));noticeUntil=elapsed+4;dirty=true;sound("Complete")
    end
    -- Ride (star 4): the CR_Ride model rides under the local character; the speed itself is server-side.
    if fx.ride==nil then fx.ride=this.serviceApi.world:Find("CR_Ride",typeof(sg.WorldObject)) or false end
    local lp=this.serviceApi.playerService.localPlayer;local c=lp and lp.character
    local on=fx.ride~=false and c~=nil and rep~=nil and (rep.perks or {}).ride~=nil
    if fx.ride and fx.rideOn~=on then fx.rideOn=on;fx.ride:SetActive(on) end
    if on then fx.ride:SetTransform(c.position,c.rotation) end
end
-- Hand mount (user request 2026-11-08): the local Character's Righthand MountPoint gives the world point of the hand
-- (Character:GetMountPoint + MountPoint:TransformPoint, docs-confirmed reads on the Client); carried models follow it
-- every frame. 2026-11-09: Character:GetMountPoint stayed nil in Play, so the Main Piece Figure is asked directly
-- (Assembly.mainPiece -> CastByType sg.Figure -> Figure:GetMountPoint). A one-time [CR_HELD] probe logs what was found.
-- Without a mount the model sits at the right hand's usual spot (side, waist height) instead of floating ahead.
function fx.mountPoint(c)
    local point=c:GetMountPoint("Righthand")
    if point then return point,"character" end
    local piece=c.mainPiece
    if piece then local isFig,fig=piece:CastByType(typeof(sg.Figure));if isFig and fig then point=fig:GetMountPoint("Righthand");if point then return point,"figure" end end end
    return nil,piece and ("piece="..tostring(piece.name)) or "noMainPiece"
end
function fx.handPos(c,lift)
    if fx.noMount then return nil end
    local ok,pos,how=pcall(function() local point,how=fx.mountPoint(c);if not point then return nil,how end;return point:TransformPoint(sg.Vector3.New(0,lift or 0,0)),how end)
    if not ok then fx.noMount=true;this.scriptObject:Log("[CR_HELD] mount unavailable: "..tostring(pos));return nil end
    if pos and fx.mountLogged~=how then fx.mountLogged=how;this.scriptObject:Log("[CR_HELD] Righthand mount in use via "..tostring(how)) end
    if not pos then fx.mountMiss=(fx.mountMiss or 0)+1;if fx.mountMiss==60 then this.scriptObject:Log("[CR_HELD] Righthand not found: "..tostring(how)) end end
    return pos
end
function fx.heldAt(ref,c,bob,lift)
    local at=fx.handPos(c,lift)
    if at then ref:SetTransform(sg.Vector3.New(at.x,at.y+(bob or 0),at.z),c.rotation);return end
    -- Fallback hand spot: a little right of and in front of the body, at the hand's height [hypothesis].
    local p,f,r=c.position,c.forward,c.right
    ref:SetTransform(sg.Vector3.New(p.x+f.x*.35+r.x*.32,p.y+.75+(bob or 0),p.z+f.z*.35+r.z*.32),c.rotation)
end
function fx.showFood(food,bob)
    local key=food and (food.stage=="Prepared" and "Prepared" or ((food.recipeId=="ClamSoup" or food.recipeId=="SeafoodSoup") and "Soup" or (food.recipeId=="HerbTea" and "Tea" or "Grill"))) or nil
    local models=fx.foods or {}
    for k,ref in pairs(models) do ref:SetActive(k==key) end
    local ref=key and (models[key] or this.FoodVisual) or nil
    if this.FoodVisual then this.FoodVisual:SetActive(key~=nil and models[key]==nil) end
    local lp=this.serviceApi.playerService.localPlayer;local c=lp and lp.character
    if ref and c then fx.heldAt(ref,c,bob,.08) end
end
-- Carried ingredient model (CR_HeldFish/Clam/Herb/Carrot/Mushroom/Rice under CR_Camp): shown in the hand while carried.
function fx.showCarry(p)
    if fx.held==nil then
        fx.held={}
        for _,k in ipairs({"Fish","Clam","Herb","Carrot","Mushroom","Rice"}) do local ref=this.serviceApi.world:Find("CR_Held"..k,typeof(sg.WorldObject));if ref then fx.held[k]=ref;ref:SetActive(false) end end
    end
    local carry=p and p.carry or nil
    if fx.carryShown~=carry then fx.carryShown=carry;for k,ref in pairs(fx.held) do ref:SetActive(k==carry) end end
    local ref=carry and fx.held[carry];local lp=this.serviceApi.playerService.localPlayer;local c=lp and lp.character
    if ref and c then fx.heldAt(ref,c,math.sin(elapsed*2.2)*.01,.05)
    -- Probe the hand mount once even with empty hands, so the [CR_HELD] log tells which way (if any) works.
    elseif c and not fx.mountLogged and not fx.noMount and (fx.mountMiss or 0)<=60 then fx.handPos(c,0) end
end
-- Fish nodes swim at the surface of their spot: a slow sway and a small hop now and then (presentation only).
function fx.nodeBob()
    for key,f in pairs(fx.fishAt or {}) do
        local phase=key=="Fish2" and 2.1 or (key=="Fish3" and 4.2 or 0)
        local hop=math.max(0,math.sin(elapsed*1.5+phase))^3
        local a=(f.ry+math.sin(elapsed*.9+phase)*30)*math.pi/360
        f.ref:SetTransform(sg.Vector3.New(f.x,f.y+hop*.45,f.z),sg.Quaternion.New(0,math.sin(a),0,math.cos(a)))
    end
end
function place.name(key)
    if not place.single(key) then return "의자 "..(key=="Table" and "1" or (key:gsub("Table",""))) end
    local n=key:match("^Box(%d+)$");return n and ("재료 상자 "..n) or labels[key] or key
end
function place.step(n) place.index=((place.index or 0)+n)%(#place.list()+1);place.reset() end
-- Press on the board (2026-11-08): nothing in hand → the piece standing on that cell is picked up (selected, carried
-- at the cursor); a piece in hand → it is put down on that cell (the server judges; its own cell puts it back,
-- turned when F was pressed).
function place.tap(grid,col,row)
    local index=place.cellIndex(grid,col,row)
    if place.index==nil then
        for i,key in ipairs(place.list()) do
            local at=state.metadata.layout[key]
            if at and at.col then
                local cells=place.cells(grid,at.col,at.row,at.rotation or 0,key)
                for _,c in ipairs(cells or {}) do if c==index then place.index=i;place.reset();return end end
            end
        end
        return
    end
    place.col,place.row=col,row;place.clamp()
    this.FlowConfirm()
end
function place.center(grid,col,row,rotation,key)
    local span=place.single(key) and 1 or (state.config.tableSpan or 2);local w,h=1,span;if rotation%180==0 then w,h=span,1 end
    return grid.x0+(col-1+w/2)*grid.cell,grid.z0+(row-1+h/2)*grid.cell,w,h
end
-- Footprint and seat cells of a table spot (index lists), or nil when any of them leaves the grid.
function place.cells(grid,col,row,rotation,key)
    local cx,cz,w,h=place.center(grid,col,row,rotation,key);local cells,seats,seen={},{},{}
    for i=0,w-1 do for j=0,h-1 do local index=place.cellIndex(grid,col+i,row+j);if not index then return nil end;cells[#cells+1]=index;seen[index]=true end end
    local a=math.rad(rotation);local e=grid.cell*.05
    for _,off in ipairs(place.single(key) and {} or state.config.seatOffsets or {}) do
        local sx,sz=cx+off.x*math.cos(a)+off.z*math.sin(a),cz-off.x*math.sin(a)+off.z*math.cos(a)
        for _,dx in ipairs({-e,e}) do for _,dz in ipairs({-e,e}) do
            local index=place.cellIndex(grid,math.floor((sx+dx-grid.x0)/grid.cell)+1,math.floor((sz+dz-grid.z0)/grid.cell)+1);if not index then return nil end
            if not seen[index] then seen[index]=true;seats[#seats+1]=index end
        end end
    end
    return cells,seats
end
-- Board state: cell index -> "block" | "table" | "seat" for everything except the table being moved.
function place.taken(grid)
    local taken={};local selected=place.key()
    for _,index in ipairs(state.layout.blocked or {}) do taken[index]="block" end
    for key,at in pairs(state.metadata.layout) do
        if key~=selected and at.col then
            local cells,seats=place.cells(grid,at.col,at.row,at.rotation or 0,key)
            for _,index in ipairs(seats or {}) do taken[index]="seat" end
            for _,index in ipairs(cells or {}) do taken[index]="table" end
        end
    end
    return taken
end
function place.forecast()
    -- Menu board forecast (17 2.1): the day's guest count (GDD V4 0.7 L9, at most this many come) and how many of
    -- them have each dish as favourite (state.config.guests repeats over the day's guests, like the server).
    local cfg,m=state.config or {},state.metadata;local heads=0;for _ in pairs(state.participants or {}) do heads=heads+1 end
    local n=(cfg.customersPerPlayer or 3)*math.max(1,heads)+(cfg.customersPerExtraTable or 1)*math.max(0,#m.tableIds-1)+(cfg.customersPerTerrace or 2)*(m.terraces or 0)
    -- Growth slice: guest types open at the star (late one last) plus one visit per neighbour; the tent adds campers;
    -- a group (cats) takes that many places with one favourite. Mirrors CRCookingRules.GuestList / GuestTastes.
    local tastes={};local list,late={},{}
    for _,g in ipairs(cfg.guests or {}) do if (g.star or 1)<=((m.rep or {}).star or 1) then if g.late then late[#late+1]=g else list[#list+1]=g end end end
    for _,g in ipairs(late) do list[#list+1]=g end
    for _,kind in ipairs(m.neighbors or {}) do for _,g in ipairs(cfg.guests or {}) do if (g.kind or g.id)==kind then list[#list+1]=g;break end end end
    local extra=0;for key,b in pairs(m.builds or {}) do local def=(cfg.builds or {})[key];if def and def.guests and b.stage=="Built" then extra=extra+def.guests end end
    n=n+extra+#(m.neighbors or {})
    local i,slot=0,0
    while i<n and #list>0 do slot=slot+1;local g=list[(slot-1)%#list+1];local c=math.min(g.group or 1,n-i);i=i+c;local favourite=g.likes and g.likes[1];if favourite then tastes[favourite]=(tastes[favourite] or 0)+c end end
    return n,tastes
end
-- Cooking-zone cells as a set (state.layout.kitchen, from the Scene marker CR_LayoutKitchen), or nil when the
-- Scene has one zone only.
function place.zone()
    local list=state.layout and state.layout.kitchen;if not list then return nil end
    local set={};for _,index in ipairs(list) do set[index]=true end;return set
end
function place.free(grid,taken,col,row,rotation,key)
    local cells,seats=place.cells(grid,col,row,rotation,key);if not cells then return false end
    -- Zones (mirror of CRCookingRules.PlacementOk): cooking pieces only inside the cooking zone; tables with
    -- their seat cells and the bonfire only outside it. The 4th result says which rule refused the spot.
    local zone=place.zone()
    if zone then
        local cooking=place.single(key) and key~="Fire"
        for _,list in ipairs({cells,seats}) do for _,index in ipairs(list) do
            if (cooking and not zone[index]) or (not cooking and zone[index]) then return false,cells,seats,cooking and "KITCHEN_ONLY" or "HALL_ONLY" end
        end end
    end
    for _,list in ipairs({cells,seats}) do for _,index in ipairs(list) do if taken[index] then return false,cells,seats end end end
    return true,cells,seats
end
-- Keeps the cursor's footprint on the board (after a rotation or a touch near the edge).
function place.clamp()
    local grid=state.layout and state.layout.grid;if not grid then return end
    local span=place.single(place.key()) and 1 or (state.config.tableSpan or 2);local along=place.rotation%180==0
    place.col=math.max(1,math.min(place.col,grid.cols-(along and span or 1)+1));place.row=math.max(1,math.min(place.row,grid.rows-(along and 1 or span)+1))
end
-- Cursor start: the chosen table's own spot, or the first free spot for a new table.
function place.reset()
    if place.index==nil then return end
    local grid=state.layout and state.layout.grid;if not grid then return end
    local key=place.key();local at=state.metadata.layout[key or ""]
    if at and at.col then place.col,place.row,place.rotation=at.col,at.row,at.rotation or 0;return end
    local taken=place.taken(grid)
    for _,rotation in ipairs({0,90}) do for row=1,grid.rows do for col=1,grid.cols do
        if place.free(grid,taken,col,row,rotation,key) then place.col,place.row,place.rotation=col,row,rotation;return end
    end end end
end
-- Panel-local point of a spot on the hall floor seen through the live camera, or nil when it is behind the camera.
function place.point(x,z)
    if not this.Camera then return nil end
    local at=this.Camera:WorldToScreenPoint(sg.Vector3.New(x,place.ground(),z))
    if at.z<=0 then return nil end
    return this.Panel.rectTransform:ScreenToLocalPoint(sg.Vector2.New(at.x,at.y))
end
-- Board geometry in panel pixels: cell width, cell height, left, bottom. While the top-view camera is live
-- (CR_PlaceCamera: orthographic, straight down over the hall) the board is the hall floor itself: the grid's two
-- corners are projected to the screen and the cells lie between them. Without that camera it is a flat board
-- above the three option buttons.
function place.board(grid)
    if place.live then
        local a=place.point(grid.x0,grid.z0);local b=place.point(grid.x0+grid.cols*grid.cell,grid.z0+grid.rows*grid.cell)
        if a and b and b.x-a.x>grid.cols*4 and b.y-a.y>grid.rows*4 then return (b.x-a.x)/grid.cols,(b.y-a.y)/grid.rows,a.x,a.y end
    end
    local size=math.min(790/grid.cols,270/grid.rows)
    return size,size,-grid.cols*size/2,-128
end
-- Ground height for tables, guests and the preview: the hall marker's height, else the table station's.
function place.ground(st) local grid=state.layout and state.layout.grid;return grid and grid.y or (st and st.y) or 0 end
-- GDD V4 0.7 E1: price of the next table (T3 60, T4 96), nil once maxTables are owned.
local function nextTableCost()
    local m,cfg=state.metadata,state.config or {};local owned=#m.tableIds
    if owned>=fx.tableCap() then return nil end
    -- Config numbers arrive from JSON as floats (40.0): whole gold for the labels.
    local costs=cfg.tableCosts or {60};local cost=costs[math.max(1,owned-(cfg.basicTables or 2)+1)] or costs[#costs];return cost and math.floor(cost) or nil
end
local function moveWorld(ref,x,y,z,degrees)
    if ref then local a=(degrees or 0)*math.pi/360;ref:SetTransform(sg.Vector3.New(x,y,z),sg.Quaternion.New(0,math.sin(a),0,math.cos(a))) end
end
local function project(name,x,y,z)
    local ref=graphics[name];if not ref or not this.Camera then return end
    -- Remembered so OnUpdate re-projects every frame: render() runs only every 0.2 s or on a change, and a
    -- badge projected that rarely slides across the screen while the follow camera moves (2026-11-03).
    local keep=shotConfig.badges[name];if keep then keep.x,keep.y,keep.z=x,y,z else shotConfig.badges[name]={x=x,y=y,z=z} end
    local at=this.Camera:WorldToScreenPoint(sg.Vector3.New(x,y,z))
    if at.z<=0 then ref:SetActive(false);return end
    local localPoint=this.Panel.rectTransform:ScreenToLocalPoint(sg.Vector2.New(at.x,at.y))
    ref.anchoredPosition=localPoint
end
-- World pins (user request 2026-11-08, mobile mockup 01; "텍스트는 제거하고 모두 그림으로", "화면 전체"): every interaction
-- target on screen keeps an icon pin over it, whatever its distance - pictures only, no text, all the same size.
-- Icon atlas cells: 1 fish, 2 herb, 3 clam, 4 grill, 5 prep, 6 kettle, 7 soup pot; pin atlas (fx.pinTexture, OnStart):
-- 1 ingredient storage, 2 menu board, 3 guest table, 4 ingredient box. Runtime clones of CR_OrderBadge1. A filled
-- box keeps its own ingredient badge instead; tables show once placed; the bonfire and emptied nodes get none.
-- HUD on top (user request 2026-11-08 "HUD에 띄워져 있는 UI가 최상단"): pins (and the box badges) are children of
-- JoyStickUI, the first child of AnchoredCanvas, so every later HUD element draws over them. JoyStickUI stretches over
-- the whole canvas, so its centre is the canvas centre the projected positions are measured from.
-- Pin atlas v2 (2026-11-11, UI/Icons/cr_pin_atlas_v2.png, 4x4 cells, same art style as the panels): 1 fish, 2 herb,
-- 3 clam, 4 grill, 5 prep board, 6 kettle, 7 soup pot, 8 storage, 9 menu board, 10 chair, 11 carrot, 12 mushroom,
-- 13 wood, 14 stone, 15 hammer, 16 rice sack. Twigs, pebbles, trees, rocks, the workshop, build sites and the market
-- now have pins too (user report: nothing marked the wood and stone on the ground).
place.pinIcon={Fish=1,Herb=2,Clam=3,Grill=4,Prep=5,Kettle=6,Soup=7,Depot=8,Box=8,Board=9,Table=10,Carrot=11,Mushroom=12,Wood=13,Tree=13,Stone=14,Rock=14,Workshop=15,Site=15,Market=16}
function place.pinKind(key,st)
    if st and st.kind=="Pickup" then return st.gives end
    return nodeKind(key) or ((type(key)=="string" and key:match("^Table")) and "Table") or (st and (st.kind=="Box" or st.kind=="Tree" or st.kind=="Rock" or st.kind=="Site") and st.kind) or key
end
function place.pinLayer() return joysticks[1] or (graphics.CR_OrderBadge1 and graphics.CR_OrderBadge1.parent) end
place.pins={}
function place.pinClone(source,parent)
    local made,copy=pcall(function() local c=this.serviceApi.uiService:Instantiate(source);if c and parent then c:SetParent(parent,sg.Vector3.New(0,0,0)) end;return c end)
    return made and copy or nil
end
function place.pin(key)
    local pin=place.pins[key];if pin~=nil then return pin or nil end
    place.pins[key]=false
    local look=place.pinIcon[place.pinKind(key,state.stations[key])];local texture=look and fx.pinTexture
    if not texture then return nil end
    local badge=graphics.CR_OrderBadge1;local layer=place.pinLayer()
    local icon=badge and layer and place.pinClone(badge,layer)
    if not icon then this.scriptObject:Log("[CR_PIN] icon clone failed "..tostring(key));return nil end
    local name="CR_Pin_"..key;local found,raw=icon:GetComponentByType(typeof(sg.UI.RawImage))
    -- raycastTarget is documented for Image only; on RawImage it is tried in pcall so pins never stop render().
    if found and raw then raw.texture=texture;raw.color=sg.Color.New(1,1,1,1);pcall(function() raw.raycastTarget=false end) end
    graphics[name]=icon;arts[name]=found and raw or nil;icon:SetActive(false);icon.sizeDelta=sg.Vector2.New(place.pinSize or 64,place.pinSize or 64)
    pin={name=name,icon=icon,index=look};place.pins[key]=pin;return pin
end
-- Pins only near the player (user request 2026-11-08 "raycasting을 없애고, 플레이어 반경으로 아이콘을 표시"): a target
-- shows its pin while it is within pinRadius metres (ground distance, as nearest()) of the local character. Replaces
-- the camera Linecast occlusion test. Not a local: the main chunk is at Lua's 200-local limit.
place.pinRadius=10
function place.pinVisible(st)
    -- Fixed map: the whole camp is one screen, so every pin shows.
    if fx.fixedOn and fx.fixedOn() then return true end
    local p=this.serviceApi.playerService.localPlayer;local c=p and p.character
    if not c then return false end
    local at=c.position
    return (at.x-st.x)^2+(at.z-st.z)^2<=place.pinRadius*place.pinRadius
end
function place.pinsDraw(open)
    local hide=open or place.menuUp or modal=="Placement"
    for key,st in pairs(state.stations) do
        local node=nodeKind(key)
        local kind=place.pinKind(key,st)
        local want=not hide and st.kind~="Fire" and not (kind=="Box" and st.item) and not (kind=="Table" and not (state.metadata.layout or {})[key]) and not (node and (st.remaining or 0)<=0)
        -- Materials and sites (2026-11-11): a picked-up piece, an emptied tree or rock and a finished site get no pin.
        if st.gone or ((st.kind=="Tree" or st.kind=="Rock") and (st.remaining or 0)<=0) or (st.kind=="Site" and fx.buildOf(st.gives).stage=="Built") then want=false end
        if want and not place.pinVisible(st) then want=false end
        local pin=(want or place.pins[key]) and place.pin(key) or nil
        if pin then pin.shown=want end
        if pin then
            -- The pin atlas is 4x4 (art() maps the 4x2 food atlas), so the cell comes from place.cardIcon.
            art(pin.name,want and 1 or nil)
            if want then place.cardIcon(arts[pin.name],pin.index,1);project(pin.name,st.x,st.y+(place.pinHeight or 1.5),st.z) end
        end
    end
end
-- Fixed map (2026-11-11, user decision "배경 맵을 고정으로 두고 아이콘 상호작용"): when the server reports a fixed layout
-- (state.layout.fixed, Scene marker CR_FixedMap) the camp is one painted screen under the fixed camera CR_FixedCamera.
-- No joystick walking is needed: a tap on a field pin sends the Character there with Character:MoveTo (docs-confirmed,
-- owning Client) and the usual Use runs on arrival, so the server's reach check and every rule stay as they are.
function fx.fixedOn() return state~=nil and state.layout~=nil and state.layout.fixed~=nil end
function fx.fixedTap(kind,screen)
    if kind~="Press" or not fx.fixedOn() or panelOpen or modal or place.menuUp or not this.Camera then return false end
    local p=this.serviceApi.playerService.localPlayer;local c=p and p.character;if not c then return false end
    local best,dist=nil,this.Camera.pixelHeight*.07
    for key,pin in pairs(place.pins) do
        local st=pin and pin.shown and state.stations[key]
        if st then
            local at=this.Camera:WorldToScreenPoint(sg.Vector3.New(st.x,st.y+(place.pinHeight or 1.5),st.z))
            local v=math.sqrt((at.x-screen.x)^2+(at.y-screen.y)^2);if v<dist then best,dist=key,v end
        end
    end
    if not best then return false end
    local st=state.stations[best]
    fx.goal=best;fx.goalAt=elapsed
    -- Stops a little in front (screen-south) of the target so the Character does not stand on the painted object.
    c:MoveTo(sg.Vector3.New(st.x,st.y,st.z-1.1),.35)
    return true
end
function fx.fixedTick()
    if not fx.fixedOn() then return end
    if not fx.fixedCamera then
        fx.fixedCamera=true
        local fixed=this.serviceApi.cameraService:FindCameraController("CR_FixedCamera")
        if fixed then fixed.priority=1000 end
        this.scriptObject:Log("[CR_FIXED] camera="..tostring(fixed~=nil))
    end
    if not fx.goal then return end
    local p=this.serviceApi.playerService.localPlayer;local c=p and p.character;local st=state.stations[fx.goal]
    if not c or not st then fx.goal=nil;return end
    local at=c.position;local near=(at.x-st.x)^2+(at.z-st.z)^2<=2.2*2.2
    if near or (elapsed-fx.goalAt>.4 and not c:IsMoveToActive()) or elapsed-fx.goalAt>6 then
        local key=fx.goal;fx.goal=nil
        fx.goalKey=key;this.UseNearest();fx.goalKey=nil
    end
end
-- Outline on the nearest target (user request 2026-11-08: flat outline by screen pixels): a station's props use
-- HealingForest/CR_Outlined_* shaders (the original ZammySmith/Lit, ZammySmith/SimpleLit or URP Lit passes via
-- UsePass, plus a screen-space outline pass). The outline pass pushes back faces out by _OutlinePixels screen pixels,
-- so the white rim has the same thickness at any distance or model scale; with 0 it draws nothing. Per-renderer
-- material instances, so the shared assets never change. Stations whose props keep other materials show no outline.
place.outlinePixels=3
place.outlineSets={}
-- A place field, not a local: the main chunk is at Lua's 200-local limit.
function place.outlineWalk(obj,set,depth)
    -- Material has no documented name; the outlined shaders' materials carry the CR_SCREEN_OUTLINE keyword.
    local okMat,mat=pcall(function() local found,r=obj:GetComponentByType(typeof(sg.Renderer));local m=found and r and r.material;return m and m:IsKeywordEnabled("CR_SCREEN_OUTLINE") and m or nil end)
    if okMat and mat then set[#set+1]={mat=mat} end
    if depth>=4 then return end
    local okKids,kids=pcall(function() return obj:GetChildren() end)
    for _,child in ipairs(okKids and kids or {}) do local ok,c=child:CastByType(typeof(sg.WorldObject));if ok and c then place.outlineWalk(c,set,depth+1) end end
end
function place.outlineSet(key)
    local set=place.outlineSets[key];if set then return set end
    set={};place.outlineSets[key]=set
    -- A movable piece searches its own Scene group; tables, the menu board and gather spots use place.outlineFind.
    local g=place.groups and place.groups[key];local roots={}
    if g and g.ref then roots[1]=g.ref elseif place.outlineFind then roots=place.outlineFind(key) or {} end
    for _,ref in ipairs(roots) do place.outlineWalk(ref,set,0) end
    this.scriptObject:Log("[CR_OUTLINE] "..tostring(key).." materials="..#set)
    return set
end
-- The width is re-applied on every render while the same target stays near (user report 2026-11-08: no outline on
-- the first approach, only on the next). The per-renderer material instance is created on that first approach and the
-- value set in the same frame did not stick; setting it again each render (every 0.2 s) costs a few SetFloat calls.
function place.outlineDraw(nearKey)
    if place.outlineKey~=nearKey then
        if place.outlineKey then for _,e in ipairs(place.outlineSet(place.outlineKey)) do e.mat:SetFloat("_OutlinePixels",0) end end
        place.outlineKey=nearKey
    end
    if nearKey then for _,e in ipairs(place.outlineSet(nearKey)) do e.mat:SetFloat("_OutlinePixels",place.outlinePixels) end end
end
local function render()
    if not state then txt(this.Hud,"HEALINGFOREST\n"..notice);return end
    local m,p=state.metadata,player();if not p then return end
    local cfg=state.config or {};local key,dist=nearest();local near=key and dist<=3.8
    local b=m.bin;local food=heldFood(p)
    local w=p.workId and state.items[p.workId];local f=p.farming
    -- A panel closed locally stays closed while the server's Cancel reply is on its way.
    if closedTask and p.taskId==closedTask then w,f=nil,nil end
    local phase=({Day="낮 · 채집",Prepare="낮 · 메뉴 준비",Business="밤 · 영업",Closed="하루 정산"})[m.period]
    local save=({Saved="저장 완료",Restored="복원 완료",New="새 게임",Saving="저장 중",Unsaved="저장 대기",Unknown="저장 확인 필요",Error="저장 연결 오류"})[state.persistence and state.persistence.status] or "연결 중"
    -- Compact top-left status bar (mobile layout, merged 2026-11-10): day/phase/coins, then every ingredient the
    -- restaurant has (bag count with the shared box in brackets) and the building materials.
    local mats=m.materials or {}
    local hand=food and foodName(food) or (p.carry and ((cfg.items or {})[p.carry] or p.carry))
    local bagText={}
    for _,k in ipairs(cfg.itemOrder or {"Fish","Clam","Herb"}) do if k=="Fish" or k=="Clam" or k=="Herb" or (p.bag[k] or 0)>0 or (b[k] or 0)>0 then bagText[#bagText+1]=((cfg.items or {})[k] or k).." "..math.floor((p.bag[k] or 0)+.5).."("..math.floor((b[k] or 0)+.5)..")" end end
    txt(this.Hud,string.format("<b>%d일 · %s%s</b>   %d G%s\n%s  · 나무 %d · 돌 %d%s",m.day,phase,m.day==(cfg.endingDay or 14) and " · 캠핑 축제" or "",m.coins,(state.persistence and state.persistence.status=="Saved") and "" or ("  · "..save),table.concat(bagText,"  "),math.floor((mats.Wood or 0)+.5),math.floor((mats.Stone or 0)+.5),hand and ("  · "..hand) or ""))
    local action=near and (targetLabel(key) or "손님 식탁") or "가까이 이동"
    if near and fx.useLabel(state.stations[key]) then action=fx.useLabel(state.stations[key])
    elseif near and key=="Board" then action=m.period=="Business" and (m.closing and "마감 중 · 손님 퇴장 대기" or "마감 준비 · 새 손님 중단") or (m.period=="Closed" and "정산 · 개선" or "오늘의 메뉴")
    elseif near and key:match("^Table") then action=m.period=="Business" and "이 손님에게 서빙" or "영업 전 · 손님 의자"
    elseif near and key=="Depot" and p.carry then action=((cfg.items or {})[p.carry] or p.carry).." 되돌리기"
    elseif near and (key=="Prep" or key=="Soup" or key=="Kettle") and p.carry then action=((cfg.items or {})[p.carry] or p.carry).." 넣기"
    elseif near and key=="Plate" and p.carry then action=((cfg.items or {})[p.carry] or p.carry).." 얹기"
    elseif near and key=="Plate" and food and food.stage=="Grilled" then action="접시에 올리기"
    elseif near and key=="Plate" and stationFood("Plate") then local pw=stationFood("Plate");action=(pw.placed and pw.placed.herb) and "완성 요리 집기" or (fx.toppingsFull(pw) and "허브 얹기" or "허브를 가져와요")
    elseif near and key=="Depot" and food then action="음식 잠시 내려놓기"
    elseif near and key=="Depot" and stationFood("Depot") then action="보관한 음식 집기"
    elseif near and key=="Soup" and stationFood("Soup") and (stationFood("Soup").portions or 0)>0 then action="수프 뜨기 · "..stationFood("Soup").portions.."그릇 남음"
    elseif near and key=="Soup" and stationFood("Soup") and stationFood("Soup").stage=="Soup" then action=stationFood("Soup").soup and stationFood("Soup").soup.phase=="Boil" and "거품 가라앉히기!" or "수프 솥 보기"
    elseif near and key=="Kettle" and stationFood("Kettle") and (stationFood("Kettle").portions or 0)>0 then action="차 따르기 · "..stationFood("Kettle").portions.."잔 남음"
    elseif near and key=="Kettle" and stationFood("Kettle") and stationFood("Kettle").stage=="Steep" then local phase=steepPhase(stationFood("Kettle"));action=phase=="Ready" and "거름망 건지기!" or (phase=="Late" and "차가 쓰게 우러나요!" or "차 우리는 중") end
    -- CR_Use was removed (user request 2026-11-08): the native Btn_Action_Jump now sends Interaction. Optional here.
    txt(this.UseText,action);if this.Use then this.Use.interactable=near==true and not panelOpen and not p.taskId end
    this.Alternate.interactable=f~=nil and p.harvest=="Fish";txt(this.AlternateText,"작살 찌르기")
    -- Save/Reset buttons are optional: a Scene without them (options window removed) must still render.
    local canSave=not p.taskId and not (state.persistence and state.persistence.status=="Saving")
    this.Cancel.interactable=panelOpen;if this.SaveButton then this.SaveButton.interactable=canSave end
    if this.ResetButton then this.ResetButton.interactable=canSave end
    -- The edit button works whenever the restaurant is not open and the Scene has a hall grid.
    if place.editButton then place.editButton.interactable=m.period~="Business" and not p.taskId and state.layout~=nil and state.layout.grid~=nil end
    txt(this.Hint,(panelOpen and notice or (near and ("선택 대상: "..(targetLabel(key) or key)) or "왼쪽 조이스틱 / WASD 이동 · 오른쪽 버튼 / E 상호작용")).."\n"..(panelOpen and "나가기: 진행 보관 · 폐기: 요리 삭제" or "낮 채집 → 보관함 → 메뉴판 → 밤 조리·서빙"))
    local open=w~=nil or f~=nil or modal~=nil
    local working=f~=nil or w~=nil or modal=="Grill" or modal=="Ready" or modal=="Prepared" or modal=="Materials" or (modal=="HarvestGate") or modal=="Ending"
    this.Panel:SetActive(open);setPanelMode(open,working);visible("CR_Cancel",open)
    -- The main menu overlay (CR_MainMenu) is drawn below UI made after it, so the edit button and the box icons
    -- hide themselves while it is up.
    place.menu=place.menu or this.serviceApi.uiService:Find("CR_MainMenu")
    place.menuUp=place.menu~=nil and place.menu.activeSelf==true
    if place.menuUp then visible("CR_Edit",false);visible("CR_Book",false);visible("CR_Reputation",false) end
    if place.bookButton then place.bookButton.interactable=not p.taskId end
    -- The placement top view shows the hall itself: no panel plate and only a light shade over the world.
    if this.Shade then this.Shade.color=sg.Color.New(.14,.22,.22,modal=="Placement" and (place.live and .06 or .28) or .34) end
    if panelImage then panelImage.color=sg.Color.New(.96,.93,.82,((modal=="Placement" and place.live) or modal=="Book") and 0 or 1) end
    -- The world pins (place.pinsDraw, below) mark every target and enlarge the nearest; the single target badge stays off.
    -- (The business order list box was removed on 2026-11-10, USE-084.)
    visible("CR_TargetBadge",false)
    for i,k in ipairs({"Fish","Herb","Clam"}) do if graphics["CR_Mix"..k] then graphics["CR_Mix"..k].anchoredPosition=sg.Vector2.New((i-2)*220,modal=="Placement" and -166 or -110);graphics["CR_Mix"..k].sizeDelta=sg.Vector2.New(200,modal=="Placement" and 40 or 70) end end
    visible("CR_Alternate",f~=nil and p.harvest=="Fish")
    visible("CR_Discard",open and (w~=nil or stationFood(flowTarget)~=nil) and modal~="Discard")
    this.CutLines:SetActive(w~=nil and w.stage=="Cut")
    for i=1,3 do visible("CR_CutLine"..i,false) end
    for _,n in ipairs({"CR_FarmFish","CR_Shadow2","CR_Shadow3","CR_FarmSand","CR_FarmClam","CR_FarmBasket","CR_PointerMark","CR_StirRing","CR_Ladle","CR_PlateZone","CR_PlateFish","CR_PlateHerb","CR_PreviewGood","CR_PreviewBad","CR_PathZone"}) do visible(n,false) end
    for i=1,6 do visible("CR_Dirt"..i,false);if i<=4 then visible("CR_Leaf"..i,false) end;if i<=3 then visible("CR_Bowl"..i,false) end end
    art("CR_FoodArt",nil);art("CR_OrderArt",nil);visible("CR_MenuFishArt",false);visible("CR_MenuSoupArt",false)
    -- The menu board uses its dish cards (place.cardsDraw) instead of the ingredient mix buttons.
    for _,k in ipairs({"Fish","Herb","Clam"}) do visible("CR_Mix"..k,modal=="Box" or modal=="Placement" or modal=="Upgrade" or modal=="Market");this["Mix"..k].interactable=true end
    -- Top view for table placement: CR_PlaceCamera goes live while the placement view is open and back to sleep
    -- after it. settle keeps render() running every frame while the camera cut lands, so the tiles follow the floor.
    if place.top then
        local want=modal=="Placement" and state.layout~=nil and state.layout.grid~=nil
        if (place.live or false)~=want then place.live=want;place.top.priority=want and shotConfig.active+20 or -20;place.settle=elapsed+1.5 end
    end
    if place.shown and modal~="Placement" then place.shown=false;for _,tile in ipairs(place.tiles) do tile.ref:SetActive(false) end;for _,bar in ipairs(place.frame or {}) do bar:SetActive(false) end end
    -- The wash ends with its brush stroke; no stage has a finish button now.
    visible("CR_FlowPrimary",modal~=nil);visible("CR_FlowSecondary",modal~=nil)
    this.FlowPrimary.interactable=true;this.FlowSecondary.interactable=true;txt(this.FlowSecondaryText,"닫기")
    if f then
        local rem=nodeLeft(p)
        if p.harvest=="Saw" or p.harvest=="Chisel" then fx.craftText(p,f)
        elseif p.harvest=="Tree" or p.harvest=="Rock" or p.harvest=="Carrot" or p.harvest=="Mushroom" then fx.gatherText(p,f)
        elseif p.harvest=="Fish" then
            for i,v in ipairs(f.fishes or {}) do mark(i==1 and "CR_FarmFish" or "CR_Shadow"..i,true,v.x,v.y) end
            mark("CR_PointerMark",true,pointerId~=nil and touchX or f.aimX,pointerId~=nil and touchY or f.aimY)
            if f.revealUntil and state.stageTime<f.revealUntil then art("CR_FoodArt",1,210,-30,140,140) end
            txt(this.PanelText,"<b>작살 낚시</b> · 남은 생선 "..rem.."\n그림자를 따라 조준하고 찌르세요 · 작살 도착 때 판정\n"..(f.result or "드래그로 조준"))
        elseif p.harvest=="Clam" then
            mark("CR_FarmSand",f.sand<1,.42,.5);if graphics.CR_FarmSand then graphics.CR_FarmSand.sizeDelta=sg.Vector2.New(460*(1-f.sand*.6),210) end
            mark("CR_FarmClam",f.sand>=.5,f.clamX or .42,f.clamY or .5);mark("CR_FarmBasket",true,.87,.22)
            txt(this.PanelText,"<b>해변 조개 채집</b> · 남은 조개 "..rem.."\n"..(f.step=="Pop" and "튀어나온 조개를 톡" or (f.step=="Sweep" and ("모래를 한 번에 길게 쓸어요 · "..math.floor(f.sand*100).."%") or "기포를 톡 눌러요")))
        else
            for i,v in ipairs(cfg.leaves or {}) do mark("CR_Leaf"..i,not f.leaves[i],f.dragging and f.leaf==i and f.leafX or v.x,f.dragging and f.leaf==i and f.leafY or v.y) end
            mark("CR_FarmBasket",true,.87,.22)
            txt(this.PanelText,"<b>허브 잎 고르기</b> · 남은 허브 "..rem.."\n성숙한 잎을 톡 눌러 따요\n"..(f.result or "어린잎은 그대로 자라게 두세요"))
        end
    elseif w then
        if w.stage=="Cut" then
            art("CR_FoodArt",5,0,-10,860,420)
            txt(this.PanelText,"<b>생선 손질</b> · "..string.format("%.0f",math.min(3,w.cut.step or 1)).." / 3\n머리 · 배 · 가시를 차례로 손질해요")
        elseif w.stage=="Fry" then txt(this.PanelText,"<b>버섯 볶기</b>\n팬을 좌우로 흔들어요")
        elseif w.stage=="Boil" then txt(this.PanelText,"<b>솥밥 끓이기</b>\n소리가 나면 뚤껑을 열어요")
        elseif w.stage=="Wash" then
            art("CR_FoodArt",3,0,-10,760,420)
            for i,v in ipairs(cfg.dirt or {}) do mark("CR_Dirt"..i,(w.dirt[i] or 0)<1,v.x,v.y) end
            txt(this.PanelText,"<b>조개 세척</b>\n솔로 한 번에 길게 문질러 흙을 덮어요 · 손을 떼면 세척이 끝나요")
        elseif w.stage=="Soup" then art("CR_FoodArt",7,0,-10,420,420);txt(this.PanelText,"<b>수프 끓이기</b>\n"..soupLine(w))
        elseif w.stage=="Steep" then
            local phase=steepPhase(w)
            txt(this.PanelText,"<b>허브차 우리기</b>\n"..(phase=="Early" and "찻물이 번지는 중… 색 띠에 들어오면 톡 눌러 거름망을 건져요" or (phase=="Ready" and "지금이에요! 톡 눌러 거름망을 건져요" or "쓴 색이 돼요 · 서둘러 거름망을 건져요")))
        elseif w.stage=="Portion" then
            local cup=w.recipeId=="HerbTea";local unit=cup and "잔" or "그릇"
            txt(this.PanelText,string.format("<b>%s</b> · %s에 %d%s 남음(이번 %s 포함)\n%s을 누르고 있으면 따라요 · 100%%에서 손을 떼세요\n지금 %d%%",cup and "허브차 한 잔 따르기" or "수프 한 그릇 뜨기",cup and "주전자" or "냄비",w.portions or 0,unit,unit,unit,math.floor((w.pour or 0)*100+.5)))
        elseif w.stage=="Plating" then
            mark("CR_PlateZone",true,.65,.4);mark("CR_PlateFish",not w.placed.fish,w.dragItem=="fish" and touchX or .2,w.dragItem=="fish" and touchY or .55);mark("CR_PlateHerb",not w.placed.herb,w.dragItem=="herb" and touchX or .78,w.dragItem=="herb" and touchY or .78)
            txt(this.PanelText,"<b>접시에 담기</b>\n생선과 허브를 각각 접시 영역으로 옮기세요\n배치 단계는 완료 조건이며 품질에 가산하지 않아요")
        end
    end
    if modal then
        local v=stationFood(flowTarget)
        if modal=="Reputation" then fx.repDraw()
        elseif modal=="Workshop" then fx.shopDraw()
        elseif modal=="Site" then fx.siteDraw(flowTarget)
        elseif modal=="Market" then fx.marketDraw()
        elseif modal=="Ending" then fx.endingDraw()
        elseif modal=="Opening" then
            txt(this.PanelText,"<b>"..(targetLabel(flowTarget) or "작업").."</b>\n이어서 할 준비를 하는 중…")
            visible("CR_FlowPrimary",false);txt(this.FlowSecondaryText,"닫기")
        elseif modal=="HarvestGate" then
            local node=state.stations[flowTarget];local remaining=node and node.remaining or 0
            local reason=harvestGateReason or (remaining<=0 and "NODE_EMPTY" or nil)
            local info=reason and (reasons[reason] or reason) or "채집을 준비하고 있어요"
            -- Nodes regrow day and night; show roughly when the next one comes back.
            if reason=="NODE_EMPTY" then
                -- GDD V4 0.7 E2: once today's regrowth cap (2 x headcount) is spent the node waits for tomorrow.
                local heads=0;for _ in pairs(state.participants or {}) do heads=heads+1 end
                if node and (node.regrown or 0)>=(cfg.respawnDailyPerPlayer or 2)*math.max(1,heads) then info="여기는 다 캐어요.\n오늘은 더 자라지 않아요 · 내일 다시 자라요. 다른 지점을 찾아보세요."
                else info=string.format("여기는 다 캐어요.\n약 %d초 뒤 하나가 다시 자라요. 다른 지점을 찾아보세요.",math.max(1,math.ceil((cfg.respawnSeconds or 60)-((node and node.regen) or 0)))) end
            end
            txt(this.PanelText,string.format("<b>%s</b> · 남은 수량 %d\n%s\n가방 %d개 · 식당 보관함 %d개",nodeLabels[nodeKind(flowTarget)] or "채집",remaining,info,p.bag[nodeKind(flowTarget)] or 0,b[nodeKind(flowTarget)] or 0))
            if node and (node.kind=="Tree" or node.kind=="Rock" or node.kind=="Carrot" or node.kind=="Mushroom") then txt(this.PanelText,fx.gateText(node,reason)) end
            txt(this.FlowPrimaryText,"확인");txt(this.FlowSecondaryText,"다시 시도")
            visible("CR_FlowSecondary",reason~=nil and reason~="NODE_EMPTY")
        elseif modal=="Menu" then
            local r=combination();local reg=m.registered;local slots=m.menuSlots or cfg.menuSlots or 2
            local names={HerbGrilledFish="생선구이",ClamSoup="수프",HerbTea="허브차",SeafoodSoup="해물 수프",HerbCarrot="당근구이",MushroomSkewer="버섯꼬치",MushroomRice="버섯 솥밥"};local listed,count={},0
            for _,id2 in ipairs(cfg.menuOrder or {"HerbGrilledFish","ClamSoup"}) do if reg[id2] then count=count+1;listed[#listed+1]=names[id2] or id2 end end
            -- Forecast: guests order by taste, so the board shows how many guests may come and what they like best.
            local guestsToday,tastes=place.forecast();local tasteText={}
            for _,id2 in ipairs(cfg.menuOrder or {}) do if tastes[id2] then tasteText[#tasteText+1]=(names[id2] or id2).." "..tastes[id2].."명" end end
            -- Guests keep coming while a chair is free and a dish is left (2026-11-08); the forecast only shows tastes.
            txt(this.PanelText,string.format("<b>오늘의 메뉴</b> · 메뉴판 %d / %d칸 · 의자 %d개 · 손님은 의자가 비면 계속 와요(취향: %s)\n카드를 눌러 메뉴에 올려요 · 재료 숫자 = 보관함 / 1인분 · 재료가 떨어지면 손님도 끊겨요",count,slots,#m.tableIds,table.concat(tasteText," · ")))
            visible("CR_FlowPrimary",false);txt(this.FlowSecondaryText,"밤 영업 시작");this.FlowSecondary.interactable=count>0
        elseif modal=="Box" then
            -- Ingredient box (2026-11-06): one kind per box; the amount buttons pick how many to put in or take out.
            local st=state.stations[flowTarget] or {};local names=cfg.items or {}
            txt(this.PanelText,string.format("<b>재료 상자</b> · %s\n가방: 생선 %d · 허브 %d · 조개 %d\n%s",st.item and ((names[st.item] or st.item).." "..(st.count or 0).."개") or "비어 있음",p.bag.Fish,p.bag.Herb,p.bag.Clam,st.item and "같은 재료만 더 담을 수 있어요 · 버튼으로 수량을 고르세요" or "담을 재료 버튼을 눌러 수량을 고르세요 · 한 상자에 한 종류"))
            txt(this.MixFishText,"생선 "..mix.Fish);txt(this.MixHerbText,"허브 "..mix.Herb);txt(this.MixClamText,"조개 "..mix.Clam)
            for _,k in ipairs({"Fish","Herb","Clam"}) do this["Mix"..k].interactable=not st.item or st.item==k end
            txt(this.FlowPrimaryText,"상자에 담기");txt(this.FlowSecondaryText,st.item and "상자에서 꺼내기" or "닫기")
        elseif modal=="Inventory" then
            -- Depot (user request 2026-11-08): two rows of slots (place.invDraw); drag between the Depot and the bag,
            -- tap a Depot slot to carry one ingredient to a station; the main button stores the whole bag.
            txt(this.PanelText,"<b>식당 보관함</b>\n재료를 끌어 보관함과 가방 사이로 옮겨요 · 보관함 재료를 누르면 하나를 손에 들어요")
            local bagN=0;for _,n in pairs(p.bag) do bagN=bagN+(tonumber(n) or 0) end
            txt(this.FlowPrimaryText,"가방 재료 모두 넣기");this.FlowPrimary.interactable=bagN>0
        elseif modal=="Book" then
            txt(this.PanelText," ");visible("CR_FlowPrimary",false);visible("CR_FlowSecondary",false);visible("CR_Cancel",false)
        elseif modal=="Materials" then
            -- The soup pot cooks seafood soup when a fish is loaded with the clam (star 3 recipe).
            local recipe=fx.stationRecipe(flowTarget)
            local def=(cfg.recipes or {})[recipe] or {needs={},yield=1};local needs=fx.needsAt(recipe,flowTarget)
            -- Ingredients are carried here one at a time (user request 2026-11-08); cooking uses what is loaded.
            local stock=(state.stations[flowTarget] or {}).loaded or {}
            local missing,parts=0,{}
            for _,k in ipairs(cfg.itemOrder or {"Fish","Clam","Herb"}) do local n=needs[k];if n then missing=missing+math.max(0,n-(stock[k] or 0));parts[#parts+1]=(cfg.items[k] or k).." "..(stock[k] or 0).." / "..n end end
            local hasOrder=false;for _,oid in ipairs(m.orderIds) do local o=state.orders[oid];if o.recipeId==recipe and not o.workId and (o.state=="Active" or o.state=="Queued") then hasOrder=true end end
            local blocked=(food or p.carry) and "HANDS_BUSY" or (missing>0 and "MATERIALS_MISSING") or (m.period~="Business" and "BUSINESS_REQUIRED") or (not m.registered[recipe] and "MENU_DISABLED") or (not hasOrder and "NO_UNASSIGNED_ORDER")
            local guidance=blocked and reasons[blocked] or "넣어 둔 재료로 조리를 시작해요"
            if food then guidance="손에 든 "..foodName(food).."를 서빙하거나 보관함에 내려놓으세요"
            elseif missing>0 and not p.carry then guidance="보관함에서 재료를 하나씩 들고 와 이 조리대에 넣어 주세요" end
            txt(this.PanelText,"<b>"..recipes[recipe].." · 조리 준비</b>\n조리대 재료  "..table.concat(parts," · ").."\n"..guidance)
            fx.dishArtOn("CR_FoodArt",recipe,0,-35,210,210);txt(this.FlowPrimaryText,blocked and "시작 조건 확인" or "조리 시작");this.FlowPrimary.interactable=not blocked
            txt(this.FlowSecondaryText,#((state.stations[flowTarget] or {}).loadOrder or {})>0 and "재료 회수" or "닫기")
        elseif modal=="Counter" then
            local waiting=stationFood("Depot");local dish=food or waiting
            txt(this.PanelText,"<b>음식 임시 보관</b>\n"..(dish and foodName(dish) or "빈 보관대").."\n"..(food and (waiting and "보관대가 차 있어요. 손에 든 요리를 먼저 서빙하세요" or "음식을 잠시 내려놓고 다른 요리를 시작할 수 있어요") or (waiting and waiting.stage=="Prepared" and "손질 생선을 집어 생선 화구로 옮기세요" or "맡겨 둔 음식을 다시 집어 서빙하세요")))
            art("CR_FoodArt",foodArtIndex(dish),0,-35,220,220)
            txt(this.FlowPrimaryText,food and "음식 내려놓기" or "보관한 음식 집기");this.FlowPrimary.interactable=dish~=nil and not (food and waiting)
            txt(this.FlowSecondaryText,place.boxes() and "닫기" or "재료 보관함 열기")
        elseif modal=="PlateInfo" then
            -- Plating table (2026-11-08): the dish is on the plate and waits for its topping from the Depot.
            local need=((cfg.recipes or {})[v and v.recipeId or ""] or {}).plate or {Herb=1};local parts={}
            for k,n in pairs(need) do parts[#parts+1]=((cfg.items or {})[k] or k).." "..((v and v.toppings or {})[k] or 0).." / "..n end
            txt(this.PanelText,"<b>플레이팅 테이블</b>\n"..(v and (recipes[v.recipeId] or v.recipeId) or "요리").." 접시에 올림 · 고명 "..table.concat(parts," · ").."\n보관함에서 허브를 하나 들고 와 접시 요리에 얹어요")
            fx.dishArtOn("CR_FoodArt",v and v.recipeId,0,-35,210,210);txt(this.FlowPrimaryText,"확인");txt(this.FlowSecondaryText,"닫기")
        elseif modal=="Prepared" then txt(this.PanelText,"<b>손질 완료</b>\n손질한 생선을 집어 옆 화구로 옮기세요\n손질 점수 "..math.floor(v and v.prepScore or 0));art("CR_FoodArt",5,0,-35,300,210);txt(this.FlowPrimaryText,"손질 생선 집기")
        elseif modal=="Grill" then
            local grilling=v~=nil and v.stage=="Grill" and v.heat~=nil
            txt(this.PanelText,"<b>양면 굽기</b>\n"..(grilling and (grillLine(v).."\n"..grillGuide(v,grillDrag)) or grillGuide(nil)))
            local verdict=grilling and grillVerdict(v)
            txt(this.FlowPrimaryText,verdict=="Burnt" and "폐기하기" or (verdict=="Under" and "더 굽는 중" or "불에서 내리기"))
            this.FlowPrimary.interactable=verdict~="Under"
            visible("CR_FlowSecondary",grilling);txt(this.FlowSecondaryText,"뒤집기")
        elseif modal=="Ready" then
            local soup=flowTarget=="Soup";local tea=flowTarget=="Kettle";local unit=tea and "잔" or "그릇"
            txt(this.PanelText,"<b>서빙 준비 완료</b>\n"..((soup or tea) and ((tea and "주전자에 허브차 " or "냄비에 수프 ")..(v and v.portions or 0)..unit.." 남음 · 서빙할 때마다 한 "..unit.."씩 "..(tea and "따라요" or "떠요")) or "허브 생선구이").."\n"..((soup or tea) and "최대 품질 " or "품질 ")..string.format("%.0f",v and v.score or 0)..(food and ("\n손에 든 "..foodName(food).."를 먼저 보관함에 내려놓거나 서빙하세요") or ""))
            art("CR_FoodArt",soup and 8 or (tea and 2 or 4),0,-35,220,220);txt(this.FlowPrimaryText,soup and "한 그릇 뜨기" or (tea and "한 잔 따르기" or "완성 요리 집기"));this.FlowPrimary.interactable=not food and v~=nil
        elseif modal=="Result" then
            local r=m.lastSale;local scores=r.scores or {}
            txt(this.PanelText,string.format("<b>%s · 손님 평가</b>\n%s\n최종 품질 %.0f + 취향 %d → 만족도 %d\n판매가 %d + 팁 %d = %d G · 친밀도 +%d",recipes[r.recipeId],r.recipeId=="HerbGrilledFish" and string.format("손질 %.0f · 굽기 %.0f",scores.cut or 0,scores.grill or 0) or string.format("세척 %.0f · 끓이기 %.0f · 분배 %.0f",scores.wash or 0,scores.stir or 0,scores.portion or 0),r.quality,r.bonus,r.satisfaction,r.price,r.tip,r.revenue,r.affinity));txt(this.FlowPrimaryText,"확인")
        elseif modal=="HarvestResult" then
            local h=m.lastHarvest;txt(this.PanelText,"<b>채집 완료</b>\n"..((cfg.items or {})[h.ingredient] or h.ingredient).." +"..math.floor((h.quantity or 0)+.5).."\n가방에 보관했어요")
            -- The food atlas has fish / herb / clam only; carrots and mushrooms (2026-11-10) show their icon-atlas picture.
            local own=({Fish=1,Herb=2,Clam=3})[h.ingredient];art("CR_FoodArt",own or 2,0,-35,210,210)
            if not own and arts.CR_FoodArt and fx.iconTexture and place.inv.icon[h.ingredient] then arts.CR_FoodArt.texture=fx.iconTexture;invIcon(arts.CR_FoodArt,h.ingredient,1) end
            txt(this.FlowPrimaryText,"확인")
        elseif modal=="Summary" then
            -- 16 14.1 / 17 3.3 settlement counter: the restaurant safe (sales) and my pocket (participation
            -- reward, GDD V4 10.3/10.4) are two different things, then the save marks for each.
            local s=m.summary or m.stats;local g=s.guests or {served=s.sold or 0,cancelled=0,left=0}
            local pocket=s.pocket and s.pocket[m.ownerId]
            local pocketLine=pocket and (pocket.amount or 0)>0 and string.format("참여 보상 +%d G (기본 %d + 매출 보너스 %d) · 유효 활동 %d회",pocket.amount,pocket.base,pocket.bonus,pocket.events) or (pocket and string.format("참여 보상 없음 · 서빙 %d회 · 유효 활동 %d회 (서빙 1회·활동 3회 필요)",pocket.served or 0,pocket.events or 0) or "참여 보상 없음")
            local saved=state.persistence and state.persistence.status=="Saved";local paid=#(m.walletPending or {})==0
            txt(this.PanelText,string.format("<b>%d일 영업 정산</b>\n<b>식당 금고</b>  판매 %d + 팁 %d = %d G · 손님 %d명 (판매 %d · 돌아감 %d) · 친밀도 +%d · 금고 %d G\n<b>내 주머니</b>  %s · 주머니 %d G\n재료 생선 %d · 조개 %d · 허브 %d · 완성 %d인분   |   식당 저장 %s · 보상 지급 %s",m.day,s.sales,s.tips,s.sales+s.tips,g.served+g.cancelled+g.left,g.served,g.cancelled+g.left,s.affinity,m.coins,pocketLine,m.wallet or 0,s.used.Fish,s.used.Clam,s.used.Herb,s.completed,saved and "✓" or "대기",paid and "✓" or "대기"));txt(this.FlowPrimaryText,"다음 날 시작");txt(this.FlowSecondaryText,"식당 개선")
        elseif modal=="Upgrade" then
            -- 17 5.4 sinks bought with restaurant money at the closed summary: tables (placement map). Menu board slots
            -- open with reputation stars (2026-11-10): the panel names the star that opens the next one.
            local tableCost=nextTableCost();local owned=m.menuSlots or cfg.menuSlots or 2;local nextStar=nil
            if owned<(cfg.maxMenuSlots or 4) then local n=cfg.menuSlots or 2;for _,g in ipairs(cfg.stars or {}) do for _,r in ipairs(g.rewards) do if r.kind=="menu" then n=n+r.n end end;if not nextStar and n>owned then nextStar=g.star end end end
            txt(this.PanelText,string.format("<b>식당 개선</b> · 금고 %d G\n의자 %d / %d · %s\n메뉴판 칸 %d / %d · %s\n의자는 식당 돈으로 삽니다 · 메뉴판 칸은 평판 별을 받으면 바로 열려요",m.coins,#m.tableIds,fx.tableCap(),tableCost and ("다음 의자 "..tableCost.." G") or "한도(평판 별로 확장)",owned,cfg.maxMenuSlots or 4,nextStar and ("다음 칸 ★"..nextStar.."에서 열림") or "최대"))
            txt(this.MixFishText,"의자 배치");txt(this.MixHerbText,nextStar and ("메뉴판 ★"..nextStar.." 해금") or "메뉴판 최대");txt(this.MixClamText,"처음부터 시작");this.MixHerb.interactable=false;this.MixClam.interactable=true
            txt(this.FlowPrimaryText,"정산으로");txt(this.FlowSecondaryText,"닫기")
        elseif modal=="Placement" then
            -- Cell board: every hall cell is a tile. Brown = tables, tan = their seat cells, dark = blocked, green/red =
            -- the spot being chosen (footprint strong, seat cells light). A Scene without tiles shows the old single marker.
            local grid=state.layout and state.layout.grid;local cost=nextTableCost();local valid=false;local key=place.key()
            if grid then
                if place.count~=#m.tableIds then place.count=#m.tableIds;place.reset() end
                place.clamp()
                local taken=place.taken(grid);local ok,cells,seats,zoneWhy=place.free(grid,taken,place.col,place.row,place.rotation,key)
                -- Nothing in hand: no cursor footprint, every piece is shown where it stands.
                if place.index==nil then ok,cells,seats,zoneWhy=false,nil,nil,nil end
                valid=ok
                place.zoneWhy=zoneWhy;place.zoneSet=place.zone()
                local mine={};for _,index in ipairs(seats or {}) do mine[index]="seat" end;for _,index in ipairs(cells or {}) do mine[index]="table" end
                local sx,sy,left,bottom=place.board(grid)
                -- One tile per hall cell: clones of the Scene's CR_Cell template, made the first time the board opens,
                -- so the board follows whatever hall size the Scene marker gives.
                while #place.tiles>0 and #place.tiles<grid.cols*grid.rows and not place.cloneFailed do
                    local source=place.tiles[1].ref
                    local made,copy=pcall(function() local c=this.serviceApi.uiService:Instantiate(source);if c and source.parent then c:SetParent(source.parent,sg.Vector3.New(0,0,0)) end;return c end)
                    if not made or not copy then place.cloneFailed=true;this.scriptObject:Log("[CR_PLACE] tile clone failed at "..#place.tiles.." "..tostring(copy)) break end
                    local found,raw=copy:GetComponentByType(typeof(sg.UI.RawImage));place.tiles[#place.tiles+1]={ref=copy,raw=found and raw or nil}
                end
                for i,tile in ipairs(place.tiles) do
                    local on=i<=grid.cols*grid.rows;tile.ref:SetActive(on)
                    if on then
                        local col,row=(i-1)%grid.cols+1,math.floor((i-1)/grid.cols)+1
                        tile.ref.anchoredPosition=sg.Vector2.New(left+(col-.5)*sx,bottom+(row-.5)*sy);tile.ref.sizeDelta=sg.Vector2.New(sx-3,sy-3)
                        if tile.raw then
                            local c=mine[i] and (valid and (mine[i]=="table" and {.36,.72,.4,.95} or {.62,.86,.6,.85}) or (mine[i]=="table" and {.86,.36,.3,.95} or {.94,.66,.6,.85}))
                                or (taken[i]=="table" and {.58,.4,.24,.95}) or (taken[i]=="seat" and {.84,.72,.52,.85}) or (taken[i]=="block" and {.3,.32,.32,.6})
                                -- Free cells: the cooking zone is orange, the hall stays pale.
                                or (place.zoneSet and place.zoneSet[i] and {1,.55,.15,.95}) or {.98,.96,.88,.55}
                            -- On the floor view the hall shows through the tiles.
                            tile.raw.color=sg.Color.New(c[1],c[2],c[3],c[4]*(place.live and .6 or 1))
                        end
                    end
                end
                place.shown=#place.tiles>0
                -- Selection outline (user request 2026-11-08): a white frame around the cells the piece in hand covers,
                -- with the "선택" badge above it. Four thin bars cloned from the cell template.
                place.frame=place.frame or {}
                while #place.frame<4 and #place.tiles>0 and not place.cloneFailed do
                    local source=place.tiles[1].ref
                    local made,copy=pcall(function() local c=this.serviceApi.uiService:Instantiate(source);if c and source.parent then c:SetParent(source.parent,sg.Vector3.New(0,0,0)) end;return c end)
                    if not made or not copy then place.cloneFailed=true break end
                    local found,raw=copy:GetComponentByType(typeof(sg.UI.RawImage));if found then raw.color=sg.Color.New(1,1,1,.95) end
                    place.frame[#place.frame+1]=copy
                end
                local box
                for _,index in ipairs(cells or {}) do
                    local col,row=(index-1)%grid.cols+1,math.floor((index-1)/grid.cols)+1
                    box=box or {c1=col,c2=col,r1=row,r2=row};box.c1=math.min(box.c1,col);box.c2=math.max(box.c2,col);box.r1=math.min(box.r1,row);box.r2=math.max(box.r2,row)
                end
                for b,bar in ipairs(place.frame) do
                    bar:SetActive(box~=nil)
                    if box then
                        local x1,x2,y1,y2=left+(box.c1-1)*sx-4,left+box.c2*sx+4,bottom+(box.r1-1)*sy-4,bottom+box.r2*sy+4
                        if b==1 then bar.anchoredPosition=sg.Vector2.New((x1+x2)/2,y2);bar.sizeDelta=sg.Vector2.New(x2-x1,4)
                        elseif b==2 then bar.anchoredPosition=sg.Vector2.New((x1+x2)/2,y1);bar.sizeDelta=sg.Vector2.New(x2-x1,4)
                        elseif b==3 then bar.anchoredPosition=sg.Vector2.New(x1,(y1+y2)/2);bar.sizeDelta=sg.Vector2.New(4,y2-y1)
                        else bar.anchoredPosition=sg.Vector2.New(x2,(y1+y2)/2);bar.sizeDelta=sg.Vector2.New(4,y2-y1) end
                    end
                end
                -- The target badge is a plain UI label here (its world projection is dropped so OnUpdate leaves it alone).
                shotConfig.badges.CR_TargetBadge=nil;visible("CR_TargetBadge",box~=nil)
                if box and graphics.CR_TargetBadge then graphics.CR_TargetBadge.anchoredPosition=sg.Vector2.New(left+(box.c1+box.c2-1)*sx/2,bottom+box.r2*sy+26) end
                if #place.tiles==0 then
                    local x,z=place.center(grid,place.col,place.row,place.rotation,key)
                    mark("CR_PathZone",true,.5,.5);mark(valid and "CR_PreviewGood" or "CR_PreviewBad",true,(x-grid.x0)/(grid.cols*grid.cell),(z-grid.z0)/(grid.rows*grid.cell))
                end
            end
            local target=place.index==nil and "집어 든 조각 없음" or (place.index==0 and (cost and ("새 의자 "..cost.." G") or "의자는 최대 "..(cfg.maxTables or 4).."개예요") or (key and (place.name(key).." 옮기는 중 · 무료") or "대상 없음"))
            local zoneHint=place.zoneWhy and reasons[place.zoneWhy] or (place.index==nil and "의자·조리대·상자를 누르면 집어 들어요 · 그다음 빈 칸을 누르면 그 자리에 놓아요" or (place.zoneSet and "주황 칸 = 조리 구역(조리대·재료 상자) · 밝은 칸 = 홀(의자·모닥불)" or "빈 칸을 누르거나 ←↑↓→ 로 옮겨요 · 초록 칸에 놓을 수 있어요"))
            txt(this.PanelText,grid and string.format("<b>배치 편집</b> · %s · %d열 %d행 · %d°\n%s\n←↑↓→ 이동 · Q 다음 조각 · F 회전 · E 놓기 · B 닫기",target,place.col,place.row,place.rotation,zoneHint) or "<b>배치 편집</b>\n이 캠핑장에는 배치 칸이 없어요\nScene에 CR_TableHall 표시가 필요해요")
            txt(this.MixFishText,cost and ("새 의자 "..cost.." G") or "의자 최대");this.MixFish.interactable=cost~=nil;txt(this.MixHerbText,"90° 회전");txt(this.MixClamText,"내려놓기");this.MixClam.interactable=place.index~=nil;txt(this.FlowPrimaryText,"여기에 놓기");txt(this.FlowSecondaryText,"편집 닫기");this.FlowPrimary.interactable=valid and ((place.index~=nil and place.index>0 and key~=nil) or (place.index==0 and cost~=nil))
        elseif modal=="Reset" then txt(this.PanelText,"<b>처음부터 다시 시작할까요?</b>\n1일차 낮으로 돌아가요. 식당 돈은 0 G가 되고\n재료·추가 테이블·진행 중 요리가 모두 사라져요 · 되돌릴 수 없어요");txt(this.FlowPrimaryText,"처음부터 시작");txt(this.FlowSecondaryText,"취소")
        elseif modal=="Discard" then txt(this.PanelText,"<b>진행 중 요리를 폐기할까요?</b>\n사용한 재료는 반환되지 않아요\n재료가 부족하면 연결된 미서빙 주문을 취소해요");txt(this.FlowPrimaryText,"요리 폐기 확정");txt(this.FlowSecondaryText,"취소") end
    end
    local status=actionReason and elapsed<noticeUntil and actionReason or (not open and elapsed<resumeUntil and "닫았어요 · 다시 오면 이어서 할 수 있어요") or (not open and food and deliveryHint(food))
    visible("CR_ActionNotice",type(status)=="string" and status~="")
    txt(this.ActionNoticeText,status or "")
    if pendingFlow then this.FlowPrimary.interactable=false end
    if this.Customer then this.Customer:SetActive(false) end
    -- Wild nodes (user request 2026-11-08, random spawn): each node's model stands on the candidate spot the server
    -- picked for it (st.x/y/z from the CR_Spawns markers) and shows only while it has something left. An emptied
    -- node disappears and regrows on another free spot; fish swim at their spot (fx.nodeBob, every frame).
    fx.fishAt={}
    -- Fish3 (2026-11-09) has no Inspector slot: its model is the Scene object CR_Camp/CR_Fish3, found once by name.
    if fx.fish3==nil then fx.fish3=this.serviceApi.world:Find("CR_Fish3",typeof(sg.WorldObject)) or false end
    -- Carrot / mushroom nodes (2026-11-10) had no model: CR_Camp/CR_NodeLooks/CR_Look_<Key> (KawaiiLand carrot plant /
    -- mushroom prefabs) are found once by name and shown like the other nodes while something is left.
    if fx.looks==nil then fx.looks={};for _,k in ipairs({"Carrot1","Carrot2","Carrot3","Mushroom1","Mushroom2","Mushroom3"}) do fx.looks[k]=this.serviceApi.world:Find("CR_Look_"..k,typeof(sg.WorldObject)) or nil end end
    local shows={Fish1=this.FishDisplay,Fish2=this.Fish2Display,Fish3=fx.fish3 or nil,Herb1=this.HerbDisplay,Herb2=this.Herb2Display,Herb3=this.Herb3Display,Clam1=this.ClamDisplay,Clam2=this.Clam2Display,Clam3=this.Clam3Display}
    for k,ref in pairs(fx.looks) do shows[k]=ref end
    for key,ref in pairs(shows) do
        local st=state.stations[key];local kind=nodeKind(key)
        local look=nodeLook[key]
        if not look then look={ry=ref.localEulerAngles.y};nodeLook[key]=look end
        local on=kind~=nil and (st.remaining or 0)>0
        ref:SetActive(on)
        if on and (look.x~=st.x or look.z~=st.z) then look.x,look.z=st.x,st.z;moveWorld(ref,st.x,st.y,st.z,look.ry) end
        if on and kind=="Fish" then fx.fishAt[key]={ref=ref,x=st.x,y=st.y,z=st.z,ry=look.ry} end
    end
    -- Guest line (user request 2026-11-06): queued guests stand one behind the other at the Scene's guest entry,
    -- away from the hall, and the head of the line walks in. Each guest keeps one visual for the whole visit
    -- (its place in the day's order list) while the day has no more guests than visuals.
    local guests={}
    place.queue=nil
    do
        local slots=(cfg.maxTables or 4)*(cfg.tableSeats or 2);local shown,line=0,0
        for i,oid in ipairs(m.orderIds) do local o=state.orders[oid]
            if o.customerState~="Exited" then
                shown=shown+1;guests[#m.orderIds<=slots and i or shown]=o
                if o.customerState=="Queued" then line=line+1;o.line=line end
            end
        end
        local entry=state.layout and state.layout.entry;local grid=state.layout and state.layout.grid
        if entry then
            local dx,dz=0,-1
            if grid then local ax,az=entry.x-(grid.x0+grid.cols*grid.cell/2),entry.z-(grid.z0+grid.rows*grid.cell/2);local len=math.sqrt(ax*ax+az*az);if len>.1 then dx,dz=ax/len,az/len end end
            place.queue={x=entry.x,z=entry.z,dx=dx,dz=dz}
        end
    end
    -- GDD V4 0.7 E3: one visual per seat (tables x seats); a guest stands at its seat offset, rotated with the table.
    for i=1,(cfg.maxTables or 4)*(cfg.tableSeats or 2) do
        local ref=worlds["CR_Guest"..i];local o=guests[i];local queued=o and o.customerState=="Queued" and o or nil;if queued then o=nil end
        fx.dishArtOn("CR_OrderBadge"..i,o and not open and not o.rewarded and o.recipeId or nil)
        -- Guests walk in from the Scene's guest entry marker (state.layout.entry); without one they appear at the seat.
        if ref then ref:SetActive(o~=nil);if o then local st=state.stations[o.tableId];local at=m.layout[o.tableId];local entry=state.layout and state.layout.entry or nil;local off=(cfg.seatOffsets or {})[o.seat or 1] or {x=0,z=0};local a=math.rad(at and at.rotation or 0);local sx,sz=st.x+off.x*math.cos(a)+off.z*math.sin(a),st.z-off.x*math.sin(a)+off.z*math.cos(a);local t=1;if not entry then entry={x=sx,z=sz} elseif o.customerState=="Entering" then t=0 elseif o.customerState=="Walking" then t=math.min(1,o.customerTime/(cfg.walkSeconds or 2)) elseif o.customerState=="Leaving" then t=1-math.min(1,o.customerTime/(cfg.exitSeconds or 2)) end;local gx,gy,gz=entry.x+(sx-entry.x)*t,place.ground(st),entry.z+(sz-entry.z)*t;moveWorld(ref,gx,gy,gz,0);project("CR_OrderBadge"..i,gx,gy+2.7,gz) end end
        -- Chairs: a guest who has arrived sits on the chair (cfg.seatHeight above the ground); the order badge rises with it.
        if ref and o and (cfg.seatHeight or 0)>0 and o.customerState~="Entering" and o.customerState~="Walking" and o.customerState~="Leaving" then
            local st=state.stations[o.tableId];local gy=place.ground(st)+cfg.seatHeight
            moveWorld(ref,st.x,gy,st.z,0);project("CR_OrderBadge"..i,st.x,gy+2.7,st.z)
        end
        -- Guest wait (GDD V4 7.1): the order badge turns orange in the last 30 s and red in the last 10 s.
        if o and arts["CR_OrderBadge"..i] then
            local left=type(o.patienceLeft)=="number" and not o.rewarded and o.patienceLeft or 999
            local c=left<=10 and {1,.45,.4} or (left<=30 and {1,.78,.45} or {1,1,1})
            arts["CR_OrderBadge"..i].color=sg.Color.New(c[1],c[2],c[3],1)
        end
        if ref and queued and place.queue then local q=place.queue;ref:SetActive(true);moveWorld(ref,q.x+q.dx*1.3*queued.line,place.ground(),q.z+q.dz*1.3*queued.line,0) end
    end
    for i=1,(cfg.maxTables or 4) do local key2=i==1 and "Table" or "Table"..i;local ref=i==1 and worlds.Table or worlds["CR_Table"..i];local at=m.layout[key2];if ref then ref:SetActive(at~=nil);if at then moveWorld(ref,at.x,place.ground(state.stations[key2]),at.z,at.rotation) end end end
    if worlds.CR_TablePreview then local grid=state.layout and state.layout.grid;local on=modal=="Placement" and grid~=nil;worlds.CR_TablePreview:SetActive(on);if on then local x,z=place.center(grid,place.col,place.row,place.rotation);moveWorld(worlds.CR_TablePreview,x,place.ground()+.12,z,place.rotation) end end
    -- The table preview is for tables only; the other pieces show on the cell board.
    if worlds.CR_TablePreview and modal=="Placement" and place.index~=0 then worlds.CR_TablePreview:SetActive(false) end
    -- Movable pieces stand where the layout puts them; one the owner never placed keeps its Scene spot.
    for key,g in pairs(place.groups or {}) do local at=m.layout[key];if at and at.col then moveWorld(g.ref,at.x,g.y,at.z,at.rotation) else moveWorld(g.ref,g.x,g.y,g.z,0) end end
    -- The piece in hand (edit view) floats over the cursor cell instead of standing on its spot.
    if modal=="Placement" and place.index and place.index>0 then
        local key=place.key();local grid=state.layout and state.layout.grid
        if key and grid then
            local g=place.groups and place.groups[key];local ref=place.single(key) and (g and g.ref) or (key=="Table" and worlds.Table or worlds["CR_"..key])
            if ref then local x,z=place.center(grid,place.col,place.row,place.rotation,key);moveWorld(ref,x,(g and g.y or place.ground())+.3,z,place.rotation) end
        end
    end
    -- A filled ingredient box shows its ingredient icon above it (atlas: 1 fish, 2 herb, 3 clam).
    for i,key in ipairs(cfg.boxes or {}) do
        local st=state.stations[key];local index=st and st.item and not open and not place.menuUp and ({Fish=1,Herb=2,Clam=3})[st.item] or nil
        art("CR_BoxBadge"..i,index)
        -- An icon whose box is far up the screen would sit on the HUD plate: hide it there (HUD bottom edge is about y 244).
        if index then project("CR_BoxBadge"..i,st.x,st.y+1.7,st.z);local g=graphics["CR_BoxBadge"..i];if g and g.anchoredPosition.y>200 then g:SetActive(false) end end
    end
    place.pinsDraw(open,near and key or nil)
    place.outlineDraw((near and not open and not place.menuUp) and key or nil)
    if ambientPeriod~=m.period and this.serviceApi.environmentService then
        -- Period change: the ambient colour now blends over ambientBlend seconds (updateAmbient) instead of an instant swap.
        ambientPeriod=m.period;local target=m.period=="Business" and amb.night or amb.day
        -- First snapshot: apply at once (no blend source yet); later changes blend from the previous target.
        local first=not amb.to
        if first then local settings=this.serviceApi.environmentService.renderSetting;if settings then settings.ambientLight=sg.Color.New(target[1],target[2],target[3],1) end end
        amb.from=amb.to or target;amb.to=target;amb.start=elapsed
        -- Lanterns follow the period: instantly on the first snapshot, in sequence on a later change.
        setLanterns(m.period=="Business",first)
        -- Sky follows the period: NightSky while open; back to the scene's empty skybox (the current clear sky) after closing.
        -- amb.sky remembers that this client set the night sky, so a day start never calls SetSkyBox(nil) and its warning.
        local render=this.NightSky and this.serviceApi.environmentService.renderSetting
        if render then if m.period=="Business" then render:SetSkyBox(this.NightSky);amb.sky=true elseif amb.sky then render:SetSkyBox(nil);amb.sky=false end end
    end
    if worlds.DayLight then worlds.DayLight:SetActive(m.period~="Business") end
    if worlds.NightLight then worlds.NightLight:SetActive(m.period=="Business") end
    local localPlayer=this.serviceApi.playerService.localPlayer
    fx.showFood(food)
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
        -- The Boil sound now marks foam rising (Snapshot), not every stir.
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
                local ready,perfect,warn=grillLimits()
                if value>=warn then tint("CR_HeatFill"..i,1,.3,.2,1)
                elseif value>=ready and value<=perfect then tint("CR_HeatFill"..i,.45,1,.45,1)
                else tint("CR_HeatFill"..i,1,.8,.5,1) end
            end
        end
    end
    -- Only a well-judged cut sparkles [hypothesis: 60+]; every cut still chops.
    local cutFlash=(cut or mode=="Prepared") and elapsed-fx.cutAt<.4 and (fx.cutScore or 0)>=60 and cutRelease~=nil
    local shine=plated and age<2.1
    visible("CR_FxSpark",cutFlash or shine)
    if cutFlash then
        local t=(elapsed-fx.cutAt)/.4
        pose("CR_FxSpark",cutRelease.x,cutRelease.y,45+t*35,45+t*35,t*25)
        tint("CR_FxSpark",1,1,1,1-t)
    elseif plated then
        local ease=1-math.exp(-age*8)
        local bounce=1+.035*math.sin(age*11)*math.exp(-age*2)
        local size=(205+45*ease)*bounce
        pose("CR_FoodArt",0,-35,size,size,0)
        pose("CR_FxSpark",128+math.sin(age*2)*8,-12,68+age*12,68+age*12,age*15)
        tint("CR_FxSpark",1,1,1,math.max(0,1-age/2.1))
    end
    -- Carry the dish model smoothly, instead of only at the 5 Hz snapshot UI rate.
    local held=p.slots[1] or p.slots["1"]
    if held then fx.showFood(state.items[held],math.sin(elapsed*2.2)*.012) end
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
    if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(0,225);captionEntity.sizeDelta=sg.Vector2.New(720,135) end
    this.Panel.sizeDelta=sg.Vector2.New(1060,650)
    -- 17 3.4: close at the top left (far from the thumbs, ~56dp), discard at the top right, apart from the bottom buttons.
    pose("CR_Cancel",-455,270,140,104);pose("CR_Discard",445,274,160,88)
    visible("CR_CloseTool",false)
    for _,n in ipairs(herbNames) do visible(n,false) end
    for _,n in ipairs(refNames) do visible(n,false) end
    pose("CR_Alternate",460,-272,210,104)
    pose("CR_FlowPrimary",-175,-266,300,96);pose("CR_FlowSecondary",175,-266,300,96)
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
    pose("CR_Cancel",-560,304,140,104)
    pose("CR_HerbTitle",-215,289,490,88)
    if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(-215,289);captionEntity.sizeDelta=sg.Vector2.New(465,76) end
    visible("CR_HerbTitle",true)
    visible("CR_HerbFooter",mode=="Herb" and modal~="HarvestGate")
    visible("CR_FishFooter",mode=="Fish" and modal~="HarvestGate")
    visible("CR_ClamFooter",mode=="Clam" and modal~="HarvestGate")
end
local function drawHerb(p,f)
    local rem=nodeLeft(p)
    pose("CR_Cancel",-560,304,140,104)
    if herbViewTask~=p.taskId then herbViewTask=p.taskId;herbStartRemaining=rem;herbReturn=nil end
    if panelImage and arts.CR_HerbBackdrop then
        panelImage.texture=originalArt.CR_HerbBackdrop.texture;panelImage.uvRect=sg.Rect.New(0,0,1,1);panelImage.color=sg.Color.New(1,1,1,1)
    end
    visible("CR_FarmBasket",false);visible("CR_HerbBackdrop",false)
    farmHeader("Herb")
    refImage("CR_RefBasket","CR_RefBasket",0,228,178,178)
    pose("CR_HerbBasketLabel",0,127,138,32);visible("CR_HerbBasketLabel",true)
    visible("CR_HerbHeld",false);visible("CR_HerbHeldShadow",false)
    local shaking=herbShake and elapsed-herbShake.at<1.2
    local message=rem==0 and "오늘의 채집을 마쳤어요" or (shaking and "아직 어린잎이에요 · 조금 더 자라게 두세요") or (f.result or "밝은 큰 잎을 톡 눌러요")
    txt(this.PanelText,"<b>허브 채집</b>  ·  남은 "..string.format("%.0f",rem).."개\n<size=20>"..message.."</size>")
    local held=pointerId~=nil and herbDrag.index or herbReturn and herbReturn.index
    for i,v in ipairs(state.config.leaves) do
        local style=herbStyle[i];local shown=not f.leaves[i] and (not v.mature or rem>0) and held~=i
        visible("CR_Leaf"..i,shown)
        if i<=3 then visible("CR_HerbShadow"..i,shown) end
        if shown then
            -- Tiny angular sway leaves the hit geometry stable and never moves the camera.
            local angle=style.angle+math.sin(elapsed*1.3+i)*1.3
            -- A tapped young leaf shakes for half a second ("not yet"); nothing else happens.
            local age=herbShake and herbShake.index==i and elapsed-herbShake.at
            if age and age<.5 then angle=angle+math.sin(age*40)*8*(1-age/.5) end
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
        -- Tap: the pressed leaf swells in place, then flies to the basket once the server picks it.
        local style=herbStyle[held];local x,y=style.x,style.y;local scale,alpha=1.06,1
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
-- Building materials (user request 2026-11-08): loose wood / stone, the tree and rock panels and the workshop repair.
-- Kept in fx: the main chunk is at Lua's 200-local limit.
fx.matName={Wood="나무",Stone="돌"}
function fx.matLabel(key,st)
    if st.kind=="Site" then local need=((state.config or {}).builds or {})[st.gives] or {};return (need.name or st.gives or "건설").." 터" end
    if st.kind=="Market" then return "입구 광장 시장 · 쌀" end
    if st.kind=="Pickup" then return st.gives=="Wood" and "나뭇가지" or "돌멩이" end
    if st.kind=="Tree" or st.kind=="Rock" then return string.format("%s · 오늘 %d번 더",st.kind=="Tree" and "나무" or "바위",math.floor((st.remaining or 0)+.5)) end
    return "목공소 터"
end
function fx.shopState() return ((state.metadata.builds or {}).Workshop) or {stage="Broken",Wood=0,Stone=0} end
-- Use button text near a material station, or nil for every other station.
function fx.useLabel(st)
    if not st then return nil end
    if st.kind=="Pickup" then return st.gives=="Wood" and "나뭇가지 줍기" or "돌 줍기" end
    if st.kind=="Tree" then return "도끼로 나무 패기" end
    if st.kind=="Rock" then return "바위 굴려 빼기" end
    if st.kind=="Workshop" then local b=fx.shopState();return b.stage=="Built" and "목공소 · 건설 준비" or (b.stage=="Building" and "목공소 · 오늘 밤 수리" or "목공소 수리하기") end
    if st.kind=="Site" then return "건설 터 보기" end
    if st.kind=="Market" then return "시장에서 쌀 사기" end
end
-- Workshop panel: what the repair still needs, what the restaurant has, and one button that hands it all in.
function fx.shopDraw()
    if fx.shopState().stage=="Built" then return fx.boardDraw() end
    local m=state.metadata;local need=((state.config or {}).builds or {}).Workshop or {Wood=6,Stone=4}
    local b=fx.shopState();local mt=m.materials or {};local lines={}
    for _,item in ipairs({"Wood","Stone"}) do
        lines[#lines+1]=fx.repLine(fx.matName[item].." 넣기",b[item] or 0,need[item] or 0)..string.format("   <size=85%%>(가진 %s %d)</size>",fx.matName[item],math.floor((mt[item] or 0)+.5))
    end
    local text
    if b.stage=="Built" then text="<b>목공소</b> · 수리 완료!\n캠핑장을 짓는 본부가 생겼어요. 다음 건설은 여기서 준비해요."
    elseif b.stage=="Building" then text="<b>목공소 수리</b> · 자재를 모두 넣었어요\n오늘 밤 수리를 마치고 내일 아침에 완성돼요.\n"..table.concat(lines,"\n")
    else text="<b>목공소 수리</b> · 무너진 작업장을 고쳐요 (0 G)\n홀의 돌·그루터기, 숲의 나뭇가지·나무·바위에서 자재를 모아요.\n"..table.concat(lines,"\n") end
    txt(this.PanelText,text)
    local can=b.stage=="Broken" and (((mt.Wood or 0)>0 and (b.Wood or 0)<(need.Wood or 0)) or ((mt.Stone or 0)>0 and (b.Stone or 0)<(need.Stone or 0)))
    visible("CR_FlowPrimary",b.stage=="Broken");txt(this.FlowPrimaryText,can and "가진 자재 넣기" or "자재가 더 필요해요");this.FlowPrimary.interactable=can==true
    txt(this.FlowSecondaryText,"닫기")
end
function fx.gatherText(p,f)
    local g=(state.config or {}).gather or {}
    if p.harvest=="Carrot" or p.harvest=="Mushroom" then return fx.growText(p,f) end
    if p.harvest=="Tree" then txt(this.PanelText,string.format("<b>도끼질</b> · %d / %d\n<size=20>%s</size>",math.floor((f.hits or 0)+.5),g.chopHits or 3,f.result or "도끼를 위에서 아래로 힘껏 내려요"))
    else
        -- Rock, carrot and mushroom share the wiggle-and-flick (growth slice); only the words differ.
        local title=p.harvest=="Carrot" and "당근 뽑기" or (p.harvest=="Mushroom" and "버섯 비틀어 따기" or "바위 굴려 빼기")
        local hint=p.harvest=="Carrot" and "잎을 잡고 좌우로 흔든 뒤 위로 튕겨 뽑아요" or (p.harvest=="Mushroom" and "밑동을 잡고 좌우로 비튼 뒤 위로 톡 따요" or "바위를 누른 채 좌우로 흔든 뒤 위로 튕겨요")
        local left=p.harvest~="Rock" and string.format("   <size=80%%>(가방 %d / %d)</size>",fx.bagCount(p),((state.config or {}).bagCapacity or 12)+(((state.metadata.rep or {}).perks or {}).bag or 0)) or ""
        txt(this.PanelText,string.format("<b>%s</b> · 흔들기 %d / %d%s\n<size=20>%s</size>",title,math.floor(math.min(f.wiggles or 0,g.pryWiggles or 4)+.5),g.pryWiggles or 4,left,f.result or hint))
    end
end
function fx.gateText(node,reason)
    local name=({Tree="나무",Rock="바위",Carrot="당근",Mushroom="버섯"})[node.kind] or "바위"
    if reason=="NODE_EMPTY" or (node.remaining or 0)<=0 then return "<b>"..name.."</b>\n오늘은 더 얻을 수 없어요 · 내일 다시 와요" end
    if reason then return "<b>"..name.."</b>\n"..(reasons[reason] or reason) end
    return "<b>"..name.."</b>\n"..(node.kind=="Tree" and "도끼를 꺼내는 중…" or (node.kind=="Rock" and "바위를 살펴보는 중…" or "잎을 고르는 중…"))
end
-- Panel backdrop of a growth mini-game (2026-11-11): its own first-person picture (CR_Ref<key>Backdrop) untinted, or
-- the herb backdrop tinted r,g,b when the Scene has no such picture.
fx.backdropKeys={Tree="Tree",Rock="Rock",Carrot="Garden",Mushroom="Mushroom",Saw="Bench",Chisel="Bench",Ending="Fire"}
function fx.backdrop(mode,r,g,b)
    if not panelImage then return end
    local own=originalArt["CR_Ref"..(fx.backdropKeys[mode] or "").."Backdrop"]
    local source=own or originalArt.CR_HerbBackdrop;if not source then return end
    panelImage.texture=source.texture;panelImage.uvRect=sg.Rect.New(0,0,1,1)
    panelImage.color=own and sg.Color.New(1,1,1,1) or sg.Color.New(r,g,b,1)
end
-- Close-up art for the tree / rock panels (UI/Farming/gather_*.png on CR_RefTrunk/Axe/Rock/Dirt/Chip). A hit shakes
-- the trunk and throws a chip; the rock tilts with the finger, rises as it loosens and pops out when it comes free.
function fx.drawGather(mode,p,f)
    farmHeader(mode)
    fx.backdrop(mode,.86,.92,.8)
    visible("CR_FarmBasket",false);visible("CR_HerbBackdrop",false)
    local g=(state.config or {}).gather or {}
    local gv=fx.gatherView or {};fx.gatherView=gv
    -- The pop comes from the last piece of wood / stone, or (carrot, mushroom) from the last harvest into the bag.
    local lm=(mode=="Carrot" or mode=="Mushroom") and state.metadata.lastHarvest or state.metadata.lastMaterial
    if gv.task~=p.taskId then gv.task=p.taskId;gv.hits=f.hits or 0;gv.hitAt=-10;gv.popAt=nil;gv.mat=lm and lm.id end
    if lm and lm.id~=gv.mat then gv.mat=lm.id;if (lm.key or lm.node)==p.node then gv.popAt=elapsed;sound("Pickup",.9) end end
    local pop=gv.popAt and elapsed-gv.popAt<.5 and (elapsed-gv.popAt)/.5 or nil
    local held=pointerId~=nil
    if mode=="Carrot" or mode=="Mushroom" then return fx.drawGrow(mode,p,f,gv,pop,held) end
    if mode=="Tree" then
        if (f.hits or 0)~=gv.hits then if (f.hits or 0)>gv.hits then gv.hitAt=elapsed;sound("Chop",.9) end;gv.hits=f.hits or 0 end
        local age=elapsed-gv.hitAt;local shake=age<.3 and math.sin(age*60)*6*(1-age/.3) or 0
        refAt("CR_RefTrunk","CR_RefTrunk",.4,.47,300,375,shake)
        if pop then refAt("CR_RefChip","CR_RefChip",.5+.4*pop,.45+.4*pop,120,75,pop*300,1-pop)
        elseif age<.45 then local t=age/.45;refAt("CR_RefChip","CR_RefChip",.5+.25*t,.45+.3*t-.35*t*t,80,50,t*400,1-t*.6) end
        refAt("CR_RefAxe","CR_RefAxe",held and touchX or .74,held and touchY or .62,150,300,held and (touchY>.5 and -35 or 55) or -20)
    else
        local need=g.pryWiggles or 4;local w=math.min(f.wiggles or 0,need)
        local tilt=held and (.5-touchX)*40 or 0;local lift=(w/need)*.05+(pop and .5*pop or 0)
        local art2=mode=="Rock" and "CR_RefRock" or (mode=="Carrot" and "CR_RefCarrot" or "CR_RefMushroom")
        refAt(art2,art2,.42,(mode=="Rock" and .36 or .44)+lift,mode=="Rock" and 340 or 230,mode=="Rock" and 267 or 300,tilt,pop and 1-pop or 1)
        refAt("CR_RefDirt","CR_RefDirt",.42,.2,560,190,0,1)
    end
end
-- Every frame: picked-up pieces vanish from the world, the workshop shows its broken or repaired look, and each new
-- piece says what the restaurant now has.
function fx.materialsTick()
    if not state then return end
    local world=this.serviceApi.world
    fx.matRefs=fx.matRefs or {};fx.matOn=fx.matOn or {}
    for key,st in pairs(state.stations) do
        if st.kind=="Pickup" then
            local ref=fx.matRefs[key];if ref==nil then ref=world:Find("CR_Mat_"..key,typeof(sg.WorldObject)) or false;fx.matRefs[key]=ref end
            local on=not st.gone
            if ref and fx.matOn[key]~=on then fx.matOn[key]=on;ref:SetActive(on) end
        end
    end
    fx.siteTick()
    local stage=fx.shopState().stage
    if fx.shopStage~=stage then
        if fx.shopBroken==nil then fx.shopBroken=world:Find("CR_WorkshopBroken",typeof(sg.WorldObject)) or false end
        if fx.shopBuilt==nil then fx.shopBuilt=world:Find("CR_WorkshopBuilt",typeof(sg.WorldObject)) or false end
        if fx.shopBroken then fx.shopBroken:SetActive(stage~="Built") end
        if fx.shopBuilt then fx.shopBuilt:SetActive(stage=="Built") end
        if fx.shopStage~=nil and stage=="Built" then actionReason="목공소 수리 완료! 캠핑장 건설 본부가 생겼어요";noticeUntil=elapsed+5;dirty=true;sound("Complete") end
        fx.shopStage=stage
    end
    local lm=state.metadata.lastMaterial;local id=lm and lm.id or false
    if fx.matSeen==nil then fx.matSeen=id
    elseif id and id~=fx.matSeen then
        fx.matSeen=id;local mt=state.metadata.materials or {}
        actionReason=string.format("%s +1 · 가진 나무 %d · 돌 %d",fx.matName[lm.item] or lm.item,math.floor((mt.Wood or 0)+.5),math.floor((mt.Stone or 0)+.5))
        noticeUntil=elapsed+2.5;dirty=true
        local p=player();if not (p and p.farming) then sound("Pickup",.9) end
    end
end
-- Workshop build flow (12 growth plan 5, step 3): blueprint board, part panels (saw, chisel), site signs and the
-- finished facilities. The server owns blueprints, parts, money and the night install; this is presentation only.
fx.partName={Plank="판자",Cut="다듬은 돌"}
function fx.blueprints()
    local list={};for key,b in pairs((state.config or {}).builds or {}) do if key~="Workshop" then list[#list+1]={key=key,b=b} end end
    table.sort(list,function(a,b) return (a.b.order or 9)<(b.b.order or 9) end);return list
end
function fx.buildOf(key) return ((state.metadata.builds or {})[key or ""]) or {stage="Broken"} end
function fx.campGrade() local n=0;for _,b in pairs(state.metadata.builds or {}) do if b.stage=="Built" then n=n+1 end end;return n end
-- What the board's main button does next for the chosen blueprint: saw a plank, chisel a stone, start, or nothing.
function fx.boardNext()
    local m=state.metadata;local cfg=state.config or {};local key=m.blueprint;local need=key and (cfg.builds or {})[key]
    if not need then return nil,"설계도를 골라요" end
    local b=fx.buildOf(key);if b.stage~="Broken" then return nil,b.stage=="Built" and "완성된 시설이에요" or "오늘 밤 설치돼요" end
    if m.period=="Business" then return nil,"영업 중에는 쉬어요" end
    local parts=m.parts or {};local mt=m.materials or {};local cp=cfg.parts or {}
    for _,part in ipairs({"Plank","Cut"}) do
        if (parts[part] or 0)<(need[part] or 0) then
            local pn=cp[part] or {};local ok=true;local cost={}
            for _,item in ipairs({"Wood","Stone"}) do if (pn[item] or 0)>0 then cost[#cost+1]=fx.matName[item].." "..pn[item];if (mt[item] or 0)<pn[item] then ok=false end end end
            if ok then return {action="Craft",part=part},string.format("%s %s (%s)",fx.partName[part],part=="Plank" and "켜기" or "만들기",table.concat(cost," · ")) end
        end
    end
    for _,part in ipairs({"Plank","Cut"}) do if (parts[part] or 0)<(need[part] or 0) then return nil,"자재가 더 필요해요" end end
    for _,o in pairs(m.builds or {}) do if o.stage=="Building" then return nil,"다른 건설이 진행 중이에요" end end
    if (m.coins or 0)<(need.cost or 0) then return nil,string.format("금고가 부족해요 (%d G)",need.cost or 0) end
    return {action="BuildStart"},string.format("건설 시작 (%d G)",need.cost or 0)
end
function fx.boardPrimary()
    local nx=fx.boardNext();if not nx then return end
    if nx.action=="Craft" then send("Craft","Workshop",{part=nx.part});fx.craftReturn="pending";fx.craftAt=elapsed;modal=nil
    else send("BuildStart","Workshop",{blueprint=state.metadata.blueprint}) end
end
function fx.boardPick(i) local bp=fx.blueprints()[i];if bp then send("PickBlueprint","Workshop",{blueprint=bp.key}) end end
function fx.boardDraw()
    local m=state.metadata;local cfg=state.config or {};local parts=m.parts or {};local mt=m.materials or {}
    local key=m.blueprint;local need=key and (cfg.builds or {})[key]
    local lines={string.format("<b>목공소</b> · 캠핑장 등급 %d · 금고 %d G\n가진 나무 %d · 돌 %d   |   창고 판자 %d · 다듬은 돌 %d",fx.campGrade(),math.floor((m.coins or 0)+.5),
        math.floor((mt.Wood or 0)+.5),math.floor((mt.Stone or 0)+.5),math.floor((parts.Plank or 0)+.5),math.floor((parts.Cut or 0)+.5))}
    if need then
        local b=fx.buildOf(key)
        lines[#lines+1]=string.format("<b>%s</b> · %s",need.name or key,need.effect or "")
        if b.stage=="Broken" then lines[#lines+1]=fx.repLine("판자",parts.Plank or 0,need.Plank or 0).."\n"..fx.repLine("다듬은 돌",parts.Cut or 0,need.Cut or 0).."   금고 "..(need.cost or 0).." G"
        else lines[#lines+1]=b.stage=="Built" and "완성!" or "부품을 모두 보냈어요 · 오늘 밤 설치하고 내일 아침 완성돼요" end
    else lines[#lines+1]="아래에서 지을 시설의 설계도를 골라요 · 원자재는 여기서 부품으로 만들어요" end
    txt(this.PanelText,table.concat(lines,"\n"))
    local nx,label=fx.boardNext()
    visible("CR_FlowPrimary",true);txt(this.FlowPrimaryText,label or "");this.FlowPrimary.interactable=nx~=nil
    local bps=fx.blueprints()
    for i,k in ipairs({"Fish","Herb","Clam"}) do
        local bp=bps[i];visible("CR_Mix"..k,bp~=nil)
        if bp then
            local st=fx.buildOf(bp.key).stage;local locked=(bp.b.star or 1)>((m.rep and m.rep.star) or 1)
            txt(this["Mix"..k.."Text"],(m.blueprint==bp.key and "▶ " or "")..(bp.b.name or bp.key)..(st=="Built" and " ✓" or (st=="Building" and " · 설치 중" or (locked and (" ★"..bp.b.star) or ""))))
            this["Mix"..k].interactable=st=="Broken" and not locked
        end
    end
    txt(this.FlowSecondaryText,"닫기")
end
-- Site sign: what the facility needs and where it stands; the work itself happens at the workshop.
function fx.siteDraw(key)
    local st=state.stations[key];local bk=st and st.gives;local need=bk and ((state.config or {}).builds or {})[bk] or {}
    local b=fx.buildOf(bk);local shop=fx.shopState().stage=="Built"
    local text=b.stage=="Built" and ("완성된 시설이에요 · "..(need.effect or "")) or (b.stage=="Building" and "부품이 도착했어요 · 오늘 밤 설치하고 내일 아침 완성돼요"
        or (shop and "서쪽 숲 목공소에서 설계도를 골라 부품을 준비하세요" or "먼저 서쪽 숲의 무너진 목공소를 고쳐야 해요"))
    txt(this.PanelText,string.format("<b>%s 터</b> · 판자 %d · 다듬은 돌 %d · %d G\n%s",need.name or bk or "",need.Plank or 0,need.Cut or 0,need.cost or 0,text))
    visible("CR_FlowPrimary",false);txt(this.FlowSecondaryText,"닫기")
end
function fx.craftText(p,f)
    local g=(state.config or {}).craft or {};local parts=state.metadata.parts or {}
    if p.harvest=="Saw" then txt(this.PanelText,string.format("<b>판자 켜기</b> · %d / %d   <size=80%%>(창고 판자 %d)</size>\n<size=20>%s</size>",math.floor((f.strokes or 0)+.5),g.sawStrokes or 6,math.floor((parts.Plank or 0)+.5),f.result or "톱을 점선 위에 대고 좌우로 밀고 당겨요"))
    else txt(this.PanelText,string.format("<b>돌 다듬기</b> · %d / %d   <size=80%%>(창고 다듬은 돌 %d)</size>\n<size=20>%s</size>",math.floor((f.taps or 0)+.5),#(g.cracks or {}),math.floor((parts.Cut or 0)+.5),f.result or "빛나는 금을 정으로 톡 쳐요")) end
end
-- Part panels: the log sits on the pencil line and the saw follows the finger; the stone shows its cracks, the next
-- one glows, and the chisel follows the finger. A finished part jumps away with a chip.
function fx.drawCraft(mode,p,f)
    farmHeader(mode)
    fx.backdrop(mode,.9,.84,.72)
    visible("CR_FarmBasket",false);visible("CR_HerbBackdrop",false)
    local g=(state.config or {}).craft or {};local cv=fx.craftView or {};fx.craftView=cv
    local lp=state.metadata.lastPart
    if cv.task~=p.taskId then cv.task=p.taskId;cv.n=0;cv.hitAt=-10;cv.popAt=nil;cv.part=lp and lp.id end
    if lp and lp.id~=cv.part then cv.part=lp.id;cv.popAt=elapsed;sound("Complete",.8) end
    local pop=cv.popAt and elapsed-cv.popAt<.5 and (elapsed-cv.popAt)/.5 or nil
    local held=pointerId~=nil
    if mode=="Saw" then
        local n=f.strokes or 0;if n~=cv.n then if n>cv.n then cv.hitAt=elapsed;sound("Slice",.7) end;cv.n=n end
        local age=elapsed-cv.hitAt;local shake=age<.15 and math.sin(age*80)*3 or 0
        refAt("CR_RefLog","CR_RefLog",.5,(g.sawLine or .5)-(pop and .3*pop or 0),800,300,shake,pop and 1-pop or 1)
        refAt("CR_RefSaw","CR_RefSaw",held and touchX or .8,(held and touchY or (g.sawLine or .5))+.13,300,214,0)
    else
        local n=f.taps or 0;if n~=cv.n then if n>cv.n then cv.hitAt=elapsed;sound("Pick",.9) end;cv.n=n end
        local age=elapsed-cv.hitAt;local shake=age<.2 and math.sin(age*70)*4*(1-age/.2) or 0
        refAt("CR_RefBlock","CR_RefBlock",.5,.42,470,403,shake,pop and 1-pop or 1)
        for i,c in ipairs(g.cracks or {}) do
            local done=i<=n
            refAt("CR_RefCrack"..i,"CR_RefCrack"..i,c.x,c.y,done and 70 or 120,done and 52 or 90,(i*37)%60-30,pop and 0 or (done and .35 or 1))
        end
        local nextC=(g.cracks or {})[n+1]
        if nextC and not pop then local pulse=1+.08*math.sin(elapsed*6);refAt("CR_RefMark","CR_RefMark",nextC.x,nextC.y,150*pulse,150*pulse,0,.9) else visible("CR_RefMark",false) end
        refAt("CR_RefChisel","CR_RefChisel",held and touchX or .8,(held and touchY or .5)+.2,84,228,held and 0 or -25)
    end
    if pop then refAt("CR_RefChip","CR_RefChip",.5+.35*pop,.45+.4*pop,120,75,pop*300,1-pop) end
end
-- Every frame: each site shows its broken or finished look and says when it is finished; after a part panel closes
-- the workshop board comes back (also when the server refused to open it).
function fx.siteTick()
    local world=this.serviceApi.world;fx.siteRefs=fx.siteRefs or {};fx.siteOn=fx.siteOn or {}
    for key,st in pairs(state.stations) do
        if st.kind=="Site" and st.gives then
            local bk=st.gives;local built=fx.buildOf(bk).stage=="Built"
            local refs=fx.siteRefs[key]
            if not refs then refs={broken=world:Find("CR_Site_"..bk.."Broken",typeof(sg.WorldObject)) or false,built=world:Find("CR_Site_"..bk.."Built",typeof(sg.WorldObject)) or false};fx.siteRefs[key]=refs end
            if fx.siteOn[key]~=built then
                if refs.broken then refs.broken:SetActive(not built) end
                if refs.built then refs.built:SetActive(built) end
                if fx.siteOn[key]==false and built then
                    local need=((state.config or {}).builds or {})[bk] or {}
                    actionReason=(need.name or bk).." 완성! 캠핑장 등급 "..fx.campGrade();noticeUntil=elapsed+5;dirty=true;sound("Complete")
                end
                fx.siteOn[key]=built
            end
        end
    end
    local p=player();if not p or not fx.craftReturn then return end
    if p.harvest=="Saw" or p.harvest=="Chisel" then fx.craftReturn="active"
    elseif not p.taskId and modal==nil and (fx.craftReturn=="active" or elapsed-(fx.craftAt or 0)>1.5) then fx.craftReturn=nil;modal="Workshop";flowTarget="Workshop";dirty=true end
end
-- Growth slice (12 growth plan 4-8, 2026-11-08): guest names, dish art, station dish, market window, gifts and
-- props, the day-14 ending. Everything here is presentation; the server owns every rule.
function fx.kindName(kind) for _,g in ipairs((state.config or {}).guests or {}) do if (g.kind or g.id)==kind then return g.name or kind end end;return kind or "손님" end
function fx.guestName(o) return fx.kindName(o.kind or (o.customerId and o.customerId:match("^(%a+)%d*$")) or "") end
function fx.dishArt(recipeId)
    local def=((state.config or {}).recipes or {})[recipeId] or {}
    if recipeId=="HerbTea" then return 2 end
    return (def.station=="Soup" or recipeId=="ClamSoup" or recipeId=="SeafoodSoup") and 8 or 4
end
-- Dishes the food atlas has no picture for (2026-11-10 play report: a herb carrot order showed the grilled fish):
-- the menu cards' dish picture from the icon atlas (place.cards.dish 12-14) stands in.
fx.dishIcons={HerbCarrot=true,MushroomSkewer=true,MushroomRice=true}
function fx.dishArtOn(name,recipeId,x,y,width,height)
    art(name,recipeId and fx.dishArt(recipeId) or nil,x,y,width,height)
    local index=recipeId and fx.dishIcons[recipeId] and place.cards.dish[recipeId];local raw=arts[name]
    if index and raw and fx.iconTexture then raw.texture=fx.iconTexture;place.cardIcon(raw,index,1) end
end
function fx.bagCount(p) local n=0;for _,v in pairs(p.bag or {}) do n=n+(tonumber(v) or 0) end;return n end
function fx.giftCount() local n=0;for _ in pairs(state.metadata.props or {}) do n=n+1 end;return n end
function fx.moodTip() local cfg=state.config or {};return math.min(cfg.moodTipMax or .05,math.floor((state.metadata.mood or 0)/(cfg.moodPerTip or 10))*.01) end
-- The dish a station would cook now: among the unlocked dishes of that station that fit what is loaded, a registered one
-- first, then the one needing the fewest kinds (mirrors CRCampingSession.recipeAt).
-- Plating table (2026-11-08): true when every topping of the dish on the plate (recipes.plate) has been brought.
-- Pan grilling (2026-11-08): every touch on the grill panel also goes to the server in panel space (0..1 of the 1280x720
-- panel) with the grill work's id and no task, so shakes and salt are judged there (CRCookingRules.Pan). Drag samples are
-- throttled like the other panels; fx.pan keeps the local finger for the pan wobble and the shaker picture.
fx.pan={}
function fx.panPointer(w,kind,point,pid)
    -- Only the fish rides a pan; the carrot and the skewer sit on the grate (2026-11-11).
    if not w.pan then return end
    local v=fx.pan
    if kind=="Press" then if v.id then return end;v.id=pid;v.at=0 elseif v.id~=pid then return end
    local x,y=(point.x+640)/1280,(point.y+360)/720
    v.x,v.y=x,y;v.down=kind~="Release"
    if kind=="Press" then v.salting=false;v.sx=x end
    if kind=="Drag" and elapsed-(v.at or 0)<.04 then return end
    v.at=elapsed
    send("Pointer",nil,{workId=w.id,x=math.max(-1.9,math.min(1.9,x)),y=math.max(-1.9,math.min(1.9,y)),edge=kind})
    if kind=="Release" then v.id=nil;v.salting=false;v.down=false end
end
function fx.toppingsFull(w)
    local def=((state and state.config or {}).recipes or {})[w and w.recipeId or ""] or {}
    for k,n in pairs(def.plate or {}) do if ((w.toppings or {})[k] or 0)<n then return false end end
    return true
end
-- Ingredients a station takes for a recipe, as the server's needsAt (2026-11-08): with a plating table in the session the
-- board takes only recipes.prep (the herb goes on at the plate).
function fx.needsAt(recipe,key)
    local def=((state.config or {}).recipes or {})[recipe] or {}
    if state.stations.Plate and def.plate and key=="Prep" then return def.prep or def.needs or {} end
    return def.needs or {}
end
function fx.loadedFull(key)
    local recipe=fx.stationRecipe(key);local loaded=(state.stations[key] or {}).loaded or {}
    for item,n in pairs(fx.needsAt(recipe,key)) do if (tonumber(loaded[item]) or 0)<n then return false end end
    return true
end
function fx.stationRecipe(key)
    local cfg=state.config or {};local m=state.metadata;local loaded=(state.stations[key] or {}).loaded or {}
    local perksR=((m.rep or {}).perks or {}).recipes or {};local best,bestScore
    for _,recipe in ipairs(cfg.menuOrder or {}) do local def=(cfg.recipes or {})[recipe]
        if def and def.station==key and (not def.unlockStar or perksR[recipe]) then
            local ok=true;local n=0;local needs=fx.needsAt(recipe,key)
            for item,q in pairs(loaded) do if (tonumber(q) or 0)>(needs[item] or 0) then ok=false end end
            for _ in pairs(needs) do n=n+1 end
            local score=((m.registered or {})[recipe] and 0 or 100)+n
            if ok and (not best or score<bestScore) then best,bestScore=recipe,score end
        end
    end
    return best or (key=="Prep" and "HerbGrilledFish" or (key=="Kettle" and "HerbTea" or "ClamSoup"))
end
function fx.marketDraw()
    local m=state.metadata;local cfg=state.config or {};local price=(cfg.market or {}).Rice or 8;local star=(m.rep or {}).star or 1;local open=star>=(cfg.marketStar or 4)
    txt(this.PanelText,string.format("<b>입구 광장 시장</b> · 쌀 %d G/개 · 금고 %d G · 보관함 쌀 %d\n%s",price,math.floor((m.coins or 0)+.5),math.floor(((m.bin or {}).Rice or 0)+.5),open and "버섯 솥밥에 쓰는 쌀을 식당 돈으로 사요 · 산 쌀은 보관함으로 들어가요" or ("평판 ★"..(cfg.marketStar or 4).."부터 열려요")))
    for i,k in ipairs({"Fish","Herb","Clam"}) do local n=({1,5,10})[i];txt(this["Mix"..k.."Text"],string.format("쌀 %d개 · %d G",n,n*price));this["Mix"..k].interactable=open and (m.coins or 0)>=n*price end
    visible("CR_FlowPrimary",false);txt(this.FlowSecondaryText,"닫기")
end
function fx.guestKinds() local n=0;for _,g in ipairs((state.config or {}).guests or {}) do if (g.star or 1)<=((state.metadata.rep or {}).star or 1) and (g.kind or g.id)~="penguin" then n=n+1 end end;return n+1 end
fx.endQuotes={Campfire="펭귄: 돌이 가지런해서 발이 따뜻해요",Garden="토끼: 당근 이랑이 제일 마음에 들어요",Tent="펭귄: 텐트에서 들은 파도 소리가 좋았어요",Deck="수달: 데크에서 바다를 보며 조개 수프!",
    MushroomLog="곰: 원목 버섯에서 숲 향기가 나요",Gate="여우: 정문 아치가 제법 캠핑장답군요",Cabin1="이웃: 오두막 덕분에 매일 올 수 있어요",Cabin2="이웃: 창문 너머로 숲이 보여요",Cabin3="이웃: 밤이면 쉼터 불빛이 보여요",
    Shelter="곰: 쉼터 해먹이 최고예요",Viewpoint="부엉이: 전망대에서 폭포와 별을 봤어요",Finale="모두: 캠프파이어 광장에서 또 만나요!"}
-- Ending (12 growth plan 8, slice): four pages on the panel while the guest models sit around the fire. The marshmallow
-- is one tap; the camping journal closes it and free play goes on from day 15.
function fx.endingDraw()
    local m=state.metadata;local cfg=state.config or {};local page=fx.endPage or 1
    local built={};for _,bp in ipairs(fx.blueprints()) do if fx.buildOf(bp.key).stage=="Built" then built[#built+1]=bp.key end end
    local where=fx.buildOf("Finale").stage=="Built" and "캠프파이어 광장" or "영업장 모닥불"
    local text
    if page==1 then text=string.format("<b>별 다섯 캠핑장의 밤 · %d일차</b>\n영업을 마친 손님들이 %s에 모였어요.\n캠핑장 등급 %d · 지은 시설 %d곳 · 평판 ★%d",(m.ending or {}).day or m.day or 1,where,fx.campGrade(),#built,(m.rep or {}).star or 1)
    elseif page==2 then
        local lines={};for _,key in ipairs(built) do lines[#lines+1]="· "..(((cfg.builds or {})[key] or {}).name or key).."  <size=75%>"..(fx.endQuotes[key] or "").."</size>" end
        if #lines==0 then lines[1]="아직 지은 시설이 없어요. 모닥불만으로도 좋은 밤이에요." end
        text="<b>지은 시설을 하나씩 비춰요</b>\n"..table.concat(lines,"\n")
    elseif page==3 then text="<b>마시멜로 굽기</b>\n모두 모닥불 앞에 앉았어요. 버튼을 눌러 마시멜로를 한 번 뒤집어요."..(fx.endMallow and "\n<color=#e8a33a>노릇노릇! 다 같이 한 입.</color>" or "")
    else text=string.format("<b>캠핑 일지</b>\n평판 ★%d · 만난 손님 %d종 · 지은 시설 %d곳 · 받은 선물 %d개\n서빙한 손님 %d명 · 누적 매출 %d G\n이제부터 남은 건설과 영업을 자유롭게 이어 갈 수 있어요.",(m.rep or {}).star or 1,fx.guestKinds(),#built,fx.giftCount(),m.served or 0,math.floor((m.revenue or 0)+.5)) end
    txt(this.PanelText,text)
    visible("CR_FlowPrimary",true);txt(this.FlowPrimaryText,page==3 and (fx.endMallow and "다음" or "마시멜로를 위로 튕겨요 ↑") or (page>=4 and "캠핑장을 이어 가기" or "다음"));this.FlowPrimary.interactable=not (page==3 and not fx.endMallow)
    txt(this.FlowSecondaryText,"건너뛰기")
end
function fx.endingNext(skip)
    local page=fx.endPage or 1
    if skip or page>=4 then send("EndingSeen");modal=nil;fx.endPage=nil;fx.endMallow=nil;fx.endShown=true;updateSceneCue(true);dirty=true;return end
    -- Page 3 waits for the marshmallow flick (fx.endingPointer); the button only moves on afterwards.
    if page==3 and not fx.endMallow then return end
    fx.endPage=page+1;dirty=true
end
-- Every frame: props appear with their gift, gift and neighbour notices, the ending opens once, guests gather for it.
function fx.growthTick()
    if not state then return end
    local m=state.metadata;local cfg=state.config or {};local world=this.serviceApi.world
    fx.propRefs=fx.propRefs or {};fx.propOn=fx.propOn or {}
    for _,g in pairs(cfg.gifts or {}) do
        local ref=fx.propRefs[g.id];if ref==nil then ref=world:Find("CR_Prop_"..g.id,typeof(sg.WorldObject)) or false;fx.propRefs[g.id]=ref end
        local on=(m.props or {})[g.id]==true
        if ref and fx.propOn[g.id]~=on then fx.propOn[g.id]=on;ref:SetActive(on) end
    end
    local lg=m.lastGift;local serial=lg and lg.serial or 0
    if fx.giftSeen==nil then fx.giftSeen=serial
    elseif serial~=fx.giftSeen then
        fx.giftSeen=serial;local g=(cfg.gifts or {})[lg.kind] or {}
        actionReason=string.format("%s 손님의 선물 · %s! %s에 놓였어요 · 분위기 +%d",fx.kindName(lg.kind),g.name or lg.prop,g.where or "캠핑장",g.mood or 0);noticeUntil=elapsed+5;dirty=true;sound("Complete")
    end
    local ln=m.lastNeighbor;local nid=ln and ln.id or false
    if fx.neighborSeen==nil then fx.neighborSeen=nid
    elseif nid and nid~=fx.neighborSeen then fx.neighborSeen=nid;actionReason=fx.kindName(ln.kind).." 손님이 "..((((cfg.builds or {})[ln.cabin]) or {}).name or "오두막").."에 이사 왔어요 · 매일 찾아와요";noticeUntil=elapsed+5;dirty=true;sound("Complete") end
    local p=player()
    if m.ending and not m.ending.seen and not fx.endShown and modal==nil and p and not p.taskId and not p.workId and elapsed>transitionUntil then
        modal="Ending";fx.endPage=1;fx.endMallow=nil;flowTarget="Board";dirty=true;periodCue(nil,"Closed",m.day or 1)
    end
    if m.ending and m.ending.seen then fx.endShown=nil end
    if modal=="Ending" then
        local spot=fx.buildOf("Finale").stage=="Built" and state.stations.SiteFinale or state.stations.Fire or state.stations.SiteCampfire
        if spot then for i=1,8 do local ref=worlds["CR_Guest"..i];if ref then local a=i/8*2*math.pi+elapsed*.05;ref:SetActive(true);moveWorld(ref,spot.x+math.cos(a)*2.4,place.ground(spot),spot.z+math.sin(a)*2.4,-math.deg(a)+90) end end end
    end
end
-- Growth mini-games (12 growth plan 3-4 and 8, user request 2026-11-08): watering and pulling the carrot, twisting the
-- mushroom, the carrot board and roll, the skewer, the pan and lid, the marshmallow. Presentation only; the gestures
-- are judged in CRCookingRules (Water, Pull, Twist, CarrotCut, Skewer, Fry, LidScore).
function fx.growText(p,f)
    local mini=(state.config or {}).mini or {};local cap=((state.config or {}).bagCapacity or 12)+(((state.metadata.rep or {}).perks or {}).bag or 0)
    local bag=string.format("   <size=80%%>(가방 %d / %d)</size>",fx.bagCount(p),cap)
    if p.harvest=="Carrot" then
        if (f.step or "Water")=="Water" then
            local n=0;for _,v in ipairs(f.water or {}) do if v>=((mini.water or {}).need or .5) then n=n+1 end end
            txt(this.PanelText,string.format("<b>당근 물주기</b> · 새싹 %d / 3%s\n<size=20>%s</size>",n,bag,f.result or "물뿌리개를 끌어 새싹 세 개 위를 천천히 쓸어요 · 한 곳에 오래 머물면 웅덩이가 돼요"))
        else
            local need=(mini.pull or {}).wiggles or 3
            txt(this.PanelText,string.format("<b>당근 뽑기</b> · 흔들기 %d / %d%s\n<size=20>%s</size>",math.floor(math.min(f.wiggles or 0,need)+.5),need,bag,f.result or "잎을 잡고 좌우로 흔든 뒤 위로 튕겨요"))
        end
    else
        local need=((mini.twist or {}).turns or 1.2)*2*math.pi
        txt(this.PanelText,string.format("<b>버섯 비틀어 따기</b> · %d%%%s\n<size=20>%s</size>",math.floor(math.min(1,(f.turn or 0)/need)*100+.5),bag,f.result or "밑동을 잡고 작은 원을 천천히 그려요 · 너무 빠르거나 세면 갓이 부서져요"))
    end
end
function fx.drawGrow(mode,p,f,gv,pop,held)
    local mini=(state.config or {}).mini or {}
    if mode=="Carrot" then
        local wc=mini.water or {sprouts={}};local pull=mini.pull or {leaf={x=.5,y=.64}}
        if (f.step or "Water")=="Water" then
            refAt("CR_RefDirt","CR_RefDirt",.5,.22,700,200,0,1)
            for i,sp in ipairs(wc.sprouts or {}) do
                local v=math.min(1,(f.water and f.water[i] or 0)/(wc.need or .5));local puddle=f.puddle and f.puddle[i]
                refAt("CR_RefSprout"..i,"CR_RefSprout"..i,sp.x,sp.y+.02+v*.06,90+v*40,110+v*50,0,1)
                tint("CR_RefSprout"..i,puddle and .6 or 1,puddle and .75 or 1,puddle and .95 or 1,1)
            end
            local cx,cy=held and touchX or .8,held and touchY or .7
            refAt("CR_RefCan","CR_RefCan",cx+.08,cy+.08,200,160,held and -25 or 0)
        else
            refAt("CR_RefDirt","CR_RefDirt",.5,.2,560,190,0,1)
            local need=pull.wiggles or 3;local w=math.min(f.wiggles or 0,need)
            local tilt=held and (.5-touchX)*40 or 0;local lift=(w/need)*.06+(pop and .5*pop or 0)
            refAt("CR_RefCarrot","CR_RefCarrot",pull.leaf.x,.36+lift,230,300,tilt,pop and 1-pop or 1)
        end
    else
        local tw=mini.twist or {stem={x=.5,y=.38}};local spin=math.deg(f.turn or 0)%360
        refAt("CR_RefDirt","CR_RefDirt",.5,.14,560,190,0,1)
        refAt("CR_RefMushroom","CR_RefMushroom",tw.stem.x,.46+(pop and .5*pop or 0),230,300,-spin*.15,pop and 1-pop or 1)
        if held then visible("CR_PointerMark",true);local px,py=workPoint(touchX,touchY);pose("CR_PointerMark",px,py,12,12) end
    end
end
-- Carrot board (three diagonal cuts) and skewer (one stroke along the dotted line) on the prep board.
function fx.drawPrep(w)
    local mini=(state.config or {}).mini or {};local c=w.cut or {}
    local held=cookInput.id~=nil and cutPoint~=nil
    visible("CR_FxKnife",false);visible("CR_CutStart",false);visible("CR_CutEnd",false);visible("CR_CloseTool",false)
    if w.recipeId=="HerbCarrot" then
        local g=mini.carrotCut or {cuts=3}
        refAt("CR_RefCarrot","CR_RefCarrot",.5,.5,440,330,90,1)
        local px,py=held and cutPoint.x or cookStyle.knifeX,held and cutPoint.y or cookStyle.knifeY
        refImage("CR_FxKnife","CR_CookKnife",px+(.5-.10)*360,py+(.5-.944)*240,360,240,-20)
        txt(this.PanelText,string.format("<b>1 / 3  당근 어슷썰기</b>   ·   %d / %d 컷%s\n<size=21>칼을 비스듬히(45°) 세 번 그어요 · 반듯할수록 점수가 높아요</size>",math.floor((c.cuts or 0)+.5),g.cuts or 3,c.result and ("   ·   "..c.result) or ""))
    else
        local g=mini.skewer or {y=.5,x1=.2,x2=.8,picks={.38,.62}}
        local x1,y=workPoint(g.x1,g.y);local x2=workPoint(g.x2,g.y)
        pose("CR_CutLine1",(x1+x2)/2,y,7,x2-x1,90);visible("CR_CutLine1",true)
        for i,px in ipairs(g.picks or {}) do refAt("CR_RefSprout"..i,"CR_RefMushroom",px,g.y+.02,90,118,0,1) end
        local sx,sy=held and cutPoint.x or x1-60,held and cutPoint.y or y
        refImage("CR_RefSkewer","CR_RefSkewer",sx+150,sy,360,40,0)
        txt(this.PanelText,string.format("<b>1 / 3  꼬치 꿰기</b>%s\n<size=21>왼쪽 끝에서 점선을 따라 오른쪽 끝까지 한 번에 꿰어요 · 선에서 벗어날수록 점수가 내려가요</size>",c.result and ("   ·   "..c.result) or ""))
    end
end
-- Carrot on the grill: three faces, a sideways swipe rolls it.
-- Ready ring of the grate dishes: green while the face up is in the perfect band, amber after it, gone near burning.
function fx.readyRing(h)
    local ready,perfect,warn=grillLimits();local on=h>=ready and h<warn;visible("CR_StirRing",on)
    if not on then return end
    local breathe=.5+.5*math.sin(elapsed*2*math.pi*.8);pose("CR_StirRing",0,12,720+40*breathe,420+24*breathe)
    if h<=perfect then tint("CR_StirRing",.55,1,.55,.45+.2*breathe) else tint("CR_StirRing",1,.78,.35,.5+.2*breathe) end
end
-- Carrot on the grate (2026-11-11, replaces the pan): no shaking; when the ring turns green a tap rolls it.
function fx.drawRoll(w)
    local g=grillDrag;local mini=((state.config or {}).mini or {}).roll or {rolls=2}
    local roll=math.min(1,math.max(0,(elapsed-fx.flipAt)/.45))
    local slide=g.id and not g.fired and math.max(-120,math.min(120,(g.x-g.startX)*.6)) or 0
    local cx,cy=workPoint(.5,.52)
    refImage("CR_RefCarrot","CR_RefCarrot",cx+slide,cy+math.sin(roll*math.pi)*40,440,330,90+(g.rollDir or 1)*math.sin(roll*math.pi)*70)
    local ready,perfect,_,burnt=grillLimits();local h=w.heat[w.face or 1] or 0
    local burned=math.max(0,math.min(1,(h-perfect)/((burnt-perfect)*2)));tint("CR_RefCarrot",1-burned*.5,1-burned*.6,1-burned*.7,1)
    fx.readyRing(h)
    local under,over=false,false
    for i=1,#w.heat do if (w.heat[i] or 0)<ready then under=true end;if (w.heat[i] or 0)>=burnt then over=true end end
    local guide=over and "탄 당근은 팔 수 없어요 · 폐기하고 다시 조리해요" or (not under and ((w.rolls or 0)>=(mini.rolls or 2) and "세 면이 알맞아요 · 불에서 내리세요" or "한 번 더 굴려요 · 당근을 톡 눌러요") or (h>=ready and "초록 링이 떴어요 · 지금 당근을 톡 눌러 굴려요" or "석쇠 위에서 노릇해질 때까지 기다려요 · 흔들 필요 없어요"))
    visible("CR_FlowSecondary",true)
    txt(this.PanelText,string.format("<b>2 / 3  당근 석쇠구이</b> · 굴림 %d / %d · 면 %d / %d\n<size=21>%s</size>",math.floor((w.rolls or 0)+.5),mini.rolls or 2,w.face or 1,#w.heat,guide))
end
-- Mushroom skewer over the embers (2026-11-11, was drawn as the fish in the pan): no pan; an upward flick turns it.
function fx.drawSkewer(w)
    local g=grillDrag
    local flip=math.min(1,math.max(0,(elapsed-fx.flipAt)/.45));local squash=math.max(.2,math.abs(math.cos(flip*math.pi)))
    local lift=g.id and not g.fired and math.max(0,math.min(60,(g.y-g.startY)*.5)) or 0
    local y=12+lift+math.sin(flip*math.pi)*65
    local ready,perfect,_,burnt=grillLimits();local h=w.heat[w.face or 1] or 0
    local burned=math.max(0,math.min(1,(h-perfect)/((burnt-perfect)*2)))
    refImage("CR_RefSkewer","CR_RefSkewer",0,y,640,60*squash,0)
    for i=1,2 do local name="CR_RefSprout"..i;refImage(name,"CR_RefMushroom",i==1 and -110 or 110,y+8,150,195*squash,0);tint(name,1-burned*.5,1-burned*.6,1-burned*.7,1) end
    fx.readyRing(h)
    local under,over=false,false
    for i=1,#w.heat do if (w.heat[i] or 0)<ready then under=true end;if (w.heat[i] or 0)>=burnt then over=true end end
    local guide=over and "탄 꼬치는 팔 수 없어요 · 폐기하고 다시 조리해요" or (not under and "양면이 알맞아요 · 불에서 내리세요" or (h>=ready and "초록 링이 떴어요 · 꼬치를 위로 튕겨 뒤집어요 ↑" or "석쇠 위에서 노릇해질 때까지 기다려요 · 흔들 필요 없어요"))
    visible("CR_FlowSecondary",true)
    txt(this.PanelText,string.format("<b>2 / 3  꼬치 굽기</b> · 면 %d / %d\n<size=21>%s</size>",w.face or 1,#w.heat,guide))
end
-- Mushroom rice: the pan follows the finger sideways; then the pot with its rattling lid.
function fx.drawFry(w)
    local f=w.fry or {};local mini=((state.config or {}).mini or {}).fry or {shakes=6}
    local px=cookInput.id and cookInput.point and cookInput.point.x or 0;local sx=math.max(-200,math.min(200,px*.5))
    refImage("CR_RefPan","CR_RefPan",sx,-30,520,300,sx*.03)
    for i=1,3 do refImage("CR_RefSprout"..i,"CR_RefMushroom",sx+(i-2)*90+math.sin(elapsed*12+i)*(f.down and 8 or 0),30+math.abs(math.sin(elapsed*12+i))*(f.down and 20 or 0),80,100) end
    txt(this.PanelText,string.format("<b>1 / 3  버섯 볶기</b> · 흔들기 %d / %d\n<size=21>%s</size>",math.floor((f.shakes or 0)+.5),mini.shakes or 6,f.result or "팬을 잡고 좌우로 리듬 있게 흔들어요 · 멈추면 타요"))
end
function fx.drawBoil(w)
    local mini=((state.config or {}).mini or {}).boil or {lidMin=6,lidMax=8.5};local t=w.boil or 0
    art("CR_FoodArt",7,0,-10,420,420)
    local hot=t>=mini.lidMin;local late=t>mini.lidMax
    if hot and fx.boilCueAt~=w.id then fx.boilCueAt=w.id;sound("Boil",.9) end
    if late and fx.boilLateAt~=w.id then fx.boilLateAt=w.id;sound("Warning",.6) end
    local rattle=hot and math.sin(elapsed*40)*(late and 10 or 5) or 0
    refImage("CR_RefLid","CR_RefLid",rattle,170+math.abs(rattle)*.6,300,90,rattle*.4)
    for i=1,2 do local name="CR_FxSteam"..i;visible(name,hot);if hot then local tt=((elapsed+i*.6)%1.2)/1.2;pose(name,(i==1 and -110 or 100)+math.sin(elapsed*2+i)*14,120+tt*140,70+tt*40,90+tt*50,math.sin(elapsed+i)*8);tint(name,1,1,1,math.sin(tt*math.pi)*(late and .9 or .7)) end end
    txt(this.PanelText,string.format("<b>2 / 3  솥밥 끓이기</b>%s\n<size=21>%s</size>",hot and (late and "   ·   <color=#C98018>냄새가 나요!</color>" or "   ·   <color=#2F8F45>달그럭달그럭!</color>") or "",hot and "뚤껑이 달그럭거려요 · 지금 톡 눌러 열어요" or "쌀을 넣었어요 · 끓어오르는 소리를 기다려요 · 소리가 나면 뚤껑을 열어요"))
end
-- Ending page 3: the marshmallow on its stick over the fire; a flick upward turns it.
function fx.drawMallow()
    fx.backdrop("Ending",.38,.32,.34)
    visible("CR_HerbTitle",false);visible("CR_FarmBasket",false);visible("CR_HerbBackdrop",false);visible("CR_Cancel",false)
    if (fx.endPage or 1)~=3 then return end
    local held=fx.mallowDown;local lift=fx.endMallow and .22 or (held and math.max(0,math.min(.22,touchY-(fx.mallowY or touchY))) or 0)
    refAt("CR_RefMallow","CR_RefMallow",.5,.3+lift+(fx.endMallow and math.sin(elapsed*3)*.01 or 0),160,360,fx.endMallow and 180 or lift*400,1)
    for i=1,2 do local name="CR_FxSteam"..i;visible(name,true);local tt=((elapsed+i*.6)%1.4)/1.4;pose(name,(i==1 and -40 or 40)+math.sin(elapsed*2+i)*10,-150+tt*120,50+tt*30,70+tt*40,math.sin(elapsed+i)*8);tint(name,1,.7,.4,math.sin(tt*math.pi)*.6) end
end
function fx.endingPointer(kind,x,y)
    if (fx.endPage or 1)~=3 or fx.endMallow then return end
    if kind=="Press" then fx.mallowDown=true;fx.mallowY=y
    elseif kind=="Release" and fx.mallowDown then
        fx.mallowDown=false
        if y-(fx.mallowY or y)>=.18 then fx.endMallow=true;sound("Pop",.8);dirty=true end
    end
end
local function updateCloseup(dt)
    local p=player();if not p then return end
    if modal~="Grill" then grillDrag={} end
    if not workPanel or modal=="Discard" then restoreCloseup();return end
    closeWasOpen=true
    local w=p.workId and state.items[p.workId] or ((modal=="Grill" or modal=="Ready" or modal=="Prepared") and stationFood(flowTarget))
    local f=p.farming;local mode=f and p.harvest or w and w.stage
    if modal=="HarvestGate" then mode=nodeKind(flowTarget) or flowTarget;f={leaves={},sand=0,fishes={},aimX=.4,aimY=.5,result=harvestGateReason and reasons[harvestGateReason]} end
    if modal=="Materials" then mode=flowTarget=="Prep" and "FishMaterials" or (flowTarget=="Kettle" and "TeaMaterials" or "SoupMaterials") end
    if modal=="Ending" then mode="Ending";f=nil;w=nil end
    if not mode then return end
    if w and (mode=="Portion" or mode=="Soup" or mode=="Wash") then
        local token=tostring(p.taskId)..":"..mode
        if spoonTask~=token then clearSpoon();spoonTask=token;pointerId=nil;pointerTask=p.taskId end
    end
    if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(0,267);captionEntity.sizeDelta=sg.Vector2.New(930,108) end
    this.Panel.sizeDelta=sg.Vector2.New(1280,720)
    pose("CR_Cancel",-560,304,140,104);pose("CR_Discard",555,308,150,88)
    visible("CR_CloseTool",false)
    local bg=captures[(mode=="Fish" and "Water") or ((mode=="Clam" or mode=="Herb") and "Sand") or (mode=="Cut" and "Board") or "Wood"]
    if panelImage and bg then panelImage.texture=bg.texture;panelImage.uvRect=sg.Rect.New(0,0,1,1);panelImage.color=(mode=="Fish" and sg.Color.New(.45,.73,.8,1)) or ((mode=="Herb" or mode=="Clam") and sg.Color.New(.84,.79,.65,1)) or sg.Color.New(.7,.65,.55,1) end
    for _,n in ipairs(herbNames) do visible(n,false) end
    for _,n in ipairs(refNames) do visible(n,false) end
    if mode=="Ending" then fx.drawMallow()
    elseif mode=="Saw" or mode=="Chisel" then fx.drawCraft(mode,p,f or {})
    elseif mode=="Carrot" or mode=="Mushroom" then fx.drawGather(mode,p,f or {})
    elseif mode=="Tree" or mode=="Rock" then fx.drawGather(mode,p,f or {})
    elseif mode=="Herb" then
        drawHerb(p,f)
    elseif mode=="Clam" then
        farmHeader(mode)
        if panelImage and originalArt.CR_RefClamBackdrop then panelImage.texture=originalArt.CR_RefClamBackdrop.texture;panelImage.color=sg.Color.New(1,1,1,1) end
        visible("CR_FarmBasket",false);visible("CR_FarmSand",false);visible("CR_FarmClam",false)
        refAt("CR_RefBasket","CR_RefBasket",.98,.14,242,242)
        pose("CR_HerbBasketLabel",411,-260,160,36);visible("CR_HerbBasketLabel",true)
        -- 1-D clam dig: bubble tap, one long sweep, tap the popped clam. The server owns step and sand.
        local sand=f.sand or 0;local step=f.step or (sand>=1 and "Pop" or "Bubble")
        if clamView.task~=p.taskId or not clamView.dip then clamView={task=p.taskId,step=step,dip=f.dip or 0,popAt=-10,dipAt=-10} end
        if step~=clamView.step then
            if step=="Pop" then clamView.popAt=elapsed;sound("Pop",.85) end
            clamView.step=step
        end
        if (f.dip or 0)>clamView.dip then clamView.dipAt=elapsed end;clamView.dip=f.dip or 0
        local dipAge=elapsed-clamView.dipAt;local sink=dipAge<.45 and math.sin(math.pi*dipAge/.45) or 0
        local fly=clamFly and clamFly.task==p.taskId and elapsed-clamFly.at<.3 and nodeLeft(p)<clamFly.remaining and (elapsed-clamFly.at)/.3
        if fly then
            refAt("CR_RefClam","CR_RefClam",.42+(.98-.42)*fly,.5+(.14-.5)*fly,365*(1-fly*.6),274*(1-fly*.6),0,1-fly*.5)
        elseif step=="Pop" then
            local t=math.min(1,(elapsed-clamView.popAt)/.3);local bounce=math.sin(math.pi*t)
            refAt("CR_RefClam","CR_RefClam",.42,.5+.05*bounce,365*(1+.18*bounce),274*(1+.18*bounce),0,1)
        elseif sand>0 or sink>0 then
            -- An early tap makes the half-buried clam duck a little; the swept sand stays swept.
            refAt("CR_RefClam","CR_RefClam",.42,.5-.04*sink,365*(1-.12*sink),274*(1-.12*sink),0,math.max(math.min(1,sand*2)*(1-.5*sink),.45*sink))
        end
        if step~="Pop" then
            refAt("CR_RefSandCover","CR_RefSand",.42,.48,460-sand*100,250-sand*60,0,1-sand*.7)
            if pointerId~=nil and step=="Sweep" then
                -- The palm follows real pointer samples; only the server removes sand.
                mark("CR_PointerMark",true,touchX,touchY)
                pose("CR_PointerMark",-430+touchX*860,-220+touchY*420,46,46)
            elseif step=="Bubble" then
                -- Bubbles at the hole: a large pulsing tap target (17 3.4).
                local pulse=math.sin(elapsed*5)*10
                mark("CR_PointerMark",true,.42,.51)
                pose("CR_PointerMark",-69,-6,76+pulse,76+pulse)
            else visible("CR_PointerMark",false) end
        else visible("CR_PointerMark",false) end
        if modal~="HarvestGate" then
            local hint=(step=="Bubble" and "보글보글 기포를 톡 눌러요") or (step=="Pop" and "튀어나온 조개를 톡!")
                or ((dipAge<1.2 and "아직 모래 속이에요 · 길게 쓸어요 · " or "모래를 한 번에 길게 쓸어요 · ")..math.floor(sand*100).."%")
            txt(this.PanelText,"<b>해변 조개 채집</b> · 남은 "..string.format("%.0f",nodeLeft(p)).."개\n<size=20>"..hint.."</size>")
        end
    elseif mode=="Fish" then
        farmHeader(mode)
        if panelImage and originalArt.CR_RefFishBackdrop then panelImage.texture=originalArt.CR_RefFishBackdrop.texture;panelImage.color=sg.Color.New(1,1,1,1) end
        pose("CR_Alternate",498,-250,190,104)
        for i,v in ipairs(f.fishes or {}) do closeAt(i==1 and "CR_FarmFish" or "CR_Shadow"..i,"Shadow",v.x,v.y,170,100,math.sin(elapsed+i)*9,.25,.35,.38,.87) end
        local x,y=pointerId~=nil and touchX or f.aimX,pointerId~=nil and touchY or f.aimY
        if f.strikeAt then x,y=f.strikeX or x,f.strikeY or y end
        local thrust=f.strikeAt and math.max(0,1-(f.strikeAt-state.stageTime)/(state.config.spearDelay or .3)) or 0
        -- Keep the point aimed at the reticle, with the wooden shaft entering from below.
        refAt("CR_RefSpear","CR_RefSpear",x+.12-thrust*.035,y-.66+thrust*.22,205,615,17)
        mark("CR_PointerMark",true,x,y);pose("CR_PointerMark",-430+x*860,-220+y*420,66,66)
        visible("CR_FoodArt",false)
        if f.revealUntil and state.stageTime<f.revealUntil then refImage("CR_RefFish","CR_RefFish",0,0,420,280,-10) end
        if modal~="HarvestGate" then txt(this.PanelText,"<b>작살 낚시</b> · 남은 "..string.format("%.0f",nodeLeft(p)).."마리\n<size=20>"..(f.result or "물속 그림자를 따라 조준하세요").."</size>") end
    elseif mode=="Cut" or mode=="Grill" or mode=="Wash" or mode=="Soup" or mode=="Steep" or mode=="Portion" or mode=="Plating" or mode=="Prepared" or mode=="SoupReady" or mode=="TeaReady" or mode=="FishMaterials" or mode=="SoupMaterials" or mode=="TeaMaterials" or mode=="Fry" or mode=="Boil" then
        local backgrounds={FishMaterials="CR_CookCutBG",SoupMaterials="CR_CookWashBG",TeaMaterials="CR_CookStirBG",Prepared="CR_CookCutBG",SoupReady="CR_CookPortionBG",TeaReady="CR_CookPortionBG",Cut="CR_CookCutBG",Grill="CR_CookGrillBG",Wash="CR_CookWashBG",Soup="CR_CookStirBG",Steep="CR_CookStirBG",Portion="CR_CookPortionBG",Plating="CR_CookPlateBG",Fry="CR_CookGrillBG",Boil="CR_CookStirBG"}
        -- Carrot and skewer (2026-11-11): an empty board and a grate over embers instead of the fish board and the pan.
        -- The mushroom rice pan (Fry) also sits on the grate: the old backdrop already showed a pan under the pan sprite.
        local own=(w and (w.recipeId=="HerbCarrot" or w.recipeId=="MushroomSkewer")) and (((mode=="Cut" or mode=="Prepared") and "CR_CookBoardBG") or (mode=="Grill" and "CR_CookFireBG")) or (mode=="Fry" and "CR_CookFireBG") or nil
        local source=(own and originalArt[own]) or originalArt[backgrounds[mode]]
        if panelImage and source then panelImage.texture=source.texture;panelImage.uvRect=sg.Rect.New(0,0,1,1);panelImage.color=sg.Color.New(1,1,1,1) end
        visible("CR_FoodArt",false);visible("CR_FxEmbers",false);visible("CR_FxGrill",false);visible("CR_FxSpoon",false);visible("CR_FxSpatula",false)
        for i=1,2 do visible("CR_FxSteam"..i,false) end
        visible("CR_StirRing",false)
        local compact=modal~="Ready" and modal~="Prepared" and modal~="Materials"
        visible("CR_HerbTitle",true);pose("CR_HerbTitle",55,compact and 298 or 283,840,compact and 82 or 112)
        if captionEntity then captionEntity.anchoredPosition=sg.Vector2.New(55,compact and 298 or 283);captionEntity.sizeDelta=sg.Vector2.New(815,compact and 70 or 100) end
        pose("CR_Cancel",-560,304,140,104);pose("CR_Discard",560,308,140,88)
        pose("CR_FlowPrimary",400,-302,330,96);pose("CR_FlowSecondary",-300,-302,300,96)
        if mode=="Prepared" then
            visible("CR_FxKnife",false);visible("CR_CutStart",false);visible("CR_CutEnd",false)
        elseif mode=="SoupReady" or mode=="TeaReady" then
            -- One full bowl per serving still in the pot.
            for i=1,3 do visible("CR_Bowl"..i,i<=(w.portions or 0));if i<=(w.portions or 0) then refImage("CR_Bowl"..i,"CR_CookFill",cookStyle.bowls[i],cookStyle.bowlY,205,150);tint("CR_Bowl"..i,1,1,1,1) end end
            visible("CR_CloseTool",false)
        elseif mode=="Cut" and (w.recipeId=="HerbCarrot" or w.recipeId=="MushroomSkewer") then
            this.CutLines.anchoredPosition=sg.Vector2.New(0,0);this.CutLines.sizeDelta=sg.Vector2.New(1280,720)
            fx.drawPrep(w)
        elseif mode=="Cut" then
            -- Three different cuts (GDD 0.6). Marks come from the server config; the server judges each release.
            this.CutLines.anchoredPosition=sg.Vector2.New(0,0);this.CutLines.sizeDelta=sg.Vector2.New(1280,720)
            local g=state.config.cut;local c=w.cut;local step=math.min(3,c.step or 1)
            local held=cookInput.id~=nil and cutPoint~=nil
            visible("CR_CutStart",false);visible("CR_CutEnd",false)
            local px,py,guide
            if step==1 then
                local hx,hy=workPoint(g.head.x,g.head.y)
                pose("CR_CutLine1",hx,hy,7,150,8);visible("CR_CutLine1",true)
                px,py=held and cutPoint.x or cookStyle.knifeX,held and cutPoint.y or cookStyle.knifeY
                guide="① 머리 · 칼을 끌어 아가미 뒤 선에 놓아요 (선을 눌러도 돼요)"
            elseif step==2 then
                local x1,y=workPoint(g.belly.x1,g.belly.y);local x2=workPoint(g.belly.x2,g.belly.y)
                pose("CR_CutLine1",(x1+x2)/2,y,7,x2-x1,90);visible("CR_CutLine1",true)
                px,py=held and cutPoint.x or x1-30,held and cutPoint.y or y
                guide="② 배 가르기 · 배 아래 선을 한 번에 빠르게 그어요 (가운데 점을 눌러도 돼요)"
                if not held then visible("CR_PointerMark",true);pose("CR_PointerMark",(x1+x2)/2,y,16,16) end
            else
                visible("CR_CutLine1",false)
                guide="③ 가시 · 핀셋으로 가시 2개를 콕 집어요"
            end
            for i=1,2 do
                local on=not c["bone"..i];visible("CR_CutLine"..(i+1),on)
                if on then local bx,by=workPoint(g.bones[i].x,g.bones[i].y);pose("CR_CutLine"..(i+1),bx,by,6,step==3 and 54 or 40,i==1 and 18 or -14) end
            end
            if step<3 then
                -- Pixel tip measured in the original transparent PNG, bottom-origin UV.
                refImage("CR_FxKnife","CR_CookKnife",px+(.5-.10)*360,py+(.5-.944)*240,360,240)
                if held then visible("CR_PointerMark",true);pose("CR_PointerMark",px,py,10,10) elseif step==1 then visible("CR_PointerMark",false) end
            else
                -- No tweezers art yet: the spear art, shrunk, stands in with its point on the finger.
                visible("CR_FxKnife",false)
                local tx,ty=held and cutPoint.x or 300,held and cutPoint.y or -120
                refImage("CR_CloseTool","CR_RefSpear",tx+36,ty-97,72,215,17)
                visible("CR_PointerMark",held);if held then pose("CR_PointerMark",tx,ty,10,10) end
            end
            -- GDD 6.4: a short word for the last cut instead of its number.
            local feel=""
            if fx.cutScore and elapsed-fx.cutAt<1.2 then feel=fx.cutScore>=80 and "   ·   <color=#2F8F45>좋아요!</color>" or (fx.cutScore>=50 and "   ·   괜찮아요" or "   ·   <color=#C98018>아쉬워요</color>") end
            txt(this.PanelText,"<b>1 / 3  생선 손질</b>   ·   "..step.." / 3 컷"..feel.."\n<size=21>"..guide.."</size>")
        elseif mode=="Grill" and w.recipeId=="MushroomSkewer" then
            if grillDrag.workId and (grillDrag.workId~=w.id or grillDrag.face~=w.face) then grillDrag={} end
            fx.drawSkewer(w)
        elseif mode=="Grill" and w.recipeId=="HerbCarrot" then
            if grillDrag.workId and (grillDrag.workId~=w.id or grillDrag.face~=w.face) then grillDrag={} end
            fx.drawRoll(w)
        elseif mode=="Grill" then
            if grillDrag.workId and (grillDrag.workId~=w.id or grillDrag.face~=w.face) then grillDrag={} end
            local g=grillDrag
            local flip=math.min(1,math.max(0,(elapsed-fx.flipAt)/.45));local squash=math.max(.15,math.abs(math.cos(flip*math.pi)))
            -- The fish follows the finger upward until the flick fires; the flip arc comes from fx.flipAt.
            local lift=g.id and not g.fired and math.max(0,math.min(60,(g.y-g.startY)*.5)) or 0
            -- Pan (2026-11-08): the fish slides with the held pan.
            local pv=fx.pan;local wob=(pv.down and not pv.salting and pv.sx) and math.max(-60,math.min(60,(pv.x-pv.sx)*1280)) or 0
            refImage("CR_FxFish","CR_CookFish",wob,12+lift+math.sin(flip*math.pi)*65,665,376*squash,math.sin(flip*math.pi)*-12)
            local _,perfect,_,burnt=grillLimits()
            local burned=math.max(0,math.min(1,((w.heat[w.face or 1] or 0)-perfect)/((burnt-perfect)*2)));tint("CR_FxFish",1-burned*.5,1-burned*.65,1-burned*.7,1)
            local hx,hy=spatulaHome();local swing=math.sin(flip*math.pi);local tilt=0
            -- While dragging, the spatula head rides under the finger and tilts up; after a flip it swings home.
            if g.id and not g.fired then hx,hy=g.x,g.y-18;swing=0;tilt=math.max(0,math.min(20,(g.y-g.startY)*.2)) end
            refImage("CR_CloseTool","CR_CookSpatula",hx-swing*90+(.5-spatulaStyle.headU)*spatulaStyle.w,hy+swing*70+(.5-spatulaStyle.headV)*spatulaStyle.h,spatulaStyle.w,spatulaStyle.h,tilt)
            visible("CR_FlowSecondary",w.stage=="Grill")
            local aiming=g.id~=nil and not g.fired
            visible("CR_PointerMark",aiming);if aiming then pose("CR_PointerMark",g.x,g.y,10,10) end
            for i=1,2 do pose("CR_HeatTrack"..i,(i==1 and -145 or 145),-240,250,18) end
            -- 1-A remainder: a ready ring around the fish from h>=60 (green in the perfect band, amber after it), and smoke
            -- that turns grey from h>=90 and near black once burnt. Reuses the soup ring and the steam sprites.
            local ready,_,warn=grillLimits();local h=w.heat[w.face or 1] or 0
            local ringOn=h>=ready and h<warn;visible("CR_StirRing",ringOn)
            if ringOn then
                local popT=math.max(0,1-(elapsed-(fx.readyAt or -10))/.4);local breathe=.5+.5*math.sin(elapsed*2*math.pi*.8)
                pose("CR_StirRing",0,12,(720+40*breathe)*(1+.18*popT),(420+24*breathe)*(1+.18*popT))
                if h<=perfect then tint("CR_StirRing",.55,1,.55,.45+.2*breathe+.3*popT) else tint("CR_StirRing",1,.78,.35,.5+.2*breathe) end
            end
            for i=1,2 do
                local name="CR_FxSteam"..i;local period=h>=warn and 1.1 or 1.8;local t=((elapsed+i*.7)%period)/period;local size=h>=warn and 1.5 or 1
                visible(name,h>=ready*.5)
                pose(name,(i==1 and -110 or 120)+math.sin(elapsed*1.6+i)*16,60+t*170,(80+t*50)*size,(110+t*70)*size,math.sin(elapsed+i)*8)
                if h>=burnt then tint(name,.18,.16,.15,math.sin(t*math.pi)*.85)
                elseif h>=warn then tint(name,.42,.39,.37,math.sin(t*math.pi)*.75)
                else tint(name,1,1,1,math.sin(t*math.pi)*.5) end
            end
            -- A sticking pan browns the fish (existing art only). The salt shaker was removed on 2026-11-09.
            local pan=w.pan or {}
            local stuck=math.min(1,(pan.stick or 0)/100);if stuck>0 then tint("CR_FxFish",1-burned*.5-stuck*.35,1-burned*.65-stuck*.4,1-burned*.7-stuck*.45,1) end
            txt(this.PanelText,"<b>2 / 3  생선 굽기</b> · "..grillLine(w).."\n<size=21>"..grillGuide(w,g).."</size>")
        elseif mode=="Fry" then fx.drawFry(w)
        elseif mode=="Boil" then fx.drawBoil(w)
        elseif mode=="Wash" then
            -- Marks still dirty shimmer gently (0.8 Hz, never blink) so the one stroke can aim for them.
            local shine=.5+.5*math.sin(elapsed*2*math.pi*.8)
            for i,v in ipairs(state.config.dirt or {}) do
                local clean=(w.dirt[i] or 0)>=1;local x,y=workPoint(v.x,v.y)
                if clean then visible("CR_Dirt"..i,false)
                else refImage("CR_Dirt"..i,"CR_RefSand",x,y,145*(1+.06*shine),95*(1+.06*shine),(i%2==0 and 15 or -15),1);tint("CR_Dirt"..i,.5+.3*shine,.36+.24*shine,.2+.12*shine,1) end
            end
            local px,py=spoonPoint and spoonPoint.x or -350,spoonPoint and spoonPoint.y or -50
            refImage("CR_CloseTool","CR_CookBrush",px+(.5-.32)*320,py+(.5-.65)*240,320,240)
            visible("CR_PointerMark",true);pose("CR_PointerMark",px,py,10,10)
            txt(this.PanelText,"<b>1 / 3  조개 세척</b>\n<size=21>솔로 한 번에 길게 문질러 반짝이는 흙을 덮어요 · 손을 떼면 세척이 끝나요</size>")
        elseif mode=="Soup" then
            -- Clam soup (2026-11-08): the stir ring is the broth (its colour is the fire), steam means foam from a fire too
            -- high, three clams (clam art on the dirt graphics) sit in the broth and pop open in turn, and the fire slider
            -- (heat track and fill art) runs along the bottom. Existing art only.
            local sp=w.soup or {};local g=state.config.soup or {bandMin=.4,bandMax=.7,spots={},fireY=.16,clams=3}
            local fire=sp.fire or .5;local hot=fire>g.bandMax;local cold=fire<g.bandMin
            local pulse=.5+.5*math.sin(elapsed*2*math.pi*(hot and 1.6 or .8))
            visible("CR_StirRing",true);pose("CR_StirRing",0,20,600*(1+.03*pulse),366*(1+.03*pulse))
            if hot then tint("CR_StirRing",1,.55+.1*pulse,.4,.6+.25*pulse) elseif cold then tint("CR_StirRing",.75,.85,1,.4) else tint("CR_StirRing",1,.9,.65,.5+.15*pulse) end
            local foamOn=hot or (sp.foam or 0)>0
            for i=1,2 do
                local name="CR_FxSteam"..i;visible(name,foamOn)
                if foamOn then local t=((elapsed+i*.6)%1.2)/1.2;pose(name,(i==1 and -120 or 110)+math.sin(elapsed*2+i)*14,60+t*140,80+t*50,100+t*60,math.sin(elapsed+i)*8);tint(name,1,1,1,math.sin(t*math.pi)*(.5+.4*math.min(1,(sp.foam or 0)/(g.boilOver or 2.5)))) end
            end
            for i,spot in ipairs(g.spots or {}) do
                local cl=(sp.clams or {})[i] or {};local name="CR_Dirt"..i
                local sx,sy=spot.x*1280-640,spot.y*720-360;local open=cl.open and not cl.score
                visible(name,not cl.score)
                if not cl.score then
                    local pop=open and math.max(0,1-(elapsed-(fx.clamPopAt or -10))/.35) or 0
                    refImage(name,"CR_RefClam",sx,sy+(open and 8+4*math.sin(elapsed*6) or 0),(open and 170 or 120)*(1+.2*pop),(open and 128 or 90)*(1+.2*pop),open and -8 or 0,open and 1 or .75)
                    if open then tint(name,1,.95,.8,1) else tint(name,.75,.78,.8,1) end
                end
            end
            local ty=(g.fireY or .16)*720-360-30
            visible("CR_HeatTrack1",true);pose("CR_HeatTrack1",0,ty,760,22)
            visible("CR_HeatTrack2",true);pose("CR_HeatTrack2",(g.bandMin+g.bandMax)/2*760-380,ty,(g.bandMax-g.bandMin)*760,30);tint("CR_HeatTrack2",.4,.9,.5,.45)
            visible("CR_HeatFill1",true);pose("CR_HeatFill1",fire*760-380,ty,46,46);tint("CR_HeatFill1",1,hot and .35 or (cold and .8 or .6),hot and .2 or .25,1)
            drawSpoon(spoonPoint and spoonPoint.x or 300,spoonPoint and spoonPoint.y or -5)
            local feel=""
            if fx.soupScore and elapsed-(fx.soupAt or -10)<1.4 then feel=fx.soupScore>=80 and "   ·   <color=#2F8F45>통통해요!</color>" or (fx.soupScore>=40 and "   ·   괜찮아요" or "   ·   <color=#C98018>질겨졌어요</color>") end
            txt(this.PanelText,"<b>2 / 3  조개 수프 끓이기</b>"..feel.."\n<size=21>"..soupLine(w).."</size>")
        elseif mode=="Steep" then
            -- 17 5.2: the kettle colours up on its own; the ring shows the band (green early, amber ready, brown late)
            -- and the steam breathes while the strainer waits. Reuses the stir art until a kettle panel exists.
            local phase=steepPhase(w);local t=w.steep or 0;local tea=state.config.tea or {bandMin=5.5,bandMax=6.5}
            local pulse=phase=="Ready" and .5+.5*math.sin(elapsed*2*math.pi*.8) or 0
            visible("CR_StirRing",true);pose("CR_StirRing",0,-5,600*(1+.03*pulse),366*(1+.03*pulse))
            if phase=="Early" then tint("CR_StirRing",.75,.9,.6,.35+.4*math.min(1,t/tea.bandMin)) elseif phase=="Ready" then tint("CR_StirRing",1,.8,.45,.7+.2*pulse) else tint("CR_StirRing",.6,.4,.25,.85) end
            for i=1,2 do local name="CR_FxSteam"..i;visible(name,true);local st=((elapsed+i*.6)%1.4)/1.4;pose(name,(i==1 and -120 or 110)+math.sin(elapsed*2+i)*14,40+st*120,70+st*40,90+st*50,math.sin(elapsed+i)*8);tint(name,1,1,1,math.sin(st*math.pi)*.6) end
            txt(this.PanelText,string.format("<b>허브차 우리기</b>   ·   %.1f초\n<size=21>%s</size>",t,phase=="Early" and "찻물이 번지는 중… 색 띠에 들어오면 톡 눌러 거름망을 건져요" or (phase=="Ready" and "지금이에요! 톡 눌러 거름망을 건져요" or "쓴 색이 돼요 · 서둘러 거름망을 건져요")))
        elseif mode=="Portion" then
            -- One bowl in the middle fills with the server-measured pour.
            local fill=math.min(1.5,w.pour or 0);local shown=math.min(1,fill)
            for i=1,3 do visible("CR_Bowl"..i,false) end
            visible("CR_Bowl2",true)
            refImage("CR_Bowl2","CR_CookFill",cookStyle.bowls[2],cookStyle.bowlY-22+shown*22,205*(.6+shown*.4),150*(.6+shown*.4))
            if fill>1.05 then tint("CR_Bowl2",1,.8,.7,1) else tint("CR_Bowl2",1,1,1,1) end
            visible("CR_Ladle",false)
            drawSpoon(cookStyle.bowls[2]-70,cookStyle.bowlY+165-(portionDrag and 30 or 0))
            local cup=w.recipeId=="HerbTea";local unit=cup and "잔" or "그릇"
            local feel=fill<.95 and "조금 더" or (fill<=1.05 and "딱 좋아요!" or "넘쳐요")
            txt(this.PanelText,string.format("<b>%s</b>   ·   %s에 %d%s 남음(이번 %s 포함)\n<size=21>%s을 누르고 있으면 따라요 · 100%%에서 손을 떼세요 · 지금 %d%% %s</size>",cup and "허브차 한 잔 따르기" or "수프 한 그릇 뜨기",cup and "주전자" or "냄비",w.portions or 0,unit,unit,unit,math.floor(fill*100+.5),feel))
        elseif mode=="Plating" then
            visible("CR_PlateZone",false)
            local fp,hp=cookStyle.fish,cookStyle.herb
            local fx,fy=w.placed.fish and cookStyle.plate.x or fp.x,w.placed.fish and cookStyle.plate.y or fp.y
            local hx,hy=w.placed.herb and cookStyle.plate.x+80 or hp.x,w.placed.herb and cookStyle.plate.y+15 or hp.y
            if cookInput.id and cookInput.point and cookInput.item then
                if cookInput.item=="fish" then fx,fy=cookInput.point.x+cookInput.dx,cookInput.point.y+cookInput.dy
                else hx,hy=cookInput.point.x+cookInput.dx,cookInput.point.y+cookInput.dy end
            end
            if w.recipeId=="HerbCarrot" then refImage("CR_PlateFish","CR_RefCarrot",fx,fy,250,190,90)
            elseif w.recipeId=="MushroomSkewer" then refImage("CR_PlateFish","CR_RefSkewer",fx,fy,330,40,-10)
            else refImage("CR_PlateFish","CR_CookFish",fx,fy,w.placed.fish and 330 or 440,w.placed.fish and 187 or 249) end
            refImage("CR_PlateHerb","CR_Leaf1",hx,hy,100,125,-65)
            if modal~="Ready" then txt(this.PanelText,(w.recipeId=="HerbGrilledFish" and not w.placed.fish) and "<b>3 / 3  생선 담기</b>\n<size=21>왼쪽 생선과 오른쪽 허브를 흰 접시로 옮겨주세요</size>" or (w.recipeId=="HerbGrilledFish" and "<b>3 / 3  허브 얹기</b>\n<size=21>오른쪽 허브를 접시 위 생선으로 끌어 얹어요</size>" or "<b>3 / 3  허브 얹기</b>\n<size=21>오른쪽 허브를 톡 눌러 접시 위 요리에 얹어요</size>")) end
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
    -- The caption moved under CR_PanelDeco (2026-11-10) so it draws above the Cozy ribbon; look there too.
    for _,parent in ipairs({this.Panel,this.serviceApi.uiService:Find("CR_PanelDeco")}) do
        if parent and not captionEntity then for _,child in ipairs(parent:GetChildren()) do if child.name=="Text (TMP)" then captionEntity=child;break end end end
    end
    -- Cozy result-window decor: CR_ArtSlot frames CR_FoodArt, CR_TitleRibbon sits under the caption's first line.
    fx.panelDeco=function()
        local food,slot,ribbon=graphics.CR_FoodArt,graphics.CR_ArtSlot,graphics.CR_TitleRibbon
        if slot and food then
            -- Only the result windows get the frame (user request 2026-11-10): during cooking CR_FoodArt is active
            -- too, and the frame showed as an empty square over the pot.
            local on=food.activeSelf==true and (modal=="HarvestResult" or modal=="Result");slot:SetActive(on)
            if on then local z=food.sizeDelta;slot.anchoredPosition=food.anchoredPosition;slot.sizeDelta=sg.Vector2.New(z.x+44,z.y+44) end
        end
        if ribbon then
            local on=(modal=="HarvestResult" or modal=="Result") and captionEntity~=nil;ribbon:SetActive(on)
            if on then local p,z=captionEntity.anchoredPosition,captionEntity.sizeDelta;ribbon.anchoredPosition=sg.Vector2.New(p.x,p.y+z.y/2-14);ribbon.sizeDelta=sg.Vector2.New(440,40) end
        end
    end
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
    handlers={Use=this.UseNearest,Alternate=this.AlternateNearest,Cancel=this.CancelWork,FlowPrimary=this.FlowConfirm,FlowSecondary=this.FlowOther,MixFish=this.SelectFish,MixHerb=this.SelectHerb,MixClam=this.SelectClam,SaveButton=this.SaveGame,DiscardButton=this.DiscardWork,ResetButton=this.ResetGame}
    for key,fn in pairs(handlers) do if this[key] then this[key].onClick:AddListener(fn) end end
    local names={"CR_CarryBadge","CR_ActionNotice","CR_CloseTool","CR_Cancel","CR_Use","CR_Save","CR_Hud","CR_Hint","CR_OrderBadge1","CR_OrderBadge2","CR_OrderBadge3","CR_TargetBadge","CR_ModalShade","CR_Alternate","CR_Discard","CR_FarmFish","CR_Shadow2","CR_Shadow3","CR_FarmSand","CR_FarmClam","CR_FarmBasket","CR_PointerMark","CR_StirRing","CR_FoodArt","CR_OrderArt","CR_MenuFishArt","CR_MenuSoupArt","CR_CutLine1","CR_CutLine2","CR_CutLine3","CR_CutStart","CR_CutEnd","CR_FlowPrimary","CR_FlowSecondary","CR_MixFish","CR_MixHerb","CR_MixClam","CR_Ladle","CR_PlateZone","CR_PlateFish","CR_PlateHerb","CR_PreviewGood","CR_PreviewBad","CR_PathZone"}
    names[#names+1]="CR_Reset";names[#names+1]="CR_Edit";names[#names+1]="CR_Reputation";names[#names+1]="CR_Book";names[#names+1]="CR_BookStar";for i=1,6 do names[#names+1]="CR_GuideShot"..i end;names[#names+1]="CR_BookPanel";names[#names+1]="CR_BookKit";names[#names+1]="CR_Hint(Clone)";names[#names+1]="CR_Hint(Clone)(Clone)"
    -- Order badges for seats 4-8 exist only once the Scene has CR_OrderBadge4..8 (optional).
    for i=4,8 do names[#names+1]="CR_OrderBadge"..i end
    for _,n in ipairs(fxNames) do names[#names+1]=n end
    for _,n in ipairs(herbNames) do names[#names+1]=n end
    for _,n in ipairs(refNames) do names[#names+1]=n end
    for _,n in ipairs(cookAssets) do names[#names+1]=n end
    for i=1,6 do names[#names+1]="CR_Dirt"..i;if i<=4 then names[#names+1]="CR_Leaf"..i end;if i<=3 then names[#names+1]="CR_Bowl"..i end end
    -- Pastel-skinned buttons/panels use a static RawImage frame; keep them out of the close-up art set
    -- so their labels are never hidden and their textures never swapped. (Function-local: top level is at its limit.)
    local skinnedUI={CR_Use=true,CR_Save=true,CR_Reset=true,CR_Cancel=true,CR_Alternate=true,CR_Discard=true,CR_FlowPrimary=true,CR_FlowSecondary=true,CR_Hud=true,CR_Hint=true,CR_ActionNotice=true}
    skinnedUI.CR_Edit=true;skinnedUI.CR_Reputation=true
    -- Cozy frames (2026-11-10): footers, herb title/basket label, ingredient buttons and the station badge are RawImages now.
    for _,n in ipairs({"CR_FishFooter","CR_ClamFooter","CR_HerbFooter","CR_HerbTitle","CR_HerbBasketLabel","CR_MixFish","CR_MixHerb","CR_MixClam","CR_TargetBadge"}) do skinnedUI[n]=true end
    for _,n in ipairs({"CR_TitleRibbon","CR_ArtSlot"}) do skinnedUI[n]=true;names[#names+1]=n end
    skinnedUI.CR_Book=true;skinnedUI.CR_BookStar=true;for i=1,6 do skinnedUI["CR_GuideShot"..i]=true end;skinnedUI.CR_BookPanel=true;skinnedUI.CR_BookKit=true;skinnedUI["CR_Hint(Clone)"]=true;skinnedUI["CR_Hint(Clone)(Clone)"]=true
    for _,name in ipairs(names) do
        local ref=this.serviceApi.uiService:Find(name);graphics[name]=ref
        if ref then ref:SetActive(false);local found,raw=ref:GetComponentByType(typeof(sg.UI.RawImage));if found and not skinnedUI[name] then arts[name]=raw end end
    end
    this.Panel:SetActive(false)
    local found,raw=this.Panel:GetComponentByType(typeof(sg.UI.RawImage));if found then panelImage=raw end
    workCamera=this.serviceApi.cameraService:FindCameraController("CR_WorkCamera")
    campCamera=this.serviceApi.cameraService:FindCameraController("CR_CampCamera")
    if workCamera then workCamera.priority=-20 end
    for _,name in ipairs(shotConfig.names) do shots[name]=this.serviceApi.cameraService:FindCameraController(name) end
    zoneConfig.read()
    -- Cell-board tile template for table placement: CR_Cell, a UIObject with a RawImage under the panel. The board
    -- clones it per hall cell (render). Optional: a Scene without it falls back to the single preview marker.
    local cell=this.serviceApi.uiService:Find("CR_Cell")
    if cell then local found,raw=cell:GetComponentByType(typeof(sg.UI.RawImage));place.tiles[1]={ref=cell,raw=found and raw or nil};cell:SetActive(false) end
    -- Top-view camera for table placement (optional): asleep until the placement view opens.
    place.top=this.serviceApi.cameraService:FindCameraController("CR_PlaceCamera")
    if place.top then place.top.priority=-20 end
    -- Follow mode starts with every fixed shot idle so the player camera is live from the first frame.
    -- Without it, start on the camp shot (spawn is inside the camp, so no overview-to-camp blend at spawn).
    if shotConfig.follow then for _,controller in pairs(shots) do controller.priority=shotConfig.idle end
    elseif not applyShot(shotConfig.camp) and campCamera then campCamera.priority=shotConfig.active end
    -- Lanterns of the light ring: the bulb material (slot 0, Lamp_Star_Light) glows through _EmissionPower (10 in the
    -- asset). The client turns it down by day and back up when the restaurant opens. Sorted around the camp centre.
    local ring=this.serviceApi.world:Find("CR_LightRing",typeof(sg.WorldObject))
    if ring then
        local atan2=math.atan2 or math.atan
        -- Sorted around the camp zone centre (Scene marker); without it, around the ring itself.
        local centre=zoneConfig.inner or ring.position
        for _,e in ipairs(ring:FindAll("Lamp_Star")) do
            local ok,obj=e:CastByType(typeof(sg.WorldObject))
            local found,renderer=false,nil
            if ok and obj then found,renderer=obj:GetComponentByType(typeof(sg.Renderer)) end
            local mat=found and renderer and renderer.material or nil
            -- Start dark (daytime look) until the first snapshot says otherwise, so a failed load never leaves them lit.
            if mat then local at=obj.position;mat:SetFloat("_EmissionPower",0);lanterns[#lanterns+1]={mat=mat,level=0,target=0,at=0,angle=atan2(at.z-centre.z,at.x-centre.x)} end
        end
        table.sort(lanterns,function(a,b) return a.angle<b.angle end)
    end
    this.scriptObject:Log("[CR_LANTERN] found "..#lanterns)
    for _,name in ipairs(workNames) do local obj=this.serviceApi.world:Find("CR_Work"..name,typeof(sg.WorldObject));if obj then obj:SetActive(false) end end
    joysticks=this.serviceApi.uiService:FindAll("JoyStickUI")
    -- Mobile controls (Btn_Action_Jump/Dash, QuickSlotBarUI) stay visible (user request 2026-11-08).
    for _,name in ipairs({"CR_ProfilePanel","CR_ReloadProfile"}) do
        for _,ref in ipairs(this.serviceApi.uiService:FindAll(name)) do hidden[#hidden+1]=ref end
    end
    for _,name in ipairs({"CR_Guest1","CR_Guest2","CR_Guest3","CR_Guest4","CR_Guest5","CR_Guest6","CR_Guest7","CR_Guest8","CR_Table2","CR_Table3","CR_Table4","CR_Table5","CR_Table6","CR_Table7","CR_Table8","CR_TablePreview"}) do worlds[name]=this.serviceApi.world:Find(name,typeof(sg.WorldObject)) end
    worlds.Table=this.TableVisual;worlds.DayLight=this.DayLight;worlds.NightLight=this.NightLight
    -- Movable pieces (user request 2026-11-06): Scene groups the edit view moves, found by name (same names as the
    -- server). Each remembers its Scene spot, where it stands until the owner places it on a cell.
    place.groups={}
    for key,name in pairs({Fire="CR_Fire",Box1="CR_Box1",Box2="CR_Box2",Box3="CR_Box3",Prep="CR_StationPrep",Grill="CR_StationGrill",Soup="CR_StationSoup",Kettle="CR_StationKettle",Depot="CR_StationDepot",Plate="CR_StationPlate"}) do
        local ref=this.serviceApi.world:Find(name,typeof(sg.WorldObject))
        if ref then local at=ref.position;place.groups[key]={ref=ref,x=at.x,y=at.y,z=at.z} end
    end
    -- HUD edit button (CR_Edit) and the keys of the edit view. Project Input: StarExchange1-4 = arrow keys,
    -- StarExchange5 = Q, StarExchange7 = B; F and E are the existing Custom Interaction / Interaction actions.
    place.keys={StarExchange1="Up",StarExchange2="Down",StarExchange3="Left",StarExchange4="Right",StarExchange5="Next",StarExchange7="Close",["Custom Interaction"]="Rotate",Interaction="Confirm"}
    if graphics.CR_Edit then local found,button=graphics.CR_Edit:GetComponentByType(typeof(sg.UI.Button));if found then place.editButton=button;button.onClick:AddListener(this.EditLayout) end end
    -- Reputation stars button (CR_Reputation, user request 2026-11-08) and its label (first child TMP).
    if graphics.CR_Reputation then
        local found,button=graphics.CR_Reputation:GetComponentByType(typeof(sg.UI.Button));if found then fx.repButton=button;button.onClick:AddListener(this.OpenReputation) end
        local child=graphics.CR_Reputation:GetChild(0);if child then local ok,label=child:GetComponentByType(typeof(sg.TextMeshProUGUI));if ok then fx.repLabel=label end end
    end
    if graphics.CR_Book then local found,button=graphics.CR_Book:GetComponentByType(typeof(sg.UI.Button));if found then place.bookButton=button;button.onClick:AddListener(this.OpenBook) end end
    -- New outline icon atlas (user request 2026-11-08): CR_IconAtlas only lends its texture to the ingredient icons
    -- (box badges below, storage slots, menu cards); the guest order badges keep the old atlas.
    if this.IconAtlas then local found,raw=this.IconAtlas:GetComponentByType(typeof(sg.UI.RawImage));if found and raw then fx.iconTexture=raw.texture end;this.IconAtlas:SetActive(false) end
    -- World-pin icons for stations without an ingredient/dish icon (user request 2026-11-08): UI/Icons/cr_pin_atlas.png
    -- (4x2 like the icon atlas: 1 storage, 2 menu board, 3 guest table, 4 ingredient box) on a hidden, transparent RawImage
    -- in AnchoredCanvas, found by its Scene name (no Expose slot: a new one did not reach the Inspector). Missing = no such pins.
    do local holder=this.serviceApi.uiService:Find("CR_OrderBadge1(Clone)(Clone)");if holder then local found,raw=holder:GetComponentByType(typeof(sg.UI.RawImage));if found and raw then fx.pinTexture=raw.texture end;holder:SetActive(false) end end
    this.scriptObject:Log("[CR_PIN] pinAtlas="..tostring(fx.pinTexture~=nil))
    -- Carried dish models (CR_FoodGrill/Prepared/Soup/Tea under CR_Camp), hidden until a dish is in hand.
    fx.foods={}
    for key,name in pairs({Grill="CR_FoodGrill",Prepared="CR_FoodPrepared",Soup="CR_FoodSoup",Tea="CR_FoodTea"}) do
        local ref=this.serviceApi.world:Find(name,typeof(sg.WorldObject));if ref then fx.foods[key]=ref;ref:SetActive(false) end
    end
    this.scriptObject:Log("[CR_LOOK] iconAtlas="..tostring(fx.iconTexture~=nil).." foods="..tostring(fx.foods.Grill~=nil and fx.foods.Soup~=nil and fx.foods.Tea~=nil and fx.foods.Prepared~=nil))
    -- Order bubbles 4-8 (2026-11-11): the Scene has three badges but eight guest visuals, so the day's fourth guest
    -- onward (the otter with its herb carrot) showed no order. Runtime clones of badge 1 fill the missing ones.
    for i=4,8 do
        local badge=graphics.CR_OrderBadge1
        if badge and not graphics["CR_OrderBadge"..i] then
            local copy=place.pinClone(badge,badge.parent)
            if copy then local found,raw=copy:GetComponentByType(typeof(sg.UI.RawImage));graphics["CR_OrderBadge"..i]=copy;arts["CR_OrderBadge"..i]=found and raw or nil;copy:SetActive(false) end
        end
    end
    -- Ingredient icons over filled boxes: clones of the order badge with the new icon atlas, one per box.
    for i=1,3 do
        local badge=graphics.CR_OrderBadge1
        -- Under the pin layer (JoyStickUI) like the world pins, so the HUD draws over them.
        local made,copy=pcall(function() local c=this.serviceApi.uiService:Instantiate(badge);local layer=place.pinLayer();if c and layer then c:SetParent(layer,sg.Vector3.New(0,0,0)) end;return c end)
        if not made or not copy then this.scriptObject:Log("[CR_BOX] badge clone failed "..i.." "..tostring(copy)) break end
        local found,raw=copy:GetComponentByType(typeof(sg.UI.RawImage));graphics["CR_BoxBadge"..i]=copy;arts["CR_BoxBadge"..i]=found and raw or nil;copy:SetActive(false)
        if found and raw and fx.iconTexture then raw.texture=fx.iconTexture end
    end
    for _,name in ipairs({"Chop","Pickup","Complete","Boil"}) do
        local obj=this.serviceApi.world:Find("CR_Sfx"..name,typeof(sg.WorldObject))
        if obj then local found,source=obj:GetComponentByType(typeof(sg.AudioSource));if found then sounds[name]=source end end
    end
    for _,name in ipairs({"Warning","Wash","Sizzle","Pop","Slice","Pick"}) do
        local ref=this["Sfx"..name]
        if ref then local found,source=ref:GetComponentByType(typeof(sg.AudioSource));if found then sounds[name]=source end end
    end
    -- The hanging stew pot under the log tripod (concept 01) replaced CookingPot_1_A on the soup hearth.
    potFx.obj=this.serviceApi.world:Find("stew_pot",typeof(sg.WorldObject))
    if potFx.obj then potFx.home=potFx.obj.localPosition;potFx.euler=potFx.obj.localEulerAngles end
    camera=this.serviceApi.world:Find("PlayerCamera",typeof(sg.PlayerCameraController))
    if camera then
        -- Free camera (user request 2026-11-04): third-person Orbit around the character instead of the locked 45 deg top view.
        -- Drag (right-drag outside UI; touch drag unverified) rotates, wheel/pinch zooms. Starts near the old concept-01 framing
        -- (pitch 45, distance 12, FOV 38). Min distance 5 stays above the first-person enter distance. Time-of-day cue shots still
        -- take over briefly through their higher priority.
        camera:SetThirdPersonControl(sg.PlayerCameraController.ThirdPersonControl.Orbit)
        camera:SetLookInputMode(sg.PlayerCameraController.LookInputMode.Drag)
        camera:SetCameraRotationSpeed(1,1);camera:SetZoomSpeed(0.6);camera:SetFov(38)
        camera:SetDistanceRange(5,26);camera:SetPitchRange(15,75)
        camera:ExitTopView();camera:SetDistanceImmediate(12);camera:SetPitch(45)
        if shotConfig.follow then camera.priority=shotConfig.follow end
    end
    if this.serviceApi.characterUIService then nameplatePolicy=this.serviceApi.characterUIService.showLocalCharacterUI end
    if this.serviceApi.environmentService and this.serviceApi.environmentService.renderSetting then ambientPrevious=this.serviceApi.environmentService.renderSetting.ambientLight end
    startCloseup()
    this.scriptObject:Log("[CRCAMP_UI] READY")
end
-- 17 3.4: at most two alert chips at the top centre, shown over open panels too. Each row is a
-- shaped icon + short text + seconds left; urgency is told by colour AND shape (▲ danger, ● warning,
-- ◆ info). Sources: grill from h>=90 (1-A), soup foam waiting for its circles (1-C), customer wait
-- from 30 s left and teammate signals (reserved: the server sends neither field yet), sale results.
-- Reuses CR_ActionNotice (AnchoredCanvas, drawn over panels); gentle 0.8 Hz size breathing, never blinks.
local chipLook={{"▲","#FF6A4D"},{"●","#FFD36A"},{"◆","#7FE0D0"}}
local alertShown=false
local function updateGrillAlert()
    local ref=graphics.CR_ActionNotice;if not ref or not state then return end
    local m,cfg,p=state.metadata,state.config or {},player()
    local chips={}
    local function add(level,text,left) chips[#chips+1]={level=level,text=text,left=left} end
    if m.period=="Business" then
        local v=stationFood("Grill");local _,_,warn,burnt=grillLimits()
        local grilling=v and v.stage=="Grill" and v.heating and v.heat
        local h=grilling and (v.heat[v.face or 1] or 0) or 0
        local burntAny=grilling and ((v.heat[1] or 0)>=burnt or (v.heat[2] or 0)>=burnt)
        if grilling and (h>=warn or burntAny) and modal~="Grill" and modal~="Discard" then
            if burntAny then add(1,"생선이 탔어요 · 화구에서 폐기")
            else local left=(burnt-h)/(cfg.heatRate or 12);add(left<=3 and 1 or 2,"생선이 타기 직전 · 생선 화구로",left) end
        end
        -- Tea in (or past) its colour band while nobody is at the kettle (17 5.2): the strainer is waiting.
        local kettle=stationFood("Kettle")
        if kettle and kettle.stage=="Steep" and steepPhase(kettle)~="Early" and not (p and p.workId==kettle.id) and modal~="Discard" then
            local tea=cfg.tea or {bandMax=6.5};add(steepPhase(kettle)=="Late" and 1 or 2,"찻물이 알맞아요 · 주전자에서 거름망 건지기",math.max(0,tea.bandMax-(kettle.steep or 0)))
        end
        local pot=stationFood("Soup")
        -- Clam soup (2026-11-08): an open clam waits for the ladle; a fire too high foams over.
        if pot and pot.stage=="Soup" and pot.soup and not (p and p.workId==pot.id) and modal~="Discard" then
            local sp=pot.soup;local g=cfg.soup or {bandMax=.7,toughAt=4.5};local left
            for _,cl in ipairs(sp.clams or {}) do if cl.open and not cl.score then local l=(g.toughAt or 4.5)-((sp.cook or 0)-cl.open);if not left or l<left then left=l end end end
            if left then add(2,"조개가 벌어졌어요 · 솥에서 국자로 건지기",math.max(0,left))
            elseif (sp.fire or .5)>(g.bandMax or .7) then add(1,"솥 불이 세요 · 거품이 넘쳐요") end
        end
        for _,oid in ipairs(m.orderIds or {}) do
            local o=state.orders[oid]
            if o and type(o.patienceLeft)=="number" and o.patienceLeft<=30 and not o.rewarded and o.customerState~="Exited" then add(o.patienceLeft<=10 and 2 or 3,"손님이 기다려요 · "..place.name(o.tableId),o.patienceLeft) end
        end
    end
    if type(m.signal)=="table" and type(m.signal.text)=="string" then add(3,m.signal.text,m.signal.left) end
    if saleChip and elapsed<saleChip.untilAt then add(3,saleChip.text) end
    table.sort(chips,function(a,b) if a.level~=b.level then return a.level<b.level end return (a.left or math.huge)<(b.left or math.huge) end)
    local lines={}
    for i=1,math.min(2,#chips) do
        local c=chips[i];local look=chipLook[c.level]
        lines[i]="<color="..look[2].."><b>"..look[1].."</b></color> "..c.text..(c.left and string.format("  <b>%d초</b>",math.ceil(c.left)) or "")
    end
    if #lines>0 then
        alertShown=true
        local s=1+.04*math.sin(elapsed*2*math.pi*.8);local two=#lines>1
        ref:SetActive(true);ref.anchoredPosition=sg.Vector2.New(0,two and 282 or 300);ref.sizeDelta=sg.Vector2.New((two and 640 or 580)*s,(two and 100 or 64)*s)
        txt(this.ActionNoticeText,table.concat(lines,"\n"))
    elseif alertShown then
        alertShown=false;ref.anchoredPosition=sg.Vector2.New(0,-214);ref.sizeDelta=sg.Vector2.New(1040,64)
    end
end
-- L-3: select one shot by name. Returns false when the controller is missing or the change is held by an open panel.
applyShot=function(name)
    if not shots[name] then return false end
    if panelOpen then pendingShot=name;return false end
    if currentShot==name then return true end
    for key,controller in pairs(shots) do controller.priority=key==name and shotConfig.active or shotConfig.idle end
    currentShot=name;pendingShot=nil
    this.scriptObject:Log("[CR_SHOT] "..name)
    return true
end
-- Zone shapes come from Scene markers, so moving the level never needs a Lua edit. A missing marker only switches
-- that zone off (logged once at start).
function zoneConfig.read()
    local world=this.serviceApi.world
    local function shape(name)
        local ref=world and world:Find(name,typeof(sg.WorldObject))
        if not ref then this.scriptObject:Log("[CR_ZONE] marker missing "..name);return nil end
        local p,s=ref.position,ref.lossyScale;return {x=p.x,z=p.z,rx=math.abs(s.x),rz=math.abs(s.z)}
    end
    zoneConfig.inner=shape("CR_ZoneCampInner");zoneConfig.outer=shape("CR_ZoneCampOuter")
    zoneConfig.regions={beach=shape("CR_ZoneBeach"),forest=shape("CR_ZoneForest")}
end
-- Ellipse test: e = {x,z,rx,rz} (centre and radii).
function zoneConfig.inside(x,z,e) local dx,dz=(x-e.x)/e.rx,(z-e.z)/e.rz;return dx*dx+dz*dz<=1 end
-- L-4: camp zone with hysteresis. Enter on the inner ellipse at once; leave after staying outside the outer one for
-- exitDwell seconds. The band between keeps the current shot. A second crossing inside repeatWindow is deferred.
-- Outside the camp: inside the CR_ZoneBeach box is the beach, inside CR_ZoneForest the forest. The current region is
-- kept until the player is regionMargin past its edge; the path between regions keeps whatever shot is showing.
function zoneConfig.region(x,z,current)
    for _,name in ipairs({"beach","forest"}) do
        local b=zoneConfig.regions[name];local grow=current==name and zoneConfig.regionMargin or 0
        if b and math.abs(x-b.x)<=b.rx/2+grow and math.abs(z-b.z)<=b.rz/2+grow then return name end
    end
    return nil
end
-- L-4 + 2nd-stage shots: camp ellipse with hysteresis (enter the inner one at once, leave the outer one after
-- exitDwell), then beach / forest / overview outside. A flip straight back to the shot just left is held for
-- repeatWindow seconds so a boundary walk does not make the camera bounce.
updateZone=function()
    if elapsed<zoneHoldUntil then return end
    local localPlayer=this.serviceApi.playerService.localPlayer
    local c=localPlayer and localPlayer.character
    if not c then return end
    local at=c.position
    local inner=zoneConfig.inner~=nil and zoneConfig.inside(at.x,at.z,zoneConfig.inner)
    local outer=zoneConfig.outer~=nil and zoneConfig.inside(at.x,at.z,zoneConfig.outer)
    if zoneInside==nil then zoneInside=inner;zoneExitSince=nil
    elseif zoneInside then
        if outer then zoneExitSince=nil
        else
            zoneExitSince=zoneExitSince or elapsed
            if elapsed-zoneExitSince>=zoneConfig.exitDwell then zoneInside=false;zoneExitSince=nil end
        end
    elseif inner then zoneInside=true end
    -- Follow mode: the camp zone is still tracked (opening cut) but no fixed shot is chosen; a finished cue shot is
    -- released here so the player camera takes over again.
    if shotConfig.follow then
        if currentShot and not cueShot then
            for _,controller in pairs(shots) do controller.priority=shotConfig.idle end
            currentShot=nil;this.scriptObject:Log("[CR_SHOT] follow")
        end
        return
    end
    local wanted
    if zoneInside then zoneRegion=nil;wanted=shotConfig.camp
    else
        zoneRegion=zoneConfig.region(at.x,at.z,zoneRegion)
        if zoneRegion then wanted=shotConfig[zoneRegion]
        elseif currentShot==shotConfig.camp or not currentShot then wanted=shotConfig.overview end
    end
    if wanted and not shots[wanted] then wanted=shotConfig.overview end
    if not wanted or wanted==currentShot or wanted==pendingShot then return end
    if lastShotChange and wanted==lastShotChange.from and elapsed-lastShotChange.at<zoneConfig.repeatWindow then return end
    local from=currentShot
    this.scriptObject:Log(string.format("[CR_ZONE] %s -> %s at %.1f,%.1f",tostring(from),wanted,at.x,at.z))
    if applyShot(wanted) then lastShotChange={from=from,at=elapsed} end
end
-- L-6: a cue holds one shot for a while, hides the stick and keeps the zone logic quiet; ending it re-evaluates the zone.
local function startCue(name,seconds)
    if not shots[name] then return false end
    cueShot=name;cueStart=elapsed;cueUntil=elapsed+seconds;zoneHoldUntil=cueUntil
    if seconds<math.huge and input and input.gate then input.gate:BlockAction("CR_SceneCue","D-padMove") end
    for _,ref in ipairs(joysticks) do ref:SetActive(false) end
    applyShot(name)
    this.scriptObject:Log("[CR_CUE] "..name.." "..tostring(seconds))
    return true
end
updateSceneCue=function(force)
    if not cueShot then return end
    if force or elapsed>=cueUntil then
        cueShot=nil;cueUntil=0;zoneHoldUntil=0;zoneInside=nil
        if input and input.gate then input.gate:ClearAllActionsByTag("CR_SceneCue") end
        for _,ref in ipairs(joysticks) do ref:SetActive(not panelOpen) end
        this.scriptObject:Log("[CR_CUE] end"..(force and " (skipped)" or ""))
    end
end
periodCue=function(oldPeriod,newPeriod,day)
    if newPeriod=="Day" then startCue(shotConfig.overview,cueConfig.dayStart)
    elseif newPeriod=="Business" then
        -- Opening cut only for a player inside the camp (18 5절: a partner out in the field gets the chip only).
        if zoneInside then startCue("CR_OpenCamera",day>1 and cueConfig.openingCutLater or cueConfig.openingCut) end
    elseif newPeriod=="Closed" then startCue("CR_RestCamera",math.huge)
    elseif cueShot then updateSceneCue(true) end
end
setLanterns=function(on,instant)
    local interval=on and lanternConfig.onInterval or lanternConfig.offInterval
    for i,l in ipairs(lanterns) do
        l.target=on and lanternConfig.lit or 0;l.at=elapsed+(instant and 0 or (i-1)*interval)
        if instant then l.level=l.target;l.mat:SetFloat("_EmissionPower",l.level) end
    end
    if #lanterns>0 then this.scriptObject:Log("[CR_LANTERN] "..(on and "on" or "off")..(instant and " (instant)" or "")) end
end
local function updateLanterns(dt)
    local step=lanternConfig.lit/lanternConfig.fade*dt
    for _,l in ipairs(lanterns) do
        if l.level~=l.target and elapsed>=l.at then
            if l.level<l.target then l.level=math.min(l.target,l.level+step) else l.level=math.max(l.target,l.level-step) end
            l.mat:SetFloat("_EmissionPower",l.level)
        end
    end
end
local function updateAmbient()
    if not amb.to or amb.from==amb.to or not this.serviceApi.environmentService then return end
    local settings=this.serviceApi.environmentService.renderSetting;if not settings then return end
    local t=math.min(1,(elapsed-amb.start)/amb.blend)
    local c={}
    for i=1,3 do c[i]=amb.from[i]+(amb.to[i]-amb.from[i])*t end
    settings.ambientLight=sg.Color.New(c[1],c[2],c[3],1)
    if t>=1 then amb.from=amb.to end
end
-- Interaction outline (user request 2026-11-02): the nearest interactable within reach (3.8 m, same as the action
-- button) lights the ZammySmith Lit rim on its props; walking away or opening a panel restores the saved rim values.
-- Props are found under CR_Camp by name and kept only if they stand near that station. Client presentation only.
local rimFx={key=nil,mats={},names={Depot={"Barrel_Oak"},Prep={"Crate_Wood(Clone)"},Grill={"Stove","Pan_2_A"},
    Soup={"Stove","stew_pot","Stump(Clone)"},Board={"Board_Display"},Table={"Stump"},
    Herb={"Grass_BroadLeaf_S","Grass_BroadLeaf_S(Clone)"},Clam={"Rock_Flat_Moss","Rock_Flat_Moss(Clone)"}},
    radius={Prep=1.8,Soup=1.9,Table=.8}}
-- Ingredient boxes and the kettle light up too; a movable piece is searched inside its own Scene group.
rimFx.names.Box={"Crate_Wood","Crate_Wood(Clone)"};rimFx.names.Kettle={"Stove"};rimFx.names.Plate={"Plate_1_A"}
function rimFx.clear()
    for _,m in ipairs(rimFx.mats) do m.mat:SetColor("_RimColor",m.color);m.mat:SetFloat("_RimPower",m.power) end
    rimFx.mats={};rimFx.key=nil
end
function rimFx.add(obj)
    local found,renderer=obj:GetComponentByType(typeof(sg.Renderer))
    local mat=found and renderer and renderer.material
    if not mat then return false end
    -- Outlined props (CR_Outlined_* shaders) get place.outlineDraw's screen outline instead of the gold rim.
    local okToon,toon=pcall(function() return mat:IsKeywordEnabled("CR_SCREEN_OUTLINE") end)
    if okToon and toon then return true end
    rimFx.mats[#rimFx.mats+1]={mat=mat,color=mat:GetColor("_RimColor"),power=mat:GetFloat("_RimPower")}
    mat:SetColor("_RimColor",sg.Color.New(1,.86,.4,1));mat:SetFloat("_RimPower",2)
    return true
end
function rimFx.update()
    local key,dist
    if state and not panelOpen then key,dist=nearest() end
    if key and dist>3.8 then key=nil end
    if key==rimFx.key then return end
    rimFx.clear()
    local st=key and state.stations[key];if not st then return end
    rimFx.key=key
    local kind=nodeKind(key) or (key:match("^Table") and "Table") or (st.kind=="Box" and "Box") or key
    local root=place.groups and place.groups[key] and place.groups[key].ref
    local names=rimFx.names[kind];if not names then return end
    rimFx.camp=rimFx.camp or this.serviceApi.world:Find("CR_Camp",typeof(sg.WorldObject))
    if not rimFx.camp then return end
    local r=rimFx.radius[kind] or 1.2
    for _,name in ipairs(names) do
        for _,e in ipairs((root or rimFx.camp):FindAll(name)) do
            local ok,obj=e:CastByType(typeof(sg.WorldObject))
            if ok and obj and obj.activeSelf then
                local at=obj.position
                -- Renderer on the prop itself, else on its direct children (imported models).
                if (at.x-st.x)^2+(at.z-st.z)^2<=r*r and not rimFx.add(obj) then
                    for _,child in ipairs(obj:GetChildren()) do local ok2,c=child:CastByType(typeof(sg.WorldObject));if ok2 and c then rimFx.add(c) end end
                end
            end
        end
    end
end
-- Toon outline roots for targets outside place.groups (user request 2026-11-08, rollout after the grill): a guest table
-- outlines its whole Scene group; the menu board and gather spots use the props rimFx lights (same names and radius).
function place.outlineFind(key)
    local st=state and state.stations[key];if not st then return {} end
    if key=="Table" and worlds.Table then return {worlds.Table} end
    local n=key:match("^Table(%d+)$");if n and worlds["CR_Table"..n] then return {worlds["CR_Table"..n]} end
    local kind=nodeKind(key) or (key:match("^Table") and "Table") or key
    local names=rimFx.names[kind];if not names then return {} end
    rimFx.camp=rimFx.camp or this.serviceApi.world:Find("CR_Camp",typeof(sg.WorldObject))
    if not rimFx.camp then return {} end
    local r=rimFx.radius[kind] or 1.2;local roots={}
    for _,name in ipairs(names) do
        for _,e in ipairs(rimFx.camp:FindAll(name)) do
            local ok,obj=e:CastByType(typeof(sg.WorldObject))
            if ok and obj then local at=obj.position;if (at.x-st.x)^2+(at.z-st.z)^2<=r*r then roots[#roots+1]=obj end end
        end
    end
    return roots
end
-- 1-C remainder: while foam waits for its circles the pot on the soup stove rattles (lid jumping) and the bubbling
-- repeats, faster and louder as the window runs out. Local presentation; the server owns phase and timing.
local function updatePot()
    local pot=state and stationFood("Soup")
    local soupCfg=state and state.config and state.config.soup or {bandMax=.7,boilOver=2.5}
    if pot and pot.stage=="Soup" and pot.soup and (pot.soup.fire or .5)>(soupCfg.bandMax or .7) then
        local urgency=math.min(1,math.max(0,(pot.soup.foam or 0)/(soupCfg.boilOver or 2.5)))
        if elapsed>=(fx.boilNext or 0) then fx.boilNext=elapsed+1.3-.5*urgency;sound("Boil",.35+.55*urgency) end
        local obj,home,euler=potFx.obj,potFx.home,potFx.euler
        if obj and home and euler then
            local hop=math.abs(math.sin(elapsed*(14+8*urgency)))*(.02+.03*urgency);local tilt=1.5+2.5*urgency
            obj.localPosition=sg.Vector3.New(home.x,home.y+hop,home.z)
            obj.localEulerAngles=sg.Vector3.New(euler.x+math.sin(elapsed*23)*tilt,euler.y,euler.z+math.cos(elapsed*19)*tilt)
            potFx.shaking=true
        end
    elseif potFx.shaking then
        potFx.shaking=false;potFx.obj.localPosition=potFx.home;potFx.obj.localEulerAngles=potFx.euler
    end
end
function this.OnUpdate(dt)
    if fx.fmOn() then return end
    elapsed=elapsed+dt;poll=poll+dt
    fx.fixedTick()
    if closedTask then local p=player();if elapsed>closedUntil or not p or p.taskId~=closedTask then closedTask=nil;dirty=true end end
    if modal=="Opening" and elapsed>openingUntil then modal=nil;openingCommand=nil;dirty=true end
    if modal=="Placement" and elapsed<(place.settle or 0) then dirty=true end
    if poll>=.2 or dirty then
        -- Taps and snapshots render on the next frame (17 3.4: button reaction within 100 ms).
        if poll>=.2 then
            poll=0
            if this.Server then this.scriptObject:CallServer(this.Server,"Hello") end
            if state then for _,ref in ipairs(hidden) do ref:SetActive(false) end end
        end
        dirty=false
        render();if fx.panelDeco then fx.panelDeco() end
    end
    -- Every projected badge follows its world point each frame, not only when render() ran.
    for name,at in pairs(shotConfig.badges) do project(name,at.x,at.y,at.z) end
    animatePresentation(dt)
    updateCloseup(dt)
    updateGrillAlert()
    updatePot()
    rimFx.update()
    local p=player();local food=heldFood(p)
    place.invDraw(modal=="Inventory" and state~=nil and p~=nil,state and state.metadata.bin or {},p and p.bag or {},p)
    -- Carried ingredient in the hand (2026-11-08): client-side at the Righthand mount, like the dish models.
    if state then fx.showCarry(p) end
    place.bookDraw(modal=="Book" and state~=nil)
    place.hudDraw(state~=nil and not panelOpen and not place.menuUp)
    -- What the player carries is shown only as a 3D model now (user request 2026-11-08): ingredients on the hand mount
    -- (CRGameplayServer syncHeld), dishes in front of the character (fx.showFood). The floating icon stays hidden.
    art("CR_CarryBadge",nil)
    place.cardsDraw(modal=="Menu" and state~=nil)
    fx.starTick()
    fx.materialsTick()
    fx.growthTick()
    fx.nodeBob()
    updateSceneCue(false)
    updateAmbient()
    updateLanterns(dt)
    updateZone()
end
function this.OnDestroy()
    stopCloseup()
    rimFx.clear()
    setPanelMode(false,false)
    if nameplatePolicy~=nil and this.serviceApi.characterUIService then this.serviceApi.characterUIService.showLocalCharacterUI=nameplatePolicy end
    if ambientPrevious and this.serviceApi.environmentService then this.serviceApi.environmentService.renderSetting.ambientLight=ambientPrevious end
    if amb.sky and this.serviceApi.environmentService and this.serviceApi.environmentService.renderSetting then this.serviceApi.environmentService.renderSetting:SetSkyBox(nil);amb.sky=false end
    for _,source in pairs(sounds) do source:Stop() end
    if input then input.OnButtonAction:RemoveListener(this.OnInput);input.OnActionPosition:RemoveListener(this.OnPointer) end
    for key,fn in pairs(handlers or {}) do if this[key] then this[key].onClick:RemoveListener(fn) end end
    if place.editButton then place.editButton.onClick:RemoveListener(this.EditLayout) end
    if fx.repButton then fx.repButton.onClick:RemoveListener(this.OpenReputation) end
    if place.bookButton then place.bookButton.onClick:RemoveListener(this.OpenBook) end
end

