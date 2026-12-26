# The 24 plants a player picks. Three groups each: K stems and leaves, B what a variant recolours, G what glows.
from under import *

class Plant:
    def __init__(s): s.K, s.B, s.G = Mesh(), Mesh(), Mesh()
def lf(m, base, d, L, W, pal, bend=-45, cup=.12, nu=4, nv=2, up=UP, prof=None, both=True, rib=.5, ruffle=0, curl=0, twist=0):
    g0, g1, g2 = pal; v, f, n, u, w = sheet(np.asarray(base, float), d, up, L, W, nu, nv, prof or (lambda t: np.interp(t, [0, .08, .3, .6, .88, 1], [.12, .45, .95, .88, .38, .02])), bend=bend, cup=cup, both=both, ruffle=ruffle, curl=curl, twist=twist)
    c = mix(g0, g1, np.clip(u * .85 + .1, 0, 1)); c = mix(c, g2, np.clip(1 - np.abs(w) * 4, 0, 1) * rib) if nv > 1 else c; m.add(v, f, c, n); return v
def cone(m, b, d, r, L, sides, c0, c1, bend=None):
    F = frame(d); a = np.arange(sides) * 2 * np.pi / sides; ring_ = np.asarray(b) + r * (np.cos(a)[:, None] * F[:, 0] + np.sin(a)[:, None] * F[:, 1]); tip = np.asarray(b) + F[:, 2] * L + (0 if bend is None else np.asarray(bend) * L)
    v = np.vstack([ring_, tip]); f = np.array([[i, (i + 1) % sides, sides] for i in range(sides)]); n = np.vstack([unit(ring_ - np.asarray(b) + F[:, 2] * r * .3), F[:, 2]]); fn = np.cross(v[f[0][1]] - v[f[0][0]], v[f[0][2]] - v[f[0][0]]); f = f if fn @ n[0] > 0 else f[:, ::-1]; m.add(v, f, np.vstack([np.tile(c0, (sides, 1)), c1]), n)
def pring(m, c, k, r0, el, L, W, c0, c1, bend=0, cup=.2, phase=0, nu=4, nv=2, prof=None, R=None, ruffle=0, curl=0, back=None, jitter=0, rng=None, edge=None):
    """petals around an axis; el = degrees above the ground"""
    prof = prof or (lambda t: np.interp(t, [0, .15, .55, .82, 1], [.30, .55, 1, .72, .06])); R = np.eye(3) if R is None else R
    for i in range(k):
        a = phase + i * 2 * np.pi / k; e = np.radians(el + (rng.uniform(-jitter, jitter) if rng is not None else 0)); o = V(np.cos(a), 0, np.sin(a)); d = R @ (o * np.cos(e) + UP * np.sin(e)); up = R @ (UP * np.cos(e) - o * np.sin(e)); b = np.asarray(c) + R @ (o * r0)
        v, f, n, u, w = sheet(b, d, up, L, W, nu, nv, prof, bend=bend, cup=cup, both=True, ruffle=ruffle, curl=curl); h = len(v) // 2; col = mix(c0, c1, u ** 1.2); 
        if edge is not None: col = mix(col, edge, np.abs(w) ** 3 * .8 * (u > .2))
        if back is not None: col[h:] = mix(col[h:], back, .55)
        m.add(v, f, col, n)
def fruit(m, c, r, col0, col1, sub=2, R=None): v, f, n = ellipsoid(np.asarray(c, float), r, sub, R); m.add(v, f, mix(col0, col1, np.clip(n[:, 1] * .5 + .5, 0, 1)), n)
def stalk(m, pts, r0, r1, c0, c1, sides=5, n=5): p = curve(pts, n); v, f, nn, t, a = tube(p, np.linspace(r0, r1, n), sides, cap=True); m.add(v, f, mix(c0, c1, t), nn); return p
GN = (hexc('1f6a34'), hexc('55b043'), hexc('c7ea76')); DGN = (hexc('174a30'), hexc('2f7d42'), hexc('93cf6a')); BR0, BR1 = hexc('5a3d28'), hexc('9a7048')

def coconut(p):
    path = [(0, -.2, 0), (.15, 1.2, 0), (.5, 2.5, 0), (1.0, 3.6, 0)]; c = curve(path, 9); v, f, n, t, a = tube(c, np.interp(np.linspace(0, 1, 9), [0, .15, 1], [.52, .34, .26]), 8, cap=False); r = np.repeat(np.arange(9), 8); p.K.add(v, f, mix(hexc('7a6548'), hexc('c9b48a'), .35 + .5 * (r % 2)), n); top = V(1.0, 3.6, 0)
    for i in range(8): frond(p.K, top + V(0, .1, 0), i * .785, [.95, .45, .7][i % 3], 2.9, .75, 6, 1.7, (hexc('2c7a34'), hexc('b4dc55')), rib=.03, saw=.5, tipw=.05)
    for i in range(4): a = i * 1.57 + .5; fruit(p.B, top + V(np.cos(a) * .62, -.62, np.sin(a) * .62), .56, hexc('7a4a24'), hexc('d79a58'), 2)
def wild_banana(p):
    stalk(p.K, [(0, -.2, 0), (.05, 1.6, 0), (0, 3.2, 0)], .42, .26, hexc('8f9a4a'), hexc('c3d877'), 8, 4); pr = lambda t: np.interp(t, [0, .06, .22, .6, .85, 1], [.12, .14, .85, 1, .7, .04])
    for i in range(7): a = i * 2.4; e = np.radians(68 - i * 5); lf(p.K, (0, 3.0, 0), V(np.cos(a) * np.cos(e), np.sin(e), np.sin(a) * np.cos(e)), 3.6, 1.25, (hexc('2f8a3a'), hexc('86cf46'), hexc('dff08a')), bend=-70, nu=5, prof=pr)
    s = [(.1, 3.0, .1), (.7, 3.3, .3), (1.15, 2.6, .5), (1.2, 1.5, .52)]; stalk(p.K, s, .09, .06, hexc('7da04a'), hexc('9fb95a'), 5, 7)
    for row, y in enumerate((2.55, 2.1, 1.7)):
        for i in range(7): a = i * .9 + row * .4; o = V(np.cos(a), 0, np.sin(a)); b = V(1.17, y, .5); q = curve([b + o * .08, b + o * .36 + V(0, -.05, 0), b + o * .46 + V(0, .30, 0)], 4); v, f, n, t, an = tube(q, [.06, .115, .11, .035], 5, cap=True, cap0=True); p.B.add(v, f, mix(hexc('f2b91e'), hexc('ffe75a'), np.clip(n[:, 1] * .5 + .5, 0, 1)) * np.where(t > .97, .55, 1)[:, None], n)
    fruit(p.B, (1.2, 1.12, .52), (.24, .46, .24), hexc('5a1c44'), hexc('a8437c'), 1)
