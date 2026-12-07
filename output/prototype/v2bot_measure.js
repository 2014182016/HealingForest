// Run it from the browser tools: start Single Play, inject this file, then
//   startBot({target: 5}); CH.speed = 0; await botDrive(30000, 2000)        // part 1 only
//   startBot({target: 5, ext: 8}); CH.speed = 0; await botDrive(30000, 2000) // part 1, then the expansion until 8 neighbours have moved in
// Options (opt): target = star to stop at (or to continue from with ext); ext = number of moved-in neighbours to stop at;
//   tent (default true) = build the beach tent for the second traveller slot; repack (default true; false = plain first fit) = before
//   the first hall workplace, search a table/workplace arrangement the game accepts (planHall); rescue = if none, move forest buildings out
//   of the hall and take tables down one by one until one exists (hallRescue); keepHall = keep non-hall buildings out of the hall box
//   and (from the ending on) out of the neighbours' plots; forestAt = [x, y] the forest buildings are put nearest to; cap = game-second limit.
// Results: BOT.nbd[id] = {arrive, settle, movein (day numbers), *T (game seconds)}, BOT.star<N>Day / BOT.star<N> (day, game seconds),
// BOT.noSiteLog (a workplace that could not be placed, with the whyNot counts), BOT.stalled (the state when the bot gave up), BOT.log.
// A second run on the same page: reset first (window.BOT.done = true; applyState(fresh()) ...), see the measurement report (.superpowers/sdd/2026-12-06-neighbor-settlement-prototype/task-9-report.md; local work folder, not committed).
// botDrive steps the game's own update() in chunks (the pane's requestAnimationFrame is too slow for this) and calls
// drawGuide() each step, because the guide's step counter (S.tut) advances there. Real-time pacing is not modelled.
window.botDrive = async function (maxMs, chunk) {
  const t0 = Date.now();
  // chunk >= 1000 never yields to the page in between (a hidden pane throttles timers to about one per second); call again if not done
  while (!BOT.done && Date.now() - t0 < maxMs) { for (let i = 0; i < (chunk || 40) && !BOT.done; i++) { update(.05); drawGuide() } if (!(chunk >= 1000)) await new Promise(r => setTimeout(r, 0)) }
  return { done: BOT.done, err: BOT.err, day: S.day, star: S.star, t: +(now - BOT.t0).toFixed(0), tut: S.tut, ms: Date.now() - t0 };
};
// Auto-player for the HealingForestV2 mode of camp3d_game.html (measurement only, injected from the browser tools).
// It uses the game's own actions (useSpot, sheet buttons, the open button, serveGuest, cleanTable, startNew/endPlace).
// Mini-games are not played by pointer: each step takes stepPlay seconds on the clock and gets a mark (finishStep)
// drawn from score. Every decision waits THINK seconds first. All times are game seconds (the clock `now`).
window.startBot = function (opt) {
  opt = Object.assign({ stepPlay: 5, think: .7, placeTime: 4, score: [80, 95], target: 3, speed: 8 }, opt || {});
  const B = window.BOT = { opt, t0: now, log: [], done: false, err: null, until: 0, want: null, steps: 0, stepTime: 0, walk: 0, acts: 0 };
  const T = () => +(now - B.t0).toFixed(1), note = m => B.log.push(T() + 's d' + S.day + ' ' + m);
  const act = (d, f) => { B.until = now + (d == null ? opt.think : d); B.next = f || null; B.acts++ };
  const q = sel => sheet.querySelector(sel);
  const waiting = () => guests.filter(g => (g.state === 'sit' || g.state === 'walk') && !g.coming);
  const toolOk = k => { const t = TOOL_OF[k]; return !t || S.tools[t] > 0 };
  const spotOf = k => spots().find(s => s.node === k && stock(s) > 0);
  const canGather = k => usesLeft(k) > 0 && toolOk(k) && !!spotOf(k);
  const guide = () => S.tut < TUT.length;
  const FA = opt.forestAt || [.3, .5]; // where the bot puts forest buildings: nearest to this point (the game's own default is the middle of the screen)
  let lastStar = S.star, lastOpen = S.open, lastDay = S.day;
  CH.speed = opt.speed;

  // ---- quick mode: tools are bought at their spot, the garden is a blueprint at the workshop, tables are bought there ----
  const baseSpot = k => BASE_SPOTS.find(s => s.node === k), workshop = () => spots().find(s => s.id === 'workshop');
  // a tool that is gone: tapping its spot opens the tool sheet, where it is bought (onSheet)
  const buyAt = k => act(null, () => { B.wantTool = TOOL_OF[k]; useSpot(baseSpot(k)) });
  function guideDayQ() {
    const a = TUT_ALLOW[S.tut];
    for (const k of ['clam', 'fish', 'wood', 'stone']) if (a.includes('gather:' + k) && !S.gdone[k]) {
      if (!toolOk(k)) return buyAt(k);
      if (spotOf(k)) return act(null, () => useSpot(spotOf(k)));
    }
    if (a.includes('workshop')) return act(null, () => { B.click = S.builds.workshop ? '[data-new="table"]' : '[data-fix]'; useSpot(workshop()) });
    if (a.includes('open')) return act(null, () => { btnOpen.click(); note('open (guide)') });
  }
  function dayPlanQ() {
    const garden = has('garden'), wantWood = !garden && S.inv.wood < QB.garden.wood, wantStone = !garden && S.inv.stone < QB.garden.stone;
    for (const [k, w] of [['fish', S.inv.fish < 4], ['wood', wantWood], ['stone', wantStone]])
      if (w && !toolOk(k) && S.coins >= TOOLS[TOOL_OF[k]].cost && usesLeft(k) > 0 && stock(baseSpot(k)) > 0) return buyAt(k);
    if (S.builds.workshop) {
      if (!garden && !wantWood && !wantStone && S.coins >= QB.garden.cost) return act(null, () => { B.click = '[data-qb="garden"]'; note('build garden'); useSpot(workshop()) });
      if (S.tables.length < tableCap() && !(S.ext && (B.hallChecked || B.hallPending)) && S.coins >= TABLE_COST[S.tables.length] + (garden ? 0 : QB.garden.cost)) return act(null, () => { B.click = '[data-new="table"]'; note('buy table'); useSpot(workshop()) });
    }
    const order = ['fish', 'herb', 'clam', 'carrot'].filter(k => S.inv[k] < 6).concat(wantWood ? ['wood'] : [], wantStone ? ['stone'] : []);
    for (const k of order) if (canGather(k)) return act(null, () => { const s = spotOf(k); if (s) useSpot(s) });
    return act(null, () => { btnOpen.click(); note('open · inv ' + JSON.stringify(S.inv) + ' · ' + S.coins + ' G') });
  }
  function dayPlan() {
    if (Q()) return dayPlanQ();
    // tools first: a broken tool for something still wanted today
    // the next forest building: the garden (star-3 carrots), then the mushroom log (star-4 skewers and star-5 rice pot) once star 3 is claimed
    const tgt = !count('garden') ? 'garden' : S.star >= 3 && !count('mushlog') && unlocked('mushlog') ? 'mushlog' : null, g = tgt && BLD[tgt];
    const ex = S.ext && opt.ext ? extPlan() : { fn: null, wood: 0, stone: 0 }; // the expansion: neighbours (settle, house, workplace)
    const wantWood = (!!g && S.inv.wood < g.wood) || S.inv.wood < ex.wood, wantStone = (!!g && S.inv.stone < g.stone) || S.inv.stone < ex.stone;
    for (const [k, w] of [['fish', S.inv.fish < 4], ['wood', wantWood], ['stone', wantStone]]) {
      const t = TOOL_OF[k];
      if (w && S.tools[t] <= 0 && S.coins >= TOOLS[t].cost && usesLeft(k) > 0) return act(2, () => { if (buyTool(t)) note('buy ' + t) });
    }
    if (ex.fn) return act(ex.delay, ex.fn);
    // a second table as soon as it can be paid for; after that the garden comes first (carrots are the star-3 dish)
    const wantGarden = !!g && unlocked(tgt) && S.tables.length >= 2;
    if (S.tables.length < tableCap() && !(S.ext && (B.hallChecked || B.hallPending)) && S.coins >= TABLE_COST[S.tables.length] + (wantGarden ? 80 : 0))
      return act(2.5, () => { startNew('table'); note(place ? 'place table' : 'no room for a table') });
    if (wantGarden && S.inv.wood >= g.wood && S.inv.stone >= g.stone) {
      if (opt.keepHall && B.noKeepFor !== tgt && !freeCell(tgt, FA[0], FA[1])) { B.noKeepFor = tgt; note('no cell outside the hall box for ' + tgt + ': keepHall relaxed for it') }
      if (freeCell(tgt, FA[0], FA[1])) { if (S.coins >= costOf(tgt)) return act(4.5, () => { // the game looks for a free spot near the middle of the screen: pan there first (2 s more)
          const c = freeCell(tgt, FA[0], FA[1]); if (c) lookAt(c.x, c.y); startNew(tgt); if (place && c && opt.keepHall) { place.x = c.x; place.y = c.y } if (!place) B.noPlace = (B.noPlace || 0) + 1; if (place || B.noPlace < 3) note(place ? 'place ' + tgt : tgt + ': no place') }) }
      else { // the forest is all trees: buy the clearing saw at the workshop and clear the cheapest plot
        const plot = B.plot || (B.plot = findPlot(tgt));
        if (!plot) { if (!B.noPlot) { B.noPlot = true; note('no plot can be cleared') } }
        else if ((S.saw || 0) < plot.hp) { if (S.coins >= CLR.cost + costOf(tgt)) return act(null, () => { B.needSaw = true; useSpot(spots().find(s => s.id === 'workshop')) }) }
        else return act(null, () => { startClear(); if (place && place.mode === 'clear') { B.clearList = plot.trees.slice(); note('clearing ' + plot.trees.length + ' trees (' + plot.hp + ' saw uses)') } });
      }
    }
    // star 4 and 5: rice for the pot comes from the peddler (every second day, daily with a dock); a stack of 4 per visit
    if (S.star >= 4 && S.inv.rice < 2 && peddler() && B.riceDay !== S.day) return act(null, () => { B.riceDay = S.day; walkTo(PED.x - .075, PED.y + .07, peddlerSheet) });
    // gathering: what the menu needs, then wood and stone for the garden
    const order = ['fish', 'herb', 'clam', 'carrot', 'mush'].filter(k => S.inv[k] < 6).concat(wantWood ? ['wood'] : [], wantStone ? ['stone'] : []);
    for (const k of order) if (canGather(k)) return act(null, () => { const s = spotOf(k); if (s) useSpot(s) });
    // nothing more to do by day: open
    return act(null, () => { btnOpen.click(); note('open · inv ' + JSON.stringify(S.inv) + ' · ' + S.coins + ' G') });
  }
  // The forest plot for the garden that takes the fewest saw uses: only trees in the way, as near the camp as possible.
  const hpOf = () => 1; // every tree, big or small, falls in one pass of the saw (the game's clearAt)
  // every cell of the placement grid (the game snaps a thing to 32 px), nearest to (cx, cy) first
  function cells(cx, cy) { const a = []; for (let i = Math.ceil(-.9 * W / 32); i * 32 / W < .87; i++) for (let j = Math.ceil(.2 * H / 32); j * 32 / H < 1.6; j++) a.push({ x: i * 32 / W, y: j * 32 / H }); return a.sort((p, q) => Math.hypot(p.x - cx, p.y - cy) - Math.hypot(q.x - cx, q.y - cy)) }
  // opt.keepHall: a careful player keeps every non-hall building out of the hall box (the hall is small); the default is first fit nearest to a point
  // no workplace or other building goes into a neighbour's plot (the game does not forbid it, but it can leave the house no spot)
  const inPlot = (type, c) => type !== "house" && PLOTS.some(p => c.x > p.x0 - footOf(type)[0] * .6 && c.x < p.x1 + footOf(type)[0] * .6 && c.y > p.y0 - footOf(type)[1] * .7 && c.y < p.y1 + footOf(type)[1] * .7);
  const keepOk = (type, c) => type === "table" || ((!S.ext || B.allowPlot || !inPlot(type, c)) && (!opt.keepHall || type === B.noKeepFor || (BLD[type] && BLD[type].zone === "hall") || !(Math.abs(c.x - .45) < .2 + footOf(type)[0] && Math.abs(c.y - .65) < .2 + footOf(type)[1])));
  const freeCell = (type, cx, cy) => cells(cx, cy).find(c => keepOk(type, c) && !whyNot(type, c.x, c.y));
  // The cell (from list) that the game accepts once the trees in the way are gone, fewest trees first, then nearest to (cx, cy).
  // Only trees may stand in the way (anything else rules the cell out), and ok(tree) says which trees may be cut (never a closed plot's).
  function treeSpot(type, list, cx, cy, ok) {
    const f = footOf(type), all = OBJS(); let best = null;
    for (const { x, y } of list) { if (!keepOk(type, { x, y })) continue;
      const blk = all.filter(o => { const r = (SPR[o.k] ? SPR[o.k].r : .03) * (o.s || 1); return r && Math.abs(o.x - x) < r + f[0] * LAND_FOOT[0] && Math.abs(o.y - .02 - y) < f[1] * LAND_FOOT[1] + LAND_FOOT[2] });
      if (blk.some(o => !o.w || !ok(o)) || (best && blk.length > best.hp)) continue;
      let why; S.objs = all.filter(o => !blk.includes(o)); WILD = null; try { why = whyNot(type, x, y) } finally { S.objs = all; WILD = null }
      if (why) continue;
      const cost = blk.length + Math.hypot(x - cx, y - cy) * 2;
      if (!best || cost < best.cost) best = { x, y, trees: blk, hp: blk.length, cost };
    }
    return best;
  }
  function findPlot(type) { if (locked()) return null; const p = treeSpot(type, cells(FA[0], FA[1]).filter(c => zoneAt(c.x, c.y) === 'forest'), FA[0], FA[1], o => !treeLocked(o)); return p && p.hp > 0 && p.hp <= clrMax() ? p : null }
  // one pass of the saw over a tree: the same bookkeeping as the game's clearAt (which needs a screen point, so it is not called)
  function sawHit() {
    if (opt.hand) return sawTap();
    const o = B.clearList[0];
    if (!o || (S.saw || 0) <= 0 || treeLocked(o)) { B.clearList = null; return endPlace(false) }
    S.saw--; o.hit = now; const a = OBJS(), i = a.indexOf(o); if (i >= 0) a.splice(i, 1); WILD = null; S.did.clear = 1; place.n++; B.clearList.shift();
    if (o.plot != null && S.nb) { const c = S.nb.cut || (S.nb.cut = {}); c[o.plot] = (c[o.plot] || 0) + 1 }
    if (!B.clearList.length) { B.clearList = null; B.plot = null; note('cleared · saw left ' + S.saw); endPlace(false) }
  }
  // opt.hand (watch bot): the same pass of the saw made the way a player makes it, by a touch on the tree's place on the screen
  // (the game's own clearAt, with every rule it checks: locked plots, only trees that touch open ground, saw uses). The camera
  // is turned to the tree first. A tree the game refuses three times is left (the next one in the list is tried).
  function sawTap() {
    const L = B.clearList, O = OBJS();
    while (L.length && O.indexOf(L[0]) < 0) L.shift(); // already down (a touch can fell a neighbouring tree)
    if (!L.length || (S.saw || 0) <= 0) { B.clearList = null; B.plot = null; note('cleared · saw left ' + S.saw); return endPlace(false) }
    // a tree that touches open ground first (the game refuses the others)
    L.sort((a, b) => (clearable(b) ? 1 : 0) - (clearable(a) ? 1 : 0));
    const o = L[0];
    if (B.aimAt !== o) { B.aimAt = o; B.aimN = 0; lookAt(o.x, o.y); B.until = now + .8; return }
    const a = R3.proj(o.x, o.y, .35); B.tap = { x: a[0], y: a[1], t: now };
    const w = pickWild(a[0], a[1]); B.aimN++;
    if (w && O.indexOf(w) >= 0) clearAt(a[0], a[1]); // (the 3D tree list catches up with a felled tree on the next drawn frame: no touch before that)
    if (O.indexOf(o) < 0) { L.shift(); B.aimAt = null }
    else if (B.aimN >= 3) { L.shift(); B.aimAt = null; note('a tree would not fall (left)') }
  }
  // ---- the expansion: neighbours (opt.ext). A staying traveller first needs its workplace and a full dish card, then it settles
  // (nbSettle, as the confirm window does), its plot's trees are cut with the saw until a house spot is free, and the house is built.
  const canPay = t => S.inv.wood >= BLD[t].wood && S.inv.stone >= BLD[t].stone && S.coins >= costOf(t);
  const ZC = { hall: [.45, .65], forest: FA, beach: [.78, .8] };
  const hallInfo = () => { const m = {}; for (const c of cells(.45, .65)) { if (zoneAt(c.x, c.y) !== 'hall') continue; const w = whyNot('oven', c.x, c.y) || 'ok'; m[w] = (m[w] || 0) + 1 } return m };
  // where a building of this type can go: a free cell, else the cell with the fewest cuttable trees in the way
  function siteFor(type) {
    const hs = B.hallSites && B.hallSites[type]; if (hs && !whyNot(type, hs.x, hs.y)) return { x: hs.x, y: hs.y, trees: [], hp: 0 };
    const z = ZC[BLD[type].zone] || [.3, .5], c = freeCell(type, z[0], z[1]);
    if (c) return { x: c.x, y: c.y, trees: [], hp: 0 };
    const r = treeSpot(type, cells(z[0], z[1]).filter(q => zoneAt(q.x, q.y) === BLD[type].zone), z[0], z[1], o => !treeLocked(o));
    if (r || opt.repack !== false || !S.ext || !nbOf(type)) return r;
    // task 10 (design 16.1), first-fit bot only: the original zone has no accepted spot, so try the opened plots (nearest to the same point, free cell first, then fewest trees)
    B.allowPlot = true;
    try { const open = cells(z[0], z[1]).filter(q => plotOpen(plotAt(q.x, q.y))), c = open.find(q => keepOk(type, q) && !whyNot(type, q.x, q.y));
      const s = c ? { x: c.x, y: c.y, trees: [], hp: 0 } : treeSpot(type, open, z[0], z[1], o => !treeLocked(o)); if (s) s.plot = plotAt(s.x, s.y); return s }
    finally { B.allowPlot = false }
  }
  // The hall is full (or will be): look for an arrangement of the tables and of the hall buildings still to come (oven, stage, sign)
  // that the game's own whyNot accepts on the game's own placement grid (a thing snaps to 32 px on the fixed 1280x720 stage, so the steps are
  // 0.025 across and 0.0444 down at any screen size). Free trees in the hall are cut first (they cost saw uses).
  // The search is meant to be exhaustive (depth first over the cells that are free of everything that cannot move; identical things are placed in
  // increasing cell order), so "none" is a proof for this grid unless the node budget ran out (info.exhausted false).
  // A player would do this by eye and by moving tables one by one (moving a table is free). Returns { moved, fn, nodes, info } or null.
  function planHall() {
    const need = ['oven', 'stage', 'sign'].filter(t => !has(t)), nT = S.tables.length, saveT = S.tables, saveO = S.objs, all = OBJS();
    const hallTrees = all.filter(o => o.w && o.plot == null && o.x > .1 && o.x < .8 && o.y > .3 && o.y < 1);
    const hall = cells(.45, .65).filter(c => zoneAt(c.x, c.y) === 'hall').sort((p, q) => p.x - q.x || p.y - q.y), mask = {};
    S.tables = []; S.objs = all.filter(o => !hallTrees.includes(o)); WILD = null;
    try { for (const t of need.concat('table')) mask[t] = hall.filter(c => !whyNot(t, c.x, c.y)) } finally { S.tables = saveT; S.objs = saveO; WILD = null }
    const info = { cells: Object.fromEntries(Object.entries(mask).map(([k, v]) => [k, v.length])), hallCells: hall.length, tables: nT, need, hallTrees: hallTrees.length, grid: [+(32 / W).toFixed(4), +(32 / H).toFixed(4)], canvas: [W, H] };
    info.placedNear = S.placed.filter(p => !isGround(p.type) && Math.abs(p.x - .45) < .23 + footOf(p.type)[0] && Math.abs(p.y - .65) < .23 + footOf(p.type)[1]).map(p => p.type + '@' + p.x.toFixed(2) + ',' + p.y.toFixed(2)); info.props = all.filter(o => !o.w && o.x > .2 && o.x < .7 && o.y > .4 && o.y < .9).map(o => o.k + '@' + o.x.toFixed(2) + ',' + o.y.toFixed(2));
    const fo = {}; for (const t of need.concat('table')) fo[t] = footOf(t);
    const hit = (a, b) => { const pad = a.type === 'table' || b.type === 'table' ? .01 : 0; return Math.abs(a.x - b.x) < fo[a.type][0] + fo[b.type][0] + pad && Math.abs(a.y - b.y) < fo[a.type][1] + fo[b.type][1] + pad };
    const items = need.map(t => ({ type: t, grp: 'b' })).concat(Array.from({ length: nT }, () => ({ type: 'table', grp: 't' })));
    const sol = [], LIM = opt.nodeLimit || 4e6; let nodes = 0, exhausted = true, found = false;
    const go = k => {
      if (k === items.length) return true;
      const it = items[k], m = mask[it.type], same = k > 0 && items[k - 1].grp === it.grp, start = same ? sol[k - 1].c + 1 : 0, left = items.filter((o, j) => j >= k && o.grp === it.grp).length;
      for (let c = start; c < m.length; c++) {
        if (m.length - c < left) break;
        if (++nodes > LIM) { exhausted = false; return false }
        const cand = { type: it.type, x: m[c].x, y: m[c].y, c };
        if (sol.some(p => hit(p, cand))) continue;
        sol.push(cand); if (go(k + 1)) return true; sol.pop();
        if (!exhausted) return false;
      }
      return false;
    };
    // identical buildings are interchangeable: the mask of the first one stands for all (they have the same footprint and zone)
    for (const it of items) if (it.grp === 'b') mask[it.type] = mask[need[0]];
    found = go(0);
    info.nodes = nodes; info.exhausted = exhausted; B.hallInfo = info;
    if (!found) return null;
    // verify with the game's own rules, tables standing first (as in play), then each building
    const keepP = S.placed.length, put = sol.slice(); let good = true; S.tables = []; S.objs = all.filter(o => !hallTrees.includes(o)); WILD = null;
    try { for (const p of put.filter(p => p.type === 'table')) { if (whyNot('table', p.x, p.y)) { good = false; break } S.tables.push({ x: p.x, y: p.y }) }
      if (good) for (const p of put.filter(p => p.type !== 'table')) { if (whyNot(p.type, p.x, p.y)) { good = false; break } S.placed.push({ id: -1, type: p.type, x: p.x, y: p.y }) } }
    finally { S.placed.length = keepP; S.tables = saveT; S.objs = saveO; WILD = null }
    if (!good) { info.verifyFailed = true; return null }
    const tabs = put.filter(p => p.type === 'table'), sites = {}; for (const p of put) if (p.type !== 'table') sites[p.type] = { x: p.x, y: p.y };
    const moved = tabs.length - tabs.filter(p => saveT.some(t => Math.abs(t.x - p.x) + Math.abs(t.y - p.y) < 1e-6)).length;
    return { moved, nodes, info, fn: () => {
      const O = OBJS(); for (const o of hallTrees) { const i = O.indexOf(o); if (i >= 0) O.splice(i, 1) } WILD = null; S.saw = Math.max(0, (S.saw || 0) - hallTrees.length);
      tabs.forEach((p, i) => { S.tables[i].x = p.x; S.tables[i].y = p.y }); B.hallSites = sites; B.repacks = (B.repacks || 0) + 1;
      note('hall plan applied: ' + moved + ' of ' + nT + ' tables moved, ' + hallTrees.length + ' hall trees cleared, sites ' + JSON.stringify(sites) + ' (' + nodes + ' nodes)') } };
  }
  // opt.rescue: the tables alone cannot make room. Level 2: forest buildings that reach into the hall box are moved out of it (moving is free);
  // level 3: one table at a time is taken down (a table gives nothing back) until a packing exists. Returns { fn, moved, level, moves, lost } or null.
  const keepOk0 = (type, c) => !(Math.abs(c.x - .45) < .2 + footOf(type)[0] && Math.abs(c.y - .65) < .2 + footOf(type)[1]);
  function hallRescue() {
    const r1 = planHall(); if (r1) return Object.assign(r1, { level: 'tables moved only', moves: 0, lost: 0 }); B.hallInfo0 = JSON.parse(JSON.stringify(B.hallInfo));
    const arr = S.tables, n = arr.length;
    const intr = S.placed.filter(p => BLD[p.type] && BLD[p.type].zone !== 'hall' && p.type !== 'house' && Math.abs(p.x - .45) < .23 + footOf(p.type)[0] && Math.abs(p.y - .65) < .23 + footOf(p.type)[1]);
    const orig = intr.map(p => ({ x: p.x, y: p.y })), news = [];
    for (const p of intr) { const c = cells(.1, .5).find(c => keepOk0(p.type, c) && keepOk(p.type, c) && !whyNot(p.type, c.x, c.y, p)); news.push(c ? { x: c.x, y: c.y } : null); if (c) { p.x = c.x; p.y = c.y } }
    const undo = () => intr.forEach((p, i) => { p.x = orig[i].x; p.y = orig[i].y });
    try {
      for (let lost = 0; n - lost >= 2; lost++) {
        S.tables = arr.slice(0, n - lost);
        const r = planHall(); S.tables = arr;
        if (r) { undo(); return { moved: r.moved, nodes: r.nodes, moves: intr.length, lost, level: (intr.length ? 'moved ' + intr.length + ' forest building(s) out of the hall' : 'tables only') + (lost ? ', took down ' + lost + ' table(s)' : ''),
            fn: () => { intr.forEach((p, i) => { if (news[i]) { p.x = news[i].x; p.y = news[i].y } }); S.tables.length = n - lost; r.fn() } } }
      }
    } finally { S.tables = arr; undo() }
    return null;
  }
  function houseSite(pid) { // the plot's spot with the fewest trees in the way (only the plot's own trees and the free forest's)
    const p = treeSpot('house', nbSpots(pid), plotC(pid).x, plotC(pid).y, o => o.plot == null || o.plot === pid);
    return p;
  }
  // one step of what the neighbours need today: { fn, delay, wood, stone } (fn null when nothing can be done now)
  function extPlan() {
    const out = { fn: null, delay: null, wood: 0, stone: 0 }, n = S.nb; if (!n) return out;
    const want = (t) => { out.wood = Math.max(out.wood, BLD[t].wood); out.stone = Math.max(out.stone, BLD[t].stone) };
    const sawFor = k => { // the saw has to hold k uses: buy the smallest kind that does
      if ((S.saw || 0) >= k) return false;
      const kind = k <= 15 ? 'small' : k <= CLR.uses ? 'mid' : 'big', cost = CLR.kinds.find(q => q.id === kind).cost;
      if (S.coins < cost) return null;
      return () => { B.needSaw = kind; useSpot(spots().find(s => s.id === 'workshop')) };
    };
    const cutFn = site => () => { lookAt(site.x, site.y); startClear(); if (place && place.mode === 'clear') { B.clearList = site.trees.slice(); B.clearStarted = 0; note('clearing ' + site.trees.length + ' trees (saw ' + S.saw + ')') } };
    const placeFn = (type, site) => () => { lookAt(site.x, site.y); startNew(type); if (!place) return note(type + ': no ghost'); place.x = site.x; place.y = site.y; note('place ' + type + ' at ' + site.x.toFixed(2) + ',' + site.y.toFixed(2)) };
    // try to build `type` at `site`: cut first, then pay and place; returns true when it set out.fn
    const tryBuild = (type, site, tag) => {
      // before the first hall building: do oven, stage and sign (the three hall workplaces) all fit by first fit? if not, a careful player re-packs the tables first
      if (BLD[type].zone === 'hall' && !B.hallChecked && opt.repack !== false) {
        if (!B.hallPending) { // computed once; the plan is applied later (a tool purchase can come first, so the day-plan may not get to run it at once)
          const need = ['oven', 'stage', 'sign'].filter(t => !has(t)), temp = []; let ok = true;
          for (const t of need) { const c = freeCell(t, ZC.hall[0], ZC.hall[1]); if (!c) { ok = false; break } const p = { id: -1, type: t, x: c.x, y: c.y }; S.placed.push(p); temp.push(p) }
          for (const p of temp) S.placed.splice(S.placed.indexOf(p), 1);
          B.hallFirstFit = ok; note('hall plan: first fit of ' + need.join('+') + (ok ? ' fits' : ' does NOT fit with ' + S.tables.length + ' tables'));
          if (ok) B.hallChecked = S.day;
          else { const r = opt.rescue ? hallRescue() : planHall(); if (r) { if (r.level) note('hall rescue: ' + r.level); B.hallRescue = r.level || 'tables moved only'; B.hallPending = r } else { B.hallChecked = S.day; B.repackFail = S.day; note('hall plan: NO packing found · ' + JSON.stringify(B.hallInfo)) } }
        }
        if (B.hallPending) { const r = B.hallPending; out.fn = () => { B.hallChecked = S.day; B.hallPending = null; r.fn() }; out.delay = 6 * r.moved; return true }
      }
      if (!site && BLD[type].zone === 'hall' && !B.repackFail && opt.repack !== false) { // the hall is full: a player moves the tables into a corner (free, one table at a time)
        const r = planHall(); if (r) { out.fn = r.fn; out.delay = 6 * r.moved; return true }
        B.repackFail = S.day }
      if (!site) { const k = type; if (!B.noSite) B.noSite = {}; if (!B.noSite[k]) { B.noSite[k] = 1; const rec = { type, firstDay: S.day, tables: S.tables.length, hall: BLD[type].zone === 'hall' ? hallInfo() : undefined, repackFail: B.repackFail || null, placed: S.placed.map(p => p.type) }; (B.noSiteLog = B.noSiteLog || []).push(rec); note('NO SITE for ' + type + ' · ' + JSON.stringify(rec)) } return false }
      if (site.trees.length) { const s = sawFor(site.trees.length); if (s === false) { out.fn = cutFn(site); out.delay = null; return true } if (s) { out.fn = s; return true } return false }
      if (canPay(type)) { out.fn = placeFn(type, site); out.delay = 4.5; return true }
      return false;
    };
    // 1. settle: every staying traveller whose dish card is full and whose workplace stands takes the first free plot of its land
    for (const s of n.stay) { const pl = PLOTS.find(p => p.land === NB[s.id].land && !n.home[p.id]); if (pl && !nbCanSettle(s.id, pl.id)) { out.fn = () => { if (nbSettle(s.id, pl.id)) note('settle call ' + s.id + ' plot ' + pl.id) }; return out } }
    // 2. a house on every bound plot (cut the plot's trees first)
    for (const id of NB_ORDER) {
      const e = Object.entries(n.home).find(([k, h]) => h.id === id); if (!e || e[1].built) continue;
      want('house'); const site = houseSite(+e[0]);
      if (tryBuild('house', site)) return out;
    }
    // 3. the beach tent (a second tent slot) once, as soon as the camp can pay for it
    if (opt.tent !== false && !has('tent')) { want('tent'); if (canPay('tent') && tryBuild('tent', siteFor('tent'))) return out }
    // 4. the workplace of every staying traveller, and the otter's own after its house
    const works = n.stay.map(s => NB[s.id].work); if (nbHome('otter') || Object.values(n.home).some(h => h.id === 'otter' && h.built)) works.push('dryrack');
    for (const t of works) { if (has(t)) continue; want(t); if (canPay(t) && tryBuild(t, siteFor(t))) return out }
    return out;
  }
  function guideDay() {
    if (Q()) return guideDayQ();
    const a = TUT_ALLOW[S.tut].join(',');
    if (a.includes('gather')) {
      for (const k of ['clam', 'wood', 'stone']) if (a.includes('gather:' + k) && !S.gdone[k] && spotOf(k)) return act(null, () => useSpot(spotOf(k)));
    }
    if (a.includes('workshop')) return act(null, () => useSpot(spots().find(s => s.id === 'workshop')));
    if (a.includes('table')) return act(2.5, () => { startNew('table'); note(place ? 'place table (guide)' : 'no room for a table (guide)') });
    if (a.includes('open')) return act(null, () => { btnOpen.click(); note('open (guide)') });
    if (a.includes('book') && !bookBtn.hidden) return act(1.5, () => { note('open the neighbour book (guide)'); bookBtn.click() });
  }
  function night() {
    const dirty = Object.keys(S.dirty).filter(i => !S.dirty[i].busy), w = waiting();
    // a plate that matches a seated guest goes out first
    // (expansion) the staying travellers' dishes go first: the traveller's own order (2 slots), then any order of that dish
    const stayDish = new Set(S.nb && S.nb.stay ? S.nb.stay.map(s => NB[s.id].dish) : []), prio = x => (x.nb && S.nb.stay.some(s => s.id === x.nb) ? 2 : 0) + (stayDish.has(x.dish) ? 1 : 0);
    const g = guests.filter(x => x.state === 'sit' && !x.coming && S.plates.some(p => p.dish === x.dish)).sort((a, b) => prio(b) - prio(a))[0];
    if (g) return act(null, () => serveGuest(g));
    // cook for a waiting order that has no plate yet
    const cnt = {}; for (const p of S.plates) cnt[p.dish] = (cnt[p.dish] || 0) + 1;
    let need = null; for (const x of w.slice().sort((a, b) => prio(b) - prio(a))) { if (cnt[x.dish] > 0) cnt[x.dish]--; else if (can(x.dish)) { need = x.dish; break } }
    if (need && canCook()) return act(null, () => { B.want = need; useSpot(spots().find(s => s.id === 'cook')) });
    if (dirty.length) return act(null, () => cleanTable(+dirty[0]));
    // nothing can be ordered any more and nobody is waiting or eating: the player closes the night by hand
    if (!S.closing && !w.length && !guests.some(x => x.state === 'eat') && !Object.keys(S.dirty).length && (guide() ? guidePass('close') : !menu().length))
      return act(1.5, () => { btnOpen.click(); note('close by hand · shift ' + S.shift + ' G') });
  }
  function onSheet() {
    let b;
    if (q('[data-ped]')) { b = q('[data-ped="rice"]:not([disabled])'); if (b && S.inv.rice < 4) return act(1, () => { b.click(); note('buy rice · ' + S.coins + ' G') }); return act(null, () => closeSheet()) }
    if ((b = q('[data-end]'))) return act(2, () => { note('ending sheet · marshmallow'); b.click() });
    if ((b = q('[data-nbend]'))) return act(2, () => { note('eight-neighbour ending window'); b.click() });
    if ((b = q('[data-story]'))) return act(4, () => { note('story window (the goal: eight neighbours)'); b.click() });
    if ((b = q('[data-nbfirst]'))) return act(3, () => { note('first-neighbour window'); b.click() });
    if ((b = q('[data-next]'))) return act(2.5, () => { note('settle · sales ' + S.shift + ' G · guests ' + S.guestsToday + ' · rep ' + S.rep + ' · ' + S.coins + ' G'); b.click() });
    if ((b = q('[data-star]:not([disabled])'))) return act(1.5, () => b.click());
    if (q('[data-cook]')) { b = q('[data-cook="' + B.want + '"]:not([disabled])'); return act(null, () => b ? b.click() : closeSheet()) }
    if (B.click) { const sel = B.click; B.click = null; if ((b = q(sel + ':not([disabled])'))) return act(1, () => b.click()) }
    if (B.wantTool) { const t = B.wantTool; B.wantTool = null; if ((b = q('[data-tool="' + t + '"]:not([disabled])'))) return act(1, () => { b.click(); note('buy ' + t) }) }
    if ((b = q('[data-fix]:not([disabled])'))) return act(null, () => b.click());
    if (B.needSaw && (b = q('[data-saw="' + (typeof B.needSaw === 'string' ? B.needSaw : 'mid') + '"]:not([disabled])'))) return act(1.2, () => { const k = B.needSaw; B.needSaw = false; b.click(); note('buy clearing saw (' + k + ') · ' + S.coins + ' G left · saw ' + S.saw) });
    if (B.needSaw) B.needSaw = false;
    if ((b = q('[data-retry]'))) return act(null, () => { note('build failed, retry'); b.click() });
    return act(null, () => closeSheet());
  }
  // per neighbour: the day it arrived (came to stay), settled (chose a plot) and moved in (house built); game seconds since the bot's start
  B.nbd = {}; B.planHall = () => planHall(); // exposed so that the hall can be probed on its own (see the header)
  function trackNb() {
    const rec = id => B.nbd[id] || (B.nbd[id] = {});
    for (const s of S.nb.stay) { const r = rec(s.id); if (r.arrive == null) { r.arrive = S.day; r.arriveT = T(); note('arrive ' + s.id + ' day ' + S.day) } }
    for (const [pid, h] of Object.entries(S.nb.home)) {
      const r = rec(h.id); if (r.arrive == null) { r.arrive = S.day; r.arriveT = T() }
      if (r.settle == null) { r.settle = S.day; r.settleT = T(); r.plot = +pid; note('settle ' + h.id + ' day ' + S.day + ' plot ' + pid) }
      if (h.built && r.movein == null) { r.movein = S.day; r.moveinT = T(); note('move-in ' + h.id + ' day ' + S.day) }
    }
    // opt.toEnding (watch bot): play on to that night's settle, where the eight-neighbour ending window opens, and close it
    if (nbCount() >= opt.ext && !B.done && (!opt.toEnding || (S.nb.done && sheet.hidden && !panel))) { B.done = true; B.extDone = T(); B.days = S.day; CH.speed = 1; note('all ' + opt.ext + ' neighbours moved in · day ' + S.day) }
  }
  // the same day count repeating without progress: a night passes (or not) and nothing about the stars, the neighbours or the camp changes
  function stallCheck() {
    const sig = JSON.stringify([S.star, S.placed.length, S.tables.length, S.nb ? [S.nb.stay, S.nb.home] : 0]);
    if (sig === B.lastSig) B.stall = (B.stall || 0) + 1; else B.stall = 0;
    B.lastSig = sig;
    if (B.stall > 5 && !B.err) { B.stalled = { day: S.day, t: T(), coins: S.coins, inv: JSON.parse(JSON.stringify(S.inv)), saw: S.saw, nb: S.nb ? JSON.parse(JSON.stringify(S.nb)) : null, placed: S.placed.map(p => p.type), tables: S.tables.length, noSite: B.noSiteLog }; note('STALL ' + JSON.stringify(B.stalled)); B.done = true; B.err = 'stalled'; CH.speed = 1 }
  }
  B.tick = function () {
    if (B.done) return;
    if (S.star !== lastStar) { lastStar = S.star; note('★' + S.star + ' claimed'); B['star' + S.star] = T(); B['star' + S.star + 'Day'] = S.day; if (S.star >= opt.target) { if (!opt.ext) { B.done = true; B.total = T(); B.days = S.day; CH.speed = 1; return } B.total = T(); B.days = S.day } }
    if (S.day !== lastDay) { lastDay = S.day; B.dayAt = now; note('day starts'); stallCheck() }
    else if (now - (B.dayAt || B.t0) > 1500 && !B.err) { B.stalled = { reason: 'one day lasted over 1500 game seconds', day: S.day, coins: S.coins, inv: S.inv, open: S.open, sheet: !sheet.hidden, place: place && place.type, panel: !!panel, lastLog: B.log.slice(-3) }; note('STALL ' + JSON.stringify(B.stalled)); B.done = true; B.err = 'stalled'; CH.speed = 1 }
    if (opt.ext && S.nb) trackNb();
    // guide diagnostics: who the first guest of the guide night is, and the state when the guide ends
    if (!B.guideFirst && S.open && guests.length && S.tut < TUT.length) { const g0 = guests[0]; B.guideFirst = { nb: g0.nb === undefined ? '(field missing)' : g0.nb, type: g0.type, dish: g0.dish }; note('guide night first guest ' + JSON.stringify(B.guideFirst)) }
    if (!B.guideEnd && S.tut >= TUT.length) { B.guideEnd = { tut: S.tut, len: TUT.length, firstGuest: B.guideFirst || null, stay: S.nb ? JSON.parse(JSON.stringify(S.nb.stay)) : '(no S.nb)' }; note('guide ends ' + JSON.stringify(B.guideEnd)) }
    if (now - B.t0 > (opt.cap || (opt.ext ? 30000 : 5400))) { B.done = true; B.err = 'gave up after 90 game minutes'; CH.speed = 1; return }
    if (panel) { // a mini-game step: left to run for stepPlay seconds, then ended with a mark
      if (opt.hand && window.HAND) return HAND.tick(); // watch bot: played with touches through the game's own panelPointer
      const p = panel;
      // (an unplayed step can end itself early with a poor mark, so the mark is set as play begins and the result
      // card is held stepPlay seconds longer: the same time on the clock)
      if (p.phase === 'play') { B.steps++; finishStep(Math.round(opt.score[0] + Math.random() * (opt.score[1] - opt.score[0]))); p.pt = now + opt.stepPlay }
      return;
    }
    if (cat.path) { return }
    if (now < B.until) return;
    if (B.next) { const f = B.next; B.next = null; f(); B.until = now + .2; return }
    if (place && place.mode === 'clear') return act(B.clearList && !B.clearStarted ? (B.clearStarted = 1, 2) : .6, () => { if (place && place.mode === 'clear') { if (B.clearList) sawHit(); else endPlace(false) } });
    if (place) return act(opt.placeTime, () => {
      if (!place) return;
      const why = whyNot(place.type, place.x, place.y, place.item);
      if (why) { // the ghost started where it cannot stand: drag it to the nearest cell that is free (3 more seconds)
        const c = freeCell(place.type, place.x, place.y); B.badPlace = (B.badPlace || 0) + 1;
        if (!c) { note('nowhere to put ' + place.type); return endPlace(false) }
        note('ghost started on a blocked cell (' + why + ') · dragged it'); place.x = c.x; place.y = c.y; return act(3, () => { if (place) endPlace(true) }) }
      endPlace(true) });
    if (!sheet.hidden) return onSheet();
    if (S.open) return night();
    if (canClaim()) return act(1.5, () => starSheet());
    return guide() ? guideDay() : dayPlan();
  };
  if (!window._botWrapped) { const u = window.update; window.update = function (dt) { u(dt); try { if (window.BOT && !BOT.done) BOT.tick() } catch (e) { BOT.err = String(e && e.stack || e); BOT.done = true; CH.speed = 1 } }; window._botWrapped = true }
  note('start');
  return 'bot started';
};
