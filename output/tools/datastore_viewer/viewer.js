// HealingForest DataStore viewer. Formats: FMServer.lua (campKeys, rec.*, lookKey) and FMRules.lua (SavePack / SaveJoin).
'use strict';
const N = {
  item: { fish: '생선', clam: '조개', herb: '허브', carrot: '당근', mush: '버섯', rice: '쌀', wood: '나무', stone: '돌' },
  dish: { fish: '허브 생선구이', soup: '조개 수프', carrot: '허브 당근구이', skewer: '버섯꼬치', rice: '버섯 솥밥' },
  tool: { spear: '작살', axe: '도끼', pick: '곡괭이' },
  bld: { workshop: '목공소', herbbed: '허브 화단', garden: '텃밭', clambed: '조개밭', pier: '어장', mushlog: '버섯 원목', woodshed: '장작 헛간', quarry: '돌무더기 터', campfire: '모닥불 광장', bench: '대기 의자', sign: '메뉴 간판', oven: '야외 화덕', stage: '작은 무대', bigfire: '캠프파이어 큰 광장', tent: '해변 요트', deck: '전망 데크', dock: '쿠키 왜건', lighthouse: '등대', smithy: '대장간', well: '우물', dryrack: '건조대' },
  dec: { path: '흙길', stonepath: '돌길', grass: '낙엽 더미', flowers: '꽃밭', sand: '모래길', lantern: '등불', pot: '음료 상자', fence: '울타리', flags: '깃발 줄', woodpile: '장작더미', glowmush: '석유난로', hammock: '해먹', starlamp: '황동 랜턴', streetlight: '둥근 가로등', swing: '나무 그네', lights: '줄전구', fountain: '작은 분수', chime: '풍경', stonelamp: '석등', mobile: '조개 모빌', rug: '이국 양탄자', rainbow: '무지개 깃발', camp_cherry: '벚나무(보석)', camp_bush: '꽃덤불(보석)', camp_rocks: '바위 장식(보석)' },
  boost: { tip: '향신료', wait: '따뜻한 차', gap: '홍보 전단', shift: '축제 등불', rep: '미식가 초대장' },
  ped: { rice: '쌀 한 자루', food: '오늘의 재료', veg: '오늘의 채소', woodp: '나무 묶음', stonep: '돌 묶음', whet: '숫돌', sturdy: '튼튼한 도구', fert: '비료', basket: '큰 바구니', spice: '향신료', tea: '따뜻한 차', flyer: '홍보 전단', flantern: '축제 등불', invite: '미식가 초대장' },
  cats: ['하양', '크림', '치즈', '고등어', '복숭아', '회색', '삼색', '까망', '턱시도', '은빛'],
  look: { '03': '기본', '04': '신남', '06': '활짝', '08': '찡긋', '11': '냥', '13': '반함', '14': '해맑음', '15': '메롱', '20': '새침', '22': '장난', hat_hiking: '등산 모자', hat_straw: '밀짚모자', hat_chef: '셰프 모자', hat_beanie: '털모자', hat_butterfly: '나비 장식', hat_flower: '꽃 장식', hat_mushroom: '버섯 장식', glasses_red: '빨간 안경', glasses_round: '동그란 안경', glasses_sun: '선글라스', glasses_heart: '하트 안경', cloth_apron_basic: '기본 앞치마', cloth_apron: '앞치마', cloth_scarf: '스카프', cloth_vest: '조끼', body_bag: '빵 가방', bag_backpack: '캠핑 배낭', tool_pan: '프라이팬', tool_spade: '삽', tool_baton: '나무 방망이', tool_whirligig: '바람개비', tool_fish: '말린 생선', tool_meat: '고기' }
};
const own = (o, k) => o && Object.prototype.hasOwnProperty.call(o, k);
const nm = (map, k) => own(map, k) ? map[k] : String(k);
const esc = s => String(s).replace(/[&<>"']/g, c => '&#' + c.charCodeAt(0) + ';');
const isObj = v => v !== null && typeof v === 'object' && !Array.isArray(v);
const tryJson = s => { try { return JSON.parse(s); } catch (e) { return undefined; } };
const bytesOf = s => new TextEncoder().encode(s);

/* ---- formats ---- */
const KEY = /^(?:c_[\w-]+|(?:rec|set|look|owner|restaurant|player)_[\w-]+)$/;
// the same checksum as FMRules sumOf: over UTF-8 bytes
function sumOf(b) { let s = 0; for (const x of b) s = (s * 31 + x) % 2147483647; return s; }
function parseHead(v) { const m = /^2\|(\d+)\|(\d+)\|(\d+)\|(\d+)$/.exec(v); return m && { slot: +m[1], n: +m[2], bytes: +m[3], sum: +m[4] }; }
function parseRec(v) { const m = /^1\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|(\d+)\|([^|]+)$/.exec(v); return m && { best: +m[1], day: +m[2], star: +m[3], past: +m[4], now: +m[5], ends: +m[6], fin: +m[7], camp: m[8] }; }
function parseSet(v) { const m = /^(\d{1,3})\|(\d{1,3})$/.exec(v); return m && +m[1] <= 100 && +m[2] <= 100 && { bgm: +m[1], sfx: +m[2] }; }
function parseLook(v) { return /^\d\|[|\w-]*$/.test(v) && v.length < 120 && v.split('|').length <= 9 ? v.split('|') : null; }
const isCamp = o => isObj(o) && o.v === 2 && isObj(o.inv) && 'day' in o;
function joinCheck(h, parts) {
  for (let i = 1; i <= h.n; i++) if (typeof parts[i] !== 'string') return { why: i + '번 조각이 없습니다 (전체 ' + h.n + '개)' };
  let text = ''; for (let i = 1; i <= h.n; i++) text += parts[i];
  const b = bytesOf(text);
  if (text.includes('�')) return { text, why: '글자가 깨져 있습니다(�). UTF-8이 아닌 파일이거나, 조각 경계에서 한글이 잘렸습니다' };
  if (b.length !== h.bytes) return { text, why: '길이가 다릅니다: 머리값은 ' + h.bytes + '바이트, 실제는 ' + b.length + '바이트. 붙여넣다 잘렸거나 빈칸이 바뀌었을 수 있습니다' };
  if (!h.bytes) return { text, why: '내용이 비어 있습니다' };
  if (sumOf(b) !== h.sum) return { text, why: '검사값이 다릅니다. 내용이 바뀌었거나 다른 시점의 조각이 섞였습니다' };
  return { text, ok: true };
}

/* ---- input: JSON, CSV, "key value" lines, or bare values ---- */
// A cell is a JSON string literal when the exporter quoted it; a camp piece that merely starts with a quote does not parse.
function unquote(v) { if (/^".*"$/s.test(v)) { const j = tryJson(v); if (typeof j === 'string') return j; } return v; }
function parseCsv(t, sep) {
  const rows = []; let row = [], f = '', q = false;
  for (let i = 0; i < t.length; i++) {
    const c = t[i];
    if (q) { if (c === '"') { if (t[i + 1] === '"') { f += '"'; i++; } else q = false; } else f += c; }
    else if (c === '"' && f === '') q = true;
    else if (c === sep) { row.push(f); f = ''; }
    else if (c === '\n') { row.push(f); rows.push(row); row = []; f = ''; }
    else f += c;
  }
  row.push(f); rows.push(row); return rows;
}
const KEYCOL = ['key', 'entrykey', 'entry_key', 'entry key', '키'], VALCOL = ['value', 'data', 'payload', 'content', '값'];
const colOf = (names, set) => names.find(n => set.includes(String(n).trim().toLowerCase()));
function readInput(text, fileName) {
  const list = [], bare = [];
  const add = (k, v) => { if (v !== null && v !== undefined) list.push([k, typeof v === 'string' ? unquote(v) : v]); };
  const walk = v => {
    if (typeof v === 'string') { bare.push(v); return; }
    if (Array.isArray(v)) { v.forEach(walk); return; }
    if (!isObj(v)) return;
    if (isCamp(v) || v.recordType) { bare.push(v); return; }
    const ks = Object.keys(v), kc = colOf(ks, KEYCOL), vc = colOf(ks, VALCOL);
    if (kc && vc && KEY.test(v[kc])) { add(v[kc], v[vc]); return; }
    for (const k of ks) { if (KEY.test(k)) { const x = v[k], c = isObj(x) && colOf(Object.keys(x), VALCOL); add(k, c ? x[c] : x); } else if (typeof v[k] === 'object') walk(v[k]); }
  };
  const t = text.replace(/^﻿/, '').replace(/\r\n?/g, '\n');
  const base = (fileName || '').replace(/\.[^.]+$/, '');
  if (KEY.test(base)) { const raw = t.replace(/\n+$/, ''); add(base, raw); return { list, bare }; }
  const j = tryJson(t);
  if (j !== undefined && (typeof j === 'object' || typeof j === 'string')) { walk(j); return { list, bare }; }
  for (const sep of [',', '\t']) {
    const rows = parseCsv(t, sep), head = rows[0] || [];
    const kc = head.findIndex(x => KEYCOL.includes(x.trim().toLowerCase())), vc = head.findIndex(x => VALCOL.includes(x.trim().toLowerCase()));
    if (kc >= 0 && vc >= 0) { rows.slice(1).forEach(r => { if (KEY.test((r[kc] || '').trim())) add(r[kc].trim(), r[vc]); }); return { list, bare }; }
  }
  let cur = null;
  for (const line of t.split('\n')) {
    const m = /^\s*"?([A-Za-z]+_[\w-]+)"?(?:[ ]*(?:\t|=|:|,)[ ]?| +|$)([\s\S]*)$/.exec(line);
    if (m && KEY.test(m[1])) {
      // a pasted table row may carry more columns (dates, versions): the value is the first cell after the key
      cur = [m[1], m[2].split('\t')[0]]; list.push(cur);
    } else if (line.trim() !== '') { if (cur && cur[1] === '') cur[1] = line; else bare.push(line); }
  }
  list.forEach(e => e[1] = unquote(e[1]));
  return { list, bare };
}

/* ---- drawing ---- */
const ICON = { fish: '🐟', clam: '🐚', herb: '🌿', carrot: '🥕', mush: '🍄', rice: '🍚', wood: '🪵', stone: '🪨', soup: '🍲', skewer: '🍢', spear: '🔱', axe: '🪓', pick: '⛏️' };
const DISHICON = { fish: '🍳', soup: '🍲', carrot: '🥕', skewer: '🍢', rice: '🍚' };
const CATCOL = ['#f2f2ee', '#d8c4a2', '#df9a62', '#9a8664', '#ead6d2', '#d4c6c4', '#d9874a', '#444040', '#2e2430', '#e6f2f2'];
const num = v => typeof v === 'number' ? v.toLocaleString('ko-KR') : v;
const kv = (k, v) => '<div class="kv"><span>' + esc(k) + '</span><b>' + esc(num(v)) + '</b></div>';
const grid = a => '<div class="grid">' + a.map(x => kv(x[0], x[1])).join('') + '</div>';
const facts = a => '<dl class="facts">' + a.map(x => '<div><dt>' + esc(x[0]) + '</dt><dd>' + esc(num(x[1])) + '</dd></div>').join('') + '</dl>';
const chips = a => '<div class="chips">' + a.map(([i, n, v]) => '<div class="chip' + (v ? '' : ' zero') + '"><i aria-hidden="true">' + (i || '•') + '</i><span>' + esc(n) + '</span><b>' + esc(num(v)) + '</b></div>').join('') + '</div>';
const table = (h, rows) => rows.length ? '<div class="sc"><table><thead><tr>' + h.map(x => '<th>' + esc(x) + '</th>').join('') + '</tr></thead><tbody>' + rows.map(r => '<tr>' + r.map(x => '<td>' + esc(x) + '</td>').join('') + '</tr>').join('') + '</tbody></table></div>' : '<p class="mut">없음</p>';
const msg = (c, s) => '<div class="msg ' + c + '"><b>' + (c === 'ok' ? '✓ 정상' : c === 'warn' ? '! 주의' : '✕ 문제') + '</b><span>' + esc(s) + '</span></div>';
const raw = (title, v) => '<details><summary>' + esc(title) + '</summary><pre tabindex="0">' + esc(typeof v === 'string' ? v : JSON.stringify(v, null, 2)) + '</pre></details>';
const card = (title, body) => '<section class="card"><div class="body"><h2>' + esc(title) + '</h2>' + body + '</div></section>';
const tabs = (list, cls) => '<div class="tabs ' + (cls || '') + '"><div class="bar" role="tablist">' + list.map((x, i) => '<button role="tab" aria-selected="' + (i === 0) + '" tabindex="' + (i ? -1 : 0) + '">' + esc(x[0]) + '</button>').join('') + '</div>' + list.map((x, i) => '<div class="panel" role="tabpanel"' + (i ? ' hidden' : '') + '>' + x[1] + '</div>').join('') + '</div>';
const meter = (v, max) => '<span class="meter"><i style="width:' + Math.max(0, Math.min(100, 100 * v / max || 0)) + '%"></i></span>';
const yes = v => v ? '예' : '아니요';
const listOf = v => Array.isArray(v) ? v : isObj(v) ? Object.values(v) : [];   // Lua's empty table becomes {} in JSON
const ent = v => isObj(v) ? Object.entries(v) : Array.isArray(v) ? v.map((x, i) => [i + 1, x]) : [];
const ordered = (v, names) => { const o = isObj(v) ? v : {}; return [...new Set([...Object.keys(names), ...Object.keys(o)])].filter(k => own(o, k)).map(k => [k, o[k]]); };
function madeAt(id) {
  if (id === '-') return '아직 없음'; if (id === 'old') return '기록 기능 이전 저장';
  const m = /^(\d{9,11})_\d+$/.exec(id || ''); return m ? new Date(+m[1] * 1000).toLocaleString('ko-KR') : '알 수 없음';
}
function catSvg(c) {
  const f = CATCOL[c] || '#df9a62', dark = c === 7 || c === 8, e = dark ? '#ffe9a8' : '#2b2a26';
  return '<svg class="cat" viewBox="0 0 64 64" aria-hidden="true"><path d="M12 30 14 8l14 10h8L50 8l2 22c3 18-9 27-20 27S9 48 12 30Z" fill="' + f + '" stroke="#5b4634" stroke-width="2.5" stroke-linejoin="round"/><circle cx="24" cy="34" r="3.2" fill="' + e + '"/><circle cx="40" cy="34" r="3.2" fill="' + e + '"/><path d="M29 41q3 4 6 0M12 40h-7M52 40h7" fill="none" stroke="' + e + '" stroke-width="2" stroke-linecap="round"/><ellipse cx="32" cy="39" rx="2.6" ry="1.8" fill="#e58b8b"/></svg>';
}
function lookHtml(f) {
  const slot = i => f[i] === undefined || f[i] === '' ? (i === 4 ? '기본 앞치마(기본값)' : i === 1 ? '기본(기본값)' : '없음') : f[i] === '-' ? (i === 1 ? '기본' : '없음') : nm(N.look, f[i]);
  return '<div class="lookrow">' + catSvg(+f[0]) + facts([['털 색', N.cats[+f[0]] || f[0]], ['표정', slot(1)], ['모자', slot(2)], ['안경', slot(3)], ['옷', slot(4)], ['가방', slot(5)], ['도구', slot(6)]]) + '</div>';
}
const setHtml = p => '<div class="bars">' + [['🎵 배경음', p.bgm], ['🔔 효과음', p.sfx]].map(x => '<div><span>' + x[0] + '</span>' + meter(x[1], 100) + '<b>' + x[1] + '%</b></div>').join('') + '</div>';
// the camp from above, in the land's own units (FMRules V.bounds, V.zones.beachX); y is 720/1280 as long as x
function mapHtml(S) {
  const X0 = -1.07, X1 = .88, Y0 = -.09, Y1 = 1.84, sx = x => ((x - X0) * 400).toFixed(1), sy = y => ((y - Y0) * 225).toFixed(1);
  const W = (X1 - X0) * 400, H = (Y1 - Y0) * 225, bx = sx(.68); let g = '';
  const at = p => isObj(p) && Number.isFinite(+p.x) && Number.isFinite(+p.y);
  const ps = listOf(S.placed).filter(at);
  for (const p of ps) if (!own(N.bld, p.type)) g += '<circle class="m-dec" cx="' + sx(p.x) + '" cy="' + sy(p.y) + '" r="4"><title>' + esc(nm(N.dec, p.type)) + '</title></circle>';
  for (const p of ps) if (own(N.bld, p.type)) g += '<rect class="m-bld" x="' + (sx(p.x) - 11) + '" y="' + (sy(p.y) - 9) + '" width="22" height="18" rx="4"><title>' + esc(nm(N.bld, p.type)) + '</title></rect>';
  listOf(S.tables).filter(at).forEach((t, i) => { g += '<circle class="m-tab" cx="' + sx(t.x) + '" cy="' + sy(t.y) + '" r="8"><title>테이블 ' + (i + 1) + '</title></circle>'; });
  return '<div class="map"><svg viewBox="0 0 ' + W + ' ' + H + '" role="img" aria-label="캠핑장 배치도"><rect class="m-land" width="' + W + '" height="' + H + '"/><rect class="m-sand" x="' + bx + '" width="' + (W - bx) + '" height="' + H + '"/>' + g + '</svg><p class="legend"><span class="l-bld">건물</span><span class="l-tab">테이블</span><span class="l-dec">꾸미기</span><span class="l-sand">해변</span></p></div>';
}
function campHtml(S) {
  const done = S.gm === 'multi' ? 7 : 10;
  const state = S.settle && isObj(S.settle) ? '정산 화면' : S.closing ? '영업 마감 중' : S.open ? '밤 영업 중' : '낮';
  let h = '';
  if (S.cheated || S.cheat) h += msg('warn', '치트를 쓴 캠핑장입니다. 개인 기록과 랭킹에 반영되지 않습니다.');
  const on = ent(S.boost).filter(x => x[1] === S.day).map(x => nm(N.boost, x[0])); if (S.basket === S.day) on.push('큰 바구니');
  const home = '<div class="hero">' + [['🗓️', '일차', S.day], ['🪙', '골드', S.coins], ['⭐', '별 등급', S.star], ['💛', '평점', S.rep]].map(x => '<div><i aria-hidden="true">' + x[0] + '</i><span>' + x[1] + '</span><b>' + esc(num(x[2])) + '</b></div>').join('') + '</div>'
    + '<h3>재료</h3>' + chips(ordered(S.inv, N.item).map(([k, v]) => [ICON[k], nm(N.item, k), v]))
    + '<h3>도구 남은 횟수</h3>' + chips([...ordered(S.tools, N.tool).map(([k, v]) => [ICON[k], nm(N.tool, k), v]), ['🪚', '톱', S.saw ?? 0]])
    + '<h3>상태</h3>' + facts([['지금', state], ['방식', S.gm === 'multi' ? '같이하기' : S.gm === 'single' ? '혼자하기' : S.gm], ['가이드', S.tut >= done ? '끝남' : S.tut + ' / ' + done], ['엔딩', S.ended ? '봄' : '아직'], ['확장 모드', yes(S.ext)], ['목공소 수리', yes(isObj(S.builds) && S.builds.workshop)], ['최고 평점', S.repBest ?? '-'], ['벤 나무', ent(S.cut).filter(x => x[1]).length], ['캠핑장 시작', madeAt(S.campId)]]);
  const dishes = [...new Set([...Object.keys(N.dish), ...ent(S.served).map(x => x[0]), ...ent(S.topq).map(x => x[0])])];
  const sale = grid([['하루 최고 매출', S.best], ['오늘 매출', S.shift], ['오늘 손님', S.guestsToday], ...(isObj(S.tot) ? [['누적 번 골드', S.tot.earned], ['누적 채집량', S.tot.gathered], ['떠난 손님', S.tot.left]] : [])])
    + '<h3>요리</h3><div class="dishes">' + dishes.map(k => { const q = (S.topq || {})[k]; return '<div class="dish"><i aria-hidden="true">' + (DISHICON[k] || '🍽️') + '</i><div><b>' + esc(nm(N.dish, k)) + '</b><span class="mut">서빙 ' + esc(num((S.served || {})[k] || 0)) + ' · 오늘 주문 ' + esc((S.ordered || {})[k] || 0) + '</span></div><div class="q"><span class="mut">최고 솜씨</span>' + meter(q, 100) + '<b>' + esc(q ?? '-') + '</b></div></div>'; }).join('') + '</div>';
  const cnt = {}, rows = [];
  for (const p of listOf(S.placed)) { if (!isObj(p)) continue; cnt[p.type] = (cnt[p.type] || 0) + 1; if (own(N.bld, p.type)) rows.push([nm(N.bld, p.type), p.id, (+p.x).toFixed(3) + ', ' + (+p.y).toFixed(3), (p.r || 0) * 90 + '°', p.stock ?? '-']); }
  listOf(S.tables).forEach((t, i) => isObj(t) && rows.push(['테이블 ' + (i + 1) + (t.dirty ? ' (치워야 함)' : ''), '-', (+t.x).toFixed(3) + ', ' + (+t.y).toFixed(3), (t.r || 0) * 90 + '°', '-']));
  const tally = Object.entries(cnt), bl = tally.filter(x => own(N.bld, x[0])), de = tally.filter(x => !own(N.bld, x[0]));
  const build = mapHtml(S) + '<h3>건물</h3>' + (bl.length ? chips(bl.map(([k, n]) => ['🏠', nm(N.bld, k), n])) : '<p class="mut">없음</p>') + '<h3>꾸미기</h3>' + (de.length ? chips(de.map(([k, n]) => ['✨', nm(N.dec, k), n])) : '<p class="mut">없음</p>')
    + '<details><summary>건물과 테이블 위치 보기 (' + rows.length + ')</summary>' + table(['이름', '번호', '위치 x, y', '방향', '남은 채집'], rows) + '</details>';
  const ped = isObj(S.ped) ? S.ped : {}, b = ped.b || {}, keys = listOf(ped.keys);
  const shop = '<h3>' + esc(ped.day ?? '-') + '일차 품목</h3>' + table(['품목', '산 개수'], keys.map(k => [nm(N.ped, k) === k ? nm(N.dec, k) : nm(N.ped, k), b[k] || 0])) + '<h3>오늘 적용 중인 효과</h3>' + (on.length ? chips(on.map(x => ['🎁', x, '적용'])) : '<p class="mut">없음</p>');
  const list = [['한눈에', home], ['매출·요리', sale], ['건물·꾸미기', build], ['행상', shop]];
  if (typeof S.look === 'string') { const f = parseLook(S.look); list.push(['저장된 고양이', f ? lookHtml(f) : msg('warn', '읽을 수 없는 값: ' + S.look)]); }
  list.push(['원본', '<pre tabindex="0">' + esc(JSON.stringify(S, null, 2)) + '</pre>']);
  return h + tabs(list, 'sub');
}
function accountCard(id, c, h) {
  const f = typeof c.look === 'string' && parseLook(c.look.trim()), kinds = [c.camp && '캠핑장', c.rec !== undefined && '개인 기록', c.look !== undefined && '고양이', c.set !== undefined && '환경설정'].filter(Boolean);
  return '<section class="card"><header>' + catSvg(f ? +f[0] : 2) + '<div><span>계정</span><h2>' + esc(id) + '</h2></div><p>' + kinds.map(k => '<em>' + k + '</em>').join('') + '</p></header><div class="body">' + h + '</div></section>';
}
function recHtml(r) { return grid([['하루 최고 매출', r.best], ['최장 일차', r.day], ['최고 별', r.star], ['누적 서빙', r.past + r.now], ['이전 캠핑장 서빙', r.past], ['현재 캠핑장 서빙', r.now], ['본 엔딩 수', r.ends + r.fin], ['현재 캠핑장 엔딩', r.fin ? '봄' : '아직'], ['현재 캠핑장 시작', madeAt(r.camp)]]); }
function campText(text, note) {
  const S = tryJson(text);
  if (isCamp(S)) return note + campHtml(S);
  return note + msg('bad', S === undefined ? '내용을 JSON으로 읽을 수 없습니다.' : '캠핑장 저장 형식(v=2)이 아닙니다.') + raw('원문 보기', text);
}
// the pieces of a slot no head points at may be followed by older ones: take the shortest run that reads as a camp
function looseJoin(parts) { let t = ''; for (let i = 1; typeof parts[i] === 'string'; i++) { t += parts[i]; if (isCamp(tryJson(t))) return t; } return null; }
function campUser(uid, c) {
  let h = '', live = null;
  if (c.head !== undefined) {
    const hd = typeof c.head === 'string' && parseHead(c.head.trim());
    if (!hd) h += msg('bad', '머리값 형식이 다릅니다: ' + (typeof c.head === 'string' ? c.head : JSON.stringify(c.head)));
    else {
      live = hd.slot;
      const r = joinCheck(hd, c.slots[hd.slot] || []);
      const info = '칸 ' + hd.slot + ', 조각 ' + hd.n + '개, ' + hd.bytes + '바이트';
      h += r.ok ? campText(r.text, msg('ok', info + '. 길이와 검사값이 맞습니다. 게임이 실제로 불러오는 저장입니다.'))
        : r.text !== undefined ? campText(r.text, msg('bad', r.why + '. 게임은 이 저장을 불러오지 않습니다(붙여넣기 오류일 수도 있음). 아래는 참고용입니다.')) : msg('bad', info + '. ' + r.why);
      if (r.text === undefined && (c.slots[hd.slot] || []).length) h += raw('받은 조각 보기', c.slots[hd.slot].filter(x => x).join('\n'));
    }
  } else h += msg('warn', '머리값 c_' + uid + ' 이 없어 어느 칸이 최신인지, 손상되지 않았는지 확인할 수 없습니다.');
  for (const s of Object.keys(c.slots)) {
    if (+s === live) continue;
    const t = looseJoin(c.slots[s]), title = '칸 ' + s + (live === null ? '' : ' (현재 쓰지 않는 칸: 대개 바로 이전 저장)');
    h += '<details><summary>' + esc(title) + '</summary>' + (t ? campText(t, msg('warn', '검사값 없이 이어 붙인 결과입니다.')) : msg('warn', '온전한 저장으로 이어지지 않습니다.') + raw('조각 보기', c.slots[s].filter(x => x).join('\n'))) + '</details>';
  }
  return h;
}
function oldHtml(v) { const o = typeof v === 'string' ? tryJson(v) : v; return msg('warn', '이전 버전(CR 계열) 저장입니다. 지금 게임(FMServer)은 읽지 않습니다.') + raw('내용 보기', o === undefined ? v : o); }
function single(kind, v) {
  const s = typeof v === 'string' ? v.trim() : String(v); let p;
  if (kind === 'rec' && (p = parseRec(s))) return recHtml(p);
  if (kind === 'set' && (p = parseSet(s))) return setHtml(p);
  if (kind === 'look' && (p = parseLook(s))) return lookHtml(p);
  return msg('bad', '형식이 다릅니다: ' + (typeof v === 'string' ? v : JSON.stringify(v)));
}
function decode(inputs) {
  const users = new Map(), bare = [], seen = new Map(), old = []; let out = '', dup = 0, count = 0;
  const U = id => { if (!users.has(id)) users.set(id, { slots: {} }); return users.get(id); };
  for (const { list, bare: b } of inputs) {
    bare.push(...b);
    for (const [k, v] of list) {
      count++;
      if (seen.has(k) && seen.get(k) !== v) dup++;
      seen.set(k, v);
      let m;
      if ((m = /^c_(.+)_([01])_(\d+)$/.exec(k))) { const c = U(m[1]); (c.slots[m[2]] = c.slots[m[2]] || [])[+m[3]] = typeof v === 'string' ? v : JSON.stringify(v); c.camp = true; }
      else if ((m = /^c_(.+)$/.exec(k))) { const c = U(m[1]); c.head = v; c.camp = true; }
      else if ((m = /^(rec|set|look)_(.+)$/.exec(k))) U(m[2])[m[1]] = v;
      else old.push([k, v]);
    }
  }
  if (dup) out += msg('warn', '같은 키에 다른 값이 ' + dup + '번 있었습니다. 마지막 값을 썼습니다. 시점이 다른 자료는 따로 해석하세요.');
  for (const [id, c] of users) {
    let h = '';
    const T = [];
    if (c.camp) T.push(['캠핑장', campUser(id, c)]);
    if (c.rec !== undefined) T.push(['개인 기록', single('rec', c.rec)]);
    if (c.look !== undefined) T.push(['고양이', single('look', c.look)]);
    if (c.set !== undefined) T.push(['환경설정', single('set', c.set)]);
    h = tabs(T, 'main');
    out += accountCard(id, c, h);
  }
  for (const [k, v] of old) out += card(k, oldHtml(v));
  // values without keys: a head, then pieces in the order given
  const heads = [], pieces = [];
  for (const v of bare) {
    if (typeof v !== 'string') { out += card('키 없는 값', isCamp(v) ? campHtml(v) : oldHtml(v)); continue; }
    const s = v.trim(); let p;
    if ((p = parseHead(s))) heads.push(p);
    else if ((p = parseRec(s))) out += card('개인 기록 (키 없음)', recHtml(p));
    else if ((p = parseSet(s))) out += card('환경설정 (키 없음)', setHtml(p));
    else if ((p = parseLook(s))) out += card('고양이 꾸미기 (키 없음)', lookHtml(p));
    else pieces.push(v);
  }
  if (heads.length === 1) { const r = joinCheck(heads[0], [null, ...pieces]); out += card('캠핑장 저장 (키 없음)', r.ok ? campText(r.text, msg('ok', '길이와 검사값이 맞습니다.')) : r.text !== undefined ? campText(r.text, msg('bad', r.why)) : msg('bad', r.why)); }
  else {
    if (heads.length) out += msg('bad', '머리값이 여러 개라 조각의 주인을 알 수 없습니다. 키를 함께 붙여넣으세요.');
    if (pieces.length) { const t = looseJoin([null, ...pieces]); out += card('캠핑장 저장 (키 없음)', t ? campText(t, msg('warn', '머리값이 없어 손상 여부는 확인하지 못했습니다.')) : msg('bad', '알 수 없는 값입니다. 캠핑장 조각이라면 머리값과 모든 조각을 순서대로 넣으세요.') + raw('받은 값 보기', pieces.join('\n'))); }
  }
  return out || msg('bad', '해석할 키나 값을 찾지 못했습니다.');
}

/* ---- page ---- */
const $ = id => document.getElementById(id);
const show = inputs => {
  try { $('out').innerHTML = decode(inputs); $('empty').hidden = true; } catch (e) { $('out').innerHTML = msg('bad', '해석 중 오류: ' + e.message); }
};
$('go').onclick = () => show([readInput($('in').value)]);
$('in').onkeydown = e => { if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') $('go').click(); };
$('clr').onclick = () => { $('in').value = ''; $('out').innerHTML = ''; $('file').value = ''; $('empty').hidden = false; };
$('demo').onclick = () => { $('in').value = window.SAMPLE || ''; show([readInput($('in').value)]); };
async function files(fs) { const a = []; for (const f of fs) a.push(readInput(await f.text(), f.name)); show(a); }
$('file').onchange = async e => { await files([...e.target.files]); e.target.value = ''; };
function pick(b) {
  const all = [...b.parentNode.children], panels = [...b.parentNode.parentNode.children].slice(1), n = all.indexOf(b);
  all.forEach((x, i) => { x.setAttribute('aria-selected', i === n); x.tabIndex = i === n ? 0 : -1; panels[i].hidden = i !== n; });
}
$('out').addEventListener('click', e => { const b = e.target.closest('[role=tab]'); if (b) pick(b); });
$('out').addEventListener('keydown', e => {
  const b = e.target.closest('[role=tab]'), d = { ArrowRight: 1, ArrowLeft: -1 }[e.key]; if (!b || !d) return;
  const all = [...b.parentNode.children], x = all[(all.indexOf(b) + d + all.length) % all.length]; pick(x); x.focus(); e.preventDefault();
});
addEventListener('dragover', e => { e.preventDefault(); document.body.classList.add('drag'); });
addEventListener('dragleave', e => { if (!e.relatedTarget) document.body.classList.remove('drag'); });
addEventListener('drop', e => { document.body.classList.remove('drag'); if (e.dataTransfer.files.length) { e.preventDefault(); files([...e.dataTransfer.files]); } });
