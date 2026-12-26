import sys; sys.path.insert(0, '/home/claude/mesh')
from trees import *; from shot import *
M, A, B, S = {}, [], [], []
ks = [k for k in KINDS if k[:4] != 'Rock' and k != 'Canopy2']; W = 31
for i, k in enumerate(ks):
    T, L = build(k, 0); M[k + 'T'], M[k + 'C'], M[k + 'S'] = T, L, shade(k); x = (i - (len(ks) - 1) / 2) * W
    for q in 'TCS':
        if M[k + q].tris: (A if q != 'S' else S).append(dict(mesh=k + q, p=[x, 0, 0], color='#ff9ac0' if k == 'Blossom' and q == 'C' else '#fff'))
print({k: M[k + 'S'].tris for k in ks})
with Studio() as s:
    for n, it in (('a', A), ('b', A + S), ('c', S)): s.shot(f'/home/claude/mesh/s{n}.jpg', {i['mesh']: M[i['mesh']] for i in it}, it, (0, 12, 210), (0, 26, 0), ground='#5a8f3f', shadow=230, size=(2400, 560), fov=30)
