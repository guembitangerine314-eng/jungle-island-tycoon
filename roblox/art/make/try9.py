import sys; sys.path.insert(0, '/home/claude/mesh')
from landart import *; from shot import *
M, X = shapes(); print({n: m.tris for n, m in M.items()}, [len(p) for p in paths()])
M['g1'] = patch(FALL[0], FALL[2], 130, 4, FALL); M['g2'] = patch(PIT[0], PIT[2], 330, 6, PIT); L = lambda n, **k: dict(mesh=n, p=[0, 0, 0], neon=n in ('cLava', 'cLake', 'cRainbow'), **k)
with Studio() as s:
    s.shot('/home/claude/mesh/f0.jpg', M, [L('g1'), L('cFall'), L('cStrands'), L('cFoam')], (120, 40, 70), (-10, 46, -6), ground=None, shadow=160, size=(1500, 1000), fov=55)
    s.shot('/home/claude/mesh/f1.jpg', M, [L('g2'), L('cLava'), dict(mesh='cLake', p=[0, 196.6, 0], neon=True)], (330, 330, 300), (0, 130, 0), ground=None, shadow=500, size=(1500, 1000), fov=50)
