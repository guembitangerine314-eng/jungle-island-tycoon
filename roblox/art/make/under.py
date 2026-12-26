# Undergrowth and small things on the ground. Each is one mesh, standing on the origin.
from trees import *
G = (hexc('1f5a2e'), hexc('3f9238'), hexc('86c944'), hexc('cdea66'))
def one(m, dist=2.5, sky=.14, dark=(.45, .54, .58)): m.bake(dist, 40, .04, ground=0., dark=dark, power=.8); m.sky(sky); return m.clean()

def fern(var):
    rng = np.random.RandomState(200 + var); m = Mesh(); pal = [(hexc('1d5a34'), hexc('93cf46')), (hexc('2a6a2c'), hexc('bfe056'))][var]; k = (9, 7)[var]
    for i in range(k): frond(m, V(0, .15, 0), i * 2 * np.pi / k + rng.uniform(-.2, .2), rng.uniform(.75, 1.15), rng.uniform(3.0, 4.2) * (1, 1.25)[var], (.85, .7)[var], 6, 1.9, pal, saw=.3, lean=.35, tipw=.05)
    return one(m)
def bigleaf(var):
    rng = np.random.RandomState(210 + var); m = Mesh(); g0, g1, g2 = [(hexc('1f6236'), hexc('4aa83f'), hexc('b9e36a')), (hexc('174c3a'), hexc('2f8a4e'), hexc('8fd277'))][var]
    prof = lambda t: np.interp(t, [0, .10, .30, .60, .85, 1], [.55, .90, 1.0, .74, .34, .02]); k = (7, 6)[var]
    for i in range(k):
        a = i * 2.4 + rng.uniform(-.2, .2); H = rng.uniform(1.6, 3.4); R = rng.uniform(.7, 1.7); o = V(np.cos(a), 0, np.sin(a)); top = o * R + V(0, H, 0); st = curve([(0, 0, 0), o * R * .35 + V(0, H * .6, 0), top], 4)
        v, f, n, t, an = tube(st, [.10, .08, .07, .06], 3, cap=False); m.add(v, f, mix(g0, g1, .5 + t * .4), n); ln = rng.uniform(1.9, 2.8) * (1, 1.2)[var]
        v, f, n, u, w = sheet(top - o * .35, unit(o + V(0, rng.uniform(-.15, .35), 0)), UP, ln, ln * (.86, .72)[var], 4, 2, prof, bend=-58, cup=.10, both=True); h = len(v) // 2; c = mix(mix(g0, g1, np.clip(.35 + u * .6, 0, 1)), g2, np.clip(1 - np.abs(w) * 4, 0, 1) * .55); n = np.vstack([unit(n[:h] + V(0, .4, 0)), unit(n[h:] + V(0, .5, 0))]); c[h:] = mix(c[h:], g2, .15); m.add(v, f, c, n)
    return one(m)
def blades(m, rng, k, H, spread, w, lo, hi, lean=.5, seg=2, r0=.35):
    vs, cs, ns, fs = [], [], [], []
    for i in range(k):
        a = rng.uniform(0, 6.283); r = r0 * np.sqrt(rng.uniform(0, 1)); b = V(np.cos(a) * r, -.1, np.sin(a) * r); o = unit(V(np.cos(a + rng.uniform(-.6, .6)), 0, np.sin(a + rng.uniform(-.6, .6)))); h = H * rng.uniform(.6, 1.15); l = lean * rng.uniform(.4, 1.3) * h; s = V(-o[2], 0, o[0]); z = len(vs); g = rng.uniform(-.12, .12)
        for j in range(seg): t = j / seg; c = b + V(0, h * t, 0) + o * l * t * t * spread; ww = w * (1 - t * .55) * .5; vs += [c - s * ww, c + s * ww]; k_ = np.clip(t + g, 0, 1); cs += [mix(lo, hi, k_)] * 2; ns += [unit(o * .35 + V(0, 1, 0))] * 2
        vs.append(b + V(0, h * .97, 0) + o * l * spread); cs.append(mix(lo, hi, np.clip(1 + g, 0, 1))); ns.append(unit(o * .35 + V(0, 1, 0)))
        for j in range(seg - 1): q = z + 2 * j; fs += [[q, q+1, q+2], [q+1, q+3, q+2]]
        q = z + 2 * (seg - 1); fs.append([q, q+1, q+2])
    f = np.array(fs); m.add(np.array(vs), np.vstack([f, f[:, ::-1]]), np.array(cs), np.array(ns))
