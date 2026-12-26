# The forest: every species as trunk + crown at three levels of detail (near, mid, far). Sizes in studs, standing on the origin.
import numpy as np
from meshlib import *

BARK = dict(warm=(rgb(74, 50, 36), rgb(128, 92, 62)), pale=(rgb(120, 104, 84), rgb(196, 180, 150)), dark=(rgb(58, 42, 34), rgb(104, 78, 56)))
MOSS = rgb(96, 128, 52)

def bark_col(v, n, t, a, tone, moss=0., streak=.5, seed=0):
    lo, hi = BARK[tone]
    k = .5 + .5 * noise(np.stack([a * 1.6 + seed, v[:, 1] * .12, a * 0], 1), seed)
    k = np.clip(k * streak + (1 - streak) * .5 + .22 * (n @ unit(V(.55, .5, .35))), 0, 1)
    c = mix(lo, hi, k)
    if moss: m = smooth(moss, moss * .1, v[:, 1]) * np.clip(.45 + .6 * noise(v * .35, seed + 3) + .4 * n[:, 1], 0, 1); c = mix(c, MOSS, m * .85)
    return c

REC = None
def note(*a): REC is not None and REC.append(a)
def trunk(m, path, r0, r1, sides=8, butt=0, fins=5, tone='warm', moss=6., n=7, seed=0, flare=1.):
    p = curve(path, n); t = np.linspace(0, 1, n); H = p[-1][1]
    # more rings near the ground, where the roots flare
    p = curve(path, 24); y = p[:, 1]; want = np.concatenate([[path[0][1]], H * np.linspace(0, 1, n) ** 1.7]); n += 1; t = np.linspace(0, 1, n); idx = np.interp(want, y, np.arange(24)); p = np.stack([np.interp(idx, np.arange(24), p[:, k]) for k in range(3)], 1)
    up = np.maximum(want, 0); r = r0 + (r1 - r0) * (up / H) ** .8; r = r * (1 + .55 * flare * np.exp(-np.maximum(want, -.8) / 1.6)); r[-1] *= .35
    note('path', p, r / (1 + .55 * flare * np.exp(-np.maximum(want, -.8) / 1.6))); ph = np.random.RandomState(seed).uniform(0, 6)
    shp = (lambda t_, a: 1 + butt * np.exp(-np.interp(t_, t, up) / (2.2 + butt * 1.3)) * np.clip(np.cos((a + ph) * fins), 0, 1) ** 1.5) if butt else None
    v, f, nn, tt, a = tube(p, r, sides, shp, cap=False)
    m.add(v, f, bark_col(v, nn, tt, a, tone, moss, seed=seed), nn)
    return p

def limb(m, a, b, r0, r1, sag=.0, sides=5, n=4, tone='warm', seed=0):
    a, b = np.asarray(a, float), np.asarray(b, float); c = (a + b) / 2 + V(0, -sag, 0) * np.linalg.norm(b - a)
    v, f, nn, t, an = tube(curve([a, c, b], n), np.linspace(r0, r1, n), sides, cap=False)
    m.add(v, f, bark_col(v, nn, t, an, tone, seed=seed), nn)

