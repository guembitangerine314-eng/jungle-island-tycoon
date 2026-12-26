# The camp: tent, crates, beds, fences, lanterns, signs, the hub stone. Standing on the origin, front towards -Z.
from weapons import *
W0, W1, W2 = H('5e3f27'), H('9a6b42'), H('c9965f'); D0, D1 = H('4a3020'), H('7a5236'); ROPE = (H('9a7a48'), H('dcc088')); ST0, ST1 = H('6f6c64'), H('b8b2a2')

def plank(m, c, s, c0=W0, c1=W1, R=None, bev=.10, wob=.0, rng=None):
    """a board with worn edges and its own shade"""
    s = np.array(s, float); b = min(bev, s.min() * .3); rng = rng or np.random.RandomState(1); k = rng.uniform(-.14, .14); v, f = [], []
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1): p = np.array([sx, sy, sz]) * s / 2; v += [p - V(sx * b, 0, 0), p - V(0, sy * b, 0), p - V(0, 0, sz * b)]
    v = np.array(v); v = v + rng.uniform(-1, 1, v.shape) * wob
    from scipy.spatial import ConvexHull
    h = ConvexHull(v); f = h.simplices.copy(); fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); bad = (fn * v[f].mean(1)).sum(1) < 0; f[bad] = f[bad][:, ::-1]; q = v[f].reshape(-1, 3); n = np.repeat(unit(np.cross(q[1::3] - q[0::3], q[2::3] - q[0::3])), 3, 0); ax = int(np.argmax(s)); g = noise(np.stack([q[:, ax] * .35 + k * 40, q[:, (ax + 1) % 3] * 3.2, q[:, (ax + 2) % 3] * 3.2], 1), 4) * .22; shade = mix(c0, c1, np.clip(.55 + k + g + .30 * n[:, 1], 0, 1))
    if R is not None: q, n = q @ R.T, n @ R.T
    m.add(q + np.array(c, float), np.arange(len(q)).reshape(-1, 3), shade, n)
def logp(m, a, b, r0, r1=None, sides=8, c0=D0, c1=D1, seed=0, ends=True, n=4, wob=.04):
    a, b = np.asarray(a, float), np.asarray(b, float); rng = np.random.RandomState(seed); t = np.linspace(0, 1, n); p = a + (b - a) * t[:, None] + rng.uniform(-wob, wob, (n, 3)) * np.sin(np.pi * t)[:, None] * 2; r = np.linspace(r0, r0 if r1 is None else r1, n) * (1 + rng.uniform(-.06, .06, n)); v, f, nn, tt, an = tube(p, r, sides, cap=False, shape=lambda q, x: 1 + .05 * np.sin(x * 3 + seed)); m.add(v, f, mix(c0, c1, np.clip(.45 + .30 * noise(np.stack([an * 2.2, tt * 2.0, an * 0 + seed], 1), 3) + .35 * nn[:, 1] + .15 * nn[:, 0], 0, 1)), nn)
    if ends:
        d = unit(b - a)
        for e, s, rr in ((a, -1, r[0]), (b, 1, r[-1])): F = frame(d * s); x = np.arange(sides) * 2 * np.pi / sides; rg = e + rr * .98 * (np.cos(x)[:, None] * F[:, 0] + np.sin(x)[:, None] * F[:, 1]); v = np.vstack([e + d * s * .03, rg]); f = np.array([[0, 1 + i, 1 + (i + 1) % sides] for i in range(sides)]); fn = np.cross(v[f[0][1]] - v[0], v[f[0][2]] - v[0]); m.add(v, f if fn @ (d * s) > 0 else f[:, ::-1], np.vstack([mix(c1, H('f0cf96'), .75), np.tile(mix(c1, H('e2b478'), .5), (sides, 1))]), np.tile(d * s, (sides + 1, 1)))
def ropewrap(m, c, r, h, k=4, seg=9, sd=4):
    for i in range(k): th = np.linspace(0, 2 * np.pi, seg); y = c[1] + (i - (k - 1) / 2) * h / k; v, f, n, t, a = tube(np.stack([c[0] + np.cos(th) * r, np.full(seg, y), c[2] + np.sin(th) * r], 1), h / k * .56, sd, cap=False); m.add(v, f, mix(ROPE[0], ROPE[1], np.clip(n[:, 1] * .5 + .5, 0, 1)), n)
def rope(m, a, b, sag, r=.09, n=9, sides=5):
    t = np.linspace(0, 1, n); p = np.asarray(a, float) + (np.asarray(b, float) - a) * t[:, None]; p[:, 1] -= sag * 4 * t * (1 - t); v, f, nn, tt, an = tube(p, r, sides, cap=False); m.add(v, f, mix(ROPE[0], ROPE[1], np.clip(nn[:, 1] * .5 + .5 + .2 * np.sin(tt * 90), 0, 1)), nn)
