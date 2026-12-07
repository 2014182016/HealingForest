window.nbCheck = function () {
  const fail = [], T = (name, f) => { const keep = JSON.stringify(S); try { f() } catch (e) { fail.push(name + ': ' + e.message) } Object.assign(S, JSON.parse(keep)) };
  const eq = (a, b, m) => { if (JSON.stringify(a) !== JSON.stringify(b)) throw new Error((m || '') + ' got ' + JSON.stringify(a) + ' want ' + JSON.stringify(b)) };
  const mb = a => () => { a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296 };   // seeded Math.random for reproducible forests (rngOf can fall into 0)
  const withObjs = f => { const ko = S.objs; try { f() } finally { S.objs = ko; WILD = null } };   // T restores S from JSON but never deletes keys: put the forest back by hand
  const ext = () => { S.ext = true; S.ended = true; S.star = 5; S.open = false };   // 확장판 낮 상태
  T('data', () => {
    eq(NB_ORDER, ['otter', 'rabbit', 'bear', 'raccoon', 'owl', 'cat', 'fox', 'squirrel']);
    eq(NB_ORDER.map(i => NB[i].need), [5, 4, 3, 6, 4, 4, 5, 5]);
    eq(NB_ORDER.map(i => NB[i].work), ['dryrack', 'well', 'smithy', 'dock', 'lighthouse', 'oven', 'stage', 'sign']);
    eq(NB_ORDER.map(i => NB[i].land), ['water', 'flower', 'hill', 'water', 'wood', 'hill', 'flower', 'wood']);
    eq(NB_ORDER.map(i => NB[i].job), ['건어물상', '농부', '대장장이', '상인', '등대지기', '요리사', '악사', '안내원']);
    eq(NB_ORDER.map(i => NB[i].dish), ['fish', 'carrot', 'rice', 'fish', 'skewer', 'rice', 'carrot', 'skewer']);
    eq(NB_ORDER.map(i => NB[i].first), [{ tables: 2 }, undefined, undefined, undefined, undefined, undefined, undefined, undefined]);
    NB_ORDER.forEach(i => { if (!RECIPES[NB[i].dish]) throw new Error('no recipe ' + i); if (!BLD[NB[i].work]) throw new Error('no bld ' + i) });
  });
  T('arrive', () => {
    ext(); S.nb = { stay: [], home: {}, nextI: 1, done: false }; S.placed = S.placed.filter(p => p.type !== 'tent');
    eq(nbArrive(), true); eq(S.nb.stay, [{ id: 'rabbit', dish: 0 }]); eq(S.nb.nextI, 2);
    eq(nbArrive(), false, 'one slot');
    S.placed.push({ id: 9001, type: 'tent', x: 0, y: 0 }); eq(nbArrive(), true); eq(S.nb.stay.length, 2);
    S.nb.stay = []; S.nb.nextI = 8; eq(nbArrive(), false, 'none left');
  });
  T('plots', () => {
    eq(PLOTS.length, 8);
    eq(['water', 'flower', 'hill', 'wood'].map(l => PLOTS.filter(p => p.land === l).length), [2, 2, 2, 2]);
    PLOTS.forEach(a => PLOTS.forEach(b => { if (a.id < b.id && a.x0 < b.x1 && b.x0 < a.x1 && a.y0 < b.y1 && b.y0 < a.y1) throw new Error('overlap ' + a.id + ',' + b.id) }));
    const p = PLOTS[0]; eq(plotAt((p.x0 + p.x1) / 2, (p.y0 + p.y1) / 2), p.id); eq(plotAt(1e6, 1e6), null);
  });
  T('lock', () => {
    ext(); S.nb = { stay: [], home: {}, nextI: 1, done: false };
    eq(treeLocked({ plot: 3 }), true); eq(treeLocked({ plot: null }), false, 'free tree');
    S.nb.home[3] = { id: 'bear', built: false }; eq(treeLocked({ plot: 3 }), false, 'opened');
  });
  T('trees in plots', () => {
    const all = OBJS().filter(o => o.w && 'plot' in o), inPlot = all.filter(o => o.plot != null).length;
    if (all.length < 400) throw new Error('forest trees ' + all.length);
    if (inPlot < all.length * .4 || inPlot > all.length * .8) throw new Error('share ' + inPlot + '/' + all.length);
    PLOTS.forEach(p => { if (all.filter(o => o.plot === p.id).length < 4) throw new Error('thin plot ' + p.id) });
  });
  const stay = (...ids) => { S.nb = { stay: ids.map(id => ({ id, dish: 0 })), home: {}, nextI: 8, done: false } };
  const plotOf = land => PLOTS.find(p => p.land === land).id;
  T('dish', () => {
    ext(); stay('otter', 'raccoon');                       // both fish
    nbDish(NB.otter.dish); eq(S.nb.stay.map(s => s.dish), [1, 1], 'both cards');
    nbDish(NB.otter.dish, 'otter'); eq(S.nb.stay.map(s => s.dish), [3, 2], 'own plate is 2');
    for (let i = 0; i < 9; i++) nbDish(NB.otter.dish); eq(S.nb.stay.map(s => s.dish), [5, 6], 'capped at need');
    nbDish(NB.rabbit.dish); eq(S.nb.stay.map(s => s.dish), [5, 6], 'other dish');
  });
  T('settle', () => {
    ext(); stay('bear'); S.placed = S.placed.filter(p => p.type !== 'smithy');
    const hill = plotOf('hill'), water = plotOf('water');
    eq(nbCanSettle('bear', hill), '남은 칸을 먼저 채워요');
    S.nb.stay[0].dish = 3; eq(nbSlot('bear'), { dish: true, work: false, ready: false });
    S.placed.push({ id: 9002, type: 'smithy', x: 0, y: 0 });
    eq(nbCanSettle('bear', water), '이 집터는 지형이 달라요');
    eq(nbCanSettle('fox', hill), '머무는 여행자가 아니에요');
    eq(nbSettle('bear', hill), true); eq(S.nb.home[hill], { id: 'bear', built: false }); eq(S.nb.stay, []);
    stay('cat'); S.nb.home[hill] = { id: 'bear', built: false }; S.nb.stay[0].dish = 4; S.placed.push({ id: 9003, type: 'oven', x: 0, y: 0 });
    eq(nbCanSettle('cat', hill), '이미 이웃이 사는 집터예요');
  });
  T('house', () => {
    ext(); stay(); const hill = PLOTS.find(p => p.land === 'hill'), cx = (hill.x0 + hill.x1) / 2, cy = (hill.y0 + hill.y1) / 2;
    eq(nbHouseSpot(cx, cy), null, 'closed plot');
    S.nb.home[hill.id] = { id: 'bear', built: false }; eq(nbHouseSpot(cx, cy), hill.id);
    S.nb.home[hill.id].built = true; eq(nbHouseSpot(cx, cy), null, 'one house'); eq(nbCount(), 1);
    eq([BLD.house.wood, BLD.house.stone, BLD.house.cost], [6, 4, 150]);
  });
  T('house fixed', () => {
    ext(); stay(); const A = PLOTS.find(p => p.land === 'hill'), B = PLOTS.find(p => p.land === 'wood');
    S.nb.home[A.id] = { id: 'bear', built: true }; S.nb.home[B.id] = { id: 'owl', built: true };
    const h = { id: 9100, type: 'house', x: (A.x0 + A.x1) / 2, y: (A.y0 + A.y1) / 2, plot: A.id }; S.placed.push(h);
    const keep = CH.bany; CH.bany = false;
    try {
      eq(costOf('house'), 150, 'price flat'); S.placed.push({ id: 9101, type: 'house', x: 0, y: 0, plot: 0 }); eq(costOf('house'), 150, 'price flat 2'); S.placed.pop();
      const n = S.placed.length; sel = h; removeItem(); eq(S.placed.length, n, 'house stays');
      const why = whyNot('house', (B.x0 + B.x1) / 2, (B.y0 + B.y1) / 2, h);
      if (why == null) throw new Error('moved to another plot');
      eq(whyNot('house', (A.x0 + A.x1) / 2 + .02, (A.y0 + A.y1) / 2 + .02, h) === '이웃이 정한 집터 안에만 지을 수 있어요', false, 'own plot move allowed');
      eq(whyNot('house', 0.5, 0.5, h), '이웃이 정한 집터 안에만 지을 수 있어요', 'outside');
    } finally { CH.bany = keep }
  });
  T('effects', () => {
    ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type));
    const wellBefore = spotMax('herb'); S.placed.push({ id: 9010, type: 'well', x: 0, y: 0 });
    eq(on('well'), false, 'building alone'); eq(spotMax('herb'), wellBefore, 'no bonus yet');
    S.nb.home[plotOf('flower')] = { id: 'rabbit', built: false }; eq(on('well'), false, 'not moved in');
    S.nb.home[plotOf('flower')].built = true; eq(on('well'), true); eq(spotMax('herb'), wellBefore + 1);
    S.placed = S.placed.filter(p => p.type !== 'well'); eq(on('well'), false, 'workplace gone'); eq(spotMax('herb'), wellBefore);
    S.placed.push({ id: 9011, type: 'campfire', x: 0, y: 0 }); eq(on('campfire'), true, 'not a workplace');
    eq(['dryrack', 'well', 'smithy', 'dock', 'lighthouse', 'oven', 'stage', 'sign'].map(t => [BLD[t].rep, BLD[t].cost]),
      [[0, 25], [0, 20], [0, 30], [0, 50], [0, 75], [0, 45], [0, 60], [0, 18]]);
    S.placed.push({ id: 9012, type: 'smithy', x: 0, y: 0 }); eq(toolMax('spear'), 3, 'smithy without bear');
    S.nb.home[plotOf('hill')] = { id: 'bear', built: true }; eq(toolMax('spear'), 5);
    eq(NB_ORDER.every(id => BLD[NB[id].work].effect.startsWith(NB[id].name + '이(가) 살면: ')), true, 'effect prefix');
    S.repBest = 0; eq(['dryrack', 'well', 'smithy', 'dock', 'lighthouse', 'oven', 'stage', 'sign'].every(t => unlocked(t)), true, 'unlocked at rep 0');
  });
  T('first', () => {
    ext(); S.ext = false; S.star = 4; stay('otter'); S.nb.nextI = 1; S.nb.stay[0].dish = 2;
    nbFirst(); const w = PLOTS.find(p => p.land === 'water').id;
    eq(S.nb.home[w], { id: 'otter', built: false }); eq(S.nb.stay, []);
    nbFirst(); eq(Object.keys(S.nb.home).length, 1, 'only once');
  });
  T('fresh nb', () => { eq(freshV2().nb, { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false, seen: {}, cut: {}, help: {}, firstSeen: false }) });
  const spawnSetup = () => { S.star = 5; S.dirty = {}; S.guestsToday = 0; S.ordered = {}; S.day = 7; guests = [];
    for (const r in RECIPES) for (const k in RECIPES[r].needs) S.inv[k] = 99;
    while (S.tables.length < 4) S.tables.push({ x: .3 + S.tables.length * .1, y: 1, id: 9100 + S.tables.length }) };
  T('traveller guest', () => {
    const keepG = guests, keepT = S.tables.slice(), keepI = Object.assign({}, S.inv);
    try {
      ext(); S.tut = TUT.length; stay('rabbit'); spawnSetup();
      eq(spawnGuest(), true); eq(guests[0].nb, null, 'first guest of a night is a passer-by');
      eq(spawnGuest(), true); const r = guests[1];
      eq([r.nb, r.dish, r.type], ['rabbit', NB.rabbit.dish, 'rabbit']);
      eq(spawnGuest(), true); eq(spawnGuest(), true);
      eq(guests.filter(g => g.nb === 'rabbit').length, 1, 'once a night');
      eq(guests.filter(g => g.nb).length, 1);
      guests = []; S.guestsToday = 1; S.day = 8; spawnGuest(); eq(guests[0].nb, 'rabbit', 'next night again');
      guests = []; S.guestsToday = 1; S.day = 8; S.star = 1; S.inv = {}; eq(spawnGuest(), false, 'no menu');
    } finally { guests = keepG; S.tables = keepT; S.inv = keepI }
  });
  T('guide otter', () => {
    const keepG = guests, keepT = S.tables.slice(), keepI = Object.assign({}, S.inv);
    try {
      S.tut = 0; S.nb = { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false }; spawnSetup(); S.star = 1;
      eq(spawnGuest(), true); eq([guests[0].nb, guests[0].type, guests[0].dish], ['otter', 'otter', 'soup'], 'otter first, soup');
      nbDish('soup', 'otter'); eq(S.nb.stay[0].dish, 0, 'guide plate counts for no slot');
    } finally { guests = keepG; S.tables = keepT; S.inv = keepI }
  });
  T('penguins only', () => {
    const keepG = guests, keepT = S.tables.slice(), keepI = Object.assign({}, S.inv);
    try {
      ext(); S.tut = TUT.length; stay(); spawnSetup(); const kinds = new Set();
      for (let i = 0; i < 40; i++) { guests = []; S.guestsToday = 1; if (spawnGuest()) kinds.add(guests[0].type) }
      eq([...kinds], ['penguin']);
      stay('bear'); guests = []; S.guestsToday = 1; S.day = 9; spawnGuest(); eq([guests[0].nb, guests[0].type, guests[0].dish], ['bear', 'penguin', 'rice'], 'bear uses penguin art');
    } finally { guests = keepG; S.tables = keepT; S.inv = keepI }
  });
  // task 6: the card's big button and the otter's task bar
  T('next', () => {
    ext(); S.nb = { stay: [{ id: 'rabbit', dish: 1 }], home: {}, nextI: 2, done: false }; S.placed = S.placed.filter(p => p.type !== 'well');
    eq(nbNext('rabbit').label, RECIPES.carrot.name + ' 3접시 더', 'dish left');
    S.nb.stay[0].dish = 4; eq(nbNext('rabbit').label, '우물 지으러 가기', 'workplace left');
    S.placed.push({ id: 9101, type: 'well', x: 0, y: 0 }); eq(nbNext('rabbit').label, '지도에서 꽃밭 칸 고르기', 'plot left');
    S.nb.home = { 3: { id: 'fox', built: true }, 4: { id: 'cat', built: false } }; eq(nbNext('rabbit').label, '꽃밭 집터가 다 찼어요', 'all full');
    for (const id of ['rabbit']) if (typeof nbNext(id).act !== 'function') throw new Error('act');
    eq([NB_LAND.water, NB_LAND.flower, NB_LAND.hill, NB_LAND.wood], ['물가', '꽃밭', '언덕', '숲속']);
  });
  T('task', () => {
    const keepO = OBJS();
    try {
      ext(); S.nb = { stay: [], home: {}, nextI: 1, done: false }; eq(nbTask(), null, 'no otter plot');
      S.nb.home = { 1: { id: 'otter', built: false } }; S.placed = S.placed.filter(p => p.type !== 'house' && p.type !== 'dryrack');
      const pl = PLOTS.find(p => p.id === 1), k = keepO.find(o => o.w && 'plot' in o).k, dense = [];
      for (let x = pl.x0; x < pl.x1; x += .02) for (let y = pl.y0; y < pl.y1; y += .02) dense.push({ k, x, y, w: 1, plot: 1 });
      S.objs = keepO.filter(o => o.plot !== 1).concat(dense); WILD = null;
      const t1 = nbTask(); eq([t1.n, t1.text, t1.btn], [1, '수달 구역의 나무를 베어 집 자리를 내요', '톱 들기']);
      S.objs = keepO.filter(o => !(o.w && o.plot !== 2 && o.x > pl.x0 - .1 && o.x < pl.x1 + .1 && o.y > pl.y0 - .1 && o.y < pl.y1 + .1)); WILD = null; // the plot's trees and the free ring around it (a house spot of the thin water plot overlaps both)
      const t2 = nbTask(); eq([t2.n, t2.text, t2.btn], [2, '수달의 집을 지어요', '집 짓기']);
      S.placed.push({ id: 9201, type: 'house', x: .7, y: 1.3, plot: 1 }); S.nb.home[1].built = true;
      const t3 = nbTask(); eq([t3.n, t3.text, t3.btn], [3, '건조대를 지어 수달에게 일터를 줘요', '건조대 짓기']);
      S.placed.push({ id: 9202, type: 'dryrack', x: -.5, y: .5 }); eq(nbTask(), null, 'all done');
      if (typeof t1.act !== 'function' || typeof t2.act !== 'function' || typeof t3.act !== 'function') throw new Error('act');
    } finally { S.objs = keepO; WILD = null }
  });
  // ---- task 7: old saves, cheats, Multi ----
  const SHAPE = { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false, seen: {}, cut: {}, help: {}, firstSeen: false };
  T('old save, part 1', () => { S.ext = false; delete S.nb; nbInit(); eq(S.nb, SHAPE); eq(Object.keys(freshV2().nb), Object.keys(SHAPE), 'fresh and migrated share one shape') });
  T('old save, expansion', () => {
    ext(); delete S.nb; S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house');
    S.placed.push({ id: 9020, type: 'well', x: 0, y: 0 }, { id: 9021, type: 'oven', x: 0, y: 0 });
    nbInit(); const ids = Object.values(S.nb.home).map(h => h.id).sort();
    eq(ids, ['cat', 'otter', 'rabbit']); eq(Object.values(S.nb.home).every(h => h.built), true);
    eq(S.placed.filter(p => p.type === 'house').length, 3); eq(on('well'), true); eq(on('oven'), true);
    eq(S.nb.nextI, 2, 'bear is next'); eq(S.nb.stay, []); eq(Object.keys(S.nb), Object.keys(SHAPE));
    Object.entries(S.nb.home).forEach(([k, h]) => { if (PLOTS.find(p => p.id == k).land !== NB[h.id].land) throw new Error('land ' + h.id) });
    S.placed.filter(p => p.type === 'house').forEach(p => { if (p.plot == null || plotAt(p.x, p.y) !== p.plot || S.nb.home[p.plot].built !== true) throw new Error('house plot') });
    const hs = S.placed.filter(p => p.type === 'house'); hs.forEach(h => { const o = S.placed; S.placed = o.filter(p => p !== h); S.nb.home[h.plot].built = false; const w = whyNot('house', h.x, h.y, null); S.nb.home[h.plot].built = true; S.placed = o; if (w) throw new Error('spot not accepted: ' + w) }); // the house spot is one the game accepts (checked with the house itself taken out)
    // arrivals skip neighbours who already live here
    S.nb.nextI = 2; S.placed.push({ id: 9022, type: 'tent', x: 0, y: 0 }); nbArrive(); nbArrive(); eq(S.nb.stay.map(s => s.id), ['bear', 'raccoon']);
    S.nb.stay = []; S.nb.nextI = 5; nbArrive(); eq(S.nb.stay.map(s => s.id), ['fox'], 'cat already lives here');
  });
  T('old save, no free spot', () => {
    ext(); delete S.nb; S.placed = S.placed.filter(p => p.type !== 'house'); const keepO = OBJS();
    try { S.objs = keepO.concat(nbSpots(1).map(p => ({ k: 'tent', x: p.x, y: p.y, w: 0 }))); WILD = null; nbInit();
      eq(S.nb.home[1], { id: 'otter', built: false }, 'bound, not built'); eq(S.placed.filter(p => p.type === 'house' && p.plot === 1).length, 0); eq(S.nb.nextI, 1);
    } finally { S.objs = keepO; WILD = null }
  });
  T('old save, back-fill', () => {
    const O = OBJS(), forest = O.filter(o => 'plot' in o), n = forest.length; if (!n) throw new Error('no forest trees');
    const want = forest.map(o => o.plot); forest.forEach(o => delete o.plot);
    const base = O.filter(o => o.w && !('plot' in o) && plotAt(o.x, o.y) == null).length;
    S.placed = S.placed.filter(p => p.type !== 'house'); S.placed.push({ id: 9040, type: 'house', x: .7, y: 1.3 }, { id: 9041, type: 'house', x: 0, y: 0 });
    S.nb = { stay: [], home: { 1: { id: 'otter', built: false } }, nextI: 1, done: false };
    nbFix();
    eq(O.filter(o => o.w && o.plot != null).length, want.filter(p => p != null).length, 'trees with a plot');
    O.filter(o => o.w && o.plot != null).forEach(o => { if (o.plot !== plotAt(o.x, o.y)) throw new Error('wrong plot') });
    eq(O.filter(o => o.k === 'tent' && 'plot' in o).length, 0, 'tent untouched');
    eq(S.placed.find(p => p.id === 9040).plot, 1); eq(S.nb.home[1].built, true, 'built set'); eq(S.placed.find(p => p.id === 9041).plot, undefined, 'outside every plot: left alone');
    eq(Object.keys(S.nb).sort(), Object.keys(SHAPE).sort(), 'shape filled by nbInit');
  });
  T('old save, applyState', () => {
    const keepS = S, keepN = S.nb; try {
      OBJS(); const per = L => { const c = {}; L.forEach(o => { if (o.w) { const p = plotAt(o.x, o.y); if (p != null) c[p] = (c[p] || 0) + 1 } }); return c }; const before = per(S.objs);
      const old = JSON.parse(JSON.stringify(S)); old.ext = true; old.ended = true; delete old.nb; old.placed = old.placed.filter(p => !nbOf(p.type) && p.type !== 'house'); old.placed.push({ id: 9050, type: 'smithy', x: 0, y: 0 });
      (old.objs || []).forEach(o => delete o.plot);
      applyState(old);
      eq(Object.values(S.nb.home).map(h => h.id).sort(), ['bear', 'otter']); eq(nbCount(), 2); eq(on('smithy'), true);
      eq(OBJS().filter(o => o.plot != null).length > 0, true, 'plots back-filled');
      const after = per(OBJS()), mine = Object.entries(S.nb.home).filter(([k, h]) => h.id === 'otter' || h.id === 'bear').map(([k]) => +k);
      PLOTS.forEach(p => { if (!mine.includes(p.id) && after[p.id] !== before[p.id]) throw new Error('trees of plot ' + p.id + ' were cut: ' + before[p.id] + ' -> ' + after[p.id]) });
    } finally { S = keepS; WILD = null }
  });
  T('old save, locked plots keep their trees', () => {
    const keepS = S; try {
      const O = OBJS(), k = O.find(o => o.w && 'plot' in o).k, sp = nbSpots(1), ymax = Math.max(...sp.map(p => p.y));
      const old = JSON.parse(JSON.stringify(S)); old.ext = true; old.ended = true; delete old.nb; old.placed = old.placed.filter(p => !nbOf(p.type) && p.type !== 'house'); old.placed.push({ id: 9060, type: 'dryrack', x: 0, y: 0 });
      old.objs = O.filter(o => !(o.w && (plotAt(o.x, o.y) === 1 || plotAt(o.x, o.y) === 2 || (o.x > .5 && o.x < .95 && o.y > 1.05 && o.y < 1.8)))).map(o => { o = Object.assign({}, o); delete o.plot; return o });
      sp.filter(p => p.y < ymax - .09).forEach(p => old.objs.push({ k: 'tent', x: p.x, y: p.y, w: 0 }));
      for (let x = .63; x < .8; x += .02) for (let y = 1.46; y < 1.6; y += .02) old.objs.push({ k, x, y, w: 1, f: 0, fx: 1, s: 1.4 });
      const n2 = old.objs.filter(o => o.w && plotAt(o.x, o.y) === 2).length;
      applyState(old);
      eq(OBJS().filter(o => o.w && plotAt(o.x, o.y) === 2).length, n2, 'plot 2 trees (other plot) survive migration');
      eq(OBJS().filter(o => o.w && plotAt(o.x, o.y) === 2).every(o => o.plot === 2), true, 'and carry their plot');
    } finally { S = keepS; WILD = null }
  });
  T('cheat all', () => {
    ext(); S.nb = { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false, seen: {}, cut: {} }; S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house');
    CHEAT.nbAll(); eq(nbCount(), 8); NB_ORDER.forEach(i => { if (!on(NB[i].work)) throw new Error('off ' + i) });
    eq(S.nb.stay, []); eq(S.nb.nextI, 8); eq(S.placed.filter(p => p.type === 'house').length, 8); eq(CHEAT.nbAll().length > 0, true); eq(nbCount(), 8, 'twice is fine'); eq(S.placed.filter(p => p.type === 'house').length, 8);
    const wiped = S.placed.filter(p => p.type !== 'house' && !nbOf(p.type)); S.placed = wiped; CHEAT.nbAll(); eq(S.placed.filter(p => p.type === 'house').length, 8, 'showcase wipe: houses come back'); eq(nbCount(), 8);
  });
  T('cheat one', () => {
    ext(); S.nb = { stay: [{ id: 'rabbit', dish: 1 }], home: {}, nextI: 2, done: false, seen: {}, cut: {} }; S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house');
    CHEAT.nbOne(); eq(Object.values(S.nb.home).map(h => h.id), ['rabbit']); eq(S.nb.stay, []); eq(nbCount(), 1); eq(on('well'), true);
    CHEAT.nbOne(); eq(nbCount(), 2); eq(Object.values(S.nb.home).map(h => h.id).sort(), ['bear', 'rabbit']); eq(S.nb.nextI, 3);
  });
  T('cheat trees keep nb', () => {
    ext(); S.nb = { stay: [], home: { 7: { id: 'owl', built: false } }, nextI: 5, done: false, seen: {}, cut: {} }; const before = JSON.stringify(S.nb);
    const keepO = S.objs; try { S.objs = OBJS().filter(o => !o.w); WILD = null; eq(JSON.stringify(S.nb), before); nbTask(); nbChips(); eq(treeLocked({ plot: 7 }), false); eq(treeLocked({ plot: 3 }), true) } finally { S.objs = keepO; WILD = null }
  });
  // Multi, simulated on one client: a peer with a lower cid is the owner, so this client is the friend
  const netSim = f => { const k = { on: NET.on, room: NET.room, tx: NET.tx, seq: NET.seq, seen: NET.seen, peers: NET.peers, nb: nbase, gm: GM, ext: S.ext }, sent = [];
    try { NET.on = true; NET.room = 'TEST'; NET.tx = { emit: o => sent.push(o), save: async () => {}, presence: () => {} }; NET.seen = {}; NET.peers = new Map(); GM = 'multi'; rebase([]); f(sent) } finally { Object.assign(NET, { on: k.on, room: k.room, tx: k.tx, seq: k.seq, seen: k.seen, peers: k.peers }); nbase = k.nb; GM = k.gm } };
  const asFriend = () => NET.peers.set('p', { cid: '0', in: 1, name: 'x' }), asOwner = () => NET.peers.set('p', { cid: 'zzzzzz', in: 1, name: 'x' }), peerOp = (o, n) => applyOp(Object.assign({ c: 'p', r: 'TEST', n }, o));
  T('multi: house from a peer', () => netSim(sent => {
    asOwner(); S.nb = { stay: [], home: { 1: { id: 'otter', built: false } }, nextI: 1, done: false, seen: {}, cut: {} };
    peerOp({ add: [{ id: 'h1', type: 'house', x: .7, y: 1.3 }] }, 1);
    const h = S.placed.find(p => p.id === 'h1'); eq(h.plot, 1); eq(S.nb.home[1].built, true);
    // and one built here goes out as an add the peer can fill the same way
    S.placed.push({ id: 'h2', type: 'house', x: .7, y: 1.4, plot: 1 }); netTick(); eq(sent.some(o => o.add && o.add.some(p => p.id === 'h2' && p.type === 'house')), true);
  }));
  T('multi: nb state reaches the friend', () => netSim(sent => {
    asFriend(); S.nb = { stay: [{ id: 'rabbit', dish: 2 }], home: {}, nextI: 2, done: false, seen: { rabbit: 3 }, cut: {} };
    peerOp({ nb: { stay: [{ id: 'bear', dish: 1 }], home: { 1: { id: 'otter', built: true } }, nextI: 3, done: false, cut: { 1: 4 } } }, 1);
    eq(S.nb.home[1], { id: 'otter', built: true }); eq(S.nb.stay, [{ id: 'bear', dish: 1 }]); eq(S.nb.seen, { rabbit: 3 }, 'seen stays local'); eq(treeLocked({ plot: 1 }), false);
    peerOp({ nb: { stay: [{ id: 'nobody', dish: 1 }], home: {}, nextI: 'x' } }, 2); eq(S.nb.home[1].id, 'otter', 'bad nb ignored');
    S.placed.push({ id: 9060, type: 'dryrack', x: 0, y: 0 }); eq(on('dryrack'), true, 'effect follows the shared state');
    // owner side: a change goes out once; the friend does not send it
    NET.peers.clear(); asFriend(); S.nb.stay = []; netTick(); eq(sent.filter(o => o.nb).length, 0, 'friend does not send nb');
    NET.peers.clear(); asOwner(); S.nb.cut[2] = 1; netTick(); eq(sent.filter(o => o.nb).length, 1); eq('seen' in sent.find(o => o.nb).nb, false, 'seen not sent'); netTick(); eq(sent.filter(o => o.nb).length, 1, 'no change, no resend');
  }));
  T('multi: plates credited once', () => netSim(sent => {
    S.nb = { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false, seen: {}, cut: {} };
    asFriend(); nbDish('fish', 'otter'); eq(S.nb.stay[0].dish, 0, 'friend does not count it itself'); eq(sent.filter(o => o.nbd).length, 1);
    NET.peers.clear(); asOwner(); // now the friend's message arrives at the owner
    peerOp({ nbd: ['fish', 'otter'] }, 1); eq(S.nb.stay[0].dish, 2); peerOp({ nbd: ['fish', 'otter'] }, 1); eq(S.nb.stay[0].dish, 2, 'same message twice counts once');
    peerOp({ nbd: ['nope', 'x'] }, 2); eq(S.nb.stay[0].dish, 2);
    nbDish('fish', null); eq(S.nb.stay[0].dish, 3, 'owner counts its own'); eq(sent.filter(o => o.nbd).length, 1, 'owner sends nothing');
  }));
  T('multi: old room snapshot without nb', () => netSim(sent => {
    ext(); asOwner(); S.nb = { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false, seen: {}, cut: {} };
    startVillage({ v: 1, led: {}, max: {}, placed: [{ id: 'w1', type: 'well', x: .3, y: .5 }], tables: [{ tid: 't0', x: .5, y: .6 }], gone: [], at: 1 });
    eq(Object.values(S.nb.home).map(h => h.id).sort(), ['otter', 'rabbit']); eq(on('well'), true); eq(S.nb.nextI, 2);
    eq(S.placed.filter(p => p.type === 'house').length, 2); eq(S.nb.stay, []);
  }));
  T('multi: snapshot', () => netSim(sent => {
    asOwner(); S.nb = { stay: [], home: { 2: { id: 'otter', built: true } }, nextI: 1, done: false, seen: {}, cut: {} }; let snap = null; NET.tx.save = async s => { snap = s };
    NET.saving = null; netSave(); NET.saving = null; if (!snap || !snap.nb) throw new Error('snapshot has no nb'); eq(snap.nb.home[2].id, 'otter'); eq('seen' in snap.nb, false);
    S.nb = { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false, seen: { otter: 1 }, cut: {} };
    const keepObjs = S.objs; startVillage({ v: 1, led: {}, max: {}, placed: [{ id: 'q1', type: 'house', x: .7, y: 1.4 }], tables: [{ tid: 't0', x: .5, y: .6 }], gone: [], nb: snap.nb, at: 1 });
    eq(S.nb.home[2].id, 'otter'); eq(S.nb.seen, { otter: 1 }, 'seen stays local'); eq(S.placed.find(p => p.id === 'q1').plot, 1);
  }));
  T('ending once', () => { ext(); stay(); CHEAT.nbAll(); eq(nbCount(), 8); eq(S.nb.done, false); nbEnding(); eq(S.nb.done, true); eq(/수첩의 마지막 칸/.test(sheet.innerHTML), true, 'text'); eq(sheet.querySelectorAll('.nbend .nbface').length, 8, 'eight portraits'); eq(/계속하기/.test(sheet.innerHTML), true) });
  T('ending trigger', () => { ext(); stay(); CHEAT.nbAll(); S.nb.done = false; S.open = false; settle(); const b = sheet.querySelector('[data-next]'); eq(!!b, true); b.click(); eq(S.nb.done, true, 'after closing the settlement'); eq(/모닥불 마을의 밤/.test(sheet.innerHTML), true);
    sheet.querySelector('[data-nbend]').click(); eq(sheet.hidden || !/모닥불 마을의 밤/.test(sheet.innerHTML), true, 'closed'); S.nb.done = true; settle(); sheet.querySelector('[data-next]').click(); eq(/모닥불 마을의 밤/.test(sheet.innerHTML), false, 'once only') });
  T('ending not before eight', () => { ext(); stay(); CHEAT.nbAll(); const k = Object.keys(S.nb.home).pop(); delete S.nb.home[k]; S.nb.done = false; settle(); sheet.querySelector('[data-next]').click(); eq(S.nb.done, false) });
  T('plot house spots', () => withObjs(() => {   // every plot has a house spot whose blocking trees are its own or free; plot 1 needs at most 5 (the otter's first task is short)
    ext(); stay(); const sd = window.__nbSeed || 1 + Math.floor(Math.random() * 1e6), rm = Math.random; Math.random = mb(sd); try { S.objs = genObjs() } finally { Math.random = rm } WILD = null; const O = OBJS(), res = {};
    PLOTS.forEach(pl => {
      S.nb.home = { [pl.id]: { id: 'otter', built: false } }; let best = null;
      for (const c of nbSpots(pl.id)) { const r = nbFindSpot('house', [c], o => o.plot == null || o.plot === pl.id); if (r) { O.push(...r.cut); WILD = null; if (best === null || r.cut.length < best) best = r.cut.length } }
      res[pl.id] = best; if (best === null) throw new Error('seed ' + sd + ': plot ' + pl.id + ' has no house spot without another plot\'s trees');
    });
    window.__plotSpots = res; if (res[1] > 5) throw new Error('seed ' + sd + ': plot 1 needs ' + res[1] + ' trees (max 5): ' + JSON.stringify(res));
  }));
  T('work zone', () => withObjs(() => {   // 16.1: a workplace may stand in an opened plot; other buildings may not; a bound plot without a house keeps a house spot
    ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house');
    const hill = PLOTS.find(p => p.land === 'hill'), cx = (hill.x0 + hill.x1) / 2, cy = (hill.y0 + hill.y1) / 2;
    eq(workZoneOk('oven', cx, cy), false, 'closed plot');
    S.nb.home[hill.id] = { id: 'bear', built: true };
    eq(workZoneOk('oven', cx, cy), true); eq(workZoneOk('campfire', cx, cy), false, 'not a workplace');
    eq(workZoneOk('table', cx, cy), false);
    // the real forest, the game's 32 px grid
    const sd = window.__nbSeed || 1 + Math.floor(Math.random() * 1e6), rm = Math.random; Math.random = mb(sd); try { S.objs = genObjs() } finally { Math.random = rm } WILD = null;
    const tag = 'seed ' + sd, cells = []; for (let i = Math.ceil(-.9 * W / 32); i * 32 / W < .87; i++) for (let j = Math.ceil(.2 * H / 32); j * 32 / H < 1.6; j++) cells.push({ x: i * 32 / W, y: j * 32 / H });
    const inP = (pl, c) => c.x >= pl.x0 && c.x < pl.x1 && c.y >= pl.y0 && c.y < pl.y1, mine = cells.filter(c => inP(hill, c));
    const at = nbFindSpot('oven', mine, o => !treeLocked(o)); if (!at) throw new Error(tag + ': no oven spot in the open plot');
    eq(whyNot('oven', at.x, at.y), null, tag + ' oven in the open plot'); eq(/홀에만/.test(whyNot('campfire', at.x, at.y) || ''), true, tag + ' campfire refused by zone: ' + whyNot('campfire', at.x, at.y));
    eq(/숲이나 열린 집터에만/.test(whyNot('well', .5, .65) || ''), true, 'well in the hall of a closed spot keeps its zone rule');   // a non-hall building in the hall stays refused (final fix M3: the sentence names opened plots)
    // every plot, bound and without a house: fill it with workplaces (greedy, in grid order, trees of the plot gone); the room rule must keep one house spot,
    // and in at least one plot it must actually refuse a placement
    const keepO = OBJS().slice(), info = { refused: {}, put: {}, calls: 0, ms: 0 }; let total = 0;
    for (const pl of PLOTS) {
      S.nb.home = { [pl.id]: { id: 'owl', built: false } }; S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house'); S.objs = keepO.filter(o => !(o.w && o.plot === pl.id)); WILD = null;
      const pc = cells.filter(c => inP(pl, c)); let refused = 0, put = 0;
      for (let pass = 0; pass < 12; pass++) { let any = false;
        for (const c of pc) { const t0 = performance.now(), w = whyNot('oven', c.x, c.y); info.ms += performance.now() - t0; info.calls++;
          if (w === '이웃의 집 자리는 남겨 둬요') refused++; else if (!w) { S.placed.push({ id: 9500 + put++, type: 'oven', x: c.x, y: c.y }); any = true } }
        if (!any) break }
      info.refused[pl.id] = refused; info.put[pl.id] = put; total += refused;
      const hs = nbFindSpot('house', nbSpots(pl.id), o => o.plot == null || o.plot === pl.id);
      if (!hs) throw new Error(tag + ': plot ' + pl.id + ' has no house spot left after ' + put + ' workplaces ' + JSON.stringify(info));
      eq(whyNot('house', hs.x, hs.y, { plot: pl.id }), null, tag + ' plot ' + pl.id + ': the house keeps its own-plot rule');
    }
    if (!total) throw new Error(tag + ': the room rule never refused anything ' + JSON.stringify(info));
    info.msPerCall = +(info.ms / info.calls).toFixed(3); window.__workZoneInfo = info;
  }));
  T('no dead end', () => withObjs(() => {   // design 6.3 / 16.1 on the game's real grid: 5 tables + campfire stay where they are, then each neighbour's workplace goes to its original zone, else an opened plot
    const seed = window.__nbSeed || 1 + Math.floor(Math.random() * 1e6), tag = 'seed ' + seed + ' (window.__nbSeed=' + seed + ')';
    ext(); S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house'); S.tables = []; S.nb = { stay: [], home: {}, nextI: 8, done: false, seen: {}, cut: {} };
    const rm = Math.random; Math.random = mb(seed); try { S.objs = genObjs() } finally { Math.random = rm } WILD = null;
    const rr = mb(seed + 7), keepPed = CH.peddler; CH.peddler = true;
    try {
      const cells = []; for (let i = Math.ceil(-.9 * W / 32); i * 32 / W < .87; i++) for (let j = Math.ceil(.2 * H / 32); j * 32 / H < 1.6; j++) cells.push({ x: i * 32 / W, y: j * 32 / H });
      const near = (cx, cy) => cells.slice().sort((a, b) => Math.hypot(a.x - cx, a.y - cy) - Math.hypot(b.x - cx, b.y - cy));
      const inPlot = (type, c) => PLOTS.some(p => c.x > p.x0 - footOf(type)[0] * .6 && c.x < p.x1 + footOf(type)[0] * .6 && c.y > p.y0 - footOf(type)[1] * .7 && c.y < p.y1 + footOf(type)[1] * .7);
      S.objs = S.objs.filter(o => !(o.w && o.plot == null && o.x > .1 && o.x < .8 && o.y > .3 && o.y < 1)); WILD = null;   // free trees in the hall are cleared
      // campfire first, then 5 tables first fit around a point in the middle of the hall; if the 5th table does not fit, the player would start from another point (up to 10 tries)
      let hc, tries = 0, laid = false;
      while (!laid && tries++ < 10) {
        hc = [.38 + rr() * .14, .6 + rr() * .12]; S.tables = []; S.placed = S.placed.filter(p => p.type !== 'campfire');
        const fc = near(hc[0], hc[1]).find(c => !whyNot('campfire', c.x, c.y)); if (!fc) continue; S.placed.push({ id: 9100, type: 'campfire', x: fc.x, y: fc.y });
        for (let k = 0; k < 5; k++) { const c = near(hc[0], hc[1]).find(c => !whyNot('table', c.x, c.y)); if (!c) break; S.tables.push({ tid: 'c' + k, x: c.x, y: c.y }) }
        laid = S.tables.length === 5 }
      if (!laid) throw new Error(tag + ': campfire + 5 tables do not fit the hall in 10 tries (this is not a workplace dead end)');
      window.__nbHallTries = tries;
      const ZC = { hall: [.45, .65], forest: [.3, .5], beach: [.78, .8] }, where = {}, work = [];
      const bind = id => { const pl = PLOTS.find(p => p.land === NB[id].land && !S.nb.home[p.id]); if (!pl) throw new Error(tag + ': no free ' + NB[id].land + ' plot for ' + id); S.nb.home[pl.id] = { id, built: false }; if (!nbMoveIn(pl.id)) throw new Error(tag + ': no house spot on plot ' + pl.id + ' for ' + id) };
      NB_ORDER.forEach((id, i) => {
        if (id === 'otter') bind(id);   // the otter settles at ★5, before its workplace
        const t = NB[id].work, z = ZC[BLD[t].zone], allow = o => !treeLocked(o);
        let spot = nbFindSpot(t, near(z[0], z[1]).filter(c => zoneAt(c.x, c.y) === BLD[t].zone && !inPlot(t, c)), allow), w = 'zone';
        if (!spot) { spot = nbFindSpot(t, near(z[0], z[1]).filter(c => plotOpen(plotAt(c.x, c.y))), allow); w = 'plot' }
        if (!spot) throw new Error(tag + ': no spot for ' + t + ' (' + id + ', neighbour ' + (i + 1) + ') in its zone or in the ' + Object.keys(S.nb.home).length + ' opened plots; tables ' + S.tables.length + ', standing ' + S.placed.map(p => p.type).join(','));
        S.placed.push({ id: 9200 + i, type: t, x: spot.x, y: spot.y }); where[t] = w + (w === 'plot' ? ' ' + plotAt(spot.x, spot.y) : '');
        if (id !== 'otter') bind(id);
      });
      window.__nbWhere = where;
    } finally { CH.peddler = keepPed }
  }));
  // task 11: neighbours who visibly help run the camp
  T('help', () => {
    ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type));
    S.nb.help = {}; nbHelp('otter', 3, 15); eq(S.nb.help, {}, 'not moved in');
    S.nb.home[plotOf('water')] = { id: 'otter', built: true }; nbHelp('otter', 3, 15); eq(S.nb.help, {}, 'no workplace');
    S.placed.push({ id: 9200, type: 'dryrack', x: 0, y: 0 });
    nbHelp('otter', 3, 15); nbHelp('otter', 1, 5); eq(S.nb.help.otter, { n: 4, coins: 20 });
    eq(nbHelpLines(), ['수달 · 남은 접시 4개 +20 G']);
    S.nb.home[plotOf('flower')] = { id: 'fox', built: true }; S.placed.push({ id: 9201, type: 'stage', x: 0, y: 0 });
    nbHelp('fox', 1); nbHelp('fox', 1); eq(nbHelpLines(), ['수달 · 남은 접시 4개 +20 G', '여우 · 평점 +2']);
  });
  T('spot', () => withObjs(() => {   // final fix wave: wild things removed, so a random tree near the test smithy no longer pushes the neighbour aside (was flaky)
    ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house'); S.objs = OBJS().filter(o => !o.w); WILD = null;
    eq(nbSpot('bear'), null);
    const hill = PLOTS.find(p => p.land === 'hill'); S.nb.home[hill.id] = { id: 'bear', built: true };
    S.placed.push({ id: 9210, type: 'house', x: .1, y: .2, plot: hill.id });
    const atHome = nbSpot('bear'); if (Math.abs(atHome.x - .1) > .08 || Math.abs(atHome.y - .2) > .12) throw new Error('not at the house');
    if (atHome.y <= .2) throw new Error('not on the entrance (front) side of the house');
    S.placed.push({ id: 9211, type: 'smithy', x: .4, y: .6 });
    const atWork = nbSpot('bear'); if (Math.abs(atWork.x - .4) > .08 || Math.abs(atWork.y - .6) > .12) throw new Error('not at the workplace');
    const f = footOf('smithy'); if (Math.abs(atWork.x - .4) < f[0] && Math.abs(atWork.y - .6) < f[1]) throw new Error('inside the workplace footprint');
  }));
  T('help lines + shape', () => {
    ext(); stay(); eq(nbEmpty().help, {}, 'nbEmpty');
    const keep = S.nb; delete S.nb.help; nbInit(); eq(S.nb.help, {}, 'nbInit fills help'); S.nb = keep;
    S.nb.help = { squirrel: { n: 0, coins: 0 }, cat: { n: 3, coins: 0 }, rabbit: { n: 5, coins: 0 }, bear: { n: 2, coins: 0 }, raccoon: { n: 0, coins: 0 }, owl: { n: 1, coins: 0 } };
    eq(nbHelpLines(), ['토끼 · 채집 +5번', '곰 · 도구 2개 벼림', '너구리 · 장을 열었어요', '부엉이 · 늦은 서빙 1번 감점 없음', '고양이 · 2접시 조리 3번', '다람쥐 · 손님 안내']);
    if ('help' in nbWire()) throw new Error('nbWire sends help (final fix S1: it stays per client)');
    const kn = S.nb, kh = S.nb.help; nbTake({ stay: [], home: {}, nextI: 0, help: { fox: { n: 3, coins: 0 }, bogus: { n: 1 }, otter: { n: -5, coins: 1e9 }, owl: 'x' } });
    eq(S.nb.help, kh, 'nbTake keeps the local help'); S.nb = kn;
  });
  T('help fire', () => {
    ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type)); S.nb.help = {};
    const run = () => { let f, i = 0; while ((f = cat.then) && i++ < 9) { cat.then = null; cat.path = null; f() } cat.path = null; cat.then = null };
    // otter: leftover plates at the settlement
    S.nb.home[plotOf('water')] = { id: 'otter', built: true }; S.placed.push({ id: 9220, type: 'dryrack', x: 0, y: 0 });
    S.open = true; S.plates = []; settle(); closeSheet(); eq(S.nb.help, {}, 'no plates, no otter');
    S.open = true; S.plates = [{ dish: 'fish', q: 70 }, { dish: 'fish', q: 70 }, { dish: 'fish', q: 70 }]; settle(); closeSheet(); eq(S.nb.help.otter, { n: 3, coins: 15 });
    // fox: a serve with the stage; owl: a late serve with the lighthouse
    S.nb.home[PLOTS.filter(p => p.land === 'flower')[0].id] = { id: 'fox', built: true }; S.placed.push({ id: 9221, type: 'stage', x: 0, y: 0 });
    if (!S.tables.length) S.tables = [{ x: .4, y: .7, tid: 't0' }];
    const serve = wait => { const t = S.tables[0], g = { state: 'sit', table: 0, wait, wait0: 30, dish: 'fish', nb: null, x: t.x, y: t.y }; guests = [g]; S.plates = [{ dish: 'fish', q: 70 }]; S.open = true; panel = null; cat.path = null; serveGuest(g); run(); guests = [] };
    serve(20); eq(S.nb.help.fox, { n: 1, coins: 0 }); eq(S.nb.help.owl, undefined, 'not late');
    serve(1); eq(S.nb.help.owl, undefined, 'late but no owl');
    S.nb.home[plotOf('wood')] = { id: 'owl', built: true }; S.placed.push({ id: 9222, type: 'lighthouse', x: 0, y: 0 });
    serve(20); eq(S.nb.help.owl, undefined, 'owl: not late'); serve(1); eq(S.nb.help.owl, { n: 1, coins: 0 }); eq(S.nb.help.fox.n, 4);
    // next day: emptied (no rabbit or raccoon yet)
    S.open = false; nextDay(); eq(S.nb.help, {}, 'nextDay empties');
    // rabbit: the well raises every herb / carrot / mushroom spot at the morning
    S.nb.home[PLOTS.filter(p => p.land === 'flower')[1].id] = { id: 'rabbit', built: true }; S.placed.push({ id: 9223, type: 'well', x: 0, y: 0 });
    const want = Object.keys(NODE_MAX).filter(k => WELL_NODES.includes(k) && NODE_MAX[k] > 0).length + S.placed.filter(p => BLD[p.type] && WELL_NODES.includes(BLD[p.type].node) && BMAX[BLD[p.type].node] > 0).length;
    nextDay(); eq(S.nb.help.rabbit, { n: want, coins: 0 });
    // raccoon: only on a morning the peddler came because of the dock (odd days; even days it comes anyway)
    const hadPed = CH.peddler; CH.peddler = false;
    try {
      S.nb.home[PLOTS.filter(p => p.land === 'water')[1].id] = { id: 'raccoon', built: true }; S.placed.push({ id: 9224, type: 'dock', x: 0, y: 0 });
      S.day = 1; nextDay(); eq(S.nb.help.raccoon, undefined, 'even day: the peddler comes anyway');
      nextDay(); eq(S.nb.help.raccoon, { n: 0, coins: 0 }, 'odd day');
    } finally { CH.peddler = hadPed }
    // bear: a tool bought at the raised durability
    S.nb.home[plotOf('hill')] = { id: 'bear', built: true }; S.placed.push({ id: 9225, type: 'smithy', x: 0, y: 0 });
    const tk = Object.keys(TOOLS)[0]; S.tools[tk] = 0; S.coins = 9999; S.open = false; eq(buyTool(tk), true); eq(S.nb.help.bear, { n: 1, coins: 0 });
    // squirrel: the night starts with the sign
    S.nb.home[PLOTS.filter(p => p.land === 'wood')[1].id] = { id: 'squirrel', built: true }; S.placed.push({ id: 9226, type: 'sign', x: 0, y: 0 });
    nbHelp('squirrel'); eq(S.nb.help.squirrel, { n: 0, coins: 0 });
  });
  T('house front clear', () => withObjs(() => {   // fix round 1: a built or moved house clears the trees that would hide its neighbour (own plot + free trees only); the band is written out here on its own
    ext(); stay(); const sd = window.__nbSeed || 1 + Math.floor(Math.random() * 1e6), rm = Math.random; Math.random = mb(sd); try { S.objs = genObjs() } finally { Math.random = rm } WILD = null;
    const tag = 'seed ' + sd + ' (window.__nbSeed=' + sd + ')', O = OBJS(), perPlot = () => { const c = {}; for (const o of OBJS()) if (o.w) { const k = o.plot == null ? 'free' : o.plot; c[k] = (c[k] || 0) + 1 } return c };
    const hid = (o, s) => { const sc = o.s || 1, r = (SPR[o.k] ? SPR[o.k].r : .03) * sc;   // on the spot (the footprint check of nbFree) or a tree up to .16 in front of it (nearer the camera)
      return !!o.w && (!!r && Math.abs(o.x - s.x) < r * .6 + .02 && Math.abs(o.y - .02 - s.y) < .045 || /^(tree|sakura)/.test(o.k) && o.y > s.y && o.y - s.y < .16 && Math.abs(o.x - s.x) < .05 * sc + .02) };
    const bandOf = id => { const s = nbSpot(id); return s ? O.filter(o => hid(o, s)) : null };
    const ids = {}; PLOTS.forEach((pl, i) => { const land = pl.land, id = NB_ORDER.find(n => NB[n].land === land && !Object.values(ids).includes(n)); if (id) ids[pl.id] = id });
    const cut0 = JSON.stringify(S.nb.cut), removed = {}, rows = [], ko = nbClearFront; let clr;
    nbClearFront = function (h) { clr = ko(h); return clr };
    try {
      for (const pid of Object.keys(ids)) {
        S.nb.home[pid] = { id: ids[pid], built: false }; const before = perPlot(), nb0 = O.length; clr = 0;
        if (!nbMoveIn(+pid)) { rows.push(pid + ':no spot'); continue }
        const after = perPlot(), id = ids[pid]; removed[pid] = clr;
        for (const k in before) if (k !== 'free' && k != pid && after[k] !== before[k]) throw new Error(tag + ': house of plot ' + pid + ' changed the trees of plot ' + k + ' ' + before[k] + ' -> ' + after[k]);
        const sp = nbSpot(id), band = bandOf(id);
        if (!sp) throw new Error(tag + ': ' + id + ' has no spot'); if (band.length) throw new Error(tag + ': ' + id + ' (plot ' + pid + ') still has ' + band.length + ' tree(s) on or in front of its spot ' + JSON.stringify(band.map(o => [o.k, +o.x.toFixed(3), +o.y.toFixed(3), o.plot])));
        rows.push(pid + ':' + clr);
      }
      eq(JSON.stringify(S.nb.cut), cut0, 'the clearing is not a cut: S.nb.cut unchanged');
      // a house moved inside its plot: the new front band is cleared too
      let moved = 0;   // the first plot that has a second house spot
      for (const pid of Object.keys(ids)) { const h = S.placed.find(p => p.type === 'house' && p.plot == pid); if (!h || moved) continue;
        const c = nbSpots(+pid).filter(q => Math.hypot(q.x - h.x, q.y - h.y) > .08).sort((a, b) => Math.hypot(a.x - h.x, a.y - h.y) - Math.hypot(b.x - h.x, b.y - h.y)), hi = S.placed.indexOf(h);
        S.placed.splice(hi, 1); S.nb.home[pid].built = false; let r; try { r = nbFindSpot('house', c, o => o.plot == null || o.plot == pid) } finally { S.placed.splice(hi, 0, h); S.nb.home[pid].built = true }   // the house itself must not block its new spot (the rules allow one house per bound plot)
        if (!r) continue; moved = 1; h.x = r.x; h.y = r.y; clr = 0; nbClearFront(h); const band = bandOf(ids[pid]); if (band.length) throw new Error(tag + ': moved house of plot ' + pid + ' still has ' + band.length + ' tree(s) in front'); rows.push('moved ' + pid + ':' + clr) }
      if (!moved) throw new Error(tag + ': no plot had a second house spot to move to');
      window.__frontClear = rows;
    } finally { nbClearFront = ko }
  }));
  // ---- task 12: the first neighbour before the ending ----
  const sceneBtn = () => sheet.querySelector('[data-nbfirst]');
  const part1 = () => { ext(); S.ext = false; S.ended = false; S.star = 4; S.open = false; closeSheet(); stay('otter'); S.nb.nextI = 1; S.nb.firstSeen = false; endingGate = false };
  T('first scene', () => {
    part1(); let went = 0; nbFirst(); nbFirstScene(() => went++);
    if (sheet.hidden) throw new Error('scene not shown');
    if (!sheet.textContent.includes('이웃 1 / 8') || !sheet.textContent.includes('환영 잔치 열기')) throw new Error('scene text');
    if (!sheet.textContent.includes('수달이 이 섬에 닻을 내리기로 했어요') || !sheet.textContent.includes('숲 아래 집터가 일곱 곳 더 있어요. 여행자를 맞아 이웃을 늘려 가요.')) throw new Error('scene sentences');
    eq(S.nb.firstSeen, true); eq(sheet.querySelectorAll('.nbmap .nb-shut').length, 7, 'seven closed'); eq(sheet.querySelectorAll('.nbmap .nb-bound').length, 1, 'one bound');
    eq(sheet.querySelectorAll('.nbmap button').length, 0, 'cells are not tappable');
    eq(sheet.querySelector('.nbmap .nb-bound').textContent.includes('수달'), true);
    eq(sheet.querySelectorAll('[data-x]').length, 0, 'no other way out');
    sceneBtn().click(); eq(went, 1); closeSheet();
  });
  T('first scene: claim flow', () => {
    part1(); claim();
    eq(S.ended, true); eq(!sheet.hidden && !!sceneBtn(), true, 'scene first'); eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), false);
    sceneBtn().click(); eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), true, 'then the ending');
    eq(sheet.textContent.includes(' 수달과 함께 맞는 첫 잔치예요.'), true, 'otter sentence'); eq(sheet.textContent.includes('닻을 내리기'), false, 'old sentence gone');
    eq(!!sheet.querySelector('[data-end]'), true); closeSheet();
  });
  T('first scene: cheat ending, once per camp', () => {
    part1(); S.star = 5; eq(typeof CHEAT.ending(), 'string'); eq(!!sceneBtn(), true, 'cheat shows the scene'); sceneBtn().click();
    eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), true); closeSheet();
    S.ext = false; CHEAT.ending(); eq(!!sceneBtn(), false, 'second time: ending only'); eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), true); closeSheet();
  });
  T('first scene: not when untrue', () => {
    part1(); S.nb.stay = []; S.nb.nextI = 1; for (const p of PLOTS.filter(p => p.land === 'water')) S.nb.home[p.id] = { id: 'bear', built: false };
    claim(); eq(!!sceneBtn(), false, 'otter could not be bound: ending only'); eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), true); eq(S.nb.firstSeen, false); closeSheet();
    part1(); S.nb.home = { 1: { id: 'otter', built: false }, 3: { id: 'rabbit', built: false } }; S.nb.stay = []; claim(); eq(!!sceneBtn(), false, 'two neighbours: not 1 / 8'); closeSheet();
    part1(); S.nb.firstSeen = true; claim(); eq(!!sceneBtn(), false, 'already seen'); closeSheet();
  });
  T('first scene: state shape and old saves', () => {
    eq(freshV2().nb.firstSeen, false); eq(nbEmpty().firstSeen, false);
    S.ext = false; S.ended = false; delete S.nb; nbInit(); eq(S.nb.firstSeen, false, 'part 1 save');
    S.ext = true; delete S.nb; S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house'); nbInit(); eq(S.nb.firstSeen, true, 'expansion save without nb');
    S.ext = false; S.ended = true; S.nb = { stay: [], home: {}, nextI: 1, done: false }; nbInit(); eq(S.nb.firstSeen, true, 'ended save, partial nb');
    S.ext = true; S.nb = { stay: [], home: {}, nextI: 1, done: false }; nbInit(); eq(S.nb.firstSeen, true, 'expansion save, partial nb');
    const rt = JSON.parse(JSON.stringify(S)); eq(rt.nb.firstSeen, true, 'survives save/load');
  });
  T('first scene: multi keeps firstSeen local', () => {
    S.nb = nbEmpty(); S.nb.firstSeen = true; eq('firstSeen' in nbWire(), false, 'not on the wire');
    const w = { stay: [], home: {}, nextI: 1, done: false, cut: {}, help: {} };
    S.nb.firstSeen = true; nbTake(w); eq(S.nb.firstSeen, true, 'friend keeps own true');
    S.nb.firstSeen = false; nbTake(w); eq(S.nb.firstSeen, false, 'friend keeps own false');
  });
  T('first scene: scene closed or page reloaded', () => {
    part1(); claim(); eq(!!sceneBtn(), true); closeSheet();            // closed by some other control: the ending still comes
    endGate(); eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), true, 'ending after a closed scene'); closeSheet();
    endGate(); eq(S.ext, true, 'after the ending window has been shown the expansion begins'); S.ext = false;
    part1(); S.ended = true; S.nb.firstSeen = true; S.nb.home = { 1: { id: 'otter', built: false } }; S.nb.stay = []; // a save made while the scene was up, loaded in a new page
    applyState(JSON.parse(JSON.stringify(S))); closeSheet(); endGate();
    eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), true, 'ending plays after a reload'); eq(!!sceneBtn(), false, 'scene does not return'); eq(S.ext, false);
    closeSheet(); endGate(); eq(S.ext, true, 'then the expansion');
  });
  // ---- final fix wave ----
  const W1 = PLOTS.find(p => p.land === 'water').id;
  T('final M1: part 1 never settles', () => {
    part1(); S.nb.stay[0].dish = NB.otter.need; while (S.tables.length < 2) S.tables.push({ x: .615, y: .64 });
    eq(nbSlot('otter').ready, true, 'slots full');
    eq(nbCanSettle('otter', W1), '★5를 받으면 수달이 집터에 묶여요'); eq(nbSettle('otter', W1), false, 'nbSettle refused'); eq(!!S.nb.home[W1], false, 'not bound');
    eq(nbNext('otter').label, '★5를 받으면 집터가 열려요');
    nbBook(0); eq(sheet.querySelectorAll('.nbmap .nb-pick').length, 0, 'no selectable cell'); closeSheet();
    S.nb.stay = []; nbBook(0); eq(sheet.textContent.includes('엔딩 뒤에 여행자가 찾아와요'), true, 'empty tent, part 1'); eq(sheet.textContent.includes('아침에 묵으러'), false, 'no morning promise'); closeSheet();
    S.nb.stay = [{ id: 'otter', dish: NB.otter.need }]; eq(nbFirst(), true, 'nbFirst still binds'); eq(S.nb.home[W1], { id: 'otter', built: false });
    // the expansion still offers the plot
    ext(); S.nb = { stay: [{ id: 'otter', dish: NB.otter.need }], home: {}, nextI: 1, done: false }; S.placed.push({ id: 9301, type: 'dryrack', x: 0, y: 0 });
    eq(nbCanSettle('otter', W1), null, 'expansion'); nbBook(0); eq(sheet.querySelectorAll('.nbmap .nb-pick').length > 0, true, 'selectable in the expansion'); closeSheet();
  });
  T('final M2: multi owner binds the otter when the friend took the star', () => netSim(sent => {
    asOwner(); part1(); S.star = 5; S.ended = true; cat.path = null; closeSheet();
    endGate(); eq(S.nb.home[W1], { id: 'otter', built: false }, 'bound'); eq(S.nb.stay.some(s => s.id === 'otter'), false, 'left the tent'); eq(S.ext, true, 'expanded');
    eq(!!nbTask(), true, 'task bar has a task'); eq(toast.t.includes('아래 할 일'), true, 'line points at the bar');
    NET.peers.clear(); asFriend(); part1(); S.star = 5; S.ended = true; closeSheet(); endGate(); eq(Object.keys(S.nb.home).length, 0, 'the friend does not bind'); closeSheet();
  }));
  T('final M2: single ended save without the expansion', () => {
    part1(); S.star = 5; S.ended = true; S.nb.firstSeen = false; cat.path = null; closeSheet();
    endGate(); eq(S.nb.home[W1], { id: 'otter', built: false }, 'bound'); eq(!!sceneBtn(), true, 'scene first'); eq(S.ext, false); closeSheet();
    part1(); S.star = 5; S.ended = true; S.nb.firstSeen = true; applyState(JSON.parse(JSON.stringify(S))); cat.path = null; closeSheet();
    endGate(); eq(S.nb.home[W1], { id: 'otter', built: false }, 'bound after load'); eq(!!sceneBtn(), false, 'no scene'); eq(sheet.textContent.includes('별 다섯 캠핑장의 밤'), true, 'ending'); closeSheet(); endingGate = false;
  });
  T('final M2: expand line without a task bar', () => { ext(); S.ext = false; S.nb = nbEmpty(); expand(); eq(nbTask(), null); eq(toast.t.includes('아래 할 일'), false, toast.t) });
  T('final M3: zone refusal names opened plots', () => {
    const kb = CH.bany; CH.bany = false;
    try { ext(); stay(); const hill = PLOTS.find(p => p.land === 'hill'), cx = (hill.x0 + hill.x1) / 2, cy = (hill.y0 + hill.y1) / 2;
      const a = whyNot('oven', cx, cy), b = whyNot('campfire', cx, cy);
      eq(a, '야외 화덕은(는) 홀이나 열린 집터에만 지을 수 있어요'); eq(b, '모닥불 광장은(는) 홀에만 지을 수 있어요');
    } finally { CH.bany = kb }
  });
  T('final S1: help stays per client', () => {
    ext(); stay(); S.nb.help = { fox: { n: 2, coins: 0 } }; eq('help' in nbWire(), false, 'not on the wire');
    nbTake({ stay: [], home: {}, nextI: 0, help: { owl: { n: 9, coins: 0 } } }); eq(S.nb.help, { fox: { n: 2, coins: 0 } }, 'local help kept');
  });
  T('final S2: book pill counts bound neighbours', () => {
    ext(); stay(); S.nb.home = { 1: { id: 'otter', built: false } }; nbBook(); eq(sheet.querySelector('.nbpill').textContent, '이웃 1 / 8 · 입주 0'); closeSheet(); eq(nbCount(), 0, 'built count unchanged');
  });
  T('final S6: wording', () => {
    ext(); stay(); S.placed = S.placed.filter(p => p.type !== 'dock' && p.type !== 'dryrack' && p.type !== 'house'); S.placed.push({ id: 9311, type: 'dock', x: .7, y: .5 });
    peddlerSheetV2(); eq(sheet.textContent.includes('너구리가 살면 매일 와요'), true, 'peddler'); eq(sheet.textContent.includes('선착장을 지으면'), false); closeSheet();
    const rack = { id: 9312, type: 'dryrack', x: 0, y: .5 }; S.placed.push(rack); sel = rack; removeSheet(); eq(sheet.textContent.includes('효과('), false, 'effect off: no line'); closeSheet();
    S.nb.home = { 1: { id: 'otter', built: true } }; sel = rack; removeSheet(); eq(sheet.textContent.includes('효과(마감 때 남은 접시를 하나당 5 G에 넘겨요)가 바로 사라져요'), true, 'effect on'); eq(sheet.textContent.includes('살면'), false); closeSheet();
    S.nb.home = { 1: { id: 'otter', built: false } }; S.tut = TUT.length; S.builds.workshop = true; buildSheet('fac'); const row = [...sheet.querySelectorAll('.row')].find(r => r.querySelector('[data-new="house"]'));
    eq(!!row && row.textContent.includes('· 이웃의 집터'), true, 'house row'); closeSheet(); sel = null;
  });
  T('final S7: old save marks house and workplaces seen', () => {
    S.seen = {}; nbFix(); eq(['house'].concat(NB_ORDER.map(id => NB[id].work)).filter(k => !S.seen[k]), []);
  });
  T('final S9: first character in small portraits', () => {
    ext(); stay('squirrel', 'raccoon'); S.open = true; closeSheet(); const kp = panel; panel = null; nbChipKey = '';
    try { nbChips(); eq([...nbChipsEl.querySelectorAll('.nbface')].map(e => e.textContent), ['다', '너']) } finally { S.open = false; panel = kp; nbChips() }
    nbWorkSheet({ id: 9321, type: 'sign', x: 0, y: .5 }, 'squirrel'); eq(sheet.querySelector('.nbface.sm').textContent, '다'); closeSheet(); sel = null;
  });
  return fail;
};
