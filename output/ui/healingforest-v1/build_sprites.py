"""Deterministic, non-destructive extraction of the approved UI artwork.
Only writes named PNGs/metas under the dedicated HealingForest UI directory.
Existing GUIDs are preserved on rebuild. Source sheets are never changed.
"""
from PIL import Image, ImageDraw
from pathlib import Path
from collections import deque
import json, re, uuid

BASE=Path(__file__).resolve().parent
ROOT=BASE.parents[2]
DEST=ROOT/'Assets/Vulcanus/MyAssets/UI/HealingForest'
assert DEST.is_dir()
manifest=json.loads((BASE/'resource-manifest.json').read_text(encoding='utf-8-sig'))
template=(ROOT/'Assets/Vulcanus/MyAssets/Raw Resource/Textures/UI/UI_Base_Squ_01.png.meta').read_text(encoding='utf-8-sig')
panel_boxes=[(28,70,373,346),(395,45,604,358),(619,143,982,285),(986,102,1236,324),
 (19,449,328,597),(332,449,634,597),(637,448,938,601),(942,455,1236,592),
 (26,716,327,868),(345,711,655,869),(676,680,917,919),(958,665,1229,935),
 (25,1039,414,1134),(422,1047,748,1125),(757,983,945,1173),(966,959,1223,1215)]
icon_boxes=[(10,53,222,243),(222,67,425,227),(428,79,628,243),(625,64,832,242),(834,67,1047,237),(1048,72,1239,238),
 (27,263,217,460),(235,267,418,453),(433,273,621,451),(626,264,836,455),(833,279,1034,448),(1036,254,1247,449),
 (25,464,199,668),(218,469,401,638),(407,469,586,658),(597,489,851,640),(851,481,1029,646),(1043,469,1225,668),
 (17,676,211,868),(228,675,410,860),(430,675,616,862),(650,664,814,863),(837,677,1028,866),(1049,677,1233,864),
 (25,896,215,1051),(223,882,414,1051),(424,889,618,1051),(641,875,813,1059),(832,880,1035,1058),(1050,875,1228,1048),
 (33,1052,200,1239),(235,1056,407,1238),(457,1064,605,1233),(661,1070,794,1232),(829,1088,1033,1227),(1039,1098,1243,1217)]

def clean_crop(im,box):
    im=im.crop(box).convert('RGBA');w,h=im.size
    a=bytearray(im.getchannel('A').tobytes());seen=bytearray(w*h)
    for i in range(w*h):
        if a[i]<12: a[i]=0;continue
        if seen[i]:continue
        q=deque([i]);seen[i]=1;part=[]
        while q:
            p=q.popleft();part.append(p);x=p%w;y=p//w
            for dy in (-1,0,1):
                for dx in (-1,0,1):
                    nx,ny=x+dx,y+dy
                    if 0<=nx<w and 0<=ny<h:
                        n=ny*w+nx
                        if not seen[n] and a[n]>=12:seen[n]=1;q.append(n)
        if len(part)<32:
            for p in part:a[p]=0
    im.putalpha(Image.frombytes('L',(w,h),bytes(a)))
    bounds=im.getchannel('A').getbbox()
    assert bounds
    return im.crop(bounds)

def meta_for(path,border):
    meta=path.with_suffix('.png.meta')
    guid=re.search(r'^guid: (.+)$',meta.read_text(),re.M).group(1) if meta.exists() else uuid.uuid4().hex
    text=re.sub(r'^guid: .*$',f'guid: {guid}',template,flags=re.M)
    text=re.sub(r'spriteBorder: .*', 'spriteBorder: {x: %d, y: %d, z: %d, w: %d}'%tuple(border),text)
    text=re.sub(r'spriteMeshType: \d+', 'spriteMeshType: 0',text)
    text=re.sub(r'spriteGenerateFallbackPhysicsShape: \d+', 'spriteGenerateFallbackPhysicsShape: 0',text)
    text=re.sub(r'textureCompression: \d+', 'textureCompression: 0',text)
    text=re.sub(r'textureFormat: (?:-?\d+)', 'textureFormat: -1',text)
    text=re.sub(r'spriteID: .*',f'spriteID: {uuid.uuid5(uuid.NAMESPACE_URL,str(path)).hex}',text)
    meta.write_text(text,encoding='utf-8')

records=[];previews=[]
for group,boxes in [('panels',panel_boxes),('icons',icon_boxes)]:
    source=Image.open(BASE/manifest[group]['file'])
    for name,box in zip(manifest[group]['items'],boxes):
        art=clean_crop(source,box)
        button=name.startswith('button_') and name!='button_circle'
        size=(512,192) if button else ((256,256) if group=='icons' or name in ('button_circle','joystick_ring','inventory_slot','completion_badge') else ((512,128) if name.startswith('progress_') else ((384,512) if name=='order_card' else (512,384))))
        canvas=Image.new('RGBA',size)
        if button:
            art=art.resize((480,160),Image.Resampling.LANCZOS)
        else:
            art.thumbnail((size[0]-24,size[1]-24),Image.Resampling.LANCZOS)
        canvas.alpha_composite(art,((size[0]-art.width)//2,(size[1]-art.height)//2))
        border=[88,80,88,80] if button else ([80,80,80,80] if name=='modal_panel' else ([60,50,60,110] if name=='order_card' else ([64,48,64,48] if name.startswith('progress_') else ([52,52,52,52] if name=='inventory_slot' else [0,0,0,0]))))
        filename=f'hf_{name}.png';path=DEST/filename
        # Write metadata before PNG so Unity's first import sees the intended Sprite settings.
        meta_for(path,border);canvas.save(path)
        records.append(dict(name=name,path=path.relative_to(ROOT).as_posix(),size=size,borderLTRB=border,sourceBox=box))
        thumb=canvas.copy();thumb.thumbnail((144,112),Image.Resampling.LANCZOS)
        previews.append((name,thumb))
sheet=Image.new('RGB',(960,((len(previews)+5)//6)*144),'#e4e1d5');draw=ImageDraw.Draw(sheet)
for i,(name,thumb) in enumerate(previews):
    x=(i%6)*160;y=(i//6)*144
    sheet.paste(thumb,(x+(160-thumb.width)//2,y+(112-thumb.height)//2),thumb)
    draw.text((x+6,y+119),name,fill='#493b2c')
sheet.save(BASE/'sprite-contact-sheet.png')
(BASE/'sprite-manifest.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf-8')
assert len(records)==52
assert len({tuple(r['size']) for r in records if r['name'].startswith('button_') and r['name']!='button_circle'})==1
print(json.dumps({'spriteCount':len(records),'destination':str(DEST),'buttonSize':[512,192],'icons':[256,256]}))