def cloth(m, grid, c0, c1, stripes_=None, both_=True):
    """a sheet from a grid of points [i][j]"""
    g = np.array(grid, float); a, b = g.shape[:2]; v = g.reshape(-1, 3); f = np.array(sum([[[i * b + j, (i + 1) * b + j, i * b + j + 1], [i * b + j + 1, (i + 1) * b + j, (i + 1) * b + j + 1]] for i in range(a - 1) for j in range(b - 1)], [])); n = normals(v, f); I, J = np.repeat(np.arange(a), b), np.tile(np.arange(b), a); c = mix(c0, c1, np.clip(.5 + .5 * n[:, 1] + .12 * noise(v * .8, 3), 0, 1))
    if stripes_ is not None: c = np.where(stripes_(I / (a - 1), J / (b - 1))[:, None], mix(H('a83c26'), H('d9583a'), .5), c)
    m.add(v, f, c, n); both_ and m.add(v, f[:, ::-1], c * V(.80, .74, .66), -n)

def tent():
    m = Mesh(); L, Wd, Ht = 13.0, 6.2, 7.4; rng = np.random.RandomState(3); nz = 9
    for s in (-1, 1):   # each side sags between the ridge and the ground pegs, longer at the bottom
        g = [];
        for i in range(8):
            t = i / 7; row = []
            for j in range(nz): z = (j / (nz - 1) - .5) * L * (1 + .06 * t); y = Ht * (1 - t) - .55 * np.sin(np.pi * t) - .22 * np.sin(np.pi * j / (nz - 1)) * (1 - t) + .06 * np.sin(j * 2.1 + i); x = s * (Wd * t + .30 * np.sin(np.pi * t)); row.append((x, max(y, .06), z))
            g.append(row)
        cloth(m, g if s > 0 else [r[::-1] for r in g], H('d6c49a'), H('fff4d6'), lambda u, w: ((w * 8 + .5).astype(int) % 4 == 0) & (u < .98))
    for s in (-1, 1):   # front flaps tied back
        g = [[(s * (t * Wd * .98 * (1 - q) + q * Wd * .98 * (.55 + .45 * t)), max(Ht * (1 - t) * 1.0 - .5 - q * .35, .06), -L * .5 - .06 + .5 * q * np.sin(np.pi * t)) for q in np.linspace(0, 1, 4)] for t in np.linspace(.05, 1, 6)]; cloth(m, g if s < 0 else [r[::-1] for r in g], H('d6c49a'), H('fff4d6'))
    g = [[((u - .5) * 2 * Wd * t, max(Ht * (1 - t) - .35, .06), L * .5 - .1) for u in np.linspace(1, 0, 5)] for t in np.linspace(.05, 1, 5)]; cloth(m, g, H('cdb98c'), H('f2e4bf'))
    logp(m, (0, Ht + .05, -L * .56), (0, Ht + .05, L * .56), .22, seed=2); [logp(m, (s * .9, 0, z), (-s * .35, Ht + .8, z), .20, .16, seed=i) for i, (s, z) in enumerate(((1, -L * .5), (-1, -L * .5), (1, L * .5), (-1, L * .5)))]; [ropewrap(m, (0, Ht + .1, z), .34, .5, 3) for z in (-L * .5, L * .5)]
    for s in (-1, 1):
        for z in (-L * .42, 0, L * .42): rope(m, (s * Wd * .92, .9, z), (s * (Wd + 1.9), .12, z), .02, .05, 3, 4); cone(m, V(s * (Wd + 1.85), -.05, z), unit(V(s * -.2, 1, 0)), .12, .7, 5, D0, D1)
    v, f = ico(1); [m.add(v * V(1.3, .5, .85) + V(x, .42, z), f, mix(c, c * 1.35, np.clip(v[:, 1] * .5 + .5, 0, 1)), v) for x, z, c in ((-1.9, 1.5, H('8a3a2a')), (1.6, 2.6, H('3a5f78')))]; plank(m, (0, .12, 1.4), (6.6, .10, 6.4), H('6a7f4a'), H('9ab068')); return m
def crate():
    m = Mesh(); rng = np.random.RandomState(5); s = 4.0
    for i in range(4): y = .52 + i * .985; [plank(m, (0, y, z * (s / 2 - .12)), (s - .3, .90, .2), W0, W1, rng=rng, wob=.02) for z in (-1, 1)]; [plank(m, (x * (s / 2 - .12), y, 0), (.2, .90, s - .3), W0, W1, rng=rng, wob=.02) for x in (-1, 1)]
    for i in range(4): plank(m, (-1.48 + i * .985, s - .06, 0), (.92, .2, s - .2), W0, W1, rng=rng, wob=.02)
    for x in (-1, 1):
        for z in (-1, 1): plank(m, (x * (s / 2 - .1), s / 2, z * (s / 2 - .1)), (.46, s + .06, .46), D0, D1, rng=rng)
    for y in (.25, s - .28):
        [plank(m, (0, y, z * (s / 2 + .03)), (s - .5, .5, .16), D0, D1, rng=rng) for z in (-1, 1)]; [plank(m, (x * (s / 2 + .03), y, 0), (.16, .5, s - .5), D0, D1, rng=rng) for x in (-1, 1)]
    for z in (-1, 1): plank(m, (0, s / 2, z * (s / 2 + .02)), (.5, 4.4, .14), D0, D1, R=rotm(V(0, 0, 1), 42 * z), rng=rng)
    return m