def fiddlehead(p):
    rng = np.random.RandomState(1)
    for i, (az, H, R, s) in enumerate(((0, 2.6, .25, 1.0), (2.0, 1.9, .55, .82), (4.2, 1.6, .6, .74), (5.4, 2.1, .7, .66))):
        o = V(np.cos(az), 0, np.sin(az)); b = o * .18; pts = [b, b + o * R * .2 + V(0, H * .5, 0), b + o * R * .6 + V(0, H * .92, 0)]; c = pts[-1] + o * .55 * s + V(0, .1, 0); r = .62 * s; th = np.linspace(np.pi, np.pi - 2 * np.pi * 1.55, 20); rr = r * np.exp(-np.linspace(0, 1, 20) * 1.55); pts += [c + o * np.cos(t) * q + V(0, np.sin(t) * q, 0) for t, q in zip(th, rr)]
        q = np.array(pts); d = np.linalg.norm(np.diff(q, axis=0), axis=1); s_ = np.concatenate([[0], np.cumsum(d)]) / d.sum(); T_ = np.linspace(0, 1, 26); q = np.stack([np.interp(T_, s_, q[:, k]) for k in range(3)], 1); v, f, n, t, a = tube(q, np.interp(T_, [0, .5, 1], [.17, .15, .10]) * (s ** .4), 7, cap=True); p.B.add(v, f, mix(hexc('2f8f3a'), hexc('b6ee5a'), np.clip(t * 1.1, 0, 1)), n)
        side = np.cross(UP, o)
        for j in range(8, 25): 
            for sg in (-1, 1): cone(p.B, q[j] + side * sg * .07, unit(side * sg + unit(q[j] - c) * .5), .055, .20 * s, 3, hexc('5cb847'), hexc('d8f58a'))
    for i in range(6): frond(p.K, V(0, .1, 0), i * 1.05 + .4, .8, 1.7, .45, 5, 1.8, (hexc('1f6a34'), hexc('8fd04a')), saw=.35, lean=.35, tipw=.04)
def torch_ginger(p):
    stalk(p.K, [(0, -.2, 0), (.06, 2, 0), (0, 3.5, 0)], .15, .13, hexc('7a3a48'), hexc('c05a6a'), 6, 5); c = V(0, 3.45, 0); a, b, e = hexc('e0245a'), hexc('ff6a88'), hexc('ffdfe2')
    for k, el, L, W, y, ph, bd in ((9, -8, 1.35, .74, 0, 0, 35), (8, 24, 1.15, .66, .16, .35, 28), (8, 48, 1.05, .56, .34, .1, 18), (7, 66, .95, .46, .56, .4, 10), (6, 80, .9, .34, .8, 0, 4)): pring(p.B, c + V(0, y, 0), k, .12, el, L, W, a, b, bend=bd, cup=.22, phase=ph, nu=3, edge=e)
    fruit(p.B, c + V(0, 1.15, 0), (.24, .62, .24), hexc('c21d4a'), hexc('ff8a8f'), 1)
    for i in range(5): t = i * 2.4 + 1; e_ = np.radians(62 - i * 6); lf(p.K, (0, .1 + i * .15, 0), V(np.cos(t) * np.cos(e_), np.sin(e_), np.sin(t) * np.cos(e_)), 2.9 - i * .15, .72, GN, bend=-48, nu=5)
def small_tree(p, H, cl, pal, leaves=95, size=1.2, tone='warm', r=.27):
    rng = np.random.RandomState(3); trunk(p.K, [(0, -.3, 0), (.12, H * .5, .05), (0, H, 0)], r, r * .62, 7, butt=.4, fins=4, n=5, tone=tone, moss=1.0, flare=.30)
    for i, (c, rr) in enumerate(cl[1:]): limb(p.K, (0, H * .8, 0), np.array(c) - V(0, rr[1] * .3, 0), r * .42, r * .2, sides=4, n=3, tone=tone, seed=i)
    crown(p.K, cl, pal, leaves, size, 1, rng, wide=.5)
def cacao(p):
    small_tree(p, 3.1, [((0, 4.3, 0), (1.6, 1.15, 1.6)), ((1.1, 3.8, .5), (1.05, .8, 1.0)), ((-1.0, 3.9, -.4), (1.1, .8, 1.05)), ((-.1, 3.7, 1.0), (1.0, .75, .95))], JUNGLE, 640, .9)
    for (a, y, s, c0, c1) in ((.3, 2.2, 1, 'c2571a', 'ffb347'), (2.5, 1.6, .9, 'b88a1a', 'ffe05a'), (4.4, 2.5, .85, '7a1f1c', 'e2553a'), (1.5, 1.05, .8, 'c46a1c', 'ffc451')):
        o = V(np.cos(a), 0, np.sin(a)); b = o * (.52 + .12 * s) + V(0, y, 0); v, f, n, t, an = lathe([(.02, .62), (.14, .52), (.27, .22), (.30, -.05), (.24, -.36), (.12, -.60), (.02, -.76)], 10, shape=lambda t_, A: 1 + .10 * np.cos(A * 5)); v, n = v * s, n; R = rotm(V(-o[2], 0, o[0]), -12); p.B.add(v @ R.T + b, f, mix(hexc(c0), hexc(c1), np.clip(.5 + .55 * np.cos(an * 5) * .5 + n[:, 1] * .4, 0, 1)), n @ R.T); stalk(p.K, [o * .2 + V(0, y + .75 * s, 0), b + V(0, .6 * s, 0)], .05, .05, BR0, BR1, 4, 2)
def rambutan(p):
    small_tree(p, 2.7, [((0, 3.8, 0), (1.55, 1.1, 1.55)), ((1.05, 3.35, -.4), (1.0, .75, 1.0)), ((-1.0, 3.4, .5), (1.05, .78, 1.0))], JUNGLE, 640, .9, r=.25); rng = np.random.RandomState(5)
    for i in range(9):
        a = i * 2.4; r = 1.05 + .35 * (i % 2); c = V(np.cos(a) * r, 2.55 + .28 * (i % 3), np.sin(a) * r); s = rng.uniform(.30, .38); fruit(p.B, c, s, hexc('a3122a'), hexc('f0344a'), 1); stalk(p.K, [c + V(0, s, 0), c * V(.7, 1, .7) + V(0, .9, 0)], .035, .035, BR0, BR1, 3, 2)
        for d in fib(26): cone(p.B, c + d * s * .92, unit(d + V(0, -.35, 0)), .055, .24, 3, hexc('d42a40'), hexc('f6d25a'), bend=V(0, -.25, 0))