def grass(var):
    rng = np.random.RandomState(220 + var); m = Mesh(); lo, hi = [(hexc('2f7a34'), hexc('a9dc52')), (hexc('8a7a35'), hexc('ecd98a')), (hexc('3f8a3a'), hexc('d6ee74'))][var]
    blades(m, rng, (15, 15, 10)[var], (2.3, 3.4, 1.4)[var], 1., (.30, .26, .30)[var], lo, hi, (.55, .5, .7)[var], 2, (.7, .7, .6)[var]); return one(m, 1.6)
def petals(m, c, d, k, r, col, mid_, tip=None, cup=.35, w=.62, core=.16):
    F = frame(d); vs, cs, ns, fs = [c + F[:, 2] * core * .5], [mid_], [F[:, 2]], []
    for i in range(k):
        a = i * 2 * np.pi / k; e = F[:, 0] * np.cos(a) + F[:, 1] * np.sin(a); s = -F[:, 0] * np.sin(a) + F[:, 1] * np.cos(a); z = len(vs); vs += [c + e * r * .55 - s * r * w * .5 + F[:, 2] * r * cup * .5, c + e * r + F[:, 2] * r * cup, c + e * r * .55 + s * r * w * .5 + F[:, 2] * r * cup * .5]; cs += [col, tip if tip is not None else col * 1.1, col * .94]; ns += [unit(F[:, 2] - e * cup)] * 3
        fs += [[0, z, z+1], [0, z+1, z+2]]
    v, f = np.array(vs), np.array(fs); fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); f = np.where(((fn @ F[:, 2]) < 0)[:, None], f[:, ::-1], f); m.add(v, np.vstack([f, f[:, ::-1]]), np.clip(np.array(cs), 0, 1), np.array(ns))
def flowers(var):
    rng = np.random.RandomState(230 + var); m = Mesh(); col, midc, tip = [(hexc('ff5f93'), hexc('ffe27a'), hexc('ffc0d6')), (hexc('ffb21f'), hexc('8a3d12'), hexc('ffe987')), (hexc('6c74f2'), hexc('fff2a8'), hexc('c7c4ff')), (hexc('fff4e6'), hexc('ffcf4a'), hexc('ffffff'))][var]
    blades(m, rng, 8, 1.3, 1., .30, hexc('2f7a34'), hexc('9ed651'), .8, 2, .8)
    for i in range(5):
        a = i * 2.4; r = .35 + .32 * np.sqrt(i); b = V(np.cos(a) * r, -.1, np.sin(a) * r); H = rng.uniform(1.4, 2.4); o = V(np.cos(a), 0, np.sin(a)); t = b + V(0, H, 0) + o * .35; v, f, n, u, an = tube(curve([b, b + V(0, H * .6, 0) + o * .1, t], 3), .045, 3, cap=False); m.add(v, f, hexc('4f9a3a'), n); petals(m, t, unit(o * .55 + V(0, 1, 0)), (6, 8, 5, 7)[var], rng.uniform(.42, .58), col, midc, tip)
    return one(m, 1.4)
