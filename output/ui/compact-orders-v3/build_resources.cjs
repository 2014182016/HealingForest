// Editable vector UI artwork; no existing raster images are modified.
const fs=require('fs'),path=require('path'),crypto=require('crypto');
const sharp=require('C:/Users/user/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/sharp');
const root=path.resolve(__dirname,'../../..'), dest=path.join(root,'Assets/Vulcanus/MyAssets/UI/HealingForest/CompactOrders');
const S='#60472f', cream='#fff5d9', green='#91b967';
const wrap=(w,h,b)=>'<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'">'+b+'</svg>';
const g=b=>'<g stroke="'+S+'" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+b+'</g>';
const rect=(x,y,w,h,c,r=3)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+c+'"/>';
const circle=(x,y,r,c)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'"/>';
const p=(d,c)=>'<path d="'+d+'" fill="'+c+'"/>';
const line=d=>p(d,'none');
const plate='<ellipse cx="16" cy="21" rx="14" ry="8" fill="'+cream+'"/><ellipse cx="16" cy="21" rx="10" ry="5" fill="#e4d8ae"/>';
const shapes={
 Vegetables:p('M7 14C0 8 5 1 12 6C17 -1 24 2 25 8C34 9 30 20 24 23L15 30L6 23Z',green)+line('M16 28L16 10M16 20L8 13M16 23L25 13'),
 Meat:p('M5 10C10 1 25 3 28 10C33 21 22 30 10 27C2 25 -1 16 5 10Z','#d77965')+p('M7 12C14 7 22 9 23 14C24 19 18 25 10 22Z','#edb2a0')+circle(20,14,3,cream),
 Patty:'<ellipse cx="16" cy="18" rx="14" ry="10" fill="#b8714b"/>'+line('M7 14L12 21M15 11L21 23M22 12L26 19'),
 Bun:p('M3 17C3 2 29 2 29 17Z','#edb663')+rect(3,21,26,7,'#dfa052')+line('M9 11L11 9M17 10L19 8M23 13L25 12'),
 Cheese:p('M3 10L25 3L29 25L3 29Z','#ffcf59')+circle(12,17,2,'#f2b23a')+circle(23,22,3,'#f2b23a')+circle(20,10,2,'#f2b23a'),
 Dough:'<ellipse cx="16" cy="20" rx="14" ry="9" fill="#efcd94"/>'+line('M7 18Q16 11 25 18'),
 Sauce:rect(6,8,20,22,'#d96c51')+rect(5,3,22,6,'#b3c776')+circle(16,20,6,'#f18a61')+p('M13 15L16 12L19 15','#729b55'),
 Mushroom:p('M12 16L10 29L22 29L20 16Z','#f0d4a7')+p('M2 18C1 -1 31 -1 30 18Z','#bd8856')+circle(11,9,2,cream)+circle(22,12,2,cream),
 Pepperoni:circle(16,17,13,'#b94d3b')+circle(10,12,3,'#f1ab79')+circle(22,16,3,'#f1ab79')+circle(14,23,3,'#f1ab79'),
 Potato:'<ellipse cx="16" cy="17" rx="11" ry="15" transform="rotate(24 16 17)" fill="#c59b59"/>'+line('M12 11L13 11M22 17L23 17M11 23L12 23'),
 Cup:p('M6 10L9 29L24 29L27 10Z','#a9d2d3')+'<ellipse cx="16.5" cy="10" rx="10.5" ry="4" fill="'+cream+'"/>',
 Cream:p('M8 13L8 29L25 29L25 11L21 4L12 4Z','#fff3cf')+rect(12,1,10,5,'#88b5c6')+p('M12 20Q17 10 22 20Q23 27 16 26Q10 25 12 20Z','#e4d6b2'),
 Topping:circle(16,19,10,'#d97862')+p('M16 10Q12 2 20 2','#8daf5f')+line('M10 17L11 17M18 23L19 23'),
 DessertBase:'<ellipse cx="16" cy="19" rx="14" ry="5" fill="'+cream+'"/>'+p('M2 19Q4 31 16 31Q28 31 30 19Z','#99bec6')+line('M11 14L23 2'),
 Chop:rect(2,8,27,22,'#c39257')+p('M7 23L20 5L25 9L13 26Z','#e4edef')+p('M20 5L24 0L29 4L25 9Z','#ae7952'),
 Mix:p('M3 17Q5 30 16 30Q27 30 29 17Z','#a9c883')+'<ellipse cx="16" cy="17" rx="13" ry="4" fill="'+cream+'"/>'+line('M14 15L26 1M6 5Q13 0 19 5'),
 Roll:rect(7,9,18,16,'#d9ab69',4)+line('M2 17L7 17M25 17L30 17')+p('M9 28Q17 23 27 28','#efd5a1'),
 PrepareCup:p('M5 11L9 29L24 29L28 11Z','#b0cfd2')+'<ellipse cx="16" cy="11" rx="11" ry="4" fill="'+cream+'"/>'+line('M16 1L16 5M11 3L13 6M21 3L19 6'),
 Pot:rect(5,12,22,18,'#a7bf7c',5)+line('M1 17L5 17M27 17L31 17')+'<ellipse cx="16" cy="12" rx="12" ry="4" fill="#c6d6a1"/>'+rect(13,6,6,5,'#9b734d')+line('M8 4L9 1M23 4L24 1'),
 Pan:'<ellipse cx="13" cy="22" rx="12" ry="8" fill="#8ba17b"/><ellipse cx="13" cy="20" rx="10" ry="5" fill="#615b4b"/>'+p('M22 16L28 5L31 7L26 20Z','#b48257')+line('M8 12Q4 9 9 5M15 12Q11 8 16 3'),
 Oven:rect(2,5,28,25,'#aabdc0')+rect(6,13,20,13,'#715b4d')+circle(8,9,1,'#fff3ce')+circle(14,9,1,'#fff3ce')+line('M10 20L22 20'),
 Assemble:plate+p('M9 14L16 8L23 14Z','#e4ba6b')+line('M16 1L16 6M12 3L16 7L20 3'),
 Top:plate+circle(15,19,3,'#d97d61')+line('M23 1L20 7M13 2L13 9M7 7L9 12'),
 Plate:plate+line('M3 3L3 14M1 3L1 8M5 3L5 8M29 2L29 15'),
 FillCup:p('M3 15L7 30L20 30L24 15Z','#9bc6c8')+p('M17 2L27 6L23 14L13 9Z','#efce8f')+line('M17 12L15 19'),
 Finish:plate+p('M16 1L19 8L26 10L19 13L16 20L13 13L6 10L13 8Z','#f4c75f'),
 Eating:plate+line('M3 1L3 15M0 1L0 7M6 1L6 7M29 1L29 16'),
 Served:plate+line('M10 7L16 2L22 7M16 2L16 14'),
 Washing:p('M3 19Q5 31 16 31Q27 31 29 19Z','#8db6c4')+circle(10,12,6,'#d7edf0')+circle(23,6,4,'#d7edf0')+circle(23,17,3,'#d7edf0'),
 Expired:line('M5 5L27 27M27 5L5 27'),
 Unknown:circle(16,16,13,'#e5d8b7')+line('M16 7L16 17L23 20')
};
const burger=plate+p('M3 14C4 0 28 0 29 14Z','#e7ad5e')+rect(3,16,26,5,'#88ae58')+rect(3,21,26,5,'#955d3d')+rect(3,26,26,5,'#e7ad5e');
const pizza=plate+p('M4 5L29 12L11 31Z','#e7b25c')+p('M8 10L24 13L12 25Z','#f2d174')+circle(13,15,3,'#b95640')+circle(18,14,2,'#b95640');
const salad=plate+circle(9,17,6,'#86b65b')+circle(18,14,7,'#9bc672')+circle(24,19,5,'#81ac58')+circle(15,22,3,'#db8062');
const dessert=p('M4 14L9 31L24 31L29 14Z','#afcdd1')+p('M3 14Q4 8 10 8Q11 0 19 4Q28 3 29 14Z','#fff2ce')+circle(18,4,3,'#c76552');
const stew=plate+p('M3 15Q4 31 16 31Q28 31 29 15Z','#e3ba76')+'<ellipse cx="16" cy="15" rx="13" ry="6" fill="#9d6943"/>'+circle(9,14,3,'#87af58')+circle(17,13,3,'#e99b53')+circle(23,16,3,'#91b763');
shapes.Stew=stew;shapes.Steak=plate+shapes.Meat;shapes.Dessert=dessert;shapes.Burger=burger;shapes.Pizza=pizza;shapes.Salad=salad;
const recipes=[
 ['ForestStew','Stew',['Vegetables'],['Chop','Pot','Plate']],
 ['Steak','Steak',['Meat'],['Pan','Plate']],
 ['Dessert','Dessert',['DessertBase'],['Mix','Plate']],
 ['Burger','Burger',['Patty','Bun'],['Pan','Assemble']],
 ['Cheeseburger','Burger',['Patty','Bun','Cheese'],['Pan','Assemble']],
 ['Salad','Salad',['Vegetables'],['Chop','Assemble']],
 ['CheesePizza','Pizza',['Dough','Sauce','Cheese'],['Roll','Top','Oven','Plate']],
 ['MushroomPizza','Pizza',['Dough','Sauce','Cheese','Mushroom'],['Roll','Chop','Top','Oven','Plate']],
 ['PepperoniPizza','Pizza',['Dough','Sauce','Cheese','Pepperoni'],['Roll','Top','Oven','Plate']],
 ['SteakSet','Steak',['Meat','Potato'],['Pan','Chop','Pot','Assemble']],
 ['BistroBurger','Burger',['Patty','Bun','Vegetables'],['Pan','Chop','Assemble']],
 ['GardenSalad','Salad',['Vegetables'],['Chop','Assemble','Plate']],
 ['CupDessert','Dessert',['Cup','Cream','Topping'],['PrepareCup','FillCup','Finish']],
 ['ColdDessert','Dessert',['DessertBase'],['Mix','Plate']]
];
const icon=(key,x,y,size)=>'<g transform="translate('+x+' '+y+') scale('+size/32+')">'+g(shapes[key]||shapes.Unknown)+'</g>';
function row(keys,y,size,arrows){
 const stride=arrows?24:26, width=keys.length*stride-2, start=64-width/2;
 return keys.map((key,i)=>'<rect x="'+(start+i*stride-1)+'" y="'+(y-1)+'" width="'+(size+2)+'" height="'+(size+2)+'" rx="5" fill="#fff8e6" stroke="#cfbf9e" stroke-width="1"/>'+icon(key,start+i*stride,y,size)+(arrows&&i<keys.length-1?'<path d="M'+(start+i*stride+size+1)+' '+(y+8)+'l3 3 -3 3" fill="none" stroke="#76664c" stroke-width="1.5"/>':'')).join('');
}
const entries=recipes.map(([id,dish,ingredients,operations])=>({id,dish,ingredients,operations}));
for(const id of ['Eating','Served','Washing','Expired','Unknown'])entries.push({id,dish:id,ingredients:[],operations:[]});
function cell(v,ring=false,ratio=1){
 const b='<path d="M55 72L64 84L73 72" fill="#fff9e9" stroke="#81adb9" stroke-width="3"/><circle cx="64" cy="39" r="36" fill="#fff9e9" stroke="#81adb9" stroke-width="3"/><circle cx="64" cy="39" r="31.5" fill="#f8edcf" stroke="#d7ccae" stroke-width="5"/>';
 const arc=ring?'<circle cx="64" cy="39" r="31.5" fill="none" stroke="'+(ratio<=.25?'#df7964':ratio<=.5?'#dfb455':'#8fbf6a')+'" stroke-width="5" pathLength="100" stroke-dasharray="'+ratio*100+' 100" transform="rotate(-90 64 39)"/>':'';
 return b+arc+icon(v.dish,42,17,44)+row(v.ingredients,89,24,false)+row(v.operations,118,20,true);
}
async function main(){
 fs.mkdirSync(path.join(__dirname,'svg'),{recursive:true});
 const atlas=wrap(512,720,entries.map((v,i)=>'<g transform="translate('+(i%4)*128+' '+Math.floor(i/4)*144+')">'+cell(v)+'</g>').join(''));
 const ring=wrap(1408,1280,Array.from({length:101},(_,i)=>{const a=i/100*Math.PI*2,x=64+56*Math.sin(a),y=64-56*Math.cos(a);const shape=i===0?'':i===100?'<circle cx="64" cy="64" r="56" fill="none" stroke="white" stroke-width="8.9"/>':'<path d="M64 8 A56 56 0 '+(i>50?1:0)+' 1 '+x+' '+y+'" fill="none" stroke="white" stroke-width="8.9"/>';return '<g transform="translate('+(i%11)*128+' '+Math.floor(i/11)*128+')">'+shape+'</g>';}).join(''));
 const metaTemplate=fs.readFileSync(path.join(root,'Assets/Vulcanus/MyAssets/UI/HealingForest/hf_joystick_ring.png.meta'),'utf8');
 for(const [name,svg] of [['hf_order_atlas',atlas],['hf_order_ring',ring]]){
   const file=path.join(dest,name+'.png');
   fs.writeFileSync(path.join(__dirname,'svg',name+'.svg'),svg);
   // New assets only: preserve the known Sprite importer format, assign fresh identities.
   if(!fs.existsSync(file+'.meta'))fs.writeFileSync(file+'.meta',metaTemplate.replace(/^guid: \w+/m,'guid: '+crypto.randomUUID().replaceAll('-','')).replace(/spriteID: \w+/,'spriteID: '+crypto.randomUUID().replaceAll('-','')));
   await sharp(Buffer.from(svg)).resize(name==='hf_order_atlas'?1024:1408).png().toFile(file);
 }
 const preview=wrap(800,600,'<rect width="800" height="600" fill="#e6e3d4"/><text x="30" y="36" font-family="sans-serif" font-size="20" fill="#4d523d">Compact table orders / 88 × 99 at 720p</text>'+entries.slice(0,14).map((v,i)=>'<g transform="translate('+(25+(i%7)*110)+' '+(65+Math.floor(i/7)*175)+') scale(.74)">'+cell(v,true,[1,.7,.4,.2][i%4])+'</g><text x="'+(25+(i%7)*110)+'" y="'+(188+Math.floor(i/7)*175)+'" font-family="sans-serif" font-size="11" fill="#505c44">'+v.id+'</text>').join('')+'<text x="30" y="430" font-family="sans-serif" font-size="18" fill="#4d523d">Station progress / 92 × 10 / no labels</text><rect x="30" y="455" width="92" height="10" rx="5" fill="#fff5d9" stroke="#786247"/><rect x="33" y="458" width="58" height="4" rx="2" fill="#91bb69"/>'+entries.slice(14,18).map((v,i)=>'<g transform="translate('+(220+i*120)+' 430) scale(.65)">'+cell(v)+'</g>').join(''));
 fs.writeFileSync(path.join(__dirname,'preview.svg'),preview);
 await sharp(Buffer.from(preview)).png().toFile(path.join(__dirname,'preview.png'));
 fs.writeFileSync(path.join(__dirname,'manifest.json'),JSON.stringify({columns:4,rows:5,cell:[128,144],display:[88,99],entries:entries.map((e,index)=>({...e,index})),atlas:'Assets/Vulcanus/MyAssets/UI/HealingForest/CompactOrders/hf_order_atlas.png',ring:'Assets/Vulcanus/MyAssets/UI/HealingForest/CompactOrders/hf_order_ring.png'},null,2));
 console.log(JSON.stringify({assets:2,cells:entries.length,destination:dest}));
}
main().catch(e=>{console.error(e);process.exitCode=1;});