def spiky(m, c, r, L, c0, c1, sub=1, R=None):
    v, f = ico(sub); r = np.broadcast_to(np.asarray(r, float), 3); vs, cs, ns, fs = [], [], [], []
    for t in f: q = v[t] * r; mid_ = q.mean(0); nn = unit(unit(mid_ / r) / r); tip = mid_ + nn * L; z = len(vs); vs += [q[0], q[1], q[2], tip]; k = np.clip(nn[1] * .5 + .5, 0, 1); cs += [c0 * (.75 + .3 * k)] * 3 + [mix(c1, c1 * 1.1, k)]; ns += [unit(x / r) for x in q] + [nn]; fs += [[z, z+1, z+3], [z+1, z+2, z+3], [z+2, z, z+3]]
    vs = np.array(vs); vs = vs if R is None else vs @ R.T; ns = np.array(ns); ns = ns if R is None else ns @ R.T; m.add(vs + c, np.array(fs), np.clip(np.array(cs), 0, 1), ns)
def durian(p):
    small_tree(p, 3.3, [((0, 4.5, 0), (1.75, 1.15, 1.75)), ((1.2, 3.95, .5), (1.1, .8, 1.05)), ((-1.15, 4.05, -.6), (1.15, .82, 1.1)), ((0, 3.9, -1.15), (1.05, .75, 1.0))], JUNGLE, 620, .95)
    for (x, y, z, s) in ((1.05, 2.15, .3, 1), (-.9, 1.75, -.45, .86), (.15, 2.6, 1.05, .74)): spiky(p.B, V(x, y, z), V(.62, .78, .62) * s, .24 * s, hexc('7d8a2c'), hexc('e6dc6a'), 2 if s == 1 else 1); stalk(p.K, [V(x, y + .72 * s, z), V(x * .55, 3.6, z * .55)], .06, .07, BR0, BR1, 4, 3)
def pitcher_plant(p):
    stalk(p.K, [(0, -.2, 0), (.2, 1.4, 0), (-.1, 2.8, .1), (.1, 3.9, 0)], .13, .07, hexc('2f6b38'), hexc('7fae4c'), 5, 8)
    for i, (az, y, R, s) in enumerate(((.2, 3.3, 1.25, 1.0), (2.4, 2.5, 1.2, .86), (4.3, 1.8, 1.1, .74))):
        o = V(np.cos(az), 0, np.sin(az)); lf(p.K, V(0, y, 0), unit(o + V(0, .35, 0)), 1.35, .55, GN, bend=-35, nu=4); e = o * R + V(0, y - .1, 0); b = o * (R + .12) + V(0, y - 1.95 * s, 0); stalk(p.K, [e, e + o * .32 + V(0, -.75 * s, 0), b + o * .30 + V(0, -.05, 0), b], .035, .045, hexc('8fae4a'), hexc('b7a24a'), 4, 8)
        v, f, n, t, a = lathe([(.03, -.05), (.24, .06), (.36, .38), (.33, .78), (.26, 1.12), (.33, 1.34), (.44, 1.40), (.40, 1.30), (.24, 1.14), (.20, .8)], 12); sp = noise(np.stack([a * 1.5, t * 7, a * 0 + i], 1), 5); c = mix(hexc('9fb743'), hexc('d9d96a'), np.clip(1 - t * 1.6, 0, 1)); c = np.where(((sp > .12) & (t < .62))[:, None], hexc('b5302f'), c); c = np.where(((t > .52) & (t < .80))[:, None], hexc('d8263a'), c); c = np.where((t > .85)[:, None], hexc('5a1420'), c); p.B.add(v * s + b, f, c, n); lid = b + (V(0, 1.38, 0) - o * .36) * s; lf(p.B, lid, unit(o + V(0, .9, 0)), .95 * s, .66 * s, (hexc('8f9f3a'), hexc('d24a40'), hexc('f0b060')), bend=-55, nu=3)
def dragon_fruit(p):
    stalk(p.K, [(0, -.2, 0), (0, 1.4, 0), (0, 2.6, 0)], .24, .2, hexc('6f7a4a'), hexc('8f9f5a'), 7, 3)
    for i in range(7):
        a = i * .8976; o = V(np.cos(a), 0, np.sin(a)); q = curve([(0, 2.35, 0), o * .55 + V(0, 3.1, 0), o * 1.35 + V(0, 2.75, 0), o * 1.7 + V(0, 1.75, 0)], 8); v, f, n, t, an = tube(q, [.15, .22, .24, .24, .22, .2, .16, .06], 6, shape=lambda t_, A: np.where(np.arange(6) % 2 == 0, 1.35, .55), cap=True); p.K.add(v, f, mix(hexc('2f7d42'), hexc('8fca5a'), np.where(np.isclose(np.tile(np.arange(6) % 2, 9)[:len(v)] if len(v) <= 54 else 0, 0), .8, .2)), n)
    for i in range(4):
        a = i * 1.571 + .45; o = V(np.cos(a), 0, np.sin(a)); c = o * 1.55 + V(0, 1.45 + .25 * (i % 2), 0); s = 1 - .1 * (i % 2); fruit(p.B, c, V(.42, .56, .42) * s, hexc('c0166a'), hexc('ff4fa0'), 2)
        for j, d in enumerate(fib(16)):
            if d[1] < .85: lf(p.B, c + d * V(.40, .54, .40) * s, unit(d * .7 + V(0, -.65, 0) if d[1] < 0 else d + V(0, .5, 0)), .42 * s, .20 * s, (hexc('e02a86'), hexc('b6e05a'), hexc('e6f58a')), bend=20, nu=2, nv=1)
