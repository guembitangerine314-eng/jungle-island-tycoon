# The two sights of the island that stand on its ground: the waterfall and the volcano's lava. World coordinates, minus an anchor.
from props import *
from land import height, H as _H
FALL = V(-286.9, 0, -305.9); DIR = V(.9112, 0, .4119); ACROSS = V(-DIR[2], 0, DIR[0])     # foot of the fall, the way the water runs, across it
LINE = np.array([(-108, 98.0), (-78, 98.1), (-65, 97.4), (-57, 95.2), (-48.4, 91.2), (-40.7, 87.4), (-34.1, 84.6), (-27.6, 80.6), (-22.1, 75.6), (-18.6, 71.4), (-15.4, 66.4), (-12.2, 58.6), (-8.6, 42.0), (-5.4, 24.0), (-3.0, 10.0), (-1.0, .4)])
PIT = V(610, 0, -570)
def _grid(m, P, C, flip=False):
    a, b = P.shape[:2]; v = P.reshape(-1, 3); f = np.array(sum([[[i * b + j, (i + 1) * b + j, i * b + j + 1], [i * b + j + 1, (i + 1) * b + j, (i + 1) * b + j + 1]] for i in range(a - 1) for j in range(b - 1)], [])); f = f[:, ::-1] if flip else f; m.add(v, f, C.reshape(-1, 3), normals(v, f)); return f
def _at(s): return np.interp(s, np.linspace(0, 1, len(LINE)), LINE[:, 0]), np.interp(s, np.linspace(0, 1, len(LINE)), LINE[:, 1])
def wide(u): return np.interp(u, [-108, -78, -60, -20, 0], [6, 7.5, 10, 13, 17])
def fall():
    m = Mesh(); rows, cols = 26, 19; S = np.linspace(0, 1, rows); P, C = np.zeros((rows, cols, 3)), np.zeros((rows, cols, 3)); deep, mid_, foam = H('2f9fc4'), H('7fd3ea'), H('ffffff')
    for i, s in enumerate(S):
        u, y = _at(s); w = wide(u)
        for j, k in enumerate(np.linspace(-1, 1, cols)):
            bulge = (1 - k * k); steep = np.clip((-u < 40) * 1. + .15, 0, 1); lump = .55 * np.sin(j * 2.4 + i * .35) * steep; q = FALL + DIR * (u + bulge * 2.2 * steep + lump) + ACROSS * k * w; q[1] = y + bulge * .9 + .25 * np.sin(j * 1.7) - .7 * abs(k) ** 4
            if abs(k) < .75: q[1] = max(q[1], float(height(q[0], q[2])) + .5)
            P[i, j] = q - FALL; stream = .5 + .5 * np.sin(j * 2.1 + .8 * np.sin(i * .5)) + .28 * noise(np.array([[j * .9, i * .22, 0]]), 3)[0]; white = np.clip(stream * .75 + .55 * np.exp(-(y / 9) ** 2) + .35 * np.exp(-((u + 34) / 10) ** 2) - .15, 0, 1) * (.25 + .75 * steep); C[i, j] = mix(mix(deep, mid_, .5 + .5 * bulge), foam, white)
    _grid(m, P, C, True); m.n = unit(m.n + V(0, .35, 0) + DIR * .4); return m
def strands():
    m = Mesh(); rng = np.random.RandomState(4)
    for r in range(20):
        k0 = -.92 + 1.84 * (r + rng.uniform(.1, .9)) / 20; w = rng.uniform(.28, .95); s0 = rng.uniform(.30, .72); s1 = min(1., s0 + rng.uniform(.22, .6)); out = rng.uniform(.6, 1.7); P = np.zeros((9, 3, 3)); C = np.zeros((9, 3, 3))
        for i, s in enumerate(np.linspace(s0, s1, 9)):
            u, y = _at(s); t = i / 8
            for j, e in enumerate((-1, 0, 1)): x = k0 * wide(u) + e * w * (.06 + .94 * np.sin(np.pi * min(1, t * .97 + .02)) ** .7) + .5 * np.sin(t * 5 + r); P[i, j] = DIR * (u + (1 - k0 * k0) * 2.2 + out + .35 * (e == 0)) + ACROSS * x + V(0, y + 1.2, 0); C[i, j] = mix(H('c8f0fa'), H('ffffff'), .5 + .5 * (e == 0))
        _grid(m, P, C); _grid(m, P, C, True)
    return m
def foam():
    m = Mesh(); rng = np.random.RandomState(6)
    for i in range(15):
        a = rng.uniform(-1.45, 1.45); R = rng.uniform(1, 9) + 5 * abs(np.sin(a)); s = rng.uniform(1.5, 3.4) * (1.2 - .045 * R); c = DIR * (np.cos(a) * R + 1.5) + ACROSS * np.sin(a) * R * 1.75 + V(0, .1, 0); v, f, n = ellipsoid(c, s * V(1.25, .72, 1.25), 1, amp=.22, seed=i); m.add(v, f, mix(H('9fdcee'), H('ffffff'), np.clip(n[:, 1] * .7 + .55, 0, 1)), n)
    return m
