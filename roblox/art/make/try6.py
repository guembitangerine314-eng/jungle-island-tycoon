import sys; sys.path.insert(0, '/home/claude/mesh')
from weapons import *; from shot import *
M, X = shapes(); print({n: m.tris for n, m in M.items()}); items = []
for r, kind in enumerate(('sword', 'axe', 'rod')):
    for t in range(6):
        for k in 'MKG':
            n = f'w_{kind}{t}{k}'
            if n in M: items.append(dict(mesh=n, p=[t * 4.2 - 10.5 + (r == 1) * 0, 0, 0], rot=[0, 1.35 if kind != 'rod' else 1.2, 0], neon=k == 'G', rough=.35 if k == 'M' else .8, row=r))
with Studio() as s:
    for r in range(3): s.shot(f'/home/claude/mesh/w{r}.jpg', M, [i for i in items if i['row'] == r], (0, 3.4, 24), (0, 2.6, 0), shadow=20, size=(2000, 720), fov=26 if r < 2 else 30, sky='#7fa8a0', sunDir=[.4, .6, .8])
