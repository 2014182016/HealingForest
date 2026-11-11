-- Server-owned solo day loop built on the existing cooking value objects and atomic ServingService.
-- Version 2 solo state. Persistence transport is separate; Export/Restore use one owner snapshot.
-- Money is not part of the snapshot: metadata.coins is a working copy of the restaurant ledger
-- (cr_restaurant_v1 salesBalance), seeded by SetBalance and never exported or restored.
---@class CRCampingSession: MetaTables
---@type CRCampingSession: MetaTables
local this = __CREATOR__.new()
function this.GetClassName() return "CRCampingSession" end
function this.Create(d)
    local store,rules=d.StateStore,d.CRCookingRules
    local cfg=rules.Config
    -- Every ingredient of cfg.items at zero (bag, bin, reserved, day stats): the growth slice adds carrot, mushroom, rice.
    local function zeroItems() local b={};for k in pairs(cfg.items) do b[k]=0 end;return b end
    local function stats() return {sales=0,tips=0,used=zeroItems(),completed=0,sold=0,affinity=0} end
    local api={}
    local now,serial=0,0
    local F,S,T="HerbGrilledFish","ClamSoup","HerbTea"
    local function id(prefix) serial=serial+1;return prefix..serial end
    local function count(b) local n=0;for k in pairs(cfg.items) do n=n+(b[k] or 0) end;return n end
    -- Reputation-star perks (2026-11-08) on top of the base config: bag slots, guest wait, tips, chairs, recipes.
    local function perks(s) return (s.metadata.rep or {}).perks or {} end
    local function bagCap(s) return cfg.bagCapacity+(perks(s).bag or 0) end
    -- Participants in this session (solo build: always the owner). Scales harvest and guests.
    local function headcount(s) local n=0;for _ in pairs(s.participants) do n=n+1 end;return math.max(1,n) end
    local relocate -- defined below; finishBuild already moves a facility's newly opened nodes
    -- Builds finish at once (2026-11-10), so the wild node a facility opens (garden: carrots, log: mushrooms) gets
    -- today's share right away instead of waiting for the next day refill. metadata.nodeFill marks a save whose
    -- facility nodes were filled this way (or by a day refill); older saves get one fill on restore.
    local function openNodes(s,key)
        for kind,need in pairs(cfg.nodeNeeds or {}) do
            if need==key then
                local shares=rules.NodeShares(kind,headcount(s))
                for _,nk in ipairs(cfg.nodes[kind] or {}) do
                    local st=s.stations[nk]
                    if st and (st.remaining or 0)<(shares[nk] or 0) then st.remaining=shares[nk];st.farm=nil;st.regen=nil;relocate(s,nk,kind) end
                end
            end
        end
        s.metadata.nodeFill=true
    end
    -- A facility finished overnight applies its effect (12 growth plan 5, slice): terrace seats, chair cap, and a cabin
    -- takes in the next gift-giving guest kind as a neighbour who then visits every day.
    local function finishBuild(s,key)
        local def=cfg.builds[key];if not def then return end
        local m=s.metadata
        if def.terrace then m.terraces=(m.terraces or 0)+def.terrace end
        if def.tables then local pk=perks(s);pk.tables=(pk.tables or 0)+def.tables end
        if def.cabin then
            m.neighbors=m.neighbors or {}
            for _,g in ipairs(cfg.guests) do
                local kind=g.kind or g.id;local gift=cfg.gifts[kind];local resident=false
                for _,n in ipairs(m.neighbors) do if n==kind then resident=true end end
                if gift and (m.props or {})[gift.id] and not resident then m.neighbors[#m.neighbors+1]=kind;m.lastNeighbor={id=id("neighbor"),kind=kind,cabin=key};break end
            end
        end
        openNodes(s,key)
    end
    -- Random spawn (user request 2026-11-08): a wild node stands on one of its ingredient's candidate spots (d.Spawns,
    -- read by the server from the Scene's CR_Spawns markers) that no other node of that ingredient holds. It moves on
    -- every day refill and when it regrows after being emptied, so the ingredient turns up somewhere new. Without
    -- candidates (older Scenes, tests) the node keeps its Scene anchor position.
    function relocate(s,key,kind)
        local spots=d.Spawns and d.Spawns[kind];local st=s.stations[key]
        if not st or st.operator or type(spots)~="table" or #spots==0 then return end
        local taken={};for _,other in ipairs(cfg.nodes[kind] or {}) do local o=s.stations[other];if other~=key and o and o.spot then taken[o.spot]=true end end
        s.metadata.spawnRolls=(s.metadata.spawnRolls or 0)+1
        -- Prefer a spot other than the one the node just left; keep it only when nothing else is free.
        local own=st.spot;if own then taken[own]=true end
        local i=rules.PickSpot(#spots,taken,s.metadata.day or 1,s.metadata.spawnRolls)
        if not i and own then taken[own]=nil;i=rules.PickSpot(#spots,taken,s.metadata.day or 1,s.metadata.spawnRolls) end
        if i then local p=spots[i];st.spot=i;st.x,st.y,st.z=p.x,p.y,p.z end
    end
    -- Fill every wild node with today's share (GDD V4 0.6); an unfinished panel does not carry over.
    local function refill(s)
        s.metadata.nodeFill=true
        for kind,list in pairs(cfg.nodes) do
            local shares=rules.NodeShares(kind,headcount(s))
            for _,key in ipairs(list) do local st=s.stations[key];if st then st.spot=nil end end
            -- A node kind that waits for a facility (carrots: garden, mushrooms: log) stays empty until it is built.
            local open=rules.NodeOpen(kind,s.metadata.builds)
            for _,key in ipairs(list) do local st=s.stations[key];if st then st.remaining=open and shares[key] or 0;st.farm=nil;st.regen=nil;st.regrown=0;relocate(s,key,kind) end end
        end
        -- Building materials (2026-11-08): loose twigs and pebbles lie there again and every tree / rock has today's
        -- share. The hall's tutorial leftovers (once) never come back.
        local g=cfg.gather or {}
        for _,st in pairs(s.stations) do
            if st.kind=="Pickup" and not st.once then st.gone=nil
            elseif st.kind=="Tree" or st.kind=="Rock" then st.remaining=st.kind=="Tree" and (g.treeShare or 1) or (g.rockShare or 1);st.farm=nil end
        end
    end
    -- Order to serve at a table: with two seats a table may hold two guests, so the guest whose
    -- order matches the dish in hand comes first; otherwise the first unpaid active order.
    local function activeOrder(s,key,food)
        local first
        for _,oid in ipairs(s.metadata.orderIds or {}) do local o=s.orders[oid]
            if o.tableId==(key or "Table") and o.state=="Active" and not o.rewarded then
                if not food or o.recipeId==food.recipeId then return o end
                first=first or o
            end
        end
        return first
    end
    -- Guest flow (user request 2026-11-06, replaces the per-seat rush of 0.7 E3): guests wait in line
    -- (customerState "Queued", tableId "Queue") and the head of the line walks to the emptiest table with
    -- a free place, one guest per cfg.entryGap seconds. A table holds cfg.guestsPerTable guests and counts
    -- as free once its guest is leaving. o.seat tells the client which chair to stand at.
    local function issue(s)
        local m=s.metadata;local per=math.min(cfg.guestsPerTable or cfg.tableSeats,cfg.tableSeats)
        local head
        for _,oid in ipairs(m.orderIds) do local o=s.orders[oid];if o.customerState=="Queued" then head=o;break end end
        if head and (not m.lastEntry or now<m.lastEntry or now-m.lastEntry>=cfg.entryGap) then
            local best,bestCount,bestSeat
            for _,tableKey in ipairs(m.tableIds) do
                local taken,n={},0
                for _,o in pairs(s.orders) do
                    if o.tableId==tableKey and o.customerState~="Exited" and o.customerState~="Leaving" then taken[o.seat or 1]=true;n=n+1 end
                end
                if n<per and (not best or n<bestCount) then
                    for seat=1,cfg.tableSeats do if not taken[seat] then best,bestCount,bestSeat=tableKey,n,seat;break end end
                end
            end
            if best then head.tableId=best;head.seat=bestSeat;head.customerState="Entering";head.customerTime=0;m.lastEntry=now end
        end
        m.orderId=nil
        for _,oid in ipairs(m.orderIds) do local o=s.orders[oid];if o.state=="Active" then m.orderId=oid;break end end
    end
    d.GameClock={Now=function() return now end,IsActionTime=function() return true end}
    d.CompleteServiceMission=function(s,food,order)
        if s.metadata.period~="Business" then return false,"BUSINESS_CLOSED" end
        -- Any finished dish of the ordered recipe may serve the guest (a pot left from yesterday,
        -- or a later order). Work links only track who was cooking for whom; move the link here.
        if order.rewarded or food.recipeId~=order.recipeId then return false,"ORDER_LINK_MISMATCH" end
        local workId=food.batchId or food.id;local other=order.workId and s.items[order.workId]
        if other and other.id~=workId and other.orderIds then
            for i=#other.orderIds,1,-1 do if other.orderIds[i]==order.id then table.remove(other.orderIds,i) end end
        end
        order.workId=workId
        -- The dish may have been cooked for someone else: its work keeps only as many waiting guests as it
        -- can still feed (a plate: none; a pot: portions left plus bowls ladled and not yet served). The rest
        -- wait again (kitchenStatus Waiting, no work), so they are not shown as ready and can be cooked for.
        local work=s.items[workId]
        if work and work.orderIds then
            local left=0
            if food.batchId then
                if work.location~="Consumed" and work.location~="Discarded" then left=work.portions or 0 end
                for _,it in pairs(s.items) do if it.batchId==workId and it.id~=food.id and it.location~="Consumed" and it.location~="Discarded" then left=left+1 end end
            end
            local kept={}
            for _,oid in ipairs(work.orderIds) do local o=s.orders[oid]
                if oid~=order.id and o and not o.rewarded then
                    if left>0 then left=left-1;kept[#kept+1]=oid
                    elseif o.workId==workId then o.workId=nil;if o.kitchenStatus=="Ready" or o.kitchenStatus=="Cooking" then o.kitchenStatus="Waiting" end end
                end
            end
            work.orderIds=kept
        end
        local m=s.metadata
        -- Guest type of this order: its tips may need satisfaction 90 (gourmet); its kind collects affinity for a gift.
        local gdef;for _,g in ipairs(cfg.guests) do if g.id==order.customerId then gdef=g;break end end
        local kind=order.kind or (gdef and (gdef.kind or gdef.id)) or order.customerId
        local revenue,affinity,satisfaction,base,tip,bonus=rules.Reward(food.recipeId,food.score or 0,order.preferred,(perks(s).tips or 0)+rules.MoodTip(m.mood),order.gourmet or (gdef and gdef.gourmet) or nil)
        order.rewarded=true;order.customerState="Eating";order.customerTime=0;order.kitchenStatus="Served"
        m.revenue=m.revenue+revenue;m.coins=m.coins+revenue;m.affinity=m.affinity+affinity;m.served=m.served+1
        m.friendship[kind]=(m.friendship[kind] or 0)+affinity
        -- Gift (12 growth plan 6, slice): at giftAt affinity the kind leaves its camping prop once. The prop stands at its
        -- spot at once and raises the camp mood (tips). The client plays the gift scene from lastGift.
        local gift=cfg.gifts[kind]
        if gift and m.friendship[kind]>=cfg.giftAt and not (m.props or {})[gift.id] then
            m.props=m.props or {};m.props[gift.id]=true
            m.lastGift={id=id("gift"),kind=kind,prop=gift.id,serial=((m.lastGift or {}).serial or 0)+1}
            m.mood=rules.Mood(m.props,m.builds)
        end
        m.stats.sales=m.stats.sales+base;m.stats.tips=m.stats.tips+tip;m.stats.sold=m.stats.sold+1;m.stats.affinity=m.stats.affinity+affinity
        -- Reputation stars: points from this guest's satisfaction, one serving of the dish, and the shift's takings so far.
        local rep=m.rep
        if rep then rep.points=(rep.points or 0)+rules.RepPoints(satisfaction);rep.served[food.recipeId]=(rep.served[food.recipeId] or 0)+1;rep.bestShift=math.max(rep.bestShift or 0,m.stats.sales+m.stats.tips) end
        m.lastSale={orderId=order.id,recipeId=food.recipeId,revenue=revenue,quality=food.score,satisfaction=satisfaction,
            price=base,tip=tip,bonus=bonus,affinity=affinity,scores=food.scores}
        local p=s.participants[food.cookId];if p then p.served=(p.served or 0)+1 end
        -- A successful serving is a valid participation event for whoever carried the dish (GDD V4 10.3).
        local waiter=s.participants[food.ownerId] or p;if waiter then waiter.events=(waiter.events or 0)+1;waiter.servedToday=(waiter.servedToday or 0)+1 end
        issue(s);return true
    end
    -- Serve from the same reach the client uses to offer "serve this table" (2.8 + adapter margin).
    d.ServeRange=2.8
    local serving=d.ServingFactory.Create(d)
    -- Drops half-finished touches; the tap panels (1-D) keep only their progress: clam step and
    -- swept sand, picked leaves. Also converts saves from the 4-sweep dig and the leaf drag.
    local function normalizeFarm(f,kind)
        if kind=="Clam" then rules.NormalizeClam(f) end
        f.down=false;f.grab=nil;f.leaf=nil;f.dragging=nil;f.leafX=nil;f.leafY=nil;f.moved=nil
    end
    local function release(s,p)
        if p.workId then
            local w=s.items[p.workId]
            -- An unfinished stroke is dropped; judged cuts and the current cut number stay (hand-over point).
            if w then w.operator=nil;w.status="Interrupted";if w.cut then w.cut.down=false;w.cut.path=nil end;w.lastPointer=nil;w.washPointer=nil;w.ladle=false;w.dragItem=nil;w.goodUntil=0;w.arc=0
                -- The pot keeps boiling and keeps this round's circles; only the stir anchor goes.
                -- An unfinished wash stroke is dropped, so the next stroke starts on every mark.
                if w.soup then w.soup.sliding=false end
                if w.stage=="Wash" then w.dirt={0,0,0,0,0,0};w.washPath=0 end
                -- Leaving mid-ladle spills nothing: the pot keeps every remaining portion.
                if w.stage=="Portion" and w.portions then w.stage=w.recipeId==T and "TeaReady" or "SoupReady";w.pouring=false;w.pour=0;w.status="Completed" end
            end
        end
        if p.harvest then
            -- p.node is the wild node in use; saves made before node splitting keyed it by ingredient.
            local node=s.stations[p.node or p.harvest]
            if node then
                node.operator=nil;node.farm=(node.remaining or 0)>0 and p.farming or nil
                if node.farm then normalizeFarm(node.farm,p.harvest);node.farm.strikeAt=nil;node.farm.status="Interrupted" end
            end
        end
        p.workId=nil;p.taskId=nil;p.harvest=nil;p.node=nil;p.farming=nil
    end
    -- Every boil-up is over (calmed or boiled over): the pot holds its servings (w.yield; one per clam
    -- since 2026-11-08, three for a pot started under the old three-clam rule) ladled at serving time.
    -- Mushroom rice (growth mini-games): the lid opens (or the pot opens itself late) and the pot holds its servings
    -- like a soup; the fry and lid scores are kept, the ladle adds the portion score.
    local function riceDone(s,w,lidScore)
        w.scores.lid=lidScore;w.score=rules.Quality(w.recipeId,{fry=w.scores.fry,lid=lidScore,portion=100})
        w.stage="SoupReady";w.portions=w.yield or 1;w.boil=nil
        local op=w.operator and s.participants[w.operator];if op and op.workId==w.id then release(s,op) end
        w.operator=nil;w.status="Completed";s.metadata.stats.completed=s.metadata.stats.completed+w.portions
        local cook=s.participants[w.cookId];if cook then cook.events=(cook.events or 0)+1 end
    end
    local function soupDone(s,w)
        w.scores.stir=rules.StirScore(w.soup);w.lastPointer=nil
        w.score=rules.Quality(w.recipeId or S,{wash=w.scores.wash,stir=w.scores.stir,portion=100})
        w.stage="SoupReady";w.portions=w.yield or 3
        local op=w.operator and s.participants[w.operator];if op and op.workId==w.id then release(s,op) end
        w.operator=nil;w.status="Completed";s.metadata.stats.completed=s.metadata.stats.completed+w.portions
        local cook=s.participants[w.cookId];if cook then cook.events=(cook.events or 0)+1 end
        for _,oid in ipairs(w.orderIds) do if s.orders[oid] then s.orders[oid].kitchenStatus="Ready" end end
    end
    -- Tea (17 5.2): the strainer tap ends the steep; the kettle then holds its cups (w.yield; two for a
    -- kettle started under the old rule) poured at serving time.
    local function teaDone(s,w)
        w.scores.steep=rules.SteepScore(w.steep);w.lastPointer=nil
        w.score=rules.Quality(T,{steep=w.scores.steep,portion=100})
        w.stage="TeaReady";w.portions=w.yield or 2
        local op=w.operator and s.participants[w.operator];if op and op.workId==w.id then release(s,op) end
        w.operator=nil;w.status="Completed";s.metadata.stats.completed=s.metadata.stats.completed+w.portions
        local cook=s.participants[w.cookId];if cook then cook.events=(cook.events or 0)+1 end
        for _,oid in ipairs(w.orderIds) do if s.orders[oid] then s.orders[oid].kitchenStatus="Ready" end end
    end
    -- Table spots are hall-grid cells (d.Layout, read from the Scene by the server). metadata.layout[key]
    -- keeps {col,row,rotation}; its x/z are derived from the current Scene grid every time. Without a
    -- grid (no CR_TableHall marker) tables keep plain x/z and cannot be moved.
    -- Movable stations, the bonfire and ingredient boxes (2026-11-06) use the same cells, one cell each.
    -- layout.movable[key] is true for the ones the Scene can move (it has their group object).
    local layout=d.Layout or {}
    local grid=layout.grid
    local movable=layout.movable or {}
    -- A table station is made here; a movable station exists already and only changes its spot.
    local function setTable(s,key,at,fresh)
        local original=s.stations.Table;local x,z=at.x,at.z
        if grid and at.col then x,z=rules.TableCenter(grid,at.col,at.row,at.rotation or 0,key) end
        s.metadata.layout[key]={col=at.col,row=at.row,rotation=at.rotation or 0,x=x,z=z}
        local st=s.stations[key]
        if st and (not fresh or not rules.IsTable(key)) then st.x,st.z=x,z
        else s.stations[key]=d.CookingStation.New({id=key,kind="Table",x=x,y=original.y,z=z,range=3.8}) end
    end
    -- GDD V4 0.7 E1: T1 (the Scene anchor) and T2 are basic. Every table is put on a free spot: its saved
    -- cell first, else the cell nearest to its old metre spot (T1: its Scene anchor), else the first free
    -- one. A new session or a save without T2 gets it free, dCol/dRow cells from T1; the owner may move
    -- it later like any table (PlaceTable with tableId).
    local function normalizeTables(s)
        local m=s.metadata;local original=s.stations.Table
        if not original then return end
        if type(m.layout)~="table" then m.layout={} end
        local placed={}
        -- Saved cells count only while the hall grid has the size it had when they were saved (layoutGrid):
        -- a level that moved keeps every table in its cell, a hall that was resized keeps every table at
        -- its old metre spot (nearest cell) instead of sliding with the grid's corner.
        local saved=m.layoutGrid
        local same=grid~=nil and type(saved)=="table" and saved.cols==grid.cols and saved.rows==grid.rows and saved.cell==grid.cell
        -- Movable stations settle first so tables keep clear of them: a saved cell, else the cell under
        -- the Scene spot when the hall covers it. One the hall does not cover stays where the Scene puts
        -- it (no layout entry) until the owner places it.
        for _,key in ipairs(cfg.movable or {}) do
            local st=s.stations[key];local at=m.layout[key]
            if not st or not movable[key] or not grid then m.layout[key]=nil
            else
                local rotation=at and rules.Integer(at.rotation) and at.rotation%90==0 and at.rotation%360 or 0
                local col,row
                if at and rules.Integer(at.col) and rules.Integer(at.row) and same then col,row=at.col,at.row
                else
                    local x=at and rules.Finite(at.x) and at.x or st.x;local z=at and rules.Finite(at.z) and at.z or st.z
                    col,row=rules.TableCellAt(grid,x,z,rotation,key)
                end
                if not rules.PlacementOk(layout,placed,col,row,rotation,nil,key) then
                    col=nil;if at then col,row,rotation=rules.FirstFree(layout,placed,nil,key) end
                end
                if col then placed[key]={col=col,row=row,rotation=rotation};setTable(s,key,placed[key]) else m.layout[key]=nil end
            end
        end
        local function settle(key,at)
            local known=at and rules.Finite(at.x) and rules.Finite(at.z)
            if not grid then if known then setTable(s,key,{x=at.x,z=at.z,rotation=at.rotation}) end;return end
            local rotation=at and rules.Integer(at.rotation) and at.rotation%90==0 and at.rotation%360 or 0
            local col,row
            local cells=at and rules.Integer(at.col) and rules.Integer(at.row)
            if cells and (same or not known) then col,row=at.col,at.row
            elseif known then col,row=rules.TableCellAt(grid,at.x,at.z,rotation) end
            if not col or not rules.PlacementOk(layout,placed,col,row,rotation) then col,row,rotation=rules.FirstFree(layout,placed) end
            if col then placed[key]={col=col,row=row,rotation=rotation};setTable(s,key,placed[key])
            elseif known then setTable(s,key,{x=at.x,z=at.z,rotation=at.rotation}) end
        end
        for _,key in ipairs(m.tableIds) do
            settle(key,m.layout[key] or (key=="Table" and {x=original.x,z=original.z,rotation=0}) or nil)
        end
        for _,t in ipairs(cfg.defaultTables or {}) do
            local present=false
            for _,key in ipairs(m.tableIds) do if key==t.id then present=true end end
            if not present then
                m.tableIds[#m.tableIds+1]=t.id
                local home=m.layout.Table or {x=original.x,z=original.z}
                if grid and home.col then settle(t.id,{col=home.col+t.dCol,row=home.row+t.dRow,rotation=t.rotation or 0})
                else settle(t.id,{x=home.x+t.dCol*cfg.cellSize,z=home.z+t.dRow*cfg.cellSize,rotation=t.rotation or 0}) end
            end
        end
        if grid then m.layoutGrid={cols=grid.cols,rows=grid.rows,cell=grid.cell} end
    end
    function api.Initialize(uid,sessionId,stations,day)
        store.Initialize(sessionId)
        return store.Commit(nil,function(s)
            s.phase="Running";s.epoch=1
            s.participants[uid]={id=uid,connected=true,slots={},bag=zeroItems(),bagOrder=rules.NormalizeOrder(nil),served=0,events=0,servedToday=0}
            -- wallet is the personal pocket working copy (cr_player_v1), seeded by SetWallet like coins; walletPending
            -- holds rewards the server has not yet credited there.
            s.metadata={ownerId=uid,period="Day",day=math.max(1,day or 1),revenue=0,affinity=0,served=0,issued=0,menu=1,registered={},
                bin=zeroItems(),reserved=zeroItems(),queue={},sessionOnly=false,
                coins=0,wallet=0,walletPending={},stats=stats(),friendship={},orderIds={},tableIds={"Table"},layout={},nextSerial=0,menuSlots=cfg.menuSlots,rep=rules.NewReputation(),
                materials={Wood=0,Stone=0},builds={},parts={Plank=0,Cut=0},props={},mood=0,neighbors={},binOrder=rules.NormalizeOrder(nil)}
            for key,v in pairs(stations) do
                local mk,gives,once=rules.MaterialKind(key)
                v.id=key;v.kind=rules.NodeKind(key) or mk or (rules.IsBox(key) and "Box") or key;if mk then v.gives=gives;v.once=once or nil end
                s.stations[key]=d.CookingStation.New(v)
            end
            normalizeTables(s);refill(s)
            return true
        end)
    end
    function api.Read() return store.Read() end
    function api.SetBalance(balance)
        if not rules.Integer(balance) or balance<0 then return false,"INVALID_BALANCE" end
        return store.Commit(nil,function(s) s.metadata.coins=balance;return true end)
    end
    function api.SetWallet(wallet)
        if not rules.Integer(wallet) then return false,"INVALID_BALANCE" end
        return store.Commit(nil,function(s) s.metadata.wallet=wallet;return true end)
    end
    -- Rewards credited to cr_player_v1 leave the pending list; wallet becomes the confirmed personal balance.
    function api.ConfirmWallet(ids,wallet)
        return store.Commit(nil,function(s)
            local m=s.metadata;local done={};for _,rid in ipairs(ids or {}) do done[rid]=true end
            local keep={};for _,r in ipairs(m.walletPending or {}) do if not done[r.id] then keep[#keep+1]=r end end
            m.walletPending=keep;if rules.Integer(wallet) then m.wallet=wallet end
            return true
        end)
    end
    local function reachable(pid,key)
        return d.WorldAdapter.CanReach(pid,key,2.8)
    end
    -- One ingredient from the node the player occupies (p.node) into their bag.
    local function award(s,p)
        local node,kind=s.stations[p.node],p.harvest
        if node.remaining<=0 or count(p.bag)>=bagCap(s) then return false end
        node.remaining=node.remaining-1;p.bag[kind]=p.bag[kind]+1
        p.acquisitions=p.acquisitions or {}
        local acquired={id=id("harvest"),ingredient=kind,node=p.node,quantity=1,sessionId=s.sessionId,epoch=s.epoch}
        p.acquisitions[#p.acquisitions+1]=acquired;s.metadata.lastHarvest=acquired
        return true
    end
    -- One piece of wood or stone into the restaurant's materials (shared by every participant, like the bin).
    local function gainMaterial(s,item,key)
        local m=s.metadata;m.materials=m.materials or {Wood=0,Stone=0}
        m.materials[item]=(m.materials[item] or 0)+1
        m.lastMaterial={id=id("mat"),item=item,key=key}
    end
    local function resetFarm(p)
        p.farming=rules.NewClam({elapsed=0,aimX=.4,aimY=.5,fishX=.4,fishY=.5,status="Started",leaves={false,false,false,false}})
    end
    local function fishPosition(f)
        f.fishes={}
        for i=1,cfg.fishCount do
            local t=f.elapsed*cfg.fishSpeed+i*1.9
            f.fishes[i]={x=.38+.25*math.sin(t),y=.5+.3*math.cos(t*.77)}
        end
        f.fishX=f.fishes[1].x;f.fishY=f.fishes[1].y
    end
    local function farmPointer(s,p,c)
        local f=p.farming
        if not f or c.taskId~=p.taskId then return false,"STALE_WORK" end
        if not reachable(p.id,p.node) then release(s,p);return true end
        local x,y=c.x,c.y
        if type(x)~="number" or type(y)~="number" or x~=x or y~=y
            or x<-.2 or x>1.2 or y<-.2 or y>1.2 then return false,"BAD_POINTER" end
        if c.edge~="Press" and c.edge~="Drag" and c.edge~="Release" then return false,"BAD_POINTER" end
        if p.harvest=="Fish" then
            if x>=0 and x<=.75 and y>=0 and y<=1 and not f.strikeAt then f.aimX=x;f.aimY=y end
            return true
        end
        -- Workshop parts (12 growth plan 5, step 3): CRCookingRules.Saw / Chisel judge the gesture. A finished part takes
        -- its raw materials now and goes to the workshop store; the panel stays open while another one can be made.
        if p.harvest=="Saw" or p.harvest=="Chisel" then
            local m=s.metadata;local part=f.part;local need=cfg.parts[part];m.parts=m.parts or {Plank=0,Cut=0}
            if not need then release(s,p);return true end
            local got=(p.harvest=="Saw" and rules.Saw or rules.Chisel)(f,x,y,c.edge)
            if got then
                local mt=m.materials
                for item in pairs(cfg.materials) do if (mt[item] or 0)<(need[item] or 0) then release(s,p);return false,"MATERIALS_MISSING" end end
                for item in pairs(cfg.materials) do mt[item]=(mt[item] or 0)-(need[item] or 0) end
                m.parts[part]=(m.parts[part] or 0)+1;m.lastPart={id=id("part"),part=part}
                local more=true;for item in pairs(cfg.materials) do if (mt[item] or 0)<(need[item] or 0) then more=false end end
                if more then local said=f.result;p.farming={status="Progress",part=part,result=said} else release(s,p) end
            end
            return true
        end
        -- Tree / rock panel (2026-11-08): CRCookingRules.Chop / Pry judge the gesture; a piece goes straight to the
        -- restaurant's materials. The panel stays open until the node is spent for today.
        -- Carrot / mushroom (growth slice): pulled with the rock panel's wiggle-and-flick; each pull is one ingredient
        -- into the bag (award). The panel closes when the node or the bag is spent.
        -- Carrot (12 growth plan 4): water the three sprouts with the can, then grab the leaf, wiggle and flick. Even
        -- watering (no puddle) gives one carrot more. Mushroom: twist circles around the stem; too fast or too wide
        -- breaks the cap and that mushroom is lost.
        if p.harvest=="Carrot" then
            local node=s.stations[p.node]
            if f.step=="Water" then rules.Water(f,x,y,c.edge,now)
            elseif rules.Pull(f,x,y,c.edge) and node then
                local even=rules.WaterEven(f);local got=award(s,p)
                if got and even and count(p.bag)<bagCap(s) then p.bag.Carrot=(p.bag.Carrot or 0)+1;if s.metadata.lastHarvest then s.metadata.lastHarvest.quantity=2;s.metadata.lastHarvest.bonus=true end end
                if not got or node.remaining<=0 or count(p.bag)>=bagCap(s) then release(s,p) else local said=f.result;p.farming=rules.NewCarrot();p.farming.result=said;p.farming.status="Progress" end
            end
            return true
        end
        if p.harvest=="Mushroom" then
            local node=s.stations[p.node]
            local done,broke=rules.Twist(f,x,y,c.edge,now)
            if broke and node then
                node.remaining=math.max(0,(node.remaining or 0)-1);s.metadata.lastBroken={id=id("broken"),node=p.node}
                if node.remaining<=0 then release(s,p) else local said=f.result;p.farming=rules.NewTwist();p.farming.result=said;p.farming.status="Progress" end
            elseif done and node then
                local got=award(s,p)
                if not got or node.remaining<=0 or count(p.bag)>=bagCap(s) then release(s,p) else local said=f.result;p.farming=rules.NewTwist();p.farming.result=said;p.farming.status="Progress" end
            end
            return true
        end
        if p.harvest=="Tree" or p.harvest=="Rock" then
            local node=s.stations[p.node]
            local got=(p.harvest=="Tree" and rules.Chop or rules.Pry)(f,x,y,c.edge)
            if got and node and (node.remaining or 0)>0 then
                node.remaining=node.remaining-1;gainMaterial(s,node.gives,p.node)
                if node.remaining<=0 then release(s,p) else local said=f.result;p.farming=rules.NewGather();p.farming.result=said;p.farming.status="Progress" end
            end
            return true
        end
        f.status="Progress"
        if p.harvest=="Herb" then
            -- 1-D tap: a press on a mature leaf picks it on that release, wherever the finger ends.
            -- A young leaf only answers "not yet"; nothing is recorded against the player.
            if c.edge=="Press" then
                f.leaf=nil
                for i,leaf in ipairs(cfg.leaves) do
                    if (x-leaf.x)^2+(y-leaf.y)^2<.09^2 and not f.leaves[i] then
                        if leaf.mature then f.leaf=i else f.result="아직 어린잎이에요 · 조금 더 자라게 두세요" end
                        break
                    end
                end
            elseif c.edge=="Release" and f.leaf then
                f.leaves[f.leaf]=true;f.leaf=nil;award(s,p);f.result="성숙한 허브 +1"
                if f.leaves[1] and f.leaves[2] and f.leaves[3] then f.leaves={false,false,false,false} end
                -- An emptied bush (or a full bag) closes the panel, like the clam bed and the shallows.
                if s.stations[p.node].remaining<=0 or count(p.bag)>=bagCap(s) then release(s,p);return true end
            end
            return true
        end
        -- Clam: bubble tap, one long sweep, tap the clam (CRCookingRules.Clam).
        if rules.Clam(f,x,y,c.edge) then
            award(s,p)
            if s.stations[p.node].remaining<=0 or count(p.bag)>=bagCap(s) then release(s,p)
            else resetFarm(p) end
        end
        return true
    end
    -- Ingredients on hand (user request 2026-11-08): the Depot bin plus what players carry and what is
    -- loaded on the stations. Used to plan the day's guests and whether a discarded dish can be redone.
    local function onHand(s)
        local m,t=s.metadata,{}
        for key in pairs(cfg.items) do t[key]=(m.bin[key] or 0)+((m.reserved or {})[key] or 0) end
        for _,p in pairs(s.participants) do if p.carry and t[p.carry] then t[p.carry]=t[p.carry]+1 end end
        for _,st in pairs(s.stations) do for key,n in pairs(st.loaded or {}) do if t[key] and rules.Integer(n) then t[key]=t[key]+n end end end
        return t
    end
    local function canPay(s,recipe) return rules.Available(onHand(s),recipe)>0 end
    -- Guest flow (user request 2026-11-08): dishes still makeable for new guests = what the ingredients on hand can make,
    -- minus the dishes guests already waiting (no work yet) have ordered. A dish being cooked took its ingredients already.
    local function dishesLeft(s)
        local m,left,total,hand=s.metadata,{},0,onHand(s)
        for _,recipe in ipairs(cfg.menuOrder) do
            if m.registered[recipe] then
                local n=rules.Available(hand,recipe)*cfg.recipes[recipe].yield
                for _,oid in ipairs(m.orderIds) do local o=s.orders[oid]
                    if o and o.recipeId==recipe and not o.workId and not o.rewarded and o.state~="Cancelled" and o.state~="TimedOut" then n=n-1 end
                end
                left[recipe]=math.max(0,n);total=total+left[recipe]
            end
        end
        return left,total
    end
    -- Chairs no guest holds: a guest already leaving (or gone) frees the chair for the next arrival.
    local function freeChairs(s)
        local n=0
        for _,o in pairs(s.orders) do if o.customerState~="Exited" and o.customerState~="Leaving" then n=n+1 end end
        return #s.metadata.tableIds-n
    end
    -- Seconds between arrivals: every tent built brings campers, so the gap shrinks by tentGap per tent.
    local function arrivalGap(s)
        local extra=0;for key,b in pairs(s.metadata.builds or {}) do local def=cfg.builds[key];if def and def.guests and b.stage=="Built" then extra=extra+def.guests end end
        return math.max(cfg.arrivalGapMin or 5,(cfg.arrivalGap or 12)-(cfg.tentGap or 2)*extra)
    end
    -- One more guest (a group takes that many places) joins the line when a chair is free and a dish is left. The guest
    -- types open at the star rotate (GuestList: the late one last, neighbours at the end); the order is picked by taste
    -- among the dishes left (PickOrder) with the day's deterministic roll. Returns true when someone came.
    local function arrive(s)
        local m=s.metadata;local free=freeChairs(s);if free<=0 then return false end
        local left,total=dishesLeft(s);if total==0 then return false end
        local types=rules.GuestList((m.rep or {}).star or 1,m.neighbors)
        for _=1,#types do
            m.guestSlot=(m.guestSlot or 0)+1;local guest=types[(m.guestSlot-1)%#types+1]
            local pick,favourite=rules.PickOrder(guest,m.registered,left,rules.Roll(m.day,m.guestSlot))
            if pick then
                local n=math.min(guest.group or 1,free,left[pick])
                for _=1,n do
                    local oid=id("order")
                    local o=d.Order.New({id=oid,tableId="Queue",recipeId=pick,deadline=1000000000,preferred=favourite==true})
                    o.state="Queued";o.customerState="Queued";o.customerId=guest.id;o.kind=guest.kind or guest.id;o.wait=guest.wait;o.gourmet=guest.gourmet or nil;o.kitchenStatus="Waiting";o.customerTime=0
                    s.orders[oid]=o;m.orderIds[#m.orderIds+1]=oid;m.queue[#m.queue+1]=pick
                end
                m.lastArrival=now;return true
            end
        end
        return false
    end
    -- Ingredients a station takes for a recipe (plating table, 2026-11-08): with a plate station in the session the prep
    -- board takes only the recipe's main part (recipes.prep) and the plate its topping (recipes.plate); without one, and
    -- for every other station, the whole needs are loaded at the station.
    local function needsAt(s,recipe,key)
        local def=cfg.recipes[recipe]
        if s.stations.Plate and def.plate then
            if key=="Plate" then return def.plate end
            if key=="Prep" then return def.prep or def.needs end
        end
        if key=="Plate" then return {} end
        return def.needs
    end
    local function toppingsFull(s,w)
        for k,n in pairs(needsAt(s,w.recipeId,"Plate")) do if ((w.toppings or {})[k] or 0)<n then return false end end
        return true
    end
    -- Recipe cooked at a station (Prep, Soup or Kettle).
    -- The soup pot makes seafood soup when a fish was loaded with the clam (star 3 recipe, 2026-11-08).
    -- Unlocked recipes of a station that still fit what is loaded (nothing loaded beyond a need); with extra, the
    -- ingredient about to be loaded must fit too. Growth slice: the prep board and the pot cook several dishes.
    local function stationRecipes(s,key,loaded,extra)
        local list={}
        for _,recipe in ipairs(cfg.menuOrder) do local def=cfg.recipes[recipe]
            if def.station==key and rules.RecipeUnlocked(recipe,perks(s)) then
                local needs=needsAt(s,recipe,key)
                local ok=not extra or needs[extra]~=nil
                for item,n in pairs(loaded or {}) do if n+(extra==item and 1 or 0)>(needs[item] or 0) then ok=false end end
                if extra and not (loaded or {})[extra] and 1>(needs[extra] or 0) then ok=false end
                if ok then list[#list+1]=recipe end
            end
        end
        return list
    end
    -- Recipe cooked at a station: among the fitting ones a registered dish first, then the one needing the fewest
    -- ingredient kinds (clam alone is clam soup, fish and clam seafood soup, with a mushroom the rice pot); the
    -- station's basic dish when nothing fits.
    local function recipeAt(s,key,station)
        local reg=s.metadata.registered or {};local best,bestScore
        for _,recipe in ipairs(stationRecipes(s,key,(station or {}).loaded)) do
            local n=0;for _ in pairs(cfg.recipes[recipe].needs) do n=n+1 end
            local score=(reg[recipe] and 0 or 100)+n
            if not best or score<bestScore then best,bestScore=recipe,score end
        end
        return best or (key=="Prep" and F or (key=="Kettle" and T or S))
    end
    local function loadedFull(s,station,recipe)
        for key,n in pairs(needsAt(s,recipe,station.id)) do if ((station.loaded or {})[key] or 0)<n then return false end end
        return true
    end
    -- Ingredient boxes (user request 2026-11-06): stations Box1.. hold one ingredient kind each (st.item,
    -- st.count). While a session has boxes, metadata.bin is their sum and the delivery counter (Depot)
    -- no longer stocks ingredients; cooking takes what it needs out of the boxes.
    local function boxKeys(s) local list={};for _,key in ipairs(cfg.boxes or {}) do if s.stations[key] then list[#list+1]=key end end;return list end
    local function drain(s,item,n)
        for _,key in ipairs(boxKeys(s)) do local b=s.stations[key]
            if n>0 and b.item==item and (b.count or 0)>0 then local take=math.min(n,b.count);b.count=b.count-take;n=n-take;if b.count==0 then b.item=nil end end
        end
    end
    -- Starting a dish uses the ingredients loaded on its station, never the Depot bin.
    local function consume(s,station,recipe)
        local m=s.metadata
        for key,n in pairs(needsAt(s,recipe,station.id)) do station.loaded[key]=station.loaded[key]-n;m.stats.used[key]=m.stats.used[key]+n end
        station.loadOrder={}
    end
    local function begin(s,p,w)
        if w.operator and w.operator~=p.id then return false,"WORK_BUSY" end
        if p.taskId then return false,"PLAYER_BUSY" end
        w.operator=p.id;w.taskId=id("task");w.status="Progress";p.workId=w.id;p.taskId=w.taskId
        w.lastPointer=nil;w.goodUntil=0
        return true
    end
    local function hold(s,p,food)
        p.slots[1]=food.id;food.ownerId=p.id;food.slot=1;food.location="Held";store.Bump(food)
    end
    -- The pot holds its portions until serving time; each ladle fills one bowl and scores that bowl.
    local function pourBowl(s,p,w)
        local recipe=w.recipeId;local ready=recipe==T and "TeaReady" or "SoupReady"
        local scores=d.FrameworkSupport.Copy(w.scores);scores.portion=rules.PourScore(w.pour)
        local bowl=d.FoodItem.New({id=id("bowl"),recipeId=recipe,quality="Ready",score=rules.Quality(recipe,scores),cookId=w.cookId,scores=scores,orderIds=w.orderIds,batchId=w.id})
        s.items[bowl.id]=bowl;w.portions=w.portions-1;w.pour=0;w.pouring=false;w.stage=ready
        release(s,p);w.status="Completed";hold(s,p,bowl)
        if w.portions==0 then local st=s.stations[w.location];if st and st.itemId==w.id then st.itemId=nil end;w.location="Consumed" end
    end
    local function use(s,p,key,confirmed)
        local m,station=s.metadata,s.stations[key]
        if not station then return false,"TARGET_MISSING" end
        if p.taskId then return false,"PLAYER_BUSY" end
        -- Building materials (2026-11-08): a loose piece is picked up at once; a tree or rock opens its panel.
        if station.kind=="Pickup" then
            if station.gone then return false,"PICKED_UP" end
            if m.period=="Closed" then return false,"HARVEST_DAY_ONLY" end
            station.gone=true;gainMaterial(s,station.gives,key)
            return true
        end
        if station.kind=="Tree" or station.kind=="Rock" then
            if m.period=="Closed" then return false,"HARVEST_DAY_ONLY" end
            if p.slots[1] or p.carry then return false,"HANDS_BUSY" end
            if (station.remaining or 0)<=0 then return false,"NODE_EMPTY" end
            if station.operator then return false,"WORK_BUSY" end
            station.operator=p.id;p.taskId=id("farm");p.harvest=station.kind;p.node=key
            p.farming=station.farm or rules.NewGather();p.farming.status="Progress"
            return true
        end
        if station.kind=="Workshop" then return false,"USE_WORKSHOP" end
        if station.kind=="Site" then return false,"USE_SITE" end
        if station.kind=="Market" then return false,"USE_MARKET" end
        local kind=rules.NodeKind(key)
        if kind then
            -- Harvest is open day and night (user decision 2026-11-01); only the closed summary blocks it.
            -- Nodes are not refilled at night, so the night uses what the day left.
            if m.period=="Closed" then return false,"HARVEST_DAY_ONLY" end
            if p.taskId or p.slots[1] or p.carry then return false,"HANDS_BUSY" end
            if count(p.bag)>=bagCap(s) then return false,"BAG_FULL" end
            if not rules.NodeOpen(kind,m.builds) then return false,"NODE_LOCKED" end
            if station.remaining<=0 then return false,"NODE_EMPTY" end
            if station.operator then return false,"WORK_BUSY" end
            station.operator=p.id;p.taskId=id("farm");p.harvest=kind;p.node=key
            if station.farm then p.farming=station.farm;p.farming.status="Progress"
            elseif kind=="Carrot" then p.farming=rules.NewCarrot();p.farming.status="Progress"
            elseif kind=="Mushroom" then p.farming=rules.NewTwist();p.farming.status="Progress"
            else resetFarm(p) end
            return true
        end
        -- A box is filled and emptied by Transfer with a chosen ingredient, not by a plain Use.
        if station.kind=="Box" then return false,"USE_BOX" end
        if key=="Depot" then
            if p.taskId then return false,"PLAYER_BUSY" end
            -- A carried ingredient goes back into the Depot bin.
            if p.carry then m.bin[p.carry]=(m.bin[p.carry] or 0)+1;p.carry=nil;return true end
            local held=p.slots[1] and s.items[p.slots[1]]
            if held then
                if station.itemId then return false,"COUNTER_FULL" end
                station.itemId=held.id;p.slots[1]=nil;held.ownerId=nil;held.slot=nil;held.location="Depot";store.Bump(held)
                return true
            end
            if station.itemId then
                local waiting=s.items[station.itemId]
                if waiting and waiting.location=="Depot" then hold(s,p,waiting);station.itemId=nil;return true end
                station.itemId=nil
            end
            if #boxKeys(s)>0 then return false,"USE_BOX" end
            local deposited=0
            for ingredient,n in pairs(p.bag) do m.bin[ingredient]=m.bin[ingredient]+n;p.bag[ingredient]=0;deposited=deposited+n end
            -- Stocking the shared bin is a valid participation event (GDD V4 10.3).
            if deposited>0 then p.events=(p.events or 0)+1 end
            return true
        end
        if key=="Board" then
            -- One press opens the night (user request 2026-11-09): from the day with a menu already on the board, Use Board
            -- goes through Prepare straight into business; a refused opening rolls the whole command back.
            if m.period=="Day" then m.period="Prepare" end
            if m.period=="Prepare" then
                -- Opening (user request 2026-11-08, replaces the fixed day queue): one guest per chair walks up at once;
                -- more keep coming while the restaurant is open (Tick, arrive) as long as a chair is free and a registered
                -- dish can still be made from the ingredients on hand. Guests order by taste (rules.PickOrder).
                local dishes=0;for _,recipe in ipairs(cfg.menuOrder) do if m.registered[recipe] then dishes=dishes+1 end end
                if dishes==0 then return false,"NO_REGISTERED_MENU" end
                local _,total=dishesLeft(s)
                if total==0 then return false,"NO_MENU_INGREDIENTS" end
                m.queue={};m.orderIds={};m.guestSlot=0;m.closing=nil;m.period="Business";m.issued=0;m.servedToday=0;m.lastEntry=nil
                for _=1,#m.tableIds do if not arrive(s) then break end end
                m.lastArrival=now;issue(s);return true
            end
            if m.period=="Business" then
                -- Closing time (2026-11-08): the first request stops new arrivals (m.closing); the day closes once every
                -- guest has left.
                for _,o in pairs(s.orders) do if o.customerState~="Exited" then
                    if not m.closing then m.closing=true;return true end
                    return false,"CUSTOMERS_REMAIN"
                end end
                -- Carried ingredients go back to the Depot; ingredients loaded on stations stay for tomorrow.
                for _,other in pairs(s.participants) do release(s,other);if other.carry then m.bin[other.carry]=(m.bin[other.carry] or 0)+1;other.carry=nil end end
                -- Closing never destroys paid ingredients or a work in progress.
                m.summary=d.FrameworkSupport.Copy(m.stats);m.summary.day=m.day
                -- 16 14.1 settlement: guests handled, then each participant's pocket (GDD V4 10.3/10.4
                -- participation reward) kept apart from the restaurant safe. Rewards wait in walletPending
                -- until the server credits cr_player_v1; ids are unique per session lineage, so a resend never pays twice.
                local guests={served=0,cancelled=0,left=0}
                for _,o in pairs(s.orders) do if o.rewarded then guests.served=guests.served+1 elseif o.state=="Cancelled" then guests.cancelled=guests.cancelled+1 else guests.left=guests.left+1 end end
                m.summary.guests=guests;m.summary.pocket={};m.walletPending=m.walletPending or {}
                for who,participant in pairs(s.participants) do
                    local total,base,bonus,eligible=rules.ParticipationReward(m.stats.sales,participant.servedToday or 0,participant.events or 0)
                    local entry={amount=total,base=base,bonus=bonus,eligible=eligible,events=participant.events or 0,served=participant.servedToday or 0}
                    if total>0 then
                        entry.id=s.sessionId..":"..id("reward")
                        m.walletPending[#m.walletPending+1]={id=entry.id,userId=who,amount=total}
                        if who==m.ownerId then m.wallet=(m.wallet or 0)+total end
                    end
                    m.summary.pocket[who]=entry
                end
                m.orderId=nil;m.closing=nil;m.period="Closed";return true
            end
            if m.period=="Closed" then
                m.day=m.day+1;m.period="Day";m.queue={};m.issued=0;m.orderIds={};m.closing=nil;m.guestSlot=0;m.stats=stats();s.orders={};for _,participant in pairs(s.participants) do participant.acquisitions={};participant.events=0;participant.servedToday=0 end
                for itemId,item in pairs(s.items) do if item.location=="Consumed" or item.location=="Discarded" then s.items[itemId]=nil end end
                s.epoch=s.epoch+1
                -- A site whose materials are all in is finished overnight (12 growth plan: night install).
                for key,b in pairs(m.builds or {}) do if b.stage=="Building" and m.day>=(b.readyDay or 0) then b.stage="Built";m.lastBuilt={id=id("built"),key=key,day=m.day};finishBuild(s,key) end end
                m.mood=rules.Mood(m.props,m.builds)
                -- Ending: since 2026-11-11 it plays when the last star is claimed (ClaimStar), not after a fixed day.
                refill(s)
                return true
            end
        end
        -- Plating table (2026-11-08): a carried topping (herb) goes onto the dish waiting on the plate and is used up there.
        if key=="Plate" and p.carry then
            if m.period=="Closed" then return false,"CLOSED_PERIOD" end
            local w=station.itemId and s.items[station.itemId]
            if not w or w.stage~="Plating" then return false,"PLATE_EMPTY" end
            local need=needsAt(s,w.recipeId,"Plate")[p.carry] or 0
            if need==0 then return false,"WRONG_INGREDIENT" end
            w.toppings=w.toppings or {}
            if (w.toppings[p.carry] or 0)>=need then return false,"INGREDIENT_LOADED" end
            w.toppings[p.carry]=(w.toppings[p.carry] or 0)+1;m.stats.used[p.carry]=m.stats.used[p.carry]+1;p.carry=nil
            return true
        end
        -- Ingredients are carried to the stations one at a time (user request 2026-11-08), any time but the
        -- closed summary, so stations can be filled before opening. Each needed ingredient is loaded once.
        if (key=="Prep" or key=="Soup" or key=="Kettle") and p.carry then
            if m.period=="Closed" then return false,"CLOSED_PERIOD" end
            if station.itemId and s.items[station.itemId] then return false,"STATION_BUSY" end
            -- The ingredient must still fit one unlocked dish of this station (growth slice: several dishes per station).
            if #stationRecipes(s,key,station.loaded,p.carry)==0 then
                local needed=((station.loaded or {})[p.carry] or 0)>0
                return false,needed and "INGREDIENT_LOADED" or "WRONG_INGREDIENT"
            end
            station.loaded=station.loaded or {};station.loadOrder=station.loadOrder or {}
            station.loaded[p.carry]=(station.loaded[p.carry] or 0)+1;station.loadOrder[#station.loadOrder+1]=p.carry;p.carry=nil
            return true
        end
        if m.period~="Business" then return false,"BUSINESS_REQUIRED" end
        if p.taskId then return false,"PLAYER_BUSY" end
        if key=="Prep" or key=="Soup" or key=="Kettle" then
            if p.slots[1] or p.carry then return false,"HANDS_BUSY" end
            local food=station.itemId and s.items[station.itemId]
            if food then
                if confirmed then return false,"WORK_EXISTS" end
                if food.stage=="Prepared" then hold(s,p,food);station.itemId=nil;return true end
                if food.stage=="SoupReady" or food.stage=="TeaReady" then return false,"USE_PLATE_ACTION" end
                return begin(s,p,food)
            end
            local recipe=recipeAt(s,key,station)
            if not confirmed then return false,"SELECT_MATERIALS" end
            if not m.registered[recipe] then return false,"MENU_DISABLED" end
            if not loadedFull(s,station,recipe) then return false,"MATERIALS_MISSING" end
            local linked={}
            for _,oid in ipairs(m.orderIds) do local o=s.orders[oid]
                -- Only guests still waiting or in line: a guest who left (cancelled, wait over) is never cooked for.
                if o.recipeId==recipe and not o.workId and (o.state=="Active" or o.state=="Queued") then linked[#linked+1]=oid end
                if #linked>=cfg.recipes[recipe].yield then break end
            end
            if #linked==0 then return false,"NO_UNASSIGNED_ORDER" end
            consume(s,station,recipe)
            -- The kettle starts steeping at once (17 5.2); the tap that lifts the strainer ends it (Pointer).
            -- Growth mini-games: the carrot board is three diagonal cuts, the skewer one stroke; the rice pot starts
            -- with the pan (Fry) instead of the wash.
            local cut=recipe=="HerbCarrot" and rules.NewCarrotCut() or (recipe=="MushroomSkewer" and rules.NewSkewer() or rules.NewCut())
            local stage=key=="Prep" and "Cut" or (key=="Kettle" and "Steep" or (recipe=="MushroomRice" and "Fry" or "Wash"))
            food=d.FoodItem.New({id=id("work"),recipeId=recipe,location=key,stage=stage,
                cookId=p.id,cut=cut,fry=recipe=="MushroomRice" and rules.NewFry() or nil,elapsed=0,good=0,steep=0,scores={},dirt={0,0,0,0,0,0},orderIds=linked})
            for _,oid in ipairs(linked) do s.orders[oid].workId=food.id;s.orders[oid].kitchenStatus="Cooking" end
            food.yield=cfg.recipes[recipe].yield;s.items[food.id]=food;station.itemId=food.id
            return begin(s,p,food)
        end
        if key=="Grill" then
            local food=station.itemId and s.items[station.itemId]
            if not food then
                food=p.slots[1] and s.items[p.slots[1]]
                if not food or food.stage~="Prepared" then return false,"PREPARED_FISH_REQUIRED" end
                food.stage="Grill";food.location="Grill";food.ownerId=nil;food.slot=nil;p.slots[1]=nil
                -- A carrot is rolled over three faces (growth mini-games); a fish or a skewer is flipped over two.
                food.heat=food.recipeId=="HerbCarrot" and {0,0,0} or {0,0};food.face=1;food.rolls=0;food.heating=true;station.itemId=food.id
                -- Pan (2026-11-08): the fish must be shaken and salted while it heats; the pan sticks when left still.
                -- Only the fish (2026-11-11, user report "굽는 로직도 이상해"): the carrot and the skewer sit on a grate over
                -- the embers, so nothing sticks; their game is turning each face at the right moment (heat only).
                if food.recipeId==F then food.pan=rules.NewPan();food.pan.lastShake=now end
                return true
            end
            if p.slots[1] or p.carry then return false,"HANDS_BUSY" end
            if food.stage=="Plating" and not (food.placed.fish and food.placed.herb) then return begin(s,p,food) end
            return false,"USE_PLATE_ACTION"
        end
        -- Plating table (user request 2026-11-08): the grilled dish in hand goes onto the plate; once its topping has
        -- been brought the panel opens to lay it on; the finished plate is taken with the Plate action.
        if key=="Plate" then
            local w=station.itemId and s.items[station.itemId]
            local held=p.slots[1] and s.items[p.slots[1]]
            if not w then
                if not held or held.stage~="Grilled" then return false,"GRILLED_DISH_REQUIRED" end
                held.stage="Plating";held.location="Plate";held.ownerId=nil;held.slot=nil;p.slots[1]=nil
                held.placed={fish=true};held.toppings=held.toppings or {};station.itemId=held.id;store.Bump(held)
                return true
            end
            if held or p.carry then return false,"HANDS_BUSY" end
            if w.stage=="Plating" and not w.placed.herb then
                if not toppingsFull(s,w) then return false,"TOPPING_MISSING" end
                return begin(s,p,w)
            end
            return false,"USE_PLATE_ACTION"
        end
        return false,"USE_ANOTHER_ACTION"
    end
    function api.Command(pid,c)
        local snapshot=store.Read()
        if not snapshot or snapshot.metadata.ownerId~=pid then return false,"OWNER_ONLY_SOLO_BUILD" end
        if type(c)~="table" or type(c.commandId)~="number" or c.commandId%1~=0 or c.commandId<1
            or c.commandId>1000000 or c.sessionId~=snapshot.sessionId or c.epoch~=snapshot.epoch then return false,"STALE_COMMAND" end
        local cached,why=d.CommandLedger.Lookup(c,pid)
        if cached~=nil then return cached and cached.ok or false,why or (cached and cached.reason) end
        local ok,reason
        if c.action=="Cancel" then
            ok,reason=store.Commit(nil,function(s) release(s,s.participants[pid]);return true end)
        elseif c.action=="Transfer" or c.action=="FinishStage" or c.action=="Discard" or c.action=="PlaceTable"
            or c.action=="TakeIngredient" or c.action=="UnloadIngredient" or c.action=="DepositBag" or c.action=="BuildDeposit"
            or c.action=="PickBlueprint" or c.action=="Craft" or c.action=="BuildStart" or c.action=="BuyRice" or c.action=="EndingSeen" or c.action=="ArrangeSlot" then
            ok,reason=store.Commit(nil,function(s)
                local m,p=s.metadata,s.participants[pid]
                -- Plaza market (12 growth plan 4, slice): rice for the mushroom rice, bought with restaurant money from star
                -- marketStar, straight into the Depot bin. Open every day (the weekly market is a later step).
                -- Storage slots (user request 2026-11-08): the owner arranges the Depot bin (scope Bin) or the bag (Bag) slots;
                -- the moved kind takes the slot and whatever was there takes its old one. Saved with the session / participant.
                if c.action=="ArrangeSlot" then
                    if c.scope=="Bag" then
                        p.bagOrder=rules.NormalizeOrder(p.bagOrder)
                        if not rules.ArrangeOrder(p.bagOrder,c.item,c.slot) then return false,"BAD_SLOT" end
                        return true
                    end
                    if c.scope~="Bin" then return false,"BAD_SLOT" end
                    m.binOrder=rules.NormalizeOrder(m.binOrder)
                    if not rules.ArrangeOrder(m.binOrder,c.item,c.slot) then return false,"BAD_SLOT" end
                    return true
                end
                if c.action=="BuyRice" then
                    if not s.stations.Market then return false,"TARGET_MISSING" end
                    if ((m.rep or {}).star or 1)<(cfg.marketStar or 4) then return false,"MARKET_LOCKED" end
                    if p.taskId or not reachable(pid,"Market") then return false,"OUT_OF_RANGE" end
                    local n=(rules.Integer(c.quantity) and c.quantity>0) and c.quantity or 1;local price=(cfg.market or {}).Rice or 8
                    if m.coins<price*n then return false,"NOT_ENOUGH_COINS" end
                    m.coins=m.coins-price*n;m.bin.Rice=(m.bin.Rice or 0)+n;return true
                end
                -- The ending has been watched: free play goes on from the next day.
                if c.action=="EndingSeen" then if m.ending then m.ending.seen=true end;return true end
                -- Workshop build flow (12 growth plan 5, step 3). The repaired workshop picks a blueprint, turns raw
                -- materials into parts in a panel (Craft) and starts one build at a time with restaurant money; the
                -- site is finished on the morning after (day change). Not while the restaurant is open.
                if c.action=="PickBlueprint" or c.action=="Craft" or c.action=="BuildStart" then
                    local shop=m.builds and m.builds.Workshop
                    if not s.stations.Workshop then return false,"TARGET_MISSING" end
                    if not shop or shop.stage~="Built" then return false,"WORKSHOP_BROKEN" end
                    if p.taskId or not reachable(pid,"Workshop") then return false,"OUT_OF_RANGE" end
                    m.parts=m.parts or {Plank=0,Cut=0}
                    if c.action=="PickBlueprint" then
                        local need=c.blueprint~="Workshop" and cfg.builds[c.blueprint]
                        if not need then return false,"UNKNOWN_BLUEPRINT" end
                        if (need.star or 1)>((m.rep and m.rep.star) or 1) then return false,"BLUEPRINT_LOCKED" end
                        local b=m.builds[c.blueprint];if b and b.stage~="Broken" then return false,"BUILD_STARTED" end
                        m.blueprint=c.blueprint;return true
                    end
                    if m.period=="Business" then return false,"WORKSHOP_BUSINESS" end
                    if c.action=="Craft" then
                        local need=cfg.parts[c.part]
                        if not need then return false,"UNKNOWN_PART" end
                        if p.slots[1] or p.carry then return false,"HANDS_BUSY" end
                        for item in pairs(cfg.materials) do if (m.materials[item] or 0)<(need[item] or 0) then return false,"MATERIALS_MISSING" end end
                        p.taskId=id("craft");p.harvest=c.part=="Plank" and "Saw" or "Chisel";p.node="Workshop"
                        p.farming={status="Progress",part=c.part}
                        return true
                    end
                    local key=c.blueprint or m.blueprint;local need=key~="Workshop" and cfg.builds[key]
                    if not need then return false,"UNKNOWN_BLUEPRINT" end
                    if (need.star or 1)>((m.rep and m.rep.star) or 1) then return false,"BLUEPRINT_LOCKED" end
                    local b=m.builds[key];if b and b.stage~="Broken" then return false,"BUILD_STARTED" end
                    for _,other in pairs(m.builds) do if other.stage=="Building" then return false,"WORKSHOP_BUSY" end end
                    for part in pairs(cfg.parts) do if (m.parts[part] or 0)<(need[part] or 0) then return false,"PARTS_MISSING" end end
                    if m.coins<(need.cost or 0) then return false,"NOT_ENOUGH_COINS" end
                    for part in pairs(cfg.parts) do m.parts[part]=m.parts[part]-(need[part] or 0) end
                    m.coins=m.coins-(need.cost or 0)
                    -- Finished as soon as it is crafted (user request 2026-11-10): no overnight wait any more.
                    m.builds[key]={stage="Built",readyDay=m.day,Wood=0,Stone=0}
                    m.lastBuilt={id=id("built"),key=key,day=m.day};finishBuild(s,key);m.mood=rules.Mood(m.props,m.builds)
                    if m.blueprint==key then m.blueprint=nil end
                    return true
                end
                -- Stores the whole bag in the Depot bin and nothing else: unlike Use Depot it never picks up a
                -- dish parked on the counter or returns a carried ingredient (user request 2026-11-08).
                -- Campground build (2026-11-08): wood and stone from the restaurant's materials go to a broken site.
                -- Once everything it needs is in, it is built at once (user request 2026-11-10; was overnight).
                if c.action=="BuildDeposit" then
                    local need=c.target=="Workshop" and cfg.builds[c.target]
                    if not need or not s.stations[c.target] then return false,"TARGET_MISSING" end
                    if p.taskId or not reachable(pid,c.target) then return false,"OUT_OF_RANGE" end
                    m.builds=m.builds or {};local b=m.builds[c.target] or {stage="Broken",Wood=0,Stone=0};m.builds[c.target]=b
                    if b.stage~="Broken" then return false,"BUILD_STARTED" end
                    m.materials=m.materials or {Wood=0,Stone=0}
                    local moved,full=0,true
                    for item in pairs(cfg.materials) do
                        local n=math.min(math.max(0,(need[item] or 0)-(b[item] or 0)),m.materials[item] or 0)
                        if n>0 then m.materials[item]=m.materials[item]-n;b[item]=(b[item] or 0)+n;moved=moved+n end
                        if (b[item] or 0)<(need[item] or 0) then full=false end
                    end
                    if moved==0 then return false,"MATERIALS_MISSING" end
                    if full then b.stage="Built";b.readyDay=m.day;m.lastBuilt={id=id("built"),key=c.target,day=m.day};finishBuild(s,c.target);m.mood=rules.Mood(m.props,m.builds) end
                    return true
                end
                if c.action=="DepositBag" then
                    if p.taskId or not reachable(pid,"Depot") then return false,"OUT_OF_RANGE" end
                    local deposited=0
                    for ingredient,n in pairs(p.bag) do if cfg.items[ingredient] and n>0 then m.bin[ingredient]=(m.bin[ingredient] or 0)+n;p.bag[ingredient]=0;deposited=deposited+n end end
                    if deposited==0 then return false,"BAG_EMPTY" end
                    -- Stocking the shared bin is a valid participation event (GDD V4 10.3).
                    p.events=(p.events or 0)+1
                    return true
                -- User request 2026-11-08: one ingredient at a time from the Depot into an empty hand.
                elseif c.action=="TakeIngredient" then
                    if p.taskId or not reachable(pid,"Depot") then return false,"OUT_OF_RANGE" end
                    if m.period=="Closed" then return false,"CLOSED_PERIOD" end
                    if not cfg.items[c.item] then return false,"BAD_QUANTITY" end
                    if p.slots[1] or p.carry then return false,"HANDS_BUSY" end
                    if (m.bin[c.item] or 0)<1 then return false,"MATERIALS_MISSING" end
                    m.bin[c.item]=m.bin[c.item]-1;p.carry=c.item
                    return true
                elseif c.action=="UnloadIngredient" then
                    -- Takes back the ingredient loaded last on a station that has not started cooking.
                    local st=s.stations[c.target]
                    if not st or not (c.target=="Prep" or c.target=="Soup" or c.target=="Kettle") then return false,"TARGET_MISSING" end
                    if p.taskId or not reachable(pid,c.target) then return false,"OUT_OF_RANGE" end
                    if m.period=="Closed" then return false,"CLOSED_PERIOD" end
                    if p.slots[1] or p.carry then return false,"HANDS_BUSY" end
                    local order=st.loadOrder or {};local item=order[#order]
                    if not item or ((st.loaded or {})[item] or 0)<1 then return false,"NOTHING_LOADED" end
                    order[#order]=nil;st.loaded[item]=st.loaded[item]-1;p.carry=item
                    return true
                elseif c.action=="Transfer" then
                    -- target = an ingredient box when the session has boxes, else the shared bin at the Depot.
                    local box=rules.IsBox(c.target) and s.stations[c.target] or nil
                    if p.taskId or not reachable(pid,box and c.target or "Depot") then return false,"OUT_OF_RANGE" end
                    if not cfg.items[c.item] or not rules.Integer(c.quantity) or c.quantity<1 then return false,"BAD_QUANTITY" end
                    if not box and #boxKeys(s)>0 then return false,"USE_BOX" end
                    local from,to
                    if c.direction=="Deposit" then from,to=p.bag,m.bin
                    elseif c.direction=="Withdraw" then from,to=m.bin,p.bag
                    else return false,"BAD_DIRECTION" end
                    if box and to==m.bin and box.item and box.item~=c.item then return false,"BOX_OTHER_ITEM" end
                    if box and from==m.bin and (box.item~=c.item or (box.count or 0)<c.quantity) then return false,"MATERIALS_MISSING" end
                    if from[c.item]<c.quantity then return false,"MATERIALS_MISSING" end
                    if to==p.bag and count(p.bag)+c.quantity>bagCap(s) then return false,"BAG_FULL" end
                    from[c.item]=from[c.item]-c.quantity;to[c.item]=to[c.item]+c.quantity
                    if box then
                        box.count=(box.count or 0)+(to==m.bin and c.quantity or -c.quantity)
                        box.item=box.count>0 and c.item or nil
                        -- Stocking a box is a valid participation event, like stocking the shared bin (GDD V4 10.3).
                        if to==m.bin then p.events=(p.events or 0)+1 end
                    end
                    return true
                elseif c.action=="PlaceTable" then
                    -- User decision 2026-11-05: tables may be placed any time the restaurant is not open
                    -- (before opening and after closing); only business hours are locked.
                    if m.period=="Business" or p.taskId then return false,"BUSINESS_OPEN" end
                    -- Cell placement on the hall grid: the Scene decides the area, the aisle and the blocked cells.
                    if not rules.Integer(c.col) or not rules.Integer(c.row) or not rules.Integer(c.rotation) or c.rotation%90~=0 then return false,"BAD_PLACEMENT" end
                    local key=c.tableId;local cost
                    if key then
                        -- A table must be owned; a station, the bonfire or a box must be one the Scene can move.
                        if type(key)~="string" then return false,"UNKNOWN_TABLE" end
                        if rules.IsTable(key) then if not m.layout[key] then return false,"UNKNOWN_TABLE" end
                        elseif not s.stations[key] or not movable[key] then return false,"UNKNOWN_TABLE" end
                    else
                        -- GDD V4 0.7 E1: T3 60 G, T4 96 G; nothing beyond maxTables.
                        cost=rules.TableCost(#m.tableIds,rules.TableCap(perks(s)))
                        if not cost then return false,"TABLE_LIMIT" end
                    end
                    local free,blocked=rules.PlacementOk(layout,m.layout,c.col,c.row,c.rotation%360,key,key)
                    if not free then return false,blocked end
                    if not key then
                        if m.coins<cost then return false,"NOT_ENOUGH_COINS" end
                        key="Table"..(#m.tableIds+1);m.coins=m.coins-cost;m.tableIds[#m.tableIds+1]=key
                    end
                    setTable(s,key,{col=c.col,row=c.row,rotation=c.rotation%360},true)
                    return true
                end
                local w=c.workId and s.items[c.workId]
                if not w or not reachable(pid,w.location) or w.location=="Consumed" or w.location=="Discarded" then return false,"STALE_WORK" end
                if c.action=="Discard" then
                    if w.operator and w.operator~=pid then return false,"WORK_BUSY" end
                    for _,oid in ipairs(w.orderIds or {}) do
                        local o=s.orders[oid]
                        if o and not o.rewarded then
                            o.workId=nil;o.kitchenStatus="Waiting"
                            if not canPay(s,w.recipeId) then
                                o.state="Cancelled";o.kitchenStatus="Cancelled";o.customerState=o.tableId=="Queue" and "Exited" or "Leaving";o.customerTime=0
                            end
                        end
                    end
                    if p.workId==w.id then release(s,p) end
                    w.location="Discarded";w.status="Discarded";w.heating=false
                    for _,st in pairs(s.stations) do if st.itemId==w.id then st.itemId=nil end end
                    return true
                end
                if p.workId~=w.id or p.taskId~=c.taskId then return false,"STALE_WORK" end
                -- The wash now ends with its own brush stroke, so no stage is finished by a button.
                return false,"WRONG_STAGE"
            end)
        elseif c.action=="ClaimStar" then
            -- Reputation stars (2026-11-08): with every goal of the next star met, the star and its rewards are
            -- taken in one step. Any period; not in the middle of a task.
            ok,reason=store.Commit(nil,function(s)
                local m,p=s.metadata,s.participants[pid]
                if p.taskId then return false,"PLAYER_BUSY" end
                local rep=m.rep;if not rep then return false,"STAR_NOT_READY" end
                local _,ready,goal=rules.StarProgress(rep)
                if not goal then return false,"STAR_MAX" end
                if not ready then return false,"STAR_NOT_READY" end
                rep.star=goal.star;rules.ApplyStarRewards(rep.perks,goal)
                -- Menu board slots open with the star itself (user request 2026-11-10); slots bought before stay.
                m.menuSlots=math.max(m.menuSlots or cfg.menuSlots,rules.MenuSlotsFor(rep.star))
                m.lastStar={star=goal.star,serial=((m.lastStar or {}).serial or 0)+1}
                -- Ending (20-minute run, user request 2026-11-11): the top star is the end of the story; it plays once,
                -- then free play goes on.
                if not rules.StarGoal(rep.star) and not m.ending then m.ending={day=m.day,seen=false,serial=1} end
                return true
            end)
        elseif c.action=="RegisterMenu" then
            ok,reason=store.Commit(nil,function(s)
                local m,p=s.metadata,s.participants[pid]
                if not reachable(pid,"Board") then return false,"OUT_OF_RANGE" end
                if p.taskId then return false,"PLAYER_BUSY" end
                if m.period~="Day" and m.period~="Prepare" then return false,"MENU_LOCKED" end
                local mix=c.ingredients
                if type(mix)~="table" then return false,"UNKNOWN_RECIPE" end
                for key,n in pairs(mix) do
                    if not cfg.items[key] or type(n)~="number" or n%1~=0 or n<0 or n>3 then return false,"UNKNOWN_RECIPE" end
                end
                local recipe=rules.RecipeFor(mix)
                if not recipe then return false,"UNKNOWN_RECIPE" end
                -- 17 5.1 unlock table: herb tea opens on day 2 (after the first settlement).
                -- Reputation stars (2026-11-08): herb tea opens at star 2, seafood soup at star 3.
                if not rules.RecipeUnlocked(recipe,perks(s)) then return false,"RECIPE_LOCKED" end
                -- GDD V4 0.7 E5: the menu board holds menuSlots dishes (basic 2); re-registering one is free.
                if not m.registered[recipe] then
                    local n=0;for _ in pairs(m.registered) do n=n+1 end
                    if n>=(m.menuSlots or cfg.menuSlots) then return false,"MENU_SLOTS_FULL" end
                end
                m.registered[recipe]=true;m.period="Prepare"
                return true
            end)
        elseif c.action=="FinishCooking" or c.action=="Plate" then
            ok,reason=store.Commit(nil,function(s)
                local p,m=s.participants[pid],s.metadata
                if m.period~="Business" then return false,"BUSINESS_REQUIRED" end
                if c.target~="Grill" and c.target~="Soup" and c.target~="Kettle" and c.target~="Plate" then return false,"TARGET_MISSING" end
                if not reachable(pid,c.target) then return false,"OUT_OF_RANGE" end
                if p.taskId then return false,"PLAYER_BUSY" end
                if p.slots[1] then return false,"HANDS_BUSY" end
                local station=s.stations[c.target];local w=station.itemId and s.items[station.itemId]
                if not w or w.id~=c.workId then return false,"STALE_WORK" end
                if c.action=="FinishCooking" then
                    if c.target~="Grill" or w.stage~="Grill" then return false,"WRONG_STAGE" end
                    -- GDD 6.3/14.2: a burnt face is unsellable (discard instead); undercooked fish keeps grilling.
                    local verdict=rules.GrillVerdict(w.heat,w.pan)
                    if verdict then return false,verdict end
                    if w.recipeId=="HerbCarrot" and (w.rolls or 0)<cfg.mini.roll.rolls then return false,"ROLL_MORE" end
                    w.scores.cut=w.prepScore;w.scores.grill=rules.GrillScore(w.heat,w.pan)
                    w.score=rules.Quality(w.recipeId,w.scores);w.heating=false
                    -- Plating table (2026-11-08): with a plate station the grilled dish leaves the fire in the cook's hands
                    -- (stage Grilled) and is finished at the plate. Without one the old plating opens here.
                    if s.stations.Plate then w.stage="Grilled";station.itemId=nil;hold(s,p,w);return true end
                    -- Plating: a fish is moved to the plate and the herb laid on; the carrot and the skewer are already
                    -- on the plate, only the herb is tapped on (growth mini-games).
                    w.stage="Plating";w.placed=w.recipeId==F and {} or {fish=true};return begin(s,p,w)
                end
                if w.stage=="Plating" then
                    if not w.placed.fish or not w.placed.herb then return false,"PLATING_REQUIRED" end
                    w.quality="Ready";w.stage="Ready";w.status="Completed";hold(s,p,w);station.itemId=nil
                elseif w.stage=="SoupReady" or w.stage=="TeaReady" then
                    -- Ladle one serving now; holding over the bowl pours (Tick), release fills it.
                    w.stage="Portion";w.pour=0;w.pouring=false;return begin(s,p,w)
                else return false,"WRONG_STAGE" end
                return true
            end)
        elseif c.action=="FarmPointer" or c.action=="Spear" then
            ok,reason=store.Commit(nil,function(s)
                local p=s.participants[pid];local f=p.farming
                if not f or c.taskId~=p.taskId then return false,"STALE_WORK" end
                if not reachable(pid,p.node) then release(s,p);return true end
                if c.action=="FarmPointer" then return farmPointer(s,p,c) end
                if p.harvest~="Fish" then return false,"NOT_FISHING" end
                if f.strikeAt or now<(f.cooldownUntil or 0) then return false,"SPEAR_COOLDOWN" end
                f.strikeAt=now+cfg.spearDelay;f.strikeX=f.aimX;f.strikeY=f.aimY;f.result="준비"
                return true
            end)
        elseif c.action=="Pointer" then
            ok,reason=store.Commit(nil,function(s)
                local p=s.participants[pid];local w=p.workId and s.items[p.workId]
                -- Pan grilling (2026-11-08): the fish on the grill is shaken and salted without taking the work (no task),
                -- so the cook can still walk away; left alone the pan sticks on its own (PanTick).
                local grilled=c.workId and s.items[c.workId]
                if grilled and grilled.stage=="Grill" and grilled.location=="Grill" and grilled.pan and (not w or w.id~=grilled.id) then
                    if not reachable(pid,"Grill") then return false,"OUT_OF_RANGE" end
                    if p.taskId then return false,"PLAYER_BUSY" end
                    if type(c.x)~="number" or type(c.y)~="number" or c.x~=c.x or c.y~=c.y or math.abs(c.x)>2 or math.abs(c.y)>2 then return false,"BAD_POINTER" end
                    if c.edge~="Press" and c.edge~="Drag" and c.edge~="Release" then return false,"BAD_POINTER" end
                    rules.Pan(grilled.pan,c.x,c.y,c.edge,now);return true
                end
                if not w or c.workId~=w.id or c.taskId~=p.taskId then
                    local finished=s.items[c.workId]
                    if c.edge=="Release" and finished and finished.stage=="Prepared" and finished.taskId==c.taskId
                        and finished.cookId==pid then return true end
                    return false,"STALE_WORK"
                end
                if not reachable(pid,w.location) then release(s,p);return true end
                local x,y=c.x,c.y
                if type(x)~="number" or type(y)~="number" or x~=x or y~=y or math.abs(x)>2 or math.abs(y)>2 then return false,"BAD_POINTER" end
                if w.stage=="Cut" then
                    if c.edge~="Press" and c.edge~="Drag" and c.edge~="Release" then return false,"BAD_POINTER" end
                    local done,score
                    if w.recipeId=="HerbCarrot" then done=rules.CarrotCut(w.cut,x,y,c.edge);score=w.cut.score
                    elseif w.recipeId=="MushroomSkewer" then done=rules.Skewer(w.cut,x,y,c.edge);score=w.cut.score
                    else done=rules.Cut(w.cut,x,y,c.edge,now);score=rules.CutScore(w.cut) end
                    if done then
                        w.prepScore=score or 0;w.scores.cut=w.prepScore;w.stage="Prepared";w.prepared=true;release(s,p)
                    end
                elseif w.stage=="Fry" then
                    -- Mushroom rice: shake the pan; once the mushrooms are done the rice goes in and the pot boils (Boil).
                    if w.fry and rules.Fry(w.fry,x,y,c.edge,now) then w.scores.fry=rules.FryScore(w.fry);w.stage="Boil";w.boil=0 end
                elseif w.stage=="Boil" then
                    -- Any tap opens the lid; the moment decides the score (LidScore).
                    if c.edge=="Release" then riceDone(s,w,rules.LidScore(w.boil or 0)) end
                elseif w.stage=="Wash" then
                    if rules.Wash(w,x,y,c.edge) then w.scores.wash=rules.WashScore(w);w.washPointer=nil;w.stage="Soup";w.soup=rules.NewSoup() end
                elseif w.stage=="Soup" then
                    if w.soup and rules.Stir(w.soup,x,y,c.edge,now) then soupDone(s,w) end
                elseif w.stage=="Steep" then
                    -- 17 5.2: a tap lifts the strainer; the first second is the leaves going in, not a tap.
                    if c.edge=="Release" and (w.steep or 0)>=cfg.tea.minTap then teaDone(s,w) end
                elseif w.stage=="Portion" then
                    if c.edge=="Press" then w.pouring=true
                    elseif c.edge=="Release" and w.pouring then pourBowl(s,p,w) end
                elseif w.stage=="Plating" then
                    if c.edge=="Press" then
                        w.dragItem=(x-.2)^2+(y-.55)^2<.13^2 and "fish" or ((x-.78)^2+(y-.78)^2<.1^2 and "herb" or nil)
                    elseif c.edge=="Release" then
                        -- The herb reaches the plate by drag; on a carrot or skewer plate a tap on the herb lays it too.
                        if w.dragItem and ((x-.65)^2+(y-.4)^2<.17^2 or (w.recipeId~=F and w.dragItem=="herb" and (x-.78)^2+(y-.78)^2<.12^2)) then w.placed[w.dragItem]=true end
                        w.dragItem=nil
                        if w.placed.fish and w.placed.herb then
                            s.metadata.stats.completed=s.metadata.stats.completed+1
                            p.events=(p.events or 0)+1
                            for _,oid in ipairs(w.orderIds) do if s.orders[oid] then s.orders[oid].kitchenStatus="Ready" end end
                            release(s,p);w.status="Completed"
                        end
                    end
                end
                return true
            end)
        elseif c.action=="Use" and type(c.target)=="string" and c.target:match("^Table") then
            local p=snapshot.participants[pid];local food=p.slots[1] and snapshot.items[p.slots[1]];local o=activeOrder(snapshot,c.target,food)
            if food and o then ok,reason=serving.Serve(pid,food.id,o.id,food.version,o.version) else ok,reason=false,"MATCHING_PLATE_REQUIRED" end
        elseif c.action=="Use" or c.action=="StartCooking" or c.action=="Alternate" then
            if not snapshot.stations[c.target] or not reachable(pid,c.target) then ok,reason=false,"OUT_OF_RANGE"
            else ok,reason=store.Commit(nil,function(s)
                local p=s.participants[pid]
                if c.action=="Use" then return use(s,p,c.target,false) end
                if c.action=="StartCooking" then
                    if c.target~="Prep" and c.target~="Soup" and c.target~="Kettle" then return false,"TARGET_MISSING" end
                    return use(s,p,c.target,true)
                end
                if c.target=="Board" and (s.metadata.period=="Day" or s.metadata.period=="Prepare") then
                    return false,"REGISTER_COMBINATION"
                end
                if c.target=="Grill" then
                    local w=s.stations.Grill.itemId and s.items[s.stations.Grill.itemId]
                    if not w then return false,"GRILL_EMPTY" end
                    if w.stage~="Grill" then return false,"WRONG_STAGE" end
                    -- A delayed drag must not flip a replacement fish or undo an accepted flip.
                    if c.workId~=nil and c.workId~=w.id then return false,"STALE_WORK" end
                    if c.expectedFace~=nil and c.expectedFace~=w.face then return false,"STALE_WORK" end
                    if p.taskId then return false,"PLAYER_BUSY" end
                    if p.slots[1] then return false,"HANDS_BUSY" end
                    -- Flip (two faces) or roll (three faces, growth mini-games); rolls are counted for the carrot.
                    w.face=w.face%math.max(2,#w.heat)+1;w.rolls=(w.rolls or 0)+1
                    -- The flip moves the fish: it counts as a shake for the sticking timer.
                    if w.pan then w.pan.lastShake=now end
                    return true
                end
                return false,"NO_ALTERNATE"
            end) end
        else ok,reason=false,"UNKNOWN_ACTION" end
        local result={ok=ok==true,reason=type(reason)=="string" and reason or nil}
        d.CommandLedger.Record(c,pid,result)
        return result.ok,result.reason
    end
    function api.Tick(dt)
        now=now+dt
        return store.Commit(nil,function(s)
            s.stageTime=now;s.metadata.nextSerial=serial
            -- Node respawn (user request 2026-11-01): day or night, each node below its share regrows one
            -- ingredient every respawnSeconds. The closed summary pauses it; a full node keeps no timer.
            -- GDD V4 0.7 E2: a node regrows at most RegrowCap (2 x headcount) ingredients per day; the
            -- counter (st.regrown) resets with the next day's refill.
            if s.metadata.period~="Closed" then
                local cap=rules.RegrowCap(headcount(s))
                for kind in pairs(cfg.nodes) do
                    for key,share in pairs(rules.NodeOpen(kind,s.metadata.builds) and rules.NodeShares(kind,headcount(s)) or {}) do
                        local st=s.stations[key]
                        if st and (st.remaining or 0)<share and (st.regrown or 0)<cap then
                            st.regen=(st.regen or 0)+dt
                            -- An emptied node regrows on another free candidate spot (random spawn, 2026-11-08).
                            if st.regen>=cfg.respawnSeconds then if (st.remaining or 0)<=0 then relocate(s,key,kind) end;st.remaining=(st.remaining or 0)+1;st.regrown=(st.regrown or 0)+1;st.regen=0 end
                        elseif st then st.regen=nil end
                    end
                end
            end
            if s.metadata.period=="Business" then
                for _,o in pairs(s.orders) do
                    o.customerTime=(o.customerTime or 0)+dt
                    -- Guest wait (GDD V4 0.5 / 7.1): counted from the order until it is served. When it runs out the
                    -- guest leaves without paying and without affinity (state TimedOut, counted as "left" in the
                    -- summary); a dish being cooked for that guest stays and may serve another guest.
                    if o.customerState=="Waiting" and not o.rewarded then
                        local limit=o.wait or cfg.guestWaitSeconds or 0
                        if limit>0 then limit=limit+(perks(s).patience or 0) end
                        if limit>0 then
                            o.waited=(o.waited or 0)+dt;o.patienceLeft=math.max(0,limit-o.waited)
                            if o.waited>=limit then
                                local w=o.workId and s.items[o.workId]
                                if w and w.orderIds then for k=#w.orderIds,1,-1 do if w.orderIds[k]==o.id then table.remove(w.orderIds,k) end end end
                                o.state="TimedOut";o.kitchenStatus="Left";o.customerState="Leaving";o.customerTime=0;o.workId=nil;o.patienceLeft=nil
                                s.metadata.lastLeft={orderId=o.id,recipeId=o.recipeId,tableId=o.tableId}
                            end
                        else o.patienceLeft=nil end
                    elseif o.patienceLeft then o.patienceLeft=nil end
                    local transition={Entering={cfg.entrySeconds,"Walking"},Walking={cfg.walkSeconds,"Seated"},Seated={.5,"Ordering"},
                        Ordering={.5,"Waiting"},Eating={cfg.eatSeconds,"Paying"},Paying={1,"Leaving"},Leaving={cfg.exitSeconds,"Exited"}}
                    local nextState=transition[o.customerState]
                    if nextState and o.customerTime>=nextState[1] then
                        o.customerState=nextState[2];o.customerTime=0
                        if o.customerState=="Waiting" then o.state="Active" end
                    end
                end
                issue(s)
                -- Guests keep coming while open (2026-11-08): one arrival per gap when a chair and a dish are free.
                if not s.metadata.closing and now-(s.metadata.lastArrival or 0)>=arrivalGap(s) then if not arrive(s) then s.metadata.lastArrival=now end end
            end
            for pid,p in pairs(s.participants) do
                if p.harvest then
                    local node=s.stations[p.node]
                    if not reachable(pid,p.node) then release(s,p)
                    elseif p.harvest=="Fish" then
                        local f=p.farming;f.elapsed=f.elapsed+dt;fishPosition(f)
                        if f.strikeAt and now>=f.strikeAt then
                            local hit=false
                            for _,fish in ipairs(f.fishes) do if (fish.x-f.strikeX)^2+(fish.y-f.strikeY)^2<=cfg.fishRadius^2 then hit=true;break end end
                            f.strikeAt=nil;f.cooldownUntil=now+cfg.spearCooldown;f.revealUntil=hit and now+.8 or nil
                            f.result=hit and "적중! 생선 +1" or "빗나감 · 물고기가 흩어졌어요"
                            if hit then award(s,p) end
                            if node.remaining<=0 or count(p.bag)>=bagCap(s) then release(s,p) end
                        end
                    end
                end
                if p.workId then
                    local w=s.items[p.workId]
                    if not reachable(pid,w.location) then release(s,p)
                    elseif w.stage=="Portion" and w.pouring then
                        w.pour=math.min(cfg.pourMax,(w.pour or 0)+dt*cfg.pourRate)
                        if w.pour>=cfg.pourMax then pourBowl(s,p,w) end
                    end
                end
            end
            for _,w in pairs(s.items) do
                if w.stage=="Grill" and w.heating then w.heat[w.face]=math.min(110,w.heat[w.face]+dt*cfg.heatRate);if w.pan then rules.PanTick(w.pan,dt,now) end
                -- The rice pot boils on its own; left too long it opens itself (late lid, low score).
                elseif w.stage=="Boil" and w.location~="Discarded" then w.boil=(w.boil or 0)+dt;if w.boil>=cfg.mini.boil.lidMax+cfg.mini.boil.auto then riceDone(s,w,rules.LidScore(w.boil)) end
                -- The soup pot boils on its own, panel open or not (GDD V4 0.6).
                elseif w.stage=="Soup" and w.soup and w.location~="Discarded" and rules.SoupTick(w.soup,dt) then soupDone(s,w)
                -- Tea steeps on its own too (17 5.2); only the strainer tap ends it, so a late tap is a bitter cup.
                elseif w.stage=="Steep" and w.location~="Discarded" then w.steep=(w.steep or 0)+dt end
            end
            return true
        end)
    end
    function api.Export()
        local s=store.Read();s.metadata.nextSerial=serial;s.metadata.coins=nil;s.metadata.wallet=nil
        return {schemaVersion=2,ownerId=s.metadata.ownerId,state=s,serial=serial,now=now}
    end
    function api.Restore(record,uid)
        if type(record)~="table" or record.schemaVersion~=2 or record.ownerId~=uid or type(record.state)~="table" then return false,"INVALID_SAVE" end
        local saved=record.state;local m=saved.metadata;local p=saved.participants and saved.participants[uid]
        if not m or m.ownerId~=uid or not p or not rules.Integer(m.day) or m.day<1 then return false,"INVALID_SAVE" end
        for _,bag in ipairs({p.bag,m.bin,m.reserved}) do
            if type(bag)~="table" then return false,"INVALID_SAVE" end
            -- An ingredient this build added (carrot, mushroom, rice) is simply absent from an older save: zero.
            for key in pairs(cfg.items) do if bag[key]==nil then bag[key]=0 end;if not rules.Integer(bag[key]) then return false,"INVALID_SAVE" end end
        end
        if not rules.Integer(record.serial) or not rules.Finite(record.now) then return false,"INVALID_SAVE" end
        local ok,why=store.Commit(nil,function(s)
            -- Legacy v2 records may still carry coins; the current ledger copy always wins.
            local currentId,balance,initial=s.sessionId,s.metadata and s.metadata.coins or 0,s.stations
            local wallet=s.metadata and s.metadata.wallet or 0
            for key,value in pairs(saved) do if key~="sessionId" and key~="revision" then s[key]=d.FrameworkSupport.Copy(value) end end
            s.sessionId=currentId;s.epoch=(saved.epoch or 0)+1;s.metadata.coins=balance;s.metadata.wallet=wallet
            if type(s.metadata.walletPending)~="table" then s.metadata.walletPending={} end
            -- Storage slot order and the closing flag (2026-11-08): a save without them starts with the default order.
            s.metadata.binOrder=rules.NormalizeOrder(s.metadata.binOrder)
            if s.metadata.closing~=true then s.metadata.closing=nil end
            if not rules.Integer(s.metadata.guestSlot) then s.metadata.guestSlot=0 end
            if not rules.Finite(s.metadata.lastArrival) then s.metadata.lastArrival=nil end
            for _,pp in pairs(s.participants) do pp.bagOrder=rules.NormalizeOrder(pp.bagOrder) end
            -- Reputation stars (2026-11-08): a save from before them starts at star 1; one already past day 1 keeps
            -- herb tea, which used to open on day 2. Every field is checked so a bad save cannot grant rewards.
            local rep=s.metadata.rep
            if type(rep)~="table" or not rules.Integer(rep.star) or rep.star<1 then
                rep=rules.NewReputation();if s.metadata.day>=2 then rep.perks.recipes.HerbTea=true end;s.metadata.rep=rep
            end
            rep.star=math.min(rep.star,#cfg.stars+1)
            if not rules.Finite(rep.points) or rep.points<0 then rep.points=0 end
            if not rules.Finite(rep.bestShift) or rep.bestShift<0 then rep.bestShift=0 end
            if type(rep.served)~="table" then rep.served={} end
            for k,v in pairs(rep.served) do if not cfg.recipes[k] or not rules.Integer(v) then rep.served[k]=nil end end
            if type(rep.perks)~="table" then rep.perks=rules.NewReputation().perks end
            local pk=rep.perks
            for _,k in ipairs({"tables","bag","patience","tips"}) do if not rules.Finite(pk[k]) or pk[k]<0 then pk[k]=0 end end
            if pk.ride~=nil and (not rules.Finite(pk.ride) or pk.ride<1) then pk.ride=nil end
            if type(pk.recipes)~="table" then pk.recipes={} end
            for _,w in pairs(s.items) do
                -- Saves from the old line-tracing prep (no cut.v) restart the three cuts from the head:
                -- the fish stays paid for, and old partial strokes carry no score into the new gestures.
                -- Prepared fish keep their prepScore; the old cut record is no longer read.
                if w.cut and not w.cut.v then w.cut=w.stage=="Cut" and (w.recipeId=="HerbCarrot" and rules.NewCarrotCut() or (w.recipeId=="MushroomSkewer" and rules.NewSkewer() or rules.NewCut())) or nil end
                if w.stage=="Fry" and type(w.fry)~="table" then w.fry=rules.NewFry() end
                if w.stage=="Boil" and not rules.Finite(w.boil) then w.boil=0 end
                if w.cut then w.cut.down=false;w.cut.path=nil end
                -- The old 10 s stir (no soup record) restarts as the first boil-up; the wash score stays.
                -- A boil-up caught mid-way by the save comes back calm, so that round is not lost.
                -- A pot from the boil-up rule (no soup.v 3) starts over as a fresh simmer pot; the wash score stays.
                if w.stage=="Soup" then
                    if type(w.soup)~="table" or w.soup.v~=3 then w.soup=rules.NewSoup();w.elapsed=nil;w.good=nil end
                    w.soup.sliding=false
                end
                -- A fish on the grill from before the pan gets a fresh pan (the sticking timer starts at the restore).
                if w.stage=="Grill" and w.recipeId==F and type(w.pan)~="table" then w.pan=rules.NewPan() end
                -- A carrot or skewer saved with the old pan drops it (no sticking since 2026-11-11).
                if w.stage=="Grill" and w.recipeId~=F then w.pan=nil end
                if w.stage=="Grill" and w.pan then w.pan.down=false;w.pan.salting=false;w.pan.dir=nil;w.pan.lastShake=nil end
                -- An unfinished wash stroke is not saved: the brush starts again on clean marks.
                if w.stage=="Wash" then w.dirt={0,0,0,0,0,0};w.washPointer=nil;w.washPath=nil end
                -- Legacy saves split the pot up front; restore them as a full pot ladled per serving.
                if w.stage=="Portion" and not w.portions then
                    local sc=w.scores or {};w.stage="SoupReady";w.portions=3;w.status="Completed";w.liquid=nil;w.amounts=nil
                    w.score=rules.Quality(S,{wash=sc.wash,stir=sc.stir,portion=100})
                end
                -- A pot or kettle started under the old rule (three clams, one herb for two cups) finishes
                -- with the servings it was paid for and the guests linked to it.
                if (w.recipeId==S or w.recipeId==T) and not w.yield and (w.stage=="Wash" or w.stage=="Soup" or w.stage=="Steep") then
                    w.yield=w.recipeId==S and 3 or 2
                end
            end
            -- Saves from older builds may keep a guest linked to a dish that is gone (eaten by another guest
            -- of the same recipe, or thrown away) or to work that no longer lists the guest: that guest showed
            -- as ready to serve and could not be cooked for. Unlink it so it waits again.
            for _,o in pairs(s.orders or {}) do
                if o.workId and not o.rewarded then
                    local w=s.items[o.workId];local listed=false
                    -- A pot ladled empty still feeds the guest through a bowl not yet served (batchId).
                    local live=w and w.location~="Consumed" and w.location~="Discarded"
                    if w and not live then for _,it in pairs(s.items) do if it.batchId==w.id and it.location~="Consumed" and it.location~="Discarded" then live=true;break end end end
                    if live then for _,oid in ipairs(w.orderIds or {}) do if oid==o.id then listed=true;break end end end
                    if not listed then
                        if w and w.orderIds then for k=#w.orderIds,1,-1 do if w.orderIds[k]==o.id then table.remove(w.orderIds,k) end end end
                        o.workId=nil;if o.kitchenStatus=="Ready" or o.kitchenStatus=="Cooking" then o.kitchenStatus="Waiting" end
                    end
                end
            end
            for _,participant in pairs(s.participants) do
                release(s,participant);participant.connected=true
                if not rules.Integer(participant.events) then participant.events=0 end
                if not rules.Integer(participant.servedToday) then participant.servedToday=0 end
                if participant.slots["1"] then participant.slots[1]=participant.slots["1"];participant.slots["1"]=nil end
                if participant.carry~=nil and not cfg.items[participant.carry] then participant.carry=nil end
            end
            for key,st in pairs(s.stations) do
                if st.farm and st.farm.leaves then local normalized={};for i=1,4 do normalized[i]=st.farm.leaves[i] or st.farm.leaves[tostring(i)] or false end;st.farm.leaves=normalized end
                if st.farm then normalizeFarm(st.farm,st.kind or rules.NodeKind(key)) end
                -- Loaded ingredients (2026-11-08): only known kinds, whole counts, and a load order that matches.
                if st.loaded~=nil then
                    local loaded,order={},{}
                    for item in pairs(cfg.items) do local n=st.loaded[item];if rules.Integer(n) and n>0 then loaded[item]=n end end
                    for _,item in ipairs(st.loadOrder or {}) do if (loaded[item] or 0)>0 then local used=0;for _,o in ipairs(order) do if o==item then used=used+1 end end;if used<loaded[item] then order[#order+1]=item end end end
                    for item,n in pairs(loaded) do local used=0;for _,o in ipairs(order) do if o==item then used=used+1 end end;for _=used+1,n do order[#order+1]=item end end
                    st.loaded,st.loadOrder=loaded,order
                end
            end
            -- Ingredient boxes are retired (2026-11-08): the bin already holds what they held; drop their stations
            -- and spots. Old reserved stock goes back into the bin.
            for key in pairs(s.stations) do if rules.IsBox(key) then s.stations[key]=nil end end
            if type(s.metadata.layout)=="table" then for key in pairs(s.metadata.layout) do if rules.IsBox(key) then s.metadata.layout[key]=nil end end end
            for item in pairs(cfg.items) do local r=(s.metadata.reserved or {})[item] or 0;if r>0 then s.metadata.bin[item]=s.metadata.bin[item]+r;s.metadata.reserved[item]=0 end end
            -- Wild nodes take their position from the current Scene and never exceed today's share.
            -- Saves from before the split hold one node per ingredient, keyed by its name: what was left
            -- there is spread over the new nodes in order, so the day's total never grows.
            for kind,list in pairs(cfg.nodes) do
                local shares,legacy=rules.NodeShares(kind,headcount(s)),s.stations[kind]
                local left=legacy and (rules.Integer(legacy.remaining) and legacy.remaining or 0) or nil
                s.stations[kind]=nil
                for _,key in ipairs(list) do
                    local scene,st=initial and initial[key],s.stations[key]
                    if scene then
                        if left or not st then st=d.FrameworkSupport.Copy(scene);st.remaining=math.min(shares[key],left or shares[key]);left=left and left-st.remaining
                        elseif rules.Finite(st.remaining) then st.remaining=math.min(st.remaining,shares[key]) end
                        st.x,st.y,st.z,st.kind=scene.x,scene.y,scene.z,kind;s.stations[key]=st
                        -- A saved candidate spot stays where it was; a save without one (or a spot the Scene lost) draws one.
                        local spot=st.spot and d.Spawns and d.Spawns[kind] and d.Spawns[kind][st.spot]
                        if spot then st.x,st.y,st.z=spot.x,spot.y,spot.z else st.spot=nil;relocate(s,key,kind) end
                        if not rules.Integer(st.regrown) then st.regrown=0 end
                    end
                end
            end
            -- A save from before 2026-11-10 may hold a facility built that day with its nodes never filled (the garden
            -- stood but no carrot grew): fill them once now.
            if not s.metadata.nodeFill then for _,need in pairs(cfg.nodeNeeds or {}) do if ((s.metadata.builds or {})[need] or {}).stage=="Built" then openNodes(s,need) end end;s.metadata.nodeFill=true end
            -- Cooking stations, the depot and the menu board also stand where the current Scene puts them
            -- (the level moves with the grid layout), and an optional station missing from an older save
            -- (the kettle) is added from the Scene. Tables keep their saved layout.
            for key,scene in pairs(initial or {}) do
                if not rules.NodeKind(key) and key~="Table" then
                    local st=s.stations[key]
                    if st then st.x,st.y,st.z=scene.x,scene.y,scene.z else s.stations[key]=d.FrameworkSupport.Copy(scene) end
                end
            end
            -- A box or bonfire the current Scene no longer has leaves the session; what a box held stays in the bin.
            for _,key in ipairs(cfg.movable or {}) do
                if (rules.IsBox(key) or key=="Fire") and not (initial and initial[key]) then s.stations[key]=nil end
            end
            -- Ingredient boxes: a broken record empties the box. A save from before the boxes moves the
            -- shared bin into them, one kind per box, so nothing is lost; the bin never exceeds what the
            -- boxes hold unless no box was free for a kind.
            local boxes=boxKeys(s);local boxed={Fish=0,Clam=0,Herb=0}
            for _,key in ipairs(boxes) do local b=s.stations[key]
                b.kind="Box"
                if not cfg.items[b.item] or not rules.Integer(b.count) or b.count<1 then b.item=nil;b.count=0 else boxed[b.item]=boxed[b.item]+b.count end
            end
            if #boxes>0 then
                for _,item in ipairs({"Fish","Clam","Herb"}) do
                    local extra=s.metadata.bin[item]-boxed[item]
                    if extra>0 then
                        local target
                        for _,key in ipairs(boxes) do if s.stations[key].item==item then target=s.stations[key];break end end
                        if not target then for _,key in ipairs(boxes) do if not s.stations[key].item then target=s.stations[key];break end end end
                        if target then target.item=item;target.count=(target.count or 0)+extra end
                    elseif extra<0 then s.metadata.bin[item]=boxed[item] end
                end
            end
            -- Tables go back onto the current Scene grid (a saved cell wins over saved metres). Saves from
            -- before 0.7 hold one basic table and no menu slot count.
            -- Building materials and sites (2026-11-08): whole counts only; a save from before them starts empty with
            -- every site broken. Material stations the current Scene no longer has leave the session.
            local mt=s.metadata.materials;if type(mt)~="table" then mt={};s.metadata.materials=mt end
            for item in pairs(mt) do if not cfg.materials[item] then mt[item]=nil end end
            for item in pairs(cfg.materials) do if not rules.Integer(mt[item]) then mt[item]=0 end end
            local bs=s.metadata.builds;if type(bs)~="table" then bs={};s.metadata.builds=bs end
            -- Workshop parts and the chosen blueprint (step 3): whole counts; an unknown blueprint is dropped. A part panel
            -- left open in a save is closed (its materials were never taken).
            local pts=s.metadata.parts;if type(pts)~="table" then pts={};s.metadata.parts=pts end
            for part in pairs(pts) do if not cfg.parts[part] then pts[part]=nil end end
            for part in pairs(cfg.parts) do if not rules.Integer(pts[part]) then pts[part]=0 end end
            if s.metadata.blueprint~=nil and (s.metadata.blueprint=="Workshop" or not cfg.builds[s.metadata.blueprint]) then s.metadata.blueprint=nil end
            for _,pp in pairs(s.participants) do if pp.harvest=="Saw" or pp.harvest=="Chisel" then pp.taskId=nil;pp.harvest=nil;pp.node=nil;pp.farming=nil end end
            -- Growth slice: props, neighbours, ending and mood; friendship is keyed by guest kind (older saves: penguin1..3);
            -- day stats and the pull panels of carrot / mushroom nodes get their new ingredients.
            local mt2=s.metadata
            if type(mt2.props)~="table" then mt2.props={} end
            for pid2 in pairs(mt2.props) do local known=false;for _,g in pairs(cfg.gifts) do if g.id==pid2 then known=true end end;if not known then mt2.props[pid2]=nil end end
            if type(mt2.neighbors)~="table" then mt2.neighbors={} end
            local fr={};for k,v in pairs(mt2.friendship or {}) do if type(k)=="string" and rules.Finite(v) then local kind=k:match("^(%a+)%d+$") or k;fr[kind]=(fr[kind] or 0)+v end end;mt2.friendship=fr
            if type(mt2.ending)~="table" or not rules.Integer(mt2.ending.day) then mt2.ending=nil end
            if mt2.terraces~=nil and not rules.Integer(mt2.terraces) then mt2.terraces=nil end
            if type(mt2.stats)=="table" and type(mt2.stats.used)=="table" then for k in pairs(cfg.items) do if not rules.Integer(mt2.stats.used[k]) then mt2.stats.used[k]=0 end end end
            mt2.mood=rules.Mood(mt2.props,mt2.builds)
            for _,pp in pairs(s.participants) do
                if pp.harvest=="Carrot" and (type(pp.farming)~="table" or pp.farming.step==nil) then pp.farming=rules.NewCarrot() end
                if pp.harvest=="Mushroom" and (type(pp.farming)~="table" or pp.farming.turn==nil) then pp.farming=rules.NewTwist() end
            end
            for key,b in pairs(bs) do
                if not cfg.builds[key] or type(b)~="table" or (b.stage~="Broken" and b.stage~="Building" and b.stage~="Built") then bs[key]=nil
                else
                    for item in pairs(cfg.materials) do if not rules.Integer(b[item]) then b[item]=0 end end
                    -- A site saved while it waited for the night is finished now (builds are instant since 2026-11-10).
                    if b.stage=="Building" then b.stage="Built";if not rules.Integer(b.readyDay) then b.readyDay=s.metadata.day end;finishBuild(s,key) end
                end
            end
            mt2.mood=rules.Mood(mt2.props,mt2.builds)
            for key,st in pairs(s.stations) do
                local mk,gives,once=rules.MaterialKind(key)
                if mk and not (initial and initial[key]) then s.stations[key]=nil
                elseif mk then st.kind=mk;st.gives=gives;st.once=once or nil;st.operator=nil end
            end
            normalizeTables(s)
            if not rules.Integer(s.metadata.menuSlots) or s.metadata.menuSlots<1 then s.metadata.menuSlots=cfg.menuSlots end
            -- Saves from before 2026-11-10 claimed stars without the menu reward: give the slots of the star reached.
            s.metadata.menuSlots=math.max(s.metadata.menuSlots,rules.MenuSlotsFor((s.metadata.rep or {}).star))
            return true
        end)
        if ok then now=record.now;serial=record.serial end
        return ok,why
    end
    function api.Disconnect(pid)
        -- A player who leaves gives back the ingredient in hand, so it is never stuck in an empty slot.
        return store.Commit(nil,function(s) local p=s.participants[pid];if p then release(s,p);p.connected=false;if p.carry then s.metadata.bin[p.carry]=(s.metadata.bin[p.carry] or 0)+1;p.carry=nil end end;return true end)
    end
    return api
end