def barrel():
    m = Mesh(); v, f, n, t, a = lathe([(1.12, 0), (1.30, .55), (1.42, 1.4), (1.42, 2.0), (1.30, 2.85), (1.12, 3.4), (1.0, 3.4), (.98, 3.2), (.02, 3.2)], 14); c = mix(W0, W1, np.clip(.55 + .32 * np.sin(a * 7) + .2 * noise(np.stack([a * 3, v[:, 1] * .7, a * 0], 1), 2), 0, 1)); c = np.where((((np.abs(v[:, 1] - .55) < .05) | (np.abs(v[:, 1] - 2.85) < .05)) & (t < .55))[:, None], c, c); m.add(v, f, c, n); [m.add(*(lambda e: (e[0], e[1], mix(H('3c4048'), H('8a929e'), e[2][:, 0] * .5 + .5), e[2]))(lathe([(r, y - .16), (r + .06, y - .12), (r + .06, y + .12), (r, y + .16)], 14))) for r, y in ((1.28, .6), (1.40, 1.7), (1.28, 2.8))]; return m
def planter():
    m = Mesh(); R = 3.62
    for i in range(2): y = .30 + i * .52; [logp(m, (-R - .25 * (1 - i), y, z * R), (R + .25 * (1 - i), y, z * R), .32, sides=6, seed=i * 4 + z + 2, n=3) for z in (-1, 1)]; [logp(m, (x * R, y + .10, -R - .25 * i), (x * R, y + .10, R + .25 * i), .32, sides=6, seed=i * 4 + x + 9, n=3) for x in (-1, 1)]
    return m
def soil():
    m = Mesh(); k = 9; g = np.linspace(-1, 1, k); X, Z = np.meshgrid(g, g, indexing='ij'); r = np.maximum(np.abs(X), np.abs(Z)); Y = .62 + .62 * (1 - r ** 2.2) + .16 * np.cos(Z * np.pi * 3) * (1 - r ** 3) + .07 * noise(np.stack([X * 4, Z * 4, X * 0], -1), 5); v = np.stack([X * 3.42, Y, Z * 3.42], -1).reshape(-1, 3); f = np.array(sum([[[i * k + j, i * k + j + 1, (i + 1) * k + j], [i * k + j + 1, (i + 1) * k + j + 1, (i + 1) * k + j]] for i in range(k - 1) for j in range(k - 1)], [])); n = normals(v, f); n = n if n[:, 1].sum() > 0 else -n; q = f if np.cross(v[f[0][1]] - v[f[0][0]], v[f[0][2]] - v[f[0][0]])[1] > 0 else f[:, ::-1]; c = mix(H('4a2e1c'), H('8a5a36'), np.clip((v[:, 1] - .7) * 1.0 + .25 * noise(v * 2.6, 3), 0, 1)); m.add(v, q, c, n); rng = np.random.RandomState(8)
    for i in range(3): x, z = rng.uniform(-2.8, 2.8, 2); v, f_, n = ellipsoid(V(x, .72 + .5 * (1 - max(abs(x), abs(z)) / 3.4), z), rng.uniform(.10, .19) * V(1.2, .8, 1), 0); m.add(v, f_, mix(H('8a7a68'), H('c9bca8'), n[:, 1] * .5 + .5), n)
    return m
def locked():
    m = Mesh(); rng = np.random.RandomState(9); [plank(m, (0, 1.18 + i * .02, -2.7 + i * 1.36), (7.5, .24, 1.22), H('6a5a4a'), H('a08c74'), R=rotm(UP, rng.uniform(-3, 3)) @ rotm(V(0, 0, 1), rng.uniform(-1, 1)), rng=rng, wob=.03) for i in range(5)]; [plank(m, (0, 1.42, 0), (8.8, .2, .8), H('5a4a3c'), H('8a7560'), R=rotm(UP, a), rng=rng) for a in (38, -38)]; [m.add(*(lambda e: (e[0], e[1], H('3a3f48'), e[2]))(ellipsoid(V(x, 1.56, z), (.13, .08, .13), 0))) for x, z in ((0, 0), (2.4, 1.9), (-2.4, 1.9), (2.4, -1.9), (-2.4, -1.9))]; return m