def bromeliad():
    rng = np.random.RandomState(240); m = Mesh(); prof = lambda t: np.interp(t, [0, .15, .55, 1], [.6, 1, .8, .03])
    for ring_, (k, el, ln, w, g, h) in enumerate([(8, 22, 2.3, .52, (hexc('1f6b3c'), hexc('7cc44a')), None), (7, 46, 1.8, .46, (hexc('2f8a46'), hexc('a8d84f')), None), (6, 66, 1.25, .40, (hexc('c02a4a'), hexc('ff7a5c')), None)]):
        for i in range(k): a = i * 2 * np.pi / k + ring_ * .4; e = np.radians(el); d = V(np.cos(a) * np.cos(e), np.sin(e), np.sin(a) * np.cos(e)); v, f, n, u, ww = sheet(V(0, .1 + ring_ * .1, 0), d, UP, ln, w, 3, 1, prof, bend=-48, both=True); m.add(v, f, mix(g[0], g[1], u), n)
    return one(m, 1.6)
def mushrooms():
    rng = np.random.RandomState(250); m = Mesh()
    for (x, z, s, tilt) in ((0, 0, 1.25, 4), (.85, .35, .8, -10), (-.55, .65, .6, 12)):
        R = rotm(V(1, 0, .4), tilt); v, f, n, t, a = lathe([(.16, -.1), (.13, .5), (.12, .8)], 6, (0, 0, 0)); m.add((v * s) @ R.T + V(x, 0, z), f, mix(hexc('d9c9a4'), hexc('fbf3df'), t), n @ R.T)
        v, f, n, t, a = lathe([(.13, .74), (.50, .66), (.58, .78), (.46, 1.02), (.22, 1.18), (.01, 1.22)], 9); c = np.where(t[:, None] < .25, hexc('f3e3c0'), mix(hexc('c2321f'), hexc('ff7a3d'), np.clip((t - .3) * 1.3, 0, 1))); sp = (noise(np.stack([a * 1.9, t * 7, a * 0 + s * 9], 1), 3) > .42) & (t > .3); c[sp] = hexc('fff1d6'); m.add((v * s) @ R.T + V(x, 0, z), f, c, n @ R.T)
    return one(m, 1.2)
def pebbles():
    rng = np.random.RandomState(260); m = Mesh()
    for (x, z, s) in ((0, 0, .9), (1.0, .4, .55), (-.8, .7, .5), (.3, -.9, .38)):
        v, f = ico(1 if s > .8 else 0); p = v * (1 + .22 * noise(v * 1.7 + x * 5, 2))[:, None] * V(1.1, .72, .95) * s; q = p[f].reshape(-1, 3); ff = np.arange(len(q)).reshape(-1, 3); n = np.repeat(unit(np.cross(q[1::3] - q[0::3], q[2::3] - q[0::3])), 3, 0); c = mix(hexc('6b6a62'), hexc('b3ad9b'), np.clip(.5 + .5 * n[:, 1], 0, 1)); c = mix(c, hexc('6f9a3d'), smooth(.55, .95, n[:, 1] + .2 * noise(q * 2, 4)) * .8); m.add(q + V(x, s * .28, z), ff, c, n)
    return one(m, 1.4)
def log():
    rng = np.random.RandomState(270); m = Mesh(); p = curve([(-5.2, .75, .3), (-1.5, .95, -.1), (2, .9, .1), (5.4, .8, -.4)], 6); v, f, n, t, a = tube(p, [1.05, .98, .95, .92, .85, .8], 9, cap=True, cap0=True); c = bark_col(v, n, t, a, 'warm', 0, seed=8); mo = smooth(.25, .75, n[:, 1] + .35 * noise(v * .7, 6)); c = mix(c, mix(hexc('4f7f2e'), hexc('a2c850'), np.clip(.5 + .5 * noise(v * 1.4, 7), 0, 1)), mo * .95); e = np.abs(v[:, 0]) > 5.1; m.add(v, f, c, n)
    for x, r in ((-5.22, .95), (5.42, .72)): v, f, n = ellipsoid(V(x, .76, .3 if x < 0 else -.4), (.06, r, r), 1); m.add(v, f, mix(hexc('b98a55'), hexc('e2bd84'), np.clip(np.linalg.norm(v[:, 1:] - V(.76, .3 if x < 0 else -.4), axis=1) * 3 % 1, 0, 1)), n)
    for i in range(3): x = -2.6 + i * 2.1; b = V(x, 1.75, .25 * (-1) ** i); [frond(m, b, j * 1.57 + i, .8, 1.5, .4, 4, 1.8, (hexc('2a6a2c'), hexc('b5dc55')), saw=.3, lean=.3, tipw=.03) for j in range(4)]
    return one(m, 2.5)