def sacred_lotus(p):
    for (x, z, r, y) in ((-.4, .3, 1.75, .25), (1.6, 1.2, 1.15, .4), (1.2, -1.4, .95, .15)):
        k = 16; a = np.linspace(.15, 2 * np.pi - .15, k); v = np.vstack([[0, 0, 0], np.stack([np.cos(a) * r * .6, .06 + .02 * np.sin(a * 5), np.sin(a) * r * .6], 1), np.stack([np.cos(a) * r, .20 + .07 * np.sin(a * 4), np.sin(a) * r], 1)]) + V(x, y, z); f = [[0, i + 2, i + 1] for i in range(k - 1)]; f += sum([[[1 + i, 2 + i, 1 + k + i], [2 + i, 2 + k + i, 1 + k + i]] for i in range(k - 1)], []); f = np.array(f); c = np.vstack([hexc('c9ec7c'), np.tile(hexc('4aa356'), (k, 1)), np.tile(hexc('2c7d48'), (k, 1))]); c[1:k + 1] = mix(c[1:k + 1], hexc('b6e07a'), (np.arange(k) % 2) * .5); p.K.add(v, np.vstack([f, f[:, ::-1]]), c, np.tile(UP, (len(v), 1)))
    stalk(p.K, [(0, -.1, 0), (.15, 1.3, 0), (0, 2.5, 0)], .10, .09, hexc('3f8a42'), hexc('8fc45a'), 6, 4); c = V(0, 2.5, 0); w, t_ = hexc('fff3f7'), hexc('ff5fa2')
    for k, el, L, W, y, ph in ((9, 12, 1.5, .78, 0, 0), (8, 36, 1.42, .72, .05, .35), (7, 58, 1.25, .62, .1, .1)): pring(p.B, c + V(0, y, 0), k, .16, el, L, W, w, t_, bend=38, cup=.28, phase=ph, nu=4, back=hexc('ffe3ee'))
    v, f, n, t, a = lathe([(.10, .1), (.24, .42), (.30, .56), (.02, .58)], 10); p.B.add(v + c, f, mix(hexc('c9b62e'), hexc('ffe86a'), t), n)
    for i in range(18): a = i * 2 * np.pi / 18; o = V(np.cos(a), 0, np.sin(a)); cone(p.B, c + o * .26 + V(0, .2, 0), unit(o * .7 + UP), .03, .52, 3, hexc('f2c230'), hexc('fff2a0'))
def ghost_orchid(p):
    v, f, n, t, a = tube(curve([(-1.1, .15, .1), (0, .32, 0), (1.2, .2, -.15)], 6), [.18, .22, .24, .22, .2, .15], 7, cap=True, cap0=True); mo = smooth(.1, .7, n[:, 1] + .3 * noise(v * 2, 2)); p.K.add(v, f, mix(mix(BR0, BR1, n[:, 0] * .5 + .5), hexc('8fbf4a'), mo), n)
    for i in range(9): a = i * .7; o = V(np.cos(a), 0, np.sin(a)); stalk(p.K, [(0, .4, 0), o * .5 + V(0, .5, 0), o * 1.0 + V(0, .15, 0), o * 1.35 + V(0, .02, 0)], .06, .03, hexc('8fa58c'), hexc('cfe0c4'), 4, 5)
    stalk(p.K, [(0, .3, 0), (.35, 1.6, 0), (.5, 2.8, .1), (.15, 3.5, .25)], .07, .05, hexc('6f8f6a'), hexc('a9c79a'), 5, 8); c = V(.1, 3.35, .42); w, g = hexc('ffffff'), hexc('cfeed2')
    for a, L, W in ((90, 1.25, .34), (28, 1.35, .32), (152, 1.35, .32), (-18, 1.15, .30), (198, 1.15, .30)): r = np.radians(a); lf(p.B, c, V(np.cos(r), np.sin(r), .12), L, W, (g, w, w), bend=-28, up=V(0, 0, 1), nu=4)
    lf(p.B, c + V(0, -.05, .05), V(0, -.6, .8), .95, .85, (hexc('e8f6d8'), w, w), bend=-40, up=V(0, .8, .6), nu=4, prof=lambda t: np.interp(t, [0, .3, .7, 1], [.35, .9, 1, .5]))
    for s in (-1, 1): q = curve([c + V(s * .22, -.55, .62), c + V(s * .55, -1.1, .7), c + V(s * .75, -1.75, .45), c + V(s * 1.05, -2.15, .55), c + V(s * 1.25, -1.95, .85)], 12); v, f, n, t, a = tube(q, np.interp(np.linspace(0, 1, 12), [0, .3, 1], [.13, .085, .02]), 5, cap=True); p.B.add(v, f, mix(w, g, t), n)
    stalk(p.B, [c + V(0, -.1, -.05), c + V(0, -.7, -.35), c + V(.05, -1.5, -.4)], .07, .02, g, w, 4, 5)
def lions_mane(p):
    rng = np.random.RandomState(7); v, f, n, t, a = tube(curve([(-1.9, .62, .1), (0, .72, 0), (1.9, .62, -.1)], 6), [.68, .66, .66, .62, .6, .56], 10, cap=True, cap0=True); mo = smooth(.35, .8, n[:, 1] + .4 * noise(v * 1.3, 2)); p.K.add(v, f, mix(bark_col(v, n, t, a, 'warm', 0), hexc('8dbb48'), mo * .9), n); c = V(.1, 1.95, .05); fruit(p.B, c, (1.0, .82, .95), hexc('e2cfa2'), hexc('fffaf0'), 2)
    for d in fib(150):
        if d[1] < .55: b = c + d * V(.98, .8, .93); L = (.85 - .55 * max(0, d[1])) * rng.uniform(.8, 1.1); cone(p.B, b, unit(d * V(.55, .2, .55) + V(0, -.75, 0)), .085, L, 4, hexc('fffaf0'), hexc('f3e0b4'))
def jade_vine(p):
    for s in (-1, 1): stalk(p.K, [(s * 1.5, -.2, 0), (s * 1.75, 2, .1), (s * 1.1, 4.1, 0), (0, 4.75, 0)], .16, .11, BR0, hexc('8f7a4a'), 6, 8)
    for i in range(10): a = i * 2.4; x = np.linspace(-1.3, 1.3, 10)[i]; lf(p.K, V(x, 4.6 - abs(x) * .4, 0), unit(V(np.cos(a) * .6, .25, np.sin(a))), 1.3, .72, GN, bend=-40, nu=3)
    stalk(p.K, [(0, 4.7, 0), (0, 2.6, 0), (0, .9, 0)], .05, .03, hexc('6a8f5a'), hexc('4fb88a'), 4, 4)
    for i in range(44):
        t = i / 43; y = 4.25 - 3.5 * t; a = i * 2.4; o = V(np.cos(a), 0, np.sin(a)); s = (1 - t) ** .7 * .85 + .25; b = V(0, y, 0) + o * .05; q = curve([b, b + o * .30 * s + V(0, .04, 0), b + o * .52 * s + V(0, .26 * s, 0), b + o * .44 * s + V(0, .56 * s, 0)], 4); v, f, n, tt, an = tube(q, np.array([.05, .13, .11, .015]) * (s * .6 + .4), 4, cap=True); p.B.add(v, f, mix(hexc('0f9f8a'), hexc('7dffe0'), np.clip(tt * .8 + .25 * n[:, 1] + .1, 0, 1)), n)
