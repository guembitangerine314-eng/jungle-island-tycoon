# The six swords. Blades are swept from a real cross-section: a bright bevel, a face, a raised lip and a groove that can glow.
from weapons import *
IRN = (IRN[0], IRN[1], H('cfd6de'))
from scipy.interpolate import PchipInterpolator
round_ = lambda q, x, y: PchipInterpolator(x, y)(np.clip(q, x[0], x[-1]))
def strip(m, a, b, ca, cb):
    """a ribbon between two lines of points: smooth along, hard at its sides"""
    a, b = np.asarray(a, float), np.asarray(b, float); k = len(a); v = np.empty((2 * k, 3)); v[0::2] = a; v[1::2] = b; c = np.empty((2 * k, 3)); c[0::2] = np.broadcast_to(ca, (k, 3)); c[1::2] = np.broadcast_to(cb, (k, 3)); f = []
    for i in range(k - 1): q = 2 * i; f += [[q, q + 1, q + 2], [q + 1, q + 3, q + 2]]
    return v, np.array(f), c
def blade(M, G, y0, L, front, back, thick, body, dark, edge, curve_=0., fw=.2, fl=(.04, .8), n=44, single=False, core=None, gedge=None, seed=1):
    t = np.linspace(0, 1, n + 1); a = np.radians(curve_) * t ** 1.3; P = np.zeros((n + 1, 3)); P[:, 1] = y0 + np.concatenate([[0], np.cumsum(np.cos(a[:-1]) * L / n)]); P[:, 2] = np.concatenate([[0], np.cumsum(np.sin(a[:-1]) * L / n)]); S = np.stack([0 * t, np.sin(a), -np.cos(a)], 1)
    e, b = front(t), back(t); tip = np.clip((1 - t) / .16, .05, 1); th = thick * (1 - .4 * t) * tip ** .5; on = smooth(fl[0], fl[0] + .05, t) * (1 - smooth(fl[1] - .10, fl[1], t)); w = np.minimum(fw * (1 - .35 * t), np.minimum(e, b) * .55) * np.maximum(on, .02)
    at = lambda s, x: P + S * np.asarray(s)[:, None] + np.stack([np.asarray(x) * 1., 0 * t, 0 * t], 1)
    nz = .92 + .16 * fbm(np.stack([t * 9, t * 0, t * 0], 1), 2, seed); shade_ = (np.clip(.70 + .5 * t, 0, 1.08) * nz)[:, None]
    for q in (1, -1):
        rows = [(e, 0 * t), (e * .70, q * th * .36), (w, q * th * .5), (w * .72, q * th * (.5 - .26 * on)), (-w * .72, q * th * (.5 - .26 * on)), (-w, q * th * .5), (-b * (.92 if single else .70), q * th * (.46 if single else .36)), (-b, 0 * t if not single else q * th * .30)]
        lines = [at(s, x) for s, x in rows]
        cols = [(edge, mix(edge, body, .45)), (body * shade_, mix(body, edge, .22) * shade_), (edge * .95, dark * 1.1), (dark * .75, dark * .75), (dark * 1.1, edge * .95), (mix(body, edge, .10) * shade_, mix(body, dark, .45) * shade_), ((dark, dark * .8) if single else (mix(edge, body, .45), edge))]
        for j in range(7):
            v, f, c = strip(None, lines[j], lines[j + 1], *cols[j]); nn = normals(v, f)
            if (nn[:, 0] * q).mean() < 0: f = f[:, ::-1]; nn = -nn
            if j == 3 and core is not None and G is not None: G.add(v, f, mix(core[0], core[1], np.clip(.5 + .5 * np.sin(np.repeat(t, 2) * 26), 0, 1)), nn)
            elif (j == 0 or (j == 6 and not single)) and gedge is not None: G.add(v, f, np.where(np.arange(len(v))[:, None] % 2 == (0 if j == 0 else 1), gedge[1], gedge[0]), nn)
            else: M.add(v, f, np.clip(c, 0, 1), nn)
    if single: v, f, c = strip(None, at(-b, th * .3), at(-b, -th * .3), dark, dark); nn = normals(v, f); M.add(v, f if nn[:, 2].mean() > 0 else f[:, ::-1], c, nn if nn[:, 2].mean() > 0 else -nn)
    return P, S