def post(): m = Mesh(); logp(m, (0, -.1, 0), (0, 3.5, 0), .44, .38, 7, seed=3, n=3); ropewrap(m, (0, 2.75, 0), .46, .55, 3, 7, 3); return m
def ropeline():
    """one stud long, sagging; stretched along Z in the game, so every ring stays upright"""
    m = Mesh(); k, sd = 9, 4; t = np.linspace(0, 1, k); a = np.arange(sd) * 2 * np.pi / sd + .785; P = np.array([[(np.cos(x) * .11, -.85 * 4 * q * (1 - q) + np.sin(x) * .11, q - .5) for x in a] for q in t]); v = P.reshape(-1, 3); n = np.tile(np.stack([np.cos(a), np.sin(a), a * 0], 1), (k, 1)); f = np.array([x for i in range(k - 1) for j in range(sd) for x in ([i * sd + j, i * sd + (j + 1) % sd, (i + 1) * sd + j], [i * sd + (j + 1) % sd, (i + 1) * sd + (j + 1) % sd, (i + 1) * sd + j])])
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); bad = (fn * n[f].mean(1)).sum(1) < 0; f[bad] = f[bad][:, ::-1]; m.add(v, f, mix(ROPE[0], ROPE[1], np.clip(n[:, 1] * .5 + .5, 0, 1)), n); return m
def pillar(): m = Mesh(); logp(m, (0, -.6, 0), (0, 4.1, 0), .95, .85, 9, seed=6, n=5); return m
def lantern():
    m, g = Mesh(), Mesh(); ir = (H('2f3238'), H('7a818c')); turned(m, [(.02, .0), (.42, .0), (.46, .10), (.34, .16)], 8, *ir); turned(m, [(.36, 1.02), (.50, 1.08), (.30, 1.34), (.10, 1.44), (.02, 1.46)], 8, *ir); [tb(m, [(np.cos(a) * .36, .1, np.sin(a) * .36), (np.cos(a) * .38, 1.08, np.sin(a) * .38)], .04, 4, *ir) for a in np.arange(4) * np.pi / 2 + .785]; th = np.linspace(0, np.pi, 7); tb(m, np.stack([np.cos(th) * .22, 1.42 + np.sin(th) * .30, th * 0], 1), .035, 4, *ir); v, f, n = ellipsoid(V(0, .56, 0), (.24, .38, .24), 1); g.add(v, f, mix(H('ff9a2a'), H('fff2b0'), np.clip((v[:, 1] - .2) * 1.3, 0, 1)), n); return m, g
def torch():
    m, g = Mesh(), Mesh(); k = 9; p = curve([(0, -.6, 0), (.04, 3, 0), (0, 6.2, 0)], k); v, f, n, t, a = tube(p, np.where(np.arange(k) % 2 == 0, .24, .19), 7, cap=False); m.add(v, f, mix(H('8a7a35'), H('e2cf7a'), np.clip(.4 + .3 * (np.repeat(np.arange(k), 7) % 2) + .3 * n[:, 0], 0, 1)), n); v, f, n, t, a = lathe([(.20, 5.9), (.42, 6.3), (.58, 6.9), (.50, 6.95), (.30, 6.5), (.02, 6.45)], 9); m.add(v, f, mix(D0, W1, np.clip(.5 + .5 * np.sin(a * 9), 0, 1)), n); ropewrap(m, (0, 5.85, 0), .28, .5, 3)
    for r, h, c0, c1, s in ((.40, 1.7, H('ff2a04'), H('ff9420'), 0), (.27, 1.15, H('ff8a18'), H('ffd860'), 1)): v, f, n, t, a = lathe([(.02, 0), (r, .22 * h), (r * .92, .42 * h), (r * .42, .78 * h), (.02, h)], 8, shape=lambda q, x: 1 + .12 * np.sin(x * 3 + s)); v = v + V(0, 6.6, 0); v[:, 0] += .10 * np.sin((v[:, 1] - 6.6) * 2.6); g.add(v, f, mix(c0, c1, t), n)
    return m, g
def campfire():
    m, g = Mesh(), Mesh(); rng = np.random.RandomState(11)
    for i in range(11): a = i * 2 * np.pi / 11; v, f = ico(1); s = rng.uniform(.42, .58); q = v * V(1.1, .8, 1) * s * (1 + .2 * noise(v * 1.6 + i, 3))[:, None]; w = q[f].reshape(-1, 3); n = np.repeat(unit(np.cross(w[1::3] - w[0::3], w[2::3] - w[0::3])), 3, 0); m.add(w + V(np.cos(a) * 1.9, .22, np.sin(a) * 1.9), np.arange(len(w)).reshape(-1, 3), mix(ST0, ST1, np.clip(n[:, 1] * .5 + .5, 0, 1)), n)
    v, f, n = ellipsoid(V(0, .02, 0), (1.6, .16, 1.6), 1); m.add(v, f, H('3a322c'), n); [logp(m, (np.cos(a) * 1.35, .18, np.sin(a) * 1.35), (np.cos(a) * -.1, 1.35, np.sin(a) * -.1), .17, .14, 6, H('2a1c14'), H('6a4a32'), seed=i) for i, a in enumerate(np.arange(6) * 1.047)]
    for x, z, r, h in ((0, 0, .62, 2.3), (.35, .2, .36, 1.5), (-.32, .15, .34, 1.35), (.05, -.38, .34, 1.6)): v, f, n, t, a = lathe([(.02, 0), (r, .22 * h), (r * .9, .42 * h), (r * .4, .78 * h), (.02, h)], 7); v[:, 0] += .12 * np.sin(v[:, 1] * 2.4 + x * 9); g.add(v + V(x, .3, z), f, mix(H('ff2404'), H('ffa028'), np.clip(t * .8 + (np.abs(x) < .01) * .12, 0, 1)), n)
    for i in range(3): a = i * 2.09 + .6; logp(m, (np.cos(a) * 4.2 - np.sin(a) * 1.7, .55, np.sin(a) * 4.2 + np.cos(a) * 1.7), (np.cos(a) * 4.2 + np.sin(a) * 1.7, .55, np.sin(a) * 4.2 - np.cos(a) * 1.7), .60, .56, 9, D0, D1, seed=i + 20)
    return m, g
