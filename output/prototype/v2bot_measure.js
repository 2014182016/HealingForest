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
      if (S.tables.length < tableCap() && S.coins >= TABLE_COST[S.tables.length] + (garden ? 0 : QB.garden.cost)) return act(null, () => { B.click = '[data-new="table"]'; note('buy table'); useSpot(workshop()) });
    }
    const order = ['fish', 'herb', 'clam', 'carrot'].filter(k => S.inv[k] < 6).concat(wantWood ? ['wood'] : [], wantStone ? ['stone'] : []);
    for (const k of order) if (canGather(k)) return act(null, () => { const s = spotOf(k); if (s) useSpot(s) });
    return act(null, () => { btnOpen.click(); note('open · inv ' + JSON.stringify(S.inv) + ' · ' + S.coins + ' G') });
  }
  function dayPlan() {
    if (Q()) return dayPlanQ();
    // tools first: a broken tool for something still wanted today
    const wantWood = !count('garden') && S.inv.wood < 2, wantStone = !count('garden') && S.inv.stone < 2;
    for (const [k, w] of [['fish', S.inv.fish < 4], ['wood', wantWood], ['stone', wantStone]]) {
      const t = TOOL_OF[k];
      if (w && S.tools[t] <= 0 && S.coins >= TOOLS[t].cost && usesLeft(k) > 0) return act(2, () => { if (buyTool(t)) note('buy ' + t) });
    }
    // a second table as soon as it can be paid for; after that the garden comes first (carrots are the star-3 dish)
    const g = BLD.garden, wantGarden = !count('garden') && unlocked('garden') && S.tables.length >= 2;
    if (S.tables.length < tableCap() && S.coins >= TABLE_COST[S.tables.length] + (wantGarden ? 80 : 0))
      return act(2.5, () => { startNew('table'); note(place ? 'place table' : 'no room for a table') });
    if (wantGarden && S.inv.wood >= g.wood && S.inv.stone >= g.stone) {
      if (freeCell('garden', .3, .5)) { if (S.coins >= costOf('garden')) return act(4.5, () => { // the game looks for a free spot near the middle of the screen: pan there first (2 s more)
          const c = freeCell('garden', .3, .5); if (c) lookAt(c.x, c.y); startNew('garden'); if (!place) B.noPlace = (B.noPlace || 0) + 1; if (place || B.noPlace < 3) note(place ? 'place garden' : 'garden: no place') }) }
      else { // the forest is all trees: buy the clearing saw at the workshop and clear the cheapest plot
        const plot = B.plot || (B.plot = findPlot());
        if (!plot) { if (!B.noPlot) { B.noPlot = true; note('no plot can be cleared') } }
        else if ((S.saw || 0) < plot.hp) { if (S.coins >= CLR.cost + costOf('garden')) return act(null, () => { B.needSaw = true; useSpot(spots().find(s => s.id === 'workshop')) }) }
        else return act(null, () => { startClear(); if (place && place.mode === 'clear') { B.clearList = plot.trees.slice(); note('clearing ' + plot.trees.length + ' trees (' + plot.hp + ' saw uses)') } });
      }
    }
    // gathering: what the menu needs, then wood and stone for the garden
    const order = ['fish', 'herb', 'clam', 'carrot'].filter(k => S.inv[k] < 6).concat(wantWood ? ['wood'] : [], wantStone ? ['stone'] : []);
    for (const k of order) if (canGather(k)) return act(null, () => { const s = spotOf(k); if (s) useSpot(s) });
    // nothing more to do by day: open
    return act(null, () => { btnOpen.click(); note('open · inv ' + JSON.stringify(S.inv) + ' · ' + S.coins + ' G') });
  }
  // The forest plot for the garden that takes the fewest saw uses: only trees in the way, as near the camp as possible.
  const hpOf = o => o.hp || (o.s > 1.55 ? 2 : 1);
  // every cell of the placement grid (the game snaps a thing to 32 px), nearest to (cx, cy) first
  function cells(cx, cy) { const a = []; for (let i = Math.ceil(-.9 * W / 32); i * 32 / W < .87; i++) for (let j = Math.ceil(.2 * H / 32); j * 32 / H < 1.6; j++) a.push({ x: i * 32 / W, y: j * 32 / H }); return a.sort((p, q) => Math.hypot(p.x - cx, p.y - cy) - Math.hypot(q.x - cx, q.y - cy)) }
  const freeCell = (type, cx, cy) => cells(cx, cy).find(c => !whyNot(type, c.x, c.y));
  function findPlot() {
    const f = footOf('garden'), all = OBJS(); let best = null;
    for (const { x, y } of cells(.3, .5)) {
      if (zoneAt(x, y) !== 'forest') continue;
      const blk = all.filter(o => { const r = (SPR[o.k] ? SPR[o.k].r : .03) * (o.s || 1); return r && Math.abs(o.x - x) < r + f[0] * .8 && Math.abs(o.y - .02 - y) < f[1] + .03 });
      if (!blk.length || blk.some(o => !o.w)) continue;
      S.objs = all.filter(o => !blk.includes(o)); const why = whyNot('garden', x, y); S.objs = all;
      if (why) continue;
      const hp = blk.reduce((a, o) => a + hpOf(o), 0), cost = hp + Math.hypot(x - .3, y - .5) * 2;
      if (hp <= clrMax() && (!best || cost < best.cost)) best = { x, y, trees: blk, hp, cost };
    }
    return best;
  }
  // one pass of the saw over a tree: the same bookkeeping as the game's clearAt (which needs a screen point)
  function sawHit() {
    const o = B.clearList[0];
    if (!o || (S.saw || 0) <= 0) { B.clearList = null; return endPlace(false) }
    S.saw--; o.hit = now; o.hp = hpOf(o) - 1;
    if (o.hp <= 0) { const a = OBJS(), i = a.indexOf(o); if (i >= 0) a.splice(i, 1); WILD = null; S.did.clear = 1; place.n++; B.clearList.shift() }
    if (!B.clearList.length) { B.clearList = null; B.plot = null; note('cleared · saw left ' + S.saw); endPlace(false) }
  }
  function guideDay() {
    if (Q()) return guideDayQ();
    const a = TUT_ALLOW[S.tut].join(',');
    if (a.includes('gather')) {
      for (const k of ['clam', 'wood', 'stone']) if (a.includes('gather:' + k) && !S.gdone[k] && spotOf(k)) return act(null, () => useSpot(spotOf(k)));
    }
    if (a.includes('workshop')) return act(null, () => useSpot(spots().find(s => s.id === 'workshop')));
    if (a.includes('open')) return act(null, () => { btnOpen.click(); note('open (guide)') });
  }
  function night() {
    const dirty = Object.keys(S.dirty).filter(i => !S.dirty[i].busy), w = waiting();
    // a plate that matches a seated guest goes out first
    const g = guests.find(x => x.state === 'sit' && !x.coming && S.plates.some(p => p.dish === x.dish));
    if (g) return act(null, () => serveGuest(g));
    // cook for a waiting order that has no plate yet
    const cnt = {}; for (const p of S.plates) cnt[p.dish] = (cnt[p.dish] || 0) + 1;
    let need = null; for (const x of w) { if (cnt[x.dish] > 0) cnt[x.dish]--; else if (can(x.dish)) { need = x.dish; break } }
    if (need && canCook()) return act(null, () => { B.want = need; useSpot(spots().find(s => s.id === 'cook')) });
    if (dirty.length) return act(null, () => cleanTable(+dirty[0]));
    // nothing can be ordered any more and nobody is waiting or eating: the player closes the night by hand
    if (!S.closing && !w.length && !guests.some(x => x.state === 'eat') && !Object.keys(S.dirty).length && (guide() ? guidePass('close') : !menu().length))
      return act(1.5, () => { btnOpen.click(); note('close by hand · shift ' + S.shift + ' G') });
  }
  function onSheet() {
    let b;
    if ((b = q('[data-next]'))) return act(2.5, () => { note('settle · sales ' + S.shift + ' G · guests ' + S.guestsToday + ' · rep ' + S.rep + ' · ' + S.coins + ' G'); b.click() });
    if ((b = q('[data-star]:not([disabled])'))) return act(1.5, () => b.click());
    if (q('[data-cook]')) { b = q('[data-cook="' + B.want + '"]:not([disabled])'); return act(null, () => b ? b.click() : closeSheet()) }
    if (B.click) { const sel = B.click; B.click = null; if ((b = q(sel + ':not([disabled])'))) return act(1, () => b.click()) }
    if (B.wantTool) { const t = B.wantTool; B.wantTool = null; if ((b = q('[data-tool="' + t + '"]:not([disabled])'))) return act(1, () => { b.click(); note('buy ' + t) }) }
    if ((b = q('[data-fix]:not([disabled])'))) return act(null, () => b.click());
    if (B.needSaw && (b = q('[data-saw]:not([disabled])'))) return act(1.2, () => { B.needSaw = false; b.click(); note('buy clearing saw · ' + S.coins + ' G left') });
    if (B.needSaw) B.needSaw = false;
    if ((b = q('[data-retry]'))) return act(null, () => { note('build failed, retry'); b.click() });
    return act(null, () => closeSheet());
  }
  B.tick = function () {
    if (B.done) return;
    if (S.star !== lastStar) { lastStar = S.star; note('★' + S.star + ' claimed'); B['star' + S.star] = T(); if (S.star >= opt.target) { B.done = true; B.total = T(); B.days = S.day; CH.speed = 1; return } }
    if (S.day !== lastDay) { lastDay = S.day; note('day starts') }
    if (now - B.t0 > 5400) { B.done = true; B.err = 'gave up after 90 game minutes'; CH.speed = 1; return }
    if (panel) { // a mini-game step: left to run for stepPlay seconds, then ended with a mark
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
