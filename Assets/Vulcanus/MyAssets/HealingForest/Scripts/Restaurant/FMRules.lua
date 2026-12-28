-- Fixed-map camp (port of output/prototype/site/index.html, user request 2026-11-13): pure rules and data of the
-- one-screen game. No engine API here, so the same file runs in the isolated Lua tests (Tests/Gameplay/FMRulesTests.lua).
-- ServerScriptObject FM_Rules holds this script as a factory; FMServer calls Create() once and keeps one state per player.
-- The numbers are the prototype's (the "20-minute" balance). Mini-game marks (0..100) come from the client.
--
-- HealingForestV2 (2026-11-22, port of output/prototype/camp3d_game.html): the wide-land rules (day: gathering,
-- building; night: cooking and serving).
-- One set of rules since 2026-11-29 (user: "Single과 Multi의 규칙은 합쳐줘", prototype first, then here): every camp of
-- the game, "single" or "multi" (a room of two, no guide), plays the wide-land rules. Until its ending has been seen
-- (S.ext, set by handlers.Expand) nothing is built or decorated, except tables and the gathering buildings the
-- ending needs (see locked below). The fixed-map rules (mode "quick") stay only for their tests: no mode makes such a camp.
-- Tests: Tests/Gameplay/FMRulesV2Tests.lua. Static V2 data is C.v2. State fields only a V2 camp has:
--   placed   { { id, type, x, y, r?, stock?, regen? } }  buildings and decorations (stock, regen: a gathering building's spot;
--            r: quarter turns 0..3 the model stands at, 2026-11-29; tables carry it too: tables[i].r)
--   seq      the last id given in placed
--   repBest  the best rating ever reached (what is unlocked)
--   seed     what api.Land(S) draws the forest and the camp's props from (they are not kept in the state)
--   cut      { ["<land id>"] = true }  trees gone: every tree of a zone goes when its neighbour moves in (2026-12-07; before, cut with a saw)
--   nb       { [zone id] = { x, y, day } }  neighbours living here and where their house stands;  party = zone id welcomed tonight
--   gone     { [building type] = day a gathering building of it was taken down }
--   ped      { day, rb, b = { [key] = bought today }, keys = today's goods ("rice" first), food, veg, tool }
--   boost    { tip | wait | gap | shift | rep = day bought }  the peddler's "tonight only" goods;  basket = day bought
--   topq     { [dish] = best mark served }  (the stars);  ordered { [dish] = orders tonight }
--   openedAt S.now when the night began;  dry = true once "out of ingredients" was said tonight
--   cooking  { dish, n }  (a table here, a name in quick): n plates when done;  building { type, x, y, n } or { fix = true, n }
--   gathering { node, guide, spot (placed id of a gathering building), big (the basket's +1) }
--   settle.dry  coins the drying rack paid for the plates left over
---@class FMRules: MetaTables
---@type FMRules: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "FMRules" end
function this.Create(random, tables)
    local api = {}
    local rnd = random or math.random
    local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
    local function round(v) return math.floor(v + .5) end
    local C = {
        items = { "fish", "clam", "herb", "carrot", "mush", "rice", "wood", "stone" },
        -- the gramophone's records (2026-12-24, user: "배경음악을 바꿀 수 있는 가구 ... 여러 곡 만들어서 목록에"): id = FMClient A.bgmNames' key; the
        -- first gives the day and the night their own tunes back. S.tune = the one put on
        tunes = { { id = "", name = "기본 음악", note = "낮에는 모닥불 가는 길 · 밤에는 별 헤는 밤" }, { id = "waltz", name = "들꽃 왈츠", note = "빙글빙글 아코디언 왈츠" }, { id = "beach", name = "파도와 기타", note = "바닷바람 부는 보사노바" },
            { id = "rain", name = "비 오는 텐트", note = "빗소리와 느린 기타" }, { id = "picnic", name = "소풍 가는 날", note = "휘파람과 박수, 신나는 발걸음" }, { id = "day", name = "모닥불 가는 길", note = "낮의 음악을 하루 종일" },
            { id = "night", name = "별 헤는 밤", note = "밤의 음악을 하루 종일" }, { id = "mallow", name = "마시멜로 굽는 밤", note = "첫 이웃과 보낸 밤의 음악" }, { id = "menu", name = "숲의 아침", note = "첫 화면의 음악" } },
        -- attendance (2026-12-24, user: "출석 보상 시스템"): one present a real day, seven in turn, then from the first again; a day
        -- missed loses nothing. coins are times the camp's stage (S.star, 1 to 5). [제안] FMServer keeps who had which day
        attend = { { coins = 40 }, { wood = 3, stone = 3 }, { coins = 60 }, { fish = 3, clam = 3, herb = 4 }, { coins = 100 }, { rice = 2, mush = 2, carrot = 2 }, { coins = 200, wood = 4, stone = 4 } },
        -- ... and an ornament every time (2026-12-24, user: "인게임 보상과 함께 캠프 파이어를 꾸밀만한 것에 오너먼트로 꾸밀수있게 · 매일 출석해서 채우고싶은
        -- 마음 · 어드벤트캘린더", then "트리말고 캠핑장과 어울리는 오브젝트"): 24 camping charms on the three ropes of the garland at the
        -- entrance, eight a rope; ids 18 to 24 are the rare ones and come on the days of rare. gift: what comes on top when a
        -- rope is full (coins times the stage). After the 24th the next one begins a new garland. [제안]
        orn = { count = 24, common = 17, rare = { 4, 7, 11, 14, 18, 21, 24 },
            gift = { ["8"] = { coins = 150, wood = 3, stone = 3, pin = "리본 머리핀" }, ["16"] = { coins = 250, wood = 5, stone = 5 }, ["24"] = { coins = 400, wood = 8, stone = 8, pin = "별 머리핀" } } },
        itemName = { fish = "생선", clam = "조개", herb = "허브", carrot = "당근", mush = "버섯", rice = "쌀", wood = "나무", stone = "돌" },
        -- steps: one-player panel steps; co: the steps used instead when a partner plays (client only reads these)
        recipeOrder = { "fish", "soup", "carrot", "skewer", "rice" },
        recipes = {
            fish = { name = "허브 생선구이", needs = { fish = 1, herb = 1 }, price = 40, star = 1, icon = "pan", steps = { "cutFish", "shakePan" }, co = { "coCutFish", "coGrillFish" } },
            soup = { name = "조개 수프", needs = { clam = 1 }, price = 28, star = 1, icon = "soup", steps = { "boilSoup" }, co = { "coTossClam" } },
            carrot = { name = "허브 당근구이", needs = { carrot = 1, herb = 1 }, price = 36, star = 2, icon = "carrot", steps = { "cutCarrot", "rollCarrot" }, co = { "coTossCarrot", "coGrillCarrot" } },
            skewer = { name = "버섯꼬치", needs = { mush = 2, herb = 1 }, price = 50, star = 3, icon = "mush", steps = { "skewer", "grillSkewers" }, co = { "coTossMush", "coGrillSkewer" } },
            rice = { name = "버섯 솥밥", needs = { fish = 1, clam = 1, mush = 1, rice = 1 }, price = 95, star = 4, icon = "rice", steps = { "layer", "pot" }, co = { "coFry", "coLid" } } },
        stars = { { star = 2, rep = 15, dish = "fish", serve = 2, shift = 60 }, { star = 3, rep = 40, dish = "carrot", serve = 2, shift = 80 },
            { star = 4, rep = 70, dish = "skewer", serve = 2, shift = 100 }, { star = 5, rep = 100, dish = "rice", serve = 2, shift = 120 } },
        plots = { workshop = { x = .198, y = .2 }, mushlog = { x = .183, y = .5 }, garden = { x = .196, y = .83 }, campfire = { x = .497, y = .855 }, tent = { x = .773, y = .86 } },
        blueprintOrder = { "garden", "campfire", "tent", "mushlog" },
        blueprints = { garden = { name = "텃밭", star = 1, wood = 2, stone = 2, cost = 30, effect = "당근 채집이 열려요" },
            campfire = { name = "모닥불 광장", star = 1, wood = 2, stone = 2, cost = 20, effect = "팁 +10%" },
            tent = { name = "해변 텐트", star = 2, wood = 2, stone = 2, cost = 50, effect = "손님이 더 자주 와요" },
            mushlog = { name = "버섯 원목", star = 3, wood = 2, stone = 2, cost = 40, effect = "버섯 채집이 열려요" } },
        fix = { wood = 3, stone = 2 }, buildBack = 10, buildBackScore = 85,
        -- Tables (prototype 2026-11-13): the camp starts with one. More are bought at the workshop and put on a cell of the
        -- hall grid; the rating caps how many it may have (rating + 1, at most tableMax). tableCost[n + 1] is the price of
        -- the next one when n are owned. tableStart are the cells offered first.
        tableStart = { { x = .485, y = .64 }, { x = .615, y = .64 }, { x = .355, y = .64 }, { x = .745, y = .64 }, { x = .42, y = .74 } },
        tableCost = { 0, 30, 60, 100, 150 }, tableMax = 5,
        grid = { x0 = .29, y0 = .54, dx = .065, dy = .1, cols = 8, rows = 3 },
        home = { x = .44, y = .31 }, counter = { x = .58, y = .435 }, peddler = { x = .735, y = .3 },
        nodeOrder = { "fish", "clam", "herb", "wood", "stone", "carrot", "mush" },
        nodeMax = { fish = 3, clam = 2, herb = 3, wood = 3, stone = 2, carrot = 2, mush = 2 },
        nodeNeed = { carrot = "garden", mush = "mushlog" },
        -- a gathering spot gets one use back every regen seconds (and all of them the next morning)
        regen = 40,
        -- what one finished gathering panel gives: per = "hit" counts the catches (1..3), otherwise n and +-1 by the mark
        gather = { fish = { per = "hit" }, clam = { per = "hit" }, herb = { n = 2 }, wood = { n = 2 }, stone = { n = 2 }, carrot = { n = 2 }, mush = { n = 2 } },
        gatherGood = 85, gatherPoor = 40,
        -- tools that must be bought before their spot can be used; every use wears one notch, a worn-out tool is gone
        toolOrder = { "spear", "axe", "pick" },
        tools = { spear = { name = "작살", p = "이", node = "fish", cost = 20 }, axe = { name = "도끼", p = "가", node = "wood", cost = 25 }, pick = { name = "곡괭이", p = "가", node = "stone", cost = 25 } },
        toolOf = { fish = "spear", wood = "axe", stone = "pick" }, toolUses = 3, toolUsesUp = 5, upCost = 40, rice = 8,
        -- anti-exploit rules (2026-11-14, tried on the prototype first): the peddler sells riceMax sacks a visit; a spot can
        -- be used dayExtra times more than its full stock in one day; a guest who gives up waiting costs leaveRep rating,
        -- and a dish served with less than lateAt of the patience left costs lateRep
        riceMax = 6, dayExtra = 2, leaveRep = 10, lateRep = 2, lateAt = .2,
        shift = 60, wait = 45, closingWait = 22, spawnGap = 6.5, spawnGapTent = 4, eat = 2.2, guestSpeed = .5, comeTimeout = 20,
        guestTypes = { "penguin", "otter", "rabbit" },
        -- spots on the map (picture coordinates 0..1): game = gathering panel, sheet = menu
        spots = { { id = "fish", x = .86, y = .42, icon = "fish", label = "작살", game = "spear", node = "fish" },
            { id = "clam", x = .875, y = .64, icon = "clam", label = "조개", game = "clam", node = "clam" },
            { id = "herb", x = .3, y = .34, icon = "herb", label = "허브", game = "herb", node = "herb" },
            { id = "wood", x = .06, y = .3, icon = "wood", label = "나무", game = "chop", node = "wood" },
            { id = "stone", x = .845, y = .76, icon = "stone", label = "돌", game = "pry", node = "stone" },
            { id = "cook", x = .58, y = .25, icon = "board", label = "조리대", sheet = "cook" },
            { id = "workshop", x = .198, y = .2, icon = "hammer", label = "목공소", sheet = "workshop" },
            { id = "garden", x = .196, y = .83, icon = "carrot", label = "텃밭", game = "carrot", node = "carrot", need = "garden" },
            { id = "mushlog", x = .183, y = .5, icon = "mush", label = "버섯", game = "mushroom", node = "mush", need = "mushlog" } } }
    api.Config = C
    local ASPECT = 720 / 1280

    -- ===== HealingForestV2 (port of output/prototype/camp3d_game.html, the mode where Q() is false; 2026-11-22) =====
    -- Camps of mode "single" and "multi" play by these rules; "quick" and "duo" keep the fixed-map rules above and below.
    -- The land is wide (x -1..1, y 0..1.75 in the units of the camp picture): the old camp is open ground and forest
    -- stands around it. Day: gathering, clearing and building. Night (S.open): cooking and serving only. A building
    -- stands in one of three zones and only on free ground; what can be built opens by the best rating ever reached.
    -- All of C.v2 is static and goes to the client once with the rest of Config.
    local V = {
        -- a building game is passed when every step has a mark of pass or more; the client ends a step after passTime seconds
        pass = 60, passTime = 30,
        -- the whole grass land, out to the edge trees (2026-11-29 user: "잔디 땅 영역까지 전부 건물을 세울 수 있도록"): left
        -- to x0, top to y0 and bottom to y1; the top past campX (above the kitchen and the road in) stays at campY0
        -- x1 .87 -> .88 (2026-11-29): on the 0.025 grid the beach then takes two rows of buildings (x .7 and .875, like the
        -- clam spot at .875), 12 instead of 7
        -- 2026-12-07 (user: "북쪽 땅 굽기"): the land goes on north of the camp, as the prototype's (LAND): top y0 -.09 -> -.71;
        -- the right edge is xCape above capeY (the cape, north of the head of the cove), xNorth from there down to northY
        -- (beside the cove's sand), x1 below. The strip above the kitchen (campX, campY0) is land like the rest now.
        bounds = { x0 = -1.07, x1 = .88, y0 = -.71, y1 = 1.84, capeY = -.44, xCape = 1.3, northY = .15, xNorth = .76 },
        -- (2026-11-29: the plots kept free for the garden and the mushroom log before the ending, V.keep, are gone at the
        -- user's word "건설 시 조건은 없애줘"; with the rocks of the start gone (landGone) the forest's open ground
        -- holds a garden and a log wherever the first one stands, FMRulesV2Tests)
        -- beach: x >= beachX; hall: strictly inside the hall box; everything else is forest
        -- The hall reaches down past the tables to the bottom of the camp (y1 .88 -> 1.72, 2026-11-29 whole-game run): five
        -- tables and the campfire filled the old box, so the oven, stage, benches, sign and big fire had nowhere to stand.
        -- Below south.y0 (where the guests' road takes the middle) it also reaches left to south.x0; the forest beside the
        -- tables (x .0-.22), where the garden and the mushroom log go before the ending, stays forest.
        zones = { names = { forest = "숲", hall = "홀", beach = "해변" }, beachX = .68,
            -- (every edge lies between points of the 0.025 x 0.044 place grid, so a snapped place is never on one)
            hall = { x0 = .22, x1 = .68, y0 = .42, y1 = 1.72, south = { x0 = -.01, y0 = .88 } } },
        -- places snap to 32 pixels of the 1280 x 720 picture
        snap = { dx = 32 / 1280, dy = 32 / 720 },
        -- half width and half depth of the ground a thing takes
        foot = { dec = { .032, .04 }, table = { .06, .05 }, bld = { .085, .1 } },
        -- ground nothing but a decoration may stand on: centre and half size, added to the thing's own foot (road: x within
        -- w of its middle and y below y0; spot: around every gathering spot of spots)
        block = { counter = { x = .58, y = .33, w = .06, h = .1 }, workshop = { x = .198, y = .2, w = .1, h = .1 }, road = { x = .5, w = .04, y0 = .9 },
            peddler = { x = .735, y = .3, w = .08, h = .08 }, spot = { w = .03, h = .035 },
            -- the camp's own campfire in the middle of the hall (2026-12-13 user: "가운데 캠프파이어 불 넣어줘"): nothing is built on it
            fire = { x = .5, y = .465, w = .05, h = .06, s = .8 },   -- (2026-12-24 user: small beside the cat; s .6 before)
            -- the garland of the attendance charms (C.orn; HF3D_garland drawn at s). 2026-12-25 (user: "가랜드위치를 손님이
            -- 들어오는 입구쪽으로 배치 변경해줘"; it stood at the fire's left): where the guests' road comes into the hall, at its left,
            -- its face to those who come. at: the places in turn; the first with no table or building on it is taken (S.garAt)
            garland = { w = .066, h = .025, s = .78, at = { { .375, .95 }, { .625, .95 }, { .374, .412 } } } },
        -- how much of a building's foot counts against a tree or a prop of the land (2026-11-24 user: "되는 것 같은데 불가능한
        -- 느낌"; the prototype's .8 across and full depth + .03 left the beach with four free places)
        landFoot = { .6, .7, .02 },
        tableDef = { name = "테이블", zone = "hall" },
        tableCost = { 0, 30, 100, 260, 500, 900 }, tableMax = 5,
        -- gathering buildings (node = what the spot gives, game = its panel) and facilities (effect = what it does while it stands)
        bldOrder = { "herbbed", "garden", "clambed", "pier", "mushlog", "woodshed", "quarry", "campfire", "bench", "sign", "oven", "stage", "bigfire",
            "tent", "deck", "dock", "lighthouse", "smithy", "well", "dryrack" },
        bld = {
            herbbed = { name = "허브 화단", zone = "forest", node = "herb", game = "herb", rep = 0, wood = 2, stone = 1, cost = 40, max = 3 },
            garden = { name = "텃밭", zone = "forest", node = "carrot", game = "carrot", rep = 20, wood = 2, stone = 2, cost = 35, max = 2 },
            -- The beach is a narrow strip: buildings put down its middle make one row of 6 below the peddler (2026-11-29
            -- whole-game run: its maxima added up to 13, so the last ones could never stand): clambed 3 -> 1, pier 3 -> 1,
            -- tent 2 -> 1, the quarry moved to the forest. Fish and clams were left over by the hundred in that run, so fewer
            -- of their buildings do not starve the menu.
            clambed = { name = "조개밭", zone = "beach", node = "clam", game = "clam", rep = 200, wood = 1, stone = 3, cost = 180, max = 1 },
            pier = { name = "어장", zone = "beach", node = "fish", game = "spear", rep = 450, wood = 4, stone = 1, cost = 320, max = 1 },
            mushlog = { name = "버섯 원목", zone = "forest", node = "mush", game = "mushroom", rep = 100, wood = 3, stone = 1, cost = 70, max = 2 },
            woodshed = { name = "장작 헛간", zone = "forest", node = "wood", game = "chop", rep = 1000, wood = 3, stone = 2, cost = 480, max = 2 },
            quarry = { name = "돌무더기 터", zone = "forest", node = "stone", game = "pry", rep = 1100, wood = 2, stone = 3, cost = 480, max = 2 },
            campfire = { name = "모닥불 광장", zone = "hall", rep = 0, wood = 2, stone = 2, cost = 80, max = 1, effect = "팁 +10%p" },
            bench = { name = "대기 의자", zone = "hall", rep = 250, wood = 3, stone = 0, cost = 180, max = 2, effect = "손님 대기 시간 +8초" },
            sign = { name = "메뉴 간판", zone = "hall", rep = 600, wood = 2, stone = 1, cost = 380, max = 1, effect = "가장 높은 등급 요리 주문이 늘어요" },
            oven = { name = "야외 화덕", zone = "hall", rep = 1500, wood = 2, stone = 4, cost = 1000, max = 1, effect = "한 번 조리에 2접시 (재료도 2인분)" },
            stage = { name = "작은 무대", zone = "hall", rep = 3600, wood = 5, stone = 2, cost = 2600, max = 1, effect = "서빙할 때마다 평점 +1" },
            -- (effect: "· 엔딩 장소" taken off 2026-11-29: it can only be built after the ending)
            bigfire = { name = "캠프파이어 큰 광장", zone = "hall", rep = 5600, wood = 6, stone = 6, cost = 3800, max = 1, effect = "영업 시간 +15초" },
            tent = { name = "해변 요트", zone = "beach", rep = 120, wood = 2, stone = 2, cost = 140, max = 1, effect = "손님이 더 자주 와요" },
            deck = { name = "전망 데크", zone = "beach", rep = 1900, wood = 5, stone = 1, cost = 1400, max = 1, effect = "테이블 한도 +1" },
            dock = { name = "쿠키 왜건", zone = "forest", rep = 2400, wood = 4, stone = 3, cost = 1600, max = 1, effect = "행상이 매일 와요" },
            lighthouse = { name = "등대", zone = "beach", rep = 8300, wood = 3, stone = 6, cost = 5500, max = 1, effect = "늦은 서빙과 그냥 돌아간 손님의 평점 감점이 없어요" },
            smithy = { name = "대장간", zone = "forest", rep = 350, wood = 2, stone = 4, cost = 260, max = 1, effect = "새로 사는 도구 내구도 3 → 5회" },
            well = { name = "우물", zone = "forest", rep = 800, wood = 1, stone = 4, cost = 500, max = 1, effect = "허브·당근·버섯 지점마다 하루 채집 +1번" },
            dryrack = { name = "건조대", zone = "forest", rep = 1300, wood = 3, stone = 1, cost = 600, max = 1, effect = "마감 때 남은 접시를 하나당 5 G에 넘겨요" } },
        -- decorations: bought and put down at once (no building game). mood counts toward the tip (three of a kind at
        -- most); ground = a tile painted by dragging; ped = sold by the peddler only. kind: the tab of the decorating window
        -- (light, floor, prop; 2026-11-29). 2026-11-29 models_v4: 풀숲 (grass) is a prop now (a pile of green leaves, no longer a
        -- ground tile); 빛나는 버섯 -> 석유난로, 별 등 -> 황동 랜턴, 화분 -> 음료 상자 (ids kept, so the rest of the game is unchanged);
        -- the round street light is new. Costs of grass and the street light: [제안]
        -- 2026-11-29 (user): 통나무 벤치 (logbench) is gone from the game.
        decOrder = { "path", "stonepath", "grass", "flowers", "sand", "lantern", "pot", "fence", "flags", "gramophone", "woodpile", "glowmush", "hammock", "starlamp", "streetlight",
            "swing", "lights", "fountain", "chime", "stonelamp", "mobile", "rug", "rainbow", "camp_cherry", "camp_bush", "camp_rocks" },
        dec = {
            path = { name = "흙길", cost = 4, rep = 0, mood = 0, ground = true, kind = "floor" }, stonepath = { name = "돌길", cost = 8, rep = 0, mood = 0, ground = true, kind = "floor" },
            grass = { name = "낙엽 더미", cost = 15, rep = 0, mood = 1, kind = "prop" }, flowers = { name = "꽃밭", cost = 8, rep = 0, mood = 1, ground = true, kind = "floor" },
            sand = { name = "모래길", cost = 4, rep = 0, mood = 0, ground = true, kind = "floor" }, lantern = { name = "등불", cost = 30, rep = 0, mood = 1, kind = "light" },
            pot = { name = "음료 상자", cost = 20, rep = 0, mood = 1, kind = "prop" }, fence = { name = "울타리", cost = 20, rep = 0, mood = 1, kind = "prop" },
            flags = { name = "깃발 줄", cost = 45, rep = 60, mood = 2, kind = "prop" },
            gramophone = { name = "축음기", cost = 150, rep = 0, mood = 2, kind = "prop" },   -- (tapped: the list of tunes, C.tunes)
            woodpile = { name = "장작더미", cost = 45, rep = 120, mood = 1, kind = "prop" }, glowmush = { name = "석유난로", cost = 75, rep = 200, mood = 2, kind = "prop" },
            hammock = { name = "해먹", cost = 120, rep = 400, mood = 2, kind = "prop" }, starlamp = { name = "황동 랜턴", cost = 160, rep = 700, mood = 3, kind = "light" },
            streetlight = { name = "둥근 가로등", cost = 260, rep = 1000, mood = 3, kind = "light" },
            swing = { name = "나무 그네", cost = 420, rep = 2600, mood = 3, kind = "prop" }, lights = { name = "줄전구", cost = 750, rep = 4400, mood = 3, kind = "light" },
            fountain = { name = "작은 분수", cost = 1300, rep = 6500, mood = 3, kind = "prop" },
            chime = { name = "풍경", cost = 90, rep = 150, mood = 2, ped = true, kind = "prop" }, stonelamp = { name = "석등", cost = 170, rep = 400, mood = 3, ped = true, kind = "light" },
            mobile = { name = "조개 모빌", cost = 180, rep = 600, mood = 2, ped = true, kind = "prop" }, rug = { name = "이국 양탄자", cost = 360, rep = 2000, mood = 3, ped = true, kind = "prop" },
            rainbow = { name = "무지개 깃발", cost = 750, rep = 5200, mood = 3, ped = true, kind = "prop" },
            -- sold in the gem shop (In-Game Products, 2026-12-02): bought once, then free to put down, open before the
            -- ending, mood 0 (looks only). The server sets c.gem on Place when the camp's owner has bought it.
            camp_cherry = { name = "벚나무", cost = 0, rep = 0, mood = 0, gem = true, kind = "gem" }, camp_bush = { name = "꽃덤불", cost = 0, rep = 0, mood = 0, gem = true, kind = "gem" },
            camp_rocks = { name = "바위 장식", cost = 0, rep = 0, mood = 0, gem = true, kind = "gem" } },
        -- mood: moodSame of one kind count; every moodStep of mood adds moodTip to the tip, up to moodMax. paintGap: a
        -- ground tile is not put down within this many pixels (of 1280 x 720) of another tile of its kind
        moodSame = 3, moodStep = 10, moodTip = .04, moodMax = .2, paintGap = 28,
        -- Neighbours (2026-12-07, user: "조건에 따라 구역을 넓히게", "평점과 G로", "환영잔치를 연 후에 이웃이 정착하면
        -- 영역은 자동적으로 생겨야해. 그리고 나무베기는 없애줘", "이웃이 추가되면 자동적으로 집과 영역을"): the forest
        -- round the camp is no longer cut tree by tree with a saw (the saw, BuySaw and Clear are gone). It lies in zones,
        -- each kept for one neighbour. By day a welcome party is set for one of them (Party: best rating rep, cost G, and
        -- one of need already open); when that night is settled and the next day begins the neighbour moves in: every
        -- tree of the zone goes and a house stands at the first of the zone's house places nothing built stands on.
        -- r = { x0, y0, x1, y1 } of the land (reaching past V.bounds so the trees round the land go with their zone);
        -- look = where the view goes to show the zone.
        -- 2026-12-07 (user: "북쪽 땅 굽기"): the ground and the far forest were baked again with land north of the camp
        -- (bake_scene.ps1 NORTHZ, CAPEZ, CAPEX), so the prototype's three northern zones are here too: 북쪽 숲 (the trees
        -- along the camp's top edge are its trees now), 북서 샘터 숲 and 북쪽 뒷숲과 곶. Numbers as the prototype's ZONES.
        -- 2026-12-09 (user: "각 이웃들을 순서대로가 아닌 별개로 구역을 구매", "각 영역별로 정착할 수 있는 이웃은 정해져
        -- 있도록", "재미스미스 게임에도 똑같이"): a zone is bought, not welcomed. Party (the command kept its name) takes the
        -- money by day and the zone's own neighbour moves in at once; there is no night to wait for, no "one a day" and
        -- no zone that has to be open first (need is gone). What a zone asks is its best rating and its money only.
        -- 2026-12-11 (user: "재미스미스 게임에 연결해줘"): each zone's neighbour is one of the prototype's animals, matched by job
        -- (who: role and animal; nbm: the 3D model HF3D_nb_<nbm>, drawn in front of its house by FMClient). The cat had no zone (it has one since 2026-12-12, nwest).
        -- 2026-12-12 (user: "주민들이 잘 보일 수 있도록 집을 다시 배치해줘"): every house stands at the edge of its zone that
        -- faces the camp, inside the camera's reach, so its neighbour (FMClient: in front, on the camp's side) is seen from
        -- the camp; before, the houses stood deep in their zones behind other zones' trees (south past the camera's limit).
        -- Same day (user: "너구리가 조리대랑 너무 가까워. 그리고 곰도 배치해줘"): the raccoon's house goes back into the
        -- north forest and east of the kitchen (its zone is cleared and nothing but the camp lies before it, so it is seen),
        -- the raccoon standing about .28 above the counter instead of .1; the bear's house comes to the very camp edge of
        -- the west forest and up toward the kitchen, so the bear stands beside the camp in the camp-wide view.
        -- Same day (user: "원래 구현한건 이웃이 8마리인데, 재미스미스엔 7마리야. 1마리 추가해줘"): the prototype's eighth
        -- neighbour, the cook cat, gets a zone too: the north part of the deep west forest (y < 0, beside the spring
        -- forest) is its own zone 북서 깊은 숲; the fox keeps the rest of the deep forest. A camp that had the fox settled
        -- before keeps that ground cleared (a zone with no tree is open, nbOpen), and can still buy the cat for its house.
        -- 2026-12-13 (user: "남쪽 - 수달, 남서 - 토끼, 서쪽 - 고양이, 북쪽 - 다람쥐, 북서 - 너구리, 북쪽 뒷숲 - 부엉이, 서쪽 깊은 - 곰,
        -- 북서 - 여우 순으로 이웃을 배치하고, 평점과 골드가 비싸지게 해줘"): the animals change zones (each keeps its own job
        -- name, model, house and round), and the zones cost more in that order: 20 / 150 G for the south up to 110 / 800 G
        -- for the deep north-west (the same eight steps as before, on other zones). nbOrder runs from the cheapest.
        -- Same day (user: "게임 시작 후 대략 20분 정도의 플레이 시간으로 수달만 ... 다른 이웃들을 전부 들여올려면 8시간"): the
        -- otter asks what about 20 minutes of play bring (best rating 180, 200 G), and the seven others, shut until the otter
        -- lives here (api.NbWhy), ask more and more so that the last moves in after about 8 hours.
        -- Same day, the whole balance (user: "이웃 뿐만이 아니라 평점 / 요리할때 얻는 금액, 채집, 행상 모두 맞춰서 밸런스 다시
        -- 만들어줘"): everything the rating opens is spread along the same eight hours instead of being over at rating 120:
        -- stars at 50 / 150 / 1000 / 2900 (sales 80 / 150 / 320 / 550), buildings at 0..4800 for 20..2800 G, decorations at
        -- 0..3000, the peddler's goods at 0..1500 for 10..90 G, tables 30..700 G; a garden and a mushroom log can stand
        -- twice, not three times (carrots and mushrooms were left over by the hundred). Neighbours: 180 / 150 G up to
        -- 6000 / 10500 G. Then (user: "요리로 주는 돈을 줄이고, 전체 밸런스를 조금 낮춰줘") the dishes pay less (soup 24,
        -- fish 34, carrot 44, skewer 65, rice pot 120: a night grows from about 130 G to about 650 G) and everything paid
        -- in coins came down by about three tenths with them; the rating's gates stayed. The same numbers are in Gameplay/Tables/*.csv, which the server reads over these.
        -- Measured with output/tools/luarun/FMSimLong.lua (a locked Single camp played to the last neighbour, 5 seeds; its
        -- player now gathers only what the camp is short of): the otter at 22 min, then 61-66, 105-115, 153-169,
        -- 203-215, 271-289, 356-375 and 460-477 min; ★4 at about 110 min, ★5 at about 280 min.
        -- Then the special plate (V.specialRep, twice the ingredients for +10 rating; user: "평점을 높이기 위해 재료를
        -- 사용하게 하고 싶은데"): the later gates went up (raccoon 2300, owl 3400, bear 5000, fox 7500) and the later prices
        -- down (1900, 2800, 4000, 4700, 6000 G), so that the player who doubles what he can is the one who ends at 8 hours
        -- (480-501 min, ★5 at about 150 min) and the one who never does takes about 9 (547-555 min).
        -- 2026-12-14 (user: "별점을 없애줘", "앞으로 밸런스는 이웃을 구매를 기점으로 한다", then "밸런스 다시 맞추기"): with the
        -- star rank gone a dish opens with a neighbour (carrot with the otter, skewer with the second, rice pot with the
        -- third), so the camp earns less between them and the second neighbour came at about 110 min instead of 63, the
        -- last at 502-518. The prices of the seven after the otter came down (300, 500, 1200, 1700, 2800, 3800 G; the
        -- last stays 6000) and the last gate went up (8600), which brings the old pace back. FMSimLong, 5 seeds: the otter
        -- at 22-27 min, then 48-63, 105-117, 143-157, 198-202, 252-283, 358-366 and 462-473 min; never doubling: about
        -- 10 hours (measured at gate 8200: 569-577 min).
        -- 2026-12-15 (user: "... 등대지기->여우->곰 순서"): the fox (nwest) now comes before the bear (deep), and the two swapped
        -- their gate and price with it, so that the order still runs from the cheapest. Same day (user: "순서는 기존 5번 <-> 4번 교체"): the raccoon (spring) now comes before the squirrel (north), gates swapped the same way
        -- 2026-12-15 (user: an ordinary plate up to quality 70, a special one up to 100, the rating and the money by the
        -- quality; V.cookMax, V.specialMax): the flat +10 went, the steps were drawn again for the two ceilings (repAt 90 80
        -- 70 50 30 -> 25 21 12 5 -3 -8, tipAt 90 80 70 -> 40% 30% 15%) and the neighbours stayed. FMSimLong, 5 seeds: the
        -- otter at 22 min, the last at 467-500 min; never doubling 499-516 min (at 70 and 70 a plain plate is +12, 15%).
        -- 2026-12-24 (user: "싱글 플레이를 처음부터 엔딩까지 플레이하고, 게임 내 밸런스 맞춰줘"): measured with FMSimPlay (the
        -- tables included, players of different skill). A special plate was a loss of time, a player of 65 marks needed about
        -- 39 hours, the late buildings gave nothing and nothing new came for the last three hours. So: the rating's steps
        -- are kinder below 70 and a special plate brings more (repBy, tipBy), a guest who leaves costs 5, the stage,
        -- the big fire, the lighthouse and the mood do more, the late buildings open along the last hours, and the gates and
        -- prices of the neighbours were fitted to the same 20 minutes / 8 hours again.
        -- Same day (user: "이웃 땅이 너무 비싸고 건설 / 꾸미기 비용은 너무 싸"): priced by nights of income. A neighbour went from 1.3 .. 13
        -- nights to about 1 .. 4.6, the late buildings from 1 .. 3 to 2 .. 6.6, a decoration from .03 .. .35 to .05 .. 1.8; the early
        -- dishes pay a little more and the rice pot less. What holds a neighbour back is the rating, the coins go to the camp.
        nbOrder = { "south", "swest", "west", "spring", "north", "cape", "nwest", "deep" },
        nb = {
            north = { name = "북쪽 숲", who = "길잡이 다람쥐", nbm = "squirrel", r = { -.04, -.46, 1.4, .15 }, rep = 3300, cost = 1200, look = { .35, -.1 },
                house = { { .62, -.2 }, { .36, -.2 }, { .15, -.2 } } },
            south = { name = "남쪽 들머리", who = "샘지기 수달", nbm = "otter", r = { -.04, 1.04, 1.3, 2.2 }, rep = 230, cost = 120, look = { .4, 1.45 },
                house = { { .12, 1.16 }, { .8, 1.14 }, { .12, 1.4 } } },
            west = { name = "서쪽 앞숲", who = "요리사 고양이", nbm = "cat", r = { -.5, 0, -.04, 1.04 }, rep = 1350, cost = 450, look = { -.27, .5 },
                house = { { -.12, .46 }, { -.12, .7 }, { -.12, .24 } } },
            spring = { name = "북서 샘터 숲", who = "숲지기 너구리", nbm = "raccoon", r = { -.5, -1.2, -.04, 0 }, rep = 2200, cost = 750, look = { -.27, -.3 },
                house = { { -.16, -.17 }, { -.38, -.17 }, { -.16, -.4 } } },
            cape = { name = "북쪽 뒷숲과 곶", who = "등대지기 부엉이", nbm = "owl", r = { -.04, -1.2, 1.6, -.46 }, rep = 5000, cost = 1800, look = { .6, -.5 },
                house = { { .44, -.59 }, { .7, -.59 }, { .2, -.59 } } },
            swest = { name = "남서 숲", who = "농부 토끼", nbm = "rabbit", r = { -.5, 1.04, -.04, 2.2 }, rep = 650, cost = 220, look = { -.27, 1.45 },
                house = { { -.2, 1.16 }, { -.38, 1.16 }, { -.2, 1.4 } } },
            nwest = { name = "북서 깊은 숲", who = "약초꾼 여우", nbm = "fox", r = { -1.4, -1.2, -.5, 0 }, rep = 7100, cost = 2500, look = { -.75, -.3 },
                house = { { -.62, -.2 }, { -.62, -.44 }, { -.86, -.2 } } },
            deep = { name = "서쪽 깊은 숲", who = "나무꾼 곰", nbm = "bear", r = { -1.4, 0, -.5, 2.2 }, rep = 10500, cost = 3500, look = { -.75, .9 },
                house = { { -.62, .56 }, { -.62, .3 }, { -.62, .82 } } } },
        -- a neighbour's house: the provided prop "Store" (AssetBox, Prop_Architecture; 11.3 wide, 7.35 high, 11 deep as
        -- made) at s of its size, and the ground it takes (half width and half depth, like a building's)
        -- 2026-12-12 (user: "네, 넓혀줘"): every neighbour has its own house now (FMClient HF3D_house_<nbm>, 5.6 x 5.6 with its
        -- grass base, about .175 x .24 of the land), so the ground a house takes grew from .08 x .1 (the Store) to .09 x .11
        nbHouse = { model = "Store", s = .42, foot = { .09, .11 } },
        -- what one unused pass of the old clearing saw is worth: a camp saved with a saw in hand gets it back in coins
        sawBack = 3,
        -- steps of the building game. solo: saw when the building takes wood (n = min(max, base + per * wood)) and chisel
        -- when it takes stone (same with stone); the workshop's repair uses fix. co: both steps, with their own lengths
        buildSteps = { solo = { "saw", "chisel" }, co = { "coSaw", "coPost" },
            sawN = { base = 4, per = 2, max = 12, fix = 6 }, chiselN = { base = 2, per = 1, max = 6, fix = 3 } },
        fix = { wood = 3, stone = 2 },
        -- the first-run guide of a single camp (a shared village has none). 2026-11-29 (user: "조개 채집 후 영업, 번 돈으로
        -- 도구를 구매하고 목공소를 통해 테이블을 설치하는 가이드로 다시 복구해줘"): clams, then one night with one guest
        -- (guideGuests), then the next day the axe and the pick are bought with what it paid (guidePay = both tools), wood
        -- and stone gathered, the workshop mended and a second table put down from it (free while the guide runs).
        -- The guide hands out no tools any more (it gave the axe, the pick and the spear before).
        -- 2026-12-13 (user: "도끼, 작살, 곡괭이가 필요하면 목공소에서 살 수 있게 하고, 도구가 없을 때 채집 시에는 반응이 없게"):
        -- the tools are bought at the workshop (ruined or mended) only, so the tool steps let the workshop through too.
        tutSteps = 10, guideGuests = 1,
        tutAllow = { { "gather:clam" }, { "open" }, { "cook" }, { "serve", "cook" }, { "clean", "cook", "serve" }, { "close", "cook", "serve", "clean" },
            { "tool:axe", "tool:pick", "gather:wood", "gather:stone", "workshop" }, { "gather:wood", "gather:stone", "tool:axe", "tool:pick", "workshop" }, { "workshop" }, { "workshop", "table" } },
        tutText = { "낮에는 재료를 모아요 · 조개 아이콘을 눌러요", "영업 시작을 눌러 밤으로 넘어가요", "밤에는 요리해요 · 조리대를 눌러 조개 수프를 만들어요",
            "기다리는 손님의 말풍선을 눌러 갖다줘요", "손님이 떠난 자리를 눌러 치우면 돈을 받아요", "영업 마감을 눌러 오늘 영업을 끝내요",
            "번 돈으로 도구를 사요 · 목공소를 눌러 도끼와 곡괭이를 사요", "나무와 돌 아이콘을 눌러 나무 3개, 돌 2개를 모아요",
            "목공소를 눌러 고쳐요 · 고치기 게임을 통과해야 해요", "목공소를 눌러 테이블을 하나 더 놓아요 · 가이드에서는 무료예요" },
        tutEnd = "가이드 끝! 낮에는 채집과 건설, 밤에는 요리예요 · 작살은 목공소에서 사요 · 채집 건물을 지으면 더 많이 모을 수 있어요",
        -- a dish served in the guide pays guidePay; a guide gathering gives at least guideMin (otherwise 1)
        guidePay = 50, guideMin = { wood = 3, stone = 2, clam = 4 },
        -- the guide of a room of two (2026-12-01, user: "협동게임에서도 가이드가 노출되도록 해줘. 가이드는 협동게임에 맞춰서
        -- 새로 만들어줘"): the room starts with its tools and a mended workshop, so its guide is the shared day and night
        -- (clams, open, one dish cooked together, serve, clean, close) and a second table from the workshop. The same
        -- fixed pay, big gathering and free table as the single guide; either player's doing moves it on for both.
        co = { tutSteps = 7,
            tutAllow = { { "gather:clam" }, { "open" }, { "cook" }, { "serve", "cook" }, { "clean", "cook", "serve" }, { "close", "cook", "serve", "clean" }, { "workshop", "table" } },
            tutText = { "둘이 함께 꾸리는 캠핑장이에요 · 조개 아이콘을 누르면 친구도 같은 미니게임에 불려 와요",
                "영업 시작을 눌러 밤으로 넘어가요 · 누가 눌러도 둘 다 넘어가요", "조리대를 눌러 조개 수프를 함께 만들어요 · 화면의 노란 쪽이 내 자리예요",
                "한 사람이 손님의 말풍선을 눌러 갖다줘요", "손님이 떠난 자리를 누구든 눌러 치워요 · 번 돈은 같이 써요",
                "영업 마감을 눌러 오늘 영업을 끝내요", "목공소를 눌러 테이블을 하나 더 놓아요 · 가이드에서는 무료예요" },
            tutEnd = "가이드 끝! 낮에는 나눠서 모으고 밤에는 함께 요리해요 · 미니게임은 누른 사람이 친구를 불러요 · 자리는 그때마다 바뀌어요" },
        -- dishes take more of what a day brings in plenty; a star asks for its dish served once with a mark of q or more
        recipes = {
            fish = { name = "허브 생선구이", needs = { fish = 1, herb = 2 }, price = 36, star = 1, icon = "pan", steps = { "cutFish", "shakePan" }, co = { "coCutFish", "coGrillFish" } },
            soup = { name = "조개 수프", needs = { clam = 2 }, price = 26, star = 1, icon = "soup", steps = { "boilSoup" }, co = { "coTossClam" } },
            carrot = { name = "허브 당근구이", needs = { carrot = 2, herb = 1 }, price = 48, star = 2, icon = "carrot", steps = { "cutCarrot", "rollCarrot" }, co = { "coTossCarrot", "coGrillCarrot" } },
            skewer = { name = "버섯꼬치", needs = { mush = 2, herb = 2 }, price = 68, star = 3, icon = "mush", steps = { "skewer", "grillSkewers" }, co = { "coTossMush", "coGrillSkewer" } },
            rice = { name = "버섯 솥밥", needs = { fish = 1, clam = 2, mush = 1, rice = 1 }, price = 110, star = 4, icon = "rice", steps = { "layer", "pot" }, co = { "coFry", "coLid" } } },
        -- (2026-12-14, user: "별점을 없애줘", "앞으로 밸런스는 이웃을 구매를 기점으로 한다": the star rank and its goals,
        -- V.stars, are gone from the wide camp. A dish's star is now the stage that opens it; the stage follows the
        -- neighbours, see syncV2.)
        -- the five spots that are always there (carrots and mushrooms come from buildings only); bmax: stock of a building's spot
        -- 2026-11-27 (user: one place gave too many tries, so nobody built more; the day was mostly gathering): two tries a
        -- day at every spot and no extra tries (dayExtra 0), so more of an ingredient means another gathering building.
        -- Was nodeMax fish 3 / herb 3 / wood 3, bmax herb, fish, wood 3, dayExtra 2 (FMSim: day 435 s of which gathering 386 s,
        -- night 68 s; now 304 s / 235 s against a 95 s night, ★5 on day 6-11 instead of 10-12)
        nodeOrder = { "fish", "clam", "herb", "wood", "stone" }, nodeMax = { fish = 2, clam = 2, herb = 2, wood = 2, stone = 2 },
        bmax = { carrot = 2, herb = 2, clam = 2, fish = 2, mush = 2, wood = 2, stone = 2 },
        spots = { { id = "fish", x = .86, y = .42, icon = "fish", label = "작살", game = "spear", node = "fish" },
            { id = "clam", x = .875, y = .64, icon = "clam", label = "조개", game = "clam", node = "clam" },
            { id = "herb", x = .3, y = .34, icon = "herb", label = "허브", game = "herb", node = "herb" },
            { id = "wood", x = .06, y = .3, icon = "wood", label = "나무", game = "chop", node = "wood" },
            { id = "stone", x = .845, y = .76, icon = "stone", label = "돌", game = "pry", node = "stone" },
            { id = "cook", x = .58, y = .25, icon = "board", label = "조리대", sheet = "cook" },
            { id = "workshop", x = .198, y = .2, icon = "hammer", label = "목공소", sheet = "workshop" } },
        -- A spot's stock is its tries for the day: it is full every morning and does not grow back by day (2026-11-29 user:
        -- "채집 쿨타임은 없애고, 하루 횟수 제한으로 바꿔줘"; it was one use back every regen seconds, regenWell with
        -- the well). regen and regenWell are kept only for what still reads them; a day's tries of one ingredient: the stock
        -- of all its spots plus dayExtra
        regen = 40, regenWell = 28, wellNodes = { herb = true, carrot = true, mush = true }, wellPlus = 1, dayExtra = 0,
        toolUses = 3, toolUsesUp = 5,
        -- the night: shift seconds (+ bigfire, + the festival lantern), patience (+ bench each, + tea), seconds between
        -- guests (one tent, two tents, - flyer); guests walk in from (guestX + .015 per table, guestY)
        -- the peak (2026-12-24, user: "[피크 시간대]에는 [손님 무리]가 한꺼번에 몰려와서 주문하게"): once a night, when at of the night
        -- has gone by, every free table is taken at the same moment by one party. Before it the camp holds the next guest
        -- back for at most hold seconds, until least tables are free; the party waits wait seconds longer than others
        peak = { at = .35, hold = 6, least = 2, wait = 20, rest = 4, len = 20 },
        shift = 75, shiftBigfire = 30, shiftBoost = 10, wait = 45, waitBench = 8, waitBoost = 10, gap = 6.5, gapTent = 4, gapTent2 = 3.3, gapBoost = 1, gapWait = .8,
        guestIn = .25, guestX = .47, guestY = 1.8, closeAfter = 1, signWeight = 3.5, dryPay = 10, tipBoost = .05,
        -- the peddler: rice always, then show of the goods below that the best rating has opened, picked by the day.
        -- name of food / veg is put before the ingredient of the day (S.ped.food / S.ped.veg), name of sturdy before the
        -- tool (S.ped.tool); veg opens at vegRep of what it is. qty: how many a day. The five peddler-only decorations
        -- (dec with ped) come after order, each qty 9, at their own cost and rep, and are put down with Place.
        -- buyRate, buyQty (2026-12-28, user: "행상한테 재료를 팔 수 있게 해줘"): what is in the bag is bought at this share of
        -- the peddler's own price of one (api.SellPrice), so many pieces a visit, of all kinds together (6: with 8 a player
        -- who never cooks and skips every night made more than the restaurant in the first 25 minutes, FMSimPlay farm)
        ped = { show = 4, food = { "fish", "clam", "herb" }, vegRep = { carrot = 50, mush = 150 }, sturdyUses = 8, decQty = 9, buyRate = .5, buyQty = 6,
            rice = { name = "쌀 한 자루", cost = 10, qty = 6, rep = 0, note = "버섯 솥밥에 들어가요" },
            order = { "food", "veg", "woodp", "stonep", "whet", "sturdy", "fert", "basket", "spice", "tea", "flyer", "flantern", "invite" },
            items = {
                food = { name = "오늘의 ", cost = 12, qty = 2, rep = 0, note = "못 캔 재료를 채워요" },
                veg = { name = "오늘의 ", cost = 15, qty = 2, rep = 50, note = "텃밭·원목이 없어도 살 수 있어요" },
                woodp = { name = "나무 묶음 (2개)", cost = 20, qty = 1, rep = 0, note = "건설 자재" },
                stonep = { name = "돌 묶음 (2개)", cost = 20, qty = 1, rep = 0, note = "건설 자재" },
                whet = { name = "숫돌", cost = 15, qty = 2, rep = 60, note = "가장 닳은 도구를 가득 채워요" },
                sturdy = { name = "튼튼한 ", cost = 60, qty = 1, rep = 250, note = "8번 쓸 수 있어요" },
                fert = { name = "비료", cost = 20, qty = 2, rep = 150, note = "텃밭·허브 화단·버섯 원목 한 곳을 바로 채워요" },
                basket = { name = "큰 바구니", cost = 60, qty = 1, rep = 400, note = "오늘 하루 채집 한 번에 +1개" },
                spice = { name = "향신료", cost = 20, qty = 1, rep = 100, note = "오늘 밤 팁 +5%p" },
                tea = { name = "따뜻한 차", cost = 30, qty = 1, rep = 200, note = "오늘 밤 손님 대기 시간 +10초" },
                flyer = { name = "홍보 전단", cost = 40, qty = 1, rep = 300, note = "오늘 밤 손님이 1초 더 자주 와요" },
                flantern = { name = "축제 등불", cost = 70, qty = 1, rep = 800, note = "오늘 밤 영업 시간 +10초" },
                invite = { name = "미식가 초대장", cost = 90, qty = 1, rep = 1500, note = "오늘 밤 서빙마다 평점 +1" } } },
        -- half width of the room a thing of the land takes (times its scale); 0 = in nobody's way
        landR = { tent = .075, supplies = .05, pot = .055, logA = .05, logB = .05, rock1 = .025, rock2 = .025, rock3 = .035, sign = 0,
            treeA = .03, treeB = .03, treeC = .03, treeD = .03, sakuraB = .03, sakuraC = .03, bush = .03, bushL = .045, bushD = .04 },
        -- the camp's own things that no longer stand (2026-11-29 user: the campfire ring, the lying logs and the woodpile
        -- that were there from the start are gone). They are still drawn from the seed in their old order, so every other
        -- thing of the land keeps its id (S.cut, the forest pieces FOREST.of); such a thing comes with gone = true and
        -- is in nobody's way, cannot be cleared and is not drawn.
        -- 2026-11-29 (user: "시작하면 기본 공간 내 있는 작은 나무들은 없애줘"): the three bushes and the three small trees
        -- of the start (below the hall's string lights, all in the hall zone) are gone too; then ("영역내 쓸데없는 바위는
        -- 치우고") the six rocks of the start as well. Only the camp's own things are looked up here; the forest's trees
        -- and rocks of the same kinds are drawn elsewhere and stay.
        landGone = { supplies = true, pot = true, logA = true, logB = true, bush = true, bushD = true, bushL = true, treeB = true, treeC = true,
            rock1 = true, rock2 = true, rock3 = true },
        landSeed = 20261121,
        -- which make of the land this is (the trees and their ids): a saved camp of another make has its settled zones cleared again (syncV2)
        landV = 3,   -- (3: 2026-12-09, the forest stood again zone by zone)
        houseV = 3,  -- the neighbours' house places (1: 2026-12-12, on the camp side of each zone; 2: same day, the raccoon off the kitchen, the bear nearer the camp; 3: same day, bigger houses take more ground and the cape houses come .02 south to stay on the land); a saved camp's houses move once when it changes
        -- the forest is thinner than the prototype's and its trees bigger (2026-11-23: hundreds of trees were too heavy):
        -- dx, dy = the grid's steps (the prototype: .06, .068), tree / bush = how much bigger a forest thing is drawn
        -- dx, dy: the step of the forest grid. 2026-11-29 (user, twice: "나무끼리 너무 겹쳐있어. 다시 간격 벌려줘"): .09 x .1 put the
        -- trees 2.3 - 2.9 world units apart while their crowns are 3.3 - 4.6 wide (a tree model is .7 wide, drawn 4.7 - 6.6 big);
        -- .12 x .16 is 3.8 apart, so the crowns only touch. gap: how far a ring tree keeps from another tree (world units).
        -- (2026-11-29, later: the tree model is slimmer now, .54 wide, so "간격을 좀 좁혀줘": .095 x .13 is about 3 apart, gap 3)
        -- (and with three trees mixed, two of them .77 wide: .11 x .15 is about 3.5 apart, gap 3.5)
        -- (with the two wide trees only, back to .12 x .16 and gap 3.8)
        -- 2026-12-09 (user: "나무 다시 예쁘게 배치해줄래 · 이제는 영역별로 나무가 없어지기 때문에 각자 한 묶음으로", then "게임에
        -- 적용"): the prototype's forestTrees on this grid. jx, jy = how far a tree is nudged off its place in the rows
        -- (it was .008, .009: the rows showed); near = no two forest trees closer than this (world units), a tree that
        -- would be is nudged a quarter as far; glade = where a slow noise (gf waves a land unit) runs under this no tree
        -- stands, off the land's edge rows; pine = how much of a zone's forest is pine groves (the rest oak and round
        -- groves), by zone: pines to the north and the deep west, oaks and round trees by the road and the south.
        forest = { dx = .12, dy = .16, tree = 1.5, bush = 1.3, gap = 3.8, jx = .03, jy = .036, near = 2.8, glade = 0, gf = 5,   -- (glade 0: no glades, the same day — user: "숲 나무의 빈 부분 다 채워줘")
            -- fill (2026-12-09, user with a picture of grass showing between the trees: "아직 빈 공간이 보이는데?"): the rows
            -- leave a hole between every three trees, and small trees do not close it. Wherever no tree stands within
            -- this many world units a small tree is added (fillOff: not this near the camp, in land units x, y), so no ground shows.
            fill = 2.0, fillOff = { .07, .1 },
            pine = { north = .28, south = .15, west = .22, spring = .36, cape = .4, swest = .18, deep = .42 } },
        -- The trees that stand round the land, { x, y, size (world units), turn, kind (1 round, 2 pine) }, as
        -- output/tools/models/bake_scene.ps1 -Only far wrote them (ring.lua). They were scenery only; since 2026-11-29
        -- (user: "잔디 땅에 있는 모든 나무는 제거할 수 있도록") they are part of the land and can be cleared like the forest.
        -- (2026-11-29, later the same day: pulled in onto the grass, a third of what they stood past the land's edge; the
        -- trees across the water left the list and stand as dark stand-ins that cannot be cleared, bake_scene.ps1 Ring)
        -- (none stands in the beach strip: there the sand runs past the land's edge)
        ring = {{-1.0435,-0.7083,5.29,168,1},{-1.0496,-0.1549,5,30,2},{-1.0495,-0.0124,5.21,84,2},{-1.0429,0.6652,4.4,219,1},{-1.0425,0.784,5.71,290,1},{-1.0415,1.1973,6.3,288,1},{-1.049,1.2952,6.2,299,2},{-1.0414,1.6894,5.63,183,1},{-1.0419,1.8056,5.09,291,1},{-1.0229,-0.7984,4.57,206,2},{-1.0231,-0.65,6.29,278,1},{-1.014,-0.3783,5.32,92,1},{-1.0217,0.0291,5.65,103,1},{-1.0139,0.295,4.41,287,1},{-1.0253,0.7842,4.27,200,2},{-1.0182,1.0176,6.28,177,1},{-1.0198,1.3198,5.24,224,1},{-1.0143,1.5151,4.45,226,1},{-1.0127,1.6551,5.82,134,1},{-1.0166,1.781,5.27,331,1},{-0.8856,-0.7928,5.09,184,2},{-0.8731,1.7903,4.96,65,2},{-0.7519,-0.7864,4.53,75,2},{-0.7745,1.775,5.27,214,1},{-0.6611,-0.7993,6.07,99,1},{-0.6601,1.8046,5.5,208,1},{-0.5195,-0.7862,4.91,166,1},{-0.531,1.7953,5.99,235,2},{-0.3675,-0.7894,5.7,102,1},{-0.4188,1.7996,6.14,29,1},{-0.2542,-0.7866,6.22,96,1},{-0.3064,1.7901,6.14,78,2},{-0.12,-0.8002,4.79,109,1},{-0.152,1.7925,4.58,296,2},{-0.0228,-0.7812,5.17,212,2},{-0.0415,1.7838,5.59,353,1},{0.1242,-0.7854,4.95,179,2},{0.114,1.7884,5.63,256,1},{0.203,-0.7929,5.87,59,2},{0.2214,1.7989,4.64,22,1},{0.3411,-0.7854,5.73,197,1},{0.346,1.7838,5.2,307,1},{0.4534,-0.8079,5.39,259,1},{0.4397,1.7887,4.34,171,1},{0.5826,-0.7998,5.72,229,1},{0.5983,1.7765,5.39,163,2},{0.7006,-0.7822,5.61,288,2},{0.7214,1.7976,5.71,290,1},{0.7594,1.8181,4.51,94,1},{0.8251,-0.8045,5.09,57,1},{0.8424,1.7891,5.43,224,1},{0.8276,1.8181,5.86,325,1},{0.9611,-0.8,4.47,267,1},{1.0996,-0.8036,4.58,93,1},{1.2017,-0.8077,6.02,338,2},{1.3176,-0.7803,5.41,327,1},} }
    -- ===== balance tables (2026-12-02, user: "게임의 밸런스 전체를 테이블로 제어할 수 있도록 ... 종류에 따라 나뉘는게") =====
    -- The numbers above are the defaults. The project's DataTables (설정 → 데이터테이블, Gameplay/Tables/*.csv) are laid
    -- over them once, here: FMServer reads the sheets and hands them in as
    --   tables = { [table name] = { rows = { [row ID] = { [column] = value } } } }
    -- (no engine API in this file, so the tests hand in plain tables). One table per kind:
    --   Recipes    row = dish: Price, Star, and how many of Fish / Clam / Herb / Carrot / Mush / Rice a plate takes
    --   Stars      row = the star reached (2..5): Rep, Dish, Quality (its best mark), Sales (best night)
    --   Gathering  row = ingredient: SpotTries (the spot always there), BuildingTries (a gathering building's spot),
    --              Amount (fish, clam: the most one panel gives; the others: what it gives, +-1 by the mark), GuideMin
    --   Tools      row = spear, axe, pick, sawSmall, sawMid, sawBig: Cost, Uses, UsesSmithy
    --   Buildings  row = building: Rep, Wood, Stone, Cost, Max
    --   Decor      row = decoration: Cost, Rep, Mood
    --   Peddler    row = rice and the peddler's goods: Cost, Qty, Rep
    --   General    row = one number (column Value): see map below
    --   Minigame   row = "<step>.<field>" or "star.<name>" (column Value): the client's mini-games, see FMClient P.useMini
    -- Only numbers of what exists are changed: a row whose ID is not known, an empty cell and a value that is no number
    -- or out of range leave the default as it is and are listed in api.TableNotes (the server logs them). A table that
    -- is not handed in changes nothing. The lines that name a number (a building's effect, a peddler's note) are written
    -- from the numbers afterwards, so they cannot say something else than the table.
    -- Numbers that stood in the formulas until now: the campfire's tip, a fast serving, the stage and the invitation,
    -- and the steps of RepOf and TipRate (repAt[i] or more gives repBy[i], under the last one repBy[#repAt + 1])
    V.tipCampfire = .1; V.fastAt = .5; V.fastRep = 2; V.stageRep = 3; V.inviteRep = 1
    -- A special plate (2026-12-13, user: "평점을 높이기 위해 재료를 사용하게 하고 싶은데" -> "1번으로 해줘"): Cook with
    -- special = true takes the dish's ingredients twice and the plate brings specialRep more rating when it is served.
    -- The price and the tip stay: it is the bag turned into rating, a second way to spend what the day gathered.
    -- +10 (a good plate is +12): the sim's player who doubles every plate he can gathers 230 s a day instead of 140, so a
    -- smaller bonus was a loss in time (FMSimLong, +3 and +5: about 100 min slower than never doubling).
    -- 2026-12-15 (user: "일반 조리 시 품질은 최대 70점. 특선 조리 시 재료는 2배 들어가지만 품질은 최대 100점. 품질에 따라
    -- 평점과 금액을 조절해줘"): the plate's quality is held to cookMax (an ordinary plate) or specialMax (a special one)
    -- in the wide camp, and the rating and the tip follow the quality alone (RepOf, TipRate): the flat bonus is gone
    -- (specialRep 0; the row stays so a table may bring one back).
    V.specialRep = 0; C.leaveRep = 5; V.cookMax = 70; V.specialMax = 100
    V.repAt = { 90, 80, 65, 45, 25 }; V.repBy = { 34, 28, 12, 7, 1, -3 }
    V.tipAt = { 90, 80, 65 }; V.tipBy = { .8, .6, .15 }
    -- uses of a new tool, and with the smithy (one pair for every tool until the table Tools said otherwise)
    V.toolU = {}
    for _, t in ipairs(C.toolOrder) do V.toolU[t] = { n = V.toolUses, up = V.toolUsesUp } end
    api.TableNotes = {}; api.TablesRead = {}
    do
        local notes = api.TableNotes
        local function note(s) if #notes < 40 then notes[#notes + 1] = s end end
        -- a cell as a number (a sheet may give text); whole values become integers so a line prints "40", not "40.0"
        local function num(v)
            if type(v) == "string" then v = tonumber((v:gsub("%s", ""))) end
            if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
            if math.type and v == math.floor(v) then v = math.tointeger(v) or v end
            return v
        end
        local function rows(name)
            local t = type(tables) == "table" and tables[name] or nil
            if type(t) ~= "table" or type(t.rows) ~= "table" then return nil end
            api.TablesRead[#api.TablesRead + 1] = name
            return t.rows
        end
        -- dst[key] = the number in row[col], when it is one, lo or more and (whole) has no fraction
        local function set(dst, key, row, col, where, lo, whole)
            local raw = row[col]
            if raw == nil or raw == "" then return end
            local v = num(raw)
            if v == nil or v < (lo or 0) or (whole and v ~= math.floor(v)) then note(where .. "." .. col .. "=" .. tostring(raw)); return end
            dst[key] = v
        end
        local function cap(s) return s:sub(1, 1):upper() .. s:sub(2) end

        local R = rows("Recipes")
        if R then
            for id, row in pairs(R) do
                local r = V.recipes[id]
                if not r then note("Recipes." .. tostring(id) .. "?") else
                    local w = "Recipes." .. id
                    set(r, "price", row, "Price", w, 0, true); set(r, "star", row, "Star", w, 1, true)
                    -- the ingredients are taken as a whole: every column that is there, 0 = not in the dish
                    local needs, any, bad = {}, false, false
                    for _, it in ipairs(C.items) do
                        local raw = row[cap(it)]
                        if raw ~= nil and raw ~= "" then
                            local v = num(raw)
                            if v == nil or v < 0 or v ~= math.floor(v) then bad = true; note(w .. "." .. cap(it) .. "=" .. tostring(raw))
                            elseif v > 0 then needs[it] = v; any = true end
                        end
                    end
                    if any and not bad then r.needs = needs end
                end
            end
        end
        -- (the Stars table is no longer read: the wide camp has no star rank since 2026-12-14)
        local Ga = rows("Gathering")
        if Ga then
            for id, row in pairs(Ga) do
                local def = C.gather[id]
                if not def then note("Gathering." .. tostring(id) .. "?") else
                    local w = "Gathering." .. id
                    -- carrots and mushrooms have no spot of their own (and must not get one: see locked below)
                    if V.nodeMax[id] ~= nil then set(V.nodeMax, id, row, "SpotTries", w, 0, true) end
                    set(V.bmax, id, row, "BuildingTries", w, 0, true)
                    set(def, def.per == "hit" and "max" or "n", row, "Amount", w, 1, true)
                    set(V.guideMin, id, row, "GuideMin", w, 1, true)
                end
            end
        end
        local To = rows("Tools")
        if To then
            for _, t in ipairs(C.toolOrder) do
                local row = To[t]
                if row then
                    local w = "Tools." .. t
                    set(C.tools[t], "cost", row, "Cost", w, 0, true); set(V.toolU[t], "n", row, "Uses", w, 1, true); set(V.toolU[t], "up", row, "UsesSmithy", w, 1, true)
                end
            end
        end
        local Bu = rows("Buildings")
        if Bu then
            for id, row in pairs(Bu) do
                local b = V.bld[id]
                if not b then note("Buildings." .. tostring(id) .. "?") else
                    local w = "Buildings." .. id
                    set(b, "rep", row, "Rep", w, 0, true); set(b, "wood", row, "Wood", w, 0, true); set(b, "stone", row, "Stone", w, 0, true)
                    set(b, "cost", row, "Cost", w, 0, true); set(b, "max", row, "Max", w, 0, true)
                end
            end
        end
        local De = rows("Decor")
        if De then
            for id, row in pairs(De) do
                local d = V.dec[id]
                if not d then note("Decor." .. tostring(id) .. "?") else
                    local w = "Decor." .. id
                    if d.gem then note(w .. " (gem shop)") else set(d, "cost", row, "Cost", w, 0, true); set(d, "rep", row, "Rep", w, 0, true); set(d, "mood", row, "Mood", w, 0, true) end
                end
            end
        end
        local Pe = rows("Peddler")
        if Pe then
            for id, row in pairs(Pe) do
                local o = id == "rice" and V.ped.rice or V.ped.items[id]
                if not o then note("Peddler." .. tostring(id) .. "?") else
                    local w = "Peddler." .. id
                    set(o, "cost", row, "Cost", w, 0, true); set(o, "qty", row, "Qty", w, 0, true); set(o, "rep", row, "Rep", w, 0, true)
                end
            end
        end
        local Ge = rows("General")
        if Ge then
            -- row ID = { where it goes, its key, the least it may be, true = whole numbers only, a second place it goes }
            local map = {
                -- the night
                shift = { V, "shift", 1 }, shiftBigfire = { V, "shiftBigfire" }, shiftBoost = { V, "shiftBoost" },
                wait = { V, "wait", 1 }, waitBench = { V, "waitBench" }, waitBoost = { V, "waitBoost" }, closingWait = { C, "closingWait" },
                gap = { V, "gap", .5 }, gapTent = { V, "gapTent", .5 }, gapTent2 = { V, "gapTent2", .5 }, gapBoost = { V, "gapBoost" }, gapWait = { V, "gapWait" },
                eat = { C, "eat" }, comeTimeout = { C, "comeTimeout", 1 }, closeAfter = { V, "closeAfter" }, signWeight = { V, "signWeight" },
                -- pay and rating
                tipAt1 = { V.tipAt, 1 }, tipAt2 = { V.tipAt, 2 }, tipAt3 = { V.tipAt, 3 }, tip1 = { V.tipBy, 1 }, tip2 = { V.tipBy, 2 }, tip3 = { V.tipBy, 3 },
                tipCampfire = { V, "tipCampfire" }, tipBoost = { V, "tipBoost" },
                moodSame = { V, "moodSame", 0, true }, moodStep = { V, "moodStep", 1 }, moodTip = { V, "moodTip" }, moodMax = { V, "moodMax" },
                dryPay = { V, "dryPay", 0, true },
                repAt1 = { V.repAt, 1 }, repAt2 = { V.repAt, 2 }, repAt3 = { V.repAt, 3 }, repAt4 = { V.repAt, 4 }, repAt5 = { V.repAt, 5 },
                rep1 = { V.repBy, 1, -1000, true }, rep2 = { V.repBy, 2, -1000, true }, rep3 = { V.repBy, 3, -1000, true },
                rep4 = { V.repBy, 4, -1000, true }, rep5 = { V.repBy, 5, -1000, true }, rep6 = { V.repBy, 6, -1000, true },
                fastAt = { V, "fastAt" }, fastRep = { V, "fastRep", 0, true }, lateAt = { C, "lateAt" }, lateRep = { C, "lateRep", 0, true },
                leaveRep = { C, "leaveRep", 0, true }, stageRep = { V, "stageRep", 0, true }, inviteRep = { V, "inviteRep", 0, true }, specialRep = { V, "specialRep", 0, true },
                cookMax = { V, "cookMax", 1 }, specialMax = { V, "specialMax", 1 },
                -- gathering
                gatherGood = { C, "gatherGood" }, gatherPoor = { C, "gatherPoor" }, dayExtra = { V, "dayExtra", 0, true }, wellPlus = { V, "wellPlus", 0, true },
                -- building and tables
                pass = { V, "pass" }, passTime = { V, "passTime", 1 }, fixWood = { V.fix, "wood", 0, true }, fixStone = { V.fix, "stone", 0, true },
                tableMax = { V, "tableMax", 1, true, C },
                tableCost2 = { V.tableCost, 2, 0, true }, tableCost3 = { V.tableCost, 3, 0, true }, tableCost4 = { V.tableCost, 4, 0, true },
                tableCost5 = { V.tableCost, 5, 0, true }, tableCost6 = { V.tableCost, 6, 0, true },
                -- the peddler
                pedShow = { V.ped, "show", 0, true }, pedDecQty = { V.ped, "decQty", 0, true }, sturdyUses = { V.ped, "sturdyUses", 1, true },
                pedBuyRate = { V.ped, "buyRate" }, pedBuyQty = { V.ped, "buyQty", 0, true },
                vegRepCarrot = { V.ped.vegRep, "carrot", 0, true }, vegRepMush = { V.ped.vegRep, "mush", 0, true },
                -- the guide
                guidePay = { V, "guidePay", 0, true }, guideGuests = { V, "guideGuests", 1, true } }
            local repAt, repBy, tipAt, tipBy = {}, {}, {}, {}
            for i, v in ipairs(V.repAt) do repAt[i] = v end; for i, v in ipairs(V.repBy) do repBy[i] = v end
            for i, v in ipairs(V.tipAt) do tipAt[i] = v end; for i, v in ipairs(V.tipBy) do tipBy[i] = v end
            for id, row in pairs(Ge) do
                local m = map[id]
                if not m then note("General." .. tostring(id) .. "?") else
                    local raw = row.Value
                    local v = num(raw)
                    if v == nil or v < (m[3] or 0) or (m[4] and v ~= math.floor(v)) then note("General." .. id .. "=" .. tostring(raw))
                    else m[1][m[2]] = v; if m[5] then m[5][m[2]] = v end end
                end
            end
            -- the steps must go down (90, 75, ...): otherwise the first one would hide the rest
            local function falling(a) for i = 2, #a do if a[i] >= a[i - 1] then return false end end; return true end
            if not falling(V.repAt) then note("General.repAt1..5 must go down"); for i = 1, #repAt do V.repAt[i] = repAt[i] end; for i = 1, #repBy do V.repBy[i] = repBy[i] end end
            if not falling(V.tipAt) then note("General.tipAt1..3 must go down"); for i = 1, #tipAt do V.tipAt[i] = tipAt[i] end; for i = 1, #tipBy do V.tipBy[i] = tipBy[i] end end
        end
        -- Minigame: the mini-games are the client's (FMClient STEPS and P.lv), so the rules only hand the numbers on in
        -- Config.mini = { ["<step>.<field>" | "star.<name>"] = number }; the client takes what it knows
        local Mi = rows("Minigame")
        if Mi then
            C.mini = {}
            for id, row in pairs(Mi) do
                local v = num(row.Value)
                if v == nil then note("Minigame." .. tostring(id) .. "=" .. tostring(row.Value)) else C.mini[tostring(id)] = v end
            end
        end

        -- the lines that name a number, written from the numbers
        local function f(v) return tostring(num(v) or v) end
        local function pct(v) return f(round(v * 1000) / 10) end
        local same = true
        for _, t in ipairs(C.toolOrder) do if V.toolU[t].n ~= V.toolU[C.toolOrder[1]].n or V.toolU[t].up ~= V.toolU[C.toolOrder[1]].up then same = false end end
        V.toolUses, V.toolUsesUp = V.toolU[C.toolOrder[1]].n, V.toolU[C.toolOrder[1]].up
        V.bld.campfire.effect = "팁 +" .. pct(V.tipCampfire) .. "%p"
        V.bld.bench.effect = "손님 대기 시간 +" .. f(V.waitBench) .. "초"
        V.bld.stage.effect = "서빙할 때마다 평점 +" .. f(V.stageRep)
        V.bld.bigfire.effect = "영업 시간 +" .. f(V.shiftBigfire) .. "초"
        V.bld.smithy.effect = same and ("새로 사는 도구 내구도 " .. f(V.toolUses) .. " → " .. f(V.toolUsesUp) .. "회") or "새로 사는 도구를 더 오래 써요"
        V.bld.well.effect = "허브·당근·버섯 지점마다 하루 채집 +" .. f(V.wellPlus) .. "번"
        V.bld.dryrack.effect = "마감 때 남은 접시를 하나당 " .. f(V.dryPay) .. " G에 넘겨요"
        local I = V.ped.items
        I.sturdy.note = f(V.ped.sturdyUses) .. "번 쓸 수 있어요"
        I.spice.note = "오늘 밤 팁 +" .. pct(V.tipBoost) .. "%p"
        I.tea.note = "오늘 밤 손님 대기 시간 +" .. f(V.waitBoost) .. "초"
        I.flyer.note = "오늘 밤 손님이 " .. f(V.gapBoost) .. "초 더 자주 와요"
        I.flantern.note = "오늘 밤 영업 시간 +" .. f(V.shiftBoost) .. "초"
        I.invite.note = "오늘 밤 서빙마다 평점 +" .. f(V.inviteRep)
    end
    for _, id in ipairs(V.ped.order) do V.ped.items[id].key = id end
    for _, id in ipairs(V.decOrder) do
        local d = V.dec[id]
        if d.ped then V.ped.items[id] = { key = id, name = d.name, cost = d.cost, qty = V.ped.decQty, rep = d.rep, dec = true, note = "행상 전용 꾸미기 · 분위기 +" .. d.mood .. " · 사서 바로 놓아요" } end
    end
    -- 2026-12-24 (user: "수첩에서 각 이웃들이 어떤 도움을 주는지 같이 표시해줘야돼. 단순히 돌아다니기만 하는게 아니라 실제로 같이 일도 하는 것으로
    -- 진행해줘"): the work every neighbour does once it lives here. k: the kind; when: "낮" or "밤"; max: how often a day (nil:
    -- the whole night); work: seconds at the place; rest: seconds until it sets out again; text: the line in the book.
    -- Four gather by day (they bring their own, a spot's stock is left alone), four help in the hall at night
    V.help = {
        south = { k = "gather", when = "낮", items = { "clam" }, max = 3, work = 6, rest = 24, anim = "DigA", text = "바닷가에서 조개를 캐다 줘요" },
        swest = { k = "gather", when = "낮", items = { "carrot" }, max = 3, work = 6, rest = 26, anim = "DigB", text = "밭에서 당근을 뽑아다 줘요" },
        nwest = { k = "gather", when = "낮", items = { "herb" }, max = 3, work = 6, rest = 25, anim = "DigC", text = "숲에서 허브를 뜯어다 줘요" },
        deep = { k = "gather", when = "낮", items = { "wood", "wood", "stone" }, max = 3, work = 7, rest = 26, anim = "ATK1", text = "나무 2개와 돌 1개를 해다 줘요" },
        west = { k = "cook", when = "밤", max = 2, work = 7, rest = 14, q = 60, anim = "MakeB", text = "주문이 밀리면 한 접시를 대신 만들어요 (품질 60)" },
        spring = { k = "clean", when = "밤", max = 4, work = 2, rest = 8, late = 6, anim = "MakeA", text = "늦게까지 남은 빈 그릇을 치우고 돈을 받아 둬요" },
        north = { k = "serve", when = "밤", max = 3, work = 0, rest = 9, late = 5, anim = "Bow", text = "식어 가는 요리를 손님에게 갖다줘요" },
        cape = { k = "light", when = "밤", calm = .9, anim = "Hi", text = "밤길을 밝혀 손님이 10% 더 오래 기다려요" } }
    -- (road: 2026-12-25 .45, .87 -> .555, .9: the garland stands at the road's left now, the owl's lantern at its right)
    V.helpAt = { counter = { .5, .36 }, pass = { .66, .39 }, road = { .555, .9 }, speed = 3.2 }
    for id, h in pairs(V.help) do if V.nb[id] then V.nb[id].help = h end end
    C.v2 = V
    local function v2(S) return S.gm ~= "quick" end
    -- Until the ending has been seen nothing is built, cleared or decorated. t: what is to be put down; a table and a
    -- gathering building of an ingredient that has no spot of its own (carrot: the garden, mushroom: the log) are open,
    -- because the ending cannot be reached without them.
    -- (2026-12-13: the ending that opens it is the first neighbour's, see handlers.Party)
    local LOCKSAY = "수달 이웃을 들인 뒤에 열려요"
    local function locked(S, t)
        if S.ext or not v2(S) then return false end
        if t == "table" or (t and V.dec[t] and V.dec[t].gem) then return false end
        local b = t and V.bld[t]
        return not (b and b.node and V.nodeMax[b.node] == nil)
    end
    function api.Locked(S, t) return locked(S, t) end
    local function RC(S) return v2(S) and V.recipes or C.recipes end
    local function has(S, t) for _, p in ipairs(S.placed or {}) do if p.type == t then return true end end; return false end
    local function count(S, t) local n = 0; for _, p in ipairs(S.placed or {}) do if p.type == t then n = n + 1 end end; return n end
    local function spotsOf(S, node) local n = 0; for _, p in ipairs(S.placed or {}) do local b = V.bld[p.type]; if b and b.node == node then n = n + 1 end end; return n end
    -- a "tonight only" thing bought from the peddler today
    local function bo(S, k) return S.boost ~= nil and S.boost[k] == S.day end
    local function key(id) return string.format("%d", math.floor(tonumber(id) or 0)) end
    local function num(v) return tonumber(v) or 0 end
    -- a turn sent by a client: quarter turns 0..3 (anything else counts as its remainder; not a number: 0). 2026-11-29
    local function turnOf(v) return math.floor(num(v)) % 4 end
    function api.IsV2(S) return v2(S) end
    function api.Has(S, t) return has(S, t) end
    function api.Count(S, t) return count(S, t) end
    function api.ZoneAt(x, y)
        local h = V.zones.hall
        local x0 = y >= h.south.y0 and h.south.x0 or h.x0
        return x >= V.zones.beachX and "beach" or ((x > x0 and x < h.x1 and y > h.y0 and y < h.y1) and "hall" or "forest")
    end
    function api.SnapLand(x, y) return math.floor(x / V.snap.dx + .5) * V.snap.dx, math.floor(y / V.snap.dy + .5) * V.snap.dy end
    function api.Mood(S)
        local n, m = {}, 0
        for _, p in ipairs(S.placed or {}) do
            local d = V.dec[p.type]
            if d then n[p.type] = (n[p.type] or 0) + 1; if n[p.type] <= V.moodSame then m = m + d.mood end end
        end
        return m
    end
    -- what the camp adds to every tip: the campfire, the mood of its decorations, tonight's spice
    function api.TipBonus(S) return (has(S, "campfire") and V.tipCampfire or 0) + math.min(V.moodMax, math.floor(api.Mood(S) / V.moodStep) * V.moodTip) + (bo(S, "tip") and V.tipBoost or 0) end
    -- the k-th present of the attendance (1 to 7) goes into the camp; slot: the place on the garland its charm hangs at
    -- (1 to 24). Returns the line that says what came
    function api.Attend(S, k, slot)
        local r = C.attend[k]; if not r then return nil end
        local t = {}
        if r.coins then local n = r.coins * math.max(1, S.star or 1); S.coins = S.coins + n; t[1] = n .. " G" end
        for _, it in ipairs(C.items) do if r[it] then S.inv[it] = (S.inv[it] or 0) + r[it]; t[#t + 1] = C.itemName[it] .. " " .. r[it] end end
        S.rev = S.rev + 1
        return "출석 보상을 받았어요 · " .. table.concat(t, ", ") .. (slot and api.OrnGift(S, slot) or "")
    end
    -- a full rope of the garland (slot 8, 16 or 24): its present goes into the camp too
    function api.OrnGift(S, slot)
        local g = C.orn.gift[tostring(slot)]; if not g then return "" end
        local t = { g.coins * math.max(1, S.star or 1) .. " G" }
        S.coins = S.coins + g.coins * math.max(1, S.star or 1)
        for _, it in ipairs(C.items) do if g[it] then S.inv[it] = (S.inv[it] or 0) + g[it]; t[#t + 1] = C.itemName[it] .. " " .. g[it] end end
        if g.pin then t[#t + 1] = g.pin end
        return " · 한 줄 완성 선물 " .. table.concat(t, ", ")
    end
    -- which charm hangs where: 24 two-digit ids, slot by slot; the same account (seed) and garland (cycle, from 0) always
    -- give the same list, none twice
    function api.OrnList(seed, cycle)
        local s = (math.floor(seed) % 99991) * 131 + cycle * 977 + 17
        local function rn() s = s * 16807 % 2147483647; return s / 2147483647 end
        local function mixed(a, b)
            local l = {}; for i = a, b do l[#l + 1] = i end
            for i = #l, 2, -1 do local j = math.floor(rn() * i) + 1; l[i], l[j] = l[j], l[i] end
            return l
        end
        local O = C.orn; local few, many, rare, t = mixed(O.common + 1, O.count), mixed(1, O.common), {}, {}
        for _, d in ipairs(O.rare) do rare[d] = true end
        for i = 1, O.count do t[i] = string.format("%02d", table.remove(rare[i] and few or many)) end
        return table.concat(t)
    end
    -- the garland of the camp's owner, who has taken n presents: S.orn = { n = charms hung, l = OrnList, c = garlands filled before }. True when it changed
    function api.SetOrn(S, n, seed)
        local cyc = n > 0 and math.floor((n - 1) / C.orn.count) or 0
        local k, l = n > 0 and n - cyc * C.orn.count or 0, api.OrnList(seed, cyc)
        if S.orn and S.orn.n == k and S.orn.l == l then return false end
        S.orn = { n = k, l = l, c = cyc }; S.rev = S.rev + 1   -- (c: garlands filled before this one)
        return true
    end
    function api.ShiftNow(S) return V.shift + (has(S, "bigfire") and V.shiftBigfire or 0) + (bo(S, "shift") and V.shiftBoost or 0) end
    function api.WaitNow(S) return V.wait + V.waitBench * count(S, "bench") + (bo(S, "wait") and V.waitBoost or 0) end
    function api.GapNow(S) local n = count(S, "tent"); return math.max(.5, (n >= 2 and V.gapTent2 or (n == 1 and V.gapTent or V.gap)) - (bo(S, "gap") and V.gapBoost or 0)) end
    function api.RegenTime(S, node) return (V.wellNodes[node] and has(S, "well")) and V.regenWell or V.regen end
    -- how much one spot of node holds (bld: a gathering building's spot, otherwise the base spot; 0 when there is none).
    -- The well adds wellPlus to every herb, carrot and mushroom spot (2026-11-27: with spots full every morning, faster
    -- regrowth no longer did anything, so the well gives more tries a day instead)
    function api.SpotMax(S, node, bld)
        local n = bld and (V.bmax[node] or 0) or (V.nodeMax[node] or 0)
        if n > 0 and V.wellNodes[node] and has(S, "well") then n = n + V.wellPlus end
        return n
    end
    -- What can be gathered of one ingredient in a day: the stock of every spot of it (plus dayExtra). Counted by the
    -- ingredient, not by the spot, so taking a building down and putting it up again gives nothing more. What the
    -- peddler's fertiliser filled up today comes on top (S.fed = { day, [ingredient] = tries }, 2026-12-29: before, the
    -- spot was full again and could not be used).
    function api.DayCap(S, node)
        local fed = S.fed and S.fed.day == S.day and S.fed[node] or 0
        return api.SpotMax(S, node) + spotsOf(S, node) * api.SpotMax(S, node, true) + V.dayExtra + fed
    end
    -- seconds until the next guest may come: the camp's pace (GapNow), slower for every guest already waiting for food
    -- (2026-11-27: past four tables one cook could not keep up and guests walked off; gapWait per waiting guest)
    function api.GapAt(S)
        local w = 0
        for _, g in ipairs(S.guests) do if (g.state == "walk" or g.state == "sit") and not g.coming then w = w + 1 end end
        return api.GapNow(S) * (1 + V.gapWait * w)
    end
    function api.Unlocked(S, t) if t == "table" then return true end; local d = V.bld[t] or V.dec[t]; return d ~= nil and d.rep <= (S.repBest or 0) end
    -- what the next one costs in coins: a building 1.5 times more for every one of its kind already standing
    function api.CostOf(S, t)
        if t == "table" then return (api.TutOn(S) and #S.tables < 2) and 0 or V.tableCost[#S.tables + 1] end   -- the guide's table is free
        if V.dec[t] then return V.dec[t].cost end
        local b = V.bld[t]; if not b then return nil end
        return math.floor(b.cost * 1.5 ^ count(S, t) + .5)
    end

    -- ---- the land: the camp's props and the forest. It is not kept in S (the state goes to every client each second):
    -- it is drawn again from the seed whenever asked, always the same. The generator and the order of its draws are the
    -- prototype's (genObjsRaw with its fixed-seed generator), so a shared village has the prototype's forest. ----
    local function lehmer(seed) local s = math.floor(seed); return function() s = s * 16807 % 2147483647; return s / 2147483647 end end
    local BASE_SET = { "supplies", "pot", "logA", "logB", "rock1", "rock2", "rock3", "rock1", "rock2", "rock3", "bush", "bushD", "bushL", "treeB", "treeC", "treeB" }
    local function genLand(seed, wide)
        local r = lehmer(seed)
        local function rr(a, b) return a + r() * (b - a) end
        local out = { { id = 1, k = "tent", x = .499, y = .212, s = 1, f = false, w = false } }
        local W, P = V.block.workshop, V.block.peddler
        local function free(x, y, k)
            if x > .25 and x < .79 and y > .47 and y < .8 then return false end
            if math.abs(x - .5) < .17 and math.abs(y - .34) < .14 then return false end
            if math.abs(x - .5) < .12 and y < .27 then return false end
            if math.abs(x - .5) < .06 and y > .88 then return false end
            if not (x < (k:sub(1, 1) == "r" and .8 or .72) + .07 * y) then return false end
            if math.abs(W.x - x) < .13 and math.abs(W.y + .02 - y) < .14 then return false end
            if math.abs(P.x - x) < .1 and math.abs(P.y - y) < .1 then return false end
            if not wide then for _, pl in pairs(C.plots) do if math.abs(pl.x - x) < .12 and math.abs(pl.y - y) < .13 then return false end end end
            for _, s in ipairs(V.spots) do if math.abs(s.x - x) < .07 and math.abs(s.y - y) < .1 then return false end end
            for _, o in ipairs(out) do if math.abs(o.x - x) < .06 and math.abs(o.y - y) < .065 then return false end end
            return true
        end
        -- the camp's own things, scattered on its free ground
        for _, k in ipairs(BASE_SET) do
            for _ = 1, 400 do
                local x = rr(.03, .86); local y = rr(.17, 1)
                if free(x, y, k) then
                    local c = k:sub(1, 1)
                    out[#out + 1] = { id = #out + 1, k = k, x = x, y = y, s = 1, f = r() < .5, w = c == "t" or c == "b", gone = V.landGone[k] or nil }
                    break
                end
            end
        end
        -- the forest: rows of trees and bushes everywhere outside the camp, but for the road from the hall to the edge
        -- 2026-11-29 (user: "가장자리 쪽에도 나무 채워줘"): the same grid goes one step past the forest on the left, top and bottom,
        -- so the edge of the land is lined with trees at the forest's spacing: a row along the top edge (above the camp too), a
        -- column just past the left edge and a row just past the bottom edge. Those are "ring" trees (baked into the ring pieces).
        local F = V.forest
        local function vn(x, y, f, k)   -- a smooth noise, 0..1, the prototype's
            x = x * f; y = y * f
            local xi, yi = math.floor(x), math.floor(y); local u, v = x - xi, y - yi
            local function h(a, b) local t = math.sin(a * 127.1 + b * 311.7 + k * 74.7) * 43758.5453; return t - math.floor(t) end
            local su, sv = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
            return (h(xi, yi) * (1 - su) + h(xi + 1, yi) * su) * (1 - sv) + (h(xi, yi + 1) * (1 - su) + h(xi + 1, yi + 1) * su) * sv
        end
        local function zoneAt(x, y)
            for _, id in ipairs(V.nbOrder) do local q = V.nb[id].r; if x >= q[1] and x < q[3] and y >= q[2] and y < q[4] then return id end end
            return nil
        end
        -- where the tree of the grid place (gx, gy) stands: nudged well out of line, but never onto another tree
        local function spot(gx, gy, f)
            local x, y = gx + f(-F.jx, F.jx), gy + f(-F.jy, F.jy)
            -- a tree in the row or column next to the camp keeps its place (the camp's ground stays as free as it was)
            if math.max(-.04 - gx, 0) < F.dx and math.max(gy - 1.04, .1 - gy, 0) < F.dy then
                local qx, qy = (x - gx) * .25, (y - gy) * .25   -- a quarter of the nudge, and only away from the camp
                if gx < -.04 then qx = -math.abs(qx) - .003 end
                if gy > 1.04 then qy = math.abs(qy) + .003 elseif gy < .1 then qy = -math.abs(qy) - .003 end
                return gx + qx, gy + qy
            end
            for _, o in ipairs(out) do
                if o.w and o.g then
                    local dx, dy = (o.x - x) * 32, (o.y - y) * 23.5
                    if dx * dx + dy * dy < F.near * F.near then return gx + (x - gx) * .25, gy + (y - gy) * .25 end
                end
            end
            return x, y
        end
        local function glade(x, y) return vn(x, y, F.gf, 1) < F.glade end
        local row, gy = -1, .17 - V.forest.dy
        while wide and gy < 1.83 do
            -- rows staggered by half a step and every place nudged at random. (2026-11-29: straight rows and columns were
            -- tried at the user's request and taken back the same day: "정렬은 좀 어색하네. 이전처럼 바꿔줘")
            local gx = -.9 - V.forest.dx + (row % 2) * V.forest.dx / 2
            while gx < .8 do
                -- the nudge is small (2026-11-29 user: "나무가 너무 겹쳐있진 않고 어느정도 간격은 띄워줘"): it was .018 and .02, which
                -- let two trees stand 1.5 units apart or less; now no two of the forest are closer than about 2.1
                -- (2026-12-09: nudged further, spot; the forest inside the edge rows has small glades)
                local x, y = spot(gx, gy, rr)
                -- an edge tree keeps off the beach (x .76 and more) and the road; a forest tree off the camp and the road
                local edge = y < .1 or y >= 1.75 or x < -1
                local road = math.abs(x - .5) < .085 and y > .95
                if (edge and x < .76 and not road) or (not edge and not ((x > -.04 and y < 1.04) or road) and not glade(x, y)) then
                    local p = r()
                    -- trees only (2026-11-29 user: "숲에서 작은 나무는 없애줘"): the bushes that stood at about a quarter of the
                    -- places are trees now, so the rows stay full; the two kinds of tree keep their even share
                    -- (later: three trees mixed in equal shares — treeA the heap of leaf lumps, treeB the round cluster, treeC the pine)
                    -- (2026-11-29, last: the heap of lumps was taken out again — "얘 빼줘" — so two trees are mixed, half and half)
                    local k = p < .5 and "treeB" or "treeC"
                    local f = r() < .5
                    local tree = k:sub(1, 1) == "t"
                    out[#out + 1] = { id = #out + 1, k = k, x = x, y = y, s = tree and rr(1.25, 1.75) or rr(.9, 1.2), f = f, w = true, g = tree and V.forest.tree or V.forest.bush, ring = edge or nil }
                end
                gx = gx + V.forest.dx
            end
            gy = gy + V.forest.dy; row = row + 1
        end
        -- the forest north of the camp (2026-12-07, "북쪽 땅 굽기"): the same grid going on upward from the camp's top row,
        -- four rows on the land and a fifth just past its top edge; from the row above the head of the cove (capeY) they
        -- run on east over the cape. Draws of their own, after the forest's, so the forest stands where it stood.
        if wide then
            local rn = lehmer(seed + 7); local B = V.bounds
            local function rq(a, b) return a + rn() * (b - a) end
            local nrow, ny = 0, .17 - 2 * V.forest.dy
            while ny > -.8 do
                local gx = -.9 - V.forest.dx + (nrow % 2) * V.forest.dx / 2
                while gx < (ny < B.capeY and B.xCape or .74) do
                    local x, y = spot(gx, ny, rq)
                    local k = rn() < .5 and "treeB" or "treeC"
                    local edge = y < B.y0 or x < -1
                    if edge or not glade(x, y) then
                        out[#out + 1] = { id = #out + 1, k = k, x = x, y = y, s = rq(1.25, 1.75), f = rn() < .5, w = true, g = V.forest.tree, ring = edge or nil }
                    end
                    gx = gx + V.forest.dx
                end
                ny = ny - V.forest.dy; nrow = nrow + 1
            end
        end
        -- the trees round the land (V.ring): wild trees like the forest's, drawn at their own size (2.5 and 2.7: how big the
        -- two tree models are drawn, FMClient LANDMODEL). They stand outside V.bounds: nothing is built where they stood.
        if wide then
            -- one that would stand within V.forest.gap world units (a land step is 32 across, 23.5 deep) of a tree already
            -- there, of the forest or of the ring, is left out, so the trees do not grow into each other
            local gap2 = V.forest.gap * V.forest.gap
            for _, t in ipairs(V.ring) do
                local kn = 1 + (#out + t[4]) % 2; local round = kn ~= 2; local clear = true   -- the three trees in turn (the list's own kind is not used any more)
                for _, o in ipairs(out) do
                    if o.w then local dx, dy = (o.x - t[1]) * 32, (o.y - t[2]) * 23.5; if dx * dx + dy * dy < gap2 then clear = false; break end end
                end
                if clear then
                    out[#out + 1] = { id = #out + 1, k = kn == 0 and "treeA" or (kn == 1 and "treeB" or "treeC"), x = t[1], y = t[2], s = t[3] / (V.forest.tree * (kn == 0 and 2.6 or (kn == 1 and 2.5 or 2.7))), f = false, w = true, g = V.forest.tree, ring = true }
                end
            end
        end
        -- the fill trees (V.forest.fill): the widest holes first, each new one counted when the next is looked at
        if wide and F.fill then
            local B, pts, cand = V.bounds, {}, {}
            for _, o in ipairs(out) do if o.w and o.g then pts[#pts + 1] = { o.x * 32, o.y * 23.5 } end end
            local function nearest2(wx, wy, from)
                local m = 1e9
                for i = from or 1, #pts do local dx, dy = pts[i][1] - wx, pts[i][2] - wy; local d = dx * dx + dy * dy; if d < m then m = d end end
                return m
            end
            local f2 = F.fill * F.fill
            local yi = 0
            while -.8 + yi * F.dy / 4 < 1.83 do
                local y = -.8 + yi * F.dy / 4; local xi = 0
                local lim = y < .1 and (y < B.capeY and B.xCape or .74) or .78
                while -1.02 + xi * F.dx / 4 < lim do
                    local x = -1.02 + xi * F.dx / 4
                    local camp = x > -.04 - F.fillOff[1] and y > .1 - F.fillOff[2] and y < 1.04 + F.fillOff[2]
                    local road = math.abs(x - .5) < .115 and y > .95
                    if not camp and not road and zoneAt(x, y) then
                        local d = nearest2(x * 32, y * 23.5)
                        if d > f2 then cand[#cand + 1] = { x, y, d } end
                    end
                    xi = xi + 1
                end
                yi = yi + 1
            end
            table.sort(cand, function(a, b) if a[3] > b[3] then return true elseif a[3] < b[3] then return false end; if a[2] < b[2] then return true elseif a[2] > b[2] then return false end; return a[1] < b[1] end)
            local first = #pts + 1
            for _, c in ipairs(cand) do
                if nearest2(c[1] * 32, c[2] * 23.5, first) > f2 then
                    pts[#pts + 1] = { c[1] * 32, c[2] * 23.5 }
                    out[#out + 1] = { id = #out + 1, k = "treeB", x = c[1], y = c[2], s = 1, f = (#out % 2) == 0, w = true, g = V.forest.tree, fill = true,
                        ring = (c[1] < -1 or c[2] < -.71 or c[2] > 1.76) or nil }   -- (past the land's edge: one of the trees round the land)
                end
            end
        end
        -- The dressed forest (2026-11-29, the user's choice "추천 조합" of the previews in output/art/forest_preview): every wild
        -- tree of the forest and the ring gets, from draws of its own (so the trees stand where they stood):
        --   k  the zone's kind: round trees (treeB) and birches (treeD) near the camp, more pines (treeC) toward the edge
        --   s  a size by the distance from the camp: small next to it, larger out
        --   c  a shade the game draws as its own model: 1 dark, 2 as made, 3 light; a round tree may be 4 orange or 5 yellow
        -- and the forest floor gets ground cover (coverBush, coverRock, coverFern; flowers and mushrooms no more): no wild things, they block
        -- nothing and cannot be cleared; each belongs to its nearest tree (cover = that tree's id) and goes when it is cut.
        -- (later the same day the user picked the theme preview "참나무 숲과 빈터" — "이런 느낌으로 만들어줘봐" — so the forest is
        -- the oak forest now (the clearings and trails it had for a while were taken out again: "그냥 이전처럼 덮수룩하게"):
        -- wide oaks (treeE) with round trees and pines among them, young trees (treeF) at the camp's edge, no birches or
        -- autumn trees; bushes, rocks and ferns on the floor between the trees (no flowers).
        -- Cover near a tree belongs to it
        -- (cover = its id, baked into its piece, gone when it is cut); cover out of reach of any tree belongs to none: it has no g, is
        -- not baked, and the client stands it by itself (and leaves out what a building or table stands on).)
        if wide then
            local rc = lehmer(seed + 3)
            local function far(x, y)
                local dx, dy = math.max(-.04 - x, x - 1, 0) * 32, math.max(-y, y - 1.04, 0) * 23.5
                return math.min(1, math.sqrt(dx * dx + dy * dy) / 13)
            end
            local trees = {}
            for _, o in ipairs(out) do
                if o.w and o.g then
                    local d, p, q = far(o.x, o.y), rc(), rc()
                    -- 2026-12-09: groves, not an even mix: pines where one slow noise runs high (how high it must run is
                    -- the zone's lean, V.forest.pine), oaks and round trees by a second one; young trees at the camp's edge as before
                    local b1, b2 = (rc() - .5) * .3, (rc() - .5) * .3
                    local lean = F.pine[zoneAt(o.x, o.y) or ""] or .25
                    -- (every tree right beside the camp is a young one now, not every other: small trees along the camp's edge, and its edge strip stays free to build on)
                    if d < .2 and not o.ring then o.k = "treeF"
                    elseif vn(o.x, o.y, 5, 2) + b1 > 1 - lean then o.k = "treeC"
                    elseif vn(o.x, o.y, 4, 3) + b2 > .5 then o.k = "treeE"
                    else o.k = "treeB" end
                    o.s = 1.5 * (.62 + .5 * d) * (.9 + .2 * rc())
                    -- a fill tree is a small one: a young tree or a pine (both light to draw), now and then a small round tree
                    if o.fill then
                        if p < .15 then o.k = "treeB" elseif p < .15 + .25 + .5 * lean then o.k = "treeC" else o.k = "treeF" end
                        o.s = (o.k == "treeF" and 1.25 or .85) * (.9 + .2 * q)
                    end
                    o.c = (o.k == "treeB" or o.k == "treeC") and (q < .3 and 1 or (q < .7 and 2 or 3)) or 2
                    trees[#trees + 1] = o
                end
            end
            -- (no ground cover any more: 2026-11-29 user "바닥의 꽃과 작은 덤불 바위 고사리는 제거해줘": the bushes, rocks and ferns
            -- that stood between the trees were taken out; FMClient and bake_scene.ps1 still know the kinds)
        end
        return out
    end
    local lands = {}
    -- Everything that starts on the land of a single or shared camp, cleared or not (S.cut says which are gone): an array
    -- of { id (its place in the array), k (kind), x, y, s (scale), f (flipped), w (a wild tree or bush that can be cleared),
    -- g (forest things only: how much bigger it is drawn than its kind) }.
    function api.Land(S)
        if not v2(S) then return {} end
        local seed = math.floor(tonumber(S.seed) or V.landSeed)
        if not lands[seed] then lands[seed] = genLand(seed, true) end
        return lands[seed]
    end
    -- What stands in the camp to look at: the land of a wide camp; on the one-screen camp (quick, duo) only the camp's
    -- own props (tent, supplies, fire, logs, rocks, a few bushes and trees), kept off the building plots. Nothing of the
    -- one-screen camp's props takes part in the rules.
    local props = nil
    function api.Props(S)
        if v2(S) then return api.Land(S) end
        if not props then props = genLand(V.landSeed + 2, false) end
        return props
    end

    -- ---- Neighbours' zones (V.nb). The zone a land point lies in (nil: the camp itself, or outside every zone). ----
    local function nbAt(x, y)
        for _, id in ipairs(V.nbOrder) do local r = V.nb[id].r; if x >= r[1] and x < r[3] and y >= r[2] and y < r[4] then return id end end
        return nil
    end
    function api.NbAt(x, y) return nbAt(x, y) end
    -- A zone is open once its neighbour lives there. A zone in which no tree stands any more is open too: a camp saved
    -- when trees were still cut with the saw keeps the ground it cleared (its neighbour can still be welcomed, for the house).
    local function nbOpen(S, id)
        if S.nb and S.nb[id] then return true end
        local cut = S.cut or {}
        for _, o in ipairs(api.Land(S)) do if o.w and not cut[key(o.id)] and nbAt(o.x, o.y) == id then return false end end
        return true
    end
    function api.NbOpen(S, id) return nbOpen(S, id) end
    -- The first of zone z's house places that nothing built and no table stands on (a decoration is not in its way); nil
    -- when every place is taken.
    local function houseSpot(S, z)
        local f, g, t = V.nbHouse.foot, V.foot.bld, V.foot.table
        for _, h in ipairs(z.house) do
            local free = true
            for _, p in ipairs(S.placed or {}) do
                if not V.dec[p.type] and math.abs(p.x - h[1]) < f[1] + g[1] and math.abs(p.y - h[2]) < f[2] + g[2] then free = false; break end
            end
            for _, tb in ipairs(S.tables or {}) do if math.abs(tb.x - h[1]) < f[1] + t[1] and math.abs(tb.y - h[2]) < f[2] + t[2] then free = false end end
            if free then return h end
        end
        return nil
    end

    -- Can a thing of this type stand at x, y? nil when it can, otherwise the line that says why not. On the land, in its
    -- zone, off the kitchen, the workshop, the road and the peddler's place, clear of trees and the camp's props, of what
    -- is built, of tables and of the gathering spots. A decoration may stand anywhere on the land. skipId: the thing
    -- being moved (the index of the table when type is "table", otherwise the id of the placed thing).
    -- Quick and Duo (2026-11-27, user: "quick 모드에서 건설할 때 자동으로 생기는데 배치 가능하도록, 일반 모드처럼, 나무 베기는
    -- 없이"): a blueprint is put down where the player chooses on the one screen. Nothing is cleared there, so it keeps off
    -- the hall, the kitchen, the workshop, the peddler, the road, the spots, the camp's props, the tables and the other
    -- buildings. The old fixed plots all pass (FMRulesTests).
    function api.PlotOf(S, id) return (S.bpos and S.bpos[id]) or C.plots[id] end
    -- which of its places (V.block.garland.at) the garland takes: the first with no table and no building on it. A camp saved
    -- before 2026-12-25 may have one by the road; what a player puts down later keeps off it (WhyNot)
    local function garSpot(S)
        local K = V.block.garland
        local function free(p)
            for _, t in ipairs(S.tables or {}) do if math.abs(t.x - p[1]) < K.w + V.foot.table[1] and math.abs(t.y - p[2]) < K.h + V.foot.table[2] then return false end end
            for _, b in ipairs(S.placed or {}) do
                if V.bld[b.type] and math.abs(b.x - p[1]) < K.w + V.foot.bld[1] and math.abs(b.y - p[2]) < K.h + V.foot.bld[2] then return false end
            end
            return true
        end
        for i, p in ipairs(K.at) do if free(p) then return i end end
        return #K.at
    end
    local function quickWhyNot(S, t, x, y)
        if not C.blueprints[t] then return "지을 수 없어요" end
        if x < .07 or x > .93 or y < .24 or y > .95 then return "캠핑장 밖이에요" end
        if x > .25 and x < .79 and y > .47 and y < .8 then return "손님 자리예요" end
        if math.abs(x - .5) < .17 and math.abs(y - .34) < .14 then return "조리대 자리예요" end
        if (math.abs(x - .5) < .12 and y < .27) or (math.abs(x - .5) < .06 and y > .88) then return "손님이 오는 길이에요" end
        local wk = C.plots.workshop
        if math.abs(x - wk.x) < .13 and math.abs(y - wk.y - .02) < .14 then return "목공소 자리예요" end
        if math.abs(x - C.peddler.x) < .1 and math.abs(y - C.peddler.y) < .1 then return "행상 자리예요" end
        for _, s in ipairs(C.spots) do
            if not s.need and math.abs(s.x - x) < .07 and math.abs(s.y - y) < .1 then return "채집 지점 자리예요" end
        end
        for _, o in ipairs(api.Props(S)) do
            if o.k ~= "tent" and not o.gone and math.abs(o.x - x) < .06 and math.abs(o.y - y) < .065 then return "바위나 나무가 있어요" end
        end
        for id in pairs(C.blueprints) do
            if id ~= t and S.builds[id] then local p = api.PlotOf(S, id); if math.abs(p.x - x) < .12 and math.abs(p.y - y) < .13 then return "다른 시설과 너무 가까워요" end end
        end
        for _, tb in ipairs(S.tables) do if math.abs(tb.x - x) < .1 and math.abs(tb.y - y) < .1 then return "테이블과 너무 가까워요" end end
        return nil
    end
    function api.WhyNot(S, t, x, y, skipId)
        if not v2(S) then return quickWhyNot(S, t, x, y) end
        local B = V.bounds
        if x < B.x0 or y < B.y0 or y > B.y1 or x > (y < B.capeY and B.xCape or (y < B.northY and B.xNorth or B.x1)) then return "땅 밖이에요" end
        -- a zone whose neighbour has not moved in is not the camp's ground yet: nothing is put there, a decoration neither
        local zid = nbAt(x, y)
        if zid and not nbOpen(S, zid) then return V.nb[zid].who .. " 이웃이 정착하면 열리는 땅이에요" end
        if V.dec[t] then return nil end
        local tab = t == "table"
        local def = tab and V.tableDef or V.bld[t]
        if not def then return "지을 수 없어요" end
        local f = tab and V.foot.table or V.foot.bld
        if api.ZoneAt(x, y) ~= def.zone then return def.name .. "은(는) " .. V.zones.names[def.zone] .. "에만 지을 수 있어요" end
        local K = V.block
        if math.abs(x - K.counter.x) < K.counter.w + f[1] and math.abs(y - K.counter.y) < K.counter.h + f[2] then return "조리대 자리예요" end
        if math.abs(x - K.workshop.x) < K.workshop.w + f[1] and math.abs(y - K.workshop.y) < K.workshop.h + f[2] then return "목공소 자리예요" end
        if math.abs(x - K.road.x) < K.road.w + f[1] and y > K.road.y0 then return "손님이 오는 길이에요" end
        if api.Peddler(S) and math.abs(x - K.peddler.x) < K.peddler.w + f[1] and math.abs(y - K.peddler.y) < K.peddler.h + f[2] then return "행상 자리예요" end
        for _, h in pairs(S.nb or {}) do
            if type(h) == "table" and math.abs(x - h.x) < f[1] + V.nbHouse.foot[1] and math.abs(y - h.y) < f[2] + V.nbHouse.foot[2] then return "이웃의 집이에요" end
        end
        local cut = S.cut or {}
        for _, o in ipairs(api.Land(S)) do
            -- ground cover blocks nothing (its tree does, while it stands)
            local r = o.cover and 0 or (V.landR[o.k] or .03) * o.s * (1 + ((o.g or 1) - 1) * .6)
            local lf = V.landFoot
            if r > 0 and not o.gone and math.abs(o.x - x) < r + f[1] * lf[1] and math.abs(o.y - .02 - y) < f[2] * lf[2] + lf[3] and not cut[key(o.id)] then
                return o.w and "나무가 있어요" or "다른 물건이 있어요"
            end
        end
        -- a ground tile (path, sand, grass, flowers) is under everything: a building or a table may stand on it
        -- (2026-11-24 user: "꾸미기 바닥이랑은 겹쳐도 배치 가능해야 함")
        for _, p in ipairs(S.placed or {}) do
            local pd = V.dec[p.type]
            if (tab or p.id ~= skipId) and not (pd and pd.ground) then
                local g = pd and V.foot.dec or V.foot.bld
                if math.abs(p.x - x) < f[1] + g[1] and math.abs(p.y - y) < f[2] + g[2] then return "다른 것과 겹쳐요" end
            end
        end
        local g = V.foot.table
        for i, tb in ipairs(S.tables) do
            if not (tab and i == skipId) and math.abs(tb.x - x) < f[1] + g[1] + .01 and math.abs(tb.y - y) < f[2] + g[2] + .01 then return "테이블과 겹쳐요" end
        end
        if K.fire and math.abs(x - K.fire.x) < K.fire.w + f[1] and math.abs(y - K.fire.y) < K.fire.h + f[2] then return "캠프파이어 자리예요" end
        local ga = K.garland.at[S.garAt or 1]
        if math.abs(x - ga[1]) < K.garland.w + f[1] and math.abs(y - ga[2]) < K.garland.h + f[2] then return "가랜드 자리예요" end
        for _, s in ipairs(V.spots) do
            if s.node and math.abs(s.x - x) < K.spot.w + f[1] * V.landFoot[1] and math.abs(s.y - y) < K.spot.h + f[2] * V.landFoot[2] then return "채집 지점이에요" end
        end
        return nil
    end

    -- The peddler's goods of today: rice, then four of what the best rating has opened, shuffled by the day (the same day
    -- shows the same four). Each row is { key, name, cost, qty, rep, note, left (what is still for sale today), dec }.
    local function pedToday(S)
        local d, I = S.day, V.ped.items
        local food = V.ped.food[d % 3 + 1]
        local veg = ((S.repBest or 0) >= V.ped.vegRep.mush and d % 4 < 2) and "mush" or "carrot"
        local tool = C.toolOrder[d % 3 + 1]
        local open = {}
        local function add(id, rep) if (rep or I[id].rep) <= (S.repBest or 0) then open[#open + 1] = id end end
        for _, id in ipairs(V.ped.order) do add(id, id == "veg" and V.ped.vegRep[veg] or nil) end
        for _, id in ipairs(V.decOrder) do if V.dec[id].ped and not locked(S, id) then add(id) end end
        local rn = lehmer(d * 9301 + 49297)
        for i = #open, 2, -1 do local j = math.floor(rn() * i) + 1; open[i], open[j] = open[j], open[i] end
        local keys = { "rice" }
        for i = 1, math.min(V.ped.show, #open) do keys[#keys + 1] = open[i] end
        return keys, food, veg, tool
    end
    -- S.ped holds today's goods for the client (keys, food, veg, tool), what was bought of each (b) and how many
    -- ingredients were sold to the peddler today (sold); it is drawn again when the day or the best rating changes
    local function pedSync(S)
        local p = S.ped
        if p.day ~= S.day then p.b = {}; p.keys = nil; p.sold = nil end
        if p.keys and p.day == S.day and p.rb == S.repBest then return false end
        p.day = S.day; p.rb = S.repBest; p.keys, p.food, p.veg, p.tool = pedToday(S)
        return true
    end
    function api.PedList(S)
        if not v2(S) then return {} end
        pedSync(S)
        local list = {}
        for _, id in ipairs(S.ped.keys) do
            local o = id == "rice" and V.ped.rice or V.ped.items[id]
            local name = o.name
            if id == "food" then name = name .. C.itemName[S.ped.food] elseif id == "veg" then name = name .. C.itemName[S.ped.veg] elseif id == "sturdy" then name = name .. C.tools[S.ped.tool].name end
            list[#list + 1] = { key = id, name = name, cost = o.cost, qty = o.qty, rep = id == "veg" and V.ped.vegRep[S.ped.veg] or o.rep, note = o.note, dec = o.dec, left = o.qty - (S.ped.b[id] or 0) }
        end
        return list
    end

    -- What the peddler pays for one ingredient: buyRate of its own price of one (wood and stone come in bundles of two),
    -- whole coins. Always less than that price, whatever the tables say: nothing bought here is sold back with a gain.
    -- 0: not taken; nil: no ingredient.
    function api.SellPrice(k)
        local I = V.ped.items
        local one = ({ rice = V.ped.rice.cost, fish = I.food.cost, clam = I.food.cost, herb = I.food.cost, carrot = I.veg.cost, mush = I.veg.cost,
            wood = I.woodp.cost / 2, stone = I.stonep.cost / 2 })[k]
        return one and math.max(0, math.min(math.floor(one * V.ped.buyRate + 1e-9), math.ceil(one) - 1))
    end
    function api.SellLeft(S) pedSync(S); return math.max(0, V.ped.buyQty - (S.ped.sold or 0)) end

    -- First-run guide (prototype 2026-11-13): one goal at a time, in this order. While it runs, seated guests do not
    -- lose patience, so there is time to gather wood and stone and mend the workshop. The client holds the wording.
    local tutSteps = {
        function(S) return S.did.clam end, function(S) return S.did.open end, function(S) return S.did.cook end,
        function(S) return S.did.serve end, function(S) return S.did.clean end, function(S) return S.did.close end,
        function(S) return S.had.spear end,
        function(S) return S.did.fish end,
        function(S) return S.builds.workshop or (S.inv.wood >= C.fix.wood and S.inv.stone >= C.fix.stone) end,
        function(S) return S.builds.workshop end, function(S) return #S.tables > 1 end }
    C.tutSteps = #tutSteps
    -- While the guide runs only its own step can be done (2026-11-14). tutAllow lists, per step, what is let through as
    -- "kind" or "kind:id"; the client greys out the rest with the same list. Each spot is gathered once in the guide
    -- (S.gdone) and that one try gives at least guideMin (the workshop's repair), so no step can run short. The dish
    -- served in the guide pays guidePay whatever its mark: exactly what the guide then asks to be bought.
    C.tutAllow = { { "gather:clam" }, { "open" }, { "cook" }, { "serve" }, { "clean" }, { "close" }, { "gather:fish", "tool:spear" },
        { "gather:fish", "tool:spear" }, { "gather:wood", "gather:stone", "tool:axe", "tool:pick" }, { "workshop" }, { "workshop" } }
    C.guideMin = { wood = C.fix.wood, stone = C.fix.stone }
    C.guidePay = C.tools.spear.cost + C.tools.axe.cost + C.tools.pick.cost + C.tableCost[2]
    C.guideSay = "지금은 가이드를 먼저 따라 주세요 · 건너뛰기를 누르면 자유롭게 할 수 있어요"
    C.dayUses = {}
    for k, n in pairs(C.nodeMax) do C.dayUses[k] = n + C.dayExtra end
    -- The V2 guide (2026-11-29, in the order of the first guide): clams, one night, then the axe and the pick bought with
    -- what the night paid, wood and stone, the workshop mended by its game and a second table put down from it. Its
    -- wording and what each step lets through are in C.v2.
    local tutV2 = {
        function(S) return S.did.clam end, function(S) return S.did.open end, function(S) return S.did.cook end,
        function(S) return S.did.serve end, function(S) return S.did.clean end, function(S) return S.did.close end,
        function(S) return S.builds.workshop or (S.had.axe and S.had.pick) end,
        function(S) return S.builds.workshop or (S.inv.wood >= V.fix.wood and S.inv.stone >= V.fix.stone) end,
        function(S) return S.builds.workshop end, function(S) return #S.tables > 1 end }
    -- a room of two has a guide of its own (V.co): the night of the single guide, then the second table
    local tutCo = { tutV2[1], tutV2[2], tutV2[3], tutV2[4], tutV2[5], tutV2[6], tutV2[10] }
    local function coGuide(S) return v2(S) and S.gm == "multi" end
    local function tutOf(S) if coGuide(S) then return tutCo end; return v2(S) and tutV2 or tutSteps end
    function api.TutSteps(S) return #tutOf(S) end
    function api.UsesLeft(S, node)
        if v2(S) then return api.DayCap(S, node) - (S.used[node] or 0) end
        return C.dayUses[node] - (S.used[node] or 0)
    end
    function api.GuidePass(S, kind, id)
        if S.tut >= #tutOf(S) then return true end
        if kind == "gather" and S.gdone[id] then return false end
        for _, a in ipairs((coGuide(S) and V.co.tutAllow or (v2(S) and V.tutAllow or C.tutAllow))[S.tut + 1]) do if a == kind or a == kind .. ":" .. tostring(id) then return true end end
        return false
    end
    -- V2: the tools are bought with the gold the guide's night paid (2026-11-29); skipping keeps the gold and the tools
    -- so far (SkipGuide)
    local function advanceTut(S)
        local moved, steps = false, tutOf(S)
        while S.tut < #steps and steps[S.tut + 1](S) do S.tut = S.tut + 1; moved = true end
        if moved and S.tut >= #steps then S.say = coGuide(S) and V.co.tutEnd or v2(S) and V.tutEnd or "가이드 끝! 이제 이웃이 찾아오는 캠핑장을 만들어 보세요" end
        return moved
    end
    function api.TutOn(S) return S.tut < #tutOf(S) end

    function api.ToolMax(S, tool)
        if v2(S) then local u = V.toolU[tool] or { n = V.toolUses, up = V.toolUsesUp }; return has(S, "smithy") and u.up or u.n end
        return S.tier[tool] and C.toolUsesUp or C.toolUses
    end
    -- Cheat flags (test tools, see handlers.Cheat below) live in S.cheat; a camp nobody cheated in has none.
    local function flag(S, key) return S.cheat ~= nil and S.cheat[key] == true end
    function api.Peddler(S) return flag(S, "peddler") or (v2(S) and has(S, "dock")) or S.day % 2 == 0 end
    function api.TableCount(S) return #S.tables end
    function api.TableCap(S) return math.min(C.tableMax, S.star + 1) + ((v2(S) and has(S, "deck")) and 1 or 0) end
    function api.TableBusy(S, i) for _, g in ipairs(S.guests) do if g.table == i then return true end end; return false end
    function api.FreeTables(S)
        local n = 0
        for i, t in ipairs(S.tables) do if not t.dirty and not api.TableBusy(S, i) then n = n + 1 end end
        return n
    end
    function api.DirtyTables(S) local n = 0; for _, t in ipairs(S.tables) do if t.dirty then n = n + 1 end end; return n end
    function api.Snap(x, y)
        local g = C.grid
        local c = clamp(math.floor((x - g.x0) / g.dx + .5), 0, g.cols - 1)
        local r = clamp(math.floor((y - g.y0) / g.dy + .5), 0, g.rows - 1)
        return g.x0 + c * g.dx, g.y0 + r * g.dy
    end
    -- two tables may not share a cell, sit side by side in one row, or stand right behind each other
    function api.PlaceOk(S, x, y, skip)
        for i, t in ipairs(S.tables) do
            if i ~= skip then
                local dx, dy = math.abs(t.x - x), math.abs(t.y - y)
                if (dx < .125 and dy < .09) or (dx < .06 and dy < .19) then return false end
            end
        end
        return true
    end
    function api.NodeOpen(S, node)
        if v2(S) then return V.nodeMax[node] ~= nil end
        local need = C.nodeNeed[node]; return need == nil or S.builds[need] == true
    end
    function api.Goal(S) if v2(S) then return nil end; for _, g in ipairs(C.stars) do if g.star == S.star + 1 then return g end end end
    -- V2: the star's dish must have been served once with a mark of g.q or more (S.topq), not twice whatever the mark
    function api.CanClaim(S)
        local g = api.Goal(S)
        if g == nil or S.rep < g.rep or S.best < g.shift or S.open then return false end
        if g.q then return ((S.topq or {})[g.dish] or 0) >= g.q end
        return (S.served[g.dish] or 0) >= g.serve
    end
    function api.CanCook(S)
        if not S.open then return false end
        if not S.closing then return true end
        for _, g in ipairs(S.guests) do if g.state == "sit" or g.state == "walk" then return true end end
        return false
    end
    -- times: how many sets of ingredients (2 for a special plate)
    function api.CanMake(S, recipe, times)
        local r = RC(S)[recipe]; if not r then return false end
        for k, n in pairs(r.needs) do if (S.inv[k] or 0) < n * (times or 1) then return false end end
        return true
    end
    -- guests only order dishes whose ingredients can be gathered yet: fish needs the spear bought once, carrots the
    -- garden, mushrooms the log
    function api.CanOrder(S, recipe)
        for k in pairs(C.recipes[recipe].needs) do
            if k == "fish" and not S.had.spear then return false end
            if k == "carrot" and not S.builds.garden then return false end
            if k == "mush" and not S.builds.mushlog then return false end
        end
        return true
    end
    -- What guests may order now (user request 2026-11-22): only dishes the camp can still serve. A dish counts when a
    -- plate of it (on the counter or in the pan) is not yet claimed by a waiting order, or when the ingredients left over
    -- after every waiting order without a plate is set aside still make one. An empty menu means no guest comes and
    -- the shift closes itself (Tick).
    function api.Menu(S)
        local want, ready, free, rc = {}, {}, {}, RC(S)
        for _, g in ipairs(S.guests) do if (g.state == "walk" or g.state == "sit") and not g.coming then want[g.dish] = (want[g.dish] or 0) + 1 end end
        for _, p in ipairs(S.plates) do ready[p.dish] = (ready[p.dish] or 0) + 1 end
        -- the dish in the pan: a name in quick, { dish, n } in V2 (n = 2 with the oven)
        if type(S.cooking) == "table" then ready[S.cooking.dish] = (ready[S.cooking.dish] or 0) + S.cooking.n
        elseif S.cooking then ready[S.cooking] = (ready[S.cooking] or 0) + 1 end
        for _, k in ipairs(C.items) do free[k] = S.inv[k] or 0 end
        for id, n in pairs(want) do
            local short = n - (ready[id] or 0)
            if short > 0 then for k, m in pairs(rc[id].needs) do free[k] = free[k] - m * short end end
        end
        local menu = {}
        for _, id in ipairs(C.recipeOrder) do
            local r = rc[id]
            if r.star <= S.star then
                local ok = (ready[id] or 0) > (want[id] or 0)
                if not ok then
                    ok = true
                    for k, m in pairs(r.needs) do if free[k] < m then ok = false; break end end
                end
                if ok then menu[#menu + 1] = id end
            end
        end
        return menu
    end
    -- what a served dish does to the rating: a good one raises it, a poor one lowers it
    function api.RepOf(q) for i = 1, #V.repAt do if q >= V.repAt[i] then return V.repBy[i] end end; return V.repBy[#V.repAt + 1] end
    function api.TipRate(S, q)
        local base = 0
        for i = 1, #V.tipAt do if q >= V.tipAt[i] then base = V.tipBy[i]; break end end
        return base + (v2(S) and api.TipBonus(S) or (S.builds.campfire and V.tipCampfire or 0))
    end
    function api.GatherAmount(S, node, score, hits, duo)
        local g = C.gather[node]; local tool = C.toolOf[node]
        local n = g.per == "hit" and math.max(1, math.min(g.max or 3, hits or 0)) or (g.n + (score >= C.gatherGood and 1 or (score < C.gatherPoor and -1 or 0)))
        -- V2: no sturdier tools; today's big basket adds one, and a guide try gives at least what the guide needs next
        if v2(S) then return math.max(api.TutOn(S) and (V.guideMin[node] or 1) or 0, n + (duo and 1 or 0) + (S.basket == S.day and 1 or 0)) end
        return n + (duo and 1 or 0) + ((tool and S.tier[tool]) and 1 or 0)
    end

    -- what the wide-land rules keep in the state, on top of the fixed-map state
    local function widen(S)
        S.nodes = {}; for k, n in pairs(V.nodeMax) do S.nodes[k] = n end
        S.placed = {}; S.seq = 0; S.repBest = S.rep or 0; S.cut = {}; S.nb = {}; S.gone = {}; S.boost = {}; S.basket = 0; S.tot = { left = 0, earned = 0, gathered = 0 }
        S.ped = { day = 0, b = {} }; S.topq = S.topq or {}; S.ordered = S.ordered or {}
        S.seed = V.landSeed   -- every camp has the same forest (2026-11-23): its trees are drawn as a few ready-made pieces of forest, not one by one
    end
    -- gm: the mode of the camp, "single" (anything else counts as single) or "multi"; "quick" is the old fixed-map camp of
    -- the rule tests (see the header). ext = true: a camp whose ending counts as seen, so everything can be built from
    -- day 1 (tests and the test Scenes).
    function api.New(gm, ext)
        local S = { v = 2, day = 1, coins = 0, open = false, closing = false, star = 1, rep = 0, served = {}, best = 0, shift = 0, guestsToday = 0, ended = false,
            inv = {}, regen = {}, builds = {}, tools = { spear = 0, axe = 0, pick = 0 }, tier = {}, had = {}, nodes = {}, plates = {}, guests = {},
            tables = { { x = C.tableStart[1].x, y = C.tableStart[1].y } }, did = {}, tut = 0,
            left = 0, now = 0, lastSpawn = 0, serial = 0, rev = 0,
            -- used: uses of each spot today; gdone: spots already gathered in the guide; gcoins: gold the guide gave
            used = {}, gdone = {}, riceToday = 0, gcoins = 0 }
        S.gm = (gm == "multi" or gm == "quick") and gm or "single"
        for _, k in ipairs(C.items) do S.inv[k] = 0 end
        for k, n in pairs(C.nodeMax) do S.nodes[k] = n end
        if v2(S) then
            -- V2 state (see the header): carrots and mushrooms have no spot of their own, and the forest is drawn from seed.
            -- A Single camp starts with no tools: its guide has them bought with what its night paid. A room of two (its
            -- guide buys nothing) and a camp that starts past its ending (ext: tests and test Scenes) have the three tools
            -- from day 1.
            local kit = S.gm == "multi" or ext == true
            S.tools = {}; S.had = {}
            for _, t in ipairs(C.toolOrder) do S.tools[t] = kit and V.toolU[t].n or 0; S.had[t] = kit end
            widen(S)
            if ext == true then S.ext = true end
            -- a room of two starts with its workshop mended; its guide is the co-op one (V.co, 2026-12-01)
            if S.gm == "multi" then S.builds.workshop = true end
        end
        return S
    end

    -- ---- The saved camp (2026-12-02, main screen 새 게임 · 이어하기 · 같이하기). One camp per player is kept between
    -- sessions (FMServer, DataStore "hf_camp_v1"); 같이하기 opens the room owner's saved camp to a friend.
    -- Convert: the same camp played alone ("single") or by two ("multi"). Only the guide differs between the two: a camp
    -- still in its guide moves to the other guide's step of the same night (the first six steps are shared), and a room
    -- of two gets what a new room of two starts with (the three tools, the workshop mended), because its guide buys nothing.
    function api.Convert(S, gm)
        gm = gm == "multi" and "multi" or "single"
        if not v2(S) or S.gm == gm then return S end
        local done = S.tut >= #tutOf(S)
        S.gm = gm
        if done then S.tut = #tutOf(S)
        else
            S.tut = math.min(S.tut, 6)
            if gm == "multi" then
                for _, t in ipairs({ "spear", "axe", "pick" }) do if not S.had[t] then S.tools[t] = V.toolU[t].n; S.had[t] = true end end
                S.builds.workshop = true
            end
            local say = S.say; advanceTut(S); S.say = say
        end
        S.rev = (S.rev or 0) + 1
        return S
    end
    -- Restore: a camp read back from its saved text (json; whole numbers already made integers). Guests and open panels
    -- are not kept (as the cheat window's 불러오기); a field the rules have gained since the save takes a new camp's value.
    -- nil when the text is not a camp of these rules.
    function api.Restore(S, gm)
        if type(S) ~= "table" or S.v ~= 2 or type(S.inv) ~= "table" or type(S.tables) ~= "table" or type(S.tut) ~= "number" or type(S.day) ~= "number" then return nil end
        if S.gm ~= "multi" then S.gm = "single" end
        local base = api.New(S.gm, S.ext == true)
        for k, v in pairs(base) do if S[k] == nil then S[k] = v end end
        for _, k in ipairs({ "inv", "nodes", "tools", "had" }) do
            if type(S[k]) ~= "table" then S[k] = base[k] else for name, v in pairs(base[k]) do if S[k][name] == nil then S[k][name] = v end end end
        end
        -- 2026-12-24 (QA): what the guests held is kept. A plate on its way goes back on the counter, the pay of a guest
        -- who was eating waits on the table, and a guest not served yet is not counted (another one comes)
        for _, g in ipairs(type(S.guests) == "table" and S.guests or {}) do
            if type(g.plate) == "table" then S.plates[#S.plates + 1] = g.plate end
            if g.state == "eat" and type(g.due) == "table" and S.tables[g.table] then S.tables[g.table].dirty = g.due end
            if g.state == "walk" or g.state == "sit" then S.guestsToday = math.max(0, S.guestsToday - 1) end
        end
        S.guests = {}; S.say = nil; S.ui = nil; S.gathering = nil; S.cooking = nil; S.building = nil
        -- what a neighbour was cooking goes back to the store (S.job, its work is not kept)
        for _, j in pairs(type(S.job) == "table" and S.job or {}) do
            local r = type(j) == "table" and j.dish and V.recipes[j.dish]
            if r then for k, n in pairs(r.needs) do S.inv[k] = (S.inv[k] or 0) + n end end
        end
        S.job = nil
        S.rev = (S.rev or 0) + 1
        return api.Convert(S, gm or S.gm)
    end
    -- The saved text goes into the store in pieces (one value's size limit is not documented): a head
    -- "2|slot|pieces|bytes|sum" and the pieces. SavePack cuts, SaveHead reads a head, SaveJoin puts the pieces together
    -- and checks them against the head (nil when something is missing or changed).
    local function sumOf(text)
        local s = 0
        for i = 1, #text do s = (s * 31 + text:byte(i)) % 2147483647 end
        return s
    end
    function api.SavePack(text, slot, chunk)
        local parts, i, n = {}, 1, #text
        chunk = math.max(1, math.floor(chunk or 6000))
        while i <= n do parts[#parts + 1] = text:sub(i, i + chunk - 1); i = i + chunk end
        return table.concat({ "2", tostring(slot), tostring(#parts), tostring(n), tostring(sumOf(text)) }, "|"), parts
    end
    function api.SaveHead(head)
        if type(head) ~= "string" then return nil end
        local slot, n, bytes, sum = head:match("^2|(%d+)|(%d+)|(%d+)|(%d+)$")
        if not slot then return nil end
        return { slot = math.tointeger(tonumber(slot)), n = math.tointeger(tonumber(n)), bytes = math.tointeger(tonumber(bytes)), sum = math.tointeger(tonumber(sum)) }
    end
    function api.SaveJoin(head, parts)
        local h = type(head) == "table" and head or api.SaveHead(head)
        if not h or type(parts) ~= "table" then return nil end
        for i = 1, h.n do if type(parts[i]) ~= "string" then return nil end end
        local text = table.concat(parts, "", 1, h.n)
        if #text ~= h.bytes or sumOf(text) ~= h.sum or h.bytes == 0 then return nil end
        return text
    end

    -- nil when nothing can be ordered (see api.Menu)
    local function pickDish(S)
        local open, top = api.Menu(S), 0
        if #open == 0 then return nil end
        local rc, topW = RC(S), 2.2
        if v2(S) then
            -- V2: the orders of a night are spread evenly. The next one is drawn only from the dishes ordered least so far
            -- tonight (S.ordered); among those the weights decide (the menu sign makes the newest dish count for more).
            local cnt, least, few = S.ordered, nil, {}
            for _, id in ipairs(open) do least = math.min(least or (cnt[id] or 0), cnt[id] or 0) end
            for _, id in ipairs(open) do if (cnt[id] or 0) == least then few[#few + 1] = id end end
            open = few
            if has(S, "sign") then topW = V.signWeight end
        end
        for _, id in ipairs(open) do top = math.max(top, rc[id].star) end
        local total, weights = 0, {}
        for i, id in ipairs(open) do
            local w = (rc[id].star == top and topW or 1) * ((id == "soup" and #open > 1 and (S.day > 1 or S.star > 1)) and .25 or 1)
            weights[i] = w; total = total + w
        end
        local roll = rnd() * total
        for i, id in ipairs(open) do roll = roll - weights[i]; if roll <= 0 then return id end end
        return open[1]
    end
    local function spawnGuest(S, party)
        local free
        for i, t in ipairs(S.tables) do
            if not t.dirty and not api.TableBusy(S, i) then free = i; break end
        end
        if not free then return false end
        local dish = pickDish(S)
        if not dish then return false end
        local kinds = math.min(3, S.star)
        local kind = C.guestTypes[math.floor(rnd() * kinds) + 1] or C.guestTypes[1]
        local t = S.tables[free]; local sx, sy, wait, speed = .36 + (free - 1) * .07, 1.06, C.wait, C.guestSpeed
        -- V2: guests stroll in from the far end of the road, and wait longer with benches and tea
        if v2(S) then sx, sy, wait, speed = V.guestX + (free - 1) * .015, V.guestY, api.WaitNow(S), V.guestIn; S.ordered[dish] = (S.ordered[dish] or 0) + 1 end
        local dx, dy = t.x - sx, (t.y - .085 - sy) * ASPECT
        S.serial = S.serial + 1
        if party then wait = wait + V.peak.wait end
        S.guests[#S.guests + 1] = { id = S.serial, type = kind, table = free, dish = dish, state = "walk", wait = wait, wait0 = wait, t = 0,
            walk = math.sqrt(dx * dx + dy * dy) / speed, sx = sx, sy = sy, party = party }
        S.guestsToday = S.guestsToday + 1
        return true
    end
    -- V2: what can be built opens by the best rating reached, one thing at a time; a rating lost later closes nothing
    -- again. Also keeps today's peddler goods in step. True when something changed.
    local function syncV2(S)
        local changed = false
        -- 2026-12-14 (user: "별점을 없애줘", "앞으로 밸런스는 이웃을 구매를 기점으로 한다"): the star rank is gone. What it
        -- opened (dishes, the table limit, the kinds of guests, the minigames' difficulty) follows the neighbours: S.star
        -- is the camp's stage now, 1 with no neighbour and one more for each neighbour living here, 5 at most. It is
        -- never claimed (api.Goal is nil here, so CanClaim and Claim refuse). S.stageFix: the cheat's fixed stage.
        local stage = S.stageFix
        if not stage then stage = 1; for _ in pairs(S.nb or {}) do stage = stage + 1 end; stage = math.min(5, stage) end
        if S.star ~= stage then S.star = stage; changed = true end
        -- a camp saved before 2026-12-07 may still hold the clearing saw: what was left of it comes back as coins, once
        if S.saw then
            if S.saw > 0 then local back = S.saw * V.sawBack; S.coins = S.coins + back; S.say = "나무 베기가 없어졌어요 · 쓰지 않은 톱 값 " .. back .. " G를 돌려받았어요" end
            S.saw = nil; S.hit = nil; changed = true
        end
        -- a zone whose neighbour lives there has no tree: when the land's trees change (2026-12-07: the north forest and
        -- a new ring were added, so the ring's ids moved) a saved camp's settled zones are cleared again
        if S.nb and next(S.nb) and S.landV ~= V.landV then
            S.cut = S.cut or {}
            for _, o in ipairs(api.Land(S)) do if o.w then local z = nbAt(o.x, o.y); if z and S.nb[z] then S.cut[key(o.id)] = true end end end
            S.landV = V.landV; changed = true
        end
        -- a camp saved before the houses' places changed (houseV; 2026-12-12 they moved to the camp side of their zones):
        -- every house goes to the first of its new places that is free, once; one with no free place stays where it was
        if S.nb and next(S.nb) and S.houseV ~= V.houseV then
            for id, h in pairs(S.nb) do
                local at = type(h) == "table" and V.nb[id] and houseSpot(S, V.nb[id])
                if at then h.x = at[1]; h.y = at[2] end
            end
            S.houseV = V.houseV; changed = true
        end
        local ga = garSpot(S); if S.garAt ~= ga then S.garAt = ga; changed = true end
        if S.rep > S.repBest then
            local was, names = S.repBest, {}
            S.repBest = S.rep; changed = true
            for _, id in ipairs(V.bldOrder) do local d = V.bld[id]; if d.rep > was and d.rep <= S.repBest then names[#names + 1] = d.name end end
            for _, id in ipairs(V.decOrder) do local d = V.dec[id]; if d.rep > was and d.rep <= S.repBest then names[#names + 1] = d.name end end
            if #names > 0 then S.say = "평점 " .. S.repBest .. " · 새로 열렸어요: " .. table.concat(names, ", ") end
        end
        if pedSync(S) then changed = true end
        return changed
    end
    local function findGuest(S, id) for _, g in ipairs(S.guests) do if g.id == id then return g end end end
    local function plateIndex(S, dish) for i, p in ipairs(S.plates) do if p.dish == dish then return i end end end

    -- The guide can always go on (2026-12-24, QA): its one try, its ingredients and its one guest are used up when a
    -- step begins, so a step cut short (the app was closed, the friend left) is given back here. S.gathering and
    -- S.cooking hold any player's open panel while the clock runs (FMServer withSlots).
    local function mendGuide(S)
        local changed = false
        if not S.gathering then
            for _, node in ipairs(V.nodeOrder) do
                if S.gdone[node] and not S.did[node] then
                    S.gdone[node] = nil; S.nodes[node] = math.min(api.SpotMax(S, node), S.nodes[node] + 1)
                    S.used[node] = math.max(0, (S.used[node] or 0) - 1)
                    local tool = C.toolOf[node]; if tool and S.tools[tool] <= 0 then S.tools[tool] = 1 end
                    changed = true
                end
            end
        end
        if not S.open or S.closing then return changed end
        if not S.did.serve then
            if #S.guests == 0 and S.guestsToday >= V.guideGuests then S.guestsToday = 0; changed = true end
            local coming = false
            for _, g in ipairs(S.guests) do if g.coming then coming = true end end
            local r = V.recipes.soup
            if S.did.clam and not S.cooking and not coming and #S.plates == 0 and #S.guests == 0 and #api.Menu(S) == 0 or
                (S.guests[1] and not S.cooking and not coming and #S.plates == 0 and not api.CanMake(S, S.guests[1].dish)) then
                if S.guests[1] then r = V.recipes[S.guests[1].dish] end
                for k, n in pairs(r.needs) do S.inv[k] = math.max(S.inv[k], n) end
                changed = true
            end
        elseif not S.did.clean and #S.guests == 0 and api.DirtyTables(S) == 0 then
            S.tables[1].dirty = { pay = V.guidePay, dish = "soup", sale = V.recipes.soup.price, guide = true }; changed = true
        end
        return changed
    end

    -- Advances the clock. Returns true when something other than a running timer changed (the server then sends a
    -- snapshot at once); timers alone are sent on the server's regular beat.
    local handlers = {}
    -- ---- the neighbours' work (V.help, 2026-12-24) ----
    -- S.job[zone] = { s, t, w, d, x, y, fx, fy, ... }: on its way for w seconds, then at the place (x, y; facing fx, fy) for d;
    -- s is a number of its own for every place it goes to (the clients draw the way there: FMClient A.workTick).
    -- S.helped[zone]: how often today; S.jobAt[zone]: not before this S.now
    local function helpWay(S, x0, y0, x1, y1) return math.sqrt(((x1 - x0) * 32) ^ 2 + ((y1 - y0) * 23.5) ^ 2) / V.helpAt.speed end
    local function helpGo(S, id, j, x, y, fx, fy, d, x0, y0)
        local h = S.nb[id]; S.jobN = (S.jobN or 0) + 1
        j.s = S.jobN; j.t = 0; j.x, j.y, j.fx, j.fy = x, y, fx, fy; j.d = d; j.w = helpWay(S, x0 or h.x, y0 or h.y, x, y); return j
    end
    -- where a gatherer goes: its spot's building, the spot itself, or the field beside its own house
    function api.HelpSite(S, id, item)
        for _, p in ipairs(S.placed or {}) do local b = V.bld[p.type]; if b and b.node == item then return p.x, p.y end end
        for _, s in ipairs(V.spots) do if s.node == item then return s.x, s.y end end
        local h = S.nb[id]; local f = h.x < .44 and -1 or 1
        return h.x + f * .15, h.y + .02
    end
    -- the work is over without its end: what it had taken goes back
    local function helpDrop(S, id)
        local j = S.job[id]; S.job[id] = nil
        if j.dish then for k, n in pairs(V.recipes[j.dish].needs) do S.inv[k] = S.inv[k] + n end end
        if j.got then local g = findGuest(S, j.gid); if g and g.coming and g.plate then S.plates[#S.plates + 1] = g.plate; g.plate = nil; g.coming = false; g.come = nil end end
    end
    local function helpDone(S, id, say)
        S.job[id] = nil; S.helped[id] = (S.helped[id] or 0) + 1; S.jobAt[id] = S.now + V.help[id].rest
        S.helpLine = S.helpLine or {}; S.helpLine[id] = say   -- (each client says it when nothing covers the camp: FMClient A.workTick)
    end
    local STARTS = {}
    function STARTS.gather(S, id, z)
        local item = z.items[((S.helped[id] or 0) % #z.items) + 1]; local x, y = api.HelpSite(S, id, item)
        return helpGo(S, id, { item = item }, x - .035, y + .035, x, y, z.work)
    end
    -- two orders or more without a plate: the one of the guest with the most time left (the player takes the urgent one)
    function STARTS.cook(S, id, z)
        local ready = {}; for _, p in ipairs(S.plates) do ready[p.dish] = (ready[p.dish] or 0) + 1 end
        local pan = type(S.cooking) == "table" and S.cooking or nil; if pan then ready[pan.dish] = (ready[pan.dish] or 0) + pan.n end
        local list = {}
        for _, g in ipairs(S.guests) do if g.state == "sit" and not g.coming then
            if (ready[g.dish] or 0) > 0 then ready[g.dish] = ready[g.dish] - 1 else list[#list + 1] = g end end end
        if #list < 2 then return nil end
        table.sort(list, function(a, b) if a.wait ~= b.wait then return a.wait > b.wait end; return a.id < b.id end)
        for _, g in ipairs(list) do
            if api.CanMake(S, g.dish) then
                for k, n in pairs(V.recipes[g.dish].needs) do S.inv[k] = S.inv[k] - n end
                local c, k = V.helpAt.counter, V.block.counter
                return helpGo(S, id, { dish = g.dish }, c[1], c[2], k.x, k.y, z.work)
            end
        end
    end
    function STARTS.clean(S, id, z)
        local best, bt
        for i, t in ipairs(S.tables) do if t.dirty and (t.old or 0) > z.late and (not bt or t.old > bt) then best, bt = i, t.old end end
        if best then local t = S.tables[best]; return helpGo(S, id, { tb = best }, t.x + .045, t.y + .03, t.x, t.y, z.work) end
    end
    function STARTS.serve(S, id, z)
        local best, bt
        for _, g in ipairs(S.guests) do
            if g.state == "sit" and not g.coming and plateIndex(S, g.dish) then if (g.cold or 0) > z.late and (not bt or g.cold > bt) then best, bt = g, g.cold end end
        end
        if best then local c, k = V.helpAt.pass, V.block.counter; return helpGo(S, id, { gid = best.id }, c[1], c[2], k.x, k.y, .4) end
    end
    function STARTS.light(S, id) local c = V.helpAt.road; return helpGo(S, id, {}, c[1], c[2], .5, 1.1, 1e6) end
    local ENDS = {}
    function ENDS.gather(S, id, z, j)
        S.inv[j.item] = (S.inv[j.item] or 0) + 1; helpDone(S, id, C.itemName[j.item] .. " 1개를 가져왔어요")
    end
    function ENDS.cook(S, id, z, j)
        S.plates[#S.plates + 1] = { dish = j.dish, q = z.q }; helpDone(S, id, V.recipes[j.dish].name .. " 한 접시를 만들어 조리대에 올렸어요")
    end
    function ENDS.clean(S, id, z, j)
        local ok, say = handlers.Clean(S, { table = j.tb }); if ok then helpDone(S, id, say) else helpDrop(S, id) end
    end
    function ENDS.serve(S, id, z, j)
        if not j.got then
            -- at the counter: the plate is taken, and on to the table with it
            if not handlers.Serve(S, { guest = j.gid }) then return helpDrop(S, id) end
            local g = findGuest(S, j.gid); local t = S.tables[g.table]; j.got = true
            helpGo(S, id, j, t.x + .06, t.y - .02, t.x, t.y, .3, j.x, j.y); return
        end
        j.got = nil
        local ok, say = handlers.Deliver(S, { guest = j.gid }); if ok then helpDone(S, id, say) else helpDrop(S, id) end
    end
    local function helpTick(S, dt)
        local day, night = not S.open and not S.settle, S.open
        local changed = false
        S.job = S.job or {}; S.helped = S.helped or {}; S.jobAt = S.jobAt or {}
        for _, t in ipairs(S.tables) do if t.dirty then t.old = (t.old or 0) + dt else t.old = nil end end
        for _, g in ipairs(S.guests) do if g.state == "sit" and not g.coming and plateIndex(S, g.dish) then g.cold = (g.cold or 0) + dt end end
        for i, id in ipairs(V.nbOrder) do
            local z, j = V.help[id], S.job[id]
            if z and S.nb and S.nb[id] then
                local on = z.when == "낮" and day or z.when == "밤" and night
                if j and not on then helpDrop(S, id); changed = true
                elseif j then
                    j.t = j.t + dt
                    if j.t >= j.w + j.d then ENDS[z.k](S, id, z, j); changed = true end
                elseif on and not (z.max and (S.helped[id] or 0) >= z.max) then
                    -- (not all at once: the first way of the day or the night begins a little later for each)
                    if not S.jobAt[id] then S.jobAt[id] = S.now + 2 + (z.k == "gather" and 3 * i or 0)
                    elseif S.now >= S.jobAt[id] then
                        S.job[id] = STARTS[z.k](S, id, z)
                        if S.job[id] then changed = true else S.jobAt[id] = S.now + .5 end
                    end
                end
            elseif j then helpDrop(S, id); changed = true end
        end
        return changed
    end
    api.HelpTick = helpTick
    function api.Calm(S) return S.nb and S.nb.cape and V.help.cape.calm or 1 end
    function api.Tick(S, dt)
        local changed = false
        -- cheats: the clock runs at S.cheat.speed (0 pauses); endless spots and unbreakable tools are topped up here
        if S.cheat then
            dt = dt * (S.cheat.speed or 1)
            if S.cheat.nodes then
                if next(S.used) then S.used = {}; changed = true end
                for _, k in ipairs(C.nodeOrder) do
                    local m = v2(S) and api.SpotMax(S, k) or C.nodeMax[k]
                    if api.NodeOpen(S, k) and S.nodes[k] < m then S.nodes[k] = m; changed = true end
                end
                for _, p in ipairs(S.placed or {}) do
                    local b = V.bld[p.type]
                    if b and b.node and p.stock < api.SpotMax(S, b.node, true) then p.stock = api.SpotMax(S, b.node, true); changed = true end
                end
            end
            if S.cheat.tools then
                for _, t in ipairs(C.toolOrder) do
                    local m = api.ToolMax(S, t)
                    if S.tools[t] < m then S.tools[t] = m; S.had[t] = true; changed = true end
                end
            end
        end
        S.now = S.now + dt
        local two = v2(S)
        if two then
            -- V2: no spot grows back during the day or the night; NextDay fills every spot again (see V.regen above)
        else
            for _, k in ipairs(C.nodeOrder) do
                if not api.NodeOpen(S, k) or S.nodes[k] >= C.nodeMax[k] then S.regen[k] = 0
                else
                    S.regen[k] = (S.regen[k] or 0) + dt
                    if S.regen[k] >= C.regen then S.regen[k] = 0; S.nodes[k] = S.nodes[k] + 1; changed = true end
                end
            end
        end
        local guide = api.TutOn(S)
        if two and guide and mendGuide(S) then changed = true end
        local gap = two and api.GapAt(S) or (S.builds.tent and C.spawnGapTent or C.spawnGap)
        -- in the guide no guest comes after its one dish is served (V2: its night has guideGuests guests)
        -- the peak: S.peak nil = not yet tonight, 1 = its party is about to come, 2 = it is here (until S.peakAt), 3 = over
        if two and S.open and not S.closing and not guide then
            local K = V.peak
            if not S.peak and S.left <= api.ShiftNow(S) * (1 - K.at) then S.peak = 1; S.peakAt = S.now; changed = true end
            if S.peak == 1 then
                local free = api.FreeTables(S)
                local late = S.now - S.peakAt > K.hold
                if free > 0 and (late or free >= math.min(K.least, #S.tables)) then
                    local n = 0
                    while spawnGuest(S, S.day) do n = n + 1 end
                    S.peak = n > 0 and 2 or 3; S.peakAt = S.now + K.len; S.lastSpawn = S.now + K.rest * math.max(0, n - 1); changed = true
                    if n > 0 then S.say = "피크 시간대예요 · 손님 무리가 한꺼번에 몰려왔어요!" end
                elseif not late then S.lastSpawn = math.max(S.lastSpawn, S.now - gap) end   -- (seats are kept for the party)
            elseif S.peak == 2 and S.now > S.peakAt then S.peak = 3; changed = true end
        end
        if S.open and not S.closing and S.now - S.lastSpawn > gap and api.FreeTables(S) > 0
            and not (guide and (two and S.guestsToday >= V.guideGuests or (not two and S.did.serve))) then
            S.lastSpawn = S.now
            if spawnGuest(S) then changed = true end
        end
        for i = #S.guests, 1, -1 do
            local g = S.guests[i]
            if g.state == "walk" then
                g.t = g.t + dt
                if g.t >= g.walk then g.state = "sit"; g.t = 0; changed = true end
            elseif g.state == "sit" then
                if g.coming then
                    g.come = (g.come or 0) + dt
                    -- the waiter never arrived (client gone): the plate goes back on the counter
                    if g.come > C.comeTimeout then S.plates[#S.plates + 1] = g.plate; g.plate = nil; g.coming = false; g.come = nil; changed = true end
                elseif not guide and not flag(S, "patient") then
                    g.wait = g.wait - dt * (two and api.Calm(S) or 1)
                    if g.wait <= 0 then
                        -- (2026-12-24: with the lighthouse a guest who walks off costs no rating either)
                        local lose = (two and has(S, "lighthouse")) and 0 or C.leaveRep
                        g.state = "leave"; g.t = 0; S.rep = math.max(0, S.rep - lose); if S.tot then S.tot.left = S.tot.left + 1 end
                        S.say = "손님이 기다리다 돌아갔어요" .. (lose > 0 and " · 평점 -" .. lose or ""); changed = true
                    end
                end
            elseif g.state == "eat" then
                g.t = g.t + dt
                -- the guest is done: the table stays dirty (and the money waits on it) until it is cleared
                if g.t > C.eat then g.state = "leave"; g.t = 0; S.tables[g.table].dirty = g.due; g.due = nil; changed = true end
            elseif g.state == "leave" then
                g.t = g.t + dt
                if g.t > 1 then table.remove(S.guests, i); changed = true end
            end
        end
        -- out of ingredients (2026-11-22): nothing can be ordered, so no guest comes and the shift closes itself. Guests
        -- already waiting keep their patience (their ingredients are set aside). Not in the guide (it closes by hand),
        -- and not while a gathering panel is open (it may bring ingredients back).
        if two then
            -- V2: the night is not closed for the player; it is said once (S.dry) and Close ends the night
            if S.open and not S.closing and not guide then
                local dry = #api.Menu(S) == 0
                if dry and not S.dry then S.say = "재료가 다 떨어져 손님이 더 오지 않아요 · 영업 마감을 눌러 끝낼 수 있어요"; changed = true end
                S.dry = dry or nil
            end
        elseif S.open and not S.closing and not guide and not S.gathering and #api.Menu(S) == 0 then
            S.closing = true; changed = true
            S.say = "재료가 다 떨어져 손님이 오지 않아요 · 영업을 마감해요"
        end
        if two and not guide and S.nb and next(S.nb) and helpTick(S, dt) then changed = true end
        -- the closing clock stands still while the guide runs (it runs again once the guide is finished or skipped)
        if S.open and not S.closing and not guide then
            S.left = S.left - dt
            if S.left <= 0 then
                S.left = 0; S.closing = true; changed = true
                for _, g in ipairs(S.guests) do g.wait = math.min(g.wait, C.closingWait) end
                S.say = "영업 시간 끝 · 남은 손님이 가고 자리를 치우면 정산해요"
            end
        end
        if S.open and S.closing and #S.guests == 0 and api.DirtyTables(S) == 0 then
            S.open = false; S.closing = false; changed = true
            -- dishes do not keep until the next day: what is left on the counter is thrown away
            S.settle = { day = S.day, shift = S.shift, guests = S.guestsToday, thrown = #S.plates }
            -- V2: the drying rack takes the plates left over for dryPay coins each
            if two and has(S, "dryrack") then S.settle.dry = #S.plates * V.dryPay; S.coins = S.coins + S.settle.dry end
            S.plates = {}; S.dry = nil
        end
        if two and syncV2(S) then changed = true end
        if advanceTut(S) then changed = true end
        if changed then S.rev = S.rev + 1 end
        return changed
    end

    function handlers.Open(S)
        if S.settle then return false, "먼저 정산을 마쳐요" end
        if S.open then return false, S.closing and "남은 손님이 가고 자리를 치우면 정산해요" or (not v2(S) and ("영업 중이에요 · " .. math.ceil(S.left) .. "초 뒤에 자동으로 마감해요") or nil) end
        if v2(S) then
            -- V2: opening is the start of the night. It lasts longer with the big fire and the festival lantern, the count
            -- of tonight's orders starts again, and with nothing to cook it stays open until it is closed by hand.
            S.open = true; S.closing = false; S.shift = 0; S.left = api.ShiftNow(S); S.lastSpawn = S.now - 4; S.openedAt = S.now; S.ordered = {}; S.did.open = true
            S.peak = nil; S.peakAt = nil
            local dry = not api.TutOn(S) and #api.Menu(S) == 0
            S.dry = dry or nil
            return true, api.TutOn(S) and "밤이 됐어요! 가이드 중에는 마감 시간이 흐르지 않아요"
                or (dry and "밤이 됐어요 · 재료가 없어 손님이 오지 않아요 · 영업 마감을 눌러 끝낼 수 있어요"
                or ("밤이 됐어요 · " .. round(S.left) .. "초 동안 요리하고 서빙해요 · 영업 마감으로 언제든 끝낼 수 있어요"))
        end
        S.open = true; S.closing = false; S.shift = 0; S.left = C.shift; S.lastSpawn = S.now - 4; S.did.open = true
        -- with nothing to cook the next Tick closes and settles the day at once (so a new day can still come)
        if not api.TutOn(S) and #api.Menu(S) == 0 then return true, "재료가 없어 손님이 오지 않아요 · 영업을 바로 마감해요" end
        return true, api.TutOn(S) and "영업 시작! 가이드 중에는 마감 시간이 흐르지 않아요" or ("영업 시작! " .. C.shift .. "초 동안 손님을 받아요")
    end
    -- Gathering is two commands since 2026-11-14: GatherStart spends the try (the spot's stock, today's count of uses, a
    -- notch of the tool) when the panel opens, GatherDone gives what the panel earned. Quitting gives nothing back.
    -- "Gather" does both at once (tests and one-shot callers). Starting again while a try is open forfeits the old one.
    local function placedOf(S, id) id = tonumber(id); for i, p in ipairs(S.placed or {}) do if p.id == id then return p, i end end end
    -- V2 gathering: by day only. A try is of a base spot (c.node) or of a gathering building (c.spot = its placed id);
    -- the day's cap is counted by the ingredient. No sturdier tools: the big basket of the peddler adds one instead.
    local function gatherStartV2(S, c)
        local p, node = nil, c.node
        if c.spot ~= nil then
            p = placedOf(S, c.spot); local b = p and V.bld[p.type]
            if not b or not b.node then return false, "아직 갈 수 없는 곳이에요" end
            node = b.node
        elseif not V.nodeMax[node] then return false, "아직 갈 수 없는 곳이에요" end
        if S.open then return false, "밤에는 채집할 수 없어요 · 낮에 모아 둔 재료로 영업해요" end
        local tool = C.toolOf[node]
        if tool and S.tools[tool] <= 0 then return false, C.tools[tool].name .. C.tools[tool].p .. " 없어요" end
        if api.UsesLeft(S, node) <= 0 then return false, "오늘은 " .. C.itemName[node] .. "을(를) 더 모을 수 없어요 · 내일 다시 와요" end
        local stock = p and p.stock or S.nodes[node]
        if stock <= 0 then return false, "오늘은 여기서 다 모았어요 · 내일 아침에 다시 차요" end
        local guide = api.TutOn(S)
        if p then p.stock = p.stock - 1 else S.nodes[node] = S.nodes[node] - 1 end
        S.used[node] = (S.used[node] or 0) + 1
        local broke
        if tool then
            S.tools[tool] = S.tools[tool] - 1
            if S.tools[tool] <= 0 then broke = C.tools[tool].name .. C.tools[tool].p .. " 부서졌어요 · 새로 사야 해요" end
        end
        if guide then S.gdone[node] = true end
        S.gathering = { node = node, guide = guide, spot = p and p.id or nil, big = S.basket == S.day or nil }
        return true, nil, { broke = broke }
    end
    local function gatherDoneV2(S, c)
        local g = S.gathering; S.gathering = nil
        local node, def = g.node, C.gather[g.node]
        local score = clamp(tonumber(c.score) or 0, 0, 100); local duo = c.duo == true
        local n = (def.per == "hit" and math.max(1, math.min(def.max or 3, math.floor(tonumber(c.hits) or 0))) or (def.n + (score >= C.gatherGood and 1 or (score < C.gatherPoor and -1 or 0))))
            + (duo and 1 or 0) + (g.big and 1 or 0)
        n = math.max(g.guide and (V.guideMin[node] or 1) or 0, n)
        S.inv[node] = S.inv[node] + n; S.did[node] = true; if S.tot then S.tot.gathered = S.tot.gathered + n end
        return true, C.itemName[node] .. " +" .. n .. " · 솜씨 " .. round(score) .. (score >= C.gatherGood and " · 풍작!" or "") .. (duo and " · 동료 몫 +1" or "") .. (g.big and " · 큰 바구니 +1" or ""), { gained = n }
    end
    local function gatherStart(S, node, c)
        if v2(S) then return gatherStartV2(S, c or { node = node }) end
        if not C.gather[node] or not api.NodeOpen(S, node) then return false, "아직 갈 수 없는 곳이에요" end
        local tool = C.toolOf[node]
        if tool and S.tools[tool] <= 0 then return false, C.tools[tool].name .. C.tools[tool].p .. " 없어요" end
        if api.UsesLeft(S, node) <= 0 then return false, "오늘은 여기서 더 모을 수 없어요 · 내일 다시 와요" end
        if S.nodes[node] <= 0 then return false, "다 모았어요 · " .. math.ceil(C.regen - (S.regen[node] or 0)) .. "초 뒤에 다시 자라요" end
        local guide = api.TutOn(S)
        S.nodes[node] = S.nodes[node] - 1; S.used[node] = (S.used[node] or 0) + 1
        local broke
        if tool then
            S.tools[tool] = S.tools[tool] - 1
            if S.tools[tool] <= 0 then broke = C.tools[tool].name .. C.tools[tool].p .. " 부서졌어요 · 새로 사야 해요" end
        end
        if guide then S.gdone[node] = true end
        S.gathering = { node = node, guide = guide }
        return true, nil, { broke = broke }
    end
    local function gatherDone(S, c)
        local g = S.gathering; if not g then return false, "채집 중이 아니에요" end
        if v2(S) then return gatherDoneV2(S, c) end
        S.gathering = nil
        local node = g.node
        local score = clamp(tonumber(c.score) or 0, 0, 100); local duo = c.duo == true
        local n = api.GatherAmount(S, node, score, math.floor(tonumber(c.hits) or 0), duo)
        if g.guide then n = math.max(n, C.guideMin[node] or 1) end
        S.inv[node] = S.inv[node] + n; S.did[node] = true
        return true, C.itemName[node] .. " +" .. n .. " · 솜씨 " .. round(score) .. (score >= C.gatherGood and " · 풍작!" or "") .. (duo and " · 동료 몫 +1" or ""), { gained = n }
    end
    function handlers.GatherStart(S, c) return gatherStart(S, c.node, c) end
    function handlers.GatherDone(S, c) return gatherDone(S, c) end
    function handlers.GatherQuit(S) S.gathering = nil; return true end
    function handlers.Gather(S, c)
        local ok, say, extra = gatherStart(S, c.node, c)
        if not ok then return false, say end
        local ok2, say2, extra2 = gatherDone(S, c)
        extra2.broke = extra.broke
        return ok2, say2, extra2
    end
    -- may the oven's second portion be taken? What is left must still make every waiting order that has no plate (the two
    -- plates of this pan counted in)
    function api.OvenSpare(S, recipe, sp)
        local rc, short = RC(S), {}
        for _, g in ipairs(S.guests) do if (g.state == "walk" or g.state == "sit") and not g.coming then short[g.dish] = (short[g.dish] or 0) + 1 end end
        for _, p in ipairs(S.plates) do if short[p.dish] then short[p.dish] = short[p.dish] - 1 end end
        if short[recipe] then short[recipe] = short[recipe] - 2 end
        for k, n in pairs(rc[recipe].needs) do
            local left = S.inv[k] - n * sp
            for id, m in pairs(short) do if m > 0 then left = left - (rc[id].needs[k] or 0) * m end end
            if left < 0 then return false end
        end
        return true
    end
    function handlers.Cook(S, c)
        local r = RC(S)[c.recipe]
        if not r or r.star > S.star then return false, "아직 만들 수 없는 요리예요" end
        if not api.CanCook(S) then return false, S.open and "손님이 모두 떠나 조리할 수 없어요" or "영업을 시작해야 조리할 수 있어요" end
        if S.cooking then return false, "이미 조리 중이에요" end
        -- a special plate: twice the ingredients, in the wide camp, once the guide is over
        local sp = (c.special and v2(S)) and 2 or 1
        if sp == 2 and api.TutOn(S) then return false, "가이드를 마치면 특선을 만들 수 있어요" end
        if not api.CanMake(S, c.recipe, sp) then return false, sp == 2 and "특선은 재료가 2배로 들어요 · 재료가 모자라요" or "재료가 모자라요" end
        for k, n in pairs(r.needs) do S.inv[k] = S.inv[k] - n * sp end
        if v2(S) then
            -- V2: the oven cooks a second portion at once, out of a second set of ingredients. A partner brings no plate
            -- of their own (2026-12-01, user: "요리는 항상 게임 한번당 1개만 생성하게 해줘"): one game, one set of
            -- ingredients, one plate, alone or together. The pan is { dish, n }: n plates when it is done.
            -- (2026-12-24, QA: not out of what the other waiting orders need)
            local two = has(S, "oven") and api.CanMake(S, c.recipe, sp) and api.OvenSpare(S, c.recipe, sp)
            if two then for k, n in pairs(r.needs) do S.inv[k] = S.inv[k] - n * sp end end
            S.cooking = { dish = c.recipe, n = two and 2 or 1, sp = sp == 2 or nil }
            return true, nil, { portions = S.cooking.n, special = sp == 2 or nil }
        end
        S.cooking = c.recipe
        return true
    end
    function handlers.CookDone(S, c)
        local id = S.cooking; if not id then return false, "조리 중인 요리가 없어요" end
        S.cooking = nil; S.did.cook = true
        local score = clamp(tonumber(c.score) or 0, 0, 100)
        local n, sp = 1, nil
        if type(id) == "table" then n = id.n; sp = id.sp; id = id.dish end
        if v2(S) then score = math.min(score, sp and V.specialMax or V.cookMax) end
        -- the night ended over the pan (2026-12-24, QA): dishes do not keep, so it goes the way of the counter's plates
        if v2(S) and not S.open then
            if S.settle then
                S.settle.thrown = (S.settle.thrown or 0) + n
                if has(S, "dryrack") then S.settle.dry = (S.settle.dry or 0) + n * V.dryPay; S.coins = S.coins + n * V.dryPay end
            end
            return true, "영업이 끝나 " .. RC(S)[id].name .. " 요리는 내지 못했어요"
        end
        for _ = 1, n do S.plates[#S.plates + 1] = { dish = id, q = score, sp = sp } end
        return true, (sp and "특선 " or "") .. RC(S)[id].name .. " 완성 · 조리대에 올렸어요 · 손님 말풍선을 눌러 갖다주세요"
    end
    -- The cook quit the panel: the ingredients are gone (as in the prototype), nothing is plated.
    function handlers.CookQuit(S) S.cooking = nil; return true end
    function handlers.Serve(S, c)
        local g = findGuest(S, c.guest)
        if not g or g.state ~= "sit" or g.coming then return false end
        local i = plateIndex(S, g.dish)
        if not i then return false, RC(S)[g.dish].name .. " 접시가 없어요 · 조리대에서 만들어요" end
        g.plate = table.remove(S.plates, i); g.coming = true; g.come = 0
        return true
    end
    -- The plate reaches the guest: the rating goes up now, the money is paid when the table is cleared (Clean).
    function handlers.Deliver(S, c)
        local g = findGuest(S, c.guest)
        if not g or not g.coming then
            return false, "손님이 먼저 떠났어요 · 음식은 조리대에 다시 뒀어요"
        end
        local plate = g.plate; g.plate = nil; g.coming = false; g.come = nil
        if g.state ~= "sit" then S.plates[#S.plates + 1] = plate; return false, "손님이 먼저 떠났어요 · 음식은 조리대에 다시 뒀어요" end
        local two = v2(S)
        local r = RC(S)[plate.dish]
        -- in the guide the dish pays guidePay whatever its mark; "sale" is what counts as the day's sales
        local sale = r.price + round(r.price * api.TipRate(S, plate.q))
        local guide = api.TutOn(S)
        local guidePay = two and V.guidePay or C.guidePay
        local pay = guide and guidePay or sale
        local left = g.wait / g.wait0
        local fast, late = left > V.fastAt, left < C.lateAt
        -- V2: the lighthouse takes the late penalty away; the stage and tonight's invitation add one each; the best mark
        -- of each dish is kept for the stars
        local more, spr = 0, 0
        if two then
            if has(S, "lighthouse") then late = false end
            more = (has(S, "stage") and V.stageRep or 0) + (bo(S, "rep") and V.inviteRep or 0)
            if plate.sp then spr = V.specialRep end
            S.topq[plate.dish] = math.max(S.topq[plate.dish] or 0, plate.q)
        end
        local rep = api.RepOf(plate.q) + (fast and V.fastRep or 0) - (late and C.lateRep or 0) + more + spr
        S.rep = math.max(0, S.rep + rep); S.did.serve = true
        S.served[plate.dish] = (S.served[plate.dish] or 0) + 1
        g.state = "eat"; g.t = 0; g.q = plate.q; g.due = { pay = pay, dish = plate.dish, sale = sale, guide = guide or nil }
        return true, r.name .. " 서빙 · 평점 " .. (rep >= 0 and "+" or "") .. rep .. (fast and (" · 빠른 서빙 +" .. V.fastRep) or (late and (" · 늦은 서빙 -" .. C.lateRep) or ""))
            .. (more > 0 and (" · 무대·초대장 +" .. more) or "") .. (spr > 0 and (" · 특선 +" .. spr) or "")
            .. (rep < 0 and " · 손님이 실망했어요" or "") .. (guide and (" · 가이드 보상 " .. guidePay .. " G") or "") .. " · 다 먹으면 자리를 치워요"
    end
    function handlers.Clean(S, c)
        local t = S.tables[tonumber(c.table) or 0]
        if not t or not t.dirty then return false end
        local d = t.dirty; local pay = d.pay; t.dirty = nil
        -- the guide's fixed pay is not a day's sales (the rating conditions use those): only the dish's own price counts
        S.coins = S.coins + pay; S.shift = S.shift + (d.sale or pay); S.best = math.max(S.best, S.shift); S.did.clean = true; if S.tot then S.tot.earned = S.tot.earned + pay end
        if d.guide then S.gcoins = (S.gcoins or 0) + pay end
        return true, "자리 정리 · +" .. pay .. " G"
    end

    -- ---- V2 commands: free building, decorations, tables, moving and taking down, clearing, the peddler ----
    local NIGHT = "밤에는 지을 수 없어요 · 건설은 낮에 해요"
    -- Place: a table or a decoration is paid and put down at once (no building game). c = { type, x, y, r }; the place
    -- snaps to the grid. A ground tile (painted by dragging: one Place a tile) is refused without a line where a tile
    -- of its kind already lies. A peddler-only decoration needs the peddler here with it among today's goods.
    function handlers.Place(S, c)
        if not v2(S) then return false end
        local t = c.type; local d = V.dec[t]
        if t ~= "table" and not d then return false end
        if d and locked(S, t) then return false, d.name .. " · " .. LOCKSAY end
        if d and d.gem and c.gem ~= true then return false, "방 주인이 보석 상점에서 산 장식만 놓을 수 있어요" end
        if S.open then return false, NIGHT end
        if d and d.ped then
            if not api.Peddler(S) then return false end
            pedSync(S)
            local here = false
            for _, k in ipairs(S.ped.keys) do if k == t then here = true end end
            if not here then return false end
        elseif not S.builds.workshop then return false, "먼저 목공소를 고쳐요" end
        if d and not api.Unlocked(S, t) then return false, "평점 " .. d.rep .. "에 열려요" end
        local x, y = api.SnapLand(num(c.x), num(c.y))
        if t == "table" then
            local n = #S.tables
            if n >= api.TableCap(S) then return false, S.star + 1 < C.tableMax and "이웃이 한 명 더 오면 하나 더 놓을 수 있어요" or "더 놓을 수 없어요" end
            local why = api.WhyNot(S, t, x, y)
            if why then return false, "여기에는 놓을 수 없어요 · " .. why end
            local cost = api.Free(S) and 0 or api.CostOf(S, "table")
            if S.coins < cost then return false, "돈이 모자라요" end
            S.coins = S.coins - cost; S.tables[n + 1] = { x = x, y = y, r = turnOf(c.r) }
            return true, "테이블을 놓았어요 · -" .. cost .. " G", { table = n + 1 }
        end
        local why = api.WhyNot(S, t, x, y)
        if why then return false, "여기에는 놓을 수 없어요 · " .. why end
        if d.ground then
            for _, p in ipairs(S.placed) do
                local dx, dy = (p.x - x) * 1280, (p.y - y) * 720
                if p.type == t and math.sqrt(dx * dx + dy * dy) < V.paintGap then return false end
            end
        end
        local cost = api.Free(S) and 0 or d.cost
        -- (2026-12-24, QA: the peddler's decorations are counted too, here where they are paid)
        if d.ped and (S.ped.b[t] or 0) >= V.ped.items[t].qty then return false, d.name .. " · 오늘 가져온 것은 다 팔렸어요" end
        if S.coins < cost then return false, "돈이 모자라요" end
        if d.ped then S.ped.b[t] = (S.ped.b[t] or 0) + 1 end
        S.coins = S.coins - cost; S.seq = S.seq + 1
        S.placed[#S.placed + 1] = { id = S.seq, type = t, x = x, y = y, r = d.ground and 0 or turnOf(c.r) }
        return true, d.name .. " 놓았어요" .. (d.gem and "" or (" · -" .. cost .. " G · 분위기 " .. api.Mood(S))), { placed = S.seq }
    end
    -- The building game: the steps a builder plays (with a partner: the two co-op steps) and how long the solo ones are.
    local function stepsOf(b, fix, duo)
        local B = V.buildSteps
        if duo then return { B.co[1], B.co[2] }, {} end
        local steps, over = {}, {}
        if fix or b.wood > 0 then steps[#steps + 1] = "saw"; over.saw = fix and B.sawN.fix or math.min(B.sawN.max, B.sawN.base + B.sawN.per * b.wood) end
        if fix or b.stone > 0 then steps[#steps + 1] = "chisel"; over.chisel = fix and B.chiselN.fix or math.min(B.chiselN.max, B.chiselN.base + B.chiselN.per * b.stone) end
        return steps, over
    end
    -- nil when a building of this type can be put up at x, y now, otherwise the line that says why not
    local function cannotBuild(S, t, x, y)
        local b = V.bld[t]
        if S.open then return NIGHT end
        if locked(S, t) then return LOCKSAY end
        if not S.builds.workshop then return "먼저 목공소를 고쳐요" end
        if not api.Unlocked(S, t) then return "평점 " .. b.rep .. "에 열려요" end
        -- the reason is said (2026-11-27: one "지을 수 없게 됐어요" for both hid a second start of a building just finished)
        if count(S, t) >= b.max then return b.name .. "은(는) 더 지을 수 없어요 · 최대 " .. b.max .. "개" end
        if not api.Free(S) and (S.inv.wood < b.wood or S.inv.stone < b.stone or S.coins < api.CostOf(S, t)) then return "자재나 돈이 모자라요" end
        local why = api.WhyNot(S, t, x, y)
        if why then return "여기에는 놓을 수 없어요 · " .. why end
        return nil
    end
    -- ConstructStart opens the building game of a building at a place: nothing is paid yet. c = { type, x, y, r, duo }.
    -- The open try is S.building = { type, x, y, r, n (steps to pass) }. extra: steps and over (the length of each solo step).
    function handlers.ConstructStart(S, c)
        if not v2(S) or not V.bld[c.type] then return false end
        local x, y = api.SnapLand(num(c.x), num(c.y))
        local why = cannotBuild(S, c.type, x, y)
        if why then return false, why end
        local steps, over = stepsOf(V.bld[c.type], false, c.duo == true)
        S.building = { type = c.type, x = x, y = y, r = turnOf(c.r), n = #steps }
        return true, nil, { steps = steps, over = over }
    end
    -- FixStart opens the same game for the ruined workshop: S.building = { fix = true, n }.
    function handlers.FixStart(S, c)
        if not v2(S) or S.builds.workshop then return false end
        if S.open then return false, "밤에는 목공소가 쉬어요 · 건설은 낮에 해요" end
        if not api.Free(S) and (S.inv.wood < V.fix.wood or S.inv.stone < V.fix.stone) then return false, "자재가 모자라요" end
        local steps, over = stepsOf(nil, true, c.duo == true)
        S.building = { fix = true, n = #steps }
        return true, nil, { steps = steps, over = over }
    end
    -- ConstructDone ends the game: c.scores holds the mark of every step. It is passed when each is pass or more; only
    -- then the wood, stone and coins are paid and the thing stands. A failed try costs nothing (extra.failed).
    function handlers.ConstructDone(S, c)
        local o = S.building
        if not v2(S) or type(o) ~= "table" then return false end
        S.building = nil
        local scores, passed = type(c.scores) == "table" and c.scores or {}, true
        for i = 1, o.n do if (tonumber(scores[i]) or 0) < V.pass then passed = false end end
        if not passed then
            S.rev = S.rev + 1
            return false, "통과하지 못해 " .. (o.fix and "고치지" or "짓지") .. " 못했어요 · 자재와 돈은 그대로예요", { failed = true }
        end
        if o.fix then
            if S.builds.workshop then return false end
            if not api.Free(S) then
                if S.inv.wood < V.fix.wood or S.inv.stone < V.fix.stone then return false, "자재가 모자라요" end
                S.inv.wood = S.inv.wood - V.fix.wood; S.inv.stone = S.inv.stone - V.fix.stone
            end
            S.builds.workshop = true
            return true, "목공소 수리 완료! 이제 목공소에서 캠핑장을 지어요"   -- (building starts at the workshop since 2026-11-29)
        end
        local b = V.bld[o.type]
        local why = cannotBuild(S, o.type, o.x, o.y)
        if why then S.rev = S.rev + 1; return false, why end
        if not api.Free(S) then S.inv.wood = S.inv.wood - b.wood; S.inv.stone = S.inv.stone - b.stone; S.coins = S.coins - api.CostOf(S, o.type) end
        S.seq = S.seq + 1
        local p = { id = S.seq, type = o.type, x = o.x, y = o.y, r = turnOf(o.r) }
        -- a gathering building put up again on the day one of its kind was taken down starts empty
        if b.node then p.stock = S.gone[o.type] == S.day and 0 or api.SpotMax(S, b.node, true); p.regen = 0 end
        S.placed[#S.placed + 1] = p
        return true, b.name .. " 완성! " .. (b.node and (C.itemName[b.node] .. " 채집 지점이 생겼어요") or b.effect), { placed = p.id }
    end
    -- Construct does both at once (tests and one-shot callers), like Gather.
    function handlers.Construct(S, c)
        local ok, say = handlers.ConstructStart(S, c)
        if not ok then return false, say end
        return handlers.ConstructDone(S, c)
    end
    -- the thing a Move or Remove names: c.table (the index of a table) or c.id (a placed thing)
    local function itemOf(S, c)
        if c.table ~= nil then local i = math.floor(num(c.table)); local t = S.tables[i]; if t then return t, "table", i end; return nil end
        local p, i = placedOf(S, c.id)
        if p then return p, p.type, i end
    end
    local function nameOf(t) return t == "table" and V.tableDef.name or (V.bld[t] or V.dec[t]).name end
    local function dayOnly(S, t)
        local b = V.bld[t]
        if S.open then return nameOf(t) .. ((b and b.effect) and (" · " .. b.effect) or "") .. " · 옮기기와 해제는 낮에 해요" end
    end
    -- Move: by day, to any place the thing could be put (itself not counted). Costs nothing. c.r, when sent: its new turn
    -- (a ground tile keeps its own; 2026-11-29)
    function handlers.Move(S, c)
        if not v2(S) then return false end
        local it, t, i = itemOf(S, c); if not it then return false end
        local night = dayOnly(S, t); if night then return false, night end
        local x, y = api.SnapLand(num(c.x), num(c.y))
        local why = api.WhyNot(S, t, x, y, t == "table" and i or it.id)
        if why then return false, "여기에는 놓을 수 없어요 · " .. why end
        it.x = x; it.y = y
        if c.r ~= nil and not (V.dec[t] and V.dec[t].ground) then it.r = turnOf(c.r) end
        return true, nameOf(t) .. " 옮겼어요"
    end
    -- Remove: by day. A building gives half its wood and stone back and no money, a decoration half its price, a table
    -- nothing. A gathering building's kind is noted for the day (S.gone), so putting it up again brings no new stock.
    function handlers.Remove(S, c)
        if not v2(S) then return false end
        local it, t, i = itemOf(S, c); if not it then return false end
        local night = dayOnly(S, t); if night then return false, night end
        if t == "table" then
            if #S.tables <= 1 then return false, "마지막 테이블은 해제할 수 없어요" end
            if api.DirtyTables(S) > 0 then return false, "먼저 자리를 모두 치워요" end
            table.remove(S.tables, i)
            return true, "테이블을 해제했어요"
        end
        if t == "deck" and #S.tables > api.TableCap(S) - 1 then return false, "테이블이 한도보다 많아져요 · 먼저 테이블을 하나 해제해요" end
        table.remove(S.placed, i)
        local d = V.dec[t]
        if d then
            local g = math.floor(d.cost / 2); S.coins = S.coins + g
            return true, d.name .. " 해제 · +" .. g .. " G"
        end
        local b = V.bld[t]; local w, st = math.floor(b.wood / 2), math.floor(b.stone / 2)
        S.inv.wood = S.inv.wood + w; S.inv.stone = S.inv.stone + st
        if b.node then S.gone[t] = S.day end
        return true, b.name .. " 해제 · 나무 +" .. w .. " · 돌 +" .. st
    end
    -- ---- Neighbours (V.nb): a zone is bought and its neighbour moves in at once (2026-12-09; before, a welcome party
    -- and a night's wait). Clearing with a saw is gone. ----
    -- nil when the zone id can be bought now, otherwise the line that says why not
    -- the zone before id in nbOrder (nil for the first)
    function api.NbPrev(id) for i, k in ipairs(V.nbOrder) do if k == id then return V.nbOrder[i - 1] end end; return nil end
    function api.NbWhy(S, id)
        local z = id and V.nb[id]; if not z then return "없는 구역이에요" end
        if S.nb and S.nb[id] then return z.who .. " 이웃이 이미 살고 있어요" end
        if S.party == id then return "오늘 밤 영업을 마치면 정착해요" end   -- a camp saved with a welcome party set
        -- 2026-12-13 (user: "수달만 이웃으로 들여올 수 있도록 ... 다른 이웃은 모두 잠금 처리"): until the first neighbour
        -- (nbOrder[1], the otter) lives here, every other zone is shut
        -- 2026-12-15 (user: "수첩 순서대로 잠금을 해제 ... 수달->토끼->고양이->다람쥐->너구리->등대지기->여우->곰 순서"): a zone
        -- opens only once the neighbour just before it in nbOrder lives here
        local prev = api.NbPrev(id)
        if prev and not (S.nb and S.nb[prev]) then return V.nb[prev].who .. " 이웃이 먼저 정착해야 열려요" end
        if (S.repBest or 0) < z.rep then return "최고 평점 " .. z.rep .. "이 필요해요" end
        if not api.Free(S) and S.coins < z.cost then return "돈이 모자라요 · " .. z.cost .. " G가 필요해요" end
        return nil
    end
    -- The neighbour of zone id moves in: the zone's trees go and the house stands at the first of its places that
    -- nothing built and no table stands on (a decoration is not in its way). Returns the line that says so ("" for no zone).
    local function nbArrive(S, id)
        local z = id and V.nb[id]; if not z then return "" end
        S.nb = S.nb or {}; S.cut = S.cut or {}
        for _, o in ipairs(api.Land(S)) do if o.w and nbAt(o.x, o.y) == id then S.cut[key(o.id)] = true end end
        local at = houseSpot(S, z) or z.house[1]
        S.nb[id] = { x = at[1], y = at[2], day = S.day }; S.houseV = V.houseV
        return " · " .. z.who .. " 이웃이 정착해 " .. z.name .. " 구역이 생겼어요 · 집도 한 채 들어섰어요"
    end
    -- Party: c.zone = the zone that is bought. By day; the money is paid and the neighbour moves in now, in any order.
    function handlers.Party(S, c)
        if not v2(S) then return false end
        if S.open then return false, "구역은 낮에 살 수 있어요" end
        local id = type(c) == "table" and c.zone or nil
        local why = api.NbWhy(S, id); if why then return false, why end
        local z = V.nb[id]
        if not api.Free(S) then S.coins = S.coins - z.cost end
        local was, cap = S.star, api.TableCap(S)
        S.did.clear = true; nbArrive(S, id); syncV2(S)
        -- the stage the new neighbour brings: the dishes it opens and one more table
        local more = ""
        if S.star > was then
            local opened = {}
            for _, k in ipairs(C.recipeOrder) do if V.recipes[k].star > was and V.recipes[k].star <= S.star then opened[#opened + 1] = V.recipes[k].name end end
            more = (#opened > 0 and (" · 새 요리: " .. table.concat(opened, ", ")) or "") .. (api.TableCap(S) > cap and " · 테이블을 하나 더 놓을 수 있어요" or "")
        end
        -- 2026-12-13: the two endings hang on the neighbours. The first neighbour moving in is the marshmallow ending
        -- (extra.ending; S.ended, which takes the lock off building through Expand, as the fifth star did before);
        -- the last one moving in is the closing ending (extra.finale; S.fin). Each is given once.
        local extra
        if id == V.nbOrder[1] and not S.ended then S.ended = true; extra = { ending = true } end
        local all = true; for _, k in ipairs(V.nbOrder) do if not S.nb[k] then all = false end end
        if all and not S.fin then S.fin = true; extra = extra or {}; extra.finale = true end
        -- the ending still to be watched (2026-12-24, QA): kept with the camp until a player has seen it (EndSeen), so the
        -- friend sees it too and an app closed in the middle of it shows it again
        if extra then S.show = extra.finale and "fin" or "mallow" end
        return true, z.who .. " 이웃이 정착했어요 · " .. z.name .. " 구역의 나무가 물러나고 집이 들어섰어요" .. more, extra
    end
    function handlers.EndSeen(S, c)
        if S.show == nil or S.show ~= c.which then return false end
        S.show = nil
        return true
    end
    -- BuyPed: one of today's goods of the peddler, by day. c = { key }. A decoration is not bought here: extra.place
    -- names it and the client puts it down with Place (which takes the money).
    function handlers.BuyPed(S, c)
        if not v2(S) then return false end
        if S.open then return false, "밤에는 행상에게서 살 수 없어요" end
        if not api.Peddler(S) then return false end
        local o
        for _, row in ipairs(api.PedList(S)) do if row.key == c.key then o = row end end
        if not o or S.coins < o.cost or o.left <= 0 then return false end
        local id, none = o.key, "지금은 쓸 곳이 없어요"
        if o.dec then return true, nil, { place = id } end
        if id == "rice" then S.inv.rice = S.inv.rice + 1
        elseif id == "food" then S.inv[S.ped.food] = S.inv[S.ped.food] + 1
        elseif id == "veg" then S.inv[S.ped.veg] = S.inv[S.ped.veg] + 1
        elseif id == "woodp" then S.inv.wood = S.inv.wood + 2
        elseif id == "stonep" then S.inv.stone = S.inv.stone + 2
        elseif id == "whet" then
            -- the most worn tool that is not broken is filled up
            local best
            for _, t in ipairs(C.toolOrder) do if S.tools[t] > 0 and S.tools[t] < api.ToolMax(S, t) and (not best or S.tools[t] < S.tools[best]) then best = t end end
            if not best then return false, none end
            S.tools[best] = api.ToolMax(S, best)
        elseif id == "sturdy" then S.tools[S.ped.tool] = V.ped.sturdyUses; S.had[S.ped.tool] = true
        elseif id == "fert" then
            -- the emptiest garden, herb bed or mushroom log is filled up
            local best
            for _, p in ipairs(S.placed) do
                if (p.type == "garden" or p.type == "herbbed" or p.type == "mushlog") and p.stock < api.SpotMax(S, V.bld[p.type].node, true) and (not best or p.stock < best.stock) then best = p end
            end
            if not best then return false, none end
            local node = V.bld[best.type].node; local full = api.SpotMax(S, node, true)
            if not S.fed or S.fed.day ~= S.day then S.fed = { day = S.day } end
            S.fed[node] = (S.fed[node] or 0) + full - best.stock; best.stock = full
        elseif id == "basket" then S.basket = S.day
        elseif id == "spice" then S.boost.tip = S.day
        elseif id == "tea" then S.boost.wait = S.day
        elseif id == "flyer" then S.boost.gap = S.day
        elseif id == "flantern" then S.boost.shift = S.day
        elseif id == "invite" then S.boost.rep = S.day
        else return false end
        S.coins = S.coins - o.cost; S.ped.b[id] = (S.ped.b[id] or 0) + 1
        return true, nil, { bought = id }
    end
    -- SellPed (2026-12-28): n pieces of an ingredient out of the bag to the peddler, by day. c = { item, n }. The coins go
    -- into the camp's purse; they are no sales of the restaurant (S.shift, S.best: the ranking; S.tot.earned).
    function handlers.SellPed(S, c)
        if not v2(S) then return false end
        if S.open then return false, "밤에는 행상에게 팔 수 없어요" end
        if not api.Peddler(S) then return false, "오늘은 행상이 오지 않았어요" end
        local k, n = c.item, c.n
        if type(n) ~= "number" or n < 1 or n ~= math.floor(n) or n == math.huge then return false end
        n = math.floor(n)
        local price = api.SellPrice(k) or 0
        if price < 1 then return false, "행상이 사지 않는 물건이에요" end
        local have, left = S.inv[k] or 0, api.SellLeft(S)
        if have < n then return false, "가진 것보다 많이 팔 수 없어요 · " .. C.itemName[k] .. " " .. have .. "개" end
        if left < n then return false, left > 0 and ("오늘은 " .. left .. "개까지만 더 사요") or "오늘은 더 사지 않아요 · 다음에 또 팔아 주세요" end
        S.inv[k] = have - n; S.coins = S.coins + n * price; S.ped.sold = (S.ped.sold or 0) + n
        return true, C.itemName[k] .. " " .. n .. "개를 팔았어요 · +" .. n * price .. " G", { sold = k, n = n, got = n * price }
    end

    function api.CanBuyTable(S)
        local n = #S.tables
        return S.builds.workshop == true and not S.open and n < api.TableCap(S) and S.coins >= C.tableCost[n + 1]
    end
    function handlers.BuyTable(S, c)
        if v2(S) then return handlers.Place(S, { type = "table", x = c.x, y = c.y }) end
        if not api.CanBuyTable(S) then return false, S.open and "영업 중에는 살 수 없어요" or "지금은 살 수 없어요" end
        local x, y = api.Snap(tonumber(c.x) or 0, tonumber(c.y) or 0)
        if not api.PlaceOk(S, x, y) then return false, "다른 테이블과 너무 가까워요" end
        local cost = C.tableCost[#S.tables + 1]
        S.coins = S.coins - cost; S.tables[#S.tables + 1] = { x = x, y = y }
        return true, "테이블을 놓았어요 · -" .. cost .. " G"
    end
    function handlers.MoveTable(S, c)
        if v2(S) then return handlers.Move(S, { table = c.table, x = c.x, y = c.y }) end
        local i = tonumber(c.table) or 0; local t = S.tables[i]
        if not t or S.open then return false, S.open and "영업 중에는 옮길 수 없어요" or nil end
        if t.dirty then return false, "먼저 자리를 치워요" end
        local x, y = api.Snap(tonumber(c.x) or 0, tonumber(c.y) or 0)
        if not api.PlaceOk(S, x, y, i) then return false, "다른 테이블과 너무 가까워요" end
        t.x = x; t.y = y
        return true, "테이블을 옮겼어요"
    end
    function handlers.BuyTool(S, c)
        local t = C.tools[c.tool]; if not t then return false end
        if v2(S) and S.open then return false, "밤에는 도구를 살 수 없어요" end
        -- 2026-12-13 (user: "가이드 중 남은 50G로 곡괭이나 도끼 중 하나를 2번 사버리면 가이드를 진행할 수 없어"): in the V2
        -- guide a tool already bought is not sold again (its step lets wood and stone be gathered, and a used tool could be
        -- bought a second time with the gold the other one needs); the guide's tools are one of each
        if v2(S) and api.TutOn(S) and S.had[c.tool] then
            local need = {}
            for _, k in ipairs(C.toolOrder) do if k ~= c.tool and not S.had[k] and api.GuidePass(S, "tool", k) then need[#need + 1] = C.tools[k].name end end
            return false, t.name .. (t.p == "이" and "은" or "는") .. " 이미 있어요" .. (#need > 0 and (" · 남은 돈으로 " .. table.concat(need, "·") .. "를 사요") or "")
        end
        local max = api.ToolMax(S, c.tool)
        if S.tools[c.tool] >= max or S.coins < t.cost then return false end
        S.coins = S.coins - t.cost; S.had[c.tool] = true; S.tools[c.tool] = max
        return true, t.name .. " 구매 · " .. max .. "번 쓸 수 있어요"
    end
    function handlers.UpTool(S, c)
        local t = C.tools[c.tool]; if not t then return false end
        -- V2 has no sturdier tools from the workshop: the smithy makes every new tool last longer
        if v2(S) then return false end
        if S.tier[c.tool] or not S.builds.workshop or S.coins < C.upCost then return false end
        S.coins = S.coins - C.upCost; S.tier[c.tool] = true
        if S.tools[c.tool] > 0 then S.tools[c.tool] = S.tools[c.tool] + 2 end
        return true, "튼튼한 " .. t.name .. " · " .. C.toolUsesUp .. "번 쓰고 수확 +1"
    end
    function handlers.BuyRice(S)
        if v2(S) then return handlers.BuyPed(S, { key = "rice" }) end
        if not api.Peddler(S) then return false end
        if (S.riceToday or 0) >= C.riceMax then return false, "오늘 팔 쌀은 다 팔렸어요" end
        if S.coins < C.rice then return false end
        S.coins = S.coins - C.rice; S.inv.rice = S.inv.rice + 1; S.riceToday = (S.riceToday or 0) + 1
        return true
    end
    function handlers.Fix(S, c)
        -- V2: the repair game must be passed (FixStart, then ConstructDone); Fix with c.scores does both at once
        if v2(S) then
            local ok, say = handlers.FixStart(S, c)
            if not ok then return false, say end
            return handlers.ConstructDone(S, c)
        end
        if S.builds.workshop or S.inv.wood < C.fix.wood or S.inv.stone < C.fix.stone then return false end
        S.inv.wood = S.inv.wood - C.fix.wood; S.inv.stone = S.inv.stone - C.fix.stone; S.builds.workshop = true
        return true, "목공소 수리 완료!"
    end
    function api.CanBuild(S, id)
        local b = C.blueprints[id]
        -- the four blueprints on their fixed plots are quick's; V2 builds with ConstructStart
        if v2(S) then return false end
        return b ~= nil and S.builds.workshop == true and not S.builds[id] and b.star <= S.star and S.inv.wood >= b.wood and S.inv.stone >= b.stone and S.coins >= b.cost
    end
    -- Building is two commands since 2026-11-14: BuildStart pays the wood, stone and coins when the panel opens, Build
    -- finishes it when the panel ends (a sturdy job gets buildBack coins back). Quitting gives nothing back. A lone
    -- "Build" with nothing started does both at once.
    -- x, y: where the player put it (2026-11-27); without them it goes on its old plot (tests, old callers)
    local function buildStart(S, id, x, y)
        local b = C.blueprints[id]
        if not api.CanBuild(S, id) then return false, "지을 수 없어요" end
        x, y = tonumber(x), tonumber(y)
        if x and y then local why = quickWhyNot(S, id, x, y); if why then return false, "여기에는 지을 수 없어요 · " .. why end end
        S.inv.wood = S.inv.wood - b.wood; S.inv.stone = S.inv.stone - b.stone; S.coins = S.coins - b.cost
        S.building = id; S.buildAt = (x and y) and { x = x, y = y } or nil
        return true
    end
    function handlers.BuildStart(S, c) return buildStart(S, c.id, c.x, c.y) end
    function handlers.BuildQuit(S) S.building = nil; S.buildAt = nil; return true end
    function handlers.Build(S, c)
        if v2(S) then return false, "지을 수 없어요" end
        if not S.building then
            local ok, say = buildStart(S, c.id)
            if not ok then return false, say end
        end
        local id = S.building; local b = C.blueprints[id]; S.building = nil
        local score = clamp(tonumber(c.score) or 0, 0, 100)
        local back = score >= C.buildBackScore and C.buildBack or 0
        S.coins = S.coins + back; S.builds[id] = true
        if S.buildAt then S.bpos = S.bpos or {}; S.bpos[id] = S.buildAt; S.buildAt = nil end
        if id == "garden" then S.nodes.carrot = C.nodeMax.carrot end
        if id == "mushlog" then S.nodes.mush = C.nodeMax.mush end
        return true, b.name .. " 완성! " .. b.effect .. (back > 0 and " · 튼튼하게 지어 " .. back .. " G 절약" or "")
    end
    function handlers.Claim(S)
        if not api.CanClaim(S) then return false end
        local g = api.Goal(S); S.star = g.star
        local opened = {}
        for _, id in ipairs(C.recipeOrder) do if C.recipes[id].star == S.star then opened[#opened + 1] = C.recipes[id].name end end
        local extra
        -- (the fixed-map camp only: a wide-land camp's endings come with its neighbours since 2026-12-13, handlers.Party)
        if S.star == 5 and not S.ended and not v2(S) then S.ended = true; extra = { ending = true } end
        -- V2: the ending is held at the big campfire when it stands (otherwise by the small fire)
        if extra and v2(S) then extra.bigfire = has(S, "bigfire") end
        return true, "★" .. S.star .. " 달성!" .. (#opened > 0 and " 새 요리: " .. table.concat(opened, ", ") or ""), extra
    end
    -- V2: every spot and gathering building full
    local function fillSpots(S)
        for _, k in ipairs(V.nodeOrder) do S.nodes[k] = api.SpotMax(S, k); S.regen[k] = 0 end
        for _, p in ipairs(S.placed) do local b = V.bld[p.type]; if b and b.node then p.stock = api.SpotMax(S, b.node, true); p.regen = 0 end end
    end
    function handlers.NextDay(S)
        if not S.settle then return false end
        -- the night keeps every spot's stock and regrowth; only the day's count of uses and the peddler's stock are new
        S.settle = nil; S.day = S.day + 1; S.shift = 0; S.guestsToday = 0; S.used = {}; S.riceToday = 0
        S.helped = {}; S.jobAt = {}
        if v2(S) then
            -- every spot starts the day full (2026-11-27): a day's tries equal a spot's stock now, so a spot left short the
            -- evening before would otherwise make the morning a wait for regrowth
            fillSpots(S)
            -- the neighbour welcomed last night moves in with the morning
            local was = S.party; S.party = nil; local moved = nbArrive(S, was)   -- only a camp saved with a party set
            pedSync(S); return true, S.day .. "일차 낮이에요 · 채집하고 지어요" .. (api.Peddler(S) and " · 행상이 왔어요" or "") .. moved
        end
        return true, S.day .. "일차 아침이에요" .. (api.Peddler(S) and " · 행상이 왔어요" or "")
    end

    -- ---- cheats: test tools (user request 2026-11-14, a port of the prototype's cheat drawer). Each one only edits the
    -- state the rules above already use. C.cheats = false switches all of them off (the client then hides its cheat
    -- button). The mini-game tools, fast walk and the state read-out are client-only and are not here. ----
    C.cheats = true
    C.cheatSpeeds = { 0, .5, 1, 2, 4, 8 }
    local function cheatState(S) S.cheat = S.cheat or { speed = 1 }; return S.cheat end
    local function fillNodes(S) if v2(S) then return fillSpots(S) end; for _, k in ipairs(C.nodeOrder) do if api.NodeOpen(S, k) then S.nodes[k] = C.nodeMax[k] end end end
    local function buildNow(S, id)
        S.builds[id] = true
        for node, need in pairs(C.nodeNeed) do if need == id then S.nodes[node] = C.nodeMax[node] end end
    end
    local function fillTools(S) for _, t in ipairs(C.toolOrder) do S.tier[t] = true; S.had[t] = true; S.tools[t] = api.ToolMax(S, t) end end
    local function hallIdle(S) return not S.open and #S.guests == 0 and api.DirtyTables(S) == 0 end
    -- After the ending (2026-11-29): the lock on building, clearing and decorating comes off (S.ext). The client sends
    -- this once the ending's pictures, sheet, fireworks and credits are closed. Nothing else of the camp changes.
    function handlers.Expand(S)
        if not v2(S) or S.ext or not S.ended then return false end
        if S.open then return false end
        S.ext = true; S.tut = #tutOf(S)
        if S.ped then S.ped.keys = nil end   -- the peddler's decorations are for sale from now on
        return true, "이제 건설·꾸미기가 모두 열렸어요", { expanded = true }
    end
    local function allTables(S) S.tables = {}; for i, t in ipairs(C.tableStart) do S.tables[i] = { x = t.x, y = t.y } end end
    local cheats = {}
    function cheats.coins(S, c)
        local n = clamp(math.floor(tonumber(c.n) or 0), 0, 100000)
        if n == 0 then S.coins = 0; return true, "돈을 비웠어요" end
        S.coins = S.coins + n; return true, "+" .. n .. " G"
    end
    -- (n: how much; 2026-12-13 the rating's gates run to thousands, so the cheat window has a +500 too)
    function cheats.rep(S, c) local n = math.floor(tonumber(c and c.n) or 20); S.rep = S.rep + n; return true, "평점 +" .. n end
    function cheats.mats(S) for _, k in ipairs({ "fish", "clam", "herb", "carrot", "mush", "rice" }) do S.inv[k] = S.inv[k] + 5 end; return true, "요리 재료 전부 +5" end
    function cheats.lumber(S) S.inv.wood = S.inv.wood + 10; S.inv.stone = S.inv.stone + 10; return true, "나무·돌 +10" end
    function cheats.invMax(S) for _, k in ipairs(C.items) do S.inv[k] = 99 end; return true, "재료를 전부 99개로 맞췄어요" end
    function cheats.invClear(S) for _, k in ipairs(C.items) do S.inv[k] = 0 end; return true, "재료를 비웠어요" end
    function cheats.star(S, c)
        -- the wide camp: the stage is fixed at c.n (0: it follows the neighbours again)
        if v2(S) then
            local n = clamp(math.floor(tonumber(c.n) or 0), 0, 5)
            S.stageFix = n > 0 and n or nil; syncV2(S)
            local open = {}
            for _, id in ipairs(C.recipeOrder) do if V.recipes[id].star <= S.star then open[#open + 1] = V.recipes[id].name end end
            return true, (n > 0 and (n .. "단계로 고정했어요") or ("단계를 이웃 수에 맞췄어요 · " .. S.star .. "단계")) .. " · 요리: " .. table.concat(open, ", ")
        end
        S.star = clamp(math.floor(tonumber(c.n) or 1), 1, 5)
        local names = {}
        for _, id in ipairs(C.recipeOrder) do if C.recipes[id].star <= S.star then names[#names + 1] = C.recipes[id].name end end
        return true, "★" .. S.star .. "로 맞췄어요 · 요리: " .. table.concat(names, ", ")
    end
    -- "엔딩 보기": the ending counts as seen, so that once its pictures are over the lock on building, clearing and
    -- decorating comes off as it does after the real one (handlers.Expand). 2026-11-29: the cheat used to play the
    -- pictures on the client only, and nothing was unlocked afterwards.
    function cheats.ended(S) S.ended = true; return true end
    -- fills the three conditions of the next rating; the rating itself is still claimed the normal way
    function cheats.goal(S)
        if v2(S) then return false, "별 등급은 없어졌어요 · 이웃을 들이면 단계가 올라요" end
        local g = api.Goal(S); if not g then return false, "이미 ★5예요" end
        S.rep = math.max(S.rep, g.rep); S.best = math.max(S.best, g.shift)
        if g.q then S.topq[g.dish] = math.max(S.topq[g.dish] or 0, g.q) else S.served[g.dish] = math.max(S.served[g.dish] or 0, g.serve) end
        return true, "★" .. g.star .. " 조건을 채웠어요 · " .. (S.open and "마감한 뒤에 받을 수 있어요" or "왼쪽 위 별을 눌러요")
    end
    function cheats.build(S, c)
        local id = c.id
        if id ~= "workshop" and not C.blueprints[id] then return false end
        if S.builds[id] then return false, "이미 지었어요" end
        buildNow(S, id)
        return true, (id == "workshop" and "목공소" or C.blueprints[id].name) .. " 완성"
    end
    -- all five tables on their first cells, whatever the rating allows; not while anyone sits or a table is dirty
    function cheats.tables(S)
        if not hallIdle(S) then return false, "영업 중이거나 손님·치울 자리가 있으면 바꿀 수 없어요" end
        allTables(S); return true, "테이블 " .. #S.tables .. "개를 놓았어요"
    end
    function cheats.tools(S) fillTools(S); return true, "도구를 모두 강화해서 채웠어요" end
    function cheats.tut(S) S.tut = #tutOf(S); return true, "가이드를 건너뛰었어요" end
    function cheats.all(S)
        -- Single / Multi: "전부 열기" lays out the prototype's finished camp (다 지은 캠핑장, cheats.pretty below)
        if v2(S) then return cheats.pretty(S) end
        S.star = 5; buildNow(S, "workshop")
        for _, id in ipairs(C.blueprintOrder) do buildNow(S, id) end
        fillTools(S); cheats.mats(S); cheats.lumber(S); S.coins = S.coins + 1000; S.tut = #tutOf(S)
        if hallIdle(S) then allTables(S) end
        return true, "전부 열었어요 · ★5, 시설, 도구, 재료, 1000 G"
    end
    function cheats.shift(S) if not S.open or S.closing then return false, "영업 중이 아니에요" end; S.left = S.left + 60; return true, "영업 시간 +60초" end
    function cheats.close(S)
        if not S.open or S.closing then return false, "영업 중이 아니에요" end
        if api.TutOn(S) then return false, "가이드 중에는 마감 시간이 멈춰 있어요 · 가이드를 건너뛰면 흘러요" end
        S.left = 0; return true, "영업을 바로 마감해요"
    end
    function cheats.day(S)
        if S.open then return false, "영업을 마친 뒤에 넘길 수 있어요" end
        S.settle = nil; S.day = S.day + 1; S.shift = 0; S.guestsToday = 0; S.used = {}; S.riceToday = 0
        S.helped = {}; S.jobAt = {}
        if v2(S) then fillSpots(S) end
        return true, S.day .. "일차로 넘겼어요" .. (api.Peddler(S) and " · 행상이 왔어요" or "") .. (v2(S) and (function() local was = S.party; S.party = nil; return nbArrive(S, was) end)() or "")
    end
    function cheats.guest(S)
        if not S.open or S.closing then return false, "영업 중에만 부를 수 있어요" end
        if api.FreeTables(S) == 0 then return false, "빈 테이블이 없어요" end
        if not spawnGuest(S) then return false, "재료가 없어 주문할 요리가 없어요" end
        S.lastSpawn = S.now; return true, "손님을 불렀어요"
    end
    -- one 95-mark plate for every waiting order that has no plate on the counter yet
    function cheats.plates(S)
        local want, n = {}, 0
        for _, g in ipairs(S.guests) do if (g.state == "walk" or g.state == "sit") and not g.coming then want[g.dish] = (want[g.dish] or 0) + 1 end end
        for _, p in ipairs(S.plates) do if want[p.dish] then want[p.dish] = want[p.dish] - 1 end end
        for _, dish in ipairs(C.recipeOrder) do
            for _ = 1, want[dish] or 0 do S.plates[#S.plates + 1] = { dish = dish, q = 95 }; n = n + 1 end
        end
        if n == 0 then return false, "기다리는 주문이 없거나 접시가 이미 있어요" end
        return true, "주문에 맞춰 95점 접시 " .. n .. "개를 조리대에 올렸어요"
    end
    function cheats.refill(S) fillNodes(S); S.used = {}; return true, "채집 지점을 모두 채우고 오늘 횟수도 되돌렸어요" end
    -- V2 (the prototype's cheats): every neighbour moved in (all zones open), decorations taken
    -- away (ground tiles stay). bfree: building, mending and decorating cost nothing (api.Free).
    function api.Free(S) return S.cheat ~= nil and S.cheat.bfree == true end
    function cheats.trees(S)
        if not v2(S) then return false end
        -- every neighbour who has not moved in yet does so now (2026-12-07: trees go with their zone, not one by one)
        local n = 0
        for _, id in ipairs(V.nbOrder) do if not (S.nb and S.nb[id]) then nbArrive(S, id); n = n + 1 end end
        S.party = nil
        S.ended = true; S.fin = true   -- (both endings count as seen: the cheat plays neither)
        return true, "이웃 " .. n .. "집이 정착해 모든 구역이 열렸어요"
    end
    function cheats.clearDecor(S)
        if not v2(S) then return false end
        local keep, n = {}, 0
        for _, p in ipairs(S.placed) do local d = V.dec[p.type]; if d and not d.ground then n = n + 1 else keep[#keep + 1] = p end end
        S.placed = keep
        return true, "꾸미기 " .. n .. "개를 지웠어요"
    end
    -- "다 지은 캠핑장" (the prototype's showcase, camp3d_game.html SHOW): everything open and laid out by hand in the mood of
    -- a lantern-lit night market. S.extra = { props (gate, stall, blossom tree), wires (string lights) } is dressing the
    -- client draws; trees and props in the way are cut.
    -- 2026-12-09 (user: "영역이 확장된 것을 기준으로 다 지은 캠핑장 다시 꾸며줘", "재미스미스 게임에도 똑같이"): laid out
    -- again for the land that reaches north, with every zone open.
    -- 2026-12-12 (user: "재미스미스 다지은캠핑장 치트를 현재 이웃에 맞춰 다시 만들어줘"): laid out a third time round the
    -- eight neighbours as they are now. Every house stands at its zone's first house place (V.nb[id].house[1], where the
    -- zone faces the camp), not at a place of its own here any more, and its yard (FMClient A.NB_YARD and the neighbour's
    -- rounds, A.NB_PATTERNS) is kept free: yardOf below is that ground, and anything of the layout that would fall in a
    -- yard or under a building is left out. So the left of the camp is a village of houses joined by earth lanes (north
    -- lane below the spring and cat houses, west lane between the houses' rows, a forest walk over the deep north); the
    -- farms fill the ground the houses leave (between the cat's and the fox's houses, the far west, and the southwest
    -- corner), the night market moves below the squirrel's and the rabbit's houses along a stone street, with the big
    -- fire in its middle, and the beach and the lighthouse stay.
    local SHOW = {
        clear = { { -.84, .17, -.02, 1.3 }, { .02, .92, .92, 1.72 }, { -.84, 1.18, .02, 1.72 },
            { -1.1, -.1, -.84, 1.9 }, { -1.1, -.1, -.02, .17 }, { -1.1, 1.66, .68, 1.9 } },
        build = {
            -- farms: between the cat's and the fox's houses, down the far west, and in the southwest corner
            { "well", -.56, .33 }, { "mushlog", -.76, .33 }, { "smithy", -.98, .36 }, { "quarry", -.98, .64 },
            { "woodshed", -.98, 1.1 }, { "dock", -.98, 1.38 },
            { "garden", -.78, 1.07 }, { "garden", -.6, 1.07 }, { "herbbed", -.78, 1.33 }, { "garden", -.6, 1.33 },
            -- north of the camp, between the otter's and the raccoon's houses, and beside the owl's
            { "herbbed", .12, -.06 }, { "herbbed", .32, -.06 }, { "mushlog", .13, -.37 }, { "dryrack", .98, -.6 },
            -- the hall, and the big fire in the middle of the night market below the houses
            { "stage", .15, .66 }, { "bench", .2, .89 }, { "sign", .17, .43 }, { "oven", .63, .94 }, { "bigfire", .22, 1.69 },
            { "campfire", .63, 1.5 },
            -- the beach down to the lighthouse
            { "clambed", .76, .52 }, { "tent", .79, .76 }, { "deck", .79, 1.0 }, { "pier", .79, 1.28 }, { "lighthouse", .85, 1.7 } },
        tables = { { .33, .58 }, { .48, .56 }, { .63, .6 }, { .36, .74 }, { .52, .75 } },
        deco = { { "pot", .7, .9 }, { "woodpile", .22, .33 }, { "chime", .63, .24 },
            -- the night market
            { "woodpile", .08, 1.77 }, { "woodpile", .36, 1.77 }, { "chime", -.31, 1.63 }, { "chime", -.09, 1.63 }, { "pot", -.53, 1.63 },
            { "pot", .56, 1.62 }, { "glowmush", .6, 1.76 },
            -- the village and the farms
            { "woodpile", -.88, .48 }, { "pot", -.88, .78 }, { "glowmush", -.69, 1.48 }, { "pot", -.88, 1.48 }, { "chime", -.52, .45 },
            { "woodpile", -.75, 1.79 }, { "pot", -.85, 1.78 }, { "pot", -.4, 1.79 }, { "glowmush", -.2, 1.8 },
            -- the forest walk over the deep north, and the cape
            { "glowmush", -.7, -.45 }, { "glowmush", -.62, -.6 }, { "glowmush", -.38, -.6 }, { "glowmush", -1.0, -.15 }, { "glowmush", -1.0, .05 },
            { "pot", .05, -.6 }, { "chime", .26, -.15 },
            { "woodpile", 1.16, -.56 }, { "glowmush", 1.24, -.62 } },
        -- stone for the main ways and the market street, earth for the village lanes and the forest walk, sand on the beach and the cape
        paths = {
            { { .05, 1.0 }, { .46, 1.0 } },                                              -- the front way: west lane to the guests' road
            { { -.9, .92 }, { -.04, .92 }, { .05, 1.0 } },                               -- west lane (below the bear's and the fox's houses)
            { { .08, .22 }, { -.95, .22 } },                                             -- north lane (below the otter's and the cat's houses)
            { { -.41, .22 }, { -.41, .92 } },                                            -- between the bear's and the fox's houses
            { { -.48, .92 }, { -.48, 1.56 } },                                           -- past the rabbit's house to the market
            { { -.9, 1.56 }, { .46, 1.56 } },                                            -- the market street
            { { -.95, .22 }, { -.95, -.5 }, { .2, -.5 }, { .2, -.2 } },                  -- the forest walk over the deep north
            { { .03, -.2 }, { .42, -.2 }, { .44, -.24 } },                               -- north lane to the owl's door
            { { .32, .44 }, { .32, .16 }, { .3, -.2 } },                                 -- from the hall up past the workshop
            { { .62, .08 }, { .5, .16 }, { .32, .16 } },                                 -- the raccoon's door to the camp
            { { -.16, .12 }, { -.16, .22 } },                                            -- the otter's door to the north lane
            { { .66, .4 }, { .66, 1.12 } }, { { .54, 1.16 }, { .68, 1.13 } },             -- the beach way
            { { .66, 1.12 }, { .7, 1.38 }, { .78, 1.58 } },                              -- down the beach to the lighthouse
            { { .76, -.5 }, { 1.22, -.5 } } },                                           -- along the cape
        pathKind = { "stonepath", "path", "path", "path", "path", "stonepath", "path", "path", "stonepath", "stonepath", "path",
            "stonepath", "sand", "sand", "sand" },
        lamps = { { -.9, .19 }, { -.65, .19 }, { -.25, .19 }, { 0, .19 }, { -.85, .89 }, { -.6, .89 }, { -.25, .89 }, { -.05, .89 },
            { -.85, 1.53 }, { -.6, 1.53 }, { -.3, 1.53 }, { -.05, 1.53 }, { .15, 1.53 }, { .38, 1.53 },
            { -.41, .45 }, { -.41, .7 }, { -.48, 1.2 }, { -.48, 1.4 },
            { -.95, -.1 }, { -.95, -.35 }, { -.7, -.53 }, { -.4, -.53 }, { -.1, -.53 }, { .2, -.35 }, { .08, -.23 }, { .25, -.23 },
            { .3, .3 }, { .3, .02 }, { .5, .13 }, { .12, .97 }, { .27, .97 },
            { .71, .45 }, { .6, .95 }, { .2, .52 }, { .71, .7 }, { .66, 1.12 }, { .68, 1.32 },
            { .8, -.53 }, { 1.16, -.53 } },
        grass = { { .06, -.25 }, { .24, -.3 }, { .02, -.45 }, { .2, -.62 }, { -.3, -.6 }, { -.62, -.42 }, { -.84, -.6 }, { -1.0, -.4 },
            { .22, .05 }, { .42, .06 }, { -.3, .27 }, { -.66, .2 }, { -.52, .62 }, { -.9, .9 }, { -.52, .98 }, { -.3, 1.0 },
            { -.68, 1.2 }, { -.9, 1.25 }, { -.55, 1.5 }, { -.6, 1.8 }, { 0, 1.79 }, { .48, 1.7 }, { .88, 1.0 }, { .6, 1.42 } },
        flowers = { { .22, -.32 }, { .02, -.3 }, { -.1, -.62 }, { -.5, -.42 }, { .38, .05 }, { -.28, .27 }, { -.6, .2 },
            { -.52, .78 }, { -.2, .98 }, { -.7, .97 }, { -.7, 1.2 }, { -.4, 1.62 }, { -.18, 1.62 }, { .14, 1.62 }, { .3, 1.62 },
            { .63, .24 }, { .72, .84 }, { .6, 1.36 }, { -.99, .2 }, { -.99, 1.24 }, { -.55, 1.81 }, { .22, 1.8 } },
        stars = { { .05, 1.0 }, { .46, 1.0 }, { .46, 1.56 }, { -.48, 1.56 }, { -.9, 1.56 }, { -.48, .92 }, { -.41, .92 }, { -.9, .92 },
            { -.41, .22 }, { -.95, .22 }, { .08, .22 }, { -.16, .22 }, { -.95, -.5 }, { .2, -.5 }, { .2, -.2 }, { .03, -.2 }, { .42, -.2 },
            { .32, .16 }, { .32, .44 }, { .62, .08 }, { .66, .4 }, { .66, .82 }, { .32, .45 }, { .68, .45 }, { .46, .86 }, { .6, .86 },
            { .02, 1.6 }, { .42, 1.6 }, { .66, 1.12 }, { .78, 1.58 } },
        props = { { k = "gate", x = .5, y = 1.2 }, { k = "gate", x = .02, y = .95, s = .8 }, { k = "gate", x = .61, y = 1.17, s = .7 }, { k = "gate", x = .32, y = .1, s = .8 },
            { k = "gate", x = .46, y = 1.5, s = .8 },
            -- the night market's stalls along the street, on both sides of the big fire
            { k = "stall", x = -.42, y = 1.66 }, { k = "stall", x = -.2, y = 1.66, f = true }, { k = "stall", x = .02, y = 1.66 }, { k = "stall", x = .42, y = 1.66, f = true },
            { k = "sakuraC", x = -.62, y = 1.72, s = 1.4 }, { k = "sakuraB", x = .55, y = 1.8, s = 1.3, f = true },
            { k = "sakuraB", x = .4, y = .2, s = 1.1 },
            { k = "sakuraC", x = -.98, y = .5, s = 1.5 }, { k = "sakuraB", x = -.98, y = .8, s = 1.6, f = true }, { k = "sakuraC", x = -.98, y = 1.24, s = 1.5 },
            { k = "sakuraB", x = -.66, y = .62, s = 1.3 },
            -- the far edges: blossom trees behind the northern land and down the west side
            { k = "sakuraC", x = -.96, y = -.68, s = 1.55 }, { k = "sakuraB", x = -.64, y = -.7, s = 1.45, f = true }, { k = "sakuraC", x = -.44, y = -.69, s = 1.5 }, { k = "sakuraB", x = -.22, y = -.7, s = 1.4, f = true },
            { k = "sakuraC", x = 0, y = -.69, s = 1.5 }, { k = "sakuraB", x = .2, y = -.7, s = 1.45, f = true },
            { k = "sakuraC", x = .84, y = -.7, s = 1.35 }, { k = "sakuraB", x = 1.06, y = -.7, s = 1.4, f = true }, { k = "sakuraC", x = 1.26, y = -.6, s = 1.3 },
            { k = "sakuraB", x = -1.0, y = -.3, s = 1.5 }, { k = "sakuraC", x = -1.0, y = -.05, s = 1.4, f = true },
            { k = "sakuraB", x = -1.0, y = 1.78, s = 1.5, f = true }, { k = "sakuraC", x = -.3, y = 1.81, s = 1.3 } },
        wires = { { { -.46, 1.6 }, { -.02, 1.6 } }, { { .02, 1.6 }, { .46, 1.6 } },
            { { -.9, .2 }, { -.45, .2 } }, { { -.9, .95 }, { -.5, .95 } } } }
    -- the ground neighbour id's house and yard take (x0, y0, x1, y1): the house, its things round it and the neighbour's
    -- rounds (FMClient: the yard runs away from the side the neighbour stands on, f; up to .23 that way and .14 the other,
    -- and from the house's back to .32 in front of it)
    local function yardOf(h) local f = h[1] < .44 and -1 or 1; local a, b = h[1] + f * .25, h[1] - f * .17; return math.min(a, b), h[2] - .13, math.max(a, b), h[2] + .34 end
    function cheats.pretty(S)
        if not v2(S) then return false end
        -- a camp whose ending has not been seen is unlocked by this, as if it had been (2026-11-29)
        local widened = not S.ext
        if not hallIdle(S) then return false, "낮에 손님과 치울 자리가 없을 때 할 수 있어요" end
        if widened then S.ext = true; if S.ped then S.ped.keys = nil end end
        if not hallIdle(S) then return false, "낮에 손님과 치울 자리가 없을 때 할 수 있어요" end
        S.tut = #tutOf(S); S.star = 5; S.rep = math.max(S.rep, 11200); S.repBest = math.max(S.repBest or 0, 11200); S.builds.workshop = true; S.ended = true
        fillTools(S); S.coins = math.max(S.coins, 1000)
        for _, k in ipairs({ "fish", "clam", "herb", "carrot", "mush", "rice" }) do S.inv[k] = math.max(S.inv[k] or 0, 8) end
        S.inv.wood = math.max(S.inv.wood, 30); S.inv.stone = math.max(S.inv.stone, 30)
        S.placed = {}; S.tables = {}
        for i, t in ipairs(SHOW.tables) do S.tables[i] = { x = t[1], y = t[2] } end
        -- the yards of the eight houses, and what is kept clear of them and of the buildings
        local yards = {}
        for _, id in ipairs(V.nbOrder) do yards[#yards + 1] = { yardOf(V.nb[id].house[1]) } end
        local function inYard(x, y, m) m = m or 0; for _, r in ipairs(yards) do if x > r[1] - m and x < r[3] + m and y > r[2] - m and y < r[4] + m then return true end end; return false end
        local fb = V.foot.bld
        local function underBuilding(x, y) for _, p in ipairs(S.placed) do if not V.dec[p.type] and math.abs(x - p.x) < fb[1] and math.abs(y - p.y) < fb[2] then return true end end; return false end
        local function put(t, x, y) S.seq = S.seq + 1; local p = { id = S.seq, type = t, x = x, y = y }; S.placed[#S.placed + 1] = p; return p end
        local function free(x, y) return not inYard(x, y) and not underBuilding(x, y) end
        local nb, nd = 0, 0
        for _, b in ipairs(SHOW.build) do
            if not inYard(b[2], b[3], -.02) then local p = put(b[1], b[2], b[3]); nb = nb + 1; local d = V.bld[b[1]]; if d and d.node then p.stock = V.bmax[d.node]; p.regen = 0 end end
        end
        for _, d in ipairs(SHOW.deco) do if free(d[2], d[3]) then put(d[1], d[2], d[3]); nd = nd + 1 end end
        -- the paths as tiles every 28 px (of 1280 x 720), none in a yard or under a building
        for pi, pa in ipairs(SHOW.paths) do
            local k = SHOW.pathKind[pi] or "path"
            for i = 2, #pa do
                local a, b = pa[i - 1], pa[i]
                local n = math.max(1, math.floor(math.sqrt(((b[1] - a[1]) * 1280) ^ 2 + ((b[2] - a[2]) * 720) ^ 2) / 28 + .5))
                for j = (i > 2 and 1 or 0), n do
                    local x, y = a[1] + (b[1] - a[1]) * j / n, a[2] + (b[2] - a[2]) * j / n
                    if free(x, y) then put(k, x, y) end
                end
            end
        end
        -- grass clumps and flower beds, always the same (the prototype's rngOf(7))
        local s = 7 * 9301 + 49297
        local function rr() s = s * 16807 % 2147483647; return s / 2147483647 end
        local function patch(k, c, n, sp) for _ = 1, n do local a, d = rr() * 6.28, math.sqrt(rr()) * sp; local x, y = c[1] + math.cos(a) * d, c[2] + math.sin(a) * d * 1.3; if free(x, y) then put(k, x, y) end end end
        for _, c in ipairs(SHOW.grass) do patch("grass", c, 1, .02) end   -- a pile of leaves is a prop now (2026-11-29): one a spot
        for _, c in ipairs(SHOW.flowers) do patch("flowers", c, 5, .035) end
        local lamps, stars, props, wires = {}, {}, {}, {}
        for _, p in ipairs(SHOW.lamps) do if free(p[1] + .012, p[2] + .035) then put("lantern", p[1] + .012, p[2] + .035); lamps[#lamps + 1] = p end end
        for _, p in ipairs(SHOW.stars) do if free(p[1] + .028, p[2] + .03) then put("starlamp", p[1] + .028, p[2] + .03); stars[#stars + 1] = p end end
        for _, p in ipairs(SHOW.props) do if not inYard(p.x, p.y, .04) then props[#props + 1] = p end end
        for _, w in ipairs(SHOW.wires) do if not inYard(w[1][1], w[1][2]) and not inYard(w[2][1], w[2][2]) then wires[#wires + 1] = w end end
        S.extra = { props = props, wires = wires }
        -- open the clearings and take away any tree, rock or prop (not the tent) standing in front of something placed
        local spots = {}
        for _, p in ipairs(props) do spots[#spots + 1] = { p.x, p.y, .07 } end
        for _, list in ipairs({ lamps, stars }) do for _, p in ipairs(list) do spots[#spots + 1] = { p[1], p[2], .03 } end end
        for _, w in ipairs(wires) do for _, p in ipairs(w) do spots[#spots + 1] = { p[1], p[2], .03 } end end
        local n = 0
        for _, o in ipairs(api.Land(S)) do
            local gone = false
            if o.k ~= "tent" and not o.gone then
                if o.w then for _, r in ipairs(SHOW.clear) do if o.x > r[1] and o.x < r[3] and o.y > r[2] and o.y < r[4] then gone = true end end end
                if not gone then for _, p in ipairs(S.placed) do
                    local f = V.dec[p.type] and V.foot.dec or V.foot.bld
                    if math.abs(o.x - p.x) < f[1] + .03 and o.y > p.y - f[2] * 2.2 and o.y < p.y + f[2] + .02 then gone = true; break end
                end end
                if not gone then for _, t in ipairs(S.tables) do if math.abs(o.x - t.x) < .09 and math.abs(o.y - t.y) < .09 then gone = true end end end
                if not gone then for _, q in ipairs(spots) do if math.abs(o.x - q[1]) < q[3] + .03 and math.abs(o.y - q[2]) < .08 then gone = true end end end
                if not gone and inYard(o.x, o.y) then gone = true end
            end
            if gone then S.cut[key(o.id)] = true; n = n + 1 end
        end
        -- every neighbour lives here already, each house at its zone's first house place (the one that faces the camp)
        for _, id in ipairs(V.nbOrder) do
            if not (S.nb and S.nb[id]) then nbArrive(S, id) end
            local h = V.nb[id].house[1]; S.nb[id].x = h[1]; S.nb[id].y = h[2]
        end
        S.houseV = V.houseV; S.party = nil
        return true, "다 지은 캠핑장 · 이웃 " .. #V.nbOrder .. "집 · 건물 " .. nb .. "채 · 꾸미기 " .. nd .. "개 · 테이블 " .. #SHOW.tables .. "개 · 노점·문·벚나무 " .. #props .. "개", { look = { .2, 1.3 }, expanded = widened or nil }
    end
    local flagNames = { peddler = "행상 매일 오기", patient = "손님 무한 대기", nodes = "채집 무제한", tools = "도구 안 닳음",
        bfree = "건설·꾸미기 공짜", bskip = "건설 게임 건너뛰기" }
    function cheats.flag(S, c)
        local name = flagNames[c.key]; if not name then return false end
        local ch = cheatState(S); ch[c.key] = not ch[c.key]
        return true, name .. (ch[c.key] and " 켬" or " 끔")
    end
    function cheats.speed(S, c)
        local n = tonumber(c.n)
        for _, v in ipairs(C.cheatSpeeds) do
            if v == n then cheatState(S).speed = v; return true, "시간 속도 " .. (v == 0 and "정지" or (v .. "x")) end
        end
        return false
    end
    function handlers.Cheat(S, c)
        if not C.cheats then return false, "치트가 꺼져 있어요" end
        local f = cheats[c.op]; if not f then return false end
        return f(S, c)
    end

    -- Runs one client command. Returns ok, a line to show (or nil) and optional extra result fields.
    -- In the guide the clock stands still, so the shift is closed by hand at the guide's own step. Guests still waiting
    -- go home without a rating penalty; a guest who is eating finishes first.
    function handlers.Close(S)
        if not S.open or S.closing then return false, S.closing and "남은 손님이 가고 자리를 치우면 정산해요" or nil end
        -- V2: past the guide the night can always be closed by hand (not in its first second, against a double press)
        local early = false
        if not api.TutOn(S) then
            if not v2(S) then return false, "영업 중이에요 · " .. math.ceil(S.left) .. "초 뒤에 자동으로 마감해요" end
            if S.now - (S.openedAt or 0) <= V.closeAfter then return false end
            early = true
        else S.did.close = true end
        S.closing = true
        for _, g in ipairs(S.guests) do if (g.state == "sit" or g.state == "walk") and not g.coming then g.state = "leave"; g.t = 0 end end
        return true, (early and "일찍 마감해요" or "영업을 마감해요") .. " · 식사가 끝난 자리를 치우면 정산해요"
    end
    -- Skipping the guide takes back the gold it gave (what was bought with it stays); a guide payment still waiting on a
    -- table becomes the dish's plain price.
    -- Skipping keeps what the guide has given so far, its gold and its tools (2026-11-29: the gold was taken back), and
    -- gives nothing more: a tool it had not handed out yet is bought at the workshop.
    -- the gramophone plays another record
    function handlers.Tune(S, c)
        if not v2(S) or not has(S, "gramophone") then return false, "축음기를 먼저 놓아요" end
        for _, t in ipairs(C.tunes) do
            if t.id == c.tune then S.tune = t.id; return true, t.id == "" and "캠핑장 기본 음악으로 돌아왔어요" or (t.name .. "을(를) 틀었어요") end
        end
        return false, "없는 곡이에요"
    end
    function handlers.SkipGuide(S)
        if not api.TutOn(S) then return false end
        -- (the old one-screen camp of the rule tests, quick, still gives the guide's gold back)
        local lost = v2(S) and 0 or math.min(S.coins, S.gcoins or 0)
        S.coins = S.coins - lost; S.gcoins = 0
        for _, t in ipairs(S.tables) do if t.dirty and t.dirty.guide then t.dirty.pay = t.dirty.sale; t.dirty.guide = nil end end
        for _, g in ipairs(S.guests) do if g.due and g.due.guide then g.due.pay = g.due.sale; g.due.guide = nil end end
        S.tut = #tutOf(S)
        local none = {}
        local topic = "는"   -- (은/는 by the last name: a tool whose p is 이 ends in a consonant)
        if v2(S) then for _, t in ipairs(C.toolOrder) do if not S.had[t] then none[#none + 1] = C.tools[t].name; topic = C.tools[t].p == "이" and "은" or "는" end end end
        if not v2(S) then return true, "가이드를 건너뛰었어요" .. (lost > 0 and (" · 가이드에서 받은 " .. lost .. " G는 사라졌어요") or " · 이제 자유롭게 운영해요"), { lost = lost } end
        return true, "가이드를 건너뛰었어요 · 지금까지 받은 돈과 도구는 그대로예요" .. (#none > 0 and (" · " .. table.concat(none, "·") .. topic .. " 목공소에서 사요") or ""), { lost = 0 }
    end

    -- What the guide must allow for a command to run (nil = always: follow-ups of a panel, next day, cheats, skipping).
    local needOf = { Open = "open", Close = "close", Cook = "cook", Serve = "serve", Clean = "clean", BuyRice = "peddler", Claim = "star",
        UpTool = "workshop", Fix = "workshop", BuyTable = "workshop", MoveTable = "workshop", BuildStart = "workshop", Build = "workshop",
        -- V2 (the guide lets none of "build", "clear" and "peddler" through: they open when it ends)
        FixStart = "workshop", ConstructStart = "build", Construct = "build", Place = "build", Move = "build", Remove = "build",
        Party = "clear", BuyPed = "peddler", SellPed = "peddler" }
    function api.Need(c)
        local a = c.action
        if a == "Gather" or a == "GatherStart" then return "gather", c.node end
        if a == "BuyTool" then return "tool", c.tool end
        if a == "Place" and c.type == "table" then return "table" end   -- the V2 guide's table step lets only a table through
        return needOf[a]
    end
    -- The camp's one-line review at the ending (2026-11-27, user: "마지막에 게임 기록을 바탕으로 한줄평"). Every trait
    -- below gets a score from the camp's own record; the highest one gives the title, and the line always says the days,
    -- the dishes served and the favourite dish. Returns { title, line, facts = { days, served, fav, favN, best, built,
    -- decor, cut, left, earned, gathered } }.
    function api.Review(S)
        local rc, t = RC(S), S.tot or {}
        local served, fav, favN = 0, nil, 0
        for _, id in ipairs(C.recipeOrder) do
            local n = (S.served or {})[id] or 0; served = served + n
            if n > favN then fav, favN = id, n end
        end
        local built, decor = 0, 0
        for _, p in ipairs(S.placed or {}) do if V.bld[p.type] then built = built + 1 elseif V.dec[p.type] and not V.dec[p.type].ground then decor = decor + 1 end end
        local cut = 0; for _ in pairs(S.cut or {}) do cut = cut + 1 end
        local perfect = 0; for _, q in pairs(S.topq or {}) do if q >= 95 then perfect = perfect + 1 end end
        local f = { days = S.day, served = served, fav = fav and rc[fav].name or nil, favN = favN, best = S.best or 0, built = built,
            decor = decor, cut = cut, left = t.left or 0, earned = t.earned or 0, gathered = t.gathered or 0 }
        -- traits: score (higher wins, 0 = not this camp), title, what it says
        local traits = {
            { served >= 20 and (t.left or 0) == 0 and 3 or 0, "한 명도 돌려보내지 않은 다정한 캠프지기", "기다리다 돌아간 손님이 한 명도 없었어요" },
            { S.day <= 6 and 2.6 or 0, "번개처럼 이웃을 맞은 캠프지기", S.day .. "일 만에 첫 이웃을 맞았어요" },
            { decor >= 8 and 1 + decor / 10 or 0, "캠핑장을 꾸민 감성 장인", "꾸미기 " .. decor .. "개로 캠핑장을 물들였어요" },
            { cut >= 25 and 1 + cut / 40 or 0, "숲을 일군 개척자", "숲 " .. cut .. "그루만큼 캠핑장을 넓혔어요" },
            { perfect >= 3 and 1.2 + perfect / 5 or 0, "완벽을 굽는 요리사", perfect .. "가지 요리를 거의 완벽하게 냈어요" },
            { (t.gathered or 0) >= 150 and 1 + (t.gathered or 0) / 300 or 0, "부지런한 채집가", "재료를 " .. (t.gathered or 0) .. "개나 모았어요" },
            { built >= 12 and 1 + built / 20 or 0, "마을을 세운 건축가", "시설 " .. built .. "곳을 지었어요" },
            { S.day >= 12 and 1.1 or 0, "느긋하게 즐긴 캠프지기", S.day .. "일 동안 천천히 캠핑장을 키웠어요" },
            { 0.5, "숲속 식당의 캠프지기", "평점 " .. (S.repBest or S.rep or 0) .. "까지 올렸어요" } }
        local pick = traits[#traits]
        for _, tr in ipairs(traits) do if tr[1] > pick[1] then pick = tr end end
        local line = S.day .. "일 동안 손님에게 요리 " .. served .. "접시를 냈어요" .. (fav and (" · 가장 사랑받은 메뉴는 " .. rc[fav].name .. "(" .. favN .. "접시)") or "") .. " · " .. pick[3] .. "."
        return { title = pick[2], line = line, facts = f }
    end
    -- What the client needs to draw a V2 camp and cannot work out from the state alone (2026-11-22): the server puts it
    -- into S.ui before every snapshot, so the client mirrors none of the V2 formulas.
    function api.View(S)
        if not v2(S) then return nil end
        local u = { tableCap = api.TableCap(S), peddler = api.Peddler(S), canClaim = api.CanClaim(S), canCook = api.CanCook(S),
            shift = api.ShiftNow(S), mood = api.Mood(S), uses = {}, regen = {}, toolMax = {}, make = {}, cost = {}, open = {}, count = {}, ped = {} }
        for _, k in ipairs(C.nodeOrder) do u.uses[k] = api.UsesLeft(S, k); u.regen[k] = api.RegenTime(S, k) end
        -- what one spot holds: base spot, a gathering building's (the well adds to herb, carrot, mushroom)
        u.max = {}; for k in pairs(V.bmax) do u.max[k] = { api.SpotMax(S, k), api.SpotMax(S, k, true) } end
        for _, t in ipairs(C.toolOrder) do u.toolMax[t] = api.ToolMax(S, t) end
        for _, id in ipairs(C.recipeOrder) do u.make[id] = api.CanMake(S, id) end
        u.specialRep = V.specialRep; u.special = v2(S) and not api.TutOn(S); u.cookMax = v2(S) and V.cookMax or 100; u.specialMax = V.specialMax
        u.repAt = V.repAt; u.repBy = V.repBy; u.tipAt = V.tipAt; u.tipBy = V.tipBy
        u.make2 = {}; for _, id in ipairs(C.recipeOrder) do u.make2[id] = v2(S) and not api.TutOn(S) and api.CanMake(S, id, 2) end
        for _, t in ipairs(V.bldOrder) do u.cost[t] = api.CostOf(S, t); u.open[t] = api.Unlocked(S, t); u.count[t] = count(S, t) end
        for _, t in ipairs(V.decOrder) do u.cost[t] = api.CostOf(S, t); u.open[t] = api.Unlocked(S, t) end
        u.cost.table = api.CostOf(S, "table") or 0
        if u.peddler then
            u.ped = api.PedList(S)
            u.sell = { left = api.SellLeft(S), qty = V.ped.buyQty, price = {} }
            for _, k in ipairs(C.items) do u.sell.price[k] = api.SellPrice(k) end
        end
        -- neighbours: for every zone whether it is open, whether its neighbour lives there, whether the party is tonight,
        -- and why a party cannot be set now (nil: it can)
        u.nb = {}
        for _, id in ipairs(V.nbOrder) do u.nb[id] = { open = nbOpen(S, id), home = (S.nb ~= nil and S.nb[id] ~= nil), tonight = S.party == id, why = api.NbWhy(S, id),
            lock = api.NbPrev(id) ~= nil and not (S.nb ~= nil and S.nb[api.NbPrev(id)] ~= nil) } end
        u.calm = api.Calm(S)
        u.fin = S.fin == true
        if S.ended then u.review = api.Review(S) end
        return u
    end

    function api.Command(S, c)
        local h = type(c) == "table" and handlers[c.action] or nil
        if not h then return false, nil end
        local kind, id = api.Need(c)
        if kind and not (c.action == "Build" and S.building) and not api.GuidePass(S, kind, id) then
            -- V2: the open button says its own line while the guide's night cannot be closed yet
            if c.action == "Close" and v2(S) and S.open and not S.closing then return false, "가이드 중에는 마감 시간이 흐르지 않아요" end
            return false, C.guideSay
        end
        local ok, say, extra = h(S, c)
        if ok then
            S.rev = S.rev + 1
            if v2(S) then syncV2(S) end
            advanceTut(S)
        end
        return ok, say, extra
    end
    return api
end
