from PIL import Image
from collections import deque
from pathlib import Path

for path in Path(__file__).parent.glob('*-source.png'):
    im=Image.open(path).convert('RGBA')
    w,h=im.size
    a=im.getchannel('A').tobytes()
    seen=bytearray(w*h)
    parts=[]
    for i,v in enumerate(a):
        if v<96 or seen[i]: continue
        q=deque([i]);seen[i]=1; count=0
        left=right=i%w;top=bottom=i//w
        while q:
            p=q.popleft();x=p%w;y=p//w;count+=1
            left=min(left,x);right=max(right,x);top=min(top,y);bottom=max(bottom,y)
            for n in (p-1 if x else -1,p+1 if x<w-1 else -1,p-w,p+w):
                if 0<=n<w*h and not seen[n] and a[n]>=96: seen[n]=1;q.append(n)
        if count>400:parts.append((count,(left,top,right+1,bottom+1)))
    print(path.name,sorted(parts,key=lambda p:(p[1][1]//200,p[1][0])))
