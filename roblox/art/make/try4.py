import sys; sys.path.insert(0, '/home/claude/mesh')
from plants import *; from shot import *; import time
t = time.time(); M, X = shapes(); print('built', round(time.time() - t, 1)); tot = {}
for n, m in M.items():
    if n[-1] != 'N': tot[n[2:-1]] = tot.get(n[2:-1], 0) + m.tris
print(tot); items = []
for i, fn in enumerate(SHAPES):
    for k in 'KBG':
        n = f'p_{fn.__name__}{k}'
        if n in M: items.append(dict(mesh=n, p=[(i % 6) * 8 - 20, 0, 0], neon=k == 'G', rough=.45 if k == 'B' else .95, row=i // 6))
with Studio() as s:
    for r in range(4): s.shot(f'/home/claude/mesh/p{r}.jpg', M, [i for i in items if i['row'] == r], (0, 5.5, 29), (0, 2.9, 0), ground='#5a8f3f', shadow=30, size=(2000, 640), fov=40, sky='#a7d5ee')
print('done', round(time.time() - t, 1))
