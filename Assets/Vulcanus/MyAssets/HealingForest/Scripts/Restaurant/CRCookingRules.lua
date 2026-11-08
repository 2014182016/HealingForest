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
    api.Config={bagCapacity=12,daily={Fish=3,Clam=3,Herb=3},fishCount=3,fishSpeed=.65,fishRadius=.075,
        nodes={Fish={"Fish1","Fish2"},Clam={"Clam1","Clam2","Clam3"},Herb={"Herb1","Herb2","Herb3"}},
        spearDelay=.3,spearCooldown=.9,heatRate=12,
        -- GDD V4 0.6 / 6.3 fish prep: three gestures in panel-normalized space (cut_bg_v1 marks).
        -- near = full marks, far = zero, linear between. Tolerances and the swipe window are [hypothesis].
        cut={head={x=.305,y=.39},belly={x1=.363,x2=.702,y=.217},bones={{x=.514,y=.436},{x=.63,y=.426}},
            tapNear=.03,tapFar=.15,boneNear=.025,boneFar=.12,swipeMin=.12,swipeFast=1,swipeSlow=2.5},
        -- GDD V4 0.6 / 6.3 grill thresholds: perfect 60-85, warning from 90, burnt (unsellable) at 100.
        grillReady=60,grillPerfectMax=85,grillWarn=90,grillBurnt=100,
        -- GDD V4 0.7 E1/E3/L9/E5 (2026-11-03): T1 (Scene anchor) and T2 are basic, T3/T4 cost 60/96 (no 154
        -- step). Seats are per person: each camp table seats tableSeats guests, standing at seatOffsets
        -- (south chair, then east chair, rotated with the table). Guests per day = customersPerPlayer x
        -- headcount + customersPerExtraTable per table beyond T1 (T2 counts) + customersPerTerrace per
        -- terrace. Menu registrations are limited by menuSlots (basic 2; slots 3/4 are later purchases).
        -- The T2 default spot and the seat offsets are [hypothesis]; terraces are not implemented yet.
        -- Chairs (user request 2026-11-06): the placed piece is a chair, not a table. One chair = one cell =
        -- one guest, who sits on it (seatOffsets 0, seatHeight above the ground). Keys stay "Table", "Table2"...
        -- for save compatibility. Four basic chairs, four more to buy (40/60/80/100 G), eight at most [hypothesis].
        basicTables=4,tableCosts={40,60,80,100},maxTables=8,tableSeats=1,
        -- 17 5.4 sinks: menu board slots 3/4 cost 120/300 beyond the basic menuSlots; bought at the closed summary.
        menuSlotCosts={120,300},maxMenuSlots=4,
        -- Table spots are cells of the hall grid the server reads from the Scene (CR_Layout/CR_TableHall);
        -- no world coordinate lives here. cellSize is the level grid step (19: 2 m cells). A table covers
        -- tableSpan cells along its length plus the cells its seats stand in. T1 snaps from its Scene
        -- anchor; a default table sits dCol/dRow cells from T1 (T2: three columns east, across the aisle).
        cellSize=2,tableSpan=1,
        -- Default chairs sit two cells apart around chair 1 (its Scene anchor): across the aisle and one row pair south.
        defaultTables={{id="Table2",dCol=2,dRow=0,rotation=0},{id="Table3",dCol=0,dRow=-2,rotation=0},{id="Table4",dCol=2,dRow=-2,rotation=0}},
        seatOffsets={{x=0,z=0}},seatHeight=.5,
        customersPerPlayer=3,customersPerExtraTable=1,customersPerTerrace=2,menuSlots=2,
        -- Guest flow (user request 2026-11-06): guests wait in line at the entry and fill free tables one at a
        -- time, entryGap seconds apart. A table takes guestsPerTable guests and is free again the moment its
        -- guest starts leaving, so the next one in line walks in at once. Values are [hypothesis].
        guestsPerTable=1,entryGap=1.2,
        -- Guest wait (GDD V4 0.5 / 7.1): a guest whose order is not served within guestWaitSeconds of ordering
        -- leaves without paying and without affinity, and counts as handled. 0 = guests wait forever. This is
        -- the default; the server's Inspector value (CRGameplayServer.GuestWaitSeconds) replaces it [hypothesis: 120].
        guestWaitSeconds=120,
        -- Guests order by taste (17 5.2, user request 2026-11-06): a guest type likes the dishes in this order
        -- and picks among the registered dishes with portions left, weighted likeWeights by rank (favourite
        -- first). The favourite earns the +5 taste bonus. Types repeat in this order over the day's guests.
        guests={{id="penguin1",likes={"HerbGrilledFish","HerbTea","ClamSoup"}},{id="penguin2",likes={"ClamSoup","HerbGrilledFish","HerbTea"}},
            {id="penguin3",likes={"HerbGrilledFish","ClamSoup","HerbTea"}}},
        likeWeights={6,3,1},
        entrySeconds=.4,walkSeconds=2,eatSeconds=3,exitSeconds=2,
        -- Movable furniture besides tables (user request 2026-11-06): cooking stations, the delivery counter,
        -- the bonfire take one hall cell each. A key is movable in a session only when the Scene has its
        -- group object (server: d.Layout.movable). Ingredient boxes are retired (user request 2026-11-08):
        -- every ingredient is stored at the Depot and carried to the stations one at a time.
        movable={"Prep","Grill","Soup","Kettle","Depot","Fire"},boxes={},
        pourRate=.6,pourMax=1.5,
        -- Wild nodes regrow one ingredient per respawnSeconds, day or night, up to their share [hypothesis].
        -- GDD V4 0.7 E2: each node regrows at most respawnDailyPerPlayer x headcount per day [hypothesis].
        respawnSeconds=60,respawnDailyPerPlayer=2,
        -- Cells no table may use also come from the Scene (CR_Layout/CR_TableBlock boxes, station anchors).
        -- User request 2026-11-08: every dish uses one of each ingredient it needs and makes one serving
        -- (soup: one clam, one bowl; tea: one herb, one cup). The station is where its ingredients are loaded.
        recipes={HerbGrilledFish={name="허브 생선구이",needs={Fish=1,Herb=1},yield=1,price=40,station="Prep"},
            ClamSoup={name="조개 수프",needs={Clam=1},yield=1,price=28,station="Soup"},
            HerbTea={name="허브차",needs={Herb=1},yield=1,price=12,station="Kettle",unlockDay=2}},
        -- Guests queue over the registered dishes in this order (guest 1 takes the first, guest 2 the next...).
        menuOrder={"HerbGrilledFish","ClamSoup","HerbTea"},
        -- 17 5.2 tea steep (seconds, [hypothesis]): the colour band is bandMin..bandMax. Lifting the strainer
        -- earlier fades the score to 0 over fadeEarly, later (bitter) over fadeLate. minTap ignores the first tap.
        tea={cups=1,bandMin=5.5,bandMax=6.5,fadeEarly=1.5,fadeLate=2.5,minTap=1},
        -- GDD V4 10.3/10.4 participation reward paid to the personal wallet at the closed summary:
        -- min(cap, base + rate x restaurant sales), only with one serving and minEvents valid events
        -- (ingredient deposits, finished cooking processes, successful servings). Values are [hypothesis].
        reward={base=15,rate=.1,cap=60,minEvents=3},
        items={Fish="생선",Clam="조개",Herb="허브"},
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
        soup={rounds=3,firstCalm=2,calm=2.5,window=7,laps=2,speedMin=2,speedMax=12,radiusMin=.18,radiusMax=.43,
            reactFull=1.5,reactLate=6,reactFloor=.5}}
    function api.Finite(v) return type(v)=="number" and v==v and math.abs(v)<1000000000 end
    function api.Integer(v) return api.Finite(v) and v%1==0 and v>=0 end
    -- Ingredient harvested at a wild node key ("Clam2" -> "Clam"), or nil for any other station.
    function api.NodeKind(key)
        for kind,list in pairs(api.Config.nodes) do for _,k in ipairs(list) do if k==key then return kind end end end
    end
    -- Day stock per node: daily x headcount spread evenly, earlier nodes take the remainder (solo fish 2+1).
    function api.NodeShares(kind,headcount)
        local list=api.Config.nodes[kind];local total=api.Config.daily[kind]*math.max(1,headcount or 1)
        local base,extra,shares=math.floor(total/#list),total%#list,{}
        for i,key in ipairs(list) do shares[key]=base+(i<=extra and 1 or 0) end
        return shares
    end
    -- GDD V4 0.7 E1: price of the next table, or nil once maxTables are owned. T1/T2 are basic.
    function api.TableCost(owned)
        local c=api.Config;if (owned or 0)>=c.maxTables then return nil end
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
    function api.GuestTastes(count)
        local tastes={};local list=api.Config.guests
        for i=1,count do local favourite=list[(i-1)%#list+1].likes[1];tastes[favourite]=(tastes[favourite] or 0)+1 end
        return tastes
    end
    -- 17 5.4: price of the next menu board slot (3rd 120, 4th 300), nil once maxMenuSlots are owned.
    function api.MenuSlotCost(owned)
        local c=api.Config;if (owned or 0)>=c.maxMenuSlots then return nil end
        return c.menuSlotCosts[math.max(1,(owned or 0)-c.menuSlots+1)] or c.menuSlotCosts[#c.menuSlotCosts]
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
    function api.GrillVerdict(heat)
        local c=api.Config;local a,b=heat[1] or 0,heat[2] or 0
        if a>=c.grillBurnt or b>=c.grillBurnt then return "BURNT_FOOD" end
        if a<c.grillReady or b<c.grillReady then return "UNDERCOOKED" end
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
    -- Soup boil-ups (GDD V4 0.6): the pot boils on its own and each time foam rises, two circles calm it.
    -- Round score = circle validity x reaction factor; a round left alone boils over and scores 0.
    function api.NewSoup() return {v=2,round=1,phase="Calm",t=0,scores={},run=0} end
    local function endRound(sp,score)
        local g=api.Config.soup
        sp.scores[sp.round]=score;sp.lastScore=score;sp.round=sp.round+1;sp.t=0
        sp.progress=nil;sp.swept=nil;sp.first=nil;sp.run=0
        sp.phase=sp.round>g.rounds and "Done" or "Calm"
        return sp.phase=="Done"
    end
    -- Runs whether or not anyone is at the pot (server Tick). True once every round is over.
    function api.SoupTick(sp,dt)
        local g=api.Config.soup
        if sp.phase=="Done" then return true end
        sp.t=sp.t+dt
        if sp.phase=="Calm" then
            if sp.t>=(sp.round==1 and g.firstCalm or g.calm) then sp.phase="Boil";sp.t=0;sp.progress=0;sp.swept=0;sp.first=nil;sp.run=0 end
        elseif sp.t>=g.window then return endRound(sp,0) end
        return false
    end
    function api.StirScore(sp)
        local g=api.Config.soup;local sum=0
        for i=1,g.rounds do sum=sum+(sp.scores[i] or 0) end
        return clamp(sum/g.rounds,0,100)
    end
    -- Counts only while foam is up. Every in-band arc is swept; arcs in the speed range that keep one
    -- direction past a quarter turn are progress, so taps, straight strokes and small wiggles never calm it.
    function api.Stir(sp,x,y,edge,at)
        if sp.phase=="Done" then return true end
        if edge=="Release" then sp.last=nil;sp.run=0;return false end
        local g=api.Config.soup
        local radius=math.sqrt((x-.5)^2+(y-.5)^2);local angle=api.Angle(x-.5,y-.5)
        if radius<g.radiusMin or radius>g.radiusMax then sp.last=nil;sp.run=0;return false end
        local last=sp.last
        if edge~="Press" and last and at==last.at then
            -- Pointer input arrives faster than the 0.1 s server Tick. Keep the earlier anchor so the
            -- next Tick measures the whole arc instead of resetting it on every same-time sample.
            return false
        end
        sp.last={angle=angle,radius=radius,at=at}
        if edge=="Press" or not last or at<last.at or sp.phase~="Boil" then sp.run=0;return false end
        local dt=at-last.at
        if dt>.3 or math.abs(radius-last.radius)>=.07 then sp.run=0;return false end
        local delta=api.AngleDelta(angle,last.angle);local step=math.abs(delta);local dir=delta>=0 and 1 or -1
        sp.swept=sp.swept+step
        local speed=step/dt
        if speed<g.speedMin or speed>g.speedMax then sp.run=0;return false end
        if sp.direction~=dir then sp.run=0;sp.direction=dir end
        local before=sp.run or 0;sp.run=before+step
        if sp.run>=math.pi/2 then
            if before<math.pi/2 then sp.progress=sp.progress+sp.run;sp.first=sp.first or sp.t else sp.progress=sp.progress+step end
        end
        if sp.progress<g.laps*2*math.pi then return false end
        -- 90% of the swept angle in valid circles earns full validity (same leniency as the old window).
        local validity=clamp(sp.progress/math.max(sp.swept,sp.progress)/.9,0,1)
        local late=clamp(((sp.first or sp.t)-g.reactFull)/(g.reactLate-g.reactFull),0,1)
        return endRound(sp,100*validity*(1-(1-g.reactFloor)*late))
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
        local v=recipe=="HerbGrilledFish" and ((scores.cut or 0)*.3+(scores.grill or 0)*.7)
            or recipe=="HerbTea" and ((scores.steep or 0)*.6+(scores.portion or 0)*.4)
            or ((scores.wash or 0)*.2+(scores.stir or 0)*.5+(scores.portion or 0)*.3)
        -- Kept fractional (GDD 6.3); only UI text and satisfaction round.
        return clamp(v,0,100)
    end
    function api.Reward(recipe,q,preferred)
        local base=api.Config.recipes[recipe].price
        local bonus=preferred and 5 or 0;local satisfaction=clamp(math.floor(q+bonus+.5),0,100)
        for _,tier in ipairs(api.Config.rewardTiers) do
            if satisfaction>=tier.min then local tip=math.floor(base*tier.tipRate+.5);return base+tip,tier.affinity,satisfaction,base,tip,bonus end
        end
    end
    function api.Available(bin,recipe) local n=1000000;for k,v in pairs(api.Config.recipes[recipe].needs) do n=math.min(n,math.floor((bin[k] or 0)/v)) end;return n end
    return api
end