def bar(m, pts, r, c0, c1, sides=8, k=14): p = curve(np.array(pts, float), k); tb(m, p, np.interp(np.linspace(0, 1, k), np.linspace(0, 1, len(r)), r), sides, c0, c1)
def ringy(m, y, r, h, c, sides=16): turned(m, [(r * .8, y - h), (r, y - h * .55), (r * 1.12, y), (r, y + h * .55), (r * .8, y + h)], sides, c[0], c[2])
def cord(m, y0, y1, r, c0, c1, turns=6):
    """a leather strap wound round the grip, over a dark core"""
    turned(m, [(r * .55, y0), (r * .82, y0 + .03), (r * .90, (y0 + y1) / 2), (r * .82, y1 - .03), (r * .55, y1)], 12, c0 * .5, c0 * .8)
    for d in (1, -1):
        u = np.linspace(0, 1, turns * 9 + 1); a = u * turns * 2 * np.pi * d; p = np.stack([np.cos(a) * r * .88, y0 + .06 + (y1 - y0 - .12) * u, np.sin(a) * r * 1.02], 1); tb(m, p, .052, 5, c0, c1)
def gem(g, m, c, r, col, gold):
    v, f = ico(1); p = v * np.array(r); q = p[f].reshape(-1, 3); nn = np.repeat(unit(np.cross(q[1::3] - q[0::3], q[2::3] - q[0::3])), 3, 0); g.add(q + c, np.arange(len(q)).reshape(-1, 3), mix(col[0], col[1], np.clip(nn[:, 1] * .4 + nn[:, 0] * .3 + .5, 0, 1)), nn)
    if m is not None:
        for s in (1, -1): th = np.linspace(0, 2 * np.pi, 17); tb(m, np.stack([0 * th + s * r[0] * .55, np.cos(th) * r[1] * 1.02, np.sin(th) * r[2] * 1.02], 1) + c, .06, 6, gold[0], gold[2], cap=False)
def rune(g, P, S, x, i, k, s, col):
    """a small sign cut into the groove"""
    signs = [[(-1, 0), (0, 1), (1, 0)], [(-1, -1), (-1, 1), (1, 0), (-1, -.2)], [(0, -1), (0, 1), (1, .3)], [(-1, 1), (1, -1), (1, 1)], [(-1, -.6), (0, .8), (1, -.6), (0, -.1)]][k % 5]
    for q in (1, -1): p = np.array([P[i] + S[i] * a * s + UP * b * s * 1.3 + V(q * x, 0, 0) for a, b in signs]); tb(g, p, .032, 4, *col)
