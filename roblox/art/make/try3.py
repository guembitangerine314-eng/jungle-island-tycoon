import sys; sys.path.insert(0, '/home/claude/mesh')
from under import *; from shot import *
M = {k: f() for k, f in UNDER.items()}; print({k: m.tris for k, m in M.items()})
T, L = build('Bamboo', 0); print('bamboo', T.tris, L.tris); M['bt'], M['bl'] = T, L
items = [dict(mesh=k, p=[(i % 7) * 7 - 21, 0, -(i // 7) * 8]) for i, k in enumerate(UNDER)]
with Studio() as s:
    s.shot('/home/claude/mesh/u.jpg', M, items, (0, 9, 17), (0, .5, -6), ground='#5a8f3f', shadow=34, size=(2000, 1100), fov=62)
    s.shot('/home/claude/mesh/bam.jpg', M, [dict(mesh='bt'), dict(mesh='bl')], (0, 8, 44), (0, 15, 0), ground='#5a8f3f', shadow=34, size=(700, 800), fov=50)