def table():
    m = Mesh(); rng = np.random.RandomState(12); [plank(m, (0, 2.6, -1.02 + i * .69), (5.4, .26, .66), W0, W1, rng=rng, wob=.02) for i in range(4)]; [logp(m, (x * 2.1, 0, z * 1.1), (x * 2.2, 2.5, z * .9), .18, .15, 6, seed=i) for i, (x, z) in enumerate(((1, 1), (1, -1), (-1, 1), (-1, -1)))]; k = 7; g = [[((u - .5) * 3.1, 2.78 + .10 * max(0, abs(u - .5) * 2 - .8) * 5, (w - .5) * 1.9 - .1) for u in np.linspace(0, 1, k)] for w in np.linspace(0, 1, 3)]; cloth(m, g, H('d9c48c'), H('f7e8bd'), None); [m.add(*(lambda e: (e[0] * V(1, .1, 1) + V(x, 2.86, z), e[1], c, np.tile(UP, (len(e[0]), 1))))(ico(0)[0:2] and (ico(1)[0] * s, ico(1)[1]))) for x, z, s, c in ((-.5, -.2, .42, H('6fa05a')), (.35, .15, .55, H('7fb068')), (.9, -.45, .2, H('c0563a')))]; v, f, n = ellipsoid(V(2.0, 2.95, .5), (.42, .14, .42), 1); m.add(v, f, mix(H('a87a1e'), H('ffe08a'), n[:, 1] * .5 + .5), n); [plank(m, (x, 2.9 + i * .22, -.75), (.9, .2, 1.2), c, c * 1.25, R=rotm(UP, r), rng=rng) for i, (x, c, r) in enumerate(((-2.0, H('7a2f28'), 8), (-2.0, H('2f5f6a'), -12), (-2.0, H('8a7a3a'), 5)))]; return m
def flags():
    m = Mesh(); L = 24.; n = 13; t = np.linspace(0, 1, n); p = np.stack([(t - .5) * L, -1.9 * 4 * t * (1 - t), t * 0], 1); v, f, nn, tt, a = tube(p, .07, 4, cap=False); m.add(v, f, ROPE[1], nn); C = [H('e2553a'), H('f7c548'), H('3fa7a0'), H('f4ead0'), H('5a8f3f')]
    for i in range(16): u = (i + .7) / 16.4; q = V((u - .5) * L, -1.9 * 4 * u * (1 - u), 0); w = .52; h = 1.25; vs = np.array([q + V(-w, 0, .02), q + V(w, 0, .02), q + V(.06 * np.sin(i), -h, .12 * np.cos(i * 1.7))]); c = np.array([C[i % 5], C[i % 5], C[i % 5] * .82]); m.add(vs, [[0, 2, 1], [0, 1, 2]], c, np.tile(V(0, .2, -1), (3, 1)))
    return m
def rail(): m = Mesh(); logp(m, (0, 0, -.5), (0, 0, .5), .30, .28, 6, W0, W1, seed=4, n=4, wob=.0); return m
def fence(): m = Mesh(); logp(m, (0, -.5, 0), (0, 4.6, 0), .52, .46, 7, D0, D1, seed=7, n=3); [ropewrap(m, (0, y, 0), .55, .30, 1, 7, 3) for y in (1.5, 3.1)]; return m
def hay():
    m = Mesh(); rng = np.random.RandomState(13); v, f, n = Clay(.5).cap((-1.6, 1.15, 0), (1.6, 1.15, 0), 1.1).mesh(260, 30); m.add(v * V(1, 1, 1), f, mix(H('b88f3a'), H('f0cf72'), np.clip(n[:, 1] * .5 + .5 + .3 * noise(v * V(1, 6, 6), 2), 0, 1)), n); [ropewrap(m, (0, 0, 0), .01, .01, 1) for _ in ()]; th = np.linspace(0, 2 * np.pi, 13); [m.add(*(lambda e: (e[0], e[1], mix(H('8a5a2a'), H('c98f4a'), .5), e[2]))(tube(np.stack([np.full(13, x), 1.15 + np.cos(th) * 1.14, np.sin(th) * 1.14], 1), .07, 4, cap=False))) for x in (-.9, .9)]; P, N = scatter(m.v, m.n, m.f[:260], 60, rng); shingles(m, (P, N), .55, .10, lambda p, n: mix(H('d9ae4a'), H('ffe89a'), rng.uniform(0, 1)), lambda p, n: rng.normal(0, 1, 3), rng, lift=.7, both_=True); return m