def crown(m, clumps, pal, leaves, size, blob_sub=1, rng=None, centre=None, droop=.55, lift=.42, inner=.86, wide=.58, lod=0, shade=.0):
    """clumps: [(centre, radii)]. Dark soft cores with leaves laid over them like shingles, tips free at the lower edge."""
    [note('blob', np.array(c, float), np.broadcast_to(r, 3).astype(float)) for c, r in clumps]; rng = rng or np.random.RandomState(1); lo, mid_, hi, tip = [np.asarray(c, float) for c in pal]
    C = np.array([c for c, _ in clumps], float); Rr = np.array([np.broadcast_to(r, 3) for _, r in clumps], float)
    cen = C.mean(0) if centre is None else np.asarray(centre, float); y0, y1 = (C - Rr)[:, 1].min(), (C + Rr)[:, 1].max()
    def inside(p, skip, k=.93):
        out = np.zeros(len(p), bool)
        for j in range(len(C)):
            if j != skip: out |= (((p - C[j]) / (Rr[j] * k)) ** 2).sum(1) < 1
        return out
    for i in range(len(C)):
        v, f, n = ellipsoid(C[i], Rr[i] * inner, blob_sub, amp=.13, freq=.30, seed=i + 3)
        dead = inside(v, i, .84)[f].all(1); f = f[~dead]
        h = (v[:, 1] - y0) / (y1 - y0); base = mix(lo * .7 + mid_ * .3, mid_, np.clip(h * .7 + n[:, 1] * .3 + .1 + np.clip(-n[:, 1], 0, 1) * .5, 0, 1)); nn = unit(n * .7 + unit(v - cen) * .5)
        if leaves <= 0: base = mix(base, mix(mid_, hi, np.clip(h + .15, 0, 1)), np.clip(n[:, 1] * .6 + .45, 0, 1))
        if len(f): m.add(v, f, base * (1 - shade), nn)
        cnt = int(leaves * (Rr[i][0] * Rr[i][2] / 50) ** .75 + .5)
        if cnt <= 0: continue
        d = fib(cnt, .35, rng); nrm = unit(d / Rr[i]); p = C[i] + d * Rr[i] * inner * rng.uniform(.93, .99, (cnt, 1)); keep = ~inside(p, i, .93); d, nrm, p = d[keep], nrm[keep], p[keep]; k = len(p)
        if not k: continue
        out = unit((p - cen) * V(1, 0, 1) + 1e-6); g = out * 1.0 + V(0, -droop, 0) + rng.normal(0, .40, (k, 3)); g = g - nrm * (g * nrm).sum(1, keepdims=True); g = unit(unit(g) + nrm * lift * np.clip(1.25 - nrm[:, 1:2], .35, 1))
        side = unit(np.cross(nrm, g)); L = size * rng.uniform(.75, 1.25, k)[:, None]; W = L * wide; q = p + g * L * .42
        b = p; l = q - side * W * .5 - nrm * W * .12; r = q + side * W * .5 - nrm * W * .12; t = p + g * L - V(0, .10, 0) * L
        h = np.clip((p[:, 1] - y0) / (y1 - y0), 0, 1); ny = nrm[:, 1]
        tone = np.clip(h * .45 + ny * .36 + .26 + rng.normal(0, .11, k), 0, 1); col = np.where(tone[:, None] < .5, mix(lo * .35 + mid_ * .65, mid_, tone * 2), mix(mid_, hi, tone * 2 - 1))
        rim = np.clip(np.linalg.norm((p - cen)[:, [0, 2]], axis=1) / (np.abs((C - cen)[:, [0, 2]]).max() + Rr[:, 0].max()), 0, 1); under = np.clip(-ny * 1.6 + .1, 0, 1) * (.35 + .65 * rim)   # light coming through the leaves, seen from below
        col = mix(col, mix(mid_, hi, .55 + .3 * rng.uniform(0, 1, k)), under * .8); tcol = mix(col, tip, .28 + .34 * np.maximum(tone, under * .7))
        N = unit(nrm * .62 + unit(p - cen) * .45 + rng.normal(0, .09, (k, 3)) + V(0, .10, 0))
        vv = np.stack([b, l, t, b, t, r], 1).reshape(-1, 3); cc = np.stack([col * .74, col * .86, tcol * .92, col * .84, tcol, col * 1.06], 1).reshape(-1, 3); nn = np.repeat(N, 6, 0)
        o = np.arange(k)[:, None] * 6; ff = np.concatenate([o + np.array([0, 1, 2]), o + np.array([3, 4, 5])])
        fn = np.cross(vv[ff[:, 1]] - vv[ff[:, 0]], vv[ff[:, 2]] - vv[ff[:, 0]]); flip = (fn * nrm[ff[:, 0] // 6]).sum(1) < 0; ff[flip] = ff[flip][:, ::-1]
        m.add(vv, ff, cc, nn)

def vines(m, spots, rng, col=(rgb(70, 104, 44), rgb(120, 158, 62)), w=.5):
    for (x, y, z, L) in spots:
        k = 4; a = rng.uniform(0, np.pi); s = V(np.cos(a), 0, np.sin(a)); sway = rng.uniform(-.8, .8, 2); ys = np.linspace(0, -L, k); xs = np.stack([sway[0] * (ys / -L) ** 2, ys, sway[1] * (ys / -L) ** 2], 1) + V(x, y, z)
        ww = w * np.array([1, .8, 1.1, .1]); q = np.stack([xs - s * ww[:, None] / 2, xs + s * ww[:, None] / 2], 1).reshape(-1, 3); f = []
        for i in range(k - 1): f += [[2*i, 2*i+1, 2*i+2], [2*i+1, 2*i+3, 2*i+2], [2*i+1, 2*i, 2*i+2], [2*i+3, 2*i+1, 2*i+2]]
        t = np.repeat(np.linspace(0, 1, k), 2); n = np.tile(unit(V(-s[2], .4, s[0])), (len(q), 1)); m.add(q, f, mix(col[0], col[1], t), n)

JUNGLE = (hexc('17402c'), hexc('2f7a35'), hexc('6db33c'), hexc('b4d94f'))
DEEP = (hexc('123a30'), hexc('23683a'), hexc('4c9a3c'), hexc('93c84a'))
SUNNY = (hexc('1f4a26'), hexc('418a34'), hexc('8ac23f'), hexc('d0e65c'))

def canopy(var, lod):
    rng = np.random.RandomState(20 + var); T, L = Mesh(), Mesh()
    if var == 0:   # broad umbrella
        path = [(0, -2, 0), (.4, 9, .2), (-.5, 19, .5), (.2, 27, 0)]; cl = [((0, 34.5, 0), (9.2, 6.6, 9.2)), ((8.6, 30.8, 2.5), (6.9, 5.0, 6.6)), ((-7.8, 31.6, 4.5), (7.2, 5.3, 6.9)), ((-3.8, 30.6, -8.2), (7.0, 5.0, 6.6)), ((5.8, 32.0, -6.6), (6.2, 4.8, 6.0)), ((1.5, 30.2, 8.9), (6.4, 4.7, 6.0))]; pal = JUNGLE
    elif var == 1: # two storeys
        path = [(0, -2, 0), (-.8, 8, .3), (.6, 17, -.4), (0, 28, .3)]; cl = [((0, 37, 0), (8.0, 6.4, 8.0)), ((5.8, 32.6, 4.2), (6.5, 5.0, 6.3)), ((-6.2, 33.2, -2.0), (6.7, 5.2, 6.5)), ((8.0, 24.5, -3.8), (5.6, 4.2, 5.3)), ((-7.6, 23.4, 4.4), (5.8, 4.3, 5.5)), ((-.5, 32.0, -7.4), (6.2, 4.8, 5.9))]; pal = DEEP
    else:          # leaning, one-sided
        path = [(0, -2, 0), (1.2, 8, .4), (3.2, 17, .2), (5.0, 26, -.6)]; cl = [((5.5, 33.2, -.5), (9.0, 6.4, 8.6)), ((13.2, 29.8, 2.0), (6.6, 4.9, 6.3)), ((-2.4, 29.8, 3.0), (6.9, 5.1, 6.5)), ((7.5, 29.2, -8.4), (6.6, 4.8, 6.1)), ((3.5, 29.4, 8.2), (6.3, 4.7, 6.0))]; pal = SUNNY
    if lod == 0:
        e = np.array(path[-1], float); top = trunk(T, path + [tuple(e + V((0, 0, .5)[var], 4.6, 0))], 1.55, .62, 8, butt=1.5, fins=4, n=6, seed=var)
        for i, (c, r) in enumerate(cl[1:]): a = e + V(0, -6.5 + i * .9, 0) * (1 if c[1] > 27 else 1.7); a = np.array([np.interp(a[1], top[:, 1], top[:, 0]), a[1], np.interp(a[1], top[:, 1], top[:, 2])]); limb(T, a, np.array(c) - V(0, r[1] * .35, 0), .55, .28, sag=.06, sides=4, n=3, seed=i)
        crown(L, cl, pal, 125, 3.9, 1, rng, wide=.52)
        vines(L, [(c[0] + r[0] * .6 * np.cos(q), c[1] - r[1] * .55, c[2] + r[2] * .6 * np.sin(q), rng.uniform(5, 10)) for (c, r), q in zip(cl[1:5], rng.uniform(0, 6.3, 4))], rng)
    elif lod == 1:
        v, f, n, t, a = tube(curve([(0, -7, 0)] + path[1:], 3), [2.2, 1.2, .8], 5, cap=False); T.add(v, f, bark_col(v, n, t, a, 'warm', 6., seed=var), n)
        crown(L, cl, pal, 26, 6.6, 0, rng, lod=1, inner=.93, wide=.62)
    else:
        big = [((np.mean([c[0] for c, _ in cl]), np.mean([c[1] for c, _ in cl]), np.mean([c[2] for c, _ in cl])), (12.6, 5.4, 12.0)), (cl[0][0], np.array(cl[0][1]) * .98)]
        crown(L, big, pal, 0, 0, 0 , rng, lod=2, inner=1.0); a, b = (0, -9, 0), path[-1]
        v, f, n, t, an = tube([a, b], [1.5, 1.0], 3, cap=False); L.add(v, f, bark_col(v, n, t, an, 'warm', 6.), n)
    return T, L

def finish(T, L, ground=0., dist=9.):
    # bake shade with trunk and crown together, then split again
    full = Mesh(); a = full.merge(T) if T.tris else slice(0, 0); b = full.merge(L) if L.tris else slice(0, 0)
    full.bake(dist, 40, .15, ground=ground, dark=(.55, .62, .66), power=.8); full.sky(.16)
    if T.tris: T.c = full.c[a]
    if L.tris: L.c = full.c[b]
    return T.clean() if T.tris else T, L.clean() if L.tris else L

# ---------------------------------------------------------------- the other species
WHITE_BLOOM = (hexc('9a8d86'), hexc('c9bfb6'), hexc('f1ebe4'), hexc('ffffff'))     # tinted in the game: pink, orange, yellow, violet
OLIVE = (hexc('3a4a22'), hexc('6d7f33'), hexc('a3ad47'), hexc('d6cf6a'))
SEA = (hexc('17403a'), hexc('2c6b4c'), hexc('5a9a52'), hexc('a3cc62'))
PINE = (hexc('143c3c'), hexc('24605a'), hexc('4a8f6a'), hexc('9cc78a'))
BUSH = (hexc('1d4c2a'), hexc('3b8a36'), hexc('79bf42'), hexc('c4e35c'))

def blossom(lod):
    rng = np.random.RandomState(44); T, L = Mesh(), Mesh(); path = [(0, -2, 0), (-.9, 7, .4), (.5, 15, -.3), (0, 23, 0)]
    cl = [((0, 30, 0), (8.6, 6.0, 8.6)), ((8.0, 26.5, 1.5), (6.4, 4.6, 6.2)), ((-7.6, 27.0, 3.0), (6.6, 4.7, 6.3)), ((-2.0, 26.2, -8.2), (6.5, 4.5, 6.0)), ((3.2, 26.4, 8.0), (6.0, 4.4, 5.7))]
    if lod == 0:
        e = np.array(path[-1], float); top = trunk(T, path + [(0, 27.4, 0)], 1.4, .58, 8, butt=1.2, fins=4, n=6, seed=9, tone='dark')
        for i, (c, r) in enumerate(cl[1:]): a = e + V(0, -7 + i * .8, 0); a = np.array([np.interp(a[1], top[:, 1], top[:, 0]), a[1], np.interp(a[1], top[:, 1], top[:, 2])]); limb(T, a, np.array(c) - V(0, r[1] * .35, 0), .5, .26, sag=.06, sides=4, n=3, tone='dark', seed=i)
        crown(L, cl, WHITE_BLOOM, 135, 3.2, 1, rng, wide=.66, droop=.4)
    elif lod == 1:
        v, f, n, t, a = tube(curve([(0, -7, 0)] + path[1:], 3), [2.0, 1.1, .7], 5, cap=False); T.add(v, f, bark_col(v, n, t, a, 'dark', 6., seed=9), n); crown(L, cl, WHITE_BLOOM, 28, 6.0, 0, rng, lod=1, inner=.93, wide=.7)
    else: crown(L, [((0, 27.6, .5), (11.6, 5.6, 11.4)), ((0, 30, 0), (8.4, 6, 8.4))], WHITE_BLOOM, 0, 0, 0, rng, lod=2, inner=1.)
    return T, L

def emergent(lod):
    rng = np.random.RandomState(31); T, L = Mesh(), Mesh(); path = [(0, -2, 0), (.6, 18, -.4), (-.4, 36, .5), (0, 52, 0)]
    cl = [((0, 60, 0), (11.5, 7.0, 11.5)), ((11, 56.5, 3), (9, 5.6, 8.6)), ((-10.5, 57.5, 5), (9.2, 5.8, 8.8)), ((-6, 55.6, -11), (9, 5.4, 8.4)), ((7, 57, -10), (8.4, 5.2, 8)), ((2.5, 55.2, 12), (8.8, 5.2, 8))]
    if lod == 0:
        e = np.array(path[-1], float); top = trunk(T, path + [(0, 57, 0)], 2.5, 1.2, 10, butt=2.9, fins=5, n=8, seed=4, tone='pale', moss=9., flare=1.2)
        for i, (c, r) in enumerate(cl[1:]): a = e + V(0, -9 + i * 1.4, 0); a = np.array([np.interp(a[1], top[:, 1], top[:, 0]), a[1], np.interp(a[1], top[:, 1], top[:, 2])]); limb(T, a, np.array(c) - V(0, r[1] * .3, 0), .95, .42, sag=.08, sides=5, n=4, tone='pale', seed=i)
        crown(L, cl, DEEP, 108, 4.7, 1, rng, wide=.52)
        vines(L, [(c[0] + r[0] * .5 * np.cos(q), c[1] - r[1] * .55, c[2] + r[2] * .5 * np.sin(q), rng.uniform(12, 24)) for (c, r), q in zip(cl[1:] * 2, rng.uniform(0, 6.3, 7))], rng, w=.6)
    elif lod == 1:
        v, f, n, t, a = tube(curve([(0, -9, 0)] + path[1:], 5), [5.6, 2.9, 2.2, 1.9, 1.5], 6, cap=False); T.add(v, f, bark_col(v, n, t, a, 'pale', 9., seed=4), n); crown(L, cl, DEEP, 20, 8.2, 0, rng, lod=1, inner=.93, wide=.62)
    else:
        crown(L, [((.5, 57.2, .5), (17.5, 6.6, 17.0)), ((0, 60, 0), (11.4, 7, 11.4))], DEEP, 0, 0, 0, rng, lod=2, inner=1.); v, f, n, t, a = tube([(0, -10, 0), path[-1]], [3.4, 1.7], 3, cap=False); L.add(v, f, bark_col(v, n, t, a, 'pale', 9.), n)
    return T, L

def understory(lod):
    rng = np.random.RandomState(52); T, L = Mesh(), Mesh(); path = [(0, -1.5, 0), (.5, 4, .3), (0, 9, -.2), (.3, 12, 0)]
    cl = [((.2, 15.2, 0), (5.2, 4.2, 5.2)), ((3.8, 13.0, 1.6), (3.8, 3.0, 3.6)), ((-3.4, 13.2, -1.8), (3.9, 3.1, 3.7)), ((-.6, 12.4, 3.6), (3.5, 2.8, 3.3))]
    if lod == 0:
        trunk(T, path, .62, .36, 6, butt=.6, fins=3, n=5, seed=2, moss=3.)
        for i, (c, r) in enumerate(cl[1:]): limb(T, (0.2, 8.4 + i * .8, 0), np.array(c) - V(0, r[1] * .3, 0), .24, .14, sides=3, n=3, seed=i)
        crown(L, cl, SUNNY, 118, 2.5, 1, rng, wide=.54)
    elif lod == 1:
        v, f, n, t, a = tube([(0, -4, 0), path[2], path[3]], [.9, .5, .4], 4, cap=False); T.add(v, f, bark_col(v, n, t, a, 'warm', 3.), n); crown(L, cl, SUNNY, 26, 4.2, 0, rng, lod=1, inner=.93, wide=.62)
    else: crown(L, [((0, 14, 0), (6.6, 4.8, 6.4))], SUNNY, 0, 0, 0, rng, lod=2, inner=1.)
    return T, L

def frond(m, base, az, el, length, width, seg, droop, pal, both=True, saw=.55, tipw=.15, lean=.55, rib=None, v_fold=.35):
    """a feather leaf: leaflets as triangles on both sides of an arching rib"""
    lo, hi = pal; d = V(np.cos(az) * np.cos(el), np.sin(el), np.sin(az) * np.cos(el)); side = unit(V(-np.sin(az), 0, np.cos(az))); p = np.asarray(base, float); pts = [p]; a = el; step = length / seg
    for i in range(seg): a -= droop * (.35 + 1.3 * (i + 1) / seg) / seg; p = p + V(np.cos(az) * np.cos(a), np.sin(a), np.sin(az) * np.cos(a)) * step; pts.append(p)
    out = V(np.cos(az), 0, np.sin(az)); pts = np.array(pts); note('frond', pts, side, width); vs, cs, ns, fs, nu_ = [], [], [], [], []; T_ = np.linspace(0, 1, seg + 1)
    for s_ in (-1, 1):
        for i in range(seg):
            t = (i + .5) / seg; w = width * (np.sin(np.pi * min(1, t * .92 + .10)) ** .75) * (1 - t * .35) + tipw; fw = unit(pts[i + 1] - pts[i]); up = np.cross(side, fw); up = up if up[1] > 0 else -up
            tip = pts[i] + fw * (step * (saw + .9) + w * lean) + side * s_ * w - up * w * v_fold; o = len(vs) * 1; q = [pts[i], pts[min(i + 1, seg)] + fw * step * .12, tip]
            n = unit(up * .75 + side * s_ * .30 + out * .55); k = .25 + .6 * t; nu_ += [unit(-up * .55 - out * .5 + side * s_ * .25)] * 3
            for x, c in zip(q, (mix(lo, hi, k * .6), mix(lo, hi, k * .8), mix(lo, hi, min(1, k + .35)))): vs.append(x); cs.append(c); ns.append(n)
            tri = [o, o + 1, o + 2]; fn = np.cross(q[1] - q[0], q[2] - q[0]); tri = tri if fn @ n > 0 else tri[::-1]; fs.append(tri)
    e = pts[-1]; fw = unit(pts[-1] - pts[-2])
    v, c, n, f = np.array(vs), np.array(cs), np.array(ns), np.array(fs)
    m.add(v, f, c, n)
    if both: m.add(v, f[:, ::-1], c * .95 + hi * .10, np.array(nu_))
    if rib is not None:
        r = np.stack([pts + side * rib, pts - side * rib], 1).reshape(-1, 3) + V(0, rib * .4, 0); ff = []
        for i in range(seg): ff += [[2*i, 2*i+1, 2*i+2], [2*i+1, 2*i+3, 2*i+2]]
        m.add(r, ff, mix(hi, V(1, 1, .75), .3), np.tile(V(0, 1, 0), (len(r), 1)))

def palm(lod):
    rng = np.random.RandomState(63); T, L = Mesh(), Mesh(); path = [(0, -2, 0), (1.4, 7, 0), (3.4, 15, .2), (6.4, 24, .3)]; top = np.array(path[-1], float); pal = (hexc('2c6a34'), hexc('a9d14e'))
    n = 9 if lod == 0 else 4 if lod == 1 else 2; p = curve(path, n); sides = 7 if lod == 0 else 4 if lod == 1 else 3
    r = np.interp(np.linspace(0, 1, n), [0, .12, .3, 1], [1.15, .80, .68, .52]); v, f, nn, t, a = tube(p, r, sides, cap=False); band = .5 + .5 * np.sign(np.sin(t * 60)) if lod == 0 else .5
    c = bark_col(v, nn, t, a, 'pale', 2.5, seed=5) * (1 - .10 * np.asarray(band)[..., None] if lod == 0 else 1); (T if lod < 2 else L).add(v, f, c, nn)
    k, seg = ((12, 7), (9, 4), (6, 2))[lod]
    for i in range(k):
        az = i * 2 * np.pi / k + rng.uniform(-.15, .15); el = [.62, .18, .95][i % 3] + rng.uniform(-.1, .1); frond(L, top + V(0, .2, 0), az, el, rng.uniform(10.5, 12.5), 2.7 if lod == 0 else 3.4, seg, 1.75 + .3 * (i % 3 == 2), pal, both=lod < 2, rib=.09 if lod == 0 else None, saw=.6)
    if lod == 0:
        for i in range(4): a = i * 1.6 + .4; v, f, nn = ellipsoid(top + V(np.cos(a) * .85, -.75, np.sin(a) * .85), .62, 1); L.add(v, f, mix(rgb(92, 62, 36), rgb(150, 108, 62), nn[:, 1] * .5 + .5), nn)
    return T, L

def treefern(lod):
    rng = np.random.RandomState(71); T, L = Mesh(), Mesh(); path = [(0, -1.5, 0), (.3, 4, .2), (-.2, 8, 0), (.1, 11, 0)]; top = V(.1, 11, 0); pal = (hexc('1f5a34'), hexc('9fd24a'))
    if lod < 2: v, f, n, t, a = tube(curve(path, 5 if lod == 0 else 3), np.linspace(.62, .5, 5 if lod == 0 else 3), 6 if lod == 0 else 4, cap=True); T.add(v, f, bark_col(v, n, t, a, 'dark', 3., seed=4), n)
    k, seg = ((13, 8), (9, 4), (6, 2))[lod]
    for i in range(k): az = i * 2 * np.pi / k + rng.uniform(-.1, .1); frond(L, top, az, [.75, .4, .1][i % 3], rng.uniform(7.2, 8.6), 1.9 if lod == 0 else 2.4, seg, 1.45, pal, both=lod < 2, rib=.07 if lod == 0 else None, saw=.35, lean=.35)
    return T, L

def banana(lod):
    rng = np.random.RandomState(81); T, L = Mesh(), Mesh(); g0, g1, g2 = hexc('2f7d36'), hexc('7cc443'), hexc('d2ea78')
    if lod < 2: v, f, n, t, a = tube(curve([(0, -1, 0), (.2, 3, 0), (0, 6.2, 0)], 4 if lod == 0 else 2), np.linspace(.62, .34, 4 if lod == 0 else 2), 6 if lod == 0 else 4); T.add(v, f, mix(hexc('8a7a45'), hexc('b7c46a'), t), n)
    k = (9, 7, 5)[lod]
    for i in range(k):
        az = i * 2.4 + rng.uniform(-.2, .2); el = 62 - i * 5.5; d = V(np.cos(az) * np.cos(np.radians(el)), np.sin(np.radians(el)), np.sin(az) * np.cos(np.radians(el))); ln = rng.uniform(7.6, 9.6) * (1 - .02 * i)
        nu, nv = ((6, 2), (3, 2), (2, 1))[lod]; prof = lambda t: np.interp(t, [0, .06, .22, .6, .85, 1], [.10, .12, .85, 1., .7, .04])
        v, f, n, u, w = sheet(V(0, 5.6, 0), d, UP + d * .01, ln, 2.7, nu, nv, prof, bend=-78 - 6 * (i % 3), cup=.16, both=lod < 2); half = len(v) // (2 if lod < 2 else 1)
        c = mix(mix(g0, g1, np.clip(u * .8 + .15, 0, 1)), g2, np.clip(1 - np.abs(w) * 5, 0, 1) * .75 if nv > 1 else u * .2); c = c * (1 - .10 * (np.sin(u * 40) > .2)[:, None]) if lod == 0 else c
        o_ = V(np.cos(az), 0, np.sin(az))
        if lod < 2: n = np.vstack([unit(n[:half] * .7 + o_ * .55 + V(0, .2, 0)), unit(n[half:] * .7 - o_ * .4)])
        L.add(v, f, c, n)
    return T, L

def spray(m, p, out, n, size, pal, rng, wide=.24, droop=.9, spread=1.):
    """a handful of narrow leaves fanning from one point"""
    lo, mi, hi, tip = pal; o = unit(out); s = np.cross(UP, o); vs, cs, ns, fs = [], [], [], []
    for i in range(n):
        a = (i / max(1, n - 1) - .5) * 2.4 * spread + rng.uniform(-.2, .2); d = unit(o * np.cos(a) + s * np.sin(a) + V(0, rng.uniform(-droop, .25), 0)); sd = unit(np.cross(d, UP)); L = size * rng.uniform(.75, 1.2); w = L * wide; nn = unit(np.cross(sd, d)); nn = nn if nn[1] > 0 else -nn
        q = p + d * L * .4; e = p + d * L - V(0, L * .16, 0); t = rng.uniform(0, 1); c = mix(mi, hi, t); z = len(vs)
        vs += [p, q - sd * w / 2, e, q + sd * w / 2]; cs += [mix(lo, mi, .7), c, mix(c, tip, .6), c * 1.05]; ns += [unit(nn + o * .5)] * 4
        for t3 in ([z, z+1, z+2], [z, z+2, z+3]): fs += [t3, t3[::-1]]
    m.add(np.array(vs), np.array(fs), np.array(cs), np.array(ns))

def bamboo(lod):
    rng = np.random.RandomState(91); T, L = Mesh(), Mesh(); k = (8, 6, 4)[lod]; pal = (hexc('2f6e2e'), hexc('66aa3c'), hexc('a5d350'), hexc('dcec80'))
    for i in range(k):
        a = i * 2.4; r0 = .5 + .66 * np.sqrt(i + .3); b = V(np.cos(a) * r0, -1, np.sin(a) * r0); H = rng.uniform(21, 31); out = unit(V(np.cos(a), 0, np.sin(a))); lean_ = rng.uniform(1.6, 4.6)
        path = [b, b + V(0, H * .4, 0) + out * lean_ * .12, b + V(0, H * .78, 0) + out * lean_ * .5, b + V(0, H, 0) + out * lean_ * 1.35]; note('culm', path); n = (7, 3, 2)[lod]; sd = (5, 3, 3)[lod]; p = curve(path, n); v, f, nn, t, an = tube(p, np.linspace(.42, .18, n) * (1, 1.15, 1.6)[lod], sd, cap=False)
        ring = np.repeat(np.arange(n), sd); c = mix(hexc('5f8f2f'), hexc('c7d65a'), np.clip(t * .7 + .25 * (ring % 2), 0, 1)); c = mix(c, hexc('e9e7a8'), (ring % 2 == 0) * .35) if lod == 0 else c; (T if lod < 2 else L).add(v, f, c, nn)
        if lod < 2:
            cv = curve(path, 40); m_ = (9, 4)[lod]
            for j in range(m_): h = .42 + .56 * j / (m_ - 1); q = cv[int(h * 39)]; an_ = rng.uniform(0, 6.28); spray(L, q, unit(V(np.cos(an_), 0, np.sin(an_)) + out * .5), (5, 3)[lod], (3.1, 5.2)[lod], pal, rng, (.24, .34)[lod])
    if lod == 2: crown(L, [((0, 21, 0), (5.4, 7.4, 5.4))], pal, 0, 0, 0, rng, inner=1.)
    return T, L

def acacia(lod):
    rng = np.random.RandomState(101); T, L = Mesh(), Mesh(); fork = V(.4, 6, 0)
    cl = [((0, 17.2, 0), (9.5, 2.5, 9.0)), ((9.0, 15.4, 3.5), (7.0, 1.9, 6.4)), ((-8.5, 15.8, -3.0), (7.4, 2.0, 6.8)), ((-2.5, 14.4, 8.8), (6.6, 1.8, 6.0)), ((3.0, 14.8, -8.6), (6.4, 1.8, 5.8))]
    if lod == 0:
        trunk(T, [(0, -1.5, 0), (.5, 3, .2), fork], .95, .75, 7, butt=.7, fins=3, n=4, seed=3, tone='dark', moss=0)
        for i, (c, r) in enumerate(cl): limb(T, fork, np.array(c) - V(0, r[1] * .5, 0), .52, .2, sag=-.10, sides=4, n=4, tone='dark', seed=i)
        crown(L, cl, OLIVE, 105, 2.6, 1, rng, wide=.5, droop=.25, lift=.35)
    elif lod == 1:
        for (c, r) in cl[1:4]: v, f, n, t, a = tube([(0, -1.5, 0), fork, np.array(c) - V(0, 1, 0)], [1.1, .7, .3], 4, cap=False); T.add(v, f, bark_col(v, n, t, a, 'dark'), n)
        crown(L, cl, OLIVE, 24, 4.6, 0, rng, lod=1, inner=.95, wide=.6, droop=.25)
    else: crown(L, [((0, 16.4, 0), (14, 2.8, 13))], OLIVE, 0, 0, 0, rng, inner=1.); v, f, n, t, a = tube([(0, -1.5, 0), (0, 15, 0)], [1.0, .8], 3, cap=False); L.add(v, f, bark_col(v, n, t, a, 'dark'), n)
    return T, L

def mangrove(lod):
    rng = np.random.RandomState(111); T, L = Mesh(), Mesh(); base = V(0, 4.6, 0); cl = [((0, 15.4, 0), (6.2, 4.4, 6.2)), ((5.2, 12.8, 1.4), (4.8, 3.3, 4.6)), ((-4.8, 13.0, -2.4), (4.9, 3.4, 4.7)), ((-1.0, 12.4, 5.0), (4.6, 3.2, 4.4))]
    if lod == 0:
        v, f, n, t, a = tube(curve([base - V(0, .6, 0), (.4, 8, .2), (0, 12, 0)], 4), [.85, .62, .5, .4], 6, cap=False); T.add(v, f, bark_col(v, n, t, a, 'dark', 7., seed=1), n)
        for i in range(9):
            a = i * 2 * np.pi / 9 + rng.uniform(-.15, .15); R = rng.uniform(3.2, 5.0); o = V(np.cos(a), 0, np.sin(a)); v, f, n, t, an = tube(curve([base + V(0, rng.uniform(-.2, 1.6), 0), base + o * R * .55 + V(0, .2, 0), o * R + V(0, -3.4, 0)], 5), np.linspace(.36, .22, 5), 4, cap=False); T.add(v, f, bark_col(v, n, t, an, 'dark', 3., seed=i), n)
        crown(L, cl, SEA, 112, 2.7, 1, rng, wide=.56)
    elif lod == 1:
        v, f, n, t, a = tube([(0, 0, 0), (0, 12, 0)], [.9, .5], 4, cap=False); T.add(v, f, bark_col(v, n, t, a, 'dark', 7.), n)
        for i in range(5): a = i * 1.257; o = V(np.cos(a), 0, np.sin(a)); v, f, n, t, an = tube([base, o * 4 + V(0, -3, 0)], [.4, .3], 3, cap=False); T.add(v, f, bark_col(v, n, t, an, 'dark', 3.), n)
        crown(L, cl, SEA, 24, 4.6, 0, rng, lod=1, inner=.93, wide=.62)
    else: crown(L, [((0, 13.8, 0), (8, 4.8, 7.8))], SEA, 0, 0, 0, rng, inner=1.); v, f, n, t, a = tube([(0, -3, 0), (0, 12, 0)], [2.6, .6], 4, cap=False); L.add(v, f, bark_col(v, n, t, a, 'dark', 5.), n)
    return T, L

def pine(lod):
    rng = np.random.RandomState(121); T, L = Mesh(), Mesh(); H = 26; lo, mi, hi, tip = PINE
    v, f, n, t, a = tube([(0, -1.5, 0), (0, 10, 0), (0, H, 0)] if lod < 2 else [(0, -1.5, 0), (0, 9, 0)], [.95, .6, .12] if lod < 2 else [.9, .7], (6, 4, 3)[lod], cap=False); (T if lod < 2 else L).add(v, f, bark_col(v, n, t, a, 'dark', 3.), n)
    tiers = (7, 5, 3)[lod]
    for i in range(tiers):
        y = 5.2 + (H - 6.6) * i / (tiers - 1) * (1 if lod else 1); R = 8.4 * (1 - i / (tiers + .35)) + .7; k = (11, 7, 5)[lod]; ph = i * .7; vs, fs, cs, ns = [], [], [], []
        for j in range(k):
            a = ph + j * 2 * np.pi / k; o = V(np.cos(a), 0, np.sin(a)); s = V(-np.sin(a), 0, np.cos(a)); w = R * np.sin(np.pi / k) * 1.35; r = R * rng.uniform(.86, 1.1); b = V(0, y + 2.3 * R / 8 + 1.2, 0); m_ = o * r * .62 + V(0, y + .5 * R / 8, 0); e = o * r + V(0, y - 1.5 * R / 8 - .3, 0); z = len(vs)
            vs += [b, m_ - s * w, e, b, e, m_ + s * w]; q = rng.uniform(-.06, .06); g = np.clip(i / tiers * .5 + .28 + q, 0, 1); c0 = mix(lo, mi, g * 1.6); c1 = mix(mi, hi, g); cs += [c0, c1 * .92, mix(c1, tip, .5) * .95, c0 * 1.05, mix(c1, tip, .55), c1 * 1.05]; nn = unit(o * .75 + V(0, .75, 0)); ns += [nn] * 6
            for tri in ([z, z+1, z+2], [z+3, z+4, z+5]): fn = np.cross(vs[tri[1]] - vs[tri[0]], vs[tri[2]] - vs[tri[0]]); fs.append(tri if fn @ nn > 0 else tri[::-1])
        L.add(np.array(vs), np.array(fs), np.array(cs), np.array(ns))
        if lod < 2: L.add(np.array(vs) - V(0, .05, 0), np.array(fs)[:, ::-1], np.array(cs) * .62, -np.array(ns) * V(1, 1, 1))
    return T, L

def bush(var, lod):
    rng = np.random.RandomState(130 + var); T, L = Mesh(), Mesh()
    if var == 0: cl = [((0, 2.2, 0), (3.6, 2.8, 3.5)), ((2.8, 1.6, 1.0), (2.8, 2.1, 2.7)), ((-2.6, 1.7, .9), (2.8, 2.2, 2.7)), ((.3, 1.5, -2.7), (2.7, 2.0, 2.5))]; pal = BUSH
    else: cl = [((0, 2.0, 0), (3.3, 2.7, 3.3)), ((2.4, 1.5, -1.2), (2.6, 2.0, 2.5)), ((-2.3, 1.5, 1.2), (2.6, 2.0, 2.5))]; pal = JUNGLE
    if lod == 0: crown(L, cl, pal, 128, 1.75, 1, rng, wide=.52, droop=.35)
    elif lod == 1: crown(L, cl, pal, 34, 2.8, 0, rng, lod=1, inner=.93, wide=.62)
    else: crown(L, [((0, 1.8, 0), (4.6, 2.8, 4.4))], pal, 0, 0, 0, rng, inner=1.)
    if var == 1 and lod < 2:  # flowers: white, so that the game can tint a second part? no: painted in, warm pink
        for i in range((16, 7)[lod]):
            d = unit(rng.normal(0, 1, 3) * V(1, .7, 1) + V(0, .7, 0)); j = rng.randint(len(cl)); c, r = np.array(cl[j][0]), np.array(cl[j][1]); p = c + d * r * 1.02; F = frame(d); vs = [p + d * .16]; cs = [hexc('ffe27a')]
            for q in range(5): a = q * 2 * np.pi / 5; vs += [p + (F[:, 0] * np.cos(a - .45) + F[:, 1] * np.sin(a - .45)) * .42 + d * .12, p + (F[:, 0] * np.cos(a) + F[:, 1] * np.sin(a)) * .72 + d * .24]; cs += [hexc('ff6f9d'), hexc('ffb3cc')]
            f = [[0, 1 + q, 1 + (q + 1) % 10] for q in range(10)]; vv = np.array(vs); fn = np.cross(vv[f[0][1]] - vv[0], vv[f[0][2]] - vv[0]); f = f if fn @ d > 0 else [x[::-1] for x in f]; L.add(vv, f, np.array(cs), np.tile(d, (11, 1)))
    return T, L

def boulder(var, lod):
    rng = np.random.RandomState(140 + var); L = Mesh(); v, f = ico(2 if lod == 0 else 1 if lod == 1 else 0); r = [V(4.8, 3.6, 4.3), V(5.4, 2.9, 3.8), V(3.6, 4.6, 3.5)][var]
    p = v * (1 + .20 * fbm(v * 1.3 + 9, 2, var * 5 + 1)[:, None] + .10 * np.abs(noise(v * 3.1, var + 40))[:, None]); 
    for _ in range(6): d = unit(rng.normal(0, 1, 3) * V(1, .8, 1)); h = rng.uniform(.80, .93); k = p @ d; p = p - np.clip(k - h, 0, None)[:, None] * d   # flat faces, as if broken
    p = p * r + V(0, r[1] * .45, 0); p[:, 1] = np.maximum(p[:, 1], -1.2)
    q = p[f].reshape(-1, 3); ff = np.arange(len(q)).reshape(-1, 3); sm = normals(p, f)[f].reshape(-1, 3); fl = np.repeat(unit(np.cross(q[1::3] - q[0::3], q[2::3] - q[0::3])), 3, 0); n = unit(sm * .45 + fl * .7)
    g = np.clip(.5 + .3 * noise(q * .5, 3) + .35 * n[:, 1], 0, 1); c = mix(hexc('5c5f60'), hexc('a7a698'), g); mo = smooth(.35, .8, n[:, 1] + .35 * noise(q * .45, 8)); c = mix(c, mix(hexc('4d7a30'), hexc('94b84a'), np.clip(.5 + .5 * noise(q * .9, 2), 0, 1)), mo * .92); L.add(q, ff, c, n)
    return Mesh(), L

KINDS = {}
for _i in range(3): KINDS[f'Canopy{_i}'] = (lambda lod, i=_i: canopy(i, lod))
KINDS.update(Blossom=blossom, Emergent=emergent, Under=understory, TreeFern=treefern, Banana=banana, Palm=palm, Bamboo=bamboo, Acacia=acacia, Mangrove=mangrove, Pine=pine)
for _i in range(2): KINDS[f'Bush{_i}'] = (lambda lod, i=_i: bush(i, lod))
for _i in range(3): KINDS[f'Rock{_i}'] = (lambda lod, i=_i: boulder(i, lod))
REACH = dict(Bush0=3, Bush1=3, Rock0=4, Rock1=4, Rock2=4, Palm=5, TreeFern=4, Banana=4, Bamboo=5, Pine=4)
TRUNKS = dict(Palm=([(0, -2, 0), (1.4, 7, 0), (3.4, 15, .2), (6.4, 24, .3)], .85, .45), TreeFern=([(0, -1.5, 0), (.3, 4, .2), (.1, 11, 0)], .5, .4), Banana=([(0, -1, 0), (.2, 3, 0), (0, 6.2, 0)], .5, .3), Mangrove=([(0, 3, 0), (.4, 8, .2), (0, 12, 0)], .7, .35), Pine=([(0, -1.5, 0), (0, 10, 0), (0, 25, 0)], .8, .15))
LEAF_DARK, WOOD_DARK = rgb(24, 60, 34), rgb(96, 68, 48)
def shade(kind):
    """the plain shape that throws a near tree's shadow; it hides inside the real one"""
    global REC
    REC = []; T, L = KINDS[kind](0); rec, REC = REC, None; m = Mesh(); add = lambda v, f, c, n: m.add(v, f, c, n)
    if kind.startswith('Rock'): L2 = KINDS[kind](1)[1]; L2.v = L2.v * V(.94, .93, .94); L2.c = L2.c * .8; return L2.clean()
    for r in rec:
        if r[0] == 'path': k = sorted({0, *range(0, len(r[1]), 2), len(r[1]) - 1}); v, f, n, t, a = tube(r[1][k], r[2][k] * .74, 4, cap=False); add(v, f, WOOD_DARK, n)
    if kind in TRUNKS: path, r0, r1 = TRUNKS[kind]; v, f, n, t, a = tube(curve(path, 5), np.linspace(r0 * .72, r1 * .7, 5), 4, cap=False); add(v, f, WOOD_DARK, n)
    for r in rec:
        if r[0] == 'blob': v, f = ico(0); add(v * r[2] * .76 + r[1], f, LEAF_DARK, unit(v / r[2]))
        elif r[0] == 'frond':
            pts, side, w = r[1:]; q = pts[[0, len(pts) // 2, len(pts) - 1]] - V(0, .12, 0); k = np.array([.12, .62, .10]) * w; v = np.stack([q + side * k[:, None], q - side * k[:, None]], 1).reshape(-1, 3); f = np.array([[0, 1, 2], [1, 3, 2], [2, 3, 4], [3, 5, 4]]); fn = np.cross(v[1] - v[0], v[2] - v[0]); f = f if fn[1] > 0 else f[:, ::-1]; add(v, np.vstack([f, f[:, ::-1]]), LEAF_DARK * 1.6, np.tile(UP, (6, 1)))
    if kind == 'Banana':
        rng = np.random.RandomState(81)
        for i in range(9): az = i * 2.4 + rng.uniform(-.2, .2); el = 62 - i * 5.5; d = V(np.cos(az) * np.cos(np.radians(el)), np.sin(np.radians(el)), np.sin(az) * np.cos(np.radians(el))); ln = rng.uniform(7.6, 9.6) * (1 - .02 * i); v, f, n, u, w = sheet(V(0, 5.5, 0), d, UP + d * .01, ln * .96, 2.0, 3, 1, lambda t: np.interp(t, [0, .3, .7, 1], [.2, 1, 1, .1]), bend=-78 - 6 * (i % 3), cup=.16, both=True); add(v, f, LEAF_DARK * 1.6, n)
    for r in rec:
        if r[0] == 'culm':
            path = r[1]; v, f, n, t, an = tube(curve(path, 3), [.32, .26, .12], 3, cap=False); add(v, f, rgb(92, 128, 50), n); cv = curve(path, 40)
            for j in range(3): q = cv[int((.52 + .2 * j) * 39)]; v = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 1], [-1, 0, 0], [0, 0, -1], [0, -1, 0]], float); f = np.array([[0, 2, 1], [0, 3, 2], [0, 4, 3], [0, 1, 4], [5, 1, 2], [5, 2, 3], [5, 3, 4], [5, 4, 1]]); add(v * V(1.8, .32, 1.8) + q, f, rgb(84, 140, 52), v)
    if kind == 'Acacia': v, f, n, t, a = tube([(.4, 5, 0), (0, 16.6, 0)], [.5, .3], 4, cap=False); add(v, f, WOOD_DARK, n)
    if kind == 'Pine': L2 = KINDS[kind](2)[1]; L2.v = L2.v * V(.72, .96, .72); add(L2.v, L2.f, L2.c * .7, L2.n)
    return m.clean()
def build(kind, lod): return finish(*KINDS[kind](lod), dist=REACH.get(kind, 9.))
