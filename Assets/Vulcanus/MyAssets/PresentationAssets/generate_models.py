"""Original low-poly presentation meshes; writes only this folder's Models/*.obj/mtl.

No Unity scene, prefab, imported metadata, or existing material is edited.
"""
from pathlib import Path
import math

ROOT = Path(__file__).resolve().parent / 'Models'
COLORS = {
    'ceramic': (.91, .87, .72), 'rim': (.20, .40, .32),
    'soup': (.76, .32, .09), 'carrot': (.97, .43, .08),
    'green': (.25, .56, .20), 'mushroom': (.78, .60, .35),
    'wood': (.42, .23, .11), 'metal': (.57, .65, .66),
    'dark': (.12, .16, .17), 'meat': (.61, .16, .16),
    'cooked': (.35, .15, .07), 'cream': (.98, .87, .61),
    'berry': (.65, .12, .26), 'cake': (.55, .29, .12),
    'water': (.28, .66, .83), 'gold': (.96, .70, .19),
    'mint': (.29, .83, .60), 'warning': (.95, .28, .17),
}

class Mesh:
    def __init__(self):
        self.vertices = []
        self.faces = []
    def polygon(self, points, mat):
        start = len(self.vertices) + 1
        self.vertices.extend(points)
        for i in range(1, len(points)-1):
            self.faces.append((mat, (start, start+i, start+i+1)))
    def box(self, center, size, mat):
        x,y,z = center; a,b,c = (s/2 for s in size)
        v = [(x-a,y-b,z-c),(x+a,y-b,z-c),(x+a,y+b,z-c),(x-a,y+b,z-c),
             (x-a,y-b,z+c),(x+a,y-b,z+c),(x+a,y+b,z+c),(x-a,y+b,z+c)]
        for f in [(0,3,2,1),(4,5,6,7),(0,4,7,3),(1,2,6,5),(3,7,6,2),(0,1,5,4)]:
            self.polygon([v[i] for i in f], mat)
    def lathe(self, profile, mat, center=(0,0,0), n=20, sx=1, sz=1):
        # Profile travels from bottom centre, along outside, to top centre.
        cx,cy,cz = center
        for (r1,y1),(r2,y2) in zip(profile, profile[1:]):
            for i in range(n):
                a,b = 2*math.pi*i/n, 2*math.pi*(i+1)/n
                p = [(cx+r1*math.cos(a)*sx,cy+y1,cz+r1*math.sin(a)*sz),
                     (cx+r2*math.cos(a)*sx,cy+y2,cz+r2*math.sin(a)*sz),
                     (cx+r2*math.cos(b)*sx,cy+y2,cz+r2*math.sin(b)*sz),
                     (cx+r1*math.cos(b)*sx,cy+y1,cz+r1*math.sin(b)*sz)]
                self.polygon(p,mat)
    def disk(self, r, y, h, mat, center=(0,0,0), **kw):
        self.lathe([(0,y),(r,y),(r,y+h),(0,y+h)],mat,center,**kw)
    def save(self,name):
        path=ROOT/(name+'.obj')
        lines=['# Healing Forest original procedural model','mtllib HF_Palette.mtl','o '+name]
        lines += ['v %.6f %.6f %.6f'%v for v in self.vertices]
        previous=None
        for mat,face in self.faces:
            if mat != previous: lines.append('usemtl '+mat); previous=mat
            lines.append('f '+' '.join(map(str,face)))
        path.write_text('\n'.join(lines)+'\n',encoding='utf-8')
        return len(self.faces)

def plate(m):
    m.lathe([(0,0),(.40,0),(.60,.07),(.62,.14),(.56,.17),(.38,.08),(0,.08)],'ceramic')

def bowl(m):
    m.lathe([(0,0),(.29,0),(.53,.35),(.54,.41),(.48,.43),(.25,.10),(0,.10)],'ceramic')
    m.lathe([(.53,.35),(.54,.40),(.48,.43),(.48,.38)],'rim')

def vegetables(m,chopped=False):
    if chopped:
        for i in range(7):
            a=i*2.4; r=.13+.04*(i%3)
            m.box((r*math.cos(a),.12+(i%2)*.1,r*math.sin(a)),(.16,.16,.16),'carrot' if i%2 else 'green')
    else:
        m.lathe([(0,0),(.05,.03),(.13,.32),(.11,.42),(0,.43)],'carrot',(-.15,0,0),n=10)
        for dx in [-.07,0,.07]: m.box((-.15+dx,.47,0),(.035,.18,.05),'green')
        m.lathe([(0,0),(.08,0),(.08,.18),(0,.18)],'cream',(.14,0,.1),n=10)
        m.lathe([(0,.16),(.22,.16),(.18,.27),(0,.33)],'mushroom',(.14,0,.1),n=12)