def trough():
    m = Mesh(); rng = np.random.RandomState(14); [plank(m, (0, 1.0, z * .95), (6.4, 1.5, .24), W0, W1, R=rotm(V(1, 0, 0), z * 12), rng=rng) for z in (-1, 1)]; [plank(m, (x * 3.1, 1.0, 0), (.26, 1.7, 2.2), D0, D1, rng=rng) for x in (-1, 1)]; plank(m, (0, .35, 0), (6.2, .24, 1.7), W0, W1, rng=rng); v = np.array([[-3, 1.35, -.95], [3, 1.35, -.95], [3, 1.35, .95], [-3, 1.35, .95]]); m.add(v, [[0, 2, 1], [0, 3, 2]], np.array([H('2f8fb0'), H('5fc6dc'), H('2f8fb0'), H('5fc6dc')]), np.tile(UP, (4, 1))); return m
def sign():
    m = Mesh(); rng = np.random.RandomState(15); [logp(m, (x * 4.6, -7.6, .1), (x * 4.6, 2.5, .1), .42, .36, seed=i + 30) for i, x in enumerate((-1, 1))]; [plank(m, (rng.uniform(-.12, .12), 1.12 - i * 1.12, 0), (11.2, 1.06, .36), W0, W1, rng=rng, wob=.03) for i in range(3)]; [plank(m, (0, y, -.10), (11.9, .42, .44), D0, D1, rng=rng) for y in (1.86, -1.86)]; [ropewrap(m, (x * 4.6, 2.05, .1), .44, .4, 3) for x in (-1, 1)]
    for i in range(9): a = i * .7; x = -5.6 + i * .35; lf(m, (x, 1.95 + .2 * np.sin(i * 2), -.25), unit(V(np.cos(a), .3 * np.sin(a * 2) - .3, -.5)), .85, .5, GN, bend=-20, nu=2)
    return m
def board():
    m = Mesh(); rng = np.random.RandomState(16); [logp(m, (x * 7.6, -9.6, 0), (x * 7.6, 7.6, 0), .62, .52, 9, seed=i + 40) for i, x in enumerate((-1, 1))]; logp(m, (-8.6, 6.5, 0), (8.6, 6.5, 0), .42, .40, seed=44); [ropewrap(m, (x * 7.6, 6.4, 0), .66, .8, 4) for x in (-1, 1)]; [plank(m, (0, y, 0), (14.6, .5, .9), D0, D1, rng=rng) for y in (-6.1, 6.05)]
    for s in (-1, 1):  # thatched roof
        for r in range(4):
            for i in range(23): t = r / 3; x = (i + .5 * (r % 2)) / 22.5 * 19.6 - 9.8; b = V(x, 9.0 - t * 1.75, s * (.15 + t * 2.0)); lf(m, b, unit(V(rng.uniform(-.06, .06), -.62, s * .8)), rng.uniform(1.35, 1.7), 1.05, (H('8a6a2f'), H('d9b45e'), H('f5de98')), bend=6, nu=2, nv=1, up=V(0, .8, s * .6), both=False)
    logp(m, (-9.7, 9.05, 0), (9.7, 9.05, 0), .26, .26, 6, seed=46); [logp(m, (x * 7.6, 7.4, 0), (x * 7.6, 9.1, 0), .3, .26, 6, seed=48) for x in (-1, 1)]
    for x in (-1, 1): [m.add(*(lambda e: (e[0], e[1], mix(ST0, ST1, np.clip(e[2][:, 1] * .5 + .5, 0, 1)), e[2]))(ellipsoid(V(x * 7.6 + np.cos(a) * .95, -8.85, np.sin(a) * .95), (.6, .42, .55), 1, amp=.2, seed=int(a * 3)))) for a in np.arange(5) * 1.257]
    return m
