# Swords, axes and rods in six tiers. The grip is at the origin, +Y runs up the weapon, -Z is the cutting edge.
# Groups: M metal or stone, K grip and wood, G what glows. And the aquarium frame.
from sculpt import *

def flat(m, v, f, c):
    v, f = np.asarray(v, float), np.asarray(f, int); q = v[f].reshape(-1, 3); n = np.repeat(unit(np.cross(q[1::3] - q[0::3], q[2::3] - q[0::3])), 3, 0); c = np.asarray(c, float); m.add(q, np.arange(len(q)).reshape(-1, 3), c[f].reshape(-1, 3) if c.ndim == 2 else c, n)
def tb(m, pts, r, sides, c0, c1=None, cap=True, n=None): p = np.asarray(pts, float) if n is None else curve(pts, n); v, f, nn, t, a = tube(p, r, sides, cap=cap, cap0=cap); m.add(v, f, mix(c0, c1 if c1 is not None else c0, np.clip(nn @ unit(V(.6, .3, -.6)) * .5 + .5, 0, 1)), nn)
def ball(m, c, r, c0, c1, sub=1): v, f, n = ellipsoid(np.asarray(c, float), r, sub); m.add(v, f, mix(c0, c1, np.clip(n[:, 1] * .5 + .5, 0, 1)), n)
def turned(m, prof, sides, c0, c1, at=(0, 0, 0)): v, f, n, t, a = lathe(prof, sides, at); m.add(v, f, mix(c0, c1, np.clip(n @ unit(V(.5, .5, -.7)) * .5 + .5, 0, 1)), n)
def edge_blade(m, g, y0, L, width, curve_, thick, body, ridge, edge, n=12, wave=0., teeth=0, back=.42, tipk=1.):
    """diamond section swept along a curve; the front edge (-Z) can glow"""
    st = []; a = 0.; p = V(0, y0, 0)
    for i in range(n + 1):
        t = i / n; w = width(t) * (1 + wave * np.sin(t * 21)); st.append((p.copy(), a, w)); a += np.radians(curve_) / n; p = p + V(0, np.cos(a), np.sin(a)) * L / n
    pts, col = [], []
    for i, (p, a, w) in enumerate(st):
        d = V(0, np.cos(a), np.sin(a)); s = V(0, np.sin(a), -np.cos(a)); t = i / n; th = thick * (1 - .55 * t); b = w * back; e = w * (1 - back); saw = teeth * (i % 2) * (t > .12) * (t < .93)
        pts += [p + s * e, p + s * e * .62 + V(th * .32, 0, 0), p + V(th * .5, 0, 0) - s * b * .1, p - s * (b + saw), p - V(th * .5, 0, 0) - s * b * .1, p + s * e * .62 - V(th * .32, 0, 0)]; col += [edge, body, ridge, body * .8, ridge, body]
    pts, col = np.array(pts), np.array(col); f, fe = [], []
    for i in range(n):
        for j in range(6): q = [i * 6 + j, i * 6 + (j + 1) % 6, (i + 1) * 6 + j, (i + 1) * 6 + (j + 1) % 6]; (fe if j in (0, 5) and g is not None else f).extend([[q[0], q[2], q[1]], [q[1], q[2], q[3]]])
    def turn(fl): fl = np.array(fl); c = pts[fl].mean(1); i = np.clip(((c[:, 1] - y0) / L * n).astype(int), 0, n); ax = np.array([st[k][0] for k in i]); fn = np.cross(pts[fl[:, 1]] - pts[fl[:, 0]], pts[fl[:, 2]] - pts[fl[:, 0]]); bad = (fn * (c - ax) * V(1, 0, 1)).sum(1) < 0; fl[bad] = fl[bad][:, ::-1]; return fl
    flat(m, pts, turn(f), col); g is not None and flat(g, pts, turn(fe), np.where(np.arange(len(pts))[:, None] % 6 == 0, mix(edge, V(1, 1, 1), .35), edge)); return st[-1]
def wrap(m, y0, y1, r, c0, c1, k=7):
    prof = []; 
    for i in range(k): a, b = y0 + (y1 - y0) * i / k, y0 + (y1 - y0) * (i + 1) / k; prof += [(r * .86, a), (r, (a + b) / 2)]
    prof += [(r * .86, y1)]; v, f, n, t, a = lathe(prof, 8); c = np.where((np.repeat(np.arange(len(prof)), 8) % 2 == 0)[:, None], c0, c1); m.add(v * V(1, 1, 1.18), f, c, n)
