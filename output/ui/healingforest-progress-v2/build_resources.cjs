// Deterministic, editable UI artwork. Does not read or modify existing images.
const fs = require('fs');
const path = require('path');
const sharp = require('C:/Users/user/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/sharp');
const root = path.resolve(__dirname, '../../..');
const dest = path.join(root, 'Assets/Vulcanus/MyAssets/UI/HealingForest/Progress');
const sources = path.join(__dirname, 'svg');
const wrap = (w,h,body) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${body}</svg>`;
const gradient = (id,a,b) => `<defs><linearGradient id="${id}" x2="0" y2="1"><stop stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient></defs>`;
const assets=[];
function add(name,w,h,body,usage,border){assets.push({name,w,h,svg:wrap(w,h,body),usage,suggestedSpriteBorder:border});}
function panel(name,w,h){
 add(name,w,h,gradient('paper','#fff9e9','#eadfbd')+
 `<rect x="3" y="6" width="${w-6}" height="${h-8}" rx="20" fill="#382a18" opacity=".18"/>`+
 `<rect x="3" y="2" width="${w-6}" height="${h-8}" rx="20" fill="url(#paper)" stroke="#765331" stroke-width="3"/>`+
 `<rect x="8" y="7" width="${w-16}" height="${h-18}" rx="15" fill="none" stroke="#fffef2" stroke-width="2"/>`+
 `<path d="M17 9C1 6 5 25 20 23C29 8 24 3 17 9Z" fill="#98b56c" stroke="#566d3e" stroke-width="2"/><path d="M12 14L24 26" stroke="#647946" stroke-width="2"/>`+
 `<path d="M${w-16} ${h-12}c15 1 16-17 3-17c-11 4-14 10-3 17Z" fill="#9fb975" stroke="#566d3e" stroke-width="2"/>`,
 '작업/화구 진행 패널, 글자와 아이콘은 별도 UI',[26,26,26,26]);
}
panel('hf_work_panel',512,112);panel('hf_heat_panel',320,96);
add('hf_bar_track',512,32,gradient('track','#b6ac87','#d7cfaf')+'<rect x="1.5" y="1.5" width="509" height="29" rx="14.5" fill="#fff4d6" stroke="#765331" stroke-width="3"/><rect x="7" y="7" width="498" height="18" rx="9" fill="url(#track)"/>','공통 막대 배경',[16,14,16,14]);
add('hf_wait_track',256,24,gradient('track','#b2a986','#d1c9a7')+'<rect x="1" y="1" width="254" height="22" rx="11" fill="#fff4d6" stroke="#765331" stroke-width="2"/><rect x="5" y="5" width="246" height="14" rx="7" fill="url(#track)"/>','주문 카드용 대기 시간 배경',[12,10,12,10]);
const colors={neutral:['#ffffff','#cccccc'],moss:['#b4d787','#759b4e'],honey:['#ffda83','#d9a344'],coral:['#ffad8a','#d96d59'],sky:['#b4dde2','#6aafb9'],paused:['#d2ccbf','#a39b8c']};
for(const [name,c] of Object.entries(colors)) add('hf_bar_fill_'+name,512,24,
 gradient('fill',...c)+'<rect x="0" y="0" width="512" height="24" rx="10" fill="url(#fill)"/><path d="M12 4H500" stroke="#ffffff" stroke-opacity=".48" stroke-width="3" stroke-linecap="round"/>',
 name==='neutral'?'런타임 색상 적용용 중립 채움':'재사용 가능한 '+name+' 상태 채움',[10,8,10,8]);
add('hf_state_chip',192,48,gradient('chip','#fff9e8','#eadeb9')+'<rect x="2" y="2" width="188" height="44" rx="22" fill="url(#chip)" stroke="#82613c" stroke-width="3"/>','완료/저장/일시정지 문구 배경',[24,20,24,20]);
async function main(){
 fs.mkdirSync(dest,{recursive:true});fs.mkdirSync(sources,{recursive:true});
 for(const a of assets){fs.writeFileSync(path.join(sources,a.name+'.svg'),a.svg);await sharp(Buffer.from(a.svg)).png().toFile(path.join(dest,a.name+'.png'));}
 fs.writeFileSync(path.join(__dirname,'resource-manifest.json'),JSON.stringify({version:2,artwork:'SVG source rendered to individual transparent PNG textures',runtime:'RawImage + read-only Slider; suggestedSpriteBorder is reference data, not an applied importer setting',assets:assets.map(({svg,...a})=>({...a,path:'Assets/Vulcanus/MyAssets/UI/HealingForest/Progress/'+a.name+'.png'})),ui:[
 {name:'작업 진행',position:'소지품 위',source:'서버 task.finishAt/duration, 객체 actionProgress',states:['진행','이어 하기','확인 중','일시정지']},
 {name:'손님 대기',position:'각 주문 카드 아래',source:'주문 deadline와 wait duration',states:['여유 >50%','주의 <=50%','긴급 <=25%','서빙/세척 완료 상태']},
 {name:'화구 진행',position:'주문 카드 아래 작은 패널',source:'Stove 잠금 작업 및 보존 진행',states:['가열','꺼내기','저장','정지']},
 {name:'마감 진행',position:'상단 영업 시간 아래',source:'stage duration-stageTime',states:['영업','30초 이하 마감 임박','정지']}
 ]},null,2));
 // A source-native contact sheet; no manipulation of existing raster artwork.
 const rows=assets.map((a,i)=>`<text x="34" y="${80+i*72}" font-size="17" fill="#453a27">${a.name}</text><svg x="300" y="${48+i*72}" width="490" height="56" viewBox="0 0 ${a.w} ${a.h}">${a.svg.replace(/^<svg[^>]*>|<\/svg>$/g,'').replace(/id="([^"]+)"/g,`id="s${i}_$1"`).replace(/url\(#([^)]+)\)/g,`url(#s${i}_$1)`)}</svg>`).join('');
 const sheet=wrap(840,100+assets.length*72,'<rect width="840" height="100%" fill="#e9e7d9"/><text x="34" y="30" font-size="21" fill="#405535">HEALING FOREST / PROGRESS UI</text>'+rows);
 await sharp(Buffer.from(sheet)).png().toFile(path.join(__dirname,'progress-resources.png'));
 console.log(JSON.stringify({created:assets.length,destination:dest}));
}
main().catch(e=>{console.error(e);process.exitCode=1;});