def hubstone():
    m = Mesh(); rng = np.random.RandomState(17); R = [0, 2.6, 5.4, 8.4, 11.6, 15.0, 18.2, 20.0]
    def block(r0, r1, a0, a1, y, c):
        g = .10; r0, r1 = r0 + g, r1 - g; da = g / max(r1, 1); a = np.linspace(a0 + da, a1 - da, 4); top = [V(np.cos(x) * r, y, np.sin(x) * r) for r in (r0, r1) for x in a]; low = [V(np.cos(x) * (r1 + .05), y - .55, np.sin(x) * (r1 + .05)) for x in a]; v = np.array(top); f = sum([[[i, i + 1, i + 4], [i + 1, i + 5, i + 4]] for i in range(3)], []); f = np.array(f); fn = np.cross(v[f[0][1]] - v[f[0][0]], v[f[0][2]] - v[f[0][0]]); f = f if fn[1] > 0 else f[:, ::-1]; m.add(v, f, c * (1 + rng.uniform(-.05, .05, (8, 1))), np.tile(UP, (8, 1)))
        if r1 > 19: w = np.array(top[4:] + low); f = sum([[[i, i + 1, i + 4], [i + 1, i + 5, i + 4]] for i in range(3)], []); f = np.array(f); n = unit(w * V(1, 0, 1)); fn = np.cross(w[f[0][1]] - w[f[0][0]], w[f[0][2]] - w[f[0][0]]); f = f if fn @ n[0] > 0 else f[:, ::-1]; m.add(w, f, c * .8, n)
    A, B_, C_ = H('b9ae94'), H('8f8a78'), H('cfa24a')
    for i in range(7):
        k = (6, 10, 14, 18, 24, 28, 32)[i]
        for j in range(k): a0, a1 = j * 2 * np.pi / k + i * .2, (j + 1) * 2 * np.pi / k + i * .2; c = mix(A, B_, rng.uniform(0, 1)); c = mix(c, H('7fa05a'), .55 * (rng.uniform() < .14)); c = C_ * 1.0 if i == 0 or (i == 3 and j % 3 == 0) else c; c = mix(c, H('d9583a'), .55) if i == 5 and j % 4 == 0 else c; block(R[i], R[i + 1], a0, a1, .02 + rng.uniform(0, .05), c)
    k = 40; a = np.arange(k) * 2 * np.pi / k; v = np.vstack([[0, -.12, 0], np.stack([np.cos(a) * 19.95, a * 0 - .12, np.sin(a) * 19.95], 1)]); f = np.array([[0, 1 + (i + 1) % k, 1 + i] for i in range(k)]); m.add(v, f, H('5a5a44'), np.tile(UP, (k + 1, 1))); return m
def pot():
    m = Mesh(); turned(m, [(.02, 0), (.62, 0), (.95, .7), (1.0, 1.2), (.78, 1.55), (.90, 1.75), (.74, 1.75), (.62, 1.5), (.02, 1.45)], 12, H('9a4a2a'), H('e08a58')); rng = np.random.RandomState(18)
    for i in range(7): a = i * 2.4; r = .12 + .10 * i ** .5; frond(m, V(np.cos(a) * r, 1.5, np.sin(a) * r), a, 1.0, 1.5, .35, 4, 1.7, (hexc('1f6a34'), hexc('8fd04a')), saw=.35, lean=.35, tipw=.03)
    for i in range(6): a = i * 1.05; petals(m, V(np.cos(a) * .55, 2.35 + .25 * (i % 2), np.sin(a) * .55), unit(V(np.cos(a) * .6, 1, np.sin(a) * .6)), 6, .42, (H('ff5f93'), H('ffb21f'))[i % 2], H('ffe27a'), (H('ffc0d6'), H('ffe987'))[i % 2])
    return m
def boards(m, x0, x1, z0, z1, depth, rng, cuts=2, y=.05, c0=W0, c1=W2):
    """rows of floor boards with dark gaps, each its own height and shade; top faces only"""
    k = int(round((z1 - z0) / depth)); d = (z1 - z0) / k; g, b = .05, .10
    for i in range(k):
        e = np.sort(rng.uniform(.18, .82, cuts)) if cuts else np.array([]); e = np.concatenate([[0], e, [1]]) if cuts < 2 or e[1] - e[0] > .16 else np.array([0, e[0], 1]); X = x0 + (x1 - x0) * e
        for a_, b_ in zip(X[:-1], X[1:]):
            h = y + rng.uniform(-.03, .05); za, zb = z0 + i * d + g, z0 + (i + 1) * d - g; xa, xb = a_ + g, b_ - g; top = np.array([[xa + b, h, za + b], [xb - b, h, za + b], [xb - b, h, zb - b], [xa + b, h, zb - b]]); low = np.array([[xa, h - .16, za], [xb, h - .16, za], [xb, h - .16, zb], [xa, h - .16, zb]]); sh = rng.uniform(.25, .95); col = mix(c0, c1, np.clip(sh + rng.uniform(-.16, .16, 4), 0, 1)); m.add(top, [[0, 2, 1], [0, 3, 2]], col, np.tile(UP, (4, 1)))
            for q in range(4): w = (q + 1) % 4; v = np.array([top[q], top[w], low[w], low[q]]); n = unit(np.cross(v[1] - v[0], v[2] - v[0])); n = n if n[1] > 0 else -n; f = [[0, 1, 2], [0, 2, 3]]; fn = np.cross(v[1] - v[0], v[2] - v[0]); m.add(v, f if fn @ n > 0 else [[0, 2, 1], [0, 3, 2]], np.vstack([col[q] * .82, col[w] * .82, col[w] * .42, col[q] * .42]), np.tile(n, (4, 1)))