def outline(m, pts, thick, c0, c1, bevel=.8):
    """a flat plate cut from an outline in (z, y), bevelled"""
    P = np.array(pts, float); c = P.mean(0); Q = c + (P - c) * bevel; k = len(P); v = np.vstack([np.stack([np.full(k, s * thick / 2), Q[:, 1], Q[:, 0]], 1) for s in (1, -1)] + [np.stack([np.zeros(k), P[:, 1], P[:, 0]], 1), [[thick / 2, c[1], c[0]], [-thick / 2, c[1], c[0]]]]); f = []
    for j in range(k): i = (j + 1) % k; f += [[j, i, 3 * k], [k + i, k + j, 3 * k + 1], [j, 2 * k + j, i], [i, 2 * k + j, 2 * k + i], [k + j, k + i, 2 * k + j], [k + i, 2 * k + i, 2 * k + j]]
    f = np.array(f); fc = v[f].mean(1); fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); bad = fn[:, 0] * fc[:, 0] < 0; f[bad] = f[bad][:, ::-1]; flat(m, v, f, np.vstack([np.tile(c0, (2 * k, 1)), np.tile(c1, (k, 1)), [c0, c0]]))
def axehead(m, g, y, reach, h, thick, body, ridge, edge, side=1, hook=.25, n=10, bite=0.):
    """a crescent: thick at the shaft, sharp on the outer arc"""
    pts, col = [], []
    for i in range(n + 1):
        t = i / n * 2 - 1; zi = .16; yi = y + t * h * .26; zm = reach * .66 - abs(t) ** 2 * reach * .16; ym = y + t * h * .60; zo = reach * (1 - hook * abs(t) ** 2.2) - bite * (abs(t) < .15); yo = y + t * h * (1 + .10 * abs(t))
        for x in (1, -1): pts += [V(x * thick / 2, yi, -zi * side), V(x * thick * .30, ym, -zm * side)]; col += [ridge * .82, body]
        pts.append(V(0, yo, -zo * side)); col.append(edge)
    pts, col = np.array(pts), np.array(col); f, fe = [], []
    for i in range(n):
        a, b = i * 5, (i + 1) * 5; f += [[a, a+1, b], [a+1, b+1, b], [a+2, b+2, a+3], [a+3, b+2, b+3]]; (fe if g is not None else f).extend([[a+1, a+4, b+1], [a+4, b+4, b+1], [a+3, b+3, a+4], [a+4, b+3, b+4]])
    for e in (0, n * 5): f += [[e, e+2, e+1], [e+1, e+2, e+3], [e+1, e+3, e+4]]
    def turn(fl): fl = np.array(fl); c = pts[fl].mean(1); fn = np.cross(pts[fl[:, 1]] - pts[fl[:, 0]], pts[fl[:, 2]] - pts[fl[:, 0]]); o = np.stack([c[:, 0] * 6, (c[:, 1] - y) * .35, (c[:, 2] + side * reach * .5) * .2], 1); bad = (fn * o).sum(1) < 0; fl[bad] = fl[bad][:, ::-1]; return fl
    flat(m, pts, turn(f), col); g is not None and flat(g, pts, turn(fe), np.where((np.arange(len(pts)) % 5 == 4)[:, None], mix(edge, V(1, 1, 1), .4), edge))
H = hexc; BRZ = (H('8a4f22'), H('d18a45'), H('ffc98a')); STL = (H('5f6d7c'), H('a9b8c6'), H('f2f8ff')); JAD = (H('0f7a52'), H('28b67c'), H('b6ffdc')); OBS = (H('15101f'), H('3a2c55'), H('b26bff')); GLD = (H('a86d10'), H('f5bd3a'), H('fff0ae')); FIRE = (H('ff5a10'), H('ff9a2a'), H('ffe27a')); WOODC = (H('5a3a22'), H('94643a')); IRN = (H('3e434c'), H('7d8692'))

