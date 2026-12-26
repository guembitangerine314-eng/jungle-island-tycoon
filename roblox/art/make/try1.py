import sys; sys.path.insert(0, '/home/claude/mesh')
from trees import *; from shot import *; import time
t = time.time(); M = {}; items = []
for var in range(3):
    for lod in range(3):
        T, L = finish(*canopy(var, lod)); M[f't{var}{lod}'], M[f'l{var}{lod}'] = T, L
        x = (var - 1) * 34 + 0; z = -lod * 40
        for k, m in (('t', T), ('l', L)):
            if m.tris: items.append(dict(mesh=f'{k}{var}{lod}', p=[x, 0, z]))
        print(var, lod, 'trunk', T.tris, 'crown', L.tris, 'verts', len(T.v), len(L.v))
print('built', round(time.time() - t, 1))
M2 = {k: v for k, v in M.items() if v.tris}
with Studio() as s:
    print(s.shot('/home/claude/mesh/a.jpg', M2, [i for i in items if i['p'][2] == 0], (0, 9, 78), (0, 21, 0), ground='#4f8a3a', shadow=70, size=(1500, 850)))
    print(s.shot('/home/claude/mesh/b.jpg', M2, items, (0, 40, 120), (0, 14, -40), ground='#4f8a3a', shadow=110, size=(1500, 850)))

    print(s.shot('/home/claude/mesh/c.jpg', M2, [i for i in items if i['p'][2] == 0], (12, 4, 26), (0, 30, 0), ground='#4f8a3a', shadow=70, size=(1000, 850), fov=75))
print('done', round(time.time() - t, 1))