def rainbow():
    m = Mesh(); cols = [H(c) for c in ('ff4d4d', 'ff9f3a', 'ffe84a', '58d86a', '3fa8ff', '8a5cff')]; k = 30; t = np.linspace(.02, np.pi - .02, k)
    P = np.zeros((k, 7, 3)); C = np.zeros((k, 7, 3))
    for i, a in enumerate(t):
        for j in range(7): R = 44 - j * 1.15; P[i, j] = ACROSS * np.cos(a) * R + V(0, np.sin(a) * R - 2, 0) + DIR * 16; C[i, j] = cols[min(j, 5)]
    _grid(m, P, C); _grid(m, P, C, True); return m
def paths():
    """five streams from the rim down the slope, each a list of (x, z)"""
    out = []
    for k, a0 in enumerate((.35, 1.75, 2.95, 4.15, 5.35)):
        d = V(np.cos(a0), 0, np.sin(a0)); r = np.arange(40, 170, 2.); hs = height(PIT[0] + d[0] * r, PIT[2] + d[2] * r); r0 = r[np.argmax(hs)]; p = PIT + d * (r0 - 6); line = [p[[0, 2]]]; rng = np.random.RandomState(k + 3); ph = rng.uniform(0, 6)
        for i in range(90):
            g = np.array([height(p[0] + 5, p[2]) - height(p[0] - 5, p[2]), 0, height(p[0], p[2] + 5) - height(p[0], p[2] - 5)]) / 10; o = unit((p - PIT) * V(1, 0, 1)); s = np.cross(UP, o); dn = unit(-g + o * .25 + s * .42 * np.sin(i * .33 + ph) + 1e-9) if i > 3 else o; q = p + unit(dn * V(1, 0, 1)) * 4.
            if float(height(q[0], q[2])) < 26 or np.linalg.norm(g) < .10 and i > 12: break
            p = q; line.append(p[[0, 2]])
        out.append(np.array(line))
    return out
def lava():
    m = Mesh(); W = []
    for k, L in enumerate(paths()):
        n = len(L); t = np.linspace(0, 1, n); T = np.gradient(L, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); S = np.stack([-T[:, 1], T[:, 0]], 1); w = 4.7 + 2.3 * noise(np.stack([t * 9 + k * 5, t * 0, t * 0], 1), 3) + 3.6 * np.clip((t - .82) / .18, 0, 1) + 2 * np.clip((.12 - t) / .12, 0, 1); w = w * np.clip((1 - t) * 14, .25, 1); W.append((L, w)); P = np.zeros((n, 7, 3)); C = np.zeros((n, 7, 3)); crust, red, hot, white = H('5a1408'), H('e23a0a'), H('ff8a1c'), H('ffe48a')
        for j, e in enumerate((-1.25, -.9, -.45, 0, .45, .9, 1.25)):
            x = L + S * (w * e)[:, None]; h = height(x[:, 0], x[:, 1]); hc = height(L[:, 0], L[:, 1]); lift = (-.7, .75, 1.15, 1.3, 1.15, .75, -.7)[j]; P[:, j] = np.stack([x[:, 0], np.maximum(h, hc - 1.5 * abs(e) - .5) + lift if abs(e) < 1 else h + lift, x[:, 1]], 1) - PIT
            q = noise(np.stack([t * n * .55 + k * 7, np.full(n, e * 1.7), t * 0], 1), 5) + .6 * noise(np.stack([t * n * 1.3, np.full(n, e * 3.), t * 0 + k], 1), 8); g = np.clip(1.05 - abs(e) * .95 + .42 * q, 0, 1); C[:, j] = np.where(g[:, None] < .35, mix(crust, red, g / .35), np.where(g[:, None] < .7, mix(red, hot, (g - .35) / .35), mix(hot, white, (g - .7) / .3)))
        _grid(m, P, C, True)
    return m, W