def sword(t):
    M, K, G = Mesh(), Mesh(), Mesh()
    if t == 0:
        wrap(K, -.62, .55, .20, H('4a2f1c'), H('8a5a34')); outline(M, [(-.42, .55), (.36, .55), (.36, .72), (-.42, .72)], .30, IRN[1], IRN[0]); edge_blade(M, None, .72, 2.9, lambda q: np.interp(q, [0, .6, .85, 1], [.46, .66, .58, .05]), -6, .13, H('9aa4ad'), H('6f7a84'), H('eef4f8'), 9); ball(K, (0, -.68, 0), .19, WOODC[0], WOODC[1])
    elif t == 1:
        wrap(K, -.6, .55, .20, H('4a2a1a'), H('8f5a34')); edge_blade(M, None, .72, 3.2, lambda q: np.interp(q, [0, .55, .85, 1], [.50, .74, .60, .05]), 26, .16, BRZ[1], BRZ[0], BRZ[2], 12); outline(M, [(-.62, .52), (.44, .56), (.44, .74), (-.62, .72)], .34, BRZ[1], BRZ[0]); tb(M, [(0, .60, -.60), (0, .05, -.74), (0, -.52, -.42), (0, -.66, 0)], [.10, .11, .10, .08], 6, BRZ[0], BRZ[2], n=8) if False else tb(M, curve([(0, .60, -.60), (0, .05, -.74), (0, -.52, -.42), (0, -.66, 0)], 8), .10, 6, BRZ[0], BRZ[2]); ball(M, (0, -.72, 0), .24, BRZ[0], BRZ[2], 2)
    elif t == 2:
        wrap(K, -.68, .6, .19, H('1f2c48'), H('4a6494')); edge_blade(M, None, .82, 4.1, lambda q: np.interp(q, [0, .7, .92, 1], [.46, .40, .26, .03]), 17, .15, STL[1], STL[0], STL[2], 14); tb(M, curve([(0, .92, -.86), (0, .68, -.55), (0, .70, .55), (0, .46, .86)], 9), np.interp(np.linspace(0, 1, 9), [0, .5, 1], [.07, .15, .07]), 6, STL[0], STL[2]); ball(M, (0, .94, -.88), .15, STL[0], STL[2]); ball(M, (0, .44, .88), .15, STL[0], STL[2]); ball(G, (0, -.80, 0), .21, H('2a7dff'), H('b8dcff'), 2); turned(M, [(.13, -.72), (.25, -.68), (.25, -.60), (.13, -.56)], 8, STL[0], STL[2])
    elif t == 3:
        wrap(K, -.78, .66, .21, H('2b1c14'), H('6a4630')); edge_blade(M, None, 1.0, 4.4, lambda q: np.interp(q, [0, .12, .45, .75, 1], [.55, .95, 1.22, .86, .03]), 0, .26, JAD[1], JAD[0], JAD[2], 13); 
        both(lambda s: tb(K, curve([(0, .82, .05 * s), (0, .86, .55 * s), (0, 1.25, .98 * s), (0, 1.62, .92 * s)], 8), np.interp(np.linspace(0, 1, 8), [0, .6, 1], [.18, .14, .03]), 6, GLD[0], GLD[2])); ball(K, (0, -.92, 0), .27, GLD[0], GLD[2], 2); ball(G, (0, .92, 0), (.26, .32, .32), H('2fe090'), H('d8ffe8'), 2); both(lambda x: outline(K, [(0, 1.25), (-.10, 1.9), (0, 3.6), (.10, 1.9)], .30, GLD[1], GLD[2]) if x > 0 else None)
    elif t == 4:
        wrap(K, -.8, .7, .21, H('2a1838'), H('6a3f94')); edge_blade(M, G, 1.05, 4.8, lambda q: np.interp(q, [0, .3, .7, 1], [.72, .98, .72, .03]), 20, .24, OBS[1], OBS[0], OBS[2], 14, teeth=.20)
        both(lambda s: outline(M, [(.02 * s, .78), (.62 * s, .92), (1.12 * s, 1.55), (.72 * s, 1.18), (.05 * s, 1.18)], .34, OBS[1], OBS[0])); both(lambda s: cone(G, V(0, 1.22, .86 * s), unit(V(0, 1, .55 * s)), .10, .62, 5, H('8a3dff'), H('f0dcff'))); ball(G, (0, .98, 0), .30, H('9a4dff'), H('f0dcff'), 2); spiky(M, V(0, -.95, 0), .20, .16, OBS[0], OBS[1], 0)
    else:
        wrap(K, -.9, .8, .22, H('5a1a10'), H('b8432a')); edge_blade(M, G, 1.95, 5.1, lambda q: np.interp(q, [0, .1, .5, .8, 1], [.62, .92, 1.16, .84, .03]), 0, .28, GLD[1], GLD[0], H('ff8a1e'), 14); outline(G, [(0, 2.2), (-.12, 2.8), (0, 5.6), (.12, 2.8)], .33, H('ffd24a'), H('fff6c8'))
        v, f, n, tt, a = lathe([(.02, .28), (.62, .24), (.78, .10), (.78, -.10), (.62, -.24), (.02, -.28)], 18, R=euler(0, 0, 90)); M.add(v + V(0, 1.32, 0), f, mix(GLD[0], GLD[2], np.clip(n @ unit(V(.6, .5, -.4)) * .5 + .5, 0, 1)), n)
        for i in range(12): a = i * np.pi / 6; d = V(0, np.cos(a), np.sin(a)); cone(G if i % 2 else M, V(0, 1.32, 0) + d * .72, d, .17, .62 if i % 3 == 0 else .40, 4, *( (H('ff6a14'), H('ffe08a')) if i % 2 else (GLD[1], GLD[2])))
        ball(G, (0, 1.32, 0), (.36, .46, .46), H('ff9a2a'), H('fff8d8'), 2); ball(G, (0, -1.02, 0), .27, H('ff7a1e'), H('fff0b8'), 2); [turned(M, [(.20, y - .06), (.29, y), (.20, y + .06)], 10, GLD[0], GLD[2]) for y in (-.82, -.05, .72)]
    return M, K, G
