-- Custom, server-side pure rules and tunable data. No Unity API dependencies.
---@class CRCookingRules: MetaTables
---@type CRCookingRules: MetaTables
local this=__CREATOR__.new()
function this.GetClassName() return "CRCookingRules" end
function this.Create()
    local api={}
    local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
    api.Clamp=clamp
    -- GDD V4 0.4: daily harvest is per participant; customersPerPlayer fixes the day's guests by headcount.
    -- GDD V4 0.6 / 17 5.7: each wild ingredient is split over 2-3 nodes whose shares sum to the daily total.
    api.Config={bagCapacity=12,daily={Fish=3,Clam=3,Herb=3,Carrot=3,Mushroom=3},fishCount=3,fishSpeed=.65,fishRadius=.075,
        -- Three fish spots since 2026-11-09 (user request); Fish3's Scene anchor is CR_Camp/CR_Fish3.
        nodes={Fish={"Fish1","Fish2","Fish3"},Clam={"Clam1","Clam2","Clam3"},Herb={"Herb1","Herb2","Herb3"},Carrot={"Carrot1","Carrot2","Carrot3"},Mushroom={"Mushroom1","Mushroom2","Mushroom3"}},
        -- Growth slice (12 growth plan 4-8, 2026-11-08): carrots grow in the garden once its fence is built, mushrooms on
        -- the log once it stands; both are pulled with the wiggle-and-flick of the rock panel (their own gestures are a
        -- later step). Rice is bought at the plaza market from star marketStar, with restaurant money.
        nodeNeeds={Carrot="Garden",Mushroom="MushroomLog"},pryKinds={Carrot=true,Mushroom=true},
        market={Rice=8},marketStar=4,
        -- heatRate 15 (2026-11-08): a face is ready in 4 s, so a two-face fish takes about 10 s with the flip and the salt.
        spearDelay=.3,spearCooldown=.9,heatRate=15,
        -- GDD V4 0.6 / 6.3 fish prep: three gestures in panel-normalized space (cut_bg_v1 marks).
        -- near = full marks, far = zero, linear between. Tolerances and the swipe window are [hypothesis].
        cut={head={x=.305,y=.39},belly={x1=.363,x2=.702,y=.217},bones={{x=.514,y=.436},{x=.63,y=.426}},
            tapNear=.03,tapFar=.15,boneNear=.025,boneFar=.12,swipeMin=.12,swipeFast=1,swipeSlow=2.5},
        -- GDD V4 0.6 / 6.3 grill thresholds: perfect 60-85, warning from 90, burnt (unsellable) at 100.
        grillReady=60,grillPerfectMax=88,grillWarn=94,grillBurnt=100,
        -- GDD V4 0.7 E1/E3/L9/E5 (2026-11-03): T1 (Scene anchor) and T2 are basic, T3/T4 cost 60/96 (no 154
        -- step). Seats are per person: each camp table seats tableSeats guests, standing at seatOffsets
        -- (south chair, then east chair, rotated with the table). Guests per day = customersPerPlayer x
        -- headcount + customersPerExtraTable per table beyond T1 (T2 counts) + customersPerTerrace per
        -- terrace. Menu registrations are limited by menuSlots (basic 2; slots 3/4 open with reputation stars).
        -- The T2 default spot and the seat offsets are [hypothesis]; terraces are not implemented yet.
        -- Chairs (user request 2026-11-06): the placed piece is a chair, not a table. One chair = one cell =
        -- one guest, who sits on it (seatOffsets 0, seatHeight above the ground). Keys stay "Table", "Table2"...
        -- for save compatibility. Day 1 starts with two chairs (user request 2026-11-08); more are bought
        -- (40/60/80/100/120/140 G) within the chair cap (tableCap + star rewards + the deck), eight at most [hypothesis].
        basicTables=2,tableCosts={40,60,80,100,120,140},maxTables=8,tableSeats=1,
        -- Menu board slots 3/4 (user request 2026-11-10, replaces the 120/300 G purchase): a "menu" reward of
        -- stars 2 and 3 opens one slot each, so the dish a star opens can go on the board at once.
        maxMenuSlots=4,
        -- Table spots are cells of the hall grid the server reads from the Scene (CR_Layout/CR_TableHall);
        -- no world coordinate lives here. cellSize is the level grid step (19: 2 m cells). A table covers
        -- tableSpan cells along its length plus the cells its seats stand in. T1 snaps from its Scene
        -- anchor; a default table sits dCol/dRow cells from T1 (T2: three columns east, across the aisle).
        cellSize=2,tableSpan=1,
        -- The second basic chair sits two cells east of chair 1 (its Scene anchor), across the aisle.
        defaultTables={{id="Table2",dCol=2,dRow=0,rotation=0}},
        seatOffsets={{x=0,z=0}},seatHeight=.5,
        customersPerPlayer=3,customersPerExtraTable=1,customersPerTerrace=2,menuSlots=2,
        -- Guest flow (user request 2026-11-08, replaces the fixed day queue): guests keep coming while the restaurant
        -- is open. A new guest joins the line arrivalGap seconds after the last arrival whenever a chair is free (guests
        -- already leaving do not hold one) and some registered dish can still be made from the ingredients on hand minus
        -- the dishes other waiting guests have ordered. Every tent built shortens the gap by tentGap (never below
        -- arrivalGapMin). With no dish left nobody new comes; the owner closes once the last guest has left. The line
        -- at the entry seats one guest per entryGap seconds; a chair takes guestsPerTable guests. Values are [hypothesis].
        arrivalGap=12,tentGap=2,arrivalGapMin=5,guestsPerTable=1,entryGap=1.2,
        -- Guest wait (GDD V4 0.5 / 7.1): a guest whose order is not served within guestWaitSeconds of ordering
        -- leaves without paying and without affinity, and counts as handled. 0 = guests wait forever. This is
        -- the default; the server's Inspector value (CRGameplayServer.GuestWaitSeconds) replaces it [hypothesis: 120].
        guestWaitSeconds=120,
        -- Guests order by taste (17 5.2, user request 2026-11-06): a guest type likes the dishes in this order
        -- and picks among the registered dishes with portions left, weighted likeWeights by rank (favourite
        -- first). The favourite earns the +5 taste bonus. Types repeat in this order over the day's guests.
        -- Seafood soup (star 3 reward, 2026-11-08) is a favourite of penguin2 and a fallback for the others.
        -- Star guests (12 growth plan 2, slice 2026-11-08): each type comes from its star. kind groups ids for gifts;
        -- wait = own patience; gourmet tips only from satisfaction 90; group = that many come together ordering the same
        -- dish; late = last in the day's line. Their looks are a later step (every guest uses the penguin model).
        guests={{id="penguin1",kind="penguin",name="펝귄",star=1,likes={"HerbGrilledFish","HerbTea","ClamSoup","SeafoodSoup"}},
            {id="penguin2",kind="penguin",name="펝귄",star=1,likes={"SeafoodSoup","ClamSoup","HerbGrilledFish","HerbTea"}},
            {id="penguin3",kind="penguin",name="펝귄",star=1,likes={"HerbGrilledFish","ClamSoup","SeafoodSoup","HerbTea"}},
            -- The otter takes the star 2 dish second (user request 2026-11-10): without it no guest before star 3
            -- ordered the herb carrot, and star 3 needs eight of them served.
            {id="otter",kind="otter",name="수달",star=2,wait=150,likes={"ClamSoup","HerbCarrot","SeafoodSoup","MushroomRice","HerbGrilledFish"}},
            {id="rabbit",kind="rabbit",name="토끼",star=3,wait=90,likes={"HerbCarrot","MushroomSkewer","HerbTea","ClamSoup"}},
            {id="bear",kind="bear",name="곰",star=4,likes={"MushroomSkewer","MushroomRice","HerbGrilledFish","HerbCarrot"}},
            {id="fox",kind="fox",name="여우",star=4,gourmet=true,likes={"MushroomRice","SeafoodSoup","HerbCarrot","HerbGrilledFish"}},
            {id="cat",kind="cat",name="고양이 단체",star=5,group=3,likes={"HerbGrilledFish","MushroomSkewer","HerbCarrot","ClamSoup"}},
            {id="owl",kind="owl",name="부엉이",star=5,late=true,likes={"MushroomRice","HerbTea","SeafoodSoup","MushroomSkewer"}}},
        likeWeights={6,3,1,1},
        entrySeconds=.4,walkSeconds=2,eatSeconds=3,exitSeconds=2,
        -- Movable furniture besides tables (user request 2026-11-06): cooking stations, the delivery counter,
        -- the bonfire take one hall cell each. A key is movable in a session only when the Scene has its
        -- group object (server: d.Layout.movable). Ingredient boxes are retired (user request 2026-11-08):
        -- every ingredient is stored at the Depot and carried to the stations one at a time.
        movable={"Prep","Grill","Soup","Kettle","Depot","Fire"},boxes={},
        pourRate=.6,pourMax=1.5,
        -- Wild nodes regrow one ingredient per respawnSeconds, day or night, up to their share [hypothesis].
        -- GDD V4 0.7 E2: each node regrows at most respawnDailyPerPlayer x headcount per day [hypothesis].
        -- 20-minute run (user request 2026-11-11): a node regrows every 30 s, three times a day.
        respawnSeconds=30,respawnDailyPerPlayer=3,
        -- Cells no table may use also come from the Scene (CR_Layout/CR_TableBlock boxes, station anchors).
        -- User request 2026-11-08: every dish uses one of each ingredient it needs and makes one serving
        -- (soup: one clam, one bowl; tea: one herb, one cup). The station is where its ingredients are loaded.
        -- Plating table (user request 2026-11-08): the prep board takes only the main ingredient (prep); the herb is laid
        -- on at the plate station (plate). A Scene without CR_StationPlate loads everything at the board as before.
        recipes={HerbGrilledFish={name="허브 생선구이",needs={Fish=1,Herb=1},prep={Fish=1},plate={Herb=1},yield=1,price=40,station="Prep"},
            ClamSoup={name="조개 수프",needs={Clam=1},yield=1,price=28,station="Soup"},
            -- Reputation stars (2026-11-08): herb tea opens at star 2 (was day 2), seafood soup at star 3.
            -- Seafood soup is cooked in the soup pot: a fish loaded with the clam makes it instead of clam soup.
            HerbTea={name="허브차",needs={Herb=1},yield=1,price=12,station="Kettle",unlockStar=2},
            SeafoodSoup={name="해물 수프",needs={Fish=1,Clam=1},yield=1,price=58,station="Soup",unlockStar=3},
            -- Growth menus (12 growth plan 3, slice 2026-11-08): the carrot and the skewer go through the prep board (cut),
            -- the grill (both faces) and the plate like the fish; the mushroom rice is a pot dish (wash, stir, ladle) that
            -- also takes a fish, a mushroom and rice. Their own gestures (rolling, skewering, lid) are a later step.
            HerbCarrot={name="허브 당근구이",needs={Carrot=1,Herb=1},prep={Carrot=1},plate={Herb=1},yield=1,price=36,station="Prep",unlockStar=2},
            MushroomSkewer={name="버섯꼬치",needs={Mushroom=2,Herb=1},prep={Mushroom=2},plate={Herb=1},yield=1,price=50,station="Prep",unlockStar=3},
            MushroomRice={name="버섯 솥밥",needs={Fish=1,Clam=1,Mushroom=1,Rice=1},yield=1,price=95,station="Soup",unlockStar=4}},
        -- Guests queue over the registered dishes in this order (guest 1 takes the first, guest 2 the next...).
        menuOrder={"HerbGrilledFish","ClamSoup","HerbCarrot","MushroomSkewer","HerbTea","SeafoodSoup","MushroomRice"},
        -- 17 5.2 tea steep (seconds, [hypothesis]): the colour band is bandMin..bandMax. Lifting the strainer
        -- earlier fades the score to 0 over fadeEarly, later (bitter) over fadeLate. minTap ignores the first tap.
        tea={cups=1,bandMin=5.5,bandMax=6.5,fadeEarly=1.5,fadeLate=2.5,minTap=1},
        -- GDD V4 10.3/10.4 participation reward paid to the personal wallet at the closed summary:
        -- min(cap, base + rate x restaurant sales), only with one serving and minEvents valid events
        -- (ingredient deposits, finished cooking processes, successful servings). Values are [hypothesis].
        reward={base=15,rate=.1,cap=60,minEvents=3},
        items={Fish="생선",Clam="조개",Herb="허브",Carrot="당근",Mushroom="버섯",Rice="쌀"},
        itemOrder={"Fish","Clam","Herb","Carrot","Mushroom","Rice"},
        preferences={"HerbGrilledFish","ClamSoup","HerbGrilledFish"},
        rewardTiers={{min=90,tipRate=.25,affinity=4},{min=80,tipRate=.15,affinity=3},{min=60,tipRate=.05,affinity=2},{min=0,tipRate=0,affinity=1}},
        leaves={{x=.22,y=.45,mature=true},{x=.48,y=.7,mature=true},{x=.62,y=.43,mature=true},{x=.4,y=.27,mature=false}},
        -- 17 3.2 clam dig: hole ellipse (bubble and clam touch area), sand area, swept distance that
        -- exposes the clam (about one pass across the sand art) and the tremble dead zone [hypothesis].
        clam={x=.42,y=.5,rx=.19,ry=.25,area={x1=.12,x2=.7,y1=.22,y2=.82},sweepPath=.55,deadZone=.01,tapMax=.03,aspect=420/860},
        -- GDD V4 0.6 / 17 3.2 wash: dirt marks of the wash art in panel-normalized space; one brush stroke covers them.
        dirt={{x=.052,y=.464},{x=.128,y=.345},{x=.442,y=.44},{x=.564,y=.286},{x=.837,y=.476},{x=.93,y=.357}},
        wash={radius=.07,minPath=.3,aspect=420/860},
        -- GDD V4 0.6 / 6.3 stir: three boil-ups, two circles each. Times, speeds and reaction are [hypothesis].
        -- Pan grilling (user request 2026-11-08, reference: one-gesture craft sites): the fish rides a pan that has to keep
        -- moving. A horizontal direction change of at least shakeMin (panel fraction) while the pan is held is a shake;
        -- stickGrace s after the last shake the face starts sticking at stickRate %/s (100 = unsellable, like burnt).
        -- Salting was removed on 2026-11-09 (user request): no shaker, no salt score. The grain counter stays in the pan
        -- record for old saves only. [hypothesis] values.
        pan={shakeMin=.06,stickGrace=1,stickRate=22,grainsPerShake=2,saltTarget=12,saltTol=3,saltZero=10,
            fish={x=.5,y=.5,rx=.34,ry=.26}},
        -- Clam soup (user request 2026-11-08, replaces the three boil-ups): the fire slider (panel x 0..1, pressed below
        -- fireY) must stay in the simmer band. Cook time advances only while the fire is at least bandMin; above bandMax
        -- foam piles up and boils over every boilOver s (overPenalty each). Clam i opens at open[i] s of cook time; a tap
        -- on it within window s is full marks, fading to 0 at toughAt s; a clam never taken scores 0. The pot finishes alone
        -- finish s after the last opening. fireWeight = share of the pot score from the fire staying in the band. About 10 s
        -- with a steady fire. Values are [hypothesis].
        soup={clams=3,fireStart=.5,bandMin=.4,bandMax=.7,boilOver=2.5,open={3,6,9},window=1.5,toughAt=4.5,finish=4,
            fireY=.16,spots={{x=.3,y=.58},{x=.52,y=.46},{x=.7,y=.62}},spotR=.11,overPenalty=10,fireWeight=.3}}
    function api.Finite(v) return type(v)=="number" and v==v and math.abs(v)<1000000000 end
    function api.Integer(v) return api.Finite(v) and v%1==0 and v>=0 end
    -- Storage slot order (user request 2026-11-08): slotCount slots, each holding one ingredient kind or false (empty),
    -- in the order the player arranged. Unknown or repeated entries are dropped; a kind that is missing takes the first
    -- free slot, so every ingredient always has a slot.
    api.Config.slotCount=6
    function api.NormalizeOrder(order)
        local out,seen={},{}
        for i=1,api.Config.slotCount do
            local v=type(order)=="table" and order[i] or nil
            if type(v)=="string" and api.Config.items[v] and not seen[v] then out[i]=v;seen[v]=true else out[i]=false end
        end
        for _,k in ipairs(api.Config.itemOrder) do
            if not seen[k] then for i=1,api.Config.slotCount do if out[i]==false then out[i]=k;seen[k]=true;break end end end
        end
        return out
    end
    -- Moves item to slot n; whatever was there takes the item's old slot (swap, or a move into an empty slot).
    function api.ArrangeOrder(order,item,slot)
        if not api.Config.items[item] or not api.Integer(slot) or slot<1 or slot>api.Config.slotCount then return false end
        local from;for i=1,api.Config.slotCount do if order[i]==item then from=i end end
        if not from then return false end
        order[from]=order[slot];order[slot]=item;return true
    end
    -- Ingredient harvested at a wild node key ("Clam2" -> "Clam"), or nil for any other station.
    function api.NodeKind(key)
        for kind,list in pairs(api.Config.nodes) do for _,k in ipairs(list) do if k==key then return kind end end end
    end
    -- Building materials (user request 2026-11-08, 12 growth plan 4-6): wood and stone for the campground builds.
    -- Loose pieces on the ground are picked up with a plain Use; standing trees and rocks open a panel (axe chop,
    -- pry out). Scene children of CR_Materials name the key: Twig/Pebble come back every day, HallWood/HallStone
    -- are the hall's one-time tutorial leftovers, Tree/Rock give treeShare/rockShare a day. The day budget
    -- (3 twigs + 3 trees = wood 6, 2 pebbles + 2 rocks = stone 4) follows the plan; the numbers are [hypothesis].
    api.Config.materials={Wood="나무",Stone="돌"}
    api.Config.gather={treeShare=1,rockShare=1,chopHits=3,chopMin=.12,chopSlant=1.5,chopRearm=.05,pryWiggles=4,pryLeft=.4,pryRight=.6,flickMin=.2}
    -- Builds: the materials each site needs and the nights it takes after the last delivery (12 5: repair 0 G).
    -- Workshop is repaired on site with raw wood and stone. Every later facility (12 growth plan 5, step 3) is prepared
    -- at the repaired workshop: raw materials become parts there (Config.parts), and a blueprint whose parts are all in
    -- the workshop store starts with restaurant money and is finished after `nights` nights. star = reputation star
    -- that opens the blueprint. Effects of the star-1 facilities (fire rest, carrots) come with later steps.
    -- Effects (slice 2026-11-08): mood adds to the camp mood (tips); guests = extra guests a day; terrace / tables feed
    -- GuestCount and the chair cap; cabin = a gift-giving guest kind moves in and visits daily; Finale = ending place.
    -- 20-minute run (user request 2026-11-11): parts and prices cut to about a third, so the three facilities the
    -- stars need (workshop, garden, mushroom log) fit in one day's wood and stone; the rest stay optional.
    api.Config.builds={Workshop={Wood=3,Stone=2,nights=1},
        Campfire={name="모닥불 돌 광장",star=1,order=1,Plank=1,Cut=1,cost=20,nights=1,mood=5,effect="모닥불 휴식 · 분위기 +5"},
        Garden={name="텃밭 울타리·이랑",star=1,order=2,Plank=1,Cut=1,cost=30,nights=1,effect="당근 채집 열림"},
        Tent={name="해변 텐트 사이트",star=2,order=3,Plank=1,Cut=1,cost=50,nights=1,guests=1,effect="캠핑 손님 하루 +1"},
        Deck={name="테라스 데크",star=2,order=4,Plank=2,Cut=0,cost=60,nights=1,terrace=1,tables=1,effect="의자 한도 +1 · 바다 전망 자리"},
        MushroomLog={name="버섯 재배 원목",star=3,order=5,Plank=1,Cut=1,cost=40,nights=1,effect="버섯 채집 열림"},
        Gate={name="정문 아치·안내소",star=3,order=6,Plank=1,Cut=1,cost=60,nights=1,mood=5,effect="캠핑장 정문 · 분위기 +5"},
        Cabin1={name="숲 언덕 손님 오두막 1",star=4,order=7,Plank=2,Cut=1,cost=80,nights=1,cabin=true,effect="선물 준 손님이 이사 와 매일 방문"},
        Cabin2={name="숲 언덕 손님 오두막 2",star=4,order=8,Plank=2,Cut=1,cost=80,nights=1,cabin=true,effect="선물 준 손님이 이사 와 매일 방문"},
        Cabin3={name="숲 언덕 손님 오두막 3",star=4,order=9,Plank=2,Cut=1,cost=80,nights=1,cabin=true,effect="선물 준 손님이 이사 와 매일 방문"},
        Shelter={name="숲 언덕 쉼터",star=4,order=10,Plank=1,Cut=1,cost=40,nights=1,mood=10,effect="마을 쉼터 · 분위기 +10"},
        Viewpoint={name="돌다리·폭포 전망대",star=5,order=11,Plank=1,Cut=2,cost=80,nights=1,mood=10,effect="분위기 +10"},
        Finale={name="캠프파이어 광장",star=5,order=12,Plank=2,Cut=2,cost=120,nights=1,mood=10,effect="엔딩 장소"}}
    -- Guest gifts (12 growth plan 6, slice): at giftAt affinity a guest kind leaves a camping prop. The prop stands at
    -- its matching spot at once (Scene CR_Prop_<id>; placing it from the edit view is a later step) and adds mood.
    -- Every moodPerTip mood is +1%p tip on every tipping tier, at most moodTipMax; facilities add their own mood.
    api.Config.gifts={penguin={id="StringLights",name="줄전구",mood=10,where="텐트 사이트·홀"},otter={id="ClamChime",name="조개 풍경",mood=5,where="테라스 데크"},
        rabbit={id="FlowerPot",name="꽃 화분·당근 화단",mood=5,where="텔밭·정문"},bear={id="Hammock",name="해먹",mood=10,where="숲 언덕 쉨터"},
        fox={id="LanternArch",name="랜턴 아치",mood=5,where="정문"},cat={id="Parasol",name="파라솔과 쿠션",mood=5,where="테라스 데크"},
        owl={id="StarLights",name="별빛 조명",mood=10,where="폭포 전망대·캠프파이어 광장"}}
    api.Config.giftAt=15;api.Config.moodPerTip=10;api.Config.moodTipMax=.05
    -- Ending (12 growth plan 8): the camping festival is the business of day endingDay; the ending plays once at its
    -- settlement, then day endingDay+1 goes on as free play.
    -- 20-minute run (user request 2026-11-11): the ending now plays when the last star is claimed (session ClaimStar);
    -- endingDay 0 never matches a day, so no festival day is announced.
    api.Config.endingDay=0
    -- Fixed map (user decision 2026-11-11): the whole camp is one painted screen (Tests/FixedMap/fm_map.jpg on a ground
    -- plane of width x depth metres) under a fixed camera. When the Scene has the marker CR_FixedMap, the server places
    -- every station from this table instead of its island anchor: {u, v} = picture coordinates, 0..1 from the top-left.
    -- Stations of the old island that are not listed here do not exist on the fixed map. hall = {u, v, size x, size z}
    -- of the chair grid, entry = where guests walk in, spawns = the spots wild nodes move between. [hypothesis] layout.
    api.Config.fixedMap={width=20,depth=13.73,
        stations={Fish1={.86,.2},Fish2={.88,.42},Fish3={.9,.6},Clam1={.84,.3},Clam2={.86,.52},Clam3={.885,.72},
            Herb1={.255,.34},Herb2={.3,.3},Herb3={.25,.63},
            Depot={.335,.26},Prep={.45,.4},Grill={.55,.4},Plate={.5,.44},Soup={.637,.32},Kettle={.7,.3},Board={.41,.2},Fire={.637,.27},Table={.3,.675},
            Workshop={.198,.24},Market={.72,.14},SiteMushroomLog={.183,.5},SiteGarden={.196,.83},SiteCampfire={.497,.855},SiteTent={.773,.86},
            Carrot1={.165,.8},Carrot2={.2,.87},Carrot3={.235,.8},Mushroom1={.155,.48},Mushroom2={.185,.55},Mushroom3={.215,.48},
            Twig1={.36,.52},Twig2={.63,.53},Twig3={.45,.76},Pebble1={.7,.46},Pebble2={.33,.6},
            HallWood1={.42,.5},HallWood2={.56,.5},HallWood3={.5,.53},HallStone1={.6,.56},HallStone2={.4,.57},
            Tree1={.09,.3},Tree2={.08,.62},Tree3={.3,.08},Rock1={.74,.09},Rock2={.82,.7}},
        hall={.5,.602,10,4},entry={.36,1.02},
        spawns={Fish={{.86,.2},{.88,.42},{.9,.6},{.87,.32}},Clam={{.84,.3},{.86,.52},{.885,.72},{.87,.62}},
            Herb={{.255,.34},{.3,.3},{.25,.63},{.62,.6}},Carrot={{.165,.8},{.2,.87},{.235,.8}},Mushroom={{.155,.48},{.185,.55},{.215,.48}}}}
    function api.Mood(props,builds)
        local n=0
        for _,g in pairs(api.Config.gifts) do if (props or {})[g.id] then n=n+(g.mood or 0) end end
        for key,b in pairs(builds or {}) do local def=api.Config.builds[key];if def and def.mood and b.stage=="Built" then n=n+def.mood end end
        return n
    end
    function api.MoodTip(mood) return math.min(api.Config.moodTipMax,math.floor((mood or 0)/api.Config.moodPerTip)*.01) end
    -- Guest types of the day: every type open at the star, in config order with the late one last, then one visit per
    -- neighbour (cabin resident kind). The queue repeats this list over the day's guest count.
    function api.GuestList(star,neighbors)
        local list,late={},{}
        for _,g in ipairs(api.Config.guests) do if (g.star or 1)<=(star or 1) then if g.late then late[#late+1]=g else list[#list+1]=g end end end
        for _,g in ipairs(late) do list[#list+1]=g end
        for _,kind in ipairs(neighbors or {}) do for _,g in ipairs(api.Config.guests) do if (g.kind or g.id)==kind then list[#list+1]=g;break end end end
        return list
    end
    -- A node kind that waits for a facility (nodeNeeds) is open only once that facility is built.
    function api.NodeOpen(kind,builds)
        local need=api.Config.nodeNeeds[kind];if not need then return true end
        local b=(builds or {})[need];return b~=nil and b.stage=="Built"
    end
    -- Parts made at the workshop: a plank from 2 wood (saw), a cut stone from 2 stone (chisel). [hypothesis] counts.
    api.Config.parts={Plank={name="판자",Wood=2},Cut={name="다듬은 돌",Stone=2}}
    api.Config.craft={sawStrokes=4,sawLine=.5,sawBand=.15,sawLeft=.35,sawRight=.65,chiselHit=.1,chiselMove=.08,
        cracks={{x=.36,y=.62},{x=.56,y=.5},{x=.44,y=.34}}}
    local materialKeys={{"^Twig%d+$","Pickup","Wood"},{"^Pebble%d+$","Pickup","Stone"},{"^HallWood%d+$","Pickup","Wood",true},
        {"^HallStone%d+$","Pickup","Stone",true},{"^Tree%d+$","Tree","Wood"},{"^Rock%d+$","Rock","Stone"}}
    -- kind ("Pickup" | "Tree" | "Rock" | "Workshop"), the material it gives, and whether it never comes back.
    function api.MaterialKind(key)
        if key=="Workshop" then return "Workshop" end
        if key=="Market" then return "Market" end
        -- Site signs "Site<Build>" (SiteCampfire, SiteGarden) mark where a facility goes; gives = the build key.
        if type(key)=="string" and key:match("^Site%w+$") and api.Config.builds[key:sub(5)] and key~="SiteWorkshop" then return "Site",key:sub(5) end
        if type(key)~="string" then return nil end
        for _,m in ipairs(materialKeys) do if key:match(m[1]) then return m[2],m[3],m[4]==true end end
    end
    function api.NewGather() return {status="Started",hits=0,wiggles=0,leaves={}} end
    -- Axe chop (reworked 2026-11-08): a hit lands the moment the finger has dropped chopMin below the highest point of
    -- the current stroke, anywhere on the panel, as long as the drop runs more down than sideways (chopSlant). The
    -- stroke then has to rise a little (chopRearm) or start again before the next hit, so one swing is one hit.
    -- chopHits hits split one piece of wood off. Returns true when a piece comes off.
    function api.Chop(f,x,y,edge)
        local g=api.Config.gather
        if edge=="Press" then f.down=true;f.armed=true;f.tx,f.ty=x,y;f.low=y;return false end
        if not f.down or (edge~="Drag" and edge~="Release") then return false end
        if edge=="Release" then f.down=false end
        if not f.armed then
            f.low=math.min(f.low or y,y)
            if y-f.low>=g.chopRearm then f.armed=true;f.tx,f.ty=x,y end
            return false
        end
        if y>(f.ty or y) then f.tx,f.ty=x,y end
        local dy,dx=(f.ty or y)-y,math.abs(x-(f.tx or x))
        if dy<g.chopMin or dx>dy*g.chopSlant then
            if edge=="Release" and (f.ty or y)-y<g.chopMin*.5 then f.result="도끼를 위에서 아래로 힘껏 내려요" end
            return false
        end
        f.armed=false;f.low=y
        f.hits=(f.hits or 0)+1;f.chopSerial=(f.chopSerial or 0)+1
        if f.hits<g.chopHits then f.result=string.format("쿵! %d / %d",f.hits,g.chopHits);return false end
        f.hits=0;f.result="쩍! 나무 한 토막을 얻었어요";return true
    end
    -- Saw a plank (12 growth plan 5): hold the saw on the pencil line and push it left and right; each side change
    -- is a stroke and sawStrokes strokes cut one straight plank. Leaving the line band bends the cut, so the plank
    -- starts again from zero. Returns true when a plank is cut.
    function api.Saw(f,x,y,edge)
        local g=api.Config.craft
        if edge=="Press" then f.down=true;f.side=nil;return false end
        if not f.down then return false end
        if edge=="Release" then f.down=false;f.side=nil;return false end
        if edge~="Drag" then return false end
        if math.abs(y-g.sawLine)>g.sawBand then
            if (f.strokes or 0)>0 then f.result="선을 벗어나 비뚤어졌어요 · 다시 켜요" end
            f.strokes=0;f.side=nil;return false
        end
        local side=(x<g.sawLeft and "L") or (x>g.sawRight and "R") or nil
        if side and side~=f.side then
            if f.side then f.strokes=(f.strokes or 0)+1;f.result=string.format("쓱싹 %d / %d",f.strokes,g.sawStrokes) end
            f.side=side
        end
        if (f.strokes or 0)>=g.sawStrokes then f.strokes=0;f.side=nil;f.down=false;f.result="곧은 판자 한 장!";return true end
        return false
    end
    -- Chisel a stone (12 growth plan 5): tap the cracks in order (a tap = press and release without moving far).
    -- Returns true when the last crack splits off and the stone is square.
    function api.Chisel(f,x,y,edge)
        local g=api.Config.craft
        if edge=="Press" then f.down=true;f.px,f.py=x,y;return false end
        if edge~="Release" or not f.down then return false end
        f.down=false
        if math.abs(x-(f.px or x))>g.chiselMove or math.abs(y-(f.py or y))>g.chiselMove then return false end
        local n=(f.taps or 0)+1;local c=g.cracks[n]
        if not c then f.taps=0;return false end
        if (x-c.x)^2+(y-c.y)^2>g.chiselHit^2 then
            local other=false;for i,o in ipairs(g.cracks) do if i~=n and (x-o.x)^2+(y-o.y)^2<=g.chiselHit^2 then other=true end end
            f.result=other and "빛나는 금부터 순서대로 쳐요" or "금 간 곳을 정으로 톡 쳐요"
            return false
        end
        f.taps=n;f.chiselSerial=(f.chiselSerial or 0)+1
        if n<#g.cracks then f.result=string.format("탁! %d / %d",n,#g.cracks);return false end
        f.taps=0;f.result="네모난 돌 완성!";return true
    end
    -- Pry out: drag left and right across the rock to loosen it (each side change while held is a wiggle), then
    -- flick upward. A flick before pryWiggles only says it is still stuck. Returns true when the stone comes out.
    function api.Pry(f,x,y,edge)
        local g=api.Config.gather
        if edge=="Press" then f.sx,f.sy=x,y;f.down=true;f.side=nil;return false end
        if not f.down then return false end
        if edge=="Drag" then
            local side=(x<g.pryLeft and "L") or (x>g.pryRight and "R") or nil
            if side and side~=f.side then
                if f.side and (f.wiggles or 0)<g.pryWiggles then f.wiggles=(f.wiggles or 0)+1 end
                f.side=side
            end
            return false
        end
        if edge~="Release" then return false end
        f.down=false
        local up,dx=y-(f.sy or y),math.abs(x-(f.sx or x))
        if up<g.flickMin or dx>up then
            f.result=(f.wiggles or 0)>=g.pryWiggles and "이제 위로 쭉 튕겨 빼요" or string.format("좌우로 흔들어 흙을 풀어요 · %d / %d",f.wiggles or 0,g.pryWiggles)
            return false
        end
        if (f.wiggles or 0)<g.pryWiggles then f.result="아직 꽉 박혀 있어요 · 좌우로 더 흔들어요";return false end
        f.wiggles=0;f.result="쑥! 돌 하나를 빼냈어요";return true
    end
    -- Day stock per node: daily x headcount spread evenly, earlier nodes take the remainder (solo fish 2+1).
    -- Growth mini-games (12 growth plan 3-4 and 8, user request 2026-11-08). Panel space: x,y in 0..1, y up. Values are
    -- [hypothesis]. water: the can waters three sprouts (seconds inside radius); dwelling past puddle makes a puddle
    -- (no bonus); a sample that jumps more than fastStep waters nothing. pull: grab the leaf circle, wiggle, flick.
    -- twist: circles around the stem; faster than maxSpeed (rad/s) or wider than maxRadius breaks the cap. carrotCut:
    -- three diagonal strokes judged by their angle from 45 degrees. skewer: one stroke along the dotted line between
    -- x1 and x2, scored by the mean distance from the line. roll: a sideways swipe of minDx rolls the carrot to the next
    -- of faces faces; rolls swipes before it leaves the grill. fry: shakes side changes, a pause longer than gap starts
    -- over. boil: the lid opens best between lidMin and lidMax seconds after the rice went in; lidMax+auto ends it alone.
    api.Config.mini={water={sprouts={{x=.25,y=.34},{x=.5,y=.4},{x=.75,y=.34}},radius=.12,need=.5,puddle=1.6,fastStep=.14},
        pull={wiggles=3,left=.4,right=.6,flick=.18,leaf={x=.5,y=.64,r=.2}},
        twist={turns=1.2,maxSpeed=14,maxRadius=.3,minRadius=.03,stem={x=.5,y=.38,r=.22}},
        carrotCut={cuts=3,tolerance=30,minLen=.16},
        skewer={y=.5,x1=.2,x2=.8,band=.12,picks={.38,.62}},
        roll={rolls=2,minDx=.22,faces=3},
        fry={shakes=6,left=.4,right=.6,gap=1.2},
        boil={lidMin=6,lidMax=8.5,auto=4}}
    function api.NewCarrot() return {v=1,status="Started",step="Water",water={0,0,0},puddle={false,false,false},wiggles=0,down=false,leaves={}} end
    -- Watering: returns true the moment every sprout has enough water (step becomes Pull).
    function api.Water(f,x,y,edge,at)
        local g=api.Config.mini.water
        if edge=="Press" then f.down=true;f.lx,f.ly,f.lat=x,y,at;return false end
        if not f.down then return false end
        if edge=="Release" then f.down=false;f.lat=nil;return false end
        local dt=math.max(0,math.min(.25,(at or 0)-(f.lat or at or 0)));local jump=math.sqrt((x-(f.lx or x))^2+(y-(f.ly or y))^2)
        f.lx,f.ly,f.lat=x,y,at
        if jump>g.fastStep then f.result="너무 빨리 휘둘러 물이 덜 닿았어요";return false end
        local all=true
        for i,sp in ipairs(g.sprouts) do
            if (x-sp.x)^2+(y-sp.y)^2<=g.radius^2 then
                f.water[i]=(f.water[i] or 0)+dt
                if f.water[i]>g.puddle and not f.puddle[i] then f.puddle[i]=true;f.result="물웅덩이가 생겼어요 · 다른 새싹도 적셔요" end
            end
            if (f.water[i] or 0)<g.need then all=false end
        end
        if all then f.step="Pull";f.down=false;f.result="퐁! 새싹이 일어섰어요 · 잎을 잡고 좌우로 흔든 뒤 위로 튕겨요";return true end
        return false
    end
    function api.WaterEven(f) for _,p in ipairs(f.puddle or {}) do if p then return false end end;return true end
    -- Pulling: grab the leaf, wiggle left and right, flick up. A flick before enough wiggles only tears a leaf.
    function api.Pull(f,x,y,edge)
        local g=api.Config.mini.pull
        if edge=="Press" then
            local on=(x-g.leaf.x)^2+(y-g.leaf.y)^2<=g.leaf.r^2
            f.down=on;f.side=nil;f.sx,f.sy=x,y;if not on then f.result="잎을 잡아요" end
            return false
        end
        if not f.down then return false end
        if edge=="Drag" then
            local side=(x<g.left and "L") or (x>g.right and "R") or nil
            if side and side~=f.side then if f.side and (f.wiggles or 0)<g.wiggles then f.wiggles=(f.wiggles or 0)+1;f.result=string.format("흔들기 %d / %d",f.wiggles,g.wiggles) end;f.side=side end
            return false
        end
        if edge~="Release" then return false end
        f.down=false
        if y-(f.sy or y)<g.flick then return false end
        if (f.wiggles or 0)<g.wiggles then f.wiggles=0;f.result="잎만 끊어졌어요 · 다시 잡고 더 흔들어요";return false end
        f.result="뼁! 당근이 바구니로";return true
    end
    function api.NewTwist() return {v=1,status="Started",turn=0,down=false,leaves={}} end
    -- Twisting: returns done, broke. Circles around the stem add up; too fast or too wide breaks the cap.
    function api.Twist(f,x,y,edge,at)
        local g=api.Config.mini.twist;local cx,cy=g.stem.x,g.stem.y
        if edge=="Press" then
            local on=(x-cx)^2+(y-cy)^2<=g.stem.r^2
            f.down=on;f.angle=math.atan(y-cy,x-cx);f.at=at;if not on then f.result="밑동을 잡아요" end
            return false,false
        end
        if not f.down then return false,false end
        if edge=="Release" then f.down=false;if (f.turn or 0)>0 then f.result="조금 더 돌려요" end;return false,false end
        local r=math.sqrt((x-cx)^2+(y-cy)^2);local dt=math.max(.016,(at or 0)-(f.at or at or 0));f.at=at
        if r>g.maxRadius then f.down=false;f.result="너무 세게 당겨 갓이 부서졌어요";return false,true end
        if r<g.minRadius then return false,false end
        local a=math.atan(y-cy,x-cx);local d=math.abs(api.AngleDelta(a,f.angle or a));f.angle=a
        if d/dt>g.maxSpeed then f.down=false;f.result="너무 빨리 돌려 갓이 부서졌어요";return false,true end
        f.turn=(f.turn or 0)+d
        local need=g.turns*2*math.pi
        if f.turn>=need then f.down=false;f.result="톡! 버섯을 땀어요";return true,false end
        f.result=string.format("비틀기 %d%%",math.floor(f.turn/need*100))
        return false,false
    end
    -- Carrot board: three diagonal strokes (either diagonal); score by the angle from 45 degrees.
    function api.NewCarrotCut() return {v=3,step=1,cuts=0,total=0,down=false,judged=0} end
    function api.CarrotCut(c,x,y,edge)
        local g=api.Config.mini.carrotCut
        if c.cuts>=g.cuts then return true end
        if edge=="Press" then c.down=x>=0 and x<=1 and y>=0 and y<=1;c.sx,c.sy=x,y;return false end
        if not c.down or edge~="Release" then return false end
        c.down=false
        local dx,dy=x-(c.sx or x),y-(c.sy or y);local len=math.sqrt(dx*dx+dy*dy)
        if len<g.minLen then c.result="더 길게 그어요";return false end
        local a=math.abs(math.deg(math.atan(dy,dx)))%90;local dev=math.abs(a-45)
        if dev>=40 then c.result="비스듬히 그어요";return false end
        local score=100*clamp(1-dev/g.tolerance,0,1)
        c.cuts=c.cuts+1;c.total=c.total+score;c.lastScore=score;c.judged=c.cuts;c.step=math.min(g.cuts,c.cuts+1);c.score=c.total/c.cuts
        c.result=score>=80 and "삭! 예쁘게 쎀어요" or (score>=50 and "괜찮아요" or "조금 둘게 쎀어요")
        return c.cuts>=g.cuts
    end
    -- Skewer: one stroke along the dotted line from x1 to x2; the mean distance from the line is the score.
    function api.NewSkewer() return {v=4,step=1,down=false,dev=0,n=0,judged=0} end
    function api.Skewer(c,x,y,edge)
        local g=api.Config.mini.skewer
        if c.done then return true end
        if edge=="Press" then c.down=x<=g.x1+.12 and math.abs(y-g.y)<=g.band*1.5;c.dev=0;c.n=0;c.minX,c.maxX=x,x;if not c.down then c.result="왼쪽 끝에서 시작해요" end;return false end
        if not c.down then return false end
        if edge=="Drag" then c.dev=c.dev+math.abs(y-g.y);c.n=c.n+1;c.minX=math.min(c.minX or x,x);c.maxX=math.max(c.maxX or x,x);return false end
        if edge~="Release" then return false end
        c.down=false;c.maxX=math.max(c.maxX or x,x)
        if (c.maxX or 0)<g.x2 then c.result="점선을 따라 끝까지 꿰어요";return false end
        local mean=c.n>0 and c.dev/c.n or 0
        c.score=100*clamp(1-mean/g.band,0,1);c.lastScore=c.score;c.judged=1;c.done=true
        c.result=c.score>=80 and "꾹! 곧게 꿰었어요" or "꿰었어요 · 조금 비뚤었네요"
        return true
    end
    -- Frying: side changes while held are shakes; a pause longer than gap starts the count over.
    function api.NewFry() return {shakes=0,down=false,resets=0} end
    function api.Fry(f,x,y,edge,at)
        local g=api.Config.mini.fry
        if edge=="Press" then f.down=true;f.side=nil;return false end
        if not f.down then return false end
        if edge=="Release" then f.down=false;f.side=nil;return false end
        local side=(x<g.left and "L") or (x>g.right and "R") or nil
        if side and side~=f.side then
            if f.side then
                if f.lastAt and (at or 0)-f.lastAt>g.gap and f.shakes>0 then f.shakes=0;f.resets=(f.resets or 0)+1;f.result="멈추면 타요 · 계속 흔들어요" end
                f.shakes=f.shakes+1;f.lastAt=at;f.result=string.format("추약 추약 %d / %d",f.shakes,g.shakes)
            end
            f.side=side
        end
        if f.shakes>=g.shakes then f.down=false;f.result="버섯이 노릇해졌어요 · 쌀을 넣고 끓여요";return true end
        return false
    end
    function api.FryScore(f) return clamp(100-20*(f.resets or 0),40,100) end
    -- Lid: how good the moment of opening was, from the seconds since the rice went in.
    function api.LidScore(t)
        local g=api.Config.mini.boil
        if t<g.lidMin then return clamp(70*t/g.lidMin,0,70) end
        if t<=g.lidMax then return 100 end
        return clamp(100-90*(t-g.lidMax)/g.auto,10,100)
    end
    function api.NodeShares(kind,headcount)
        local list=api.Config.nodes[kind];local total=api.Config.daily[kind]*math.max(1,headcount or 1)
        local base,extra,shares=math.floor(total/#list),total%#list,{}
        for i,key in ipairs(list) do shares[key]=base+(i<=extra and 1 or 0) end
        return shares
    end
    -- GDD V4 0.7 E1: price of the next table, or nil once maxTables are owned. T1/T2 are basic.
    -- cap: chairs the restaurant may own now (api.TableCap; reputation stars raise it), at most maxTables.
    function api.TableCost(owned,cap)
        local c=api.Config;if (owned or 0)>=math.min(c.maxTables,cap or c.maxTables) then return nil end
        return c.tableCosts[math.max(1,(owned or 0)-c.basicTables+1)] or c.tableCosts[#c.tableCosts]
    end
    -- GDD V4 0.7 L9: guests per day = 3 x headcount + 1 per table beyond T1 + 2 per terrace.
    function api.GuestCount(headcount,tables,terraces)
        local c=api.Config
        return c.customersPerPlayer*math.max(1,headcount or 1)+c.customersPerExtraTable*math.max(0,(tables or 1)-1)+c.customersPerTerrace*(terraces or 0)
    end
    -- Hall grid built from a Scene box {x,y,z,sx,sz} (centre and size in metres). Cells are 1-based,
    -- column 1 / row 1 at the low-x / low-z corner; a cell index is (row-1)*cols+col.
    function api.Grid(box,cell)
        cell=cell or api.Config.cellSize
        if type(box)~="table" or not (api.Finite(box.x) and api.Finite(box.z) and api.Finite(box.sx) and api.Finite(box.sz)) then return nil end
        local cols,rows=math.floor(box.sx/cell+.5),math.floor(box.sz/cell+.5)
        if cols<1 or rows<1 then return nil end
        return {x0=box.x-cols*cell/2,z0=box.z-rows*cell/2,y=api.Finite(box.y) and box.y or 0,cell=cell,cols=cols,rows=rows}
    end
    function api.CellIndex(grid,col,row)
        if col<1 or row<1 or col>grid.cols or row>grid.rows then return nil end
        return (row-1)*grid.cols+col
    end
    function api.CellAt(grid,x,z) return math.floor((x-grid.x0)/grid.cell)+1,math.floor((z-grid.z0)/grid.cell)+1 end
    -- A table is addressed by the lowest cell of its footprint: tableSpan cells along x at 0/180
    -- degrees, along z at 90/270.
    -- Tables are "Table", "Table2"...; every other placed key (station, bonfire, box) takes one cell and
    -- has no seats. A missing key means a table, so older callers keep the table footprint.
    function api.IsTable(key) return key==nil or (type(key)=="string" and key:match("^Table%d*$")~=nil) end
    function api.IsBox(key) return type(key)=="string" and key:match("^Box%d+$")~=nil end
    local function footprint(rotation,key) local span=api.IsTable(key) and api.Config.tableSpan or 1;if rotation%180==0 then return span,1 end;return 1,span end
    function api.TableCenter(grid,col,row,rotation,key)
        local w,h=footprint(rotation,key)
        return grid.x0+(col-1+w/2)*grid.cell,grid.z0+(row-1+h/2)*grid.cell
    end
    -- Anchor cell of the table whose centre is nearest to a world point (Scene anchor, old metre layouts).
    function api.TableCellAt(grid,x,z,rotation,key)
        local w,h=footprint(rotation,key)
        return math.floor((x-grid.x0)/grid.cell-w/2+.5)+1,math.floor((z-grid.z0)/grid.cell-h/2+.5)+1
    end
    -- Footprint cells and seat cells (index lists), or nil when any of them leaves the grid. Seats use
    -- seatOffsets rotated with the table; a seat standing on a cell edge takes the cells on both sides.
    function api.TableCells(grid,col,row,rotation,key)
        local w,h=footprint(rotation,key);local cells,seats,seen={},{},{}
        for i=0,w-1 do for j=0,h-1 do
            local index=api.CellIndex(grid,col+i,row+j);if not index then return nil end
            cells[#cells+1]=index;seen[index]=true
        end end
        local cx,cz=api.TableCenter(grid,col,row,rotation,key);local a=math.rad(rotation);local e=grid.cell*.05
        for _,off in ipairs(api.IsTable(key) and api.Config.seatOffsets or {}) do
            local sx,sz=cx+off.x*math.cos(a)+off.z*math.sin(a),cz-off.x*math.sin(a)+off.z*math.cos(a)
            for _,dx in ipairs({-e,e}) do for _,dz in ipairs({-e,e}) do
                local index=api.CellIndex(grid,api.CellAt(grid,sx+dx,sz+dz));if not index then return nil end
                if not seen[index] then seen[index]=true;seats[#seats+1]=index end
            end end
        end
        return cells,seats
    end
    -- Cells no table may use: Scene block boxes {x,z,sx,sz} (every cell they overlap) and the cell under
    -- each fixed station point {x,z}. Returns a sorted index list.
    function api.BlockedCells(grid,boxes,points)
        local set,e={},grid.cell*.05
        for _,b in ipairs(boxes or {}) do
            local c1,r1=api.CellAt(grid,b.x-b.sx/2+e,b.z-b.sz/2+e);local c2,r2=api.CellAt(grid,b.x+b.sx/2-e,b.z+b.sz/2-e)
            for c=math.max(1,c1),math.min(grid.cols,c2) do for r=math.max(1,r1),math.min(grid.rows,r2) do set[api.CellIndex(grid,c,r)]=true end end
        end
        for _,p in ipairs(points or {}) do local index=api.CellIndex(grid,api.CellAt(grid,p.x,p.z));if index then set[index]=true end end
        local list={};for index in pairs(set) do list[#list+1]=index end;table.sort(list);return list
    end
    -- layout = {grid=,blocked=} from the Scene; placed = table key -> {col,row,rotation} (metadata.layout).
    -- A spot is free when the table's footprint and seat cells are inside the grid, not blocked and not
    -- used by another table's footprint or seats. ignore is the table being moved.
    -- Cooking pieces: every placed key that is neither a table nor the bonfire.
    function api.IsCooking(key) return type(key)=="string" and key~="Fire" and not api.IsTable(key) end
    function api.PlacementOk(layout,placed,col,row,rotation,ignore,key)
        local grid=layout and layout.grid;if not grid then return false,"PLACEMENT_UNAVAILABLE" end
        local cells,seats=api.TableCells(grid,col,row,rotation,key)
        if not cells then return false,"BLOCKED_PLACEMENT" end
        -- Zones (user request 2026-11-06): layout.kitchen is the cell list of the cooking zone (Scene marker
        -- CR_LayoutKitchen). Cooking pieces (stations, counter, ingredient boxes) go only inside it; tables
        -- with their seat cells and the bonfire go only outside it (the hall). Without the list there is one zone.
        if layout.kitchen then
            local zone={};for _,index in ipairs(layout.kitchen) do zone[index]=true end
            local cooking=api.IsCooking(key)
            for _,list in ipairs({cells,seats}) do for _,index in ipairs(list) do
                if cooking and not zone[index] then return false,"KITCHEN_ONLY" end
                if not cooking and zone[index] then return false,"HALL_ONLY" end
            end end
        end
        local taken={}
        for _,index in ipairs(layout.blocked or {}) do taken[index]=true end
        for other,at in pairs(placed or {}) do
            if other~=ignore and api.Integer(at.col) and api.Integer(at.row) then
                local c2,s2=api.TableCells(grid,at.col,at.row,api.Integer(at.rotation) and at.rotation or 0,other)
                for _,list in ipairs({c2 or {},s2 or {}}) do for _,index in ipairs(list) do taken[index]=true end end
            end
        end
        for _,list in ipairs({cells,seats}) do for _,index in ipairs(list) do if taken[index] then return false,"BLOCKED_PLACEMENT" end end end
        return true
    end
    -- First free spot, lengthwise first, scanning rows then columns: the default cursor and the fallback
    -- for a table whose saved spot no longer fits the Scene.
    function api.FirstFree(layout,placed,ignore,key)
        local grid=layout and layout.grid;if not grid then return nil end
        for _,rotation in ipairs({0,90}) do for row=1,grid.rows do for col=1,grid.cols do
            if api.PlacementOk(layout,placed,col,row,rotation,ignore,key) then return col,row,rotation end
        end end end
    end
    -- GDD V4 0.7 E2: a node regrows at most respawnDailyPerPlayer x headcount ingredients per day.
    function api.RegrowCap(headcount) return api.Config.respawnDailyPerPlayer*math.max(1,headcount or 1) end
    -- Reputation stars (user request 2026-11-08; growth of 17 5.1 fitted to the fish/clam/herb content). A star
    -- needs all three goals: reputation points (each served guest adds RepPoints of its satisfaction), servings
    -- of one dish, and money earned in one business shift (sales + tips of one day). The rewards apply once, when
    -- the player claims the star. Values aim at stars on about days 2, 5, 8 and 12 for one player [hypothesis].
    -- Reward kinds: recipe (unlocks a dish), tables (+n chairs allowed), bag (+n bag slots), ride (run speed x),
    -- patience (+n s guest wait), tips (+n tip rate).
    -- Table of 12 growth plan 2 (slice 2026-11-08): the served dish is the one the previous star opened. Herb tea and
    -- seafood soup stay as extra recipes of stars 2 and 3. The chair cap gains +1 at stars 2 and 5 and +1 from the deck.
    api.Config.stars={
        -- Restaurant rating goals lowered on 2026-11-09 (user request: star 2 = 50; the later stars scaled down with it).
        -- Star 2 lowered again on 2026-11-10 so day 1 can reach it: rating 25, two grilled fish, 60 G in one shift.
        -- 20-minute run (user request 2026-11-11): about four minutes a star for one player. Each star asks for two
        -- servings of the dish the star before opened, about four more guests (8-9 points each) and one modest night.
        {star=2,rep=15,dish="HerbGrilledFish",serve=2,shift=60,rewards={{kind="recipe",id="HerbCarrot"},{kind="recipe",id="HerbTea"},{kind="tables",n=1},{kind="menu",n=1}}},
        {star=3,rep=40,dish="HerbCarrot",serve=2,shift=80,rewards={{kind="recipe",id="MushroomSkewer"},{kind="recipe",id="SeafoodSoup"},{kind="ride",speed=1.35},{kind="bag",n=4},{kind="menu",n=1}}},
        {star=4,rep=70,dish="MushroomSkewer",serve=2,shift=100,rewards={{kind="recipe",id="MushroomRice"},{kind="patience",n=20}}},
        {star=5,rep=100,dish="MushroomRice",serve=2,shift=120,rewards={{kind="tips",n=.1},{kind="tables",n=1}}},
    }
    -- Chairs a restaurant may own before star rewards: the two basic ones and one to buy (user request 2026-11-08).
    api.Config.tableCap=3
    function api.RepPoints(satisfaction) return math.max(1,math.floor((satisfaction or 0)/10+.5)) end
    function api.NewReputation() return {star=1,points=0,served={},bestShift=0,perks={tables=0,bag=0,patience=0,tips=0,ride=nil,recipes={}}} end
    -- Goal for the next star, or nil at the top star.
    function api.StarGoal(star) for _,g in ipairs(api.Config.stars) do if g.star==(star or 1)+1 then return g end end end
    -- Progress toward the next star: {rep,serve,shift} each {have,need,done}, and whether all three are done.
    function api.StarProgress(rep)
        local g=rep and api.StarGoal(rep.star);if not g then return nil,false end
        local p={rep={have=rep.points or 0,need=g.rep},serve={have=(rep.served or {})[g.dish] or 0,need=g.serve,dish=g.dish},shift={have=rep.bestShift or 0,need=g.shift}}
        local all=true;for _,v in pairs(p) do v.done=v.have>=v.need;all=all and v.done end
        return p,all,g
    end
    -- Applies one star's rewards to the perks table.
    function api.ApplyStarRewards(perks,goal)
        for _,r in ipairs(goal.rewards) do
            if r.kind=="recipe" then perks.recipes[r.id]=true
            elseif r.kind=="ride" then perks.ride=r.speed
            else perks[r.kind]=(perks[r.kind] or 0)+r.n end
        end
    end
    function api.TableCap(perks) return math.min(api.Config.maxTables,api.Config.tableCap+((perks or {}).tables or 0)) end
    function api.RecipeUnlocked(recipe,perks) local r=api.Config.recipes[recipe];return r~=nil and (not r.unlockStar or ((perks or {}).recipes or {})[recipe]==true) end
    -- Random spawn (user request 2026-11-08): index of a free candidate spot (1..count, not in taken), chosen by the
    -- deterministic roll for (day, salt) so a replayed day picks the same spots; nil when every spot is taken.
    function api.PickSpot(count,taken,day,salt)
        local free={};for i=1,math.floor(count or 0) do if not (taken or {})[i] then free[#free+1]=i end end
        if #free==0 then return nil end
        return free[math.min(#free,math.floor(api.Roll(day or 1,salt or 0)*#free)+1)]
    end
    -- Deterministic roll in [0,1) for (day, guest index): the same day always replays the same orders.
    function api.Roll(day,index)
        local x=(math.floor(day)*7919+math.floor(index)*104729+12345)%2147483647
        for _=1,3 do x=(x*48271)%2147483647 end
        return x/2147483647
    end
    -- Dish a guest orders: weighted by taste among the registered dishes that still have portions (left).
    -- Returns the recipe id and whether it is the guest's favourite, or nil when no liked dish has a
    -- portion left (that guest does not come today, as before; GDD V4 0.5 "sold out, guests still come"
    -- is not implemented).
    function api.PickOrder(guest,registered,left,roll)
        local options,total
        local function collect(needStock)
            options,total={},0
            for rank,recipe in ipairs(guest.likes or {}) do
                if registered[recipe] and (not needStock or (left[recipe] or 0)>0) then
                    local weight=api.Config.likeWeights[rank] or 1;options[#options+1]={recipe=recipe,weight=weight};total=total+weight
                end
            end
        end
        collect(true)
        if #options==0 then return nil end
        local at=clamp(roll or 0,0,.999999)*total
        for _,option in ipairs(options) do at=at-option.weight;if at<0 then return option.recipe,option.recipe==guest.likes[1] end end
        local last=options[#options].recipe;return last,last==guest.likes[1]
    end
    -- Forecast for the menu board: how many of the day's guests have each dish as favourite.
    -- star / neighbors pick the day's guest types (GuestList); a group counts as that many guests of one favourite.
    function api.GuestTastes(count,star,neighbors)
        local tastes={};local list=api.GuestList(star or 1,neighbors);local i,slot=0,0
        while i<count do
            slot=slot+1;local g=list[(slot-1)%#list+1];local n=math.min(g.group or 1,count-i);i=i+n
            local favourite=g.likes[1];tastes[favourite]=(tastes[favourite] or 0)+n
        end
        return tastes
    end
    -- Menu board slots a restaurant at this star has: the basic menuSlots plus the "menu" rewards of every star up to
    -- it, at most maxMenuSlots (user request 2026-11-10).
    function api.MenuSlotsFor(star)
        local c=api.Config;local n=c.menuSlots
        for _,g in ipairs(c.stars) do if g.star<=(star or 1) then for _,r in ipairs(g.rewards) do if r.kind=="menu" then n=n+r.n end end end end
        return math.min(c.maxMenuSlots,n)
    end
    -- Recipe whose needs equal the ingredient mix exactly (menu registration), or nil.
    function api.RecipeFor(mix)
        for id,r in pairs(api.Config.recipes) do
            local match=true
            for k in pairs(api.Config.items) do if (mix[k] or 0)~=(r.needs[k] or 0) then match=false end end
            if match then return id end
        end
    end
    -- Tea steep (17 5.2): full marks inside the colour band, fading before (weak) and after (bitter).
    function api.SteepScore(t)
        local c=api.Config.tea;t=t or 0
        if t<c.bandMin then return clamp(100-(c.bandMin-t)/c.fadeEarly*100,0,100) end
        if t>c.bandMax then return clamp(100-(t-c.bandMax)/c.fadeLate*100,0,100) end
        return 100
    end
    function api.SteepPhase(t)
        local c=api.Config.tea;t=t or 0
        return t<c.bandMin and "Early" or (t>c.bandMax and "Late" or "Ready")
    end
    -- GDD V4 10.3/10.4: daily participation reward. Returns total, base, bonus, eligible.
    function api.ParticipationReward(sales,served,events)
        local c=api.Config.reward
        if (served or 0)<1 or (events or 0)<c.minEvents then return 0,0,0,false end
        local total=math.min(c.cap,c.base+math.floor((sales or 0)*c.rate+.5))
        return total,c.base,total-c.base,true
    end
    function api.HeatScore(h)
        local c=api.Config
        if h>=c.grillBurnt then return 0 end
        if h<c.grillReady then return clamp(100*h/c.grillReady,0,100) end
        if h<=c.grillPerfectMax then return 100 end
        return 100-100/(c.grillBurnt-c.grillPerfectMax)*(h-c.grillPerfectMax)
    end
    -- A fish can leave the grill only when both faces are cooked and neither is burnt.
    -- Every face (two for a fish, three for a rolled carrot) must be cooked and none burnt.
    -- Pan (2026-11-08): a pan left still until it stuck fast (stick 100) is as unsellable as a burnt one.
    function api.GrillVerdict(heat,pan)
        local c=api.Config
        for i=1,math.max(2,#heat) do local h=heat[i] or 0;if h>=c.grillBurnt then return "BURNT_FOOD" end end
        if pan and (pan.stick or 0)>=100 then return "STUCK_FOOD" end
        for i=1,math.max(2,#heat) do local h=heat[i] or 0;if h<c.grillReady then return "UNDERCOOKED" end end
    end
    -- Face scores averaged, less up to half for sticking (stick 0..100 -> x1..x0.5).
    function api.GrillScore(heat,pan) local n,sum=math.max(2,#heat),0;for i=1,n do sum=sum+api.HeatScore(heat[i] or 0) end;return sum/n*(1-clamp((pan and pan.stick or 0)/200,0,.5)) end
    function api.NewPan() return {v=1,stick=0,grains=0,shakes=0,down=false} end
    -- Pan pointer (panel space 0..1): a press in the shaker corner lifts the salt shaker, any other press holds the pan.
    -- Each horizontal direction change of shakeMin or more is a shake (pan) or, over the fish, a pinch of salt (shaker).
    function api.Pan(g,x,y,edge,at)
        local c=api.Config.pan
        if edge=="Press" then
            g.down=true;g.salting=c.shaker~=nil and (x-c.shaker.x)^2+(y-c.shaker.y)^2<=c.shaker.r^2;g.dir=nil;g.ext=x
            if not g.salting then g.lastShake=at end
            return
        end
        if not g.down then return end
        if edge=="Release" then g.down=false;g.salting=false;g.dir=nil;return end
        if edge~="Drag" then return end
        local function reversal()
            if g.salting then
                local f=c.fish
                if ((x-f.x)/f.rx)^2+((y-f.y)/f.ry)^2<=1 then g.grains=g.grains+c.grainsPerShake;g.lastGrain=at;g.grainSerial=(g.grainSerial or 0)+1 end
            else g.shakes=g.shakes+1;g.lastShake=at end
        end
        local ext=g.ext or x
        if g.dir==nil then if math.abs(x-ext)>=c.shakeMin then g.dir=x>ext and 1 or -1;g.ext=x end
        elseif g.dir==1 then if x>ext then g.ext=x elseif ext-x>=c.shakeMin then reversal();g.dir=-1;g.ext=x end
        else if x<ext then g.ext=x elseif x-ext>=c.shakeMin then reversal();g.dir=1;g.ext=x end end
    end
    -- Server Tick while the fish heats: stickGrace s after the last shake the pan starts sticking.
    function api.PanTick(g,dt,now)
        local c=api.Config.pan
        if g.lastShake==nil then g.lastShake=now end
        if now-g.lastShake>c.stickGrace then g.stick=math.min(100,(g.stick or 0)+dt*c.stickRate) end
    end
    function api.SaltScore(grains)
        local c=api.Config.pan;local d=math.abs((grains or 0)-c.saltTarget)
        if d<=c.saltTol then return 100 end
        return clamp(100*(1-(d-c.saltTol)/c.saltZero),0,100)
    end
    local function falloff(v,near,far) return clamp((far-v)/(far-near),0,1) end
    local function distance(ax,ay,bx,by) return math.sqrt((ax-bx)^2+(ay-by)^2) end
    -- Fish prep (GDD V4 0.6): 1 head = drop the knife on the mark, 2 belly = one quick straight swipe,
    -- 3 bones = two tweezer taps. Each cut is judged once on release; a low score still moves on.
    -- v marks this format; saves without it come from the old line-tracing prep (see Restore).
    function api.NewCut() return {v=2,step=1,down=false,judged=0} end
    -- Lenient swipe: angle, straightness, length, position and speed each scale the score.
    -- A press released almost in place is the tap alternative: accuracy to the line's center mark.
    local function bellyScore(c,x,y,at)
        local g=api.Config.cut;local b=g.belly;local sx,sy=c.sx,c.sy
        local dx,dy=x-sx,y-sy;local length=math.sqrt(dx*dx+dy*dy);local mx=(b.x1+b.x2)/2
        if length<g.swipeMin then return 100*falloff(distance(x,y,mx,b.y),g.tapNear,g.tapFar) end
        local angle=dx==0 and 90 or math.deg(math.atan(math.abs(dy)/math.abs(dx)))
        local deviation=0
        for _,q in ipairs(c.path or {}) do deviation=math.max(deviation,math.abs((q.x-sx)*dy-(q.y-sy)*dx)/length) end
        local factor=falloff(angle,15,45)*falloff(deviation/length,.1,.4)*clamp((length/(b.x2-b.x1)-.2)/.4,0,1)
            *falloff(math.abs((sy+y)/2-b.y),.08,.25)*falloff(math.abs((sx+x)/2-mx),.12,.35)
        local seconds=(at or 0)-(c.at or at or 0)
        if seconds>g.swipeFast then factor=factor*(1-.5*clamp((seconds-g.swipeFast)/(g.swipeSlow-g.swipeFast),0,1)) end
        return 100*factor
    end
    function api.Cut(c,x,y,edge,at)
        if c.step>3 then return true end
        local g=api.Config.cut
        if edge=="Press" then
            -- Only presses on the board count, so the panel buttons never spend a cut.
            c.down=x>=0 and x<=1 and y>=0 and y<=1;c.sx,c.sy,c.at,c.path=x,y,at,{};return false
        end
        if not c.down then return false end
        if edge=="Drag" then
            if c.step==2 and #c.path<32 then c.path[#c.path+1]={x=x,y=y} end
            return false
        end
        if edge~="Release" then return false end
        local score
        if c.step==1 then score=100*falloff(distance(x,y,g.head.x,g.head.y),g.tapNear,g.tapFar);c.head=score
        elseif c.step==2 then score=bellyScore(c,x,y,at);c.belly=score
        else
            -- Each tap judges the nearest bone still in place, so a missed tap is spent, not retried.
            local best,near
            for i,bone in ipairs(g.bones) do
                local d=distance(x,y,bone.x,bone.y)
                if not c["bone"..i] and (not near or d<near) then best,near=i,d end
            end
            score=100*falloff(near,g.boneNear,g.boneFar);c["bone"..best]=score
            if c.bone1 and c.bone2 then c.bones=(c.bone1+c.bone2)/2 end
        end
        c.lastScore=score;c.judged=(c.judged or 0)+1;c.down=false;c.path=nil
        if c.step<3 or c.bones then c.step=c.step+1 end
        return c.step>3
    end
    function api.CutScore(c) return clamp(((c.head or 0)+(c.belly or 0)+(c.bones or 0))/3,0,100) end
    function api.Angle(x,y)
        if x==0 then return y>=0 and math.pi/2 or -math.pi/2 end
        local a=math.atan(y/x);if x<0 then a=a+(y>=0 and math.pi or -math.pi) end;return a
    end
    function api.AngleDelta(a,b) return (a-b+math.pi)%(2*math.pi)-math.pi end
    -- Clam soup (user request 2026-11-08, replaces the GDD 0.6 boil-ups): keep the fire in the simmer band and ladle each
    -- clam the moment it opens. v=3 marks this record; older soup records restart as a fresh pot (see Restore).
    function api.NewSoup() return {v=3,phase="Boil",t=0,cook=0,fire=api.Config.soup.fireStart,foam=0,over=0,band=0,clams={},taken=0} end
    -- Runs whether or not anyone is at the pot (server Tick). True once every clam is out or the pot finished alone.
    function api.SoupTick(sp,dt)
        local g=api.Config.soup
        if sp.phase=="Done" then return true end
        sp.t=sp.t+dt
        local fire=sp.fire or g.fireStart
        if fire>=g.bandMin then sp.cook=(sp.cook or 0)+dt end
        if fire>=g.bandMin and fire<=g.bandMax then sp.band=(sp.band or 0)+dt end
        if fire>g.bandMax then
            sp.foam=(sp.foam or 0)+dt*(fire-g.bandMax)/(1-g.bandMax)
            if sp.foam>=g.boilOver then sp.foam=0;sp.over=(sp.over or 0)+1;sp.overAt=sp.t end
        else sp.foam=math.max(0,(sp.foam or 0)-dt) end
        for i=1,g.clams do local cl=sp.clams[i] or {};sp.clams[i]=cl;if not cl.open and sp.cook>=g.open[i] then cl.open=sp.cook;cl.openAt=sp.t end end
        if (sp.taken or 0)>=g.clams or sp.cook>=g.open[g.clams]+g.finish then
            for i=1,g.clams do local cl=sp.clams[i];if not cl.score then cl.score=0;cl.late=true end end
            sp.phase="Done";return true
        end
        return false
    end
    -- Pot score: the clams' ladling timing, scaled by the fire's time in the band (fireWeight), less the boil-overs.
    function api.StirScore(sp)
        local g=api.Config.soup;local sum=0
        for i=1,g.clams do sum=sum+(((sp.clams or {})[i] or {}).score or 0) end
        local band=clamp((sp.band or 0)/math.max(.1,sp.cook or 0),0,1)
        return clamp(sum/g.clams*((1-g.fireWeight)+g.fireWeight*band)-(sp.over or 0)*g.overPenalty,0,100)
    end
    -- Pot pointer (panel space 0..1): a press or drag in the fire strip (y below fireY) sets the fire to x and keeps
    -- following the finger; a press on an open clam ladles it (score by how soon after it opened); a closed clam only
    -- says it is still shut. True when the last clam is out.
    function api.Stir(sp,x,y,edge,at)
        if sp.phase=="Done" then return true end
        local g=api.Config.soup
        if edge=="Release" then sp.sliding=false;return false end
        if sp.sliding and edge=="Drag" then sp.fire=clamp(x,0,1);return false end
        if y<=g.fireY then if edge=="Press" or edge=="Drag" then sp.fire=clamp(x,0,1);if edge=="Press" then sp.sliding=true end end;return false end
        if edge~="Press" then return false end
        for i,spot in ipairs(g.spots) do
            local cl=sp.clams[i]
            if cl and (x-spot.x)^2+(y-spot.y)^2<=g.spotR^2 then
                if cl.score then return false end
                if not cl.open then sp.result="아직 입을 다물고 있어요";return false end
                local late=sp.cook-cl.open
                cl.score=late<=g.window and 100 or clamp(100*(1-(late-g.window)/(g.toughAt-g.window)),0,100);cl.at=late
                sp.taken=(sp.taken or 0)+1;sp.lastScore=cl.score;sp.lastAt=late;sp.serial=(sp.serial or 0)+1
                sp.result=cl.score>=80 and string.format("통통! %.1f초 만에 건졌어요",late) or (cl.score>=40 and string.format("괜찮아요 · %.1f초",late) or string.format("질겨졌어요 · %.1f초",late))
                if sp.taken>=g.clams then sp.phase="Done";return true end
                return false
            end
        end
        return false
    end
    -- Wash (GDD V4 0.6): one long brush stroke; every dirt mark the stroke passes over is clean.
    -- Distances use screen proportions (height 420 / width 860) so the brush reach is round.
    local function washDistance(px,py,ax,ay,bx,by)
        local k=api.Config.wash.aspect;py,ay,by=py*k,ay*k,by*k
        local dx,dy=bx-ax,by-ay;local len2=dx*dx+dy*dy
        local t=len2>0 and clamp(((px-ax)*dx+(py-ay)*dy)/len2,0,1) or 0
        return distance(px,py,ax+t*dx,ay+t*dy)
    end
    local function covered(w) local n=0;for _,v in ipairs(w.dirt or {}) do if v>=1 then n=n+1 end end;return n end
    -- True when the stroke ends the wash: every mark covered, or a real stroke released. A tap or a
    -- tiny scrub is not a stroke; it clears and waits for a proper one, so the wash cannot be skipped.
    function api.Wash(w,x,y,edge)
        local g=api.Config.wash;local dirt=api.Config.dirt
        if edge=="Press" then
            w.dirt={0,0,0,0,0,0};w.washPath=0
            w.washPointer=x>=0 and x<=1 and y>=0 and y<=1 and {x=x,y=y} or nil
        end
        local p=w.washPointer;if not p then return false end
        for i,patch in ipairs(dirt) do if washDistance(patch.x,patch.y,p.x,p.y,x,y)<=g.radius then w.dirt[i]=1 end end
        w.washPath=(w.washPath or 0)+distance(p.x,p.y*g.aspect,x,y*g.aspect);w.washPointer={x=x,y=y}
        if covered(w)>=#dirt then w.washPointer=nil;return true end
        if edge=="Release" then
            w.washPointer=nil
            if w.washPath>=g.minPath then return true end
            w.dirt={0,0,0,0,0,0};w.washPath=0
        end
        return false
    end
    function api.WashScore(w) return covered(w)/#api.Config.dirt*100 end
    -- Clam dig (17 3.2): tap the bubble, sweep the sand until the swept distance exposes the clam,
    -- then tap the clam. Progress is never lost; an early tap on the hole only makes the clam dip
    -- (dip counts it for presentation). Returns true when the clam is picked up.
    function api.NewClam(f) f.step="Bubble";f.sand=0;f.swept=0;f.down=false;f.grab=nil;f.dip=nil;f.opening=nil;return f end
    local function onHole(g,x,y) return ((x-g.x)/g.rx)^2+((y-g.y)/g.ry)^2<=1 end
    function api.Clam(f,x,y,edge)
        local g=api.Config.clam;local a=g.area
        if f.step=="Pop" then
            -- Picked on the release of a press that began on the clam, so no stray Release follows.
            if edge=="Press" then f.grab=onHole(g,x,y) or nil
            elseif edge=="Release" and f.grab then f.grab=nil;return true end
            return false
        end
        if edge=="Press" then
            -- The bubble press may go straight on into the sweep without lifting the finger.
            if f.step=="Bubble" then if not onHole(g,x,y) then return false end;f.step="Sweep";f.opening=true end
            f.down=x>=a.x1 and x<=a.x2 and y>=a.y1 and y<=a.y2;f.lastX,f.lastY,f.stroke=x,y,0;return false
        end
        if not f.down then return false end
        if edge=="Release" then
            f.down=false
            if not f.opening and (f.stroke or 0)<g.tapMax and onHole(g,x,y) then f.dip=(f.dip or 0)+1 end
            f.opening=nil;return false
        end
        if x<a.x1 or x>a.x2 or y<a.y1 or y>a.y2 then f.down=false;f.opening=nil;return false end
        -- Keep the anchor inside the dead zone: slow drags still add up, a trembling finger does not.
        local d=distance(f.lastX,f.lastY*g.aspect,x,y*g.aspect)
        if d<g.deadZone then return false end
        f.lastX,f.lastY=x,y;f.stroke=(f.stroke or 0)+d;f.swept=(f.swept or 0)+d
        f.sand=clamp(f.swept/g.sweepPath,0,1)
        if f.sand>=1 then f.step="Pop";f.down=false;f.opening=nil end
        return false
    end
    -- Saves from the 4-sweep dig keep their exposure: revealed stays revealed, partial sand keeps its share.
    function api.NormalizeClam(f)
        if not f.step then
            local sand=clamp(type(f.sand)=="number" and f.sand==f.sand and f.sand or 0,0,1)
            f.sand=sand;f.swept=sand*api.Config.clam.sweepPath;f.step=sand>=1 and "Pop" or (sand>0 and "Sweep" or "Bubble")
        end
        f.sweeps,f.travel,f.direction,f.completedDirection,f.clamX,f.clamY=nil,nil,nil,nil,nil,nil
        f.down=false;f.grab=nil;f.opening=nil;f.lastX,f.lastY,f.stroke=nil,nil,nil
    end
    function api.DistributionScore(amounts)
        local error=0;for i=1,3 do error=error+math.abs((amounts[i] or 0)-1) end
        return clamp(100-error/3*100,0,100)
    end
    -- One ladle per bowl: full marks within 0.05 of the line, zero at 0.5 off.
    function api.PourScore(amount) return clamp(100-math.max(0,math.abs((amount or 0)-1)-.05)/.45*100,0,100) end
    function api.Quality(recipe,scores)
        local def=api.Config.recipes[recipe] or {}
        -- Board dishes: cut .3 + grill .7 (the salt score was removed on 2026-11-09).
        local v=def.station=="Prep" and ((scores.cut or 0)*.3+(scores.grill or 0)*.7)
            or recipe=="HerbTea" and ((scores.steep or 0)*.6+(scores.portion or 0)*.4)
            or recipe=="MushroomRice" and ((scores.fry or 0)*.4+(scores.lid or 0)*.4+(scores.portion or 0)*.2)
            or ((scores.wash or 0)*.2+(scores.stir or 0)*.5+(scores.portion or 0)*.3)
        -- Kept fractional (GDD 6.3); only UI text and satisfaction round.
        return clamp(v,0,100)
    end
    -- tipBonus: extra tip rate from reputation stars and camp mood, added to every tier that tips.
    -- gourmet: this guest tips only from satisfaction 90 (fox, 12 growth plan 2).
    function api.Reward(recipe,q,preferred,tipBonus,gourmet)
        local base=api.Config.recipes[recipe].price
        local bonus=preferred and 5 or 0;local satisfaction=clamp(math.floor(q+bonus+.5),0,100)
        for _,tier in ipairs(api.Config.rewardTiers) do
            if satisfaction>=tier.min then local rate=(tier.tipRate>0 and not (gourmet and satisfaction<90)) and tier.tipRate+(tipBonus or 0) or 0;local tip=math.floor(base*rate+.5);return base+tip,tier.affinity,satisfaction,base,tip,bonus end
        end
    end
    function api.Available(bin,recipe) local n=1000000;for k,v in pairs(api.Config.recipes[recipe].needs) do n=math.min(n,math.floor((bin[k] or 0)/v)) end;return n end
    return api
end