def leafy(m, base, d, L, w, c, bend=40): lf(m, base, unit(V(*d)), L, w, c, bend=bend, nu=6)
def sword(t):
    M, K, G = Mesh(), Mesh(), Mesh(); I = round_
    if t == 0:
        blade(M, None, .78, 3.3, lambda q: I(q, [0, .1, .62, .84, .97, 1], [.30, .36, .60, .66, .22, .02]), lambda q: I(q, [0, .8, 1], [.24, .27, .03]), .17, H('8f9aa4'), H('5c6670'), H('eaf1f6'), 3, fw=.09, fl=(.05, .5), single=True, seed=4)
        both(lambda s: outline(K, [(-.24, -.72), (.22, -.80), (.30, -.62), (.17, -.30), (.23, .1), (.17, .5), (.25, .80), (-.25, .80), (-.17, .45), (-.23, 0), (-.16, -.38)], .30, H('8a5632'), H('5a341c')) if s > 0 else None); [both(lambda s: ball(M, (.15 * s, y, 0), (.05, .07, .07), IRN[0], H('d8c48a'))) for y in (-.45, .05, .52)]; tb(K, curve([(0, -.66, .05), (.05, -.98, .16), (-.04, -1.22, .02), (.02, -1.42, .12)], 10), .045, 5, H('7a2f22'), H('c4553a')); outline(M, [(-.36, .76), (.32, .76), (.30, .92), (-.34, .92)], .27, IRN[1], IRN[0])
    elif t == 1:
        P, S = blade(M, None, .86, 3.7, lambda q: I(q, [0, .12, .6, .82, .96, 1], [.32, .38, .66, .70, .26, .02]), lambda q: I(q, [0, .7, .86, 1], [.28, .30, .30, .03]), .20, H('c97f3c'), H('7a4118'), H('ffdca0'), 24, fw=.12, fl=(.06, .74), single=True)
        cord(K, -.66, .62, .20, H('4a2416'), H('a05a34')); [bar(M, [(0, .70, -.30), (x, .50, -.78), (x * 1.5, .02, -.88), (x, -.44, -.58), (0, -.74, -.06)], [.08, .10, .11, .10, .07], BRZ[0], BRZ[2]) for x in (.34, -.34)]; turned(M, [(.02, .70), (.52, .72), (.56, .78), (.48, .84), (.02, .84)], 24, BRZ[0], BRZ[2], (0, 0, -.12)); bar(M, [(0, .62, -.84), (0, .1, -.92), (0, -.45, -.62), (0, -.72, -.04)], [.09, .12, .11, .08], BRZ[0], BRZ[2]); bar(M, [(0, .72, .1), (0, .74, .5), (0, .60, .76)], [.10, .11, .05], BRZ[0], BRZ[2]); ball(M, (0, .56, .80), .12, BRZ[0], BRZ[2], 2); ringy(M, .74, .28, .10, BRZ); ball(M, (0, -.84, 0), .24, BRZ[0], BRZ[2], 2); ringy(M, -.64, .20, .06, BRZ); gem(G, None, V(.17, .92, .02), (.05, .13, .13), (H('e0361c'), H('ffb08a')), None); gem(G, None, V(-.17, .92, .02), (.05, .13, .13), (H('e0361c'), H('ffb08a')), None)
    elif t == 2:
        P, S = blade(M, G, 1.0, 4.5, lambda q: I(q, [0, .1, .7, .92, 1], [.30, .34, .34, .24, .02]), lambda q: I(q, [0, .72, .9, 1], [.26, .24, .20, .02]), .20, H('b4c2d0'), H('66758a'), H('ffffff'), 18, fw=.095, fl=(.05, .70), single=True, core=(H('1f6fff'), H('8fd0ff')))
        cord(K, -.72, .66, .19, H('16264a'), H('4c74c0'), 7); both(lambda s: bar(M, [(0, .86, .10 * s), (0, .80, .55 * s), (0, 1.02, .95 * s), (0, 1.42, 1.02 * s)], [.15, .13, .10, .03], STL[0], STL[2])); both(lambda s: bar(M, [(0, .82, .2 * s), (0, .62, .56 * s), (0, .60, .80 * s)], [.10, .07, .03], STL[0], STL[2])); both(lambda s: outline(M, [(0, .70), (.18, .92), (.12, 1.26), (0, 1.52), (-.12, 1.26), (-.18, .92)], .34, H('d6e2ee'), STL[0]) if s > 0 else None); gem(G, M, V(0, .92, 0), (.24, .19, .19), (H('1f6fff'), H('c8ecff')), STL); ringy(M, -.72, .20, .07, STL); gem(G, None, V(0, -1.0, 0), (.17, .24, .17), (H('1f6fff'), H('c8ecff')), None); bar(K, [(0, -.80, .12), (.05, -1.15, .30), (0, -1.5, .22)], [.05, .06, .10], H('16264a'), H('5c8ae0'))
    elif t == 3:
        P, S = blade(M, G, 1.15, 5.0, lambda q: I(q, [0, .08, .30, .60, .86, 1], [.46, .62, .86, .72, .40, .02]), lambda q: I(q, [0, .08, .30, .60, .86, 1], [.46, .62, .86, .72, .40, .02]), .32, H('2fbf82'), H('0c6a46'), H('ccffe6'), 0, fw=.20, fl=(.08, .84), core=(H('18c878'), H('b8ffd8')))
        [rune(K, P, S, .125 - .03 * i / 44, i, k, .10, (GLD[1], GLD[2])) for k, i in enumerate(range(7, 34, 5))]
        for s in (1, -1):
            for q in (1, -1): u = np.linspace(.04, .72, 26); i = (u * 44).astype(int); p = P[i] + S[i] * (s * np.interp(u, [0, .08, .30, .60, .86], [.46, .62, .86, .72, .40]) * .60)[:, None] + V(q * .145, 0, 0); tb(K, p, .035, 5, GLD[0], GLD[2])
        cord(K, -.86, .70, .22, H('2b1a10'), H('8a5a36'), 7); [ringy(K, y, .26, .08, GLD) for y in (-.86, .74)]
        for s in (1, -1): bar(K, [(0, .92, .05 * s), (0, .84, .62 * s), (0, 1.12, 1.10 * s), (0, 1.62, 1.16 * s), (0, 1.78, .88 * s)], [.20, .17, .13, .09, .03], GLD[0], GLD[2]); [leafy(M, (0, y, z * s), (x, 1.1, .75 * s), .85, .30, (H('0f7a48'), H('34c47c'), H('a8ffd0')), 30) for y, z, x in ((.98, .70, .25), (.98, .70, -.25), (1.25, 1.12, 0))]
        gem(G, K, V(0, 1.02, 0), (.32, .36, .36), (H('12d880'), H('dcffec')), GLD); gem(G, K, V(0, -1.12, 0), (.24, .28, .24), (H('12d880'), H('dcffec')), GLD); u = np.linspace(0, 1, 30); a = u * 7; tb(M, np.stack([np.cos(a) * .30, -.75 + u * 1.4, np.sin(a) * .30], 1), .04, 5, H('0f7a48'), H('6ae0a0'))
    elif t == 4:
        jag = lambda q: .16 * ((q * 9) % 1) * (q > .08) * (q < .90)
        P, S = blade(M, G, 1.15, 5.3, lambda q: I(q, [0, .1, .45, .78, 1], [.46, .56, .74, .52, .02]), lambda q: I(q, [0, .3, .75, 1], [.42, .60, .50, .02]) + jag(q), .34, H('362a50'), H('140d20'), H('9a86c8'), 26, fw=.13, fl=(.05, .88), n=72, core=(H('7a22ff'), H('f0c8ff')), gedge=(H('8a30ff'), H('f4dcff')))
        rng = np.random.RandomState(5)
        for q in (1, -1):
            for k in range(9): i = 8 + k * 6; s = 1 if k % 2 else -1; p0 = P[i] + S[i] * s * .10; p = [p0 + V(q * .175 * (1 - .35 * i / 72), 0, 0)]; [p.append(p[-1] + S[i] * s * .13 + UP * rng.uniform(-.02, .16)) for _ in range(3)]; tb(G, np.array(p), np.array([.035, .03, .022, .008]), 4, H('a040ff'), H('f4d8ff'))
        cord(K, -.88, .72, .22, H('1a0e28'), H('7a48b8'), 7); ringy(M, .78, .29, .10, OBS)
        for s in (1, -1):
            for x in (.20, -.20): bar(M, [(x * .6, .92, .12 * s), (x, .84, .70 * s), (x * 1.1, 1.18, 1.22 * s), (x * .5, 1.86, 1.30 * s)], [.20, .18, .12, .015], OBS[0], H('6a54a0'))
            bar(G, [(0, .96, .2 * s), (0, .98, .70 * s), (0, 1.34, 1.06 * s)], [.07, .06, .02], H('8a30ff'), H('f4dcff'))
        gem(G, M, V(0, 1.02, 0), (.34, .38, .38), (H('7a22ff'), H('f4dcff')), OBS); [cone(M, V(0, -1.02, 0), unit(V(np.cos(a), -.9, np.sin(a))), .12, .52, 5, OBS[0], H('6a54a0')) for a in np.arange(5) * 1.2566]; gem(G, None, V(0, -1.08, 0), (.17, .20, .17), (H('7a22ff'), H('f4dcff')), None)
        [gem(M if k % 2 else G, None, P[i] - S[i] * d, (.07, .15, .10), ((H('2a2040'), H('7a62b0')) if k % 2 else (H('8a30ff'), H('f4dcff'))), None) for k, (i, d) in enumerate(((22, .98), (34, 1.08), (46, 1.0), (56, .86)))]
    else:
        W = lambda q: I(q, [0, .06, .22, .55, .82, 1], [.52, .74, .92, .80, .50, .02])
        P, S = blade(M, G, 2.05, 5.9, W, W, .38, H('f2b032'), H('9a5410'), H('fff0b0'), 0, fw=.26, fl=(.03, .86), n=56, core=(H('ff6a10'), H('fff0a0')), gedge=(H('ff7a14'), H('fff4c0')))
        [rune(M, P, S, .13 - .04 * i / 56, i, k + 1, .12, (GLD[1], H('fffbe0'))) for k, i in enumerate(range(7, 46, 6))]
        for s in (1, -1):
            for i, L_, d in ((3, .95, .9), (9, .80, .7), (16, .62, .55)): b0 = P[i] + S[i] * W(np.array([i / 56]))[0] * .84 * s; bar(G, [b0, b0 + S[i] * s * L_ * .42 + UP * L_ * .35, b0 + S[i] * s * L_ * .40 + UP * L_ * 1.15], [.15, .11, .01], H('ff5a10'), H('ffe48a'), 6, 9)
        v, f, n, tt, a = lathe([(.58, .20), (.80, .22), (.98, .12), (1.02, 0), (.98, -.12), (.80, -.22), (.58, -.20), (.54, 0), (.58, .20)][::-1], 40, R=euler(0, 0, 90)); M.add(v + V(0, 1.35, 0), f, mix(GLD[0], GLD[2], np.clip(n @ unit(V(.6, .5, -.4)) * .5 + .5, 0, 1)), n)
        for i in range(16): a = i * np.pi / 8; d = V(0, np.cos(a), np.sin(a)); big = i % 2 == 0; i != 0 and cone(M if big else G, V(0, 1.35, 0) + d * .94, d, .20 if big else .13, (.78 if i % 4 == 0 else .58) if big else .42, 5, *((GLD[1], H('fff8d0')) if big else (H('ff6a14'), H('ffe08a'))))
        [ball(M, V(s * .20, 1.35 + np.cos(a) * .82, np.sin(a) * .82), .055, GLD[1], H('fffbe0')) for s in (1, -1) for a in np.arange(12) * np.pi / 6]; ball(G, (0, 1.35, 0), (.40, .50, .50), H('ff8a1e'), H('fffbe0'), 3); [bar(M, [(s * .02, 1.35 + np.cos(a) * .48, np.sin(a) * .48), (s * .05, 1.35 + np.cos(a + .3) * .60, np.sin(a + .3) * .60)], [.07, .05], GLD[1], GLD[2], 5, 4) for s in (1, -1) for a in np.arange(8) * np.pi / 4]
        cord(K, -.96, .34, .23, H('6a160c'), H('e0542e'), 7); [ringy(M, y, .29, .10, GLD) for y in (-.94, .36)]; gem(G, M, V(0, -1.26, 0), (.26, .32, .26), (H('ff6a14'), H('fff4c0')), GLD)
    return M, K, G