def reeds():
    rng = np.random.RandomState(280); m = Mesh(); blades(m, rng, 14, 4.2, 1., .24, hexc('3d7a3a'), hexc('b9d968'), .22, 2, .8)
    for i in range(3): a = i * 2.1; b = V(np.cos(a) * .4, 0, np.sin(a) * .4); H = 4.4 + i * .5; v, f, n, t, an = tube([b, b + V(.1, H, .1)], .045, 3, cap=False); m.add(v, f, hexc('8fae52'), n); v, f, n = ellipsoid(b + V(.1, H - .1, .1), (.16, .62, .16), 1); m.add(v, f, mix(hexc('5a3520'), hexc('9a6238'), n[:, 0] * .5 + .5), n)
    return one(m, 1.6)
def lilypads():
    rng = np.random.RandomState(290); m = Mesh()
    for (x, z, r, tw) in ((0, 0, 1.5, 0), (2.4, .8, 1.1, 2), (-1.7, 1.9, 1.0, 4), (.6, -2.3, .85, 1)):
        k = 11; a = np.linspace(.28, 2 * np.pi - .28, k) + tw; v = np.vstack([[0, .03, 0], np.stack([np.cos(a) * r, .05 + .05 * np.sin(a * 3), np.sin(a) * r], 1)]) + V(x, 0, z); f = np.array([[0, i + 2, i + 1] for i in range(k - 1)]); m.add(v, f, np.vstack([hexc('b7dd62'), np.tile(hexc('3f9a48'), (k, 1))]), np.tile(UP, (k + 1, 1)))
    for r_, el, c0 in ((.72, .35, hexc('ff8fc0')), (.55, .75, hexc('ffc3dd'))): 
        for i in range(8): a = i * .785 + el; d = V(np.cos(a) * np.cos(el), np.sin(el), np.sin(a) * np.cos(el)); v, f, n, u, w = sheet(V(.1, .1, .1), d, UP, r_, .3, 2, 1, bend=25); m.add(v, f, mix(hexc('ffe9f2'), c0, u), n)
    return one(m, .9)
def shells():
    rng = np.random.RandomState(300); m = Mesh()
    a = np.linspace(0, 2 * np.pi, 10, endpoint=False); r = np.where(np.arange(10) % 2 == 0, .95, .36); v = np.vstack([[0, .24, 0], np.stack([np.cos(a) * r, np.where(np.arange(10) % 2 == 0, .05, .12), np.sin(a) * r], 1)]); m.add(v, np.array([[0, 1 + (i + 1) % 10, 1 + i] for i in range(10)]), np.vstack([hexc('ffb27a'), np.where((np.arange(10) % 2 == 0)[:, None], hexc('ff7f50'), hexc('f7935f'))]), None)
    k = 9; a = np.linspace(-1.15, 1.15, k); v = np.vstack([[1.6, .05, .9], np.stack([1.6 + np.sin(a) * .62, .12 + .16 * (np.arange(k) % 2) + .08 * np.cos(a), .9 - np.cos(a) * .72], 1)]); f = np.array([[0, i + 2, i + 1] for i in range(k - 1)]); f = np.vstack([f, f[:, ::-1]]); m.add(v, f, np.vstack([hexc('f6c9b0'), np.where((np.arange(k) % 2 == 0)[:, None], hexc('fff0e2'), hexc('f3b79c'))]), np.tile(UP, (k + 1, 1)))
    return one(m, .8)