def shroom(p, x, z, h, r, tilt, az, g0, g1, stem0, stem1):
    R = rotm(V(np.cos(az), 0, np.sin(az)), tilt); b = V(x, 0, z); v, f, n, t, a = lathe([(.15 * r + .05, -.1), (.10 * r + .03, h * .5), (.12 * r + .03, h)], 7); p.K.add(v @ R.T + b, f, mix(stem0, stem1, t), n @ R.T); c = b + R @ V(0, h, 0)
    v, f, n, t, a = lathe([(.12 * r, -.02), (.92 * r, -.10 * r), (r, .04 * r), (.86 * r, .32 * r), (.5 * r, .56 * r), (.02, .64 * r)], 12); col = mix(g0, g1, np.clip(t * 1.1, 0, 1)); col = np.where(((noise(np.stack([a * 1.6, t * 5, a * 0 + h * 3], 1), 4) > .42) & (t > .45))[:, None], hexc('f4ffe8'), col); p.G.add(v @ R.T + c, f, col, n @ R.T)
def nightlight_mushroom(p):
    v, f = ico(2); q = v * V(1.7, .55, 1.4) * (1 + .16 * fbm(v * 1.6, 2, 3))[:, None]; q[:, 1] = np.maximum(q[:, 1], -.2); n = normals(q, f); p.K.add(q, f, mix(mix(hexc('3d3a44'), hexc('77727c'), n[:, 1] * .5 + .5), hexc('5f9a4a'), smooth(.55, .95, n[:, 1] + .3 * noise(q * 1.5, 1)) * .8), n)
    for a in ((0, 0, 2.5, .92, 4, 0), (.95, .35, 1.6, .66, 14, 1.2), (-.85, .55, 1.9, .72, 12, 3.4), (.3, -.95, 1.15, .52, 14, 5), (-.65, -.7, .9, .44, 16, 4), (1.25, -.45, .7, .34, 18, .3)): shroom(p, *a, hexc('1fae6a'), hexc('b6ff8a'), hexc('cfe8c8'), hexc('f2ffe6'))
def dragons_blood_tree(p):
    H = 2.4; trunk(p.K, [(0, -.3, 0), (.1, 1.2, 0), (0, H, 0)], .46, .36, 8, butt=.35, fins=4, n=5, tone='pale', moss=0, flare=.25)
    for i in range(6):
        a = i * 1.047; o = V(np.cos(a), 0, np.sin(a)); m_ = o * .75 + V(0, H + .95, 0); limb(p.K, (0, H - .1, 0), m_, .24, .17, sides=5, n=3, tone='pale', seed=i)
        for j in (-1, 0, 1): b = a + j * .36; o2 = V(np.cos(b), 0, np.sin(b)); limb(p.K, m_, o2 * (1.75 - .5 * abs(j) * 0) + V(0, H + 1.75, 0), .13, .08, sides=4, n=2, tone='pale', seed=j)
    rng = np.random.RandomState(9); v, f, n, t, a = lathe([(.05, 3.95), (1.5, 3.95), (2.55, 4.15), (2.7, 4.42), (2.2, 4.95), (1.2, 5.32), (.02, 5.45)], 16); p.B.add(v, f, mix(hexc('1b4f38'), hexc('4f9a4a'), np.clip((v[:, 1] - 3.9) / 1.5, 0, 1)), n)
    for i in range(150): r = 2.72 * np.sqrt((i + .5) / 150); a = i * 2.4; y = np.interp(r, [0, 1.2, 2.2, 2.7], [5.42, 5.28, 4.92, 4.42]); o = V(np.cos(a), 0, np.sin(a)); cone(p.B, o * r + V(0, y - .1, 0), unit(o * (.25 + r * .32) + UP * (1.1 - r * .25) + rng.normal(0, .15, 3)), .17, .62, 3, hexc('2f7a44'), hexc('b7e26a'))
    for (a, y, L) in ((.3, 1.9, .8), (2.2, 1.5, .6), (4.0, 2.1, 1.0), (5.2, 1.2, .5)): o = V(np.cos(a), 0, np.sin(a)); q = o * .47 + V(0, y, 0); stalk(p.G, [q, q + o * .07 + V(0, -L * .5, 0), q + o * .10 + V(0, -L, 0)], .05, .09, hexc('ff2a3a'), hexc('d00a22'), 5, 4)
def corpse_flower(p):
    rf = lambda t_, A: 1 + (.02 + .15 * t_ ** 2) * np.sin(A * 11)
    prof = [(.45, .15), (.72, .7), (.88, 1.3), (1.22, 1.85), (1.85, 2.25), (2.35, 2.30)]; v, f, n, t, a = lathe(prof, 33, shape=rf); v[:, 1] += .22 * t ** 2 * np.sin(a * 11 + .8); n = normals(v, f); out = np.sign((n * unit(v * V(1, 0, 1) + 1e-9)).sum(1).mean()); f = f if out > 0 else f[:, ::-1]; n = normals(v, f)
    p.B.add(v, f, mix(hexc('6f8f3e'), hexc('d4d98a'), t), n); p.B.add(v - n * .04, f[:, ::-1], mix(hexc('3a0a24'), hexc('a81f4e'), t ** .8), -n); v, f, n, t, a = lathe([(.42, .5), (.50, 1.5), (.46, 2.6), (.40, 3.8), (.28, 5.2), (.12, 6.0), (.01, 6.2)], 10, shape=lambda t_, A: 1 + .05 * np.sin(A * 5 + t_ * 9)); p.B.add(v, f, mix(mix(hexc('7a5a2a'), hexc('e8cf76'), smooth(.1, .5, t)), hexc('fff0b0'), .3 * (noise(v * 3, 4) > .2)), n); v, f, n = ellipsoid(V(0, .15, 0), (.85, .42, .85), 2, amp=.1); p.K.add(v, f, mix(hexc('5a4a2c'), hexc('8f8a4a'), n[:, 1] * .5 + .5), n)
    for i in range(3): a = i * 2.1 + .5; o = V(np.cos(a), 0, np.sin(a)); lf(p.K, o * .6, unit(o + V(0, .3, 0)), 1.6, .8, DGN, bend=-40)