def lake():
    """the crater's lake: dark plates on glowing rock"""
    from scipy.spatial import Voronoi
    m = Mesh(); rng = np.random.RandomState(12); R = 61.; k = 40; a = np.arange(k) * 2 * np.pi / k; v = np.vstack([[0, 0, 0], np.stack([np.cos(a) * R, a * 0, np.sin(a) * R], 1)]); f = np.array([[0, 1 + (i + 1) % k, 1 + i] for i in range(k)]); m.add(v, f, np.vstack([H('fff0a0'), np.tile(H('ff7a18'), (k, 1))]), np.tile(UP, (k + 1, 1)))
    p = []; 
    while len(p) < 74: q = rng.uniform(-R, R, 2); (np.linalg.norm(q) < R - 3 and all(np.linalg.norm(q - o) > 9.5 for o in p)) and p.append(q); rng.uniform() < .0002 and p.append(q)
    p = np.array(p); far = np.stack([np.cos(a) * R * 1.9, np.sin(a) * R * 1.9], 1); V_ = Voronoi(np.vstack([p, far]))
    for i in range(len(p)):
        reg = V_.regions[V_.point_region[i]]
        if -1 in reg or not reg: continue
        poly = V_.vertices[reg]; c = poly.mean(0); r = np.linalg.norm(c); poly = c + (poly - c) * rng.uniform(.80, .90); poly = np.array([q if np.linalg.norm(q) < R - 1.5 else q * (R - 1.5) / np.linalg.norm(q) for q in poly]); gone = rng.uniform() < .16 + .25 * (r < 20)
        if gone: continue
        an = np.arctan2(poly[:, 1] - c[1], poly[:, 0] - c[0]); poly = poly[np.argsort(-an)]; n = len(poly); y = .35 + rng.uniform(0, .35); v = np.vstack([[c[0], y + .15, c[1]], np.stack([poly[:, 0], np.full(n, y), poly[:, 1]], 1), np.stack([c[0] + (poly[:, 0] - c[0]) * 1.04, np.full(n, 0.), c[1] + (poly[:, 1] - c[1]) * 1.04], 1)]); f = [[0, 1 + q, 1 + (q + 1) % n] for q in range(n)] + [[1 + q, 1 + n + q, 1 + (q + 1) % n] for q in range(n)] + [[1 + (q + 1) % n, 1 + n + q, 1 + n + (q + 1) % n] for q in range(n)]; f = np.array(f); fn = np.cross(v[f[0][1]] - v[f[0][0]], v[f[0][2]] - v[f[0][0]]); f = f if fn[1] > 0 else f[:, ::-1]; d = rng.uniform(.7, 1.3); m.add(v, f, np.vstack([H('3a1512') * d, np.tile(H('581a10') * d, (n, 1)), np.tile(H('ff5a10'), (n, 1))]), np.tile(UP, (2 * n + 1, 1)))
    return m
def shapes():
    M = dict(cFall=fall(), cStrands=strands(), cFoam=foam(), cRainbow=rainbow(), cLava=lava()[0], cLake=lake()); X = dict(cFall=dict(m='SmoothPlastic'), cStrands=dict(m='SmoothPlastic'), cFoam=dict(m='SmoothPlastic'), cRainbow=dict(m='Neon'), cLava=dict(m='Neon'), cLake=dict(m='Neon')); return M, X
def luau():
    """where the lava runs, for the server: Shared/Lava.luau"""
    out = []
    for L, w in lava()[1]: k = sorted({*range(0, len(L), 2), len(L) - 1}); out.append('{ ' + ', '.join(f'{L[i][0]:.0f}, {L[i][1]:.0f}, {w[i]:.1f}' for i in k) + ' }')
    open('/home/claude/rbx/src/Shared/Lava.luau', 'w').write('''-- Baked by art/make/landart.py: the lava running down the volcano. Each stream is x, z, half its width, x, z, ...
local streams = {
\t%s,
}
local Lava = { centre = Vector3.new(610, 0, -570), reach = 460 }

-- is (x, z) on a stream, or within `margin` studs of one
function Lava.near(x: number, z: number, margin: number): boolean
\tif (x - Lava.centre.X) ^ 2 + (z - Lava.centre.Z) ^ 2 > Lava.reach ^ 2 then
\t\treturn false
\tend
\tfor _, s in streams do
\t\tfor i = 4, #s, 3 do
\t\t\tlocal ax, az, bx, bz = s[i - 3], s[i - 2], s[i], s[i + 1]
\t\t\tlocal dx, dz = bx - ax, bz - az
\t\t\tlocal t = math.clamp(((x - ax) * dx + (z - az) * dz) / math.max(dx * dx + dz * dz, 1e-6), 0, 1)
\t\t\tlocal w = s[i - 1] + (s[i + 2] - s[i - 1]) * t + margin
\t\t\tif (ax + dx * t - x) ^ 2 + (az + dz * t - z) ^ 2 < w * w then
\t\t\t\treturn true
\t\t\tend
\t\tend
\tend
\treturn false
end

return Lava
''' % ',\n\t'.join(out))
def patch(cx, cz, half, step=4., rel=V(0, 0, 0)):
    """a piece of the ground, for previews"""
    m = Mesh(); n = int(2 * half / step) + 1; x = np.linspace(cx - half, cx + half, n); X_, Z_ = np.meshgrid(x, np.linspace(cz - half, cz + half, n), indexing='ij'); Y = height(X_, Z_); P = np.stack([X_, Y, Z_], -1) - rel; C = np.where((Y < 1)[..., None], H('2f8fb0'), H('8d8474') * 1.); _grid(m, P, C, True); g = m.n[:, 1]; m.c = np.where((g > .8)[:, None], H('5f9640'), m.c); return m