def deck():
    m = Mesh(); rng = np.random.RandomState(21); boards(m, -24, 24, -20, 20, 2.0, rng); R = .72; y = -.42
    for a, b in (((-24.9, y, -20.1), (-6.3, y, -20.1)), ((6.3, y, -20.1), (24.9, y, -20.1)), ((-24.9, y, 20.1), (24.9, y, 20.1))): logp(m, a, b, R, R * .95, 7, seed=int(abs(a[0]) + b[2] + 30), n=5 if b[0] - a[0] > 30 else 3, wob=.05)
    for x in (-24.1, 24.1): logp(m, (x, y - .30, -21.0), (x, y - .30, 21.0), R, R * .95, 7, seed=int(x) + 90, n=5, wob=.05)
    for x in (-24.1, 24.1):
        for z in (-20.1, 20.1): ropewrap(m, (x, y + .15, z), .98, 1.0, 3, 8, 3)
    return m
def ramp():
    m = Mesh(); rng = np.random.RandomState(22); L = 16.76; boards(m, -5.7, 5.7, -L / 2, L / 2, 1.68, rng, 0); [logp(m, (x * 6.0, -.18, -L / 2 - .5), (x * 6.0, -.18, L / 2 + .2), .46, .44, 7, seed=70 + x, n=4) for x in (-1, 1)]; [plank(m, (0, .16, -L / 2 + 2.4 + i * 3.35), (11.0, .20, .34), D0, D1, rng=rng) for i in range(4)]; return m
def way():
    m = Mesh(); rng = np.random.RandomState(23); [logp(m, (x * 7.0, -8.4, .4), (x * 6.9, 4.6, .4), .58, .48, 8, seed=80 + x, n=4) for x in (-1, 1)]; [plank(m, (0, y, 0), (13.6, .55, .95), D0, D1, rng=rng) for y in (-2.85, 2.85)]; [plank(m, (x * 6.65, 0, 0), (.5, 5.6, .9), D0, D1, rng=rng) for x in (-1, 1)]; [ropewrap(m, (x * 6.95, 3.6, .4), .62, .7, 3, 9, 3) for x in (-1, 1)]; plank(m, (0, 4.75, .2), (16.4, .34, 2.6), W0, W1, rng=rng, wob=.04); plank(m, (0, 5.05, .2), (14.8, .3, 1.7), W0, W1, rng=rng, wob=.04)
    for x in (-1, 1): [m.add(*(lambda e: (e[0], e[1], mix(ST0, ST1, np.clip(e[2][:, 1] * .5 + .5, 0, 1)), e[2]))(ellipsoid(V(x * 7.0 + np.cos(a) * .85, -7.1, .4 + np.sin(a) * .85), (.55, .42, .5), 1, amp=.2, seed=int(a * 3)))) for a in np.arange(4) * 1.571]
    return m
def grey(m):  # the same shape in greys, for the Gilded Camp
    q = Mesh(); q.v, q.n, q.f, q.g = m.v, m.n, m.f, m.g; l = m.c @ V(.3, .55, .15); lo, hi = np.percentile(l, 3), np.percentile(l, 97); q.c = np.repeat((np.clip((l - lo) / max(hi - lo, .05), 0, 1) * .4 + .6)[:, None], 3, 1); return q
def shapes():
    M, X = {}, {}
    def put(n, m, mat='Plaster', d=2.2, ground=0., g=False, **k): m.bake(d, 40, .03, ground=ground, dark=(.52, .50, .56), power=.8); m.sky(.10); m.clean(); M['c' + n] = m; X['c' + n] = dict(m=mat, **k); g and (M.__setitem__('c' + n + 'N', grey(m)), X.__setitem__('c' + n + 'N', dict(m='SmoothPlastic', **k)))
    put('Tent', tent(), 'Fabric', 4.); put('Crate', crate(), h=1); put('Barrel', barrel(), h=1); put('Planter', planter(), g=True); put('Soil', soil(), 'Grass'); put('Locked', locked()); put('Deck', deck(), 'Wood', 1.2, ground=None, g=True); put('Ramp', ramp(), 'Wood', 1.2, ground=None, g=True); put('Way', way(), ground=-7.2); put('Post', post(), g=True); put('Rope', ropeline(), g=True, ground=None); put('Pillar', pillar(), 'Rock', g=True); put('Table', table(), h=1); put('Flags', flags(), 'Fabric', ground=None); put('Rail', rail(), g=True, ground=None); put('Fence', fence(), g=True); put('Hay', hay(), h=1); put('Trough', trough(), h=1); put('Sign', sign(), g=True, ground=-7.5); put('Board', board(), ground=-9.); put('Hub', hubstone(), 'Rock', 3., ground=None); put('Pot', pot())
    for n, fn in (('Lantern', lantern), ('Torch', torch), ('Fire', campfire)): a, b = fn(); put(n, a, d=1.6); M['c' + n + 'G'] = b.clean(); X['c' + n + 'G'] = dict(m='Neon')
    return M, X