def axe(t):
    M, K, G = Mesh(), Mesh(), Mesh(); top = (2.5, 2.8, 3.1, 3.7, 4.1, 4.5)[t]; wd = (WOODC, (H('4a2c1a'), H('9a6238')), (H('2c313c'), H('6a7486')), (H('2f1f16'), H('6f4a32')), (H('1f1629'), H('4f3a6a')), (H('5a1c10'), H('b04a2a')))[t]
    tb(K, curve([(0, -.95, .06), (0, .2, -.04), (0, top * .6, .05), (0, top, 0)], 9), np.interp(np.linspace(0, 1, 9), [0, .15, .6, 1], [.20, .15, .14, .16]) * (1 + t * .05), 8, wd[0], wd[1]); y = (2.1, 2.4, 2.65, 3.0, 3.3, 3.7)[t]
    if t == 0: axehead(M, None, y, 1.0, .62, .34, H('8a949e'), H('5a646e'), H('eef4f8'), hook=.18); outline(M, [(.05, y - .28), (.42, y - .20), (.42, y + .20), (.05, y + .28)], .36, IRN[1], IRN[0]); wrap(K, -.8, -.1, .20, H('4a2f1c'), H('8a5a34'), 5)
    elif t == 1: axehead(M, None, y, 1.35, .95, .36, BRZ[1], BRZ[0], BRZ[2], hook=.30); outline(M, [(.05, y - .26), (.5, y - .34), (.72, y), (.5, y + .34), (.05, y + .26)], .34, BRZ[1], BRZ[0]); ball(M, (0, y + .55, 0), .22, BRZ[0], BRZ[2], 2); wrap(K, -.8, .0, .21, H('3a2014'), H('7a4a2c'), 6)
    elif t == 2: axehead(M, None, y, 1.60, 1.30, .36, STL[1], STL[0], STL[2], hook=.34, n=12); cone(M, V(0, y, .1), V(0, .05, 1), .22, .95, 6, IRN[0], STL[2]); turned(M, [(.17, y - .5), (.26, y - .42), (.26, y + .42), (.17, y + .5)], 8, IRN[0], IRN[1]); wrap(K, -.85, .1, .21, H('1f2c48'), H('4a6494'), 7); ball(M, (0, -1.02, .06), .20, STL[0], STL[2])
    elif t == 3: [axehead(M, None, y, 1.65, 1.40, .34, JAD[1], JAD[0], JAD[2], side=s, hook=.42, n=12) for s in (1, -1)]; [turned(K, [(.17, q - .09), (.27, q), (.17, q + .09)], 10, GLD[0], GLD[2]) for q in (-.75, .35, 1.6, y - .62, y + .62)]; ball(G, (0, y, 0), (.28, .34, .30), H('2fe090'), H('d8ffe8'), 2); cone(K, V(0, y + .7, 0), UP, .16, .55, 6, GLD[0], GLD[2])
    elif t == 4: [axehead(M, G, y, 1.90, 1.60, .38, OBS[1], OBS[0], OBS[2], side=s, hook=.48, n=12, bite=.18) for s in (1, -1)]; ball(G, (0, y, 0), .34, H('9a4dff'), H('f0dcff'), 2); cone(M, V(0, y + .55, 0), UP, .24, 1.15, 5, OBS[0], OBS[1]); both(lambda s: cone(G, V(0, y + .85, .16 * s), unit(V(0, 1, .5 * s)), .09, .55, 4, H('8a3dff'), H('f0dcff'))); spiky(M, V(0, -1.08, .06), .20, .15, OBS[0], OBS[1], 0); wrap(K, -.9, .2, .23, H('2a1838'), H('6a3f94'), 7)
    else:
        [axehead(M, G, y, 2.20, 1.90, .42, GLD[1], GLD[0], H('ff8a1e'), side=s, hook=.46, n=14) for s in (1, -1)]; ball(G, (0, y, 0), .46, H('ff9a2a'), H('fff8d8'), 2); [cone(G if i % 2 else M, V(0, y, 0) + V(0, np.cos(i * np.pi / 4), np.sin(i * np.pi / 4)) * .42, V(0, np.cos(i * np.pi / 4), np.sin(i * np.pi / 4)), .16, .62, 4, *((H('ff6a14'), H('ffe08a')) if i % 2 else (GLD[1], GLD[2]))) for i in range(8)]; [turned(M, [(.19, q - .09), (.30, q), (.19, q + .09)], 10, GLD[0], GLD[2]) for q in (-.85, .05, .95, 1.85)]; ball(G, (0, -1.12, .06), .24, H('ff7a1e'), H('fff0b8'), 2)
    return M, K, G