def head(M, G, y, reach, h, thick, body, dark, edge, side=1, lean=0., horn=.35, belly=1., n=34, inlay=None, gedge=None, bite=0., neck=.30):
    """an axe blade: bands from the shaft out to a sharp curved edge, the upper horn longer than the beard by `lean`"""
    u = np.linspace(-1, 1, n + 1); au = np.abs(u); ey = y + h * (u + lean * np.maximum(u, 0) ** 2 - .10 * u ** 3); ez = reach * (1 - horn * au ** 2.4 * belly) - bite * np.exp(-(u / .16) ** 2); E = np.stack([0 * u, ey, -side * ez], 1); B = np.stack([0 * u, y + u * h * neck, -side * (.10 + 0 * u)], 1)
    at = lambda k, x: B + (E - B) * (k ** (1 + .0 * u))[:, None] * np.stack([1 + 0 * u, np.where(True, k ** (.55 * au), 1), 1 + 0 * u], 1) + np.stack([x * (1 - .55 * au ** 3), 0 * u, 0 * u], 1)
    one = 1 + 0 * u; gr = (1 - au ** 6)
    for q in (1, -1):
        rows = [(0 * one, q * thick * .5 * one), (.34 * one, q * thick * .46 * one), (.40 * one, q * thick * .52 * one), (.44 * one, q * thick * (.52 - .16 * gr)), (.53 * one, q * thick * (.50 - .16 * gr)), (.57 * one, q * thick * .46 * one), (.82 * one, q * thick * .30 * one), (one, 0 * one)]
        L = [at(k * one, x) for k, x in rows]; sh = (.86 + .16 * fbm(np.stack([u * 5, u * 0, u * 0], 1), 2, 3))[:, None]
        cols = [(dark, mix(dark, body, .5)), (body, edge * .95), (edge * .9, dark), (dark * .7, dark * .7), (dark, edge * .95), (body * sh, mix(body, edge, .25) * sh), (mix(edge, body, .35), edge)]
        for j in range(7):
            v, f, c = strip(None, L[j], L[j + 1], *cols[j]); nn = normals(v, f)
            if (nn[:, 0] * q).mean() < 0: f = f[:, ::-1]; nn = -nn
            if j == 3 and inlay is not None: G.add(v, f, mix(inlay[0], inlay[1], np.clip(.5 + .5 * np.sin(np.repeat(u, 2) * 12), 0, 1)), nn)
            elif j == 6 and gedge is not None: G.add(v, f, np.where(np.arange(len(v))[:, None] % 2 == 1, gedge[1], gedge[0]), nn)
            else: M.add(v, f, np.clip(c, 0, 1), nn)
    for e in (0, -1): # close the two narrow sides
        pts = [at(k * one, q * x)[e] for q in (1, -1) for k, x in ((0., thick * .5), (.5, thick * .42), (.82, thick * .3))]; pts.append(E[e]); p = np.array(pts); f = np.array([[0, 1, 4], [0, 4, 3], [1, 2, 5], [1, 5, 4], [2, 6, 5]]); fn = np.cross(p[f[:, 1]] - p[f[:, 0]], p[f[:, 2]] - p[f[:, 0]]); bad = fn[:, 1] * (1 if e else -1) < 0; f[bad] = f[bad][:, ::-1]; flat(M, p, f, body * .8)