def coco_de_mer(p):
    from scipy.ndimage import gaussian_filter
    from skimage.measure import marching_cubes
    N = 34; g = np.linspace(-1.7, 1.7, N); X, Y, Z = np.meshgrid(g, g, g, indexing='ij'); d = lambda cx, cy, r, k: np.sqrt(((X - cx) / r[0]) ** 2 + ((Y - cy) / r[1]) ** 2 + (Z / r[2]) ** 2) - 1; a_, b_ = d(-.55, .0, (.74, 1.12, .66), 0), d(.55, .0, (.74, 1.12, .66), 0); k = .16; h = np.clip(.5 + .5 * (b_ - a_) / k, 0, 1); s = b_ * (1 - h) + a_ * h - k * h * (1 - h); v, f, _, _ = marching_cubes(-s, 0); v = v / (N - 1) * 3.4 - 1.7
    import fast_simplification; v, f = fast_simplification.simplify(v.astype(np.float32), f.astype(np.uint32), target_count=520); v = np.asarray(v, float); f = np.asarray(f, int); n = normals(v, f); n = n if (n * v).sum() > 0 else -n; f = f if (np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]) * n[f[:, 0]]).sum() > 0 else f[:, ::-1]; c = mix(hexc('4a2f1c'), hexc('a8703c'), np.clip(n[:, 1] * .4 + .5 + .2 * noise(v * V(5, 1.2, 5), 2), 0, 1)); c = mix(c, hexc('2a1a10'), np.exp(-(v[:, 0] / .16) ** 2) * .8); p.B.add(v * 1.05 + V(0, 1.22, .55), f, c, n)
    stalk(p.K, [(0, -.2, -.9), (0, 1.8, -1.0), (.05, 3.3, -1.1)], .28, .2, hexc('8a7a5a'), hexc('c7b78a'), 7, 5); hub = V(0, 3.3, -1.1)
    for i, (az, el) in enumerate(((90, 55), (25, 45), (155, 45), (60, 82), (120, 80), (-25, 25), (205, 25))):
        r = np.radians(az); e = np.radians(el); d_ = V(np.cos(r) * np.cos(e), np.sin(e), -.25 - .35 * np.sin(r) * np.cos(e)); d_ = unit(d_); c = hub + d_ * .9; stalk(p.K, [hub, c], .06, .05, hexc('6f9a4a'), hexc('9fc05a'), 4, 2); F = frame(d_, V(0, 0, 1)); s_ = F[:, 0]; k = 12; vs, cs, ns = [c], [hexc('d7ee86')], [F[:, 1]]
        for j in range(k + 1): q = np.radians(-118 + 236 * j / k); rr = 1.35 if j % 2 == 0 else 1.02; vs.append(c + (d_ * np.cos(q) + s_ * np.sin(q)) * rr + F[:, 1] * (-.12 if j % 2 == 0 else .10)); cs.append(hexc('8fd04a') if j % 2 == 0 else hexc('2f8a40')); ns.append(F[:, 1])
        ff = np.array([[0, j + 1, j + 2] for j in range(k)]); vv = np.array(vs); fn = np.cross(vv[ff[:, 1]] - vv[0], vv[ff[:, 2]] - vv[0]) @ F[:, 1]; ff = ff if fn.sum() > 0 else ff[:, ::-1]; p.K.add(vv, ff, np.array(cs), np.array(ns)); p.K.add(vv, ff[:, ::-1], np.array(cs) * .85, -np.array(ns))
def middlemist_red(p):
    rng = np.random.RandomState(12); trunk(p.K, [(0, -.2, 0), (0, .8, 0), (0, 1.4, 0)], .26, .2, 6, n=3, moss=0); cl = [((0, 2.2, 0), (1.45, 1.2, 1.45)), ((.95, 1.75, .5), (1.0, .85, 1.0)), ((-.95, 1.8, -.3), (1.05, .88, 1.0)), ((0, 1.65, -.95), (1.0, .8, .95))]; crown(p.K, cl, DEEP, 460, .72, 1, rng, wide=.55)
    for d, s in (((.55, .75, .75), .62), ((-.65, .5, .8), .56), ((.05, 1, .1), .66), ((-.9, .55, -.2), .54), ((.95, .35, -.1), .56), ((.2, .5, -1), .56), ((.2, -.05, 1.1), .5)):
        d = unit(V(*d)); c = V(0, 2.05, 0) + d * V(1.55, 1.25, 1.5); F = frame(d); R = np.stack([F[:, 0], F[:, 2], np.cross(F[:, 0], F[:, 2])], 1)
        for k, el, L, y, ph in ((7, 8, 1, 0, 0), (6, 34, .86, .05, .4), (5, 58, .66, .1, .1), (4, 76, .48, .14, .5)): pring(p.B, c + d * y * s, k, .06 * s, el, L * s, .72 * s * L, hexc('d42a62'), hexc('ff7ba4'), bend=35, cup=.3, phase=ph, nu=2, R=R)
        fruit(p.B, c + d * .3 * s, .13 * s, hexc('f2b02a'), hexc('fff09a'), 0)
def rafflesia(p):
    rng = np.random.RandomState(14); pr = lambda t: np.interp(t, [0, .12, .45, .75, .93, 1], [.55, .8, 1.0, .92, .55, .16])
    for i in range(5):
        a = i * 1.2566; o = V(np.cos(a), 0, np.sin(a)); d = unit(o + V(0, .28, 0)); v, f, n, u, w = sheet(o * .95 + V(0, .55, 0), d, UP, 2.35, 2.45, 8, 8, pr, bend=-42, cup=.10, both=True, thick=.16, ruffle=.02, waves=2); h = len(v) // 2; sp = noise(np.stack([u * 8.5 + i * 3, w * 6.2, u * 0], 1), 21); c = mix(hexc('9a1416'), hexc('e8402c'), np.clip(u * .7 + .25 + .15 * (1 - np.abs(w)), 0, 1)); c = np.where((sp > .36)[:, None], mix(c, hexc('ffe2bf'), .8), c); c[h:] = mix(hexc('7a1a18'), hexc('b84a34'), u[h:]); p.B.add(v, f, c, n)
        e = [];  # rim closing top and bottom sheet
    v, f, n, t, a = lathe([(1.15, .15), (1.42, .55), (1.38, .98), (1.12, 1.22), (.86, 1.18), (.80, .95), (.92, .55), (.5, .38), (.02, .34)], 18, shape=lambda t_, A: 1 + .03 * np.sin(A * 9)); c = mix(hexc('b5302a'), hexc('ff7a52'), np.clip(t * 2.2, 0, 1)); c = np.where((t > .55)[:, None], mix(hexc('5a0f16'), hexc('2a060c'), (t - .55) * 2.2), c); sp = noise(np.stack([a * 2.2, t * 8, a * 0], 1), 8); c = np.where(((sp > .3) & (t < .5))[:, None], hexc('ffd9b0'), c); p.B.add(v, f, c, n)
    for i in range(11): a = i * 2.4; r = .12 + .15 * np.sqrt(i); cone(p.B, V(np.cos(a) * r, .36, np.sin(a) * r), unit(V(np.cos(a) * r * .5, 1, np.sin(a) * r * .5)), .06, .5, 4, hexc('c2452c'), hexc('ffd27a'))
    for i in range(6): a = i * 1.05 + .6; o = V(np.cos(a), 0, np.sin(a)); lf(p.K, o * 1.6 + V(0, .05, 0), unit(o + V(0, .15, 0)), 1.9, .85, DGN, bend=-22)