def litter():
    rng = np.random.RandomState(310); m = Mesh()
    for i in range(9): a, r, t = rng.uniform(0, 6.28), 1.8 * np.sqrt(rng.uniform(0, 1)), rng.uniform(0, 6.28); d = V(np.cos(t), rng.uniform(0, .12), np.sin(t)); v, f, n, u, w = sheet(V(np.cos(a) * r, .06, np.sin(a) * r), d, UP, rng.uniform(.6, 1.0), .42, 2, 1, bend=14, both=False); c = [hexc('c8662e'), hexc('d99a3a'), hexc('8f5a2c'), hexc('a7a23c')][i % 4]; m.add(v, f, mix(c * .8, c * 1.1, u), n)
    return one(m, .6)
UNDER = dict(Fern0=lambda: fern(0), Fern1=lambda: fern(1), BigLeaf0=lambda: bigleaf(0), BigLeaf1=lambda: bigleaf(1), Grass0=lambda: grass(0), GrassDry=lambda: grass(1), Grass2=lambda: grass(2), Flower0=lambda: flowers(0), Flower1=lambda: flowers(1), Flower2=lambda: flowers(2), Flower3=lambda: flowers(3), Bromeliad=bromeliad, Mushrooms=mushrooms, Pebbles=pebbles, Log=log, Reeds=reeds, LilyPads=lilypads, Shells=shells, Litter=litter)

# ---------------------------------------------------------------- small living things: pale, tinted in the game
def butterfly():  # one wing, hinge along Z at the origin, reaching to +X; seen from both sides
    m = Mesh(); up = [(0, -.05), (.18, -.42), (.52, -.60), (.74, -.46), (.70, -.16), (.40, .02), (.0, .04)]; lo = [(0, .02), (.40, .04), (.58, .22), (.50, .46), (.26, .52), (.04, .22)]
    for pts, k in ((up, 1.), (lo, .9)):
        P = np.array(pts); c = P.mean(0); v = np.vstack([[c[0], .02, c[1]], np.stack([P[:, 0], np.zeros(len(P)), P[:, 1]], 1)]); f = np.array([[0, 1 + i, 1 + (i + 1) % len(P)] for i in range(len(P))]); r = np.linalg.norm(P, axis=1); col = np.vstack([V(1, 1, 1) * .95 * k, np.where((r > .5)[:, None], V(.16, .13, .13), V(1, 1, 1) * k)]); n = np.tile(UP, (len(v), 1)); fn = np.cross(v[f[0][1]] - v[0], v[f[0][2]] - v[0]); f = f if fn[1] > 0 else f[:, ::-1]; m.add(v, f, col, n); m.add(v, f[:, ::-1], col * .92, -n * V(1, 1, 1))
    return m.clean()
def birdbody():
    m = Mesh(); v, f, n, t, a = tube(np.array([(0, 0, -1.0), (0, .05, -.7), (0, .0, -.2), (0, 0, .5), (0, .02, 1.0), (0, .03, 1.7)]), [.05, .20, .30, .22, .10, .02], 7, cap=True, cap0=True); m.add(v, f, mix(V(.62, .62, .62), V(1, 1, 1), n[:, 1] * .5 + .5), n); cone(m, V(0, .03, -.95), V(0, -.1, -1), .09, .32, 5, hexc('f0a81f'), hexc('8a5a10')); return m.clean()