def rod(t):
    M, K, G = Mesh(), Mesh(), Mesh(); PIECES, STEP, BEND = 6, 1.15, 5; p = [V(0, .6, 0)]; a = 0.
    for i in range(PIECES): p.append(p[-1] + V(0, np.cos(a), np.sin(-a)) * STEP); a += np.radians(BEND)
    p = np.array(p); cv = curve(p, 13); c0, c1 = ((H('9a7a3f'), H('dcc07a')), (H('5a3018'), H('a8683a')), (H('4f6076'), H('b4c4d6')), (H('0f7a52'), H('5fe0a8')), (H('1a1326'), H('5a4486')), (H('b8780f'), H('ffd866')))[t]; tr = ((H('5a3f22'), H('9a7040')), BRZ[:2], (H('c4d2e0'), H('ffffff')), GLD[:2], (H('6a2fd0'), H('c79aff')), GLD[1:])[t]
    r = np.linspace(.15, .045, 13); v, f, n, tt, an = tube(cv, r, 7); band = np.concatenate([np.repeat(np.arange(13) % 2, 7), [0]]); (M if t >= 2 else K).add(v, f, mix(c0, c1, np.clip(.35 + .35 * band + .4 * (n @ unit(V(.6, .3, -.6))), 0, 1)), n)
    wrap(K, -.95, .55, .21, *((H('5a3a20'), H('9a6a3c')), (H('3a2014'), H('7a4a2c')), (H('1f2c48'), H('4a6494')), (H('2b1c14'), H('6a4630')), (H('2a1838'), H('6a3f94')), (H('5a1a10'), H('b8432a')))[t], 8); ball(M, (0, -1.02, 0), .21, *tr)
    for i in range(1, PIECES + 1):
        q = p[i]; d = unit(p[min(i + 1, PIECES)] - p[i - 1]); F = frame(d); th = np.linspace(0, 2 * np.pi, 9); R_ = .17 - i * .012; c = q - V(0, 0, 1) * (R_ + .03); tb(M, np.stack([c + F[:, 0] * np.cos(x) * R_ + unit(np.cross(d, F[:, 0])) * np.sin(x) * R_ for x in th]), .028, 4, *tr, cap=False)
    turned(M, [(.02, -.20), (.36, -.20), (.38, -.15), (.24, -.12), (.24, .12), (.38, .15), (.36, .20), (.02, .20)], 14, *tr) if False else None
    v, f, n, tt, an = lathe([(.02, -.21), (.37, -.21), (.40, -.15), (.25, -.11), (.25, .11), (.40, .15), (.37, .21), (.02, .21)], 14, R=euler(0, 0, 90)); c = np.where(((tt > .35) & (tt < .65))[:, None], mix(tr[0], tr[1], .6) if t < 3 else (H('9affd0'), H('d8b8ff'), H('fff2b8'))[t - 3], mix(tr[0], tr[1], np.clip(n @ unit(V(.5, .5, -.7)) * .5 + .5, 0, 1))); M.add(v + V(0, .32, -.46), f, c, n); tb(M, [(.21, .32, -.46), (.30, .32, -.46), (.30, .10, -.62)], .045, 5, *tr); ball(K, (.37, .10, -.62), .09, H('2a1c14'), H('7a5a3c'))
    if t >= 3: [ball(G, p[i] + V(0, 0, .13), .12 + .02 * (t == 5), *((H('2fe090'), H('d8ffe8')), (H('9a4dff'), H('f0dcff')), (H('ff8a1e'), H('fff2b8')))[t - 3]) for i in (1, 3, 5)]
    return M, K, G