def volcano_lotus(p):
    rng = np.random.RandomState(15); v, f = ico(2); q = v * V(1.75, .85, 1.6) * (1 + .22 * fbm(v * 1.5, 2, 6))[:, None]; q[:, 1] = np.maximum(q[:, 1], -.25) + .1; w = q[f].reshape(-1, 3); ff = np.arange(len(w)).reshape(-1, 3); n = np.repeat(unit(np.cross(w[1::3] - w[0::3], w[2::3] - w[0::3])), 3, 0); p.K.add(w, ff, mix(hexc('241f22'), hexc('5a5054'), np.clip(n[:, 1] * .5 + .5, 0, 1)), n)
    for i in range(7): a = i * .9; o = V(np.cos(a), 0, np.sin(a)); s = V(-o[2], 0, o[0]); y = [.86, .58, .22]; r = [.35, 1.1, 1.62]; pts = [o * r_ * V(1, 1, .92) + V(0, y_, 0) + s * rng.uniform(-.15, .15) for r_, y_ in zip(r, y)]; vs = []; [vs.extend([q_ - s * w_, q_ + s * w_]) for q_, w_ in zip(np.array(pts) + V(0, .10, 0) + o * .06, (.13, .09, .02))]; nn = unit(o + UP); p.G.add(np.array(vs), np.array([[0, 2, 1], [1, 2, 3], [2, 4, 3], [3, 4, 5]] + [[1, 2, 0], [3, 2, 1], [3, 4, 2], [5, 4, 3]]), np.vstack([[hexc('ffd24a')] * 2, [hexc('ff7a1e')] * 2, [hexc('e02a08')] * 2]), np.tile(nn, (6, 1)))
    c = V(0, .95, 0); a, b = hexc('ffe27a'), hexc('ff3d0a')
    for k, el, L, W, y, ph in ((9, 14, 1.75, .78, 0, 0), (8, 40, 1.6, .7, .06, .35), (7, 62, 1.4, .6, .12, .1)): pring(p.G, c + V(0, y, 0), k, .2, el, L, W, a, b, bend=36, cup=.28, phase=ph, nu=4)
    fruit(p.G, c + V(0, .45, 0), .32, hexc('fff3b0'), hexc('ffffff'), 1)
def golden_bamboo(p):
    rng = np.random.RandomState(16); pal = (hexc('6f8a1e'), hexc('b7c23a'), hexc('f2e05a'), hexc('fff6a8'))
    for i in range(7):
        a = i * 2.4; r = .18 + .30 * np.sqrt(i); b = V(np.cos(a) * r, -.2, np.sin(a) * r); H = 6.4 - .42 * i + rng.uniform(-.2, .2); o = unit(V(np.cos(a), 0, np.sin(a))); q = curve([b, b + V(0, H * .5, 0) + o * .08 * i * .5, b + V(0, H, 0) + o * .22 * (i * .5 + .4)], 13); rr = np.where(np.arange(13) % 2 == 0, .235, .175) * (1 - .03 * np.arange(13)); v, f, n, t, an = tube(q, rr, 8, cap=True); k = np.concatenate([np.repeat(np.arange(13) % 2, 8), [0]]); p.B.add(v, f, mix(hexc('b8780f'), hexc('ffd84a'), np.clip(.45 + .4 * k + .25 * n[:, 0], 0, 1)), n)
        for j in range(4): y = q[6 + j * 2 - (j == 3)]; an_ = rng.uniform(0, 6.28); spray(p.K, y, unit(V(np.cos(an_), .1, np.sin(an_)) + o * .5), 4, 1.05, pal, rng, .24)
def chrono_vine(p):
    c = V(0, 4.55, 0); th = np.linspace(0, 2 * np.pi, 28, endpoint=False); v, f, n, t, a = tube(np.vstack([np.stack([np.sin(th) * 1.5, np.cos(th) * 1.5, th * 0], 1) + c, [c + V(0, 1.5, 0)]]), .17, 6, cap=False); p.B.add(v, f, mix(hexc('9a6a1a'), hexc('ffe08a'), np.clip(n[:, 2] * .5 + .5 + .2 * n[:, 1], 0, 1)), n)
    for i in range(12): q = i * np.pi / 6; o = V(np.sin(q), np.cos(q), 0); cone(p.B, c + o * 1.6, o, .16, .34, 4, hexc('b8821f'), hexc('ffe9a0')); L = .34 if i % 3 == 0 else .18; stalk(p.G, [c + o * (1.32 - L) + V(0, 0, .02), c + o * 1.32 + V(0, 0, .02)], .055, .055, hexc('5ff5ea'), hexc('d8fffb'), 4, 2)
    v, f, n, t, a = lathe([(.01, .05), (1.34, .05), (1.34, -.05), (.01, -.05)], 28, R=euler(90, 0, 0)); p.B.add(v + c - V(0, 0, .04), f, mix(hexc('173a4a'), hexc('2b6a7a'), np.clip(1 - np.linalg.norm(v[:, :2], axis=1) / 1.4, 0, 1)), n)
    for q, L, w_ in ((0, 1.05, .075), (2.0, .72, .09)): o = V(np.sin(q), np.cos(q), 0); [stalk(p.G, [c + V(0, 0, s * .14), c + o * L + V(0, 0, s * .14)], w_, .02, hexc('eafffd'), hexc('8ffaf0'), 4, 2) for s in (1, -1)]
    fruit(p.G, c, (.17, .17, .22), hexc('5ff5ea'), hexc('ffffff'), 1)
    for s in (0, np.pi):
        t_ = np.linspace(0, 1, 30); a = s + t_ * 9.5; r = .55 - .28 * t_; q = np.stack([np.cos(a) * r, t_ * 3.1, np.sin(a) * r], 1); v, f, n, t, an = tube(q, np.interp(t_, [0, 1], [.13, .08]), 5, cap=True); p.K.add(v, f, mix(hexc('1c4f55'), hexc('3f9a8a'), t), n)
        for j in range(3, 28, 5): fruit(p.G, q[j] * V(1.35, 1, 1.35), .13, hexc('2fd8d0'), hexc('c8fffa'), 1); o = unit(q[j] * V(1, 0, 1)); lf(p.K, q[j], unit(o + V(0, .4, 0)), .75, .36, (hexc('1f6a5a'), hexc('4fc09a'), hexc('b8f5d8')), bend=-35, nu=3)
