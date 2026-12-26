import sys; sys.path.insert(0, '/home/claude/mesh')
from landmarks import *; from shot import *
M, X = shapes(); print({n: m.tris for n, m in M.items()}); L = lambda n, x=0, z=0, y=0, r=0: dict(mesh=n, p=[x, y, z], rot=[0, r, 0], neon=n.endswith('G'))
for i, (s, y) in enumerate(((68, 0), (54, 5), (40, 10), (26, 15))): m = Mesh(); v = np.array([[x, y_, z] for x in (-1, 1) for y_ in (0, 1) for z in (-1, 1)], float) * V(s / 2, 5, s / 2) + V(0, y, 0); from scipy.spatial import ConvexHull; h = ConvexHull(v); f = h.simplices; fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); bad = (fn * (v[f].mean(1) - v.mean(0))).sum(1) < 0; f[bad] = f[bad][:, ::-1]; q = v[f].reshape(-1, 3); m.add(q, np.arange(len(q)).reshape(-1, 3), H('3a3830')); M[f'core{i}'] = m
B = [(6.2, 10, 52), (-6.2, 10, 52), (17.5, 15, 17.5), (-17.5, 15, 17.5), (17.5, 15, -17.5), (-17.5, 15, -17.5)]
T = [L('cTemple')] + [L(f'core{i}') for i in range(4)] + [L(n, x, z, y) for x, y, z in B for n in ('cBrazier', 'cBrazierG')] + [L('cIdol', 0, 0, 21.8), L('cIdolG', 0, 0, 21.8), L('cColumn', 40, 45), L('cPlinth', 40, 45), L('cRubble', 46, 40, 1)]
with Studio() as s:
    s.shot('/home/claude/mesh/t0.jpg', M, T, (62, 30, 92), (0, 12, 6), ground='#6f9f48', shadow=120, size=(1600, 1000), fov=48)
    s.shot('/home/claude/mesh/t1.jpg', M, [L('cWreck', 0, 0, 5.2)], (26, 17, 40), (-1, 8, 0), ground='#e6d3a0', shadow=70, size=(1600, 1000), fov=48)
    s.shot('/home/claude/mesh/t2.jpg', M, [L('cRowboat', 0, 0, 1.6), L('cChest', 11, 1, r=2.6), L('cIdol', 17, 0), L('cIdolG', 17, 0), L('cBrazier', 22, 0), L('cBrazierG', 22, 0)], (10, 9, 20), (10, 1.5, 0), ground='#e6d3a0', shadow=40, size=(1600, 700), fov=50)
