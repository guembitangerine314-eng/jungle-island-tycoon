import sys; sys.path.insert(0, '/home/claude/mesh')
from trees import *; from shot import *; import time
t = time.time(); M, items = {}, []; ks = list(KINDS); 
for i, k in enumerate(ks):
    out = []
    for lod in range(3):
        T, L = build(k, lod); out.append(T.tris + L.tris); x = (i % 8) * 34 - 119; z = -(i // 8) * 95 - lod * 30
        for q, m in (('T', T), ('C', L)):
            if m.tris: M[f'{k}{q}{lod}'] = m; items.append(dict(mesh=f'{k}{q}{lod}', p=[x, 0, z], color='#ff9ac0' if k == 'Blossom' and q == 'C' else '#fff'))
    print(k, out)
print('built', round(time.time() - t, 1))
with Studio() as s:
    print(s.shot('/home/claude/mesh/all.jpg', M, items, (0, 120, 160), (0, 0, -90), ground='#5a8f3f', shadow=220, size=(2000, 1200), fov=62))
    near = [i for i in items if i['mesh'].endswith('0') and i['mesh'][-2] in 'TC']
    for n, z in enumerate((0, -95, -190)):
        row = [dict(i, p=[i['p'][0], 0, 0]) for i in near if i['p'][2] == z]
        if row: s.shot(f'/home/claude/mesh/row{n}.jpg', M, row, (0, 14, 118 if z != -190 else 60), (0, 19 if z != -190 else 4, 0), ground='#5a8f3f', shadow=150, size=(2000, 760), fov=70)
print('done', round(time.time() - t, 1))