def axe(t):
    M, K, G = Mesh(), Mesh(), Mesh(); top = (2.7, 3.0, 3.3, 3.9, 4.3, 4.8)[t]; y = (2.25, 2.5, 2.75, 3.1, 3.4, 3.8)[t]
    wd = ((H('5a3a22'), H('a8744a')), (H('4a2c1a'), H('a56a3c')), (H('232a38'), H('66748c')), (H('2f1f16'), H('7a5236')), (H('170f22'), H('57407a')), (H('54170c'), H('c0502c')))[t]
    k = 26; q = np.linspace(0, 1, k); shaft = np.stack([0 * q, -1.05 + (top + 1.05) * q, .10 * np.sin(q * 5.2 + .6)], 1); r = np.interp(q, [0, .05, .16, .5, .85, 1], [.23, .21, .15, .145, .17, .15]) * (1 + .05 * t); v, f, n, tt, a = tube(shaft, r, 10, cap=True, cap0=True); K.add(v, f, mix(wd[0], wd[1], np.clip(.45 + .35 * (n @ unit(V(.6, .3, -.6))) + .18 * np.sin(a * 3 + v[:, 1] * 2.2) + .12 * noise(v * V(3, .8, 3), 2), 0, 1)), n)
    sock = lambda c, r_=.27, h_=.42: turned(M, [(r_ * .72, y - h_), (r_, y - h_ * .86), (r_ * 1.02, y - h_ * .6), (r_ * .9, y - h_ * .5), (r_ * .9, y + h_ * .5), (r_ * 1.02, y + h_ * .6), (r_, y + h_ * .86), (r_ * .72, y + h_)], 14, c[0], c[2])
    if t == 0:
        head(M, None, y, 1.15, .62, .34, H('8f99a3'), H('505a64'), H('f0f5f9'), lean=.15, horn=.16, neck=.55); sock(IRN); outline(M, [(.05, y - .26), (.46, y - .22), (.52, y), (.46, y + .22), (.05, y + .26)], .38, IRN[1], IRN[0]); cord(K, -.85, -.15, .20, H('4a2f1c'), H('9a6a3c'), 5); bar(K, [(0, -1.0, .1), (.06, -1.3, .2), (0, -1.55, .1)], [.04, .045, .06], H('7a2f22'), H('c4553a'))
    elif t == 1:
        head(M, None, y, 1.55, .98, .36, BRZ[1], BRZ[0], H('ffdca0'), lean=.22, horn=.30, neck=.36); sock(BRZ); cone(M, V(0, y, .2), V(0, -.10, 1), .24, .95, 8, BRZ[0], BRZ[2]); ringy(M, y + .52, .22, .08, BRZ); ringy(M, y - .52, .22, .08, BRZ); ball(M, (0, top + .05, shaft[-1][2]), .20, BRZ[0], BRZ[2], 2); cord(K, -.85, .0, .21, H('3a2014'), H('8a5230'), 6); ringy(M, -.95, .25, .10, BRZ); [ball(M, (.19 * s, y, -.42), .07, BRZ[1], H('ffe6b8')) for s in (1, -1)]
    elif t == 2:
        head(M, G, y, 1.85, 1.38, .36, STL[1], STL[0], H('ffffff'), lean=.25, horn=.36, neck=.30, inlay=(H('1f6fff'), H('9ad6ff'))); sock(STL, .28, .5); [bar(M, [(0, y + .1 * s, .2), (0, y + .30 * s, .62), (0, y + .18 * s, 1.18)], [.17, .13, .02], STL[0], STL[2]) for s in (1, -1)]; cone(M, V(0, top - .05, shaft[-1][2]), UP, .18, .72, 8, STL[0], STL[2]); cord(K, -.9, .2, .21, H('16264a'), H('4c74c0'), 8); ringy(M, -.98, .25, .10, STL); [ringy(M, q_, .21, .06, STL) for q_ in (.35, 1.45)]; gem(G, M, V(0, y, 0), (.34, .20, .20), (H('1f6fff'), H('c8ecff')), STL)
    elif t == 3:
        [head(M, G, y, 1.90, 1.48, .36, H('2fbf82'), H('0c6a46'), H('ccffe6'), side=s, lean=.12, horn=.46, neck=.28, inlay=(H('18c878'), H('b8ffd8'))) for s in (1, -1)]; sock(GLD, .30, .52); [ringy(K, q_, .24, .08, GLD) for q_ in (-.98, .40, 1.75)]; cord(K, -.9, .30, .22, H('2b1a10'), H('8a5a36'), 7); gem(G, K, V(0, y, 0), (.38, .30, .30), (H('12d880'), H('dcffec')), GLD); cone(K, V(0, top - .1, shaft[-1][2]), UP, .20, .85, 8, GLD[0], GLD[2]); u = np.linspace(0, 1, 34); a = u * 9; tb(M, np.stack([np.cos(a) * .21, .5 + u * 1.9, np.sin(a) * .21 + .06], 1), .045, 5, H('0f7a48'), H('6ae0a0')); [leafy(M, (0, 1.0 + i * .42, 0), (np.cos(i * 2.4), .7, np.sin(i * 2.4)), .55, .24, (H('0f7a48'), H('34c47c'), H('a8ffd0')), 10) for i in range(4)]
    elif t == 4:
        [head(M, G, y, 2.15, 1.70, .40, H('362a50'), H('140d20'), H('9a86c8'), side=s, lean=.30, horn=.42, neck=.26, bite=.34, inlay=(H('7a22ff'), H('f0c8ff')), gedge=(H('8a30ff'), H('f4dcff'))) for s in (1, -1)]; sock(OBS, .32, .55); gem(G, M, V(0, y, 0), (.42, .36, .36), (H('7a22ff'), H('f4dcff')), OBS); both(lambda s: bar(M, [(0, y + .4, .1 * s), (0, y + .85, .42 * s), (0, y + 1.45, .30 * s), (0, y + 1.8, .02 * s)], [.20, .17, .11, .015], OBS[0], H('6a54a0'))); gem(G, None, V(0, y + 1.12, 0), (.12, .24, .12), (H('8a30ff'), H('f4dcff')), None); cord(K, -.95, .4, .23, H('1a0e28'), H('7a48b8'), 8); [ringy(M, q_, .26, .09, OBS) for q_ in (-1.0, .5, 1.7)]; u = np.linspace(0, 1, 30); a = u * 8; tb(G, np.stack([np.cos(a) * .20, .7 + u * 1.9, np.sin(a) * .20 + .05], 1), .035, 4, H('8a30ff'), H('f4dcff')); [cone(M, V(0, -1.08, .06), unit(V(np.cos(a), -.9, np.sin(a))), .12, .46, 5, OBS[0], H('6a54a0')) for a in np.arange(5) * 1.2566]
    else:
        [head(M, G, y, 2.50, 2.05, .46, H('f2b032'), H('9a5410'), H('fff0b0'), side=s, lean=.16, horn=.44, neck=.26, inlay=(H('ff6a10'), H('fff0a0')), gedge=(H('ff7a14'), H('fff4c0'))) for s in (1, -1)]; sock(GLD, .36, .62); ball(G, (0, y, 0), (.56, .48, .48), H('ff8a1e'), H('fffbe0'), 3); [ball(M, V(s * .46, y + np.cos(a) * .46, np.sin(a) * .46), .07, GLD[1], H('fffbe0')) for s in (1, -1) for a in np.arange(8) * np.pi / 4]
        [bar(G if i % 2 else M, [(0, top - .2, .06), (0, top + .35, .30 * d + .06), (0, top + h_, .12 * d + .06)], [.20, .15, .01], *((H('ff5a10'), H('ffe48a')) if i % 2 else (GLD[0], GLD[2]))) for i, (d, h_) in enumerate(((0, 1.35), (1.3, .95), (-1.3, .95)))]
        cord(K, -.98, .5, .24, H('6a160c'), H('e0542e'), 8); [ringy(M, q_, .28, .10, GLD) for q_ in (-1.05, .6, 1.5, 2.35)]; gem(G, M, V(0, -1.36, shaft[0][2]), (.24, .30, .24), (H('ff6a14'), H('fff4c0')), GLD); [rune(G, np.array([[0, q_, .02]]), np.array([V(0, 0, -1)]), .19, 0, i, .10, (H('ff8a1e'), H('fff0a0'))) for i, q_ in enumerate((.95, 1.2, 1.8, 2.05))]
    return M, K, G