def tank():
    m = Mesh(); w0, w1 = H('5a3a22'), H('9a6a40')
    def box(c, s, a, b_): v = np.array([[x, y, z] for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)], float) * np.array(s) / 2 + np.array(c); f = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]]); flat(m, v, f, mix(a, b_, (v[:, 1:2] - v[:, 1].min()) / max(np.ptp(v[:, 1]), 1e-6) if True else 0)) if False else flat(m, v, f, np.where((v[:, 1] > c[1])[:, None], b_, a))
    box((0, .25, 0), (5.8, .5, 3.6), w0, w1); box((0, .60, 0), (5.1, .22, 2.9), H('c8a868'), H('e8d29a')); [box((x, 1.95, z), (.24, 2.9, .24), w0, w1) for x in (-2.62, 2.62) for z in (-1.52, 1.52)]; [box((0, 3.32, z), (5.6, .22, .28), w0, w1) for z in (-1.52, 1.52)]; [box((x, 3.32, 0), (.28, .22, 3.3), w0, w1) for x in (-2.62, 2.62)]
    rng = np.random.RandomState(2)
    for i in range(6): x, z = rng.uniform(-2, 2), rng.uniform(-1, 1); v, f, n = ellipsoid(V(x, .76, z), (.26, .16, .22), 1, amp=.2, seed=i); m.add(v, f, mix(H('7a7468'), H('c4bca8'), n[:, 1] * .5 + .5), n)
    for i in range(5): x, z = rng.uniform(-2.2, 2.2), rng.uniform(-1.1, 1.1); lf(m, (x, .7, z), unit(V(rng.uniform(-.3, .3), 1, rng.uniform(-.2, .2))), rng.uniform(.9, 1.7), .28, (H('1f7a4a'), H('5fc46a'), H('b8ec8a')), bend=20, nu=3)
    return m
def shapes():
    M, X = {}, {}; metal = ('Metal', 'Metal', 'Metal', 'SmoothPlastic', 'SmoothPlastic', 'Metal')
    for kind, fn in (('sword', sword), ('axe', axe), ('rod', rod)):
        for t in range(6):
            gs = fn(t); full = Mesh(); sl = [full.merge(g) if g.tris else None for g in gs]; full.bake(.8, 32, .015, dark=(.62, .60, .68), power=.8)
            for g, s, k in zip(gs, sl, 'MKG'):
                if s is None: continue
                if k != 'G': g.c = np.clip(full.c[s], 0, 1)
                n = f'w_{kind}{t}{k}'; M[n] = g.clean(); X[n] = dict(m={'M': metal[t], 'K': 'SmoothPlastic', 'G': 'Neon'}[k])
    t = tank(); t.bake(1.2, 32, .02, ground=0, dark=(.6, .6, .66)); M['w_Tank'] = t.clean(); return M, X