def birdwing():  # right wing, hinge along Z
    m = Mesh(); P = np.array([(0, -.35), (.8, -.52), (1.7, -.38), (2.5, .10), (1.9, .12), (1.5, .30), (1.0, .28), (.6, .48), (.0, .42)]); v = np.vstack([[.7, .08, -.05], np.stack([P[:, 0], np.where(P[:, 0] > 1.4, .02, .04), P[:, 1]], 1)]); f = np.array([[0, 1 + i, 1 + (i + 1) % len(P)] for i in range(len(P))]); col = np.vstack([V(1, 1, 1), mix(np.tile(V(1, 1, 1) * .92, (len(P), 1)), V(.30, .30, .34), np.clip((P[:, 0] - 1.2) / 1.2, 0, 1))]); n = np.tile(UP, (len(v), 1)); fn = np.cross(v[f[0][1]] - v[0], v[f[0][2]] - v[0]); f = f if fn[1] > 0 else f[:, ::-1]; m.add(v, f, col, n); m.add(v, f[:, ::-1], col * .8, -n); return m.clean()
def leaf1(): m = Mesh(); v, f, n, u, w = sheet(V(0, 0, -.4), V(0, 0, 1), UP, .85, .46, 3, 2, bend=24, cup=.12, both=True); m.add(v, f, mix(V(.72, .72, .72), V(1, 1, 1), 1 - np.abs(w)), n); return m.clean()
def cone(m, b, d, r, L, sides, c0, c1):
    F = frame(d); a = np.arange(sides) * 2 * np.pi / sides; ring_ = np.asarray(b) + r * (np.cos(a)[:, None] * F[:, 0] + np.sin(a)[:, None] * F[:, 1]); v = np.vstack([ring_, np.asarray(b) + F[:, 2] * L]); f = np.array([[i, (i + 1) % sides, sides] for i in range(sides)]); n = np.vstack([unit(ring_ - np.asarray(b) + F[:, 2] * r * .3), F[:, 2]]); fn = np.cross(v[f[0][1]] - v[f[0][0]], v[f[0][2]] - v[f[0][0]]); m.add(v, f if fn @ n[0] > 0 else f[:, ::-1], np.vstack([np.tile(c0, (sides, 1)), c1]), n)
def sward(var):
    """open grassland, eight studs square: single-triangle blades lit like the ground they stand on"""
    rng = np.random.RandomState(60 + var); m = Mesh(); k = 46; g = np.array([[(i + .5 + rng.uniform(-.45, .45)) / 7 * 8.4 - 4.2, (j + .5 + rng.uniform(-.45, .45)) / 7 * 8.4 - 4.2] for i in range(7) for j in range(7)])[rng.permutation(49)[:k]]; vs, cs, ns, fs = [], [], [], []
    for x, z in g:
        for _ in range(1 if rng.uniform() < .82 else 2):
            a = rng.uniform(0, 6.28); s = V(np.cos(a), 0, np.sin(a)); ln = V(np.cos(a + 1.57 + rng.uniform(-.6, .6)), 0, np.sin(a + 1.57)); h = rng.uniform(1.25, 2.7) * (1.15 if var else 1.); w = rng.uniform(.17, .27); b = V(x + rng.uniform(-.3, .3), -.12, z + rng.uniform(-.3, .3)); tip = b + V(0, h, 0) + ln * h * rng.uniform(.12, .5); t = rng.uniform(0, 1); n = unit(V(0, 1, 0) + ln * .25); c0 = mix(hexc('4f7a2e'), hexc('6a9a3a'), t); c1 = mix(hexc('b4d860'), hexc('e6f29a'), t)
            for sd in (1, -1): o = len(vs); vs += [b - s * w, b + s * w, tip]; cs += [c0, c0, c1]; ns += [unit(n + V(0, .4, 0))] * 3; fs.append([o, o + 1, o + 2] if sd > 0 else [o, o + 2, o + 1])
    m.add(np.array(vs), np.array(fs), np.array(cs), np.array(ns)); return m.clean()
UNDER.update(Sward0=lambda: sward(0), Sward1=lambda: sward(1), Butterfly=butterfly, BirdBody=birdbody, BirdWing=birdwing, Leaf=leaf1)
