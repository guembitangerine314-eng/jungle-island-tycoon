import sys; sys.path.insert(0, '/home/claude/mesh')
from props import *; from shot import *
M, X = shapes(); print({n: m.tris for n, m in M.items() if n[-1] != 'N'}); L = lambda n, x, z, y=0, r=0: dict(mesh=n, p=[x, y, z], rot=[0, r, 0], neon=n.endswith('G'))
A = [L('cTent', -22, -4, r=.5), L('cCrate', -9, 1), L('cBarrel', -4.5, 1), L('cPlanter', 3, -1), L('cSoil', 3, -1), L('cPlanter', 13, -1), L('cSoil', 13, -1), L('cLocked', 13, -1), L('cPost', 19.5, 0), L('cPillar', 22, 0), L('cLantern', 24.5, 0), L('cLanternG', 24.5, 0), L('cTorch', 27.5, 0), L('cTorchG', 27.5, 0)]
B = [L('cHub', 0, -12, .6), L('cBoard', 0, -28, 9), L('cSign', -20, -6, 7.5), L('cFire', 20, 0), L('cFireG', 20, 0), L('cTable', 8, 6), L('cHay', -9, 7), L('cTrough', -1, 9), L('cPot', 14, 8), L('cFlags', 0, -9, 12), L('cFence', -27, 2), L('cFence', -33, 2)]
C = [L('cDeck', 0, 0, 5), L('cRamp', 0, -28, 2.5)] + [L('cPillar', x, z) for x in (-22, 0, 22) for z in (-18, 18)] + [L(n, -15 + c * 10, -12 + r * 8, 5) for r in range(3) for c in range(4) for n in (('cPlanter', 'cSoil') if r * 4 + c < 7 else ('cPlanter', 'cSoil', 'cLocked'))] + [dict(mesh='cTent', p=[-14, 5, 13.4], rot=[0, 0, 0], s=.82), L('cCrate', 17, 15, 5), L('cBarrel', 12.6, 16, 5), L('cTable', 5, 15, 5), L('cPot', -12, -18, 5), L('cPot', 12, -18, 5), L('cSign', -9, -38, 7), L('cTorch', 7.6, -19.4, 5), L('cTorchG', 7.6, -19.4, 5), L('cTorch', -7.6, -19.4, 5), L('cTorchG', -7.6, -19.4, 5), L('cFire', 17, -29), L('cFireG', 17, -29)] + [L('cPost', x, z, 5) for x in (-23, 23) for z in (-19, -6.3, 6.3, 19)] + [L('cWay', -34, -30, 7.2)]
with Studio() as s:
    s.shot('/home/claude/mesh/c0.jpg', M, A, (0, 12, 30), (1, 2, 0), ground='#5a8f3f', shadow=45, size=(2000, 800), fov=40)
    s.shot('/home/claude/mesh/c1.jpg', M, B, (0, 16, 40), (0, 4, -6), ground='#5a8f3f', shadow=55, size=(2000, 1000), fov=46)
    s.shot('/home/claude/mesh/c2.jpg', M, C, (-22, 22, -58), (0, 5, -8), ground='#5a8f3f', shadow=70, size=(2000, 1100), fov=44)
    s.shot('/home/claude/mesh/c3.jpg', M, C, (0, 11, -17), (1, 5, 10), ground='#5a8f3f', shadow=70, size=(2000, 1000), fov=70)
