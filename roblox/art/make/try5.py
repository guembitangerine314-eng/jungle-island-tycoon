import sys; sys.path.insert(0, '/home/claude/mesh')
from animals import *; from shot import *; import time
which = sys.argv[1:] ; t = time.time(); M, items = {}, []; row, x = [], 0
for fn in LAND + (WATER if 'WATER' in globals() else []):
    if which and fn.__name__ not in which: continue
    t0 = time.time(); b = fn(); m = finish_beast(b); tr = sum(len(b.groups[u[0]].f) for u in b.uses); print(b.id, 'tris', tr, 'meshes', len(m), round(time.time() - t0, 1)); row.append((b, m))
def draw(row, out, sc=None, az=.6, size=(2000, 620)):
    its, M, x = [], {}, 0
    for b, m in row:
        k = 6. / max(b.h, b.l * .75); 
        for n, q in m.items(): M[b.id + n] = q
        for name, j, at, yaw, s in b.uses: R = rotm(UP, np.degrees(az) + 180 + 0); p = (R @ (at * k)); its.append(dict(mesh=b.id + name, p=[float(p[0] + x), float(p[1]), float(p[2])], rot=[0, np.radians(np.degrees(az) + 180), 0], s=float(k * s)))
        x += 9
    c = (x - 9) / 2; S.shot(out, M, its, (c, 5.5, 31 + max(0, len(row) - 4) * 6), (c, 2.6, 0), ground='#6f9d4c', shadow=40, size=size, fov=36, sky='#b5dcef', hemi=1.9)
with Studio() as S:
    for i in range(0, len(row), 5): draw(row[i:i + 5], f'/home/claude/mesh/an{i // 5}.jpg')
print('done', round(time.time() - t, 1))