def generate():
    ROOT.mkdir(exist_ok=True)
    (ROOT/'HF_Palette.mtl').write_text('\n'.join('newmtl '+k+'\nKd '+' '.join(map(str,c))+'\nKa 0.1 0.1 0.1\nKs 0.08 0.08 0.08\nNs 12\nd 1\nillum 2\n' for k,c in COLORS.items()),encoding='utf-8')
    output={}
    for name,chopped in [('HF_Stew_Raw',False),('HF_Stew_Chopped',True)]:
        m=Mesh();vegetables(m,chopped);output[name]=m.save(name)
    for name in ['HF_Stew_Cooked','HF_Stew_Ready','HF_DirtyPlate','HF_CleanPlate']:
        m=Mesh()
        if 'Stew' in name:
            bowl(m);m.disk(.43,.31,.035,'soup')
            for i in range(5):
                a=i*2.4;m.box((.22*math.cos(a),.38,.22*math.sin(a)),(.12,.08,.12),'carrot' if i%2 else 'green')
        else:
            plate(m)
            if 'Dirty' in name:
                m.disk(.30,.085,.008,'soup',sx=1,sz=.7)
                m.box((.17,.12,.13),(.13,.08,.10),'green')
        output[name]=m.save(name)
    for quality in ['Raw','Chopped','Cooked','Ready']:
        m=Mesh()
        if quality=='Ready':plate(m)
        mat='meat' if quality in ['Raw','Chopped'] else 'cooked'
        m.disk(.34,.09,.16,mat,n=14,sx=1.2,sz=.8)
        if quality in ['Cooked','Ready']:
            for x in [-.2,-.07,.06,.19]:m.box((x,.254,0),(.035,.008,.37),'dark')
        if quality=='Ready':m.disk(.12,.1,.07,'green',(.35,0,.25),n=8)
        output['HF_Steak_'+quality]=m.save('HF_Steak_'+quality)
    for quality in ['Raw','Chopped','Cooked','Ready']:
        m=Mesh()
        if quality=='Ready':plate(m)
        if quality=='Raw':
            m.disk(.20,0,.23,'cream',(-.15,0,0),n=10);m.disk(.12,0,.13,'berry',(.2,0,0),n=10)
        else:
            m.disk(.32,.09,.24,'cake',n=16);m.disk(.33,.33,.08,'cream',n=16)
            m.disk(.09,.40,.10,'berry',n=10)
        output['HF_Dessert_'+quality]=m.save('HF_Dessert_'+quality)
    m=Mesh();m.box((0,.04,0),(1.15,.08,.75),'wood');output['HF_ChoppingBoard']=m.save('HF_ChoppingBoard')
    m=Mesh();m.box((0,.07,0),(.50,.035,.19),'metal');m.box((-.39,.07,0),(.29,.07,.10),'wood');output['HF_Knife']=m.save('HF_Knife')
    m=Mesh();m.lathe([(0,0),(.36,0),(.46,.13),(.46,.47),(.40,.48),(.34,.1),(0,.1)],'metal');m.disk(.34,.36,.02,'soup')
    for x in [-.58,.58]:m.box((x,.35,0),(.28,.08,.15),'dark')
    output['HF_Pot']=m.save('HF_Pot')
    m=Mesh();m.box((0,.04,0),(.12,.08,.65),'wood');m.disk(.16,0,.06,'metal',(0,0,.39),n=12);output['HF_Ladle']=m.save('HF_Ladle')
    m=Mesh();m.box((0,0,0),(.55,.035,.38),'water');output['HF_Cloth']=m.save('HF_Cloth')
    m=Mesh();m.lathe([(0,0),(.42,0),(.46,.1),(.46,.13),(.39,.10),(0,.04)],'metal',sx=1.25,sz=.8);output['HF_Tray']=m.save('HF_Tray')
    m=Mesh();m.disk(.45,0,.012,'soup',n=13,sx=1.4,sz=.8);output['HF_EvidenceSpill']=m.save('HF_EvidenceSpill')
    m=Mesh();m.lathe([(.82,0),(.98,0),(.98,.018),(.82,.018),(.82,0)],'mint',n=32);output['HF_SelectionRing']=m.save('HF_SelectionRing')
    for name,mat in [('HF_Spark','gold'),('HF_Bubble','water'),('HF_Steam','ceramic'),('HF_Alert','warning')]:
        m=Mesh();m.lathe([(0,-.12),(.12,0),(0,.12)],mat,n=6);output[name]=m.save(name)
    # Separate rigid body parts allow joint animation through public Entity transforms.
    m=Mesh();m.lathe([(0,0),(.27,0),(.35,.52),(.24,.66),(0,.66)],'green',n=10,sz=.7)
    m.box((0,.32,.248),(.37,.49,.025),'cream');output['HF_ActorBody']=m.save('HF_ActorBody')
    m=Mesh();m.lathe([(0,0),(.21,.03),(.32,.24),(.26,.47),(0,.53)],'mushroom',n=12,sz=.9)
    for x in [-.11,.11]:m.box((x,.28,.27),(.055,.08,.025),'dark')
    m.box((0,.15,.265),(.11,.025,.02),'dark');output['HF_ActorHead']=m.save('HF_ActorHead')
    m=Mesh();m.box((0,-.17,0),(.16,.34,.17),'green');m.box((0,-.38,0),(.17,.16,.18),'mushroom');output['HF_ActorArm']=m.save('HF_ActorArm')
    m=Mesh();m.box((0,-.19,0),(.19,.38,.22),'dark');m.box((0,-.39,.07),(.22,.13,.35),'wood');output['HF_ActorLeg']=m.save('HF_ActorLeg')
    m=Mesh();m.disk(.29,0,.13,'ceramic',n=12);m.lathe([(0,.1),(.33,.1),(.38,.3),(.30,.45),(0,.48)],'ceramic',n=12);output['HF_ChefHat']=m.save('HF_ChefHat')
    m=Mesh();m.disk(.33,0,.1,'dark',n=12);m.disk(.29,.1,.13,'dark',n=12);m.box((0,.12,.29),(.12,.1,.03),'gold');output['HF_InspectorCap']=m.save('HF_InspectorCap')
    m=Mesh();m.box((0,0,0),(.27,.36,.035),'dark');m.box((0,0,.02),(.22,.30,.008),'cream');output['HF_Notebook']=m.save('HF_Notebook')
    print('Generated',len(output),'models;',sum(output.values()),'triangles total')
    for k,v in output.items():print(k,v)

if __name__=='__main__':generate()