def gravity_lily(p):
    for (x, y, z, s, sd) in ((0, .75, 0, 1.0, 1), (1.45, 1.55, .5, .46, 2), (-1.25, .55, -.85, .5, 3), (.4, 2.2, -1.35, .32, 4), (-1.35, 1.9, .75, .28, 5)):
        v, f = ico(1); q = v * V(1, .72, .9) * s * (1 + .25 * noise(v * 1.7, sd))[:, None]; q[:, 1] = np.where(q[:, 1] < 0, q[:, 1] * 1.6, q[:, 1]); w = q[f].reshape(-1, 3); ff = np.arange(len(w)).reshape(-1, 3); n = np.repeat(unit(np.cross(w[1::3] - w[0::3], w[2::3] - w[0::3])), 3, 0); p.K.add(w + V(x, y, z), ff, mix(hexc('3c3650'), hexc('8f86a8'), np.clip(n[:, 1] * .5 + .5, 0, 1)), n)
    for i in range(5): a = i * 1.257; o = V(np.cos(a), 0, np.sin(a)); lf(p.K, o * .2 + V(0, 1.3, 0), unit(o + V(0, .5, 0)), 1.3, .4, (hexc('3a2f6a'), hexc('7a6ad0'), hexc('c8b8ff')), bend=30, nu=3)
    stalk(p.K, [(0, 1.3, 0), (.12, 2.4, 0), (0, 3.6, 0)], .09, .07, hexc('5a4f9a'), hexc('a99af0'), 5, 5); c = V(0, 3.6, 0); a, b = hexc('fbeaff'), hexc('8a3dff')
    for k, el, L, W, ph, bd in ((6, 38, 1.9, .82, 0, -62), (6, 62, 1.55, .6, .52, -40)): pring(p.G, c, k, .1, el, L, W, a, b, bend=bd, cup=.22, phase=ph, nu=5, curl=-30)
    for i in range(6): q = i * 1.047 + .3; o = V(np.cos(q), 0, np.sin(q)); stalk(p.G, [c, c + o * .25 + V(0, .8, 0), c + o * .5 + V(0, 1.15, 0)], .03, .03, hexc('ffd9ff'), hexc('ffffff'), 3, 3); fruit(p.G, c + o * .5 + V(0, 1.18, 0), .08, hexc('ffe28a'), hexc('fff8d0'), 0)
    for i in range(7): q = i * .9; fruit(p.G, V(np.cos(q) * (1.35 + .15 * (i % 2)), 4.2 + .28 * (i % 4), np.sin(q) * 1.4), .10 + .05 * (i % 3), hexc('b48aff'), hexc('ffffff'), 1)
def big_bang_seed(p):
    c = V(0, 3.1, 0); fruit(p.G, c, .82, hexc('ffd24a'), hexc('fffbe6'), 2); v, f = ico(1)
    for t in f:
        q = v[t]; m_ = unit(q.mean(0)); 
        if noise(m_ * 1.7, 9) > .30: continue
        sh = m_ * .16; o = c + (q * .92 + (m_ - q) * .10) * 1.0 + sh; i_ = c + (q * .80 + (m_ - q) * .12) + sh; w = np.vstack([o, i_]); ff = [[0, 1, 2], [5, 4, 3]] + sum([[[j, j + 3, (j + 1) % 3], [(j + 1) % 3, j + 3, (j + 1) % 3 + 3]] for j in range(3)], []); W = w[np.array(ff)].reshape(-1, 3); n = np.repeat(unit(np.cross(W[1::3] - W[0::3], W[2::3] - W[0::3])), 3, 0); k = np.clip(n @ m_, 0, 1); p.B.add(W, np.arange(len(W)).reshape(-1, 3), mix(hexc('ff9a4a') * .7, mix(hexc('1c1236'), hexc('5a3f9a'), np.clip(n[:, 1] * .5 + .5, 0, 1)), k), n)
    for arm in range(3):
        for i in range(20): t = i / 19; a = arm * 2.094 + t * 3.6; r = 1.35 + 1.75 * t; R = euler(24, 0, 14); q = R @ V(np.cos(a) * r, 0, np.sin(a) * r) + c; s = .15 * (1 - t * .65); fruit(p.G, q, s, *( (hexc('ff4fc0'), hexc('ffd0f4')) if (arm + i) % 3 else (hexc('3fd8ff'), hexc('e0fbff'))), 0)
    for i in range(7): a = i * .9 + .2; o = V(np.cos(a), 0, np.sin(a)); cone(p.K, o * 1.35 + V(0, -.1, 0), unit(o * .35 + UP - o * .75), .36, 1.35 - .2 * (i % 2), 5, hexc('2a2438'), hexc('6a5a8f'))
    v, f, n = ellipsoid(V(0, .05, 0), (1.7, .4, 1.7), 2, amp=.15); p.K.add(v, f, mix(hexc('2a2438'), hexc('5a4f72'), n[:, 1] * .5 + .5), n); fruit(p.G, V(0, .42, 0), (.55, .12, .55), hexc('ff6ad0'), hexc('ffd0f0'), 1)
SHAPES = [coconut, wild_banana, fiddlehead, torch_ginger, cacao, rambutan, durian, pitcher_plant, dragon_fruit, sacred_lotus, ghost_orchid, lions_mane, jade_vine, nightlight_mushroom, dragons_blood_tree, corpse_flower, coco_de_mer, middlemist_red, rafflesia, volcano_lotus, golden_bamboo, chrono_vine, gravity_lily, big_bang_seed]
MAT = dict(golden_bamboo='Metal', chrono_vine='Metal')
def make(fn):
    p = Plant(); fn(p); full = Mesh(); s = {}
    for k in 'KBG':
        m = getattr(p, k)
        if m.tris: s[k] = full.merge(m)
    a = full.bake(1.6, 48, .03, ground=0., dark=(1, 1, 1), power=.75)[:, None]; full.sky(.12)
    for k, sl in s.items():   # petals and fruit stay clear and bright in the folds, leaves and bark go deeper
        m = getattr(p, k)
        if k != 'G': d = np.array((.74, .66, .74) if k == 'B' else (.50, .56, .60)); m.c = full.c[sl] * (d * (1 - a[sl]) + a[sl])
    out = {}
    for k in s:
        m = getattr(p, k).clean(); out[k] = m
        if k == 'B':  # the same shape in greys, for variants that recolour it completely
            q = Mesh(); q.v, q.n, q.f, q.g = m.v, m.n, m.f, m.g; l = m.c @ V(.3, .55, .15); lo, hi = np.percentile(l, 3), np.percentile(l, 97); l = np.clip((l - lo) / max(hi - lo, .05), 0, 1) * .55 + .42; q.c = np.repeat(l[:, None], 3, 1); out['N'] = q
    return out
def shapes():
    M, X = {}, {}
    for fn in SHAPES:
        for k, m in make(fn).items(): n = f'p_{fn.__name__}{k}'; M[n] = m; X[n] = dict(m={'K': 'Plaster', 'B': MAT.get(fn.__name__, 'SmoothPlastic'), 'N': 'SmoothPlastic', 'G': 'Neon'}[k])
    return M, X
