# Bakes src/Shared/MapData.luau from the island data (terr.npz: H height, M material, B biome on a 1152 x 1152 grid of 4 studs).
# Part 1: the paper map. Part 2: dry walking ways from the camps to the outer rings. Part 3: writes the module.
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
d=np.load('terr.npz'); H=d['H']; M=d['M']; N=1152
cls=np.full((N,N),4,np.uint8)
mat={0:3,1:4,2:2,3:7,4:4,5:5,6:6,7:8,8:5,9:2,10:2}
for k,v in mat.items(): cls[M==k]=v
wet=H<0
cls[wet]=0
cls[wet&(H>-13)]=1
# soften every kind and let the strongest win: smooth outlines, no specks. Lava and water keep a little more weight.
weight=[1,1.12,1.2,1,1,1,1,.95,2.4]
score=np.stack([gaussian_filter((cls==k).astype(np.float32),3.2)*weight[k] for k in range(9)])
g=score.argmax(0).astype(np.uint8)
ROWS,COLS=192,1152
rh=N/ROWS
rowsRuns=[]; frames=0
for r in range(ROWS):
    line=g[int((r+.5)*rh)].copy()
    # drop runs narrower than 5 cells (20 studs), except lava
    changed=True
    while changed:
        changed=False
        runs=[]; s=0
        for c in range(1,COLS+1):
            if c==COLS or line[c]!=line[s]: runs.append([s,c,int(line[s])]); s=c
        for n,(a,b,k) in enumerate(runs):
            if b-a<5 and k!=8 and len(runs)>1:
                line[a:b]=runs[n-1][2] if n>0 else runs[1][2]; changed=True; break
    while runs and runs[0][2]==0: runs.pop(0)
    while runs and runs[-1][2]==0: runs.pop()
    rowsRuns.append(runs); frames+=(len(runs)+8)//9
print('rows',sum(1 for r in rowsRuns if r),'frames',frames,'runs',sum(map(len,rowsRuns)))
def enc(v): return chr(48+v//64)+chr(48+v%64)
lines=[''.join(enc(a)+str(k) for a,b,k in runs)+(enc(runs[-1][1])+'.' if runs else '') for runs in rowsRuns]
open('minismooth.txt','w').write('\n'.join(lines)); print(len('\n'.join(lines)),'characters')
P=np.array([(150,184,180),(180,206,194),(238,220,172),(202,208,136),(140,172,108),(176,166,150),(112,104,98),(156,148,106),(230,112,58)],float)
def render(px):
    im=np.zeros((px,px,3)); im[:]=P[0]
    for y in range(px):
        r=min(ROWS-1,int((y+.5)/px*ROWS)); runs=rowsRuns[r]
        if not runs: continue
        for a,b,k in runs: im[y,int(a/COLS*px):int(b/COLS*px)]=P[k]
    return im
full=render(1119)
Image.fromarray(full.astype(np.uint8)).save('full_smooth.png')
def win(x,z,studs=700):
    px=1119; c=int((x+2304)/4608*px); r=int((z+2304)/4608*px); h=int(studs/4608*px/2)
    return Image.fromarray(full[max(0,r-h):r+h,max(0,c-h):c+h].astype(np.uint8)).resize((510,510),Image.NEAREST)
o=Image.new('RGB',(1040,510)); o.paste(win(407,941),(0,0)); o.paste(win(-60,250),(525,0)); o.save('cmp2.png')
import numpy as np, heapq
d=np.load('terr.npz'); H=d['H']; M=d['M']; B=d['B']
hx,hz=407.36,941.10
N=1152
def ij(x,z): return int((z+2304)/4), int((x+2304)/4)
zz,xx=np.mgrid[0:N,0:N]; X=xx*4-2304+2; Z=zz*4-2304+2
D=np.hypot(X-hx,Z-hz)
gz,gx=np.gradient(H,4)
slope=np.hypot(gx,gz)
walk=(H>0.3)&(slope<0.9)
swim=(H<=0.3)
INF=1e18
cost=np.where(walk,1.0,np.where(swim,6.0,40.0))*(1+slope*1.5)
dist=np.full((N,N),INF); prev={}
s=ij(hx,hz); dist[s]=0; q=[(0.0,s)]
nb=[(-1,0,1),(1,0,1),(0,-1,1),(0,1,1),(-1,-1,1.414),(-1,1,1.414),(1,-1,1.414),(1,1,1.414)]
while q:
    c,(i,j)=heapq.heappop(q)
    if c>dist[i,j]: continue
    for di,dj,w in nb:
        a,b=i+di,j+dj
        if 0<=a<N and 0<=b<N:
            nc=c+w*4*cost[a,b]
            if nc<dist[a,b]: dist[a,b]=nc; prev[(a,b)]=(i,j); heapq.heappush(q,(nc,(a,b)))
np.save('pathcost.npy',dist)
def best(rmin,rmax,exclude=None):
    m=(D>=rmin)&(D<=rmax)&walk&(H>2)&(slope<0.35)
    v=np.where(m,dist,INF); k=np.unravel_index(np.argmin(v),v.shape); return k
def path(k):
    p=[k]
    while p[-1]!=s: p.append(prev[p[-1]])
    return p[::-1]
for name,a,b in (('deep',715,760),('lost',1415,1460)):
    k=best(a,b); p=path(k)
    wet=sum(1 for i,j in p if H[i,j]<=0.3); steep=sum(1 for i,j in p if slope[i,j]>=0.9)
    L=sum(4*np.hypot(p[n+1][0]-p[n][0],p[n+1][1]-p[n][1]) for n in range(len(p)-1))
    print(name,'x',X[k],'z',Z[k],'h',round(float(H[k]),1),'walk length',round(L),'wet cells',wet,'steep cells',steep)
    # a few way points
    print([ (int(X[q]),int(Z[q])) for q in p[::40]])
# several entrances by direction
import math
for name,r in (('deep',735),('lost',1435)):
    for ang in range(0,360,30):
        x=hx+math.cos(math.radians(ang))*r; z=hz+math.sin(math.radians(ang))*r
        if abs(x)<2300 and abs(z)<2300:
            i,j=ij(x,z); print(name,ang,round(x),round(z),'h',round(float(H[i,j]),1),'cost',round(dist[i,j]) if dist[i,j]<INF else None)
import numpy as np, math
exec(open('ways.py').read().split("for name,a,b in")[0])
def smooth(k):
    p=np.array([(X[q],Z[q]) for q in path(k)],float)
    for _ in range(12):
        s2=p.copy(); s2[1:-1]=(p[:-2]+p[1:-1]*2+p[2:])/4
        # never smooth onto water or a cliff
        for n in range(1,len(p)-1):
            i,j=ij(*s2[n])
            if walk[i,j]: p[n]=s2[n]
    out=[p[0]]; acc=0
    for a,b in zip(p[:-1],p[1:]):
        acc+=np.hypot(*(b-a))
        if acc>=24: out.append(b); acc=0
    out.append(p[-1]); return out
kd=best(715,760); kl=best(1415,1460)
deep=smooth(kd)
# the way on to the Lost Lands starts where the first path ends
full=smooth(kl)
near=min(range(len(full)),key=lambda n:np.hypot(*(full[n]-deep[-1])))
lost=full[near:]
def text(pts): return ', '.join('%d, %.1f, %d'%(round(x),float(H[ij(x,z)]),round(z)) for x,z in pts)
print(len(deep),len(lost)); 
rows=open('minismooth.txt').read()
open('/home/claude/rbx/src/Shared/MapData.luau','w').write('''-- Baked from the island's terrain by tools/bake_map.py: a small paper map and the dry ways from the camps to the outer rings.
-- map: one line per row of 24 studs, north first. Each run is two characters for where it starts (1/1152 of the width) and one for what it is.
local MapData = {}
MapData.WORLD_HALF = 2304
MapData.ROWS, MapData.COLUMNS = 192, 1152
MapData.KINDS = 9 -- sea, shallows, sand, open grass, jungle, rock, black rock, swamp, lava
MapData.map = [==[
'''+rows+''']==]
-- x, height, z of a dot every 24 studs or so
MapData.toDeep = { '''+text(deep)+''' }
MapData.toLost = { '''+text(lost)+''' }
return MapData
''')
