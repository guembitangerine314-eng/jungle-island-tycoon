# The Forgotten Temple, the shipwreck and the rowing boat. They are laid over the server's plain blocks, which stay inside as the
# thing you walk on and as the dark behind the gaps between the stones.
from props import *
from trees import vines
S0, S1, S2 = H('77735f'), H('b3ac90'), H('d2cba9'); MO0, MO1 = H('4f7a34'), H('9cc455'); GOLD_ = (H('8a5a10'), H('ffd54a'))

def blocks(m, o, ux, uy, W, Hh, rows, bw, rng, out=.24, gap=.07, bev=.20, moss=.0, skip=None, c0=S0, c1=S1):
    """a wall or floor of cut stones on the face through o, spanned by ux and uy, each with its own depth and shade"""
    o, ux, uy = np.asarray(o, float), np.asarray(ux, float), np.asarray(uy, float); n = np.cross(ux, uy); rh = Hh / rows; v, f, c, nn = [], [], [], []
    for r in range(rows):
        k = max(1, int(round(W / bw))); e = np.linspace(0, W, k + 1)
        if k > 1: e[1:-1] += rng.uniform(-.24, .24, k - 1) * W / k + (W / k * .34 if r % 2 else 0) * (np.arange(1, k) < k)
        for a, b in zip(e[:-1], e[1:]):
            cen = o + ux * (a + b) / 2 + uy * (r + .5) * rh
            if b - a < .5 or (skip and skip(cen)): continue
            d = out * rng.uniform(.45, 1.15); x0, x1, y0, y1 = a + gap, b - gap, r * rh + gap, (r + 1) * rh - gap; be = min(bev, (x1 - x0) * .3, (y1 - y0) * .3); P = [o + ux * x + uy * y - n * .05 for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))] + [o + ux * x + uy * y + n * (d + rng.uniform(-.03, .03)) for x, y in ((x0 + be, y0 + be), (x1 - be, y0 + be), (x1 - be, y1 - be), (x0 + be, y1 - be))]
            t = rng.uniform(0, 1); base = mix(c0, c1, t) if rng.uniform() < .8 else mix(c1, S2, rng.uniform(0, 1)); mo = np.clip(moss * 1.6 * (.5 + .5 * noise(cen[None] * .13, 4)[0]) + (rng.uniform() < moss * .4) * .6, 0, .9); base = mix(base, mix(MO0, MO1, rng.uniform(0, 1)), mo)
            q = len(v) and sum(len(x) for x in v); q = q or 0; tri = [[4, 5, 6], [4, 6, 7]]; vv = [P[4], P[5], P[6], P[7]]; cc = [base * k_ for k_ in rng.uniform(.94, 1.06, 4)]; no = [n] * 4; ff = [[0, 1, 2], [0, 2, 3]]
            for s in range(4): w = (s + 1) % 4; z = len(vv); quad = [P[s], P[w], P[4 + w], P[4 + s]]; sn = unit(np.cross(quad[1] - quad[0], quad[3] - quad[0])); vv += quad; cc += [base * .52, base * .52, base * .92, base * .92]; no += [unit(sn + n * .4)] * 4; ff += [[z, z + 1, z + 2], [z, z + 2, z + 3]]
            v.append(np.array(vv)); c.append(np.array(cc)); nn.append(np.array(no)); f.append(np.array(ff) + q)
    if v:
        v, f, c, nn = np.vstack(v), np.vstack(f), np.vstack(c), np.vstack(nn); fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); bad = (fn * nn[f[:, 0]]).sum(1) < 0; f[bad] = f[bad][:, ::-1]; m.add(v, f, c, nn)
def box4(m, cx, cz, sx, sz, y0, h, rows, bw, rng, **k):
    """the four sides of a box"""
    for o, u, w in (((cx - sx / 2, y0, cz + sz / 2), V(1, 0, 0), sx), ((cx + sx / 2, y0, cz - sz / 2), V(-1, 0, 0), sx), ((cx + sx / 2, y0, cz + sz / 2), V(0, 0, -1), sz), ((cx - sx / 2, y0, cz - sz / 2), V(0, 0, 1), sz)): blocks(m, o, u, UP, w, h, rows, bw, rng, **k)
def floor_(m, x0, x1, z0, z1, y, rows, bw, rng, **k): blocks(m, (x0, y, z1), V(1, 0, 0), V(0, 0, -1), x1 - x0, z1 - z0, rows, bw, rng, **k)
def drape(m, p, n, L, rng):
    """a leafy strand hanging over an edge"""
    k = max(5, int(L / .42)); side = np.cross(UP, n); Q = np.array([np.asarray(p, float) + n * .22 + side * .22 * np.sin(i * .7 + p[0]) - UP * i * L / k for i in range(k + 1)]); v, f, nn, t, a = tube(Q[::2], .07, 3, cap=False); m.add(v, f, H('4a6a2c'), nn)
    for i in range(k): d = unit(side * (-1) ** i * .9 - UP * .55 + n * .5); lf(m, Q[i] + n * .05, d, rng.uniform(.85, 1.25) * (1 - .35 * i / k), .68, GN, bend=-22, nu=2)
def shaft(m, c, r, h, broken=False, rng=None, sides=12):
    """a fluted column"""
    pr = [(r * 1.28, 0), (r * 1.28, h * .035), (r * 1.06, h * .06), (r * 1.0, h * .5), (r * .93, h * .93)] + ([] if broken else [(r * 1.25, h * .955), (r * 1.3, h)]); v, f, n, t, a = lathe(pr, sides, shape=lambda q, x: 1 - .10 * (np.arange(sides) % 2) * (.08 < q < .92)); top = v[:, 1] > h * .9
    if broken: v[top, 1] += (v[top, 0] * .8 + rng.uniform(-.25, .25, top.sum())) / max(r, .5) * .55
    m.add(v + np.asarray(c, float), f, mix(mix(S0, S2, np.clip(.45 + .3 * noise(v * .8 + 3, 5) + .3 * (n @ unit(V(.4, .3, .6))), 0, 1)), MO0, np.clip(.75 - v[:, 1] / 2.4 + .3 * noise(v * 1.1, 6), 0, .8)), n)
    if broken: k = np.where(np.arange(len(v)) >= len(v) - sides)[0]; cp = v[k].mean(0) - V(0, .15, 0); w = np.vstack([cp, v[k]]); ff = np.array([[0, 1 + (i + 1) % sides, 1 + i] for i in range(sides)]); fn = np.cross(w[ff[0][1]] - w[0], w[ff[0][2]] - w[0]); m.add(w + np.asarray(c, float), ff if fn[1] > 0 else ff[:, ::-1], S2, np.tile(UP, (sides + 1, 1)))
def temple():
    m = Mesh(); rng = np.random.RandomState(31); sz = [68, 54, 40, 26, 0]
    for i in range(4):
        s, y = sz[i], 5. * i; box4(m, 0, 0, s, s, y, 4.0, 2, 5.6, rng, moss=.30 - .05 * i, skip=lambda c, s=s: c[2] > s / 2 - .1 and abs(c[0]) < 3); box4(m, 0, 0, s, s, y + 4.0, 1.0, 1, 9., rng, out=.85, bev=.28, moss=.35, skip=lambda c, s=s: c[2] > s / 2 - .1 and abs(c[0]) < 2.5)
        if i < 3: w = (s - sz[i + 1]) / 2; h = s / 2; g = dict(out=.14, bev=.14, moss=.55); floor_(m, -h, h, -h, -h + w, y + 5, 1, 6.4, rng, **g); e_ = 7.5 if i == 0 else 5.1; floor_(m, -h, -e_, h - w, h, y + 5, 1, 6.4, rng, **g); floor_(m, e_, h, h - w, h, y + 5, 1, 6.4, rng, **g); floor_(m, -h, -h + w, -h + w, h - w, y + 5, max(1, int((s - 2 * w) / 7)), 7, rng, **g); floor_(m, h - w, h, -h + w, h - w, y + 5, max(1, int((s - 2 * w) / 7)), 7, rng, **g)
        for _ in range(9 - i):
            side = rng.randint(4); a = rng.uniform(-.46, .46) * s; n = [V(0, 0, 1), V(0, 0, -1), V(1, 0, 0), V(-1, 0, 0)][side]; p = n * (s / 2 + .75) + np.abs(np.cross(UP, n)) * a + V(0, y + 5.05, 0)
            if not (side == 0 and abs(a) < 9): drape(m, p, n, rng.uniform(1.8, 4.2), rng)
        for _ in range(5 - i):
            side = rng.randint(4); a = rng.uniform(-.42, .42) * s; n = [V(0, 0, 1), V(0, 0, -1), V(1, 0, 0), V(-1, 0, 0)][side]; p = n * (s / 2 - 2.2) + np.abs(np.cross(UP, n)) * a + V(0, y + 5.1, 0)
            if i < 3 and not (side == 0 and abs(a) < 10): [frond(m, p, j * 1.26 + a, .9, rng.uniform(1.8, 2.8), .55, 4, 1.8, (hexc('1f6a34'), hexc('9ad24c')), saw=.3, lean=.35, tipw=.05) for j in range(5)]
    floor_(m, -13, 13, -13, 13, 20, 4, 6.5, rng, out=.14, bev=.14, moss=.2)
    for k in range(16): y, z = 1.25 * k, 54.6 - 2.6 * k; blocks(m, (-5, y, z), V(1, 0, 0), UP, 10, 1.25, 1, 3.4, rng, out=.12, bev=.12, moss=.1); floor_(m, -5, 5, z - 2.6, z, y + 1.25, 1, 3.4, rng, out=.13, bev=.12, moss=.12, c0=S1, c1=S2)
    for s in (-1, 1):
        x = s * 6.2; box4(m, x, 41, 2.4, 27, 0, 10, 4, 5.2, rng, moss=.3); floor_(m, x - 1.5, x + 1.5, 27.2, 54.9, 10, 5, 3, rng, out=.4, bev=.24, moss=.2)
        for z in (-8, 8): shaft(m, (s * 8, 20.7, z), 1.12, 8.7); box4(m, s * 8, z, 3, 3, 20, .8, 1, 3, rng, out=.12); floor_(m, s * 8 - 1.5, s * 8 + 1.5, z - 1.5, z + 1.5, 20.8, 1, 3, rng, out=.06)
    for s, y, h in ((22, 29.3, 1.6), (15, 30.9, 1.4), (8, 32.3, 1.2)): box4(m, 0, 0, s, s, y, h, 1, 5.5, rng, out=.35, moss=.25); floor_(m, -s / 2, s / 2, -s / 2, s / 2, y + h, max(1, int(s / 6)), 6, rng, out=.12, moss=.5)
    for x in (-1, 1):
        for z in (-1, 1): cone(m, V(x * 10.2, 30.9, z * 10.2), unit(V(x * .25, 1, z * .25)), 1.1, 3.0, 6, S0, S2)
    cone(m, V(0, 33.5, 0), UP, 2.6, 4.4, 8, S0, S2); box4(m, 0, 0, 4.4, 4.4, 20, 1.8, 1, 4.4, rng, out=.2); floor_(m, -2.2, 2.2, -2.2, 2.2, 21.8, 1, 4.4, rng, out=.08); return m
def idol():
    m = Mesh(); g = lambda n, v: mix(GOLD_[0], GOLD_[1], np.clip(n[:, 1] * .35 + .55 + .25 * n[:, 2], 0, 1)); E = lambda c, r, sub=1, R=None: m.add(*(lambda e: (e[0], e[1], g(e[2], e[0]), e[2]))(ellipsoid(np.asarray(c, float), r, sub, R)))
    E((0, 1.25, 0), (1.25, 1.35, 1.1), 2); E((0, 3.05, .1), (1.15, .92, .95), 2); [E((s * .95, .45, .75), (.55, .42, .8)) for s in (-1, 1)]; [E((s * 1.15, 1.45, .55), (.34, .85, .4), 1, rotm(V(0, 0, 1), s * 24)) for s in (-1, 1)]; [E((s * 1.05, 3.5, 0), (.34, .5, .2)) for s in (-1, 1)]; E((0, 2.85, .98), (.5, .26, .3))
    for i in range(9): a = np.pi * (i / 8); d = V(np.cos(a), np.sin(a), 0); cone(m, V(0, 3.1, -.55) + d * .95, d, .30, 1.15 if i % 2 else .8, 4, *GOLD_)
    return m
def idoleyes(): m = Mesh(); [m.add(*(lambda e: (e[0], e[1], mix(H('0aa05a'), H('9affd0'), e[2][:, 1] * .5 + .5), e[2]))(ellipsoid(V(s * .46, 3.22, .92), (.2, .24, .14), 1))) for s in (-1, 1)]; return m
def column(): m = Mesh(); shaft(m, (0, 0, 0), 1.62, 9, True, np.random.RandomState(3)); return m
def plinth(): m = Mesh(); rng = np.random.RandomState(5); box4(m, 0, 0, 4.4, 4.4, 0, 1, 1, 4.4, rng, out=.14, moss=.5); floor_(m, -2.2, 2.2, -2.2, 2.2, 1, 1, 4.4, rng, out=.1, moss=.5); return m
def rubble(): m = Mesh(); rng = np.random.RandomState(6); plank(m, (0, 0, 0), (2.9, 2.7, 2.9), S0, S2, rng=rng, bev=.5, wob=.12); return m
def brazier():
    m, g = Mesh(), Mesh(); v, f, n, t, a = lathe([(1.15, 0), (1.15, .35), (.55, .8), (.5, 1.5), (1.5, 2.3), (1.75, 2.75), (1.45, 2.8), (1.2, 2.45), (.02, 2.35)], 10); m.add(v, f, mix(S0, S2, np.clip(.5 + .4 * n[:, 1] + .2 * noise(v * 1.4, 2), 0, 1)), n); [m.add(*(lambda e: (e[0], e[1], H('3a2018'), e[2]))(ellipsoid(V(np.cos(x) * .7, 2.5, np.sin(x) * .7), (.35, .25, .35), 0))) for x in np.arange(6) * 1.047]
    for x, z, r, h in ((0, 0, .85, 3.0), (.5, .25, .5, 2.0), (-.45, .3, .5, 1.8), (.05, -.5, .45, 2.1)): v, f, n, t, a = lathe([(.02, 0), (r, .22 * h), (r * .9, .42 * h), (r * .4, .78 * h), (.02, h)], 7); v[:, 0] += .16 * np.sin(v[:, 1] * 1.9 + x * 9); g.add(v + V(x, 2.4, z), f, mix(H('ff2404'), H('ffa028'), np.clip(t * .85, 0, 1)), n)
    return m, g

def hull(m, L, W, D, rise, K, n, c0, c1, rng, stern=.55, thick=.3, skip=None, lap=.14, rail_=.28, seam=1.):
    """a clinker-built hull along X, bow towards +X, sheer line at y = 0. Returns b(t), y(t, q) for whoever builds inside it"""
    b = lambda t: W / 2 * (1 - np.clip(t, 0, 1) ** 2.3) * (1 - (1 - stern) * np.clip(-t, 0, 1) ** 2.4); d = lambda t: D * (1 - .45 * np.clip(t, 0, 1) ** 3 - .12 * np.clip(-t, 0, 1) ** 3); sh = lambda t: rise * (np.clip(t, 0, 1) ** 2 + .7 * np.clip(-t, 0, 1) ** 2)
    def P(t, q, s, off=0.): z = b(t) * np.sin(np.clip(q, 0, 1) * np.pi / 2) ** .7 + off * (.35 + .65 * q); y = -d(t) + (d(t) + sh(t)) * q ** 1.3 - off * (1 - q) * .6; return np.stack([t * L / 2 + .9 * q * np.clip(t, 0, 1) ** 4 * rise * .5, y, s * z], -1)
    T = np.linspace(-1, 1, n + 1)
    for s in (-1, 1):
        for k in range(K):
            shade = rng.uniform(.15, .9)
            for i in range(n):
                if skip and skip((T[i] + T[i + 1]) / 2, (k + .5) / K, s): continue
                q0, q1 = k / K, (k + 1) / K; a = P(T[[i, i + 1]], q0, s, lap); e = P(T[[i, i + 1]], q1, s, 0); v = np.vstack([a, e]); f = np.array([[0, 1, 2], [1, 3, 2]]); fn = np.cross(v[1] - v[0], v[2] - v[0]); f = f if fn[2] * s > 0 else f[:, ::-1]; nn = unit(np.cross(v[1] - v[0], v[2] - v[0])); nn = nn if nn[2] * s > 0 else -nn; col = mix(c0, c1, np.clip(shade + rng.uniform(-.14, .14, 4), 0, 1)) * np.array([.62, .62, 1.05, 1.05])[:, None]; m.add(v, f, col, np.tile(nn, (4, 1))); w = np.vstack([P(T[[i, i + 1]], q0, s, -thick), P(T[[i, i + 1]], q1, s, -thick)]); m.add(w, f[:, ::-1], mix(c0, c1, .25) * np.array([.55, .55, .8, .8])[:, None], np.tile(-nn, (4, 1)))
        if rail_: q = np.array([P(t, 1., s, -.05) for t in np.linspace(-1, 1, n + 3) if not (skip and skip(t, .99, s))]); len(q) > 2 and tb(m, q + V(0, .1, 0), rail_, 5, c0, c1)
    v = np.vstack([P(-1., q, 1, 0) for q in np.linspace(0, 1, 7)] + [P(-1., q, -1, 0) for q in np.linspace(1, 0, 7)]); c = v.mean(0); w = np.vstack([c, v]); f = np.array([[0, 1 + i, 1 + (i + 1) % len(v)] for i in range(len(v))]); fn = np.cross(w[f[2][1]] - w[0], w[f[2][2]] - w[0]); f = f if fn[0] < 0 else f[:, ::-1]; col = mix(c0, c1, np.clip(.5 + .4 * noise(w * 1.2, 3), 0, 1)); m.add(w, f, col, np.tile(V(-1, 0, 0), (len(w), 1))); m.add(w + V(thick, 0, 0), f[:, ::-1], col * .6, np.tile(V(1, 0, 0), (len(w), 1)))
    tb(m, [P(t, 0., 1, 0) for t in np.linspace(-1, .97, 9)] + [P(1., q, 1, 0) for q in (.4, .8, 1.12)], .3 * W / 10 + .12, 5, c0, mix(c0, c1, .6)); return b, P
def rowboat():
    m = Mesh(); rng = np.random.RandomState(8); b, P = hull(m, 11.4, 4.6, 1.6, .8, 4, 9, H('7a4a2a'), H('c98a52'), rng, stern=.62, thick=.16, lap=.08, rail_=.14)
    for x, t in ((-2.6, -.46), (.6, .1), (3.2, .56)): plank(m, (x, -.42, 0), (.9, .16, b(t) * 1.75), W0, W2, rng=rng)
    for s in (-1, 1): tb(m, [(1.6, .25, s * 1.2), (-2.2, .12, s * 3.1), (-4.4, -.1, s * 4.2)], .09, 5, W0, W2); lf(m, (-4.2, -.08, s * 4.1), unit(V(-2, -.2, s * .95)), 1.7, .5, (W1, W2, W2), bend=0, nu=2)
    ropewrap(m, (4.6, .05, 0), .5, .4, 3); return m
def wreck():
    m = Mesh(); rng = np.random.RandomState(14); A, B_ = H('6a4830'), H('c99a6a'); hole = lambda t, q, s: (s > 0 and ((t - .12) / .20) ** 2 + ((q - .52) / .30) ** 2 < 1 + .25 * np.sin(t * 40 + q * 23)) or (-.30 < t < .34 and q > .8 + .12 * np.sin(t * 19 + s)) or (t > .55 and q > .72 and s < 0 and np.sin(t * 31) > .2)
    b, P = hull(m, 42, 12.5, 6.2, 3.2, 7, 18, A, B_, rng, stern=.66, thick=.4, skip=hole, lap=.22, rail_=.34)
    for t in np.linspace(-.86, .84, 13):
        for s in (-1, 1): q = np.linspace(0, 1.06 + .12 * (abs(t) < .32) * np.sin(t * 30), 7); tb(m, [P(t, x, s, -.45) for x in q], .27, 4, A * .8, mix(A, B_, .5))
    for t in np.linspace(-.92, .74, 27):
        if (-.16 < t < .12) or rng.uniform() < .14: continue
        w = b(t) * 1.8; plank(m, (t * 21, -1.5 + rng.uniform(-.08, .08), rng.uniform(-.2, .2)), (1.22, .24, w), A, B_, R=rotm(V(1, 0, 0), rng.uniform(-1.5, 1.5)), rng=rng, wob=.03)
    for s in (-1, 1): # the captain's cabin at the stern
        for i in range(4): plank(m, (-16.2, .9 + i * 1.18, s * (b(-.8) - .1)), (9.4, 1.12, .34), A, B_, rng=rng, wob=.05)
        for x in (-20.2, -16., -11.9): logp(m, (x, -1.5, s * (b(-.8) - .1)), (x, 6.6, s * (b(-.8) - .1)), .34, .3, 5, seed=int(x) + 40, n=2)
        for x in (-18.1, -14.): plank(m, (x, 3.0, s * (b(-.8) + .16)), (1.9, 1.9, .16), H('15202a'), H('2f4a5a'), rng=rng); plank(m, (x, 3.0, s * (b(-.8) + .28)), (.18, 2.1, .16), D0, D1, rng=rng); plank(m, (x, 3.0, s * (b(-.8) + .28)), (2.1, .18, .16), D0, D1, rng=rng)
    for i in range(4): plank(m, (-20.6, .9 + i * 1.18, 0), (.34, 1.12, b(-.95) * 2), A, B_, rng=rng, wob=.05)
    for i in range(8):
        if i not in (2, 5): plank(m, (-19.9 + i * 1.16, 5.75 + rng.uniform(-.1, .1), 0), (1.08, .26, b(-.8) * 2.1), A, B_, rng=rng, wob=.04)
    logp(m, (3., -3.5, 0), (1.2, 21, -7.5), .85, .55, 8, seed=9, n=5, c0=A, c1=B_); logp(m, (-3.2, 15.6, -10.2), (6.8, 14.8, -1.2), .32, .26, 6, seed=11, c0=A, c1=B_); th = np.linspace(0, 1, 8); g = []
    for i in range(6): t = i / 5; row = []; [row.append(V(-2.6, 15.2, -9.7) + V(9.0, -.7, 8.2) * u + V(0, -9.0 * t * (1 - .45 * (np.sin(u * 17) > .3) * (t > .6)), 0) + V(-1.7, 0, 1.9) * np.sin(np.pi * t) * np.sin(np.pi * u) * 1.1) for u in np.linspace(0, 1, 9)]; g.append(row)
    cloth(m, g, H('b9ab86'), H('f0e6c8'), lambda a, w: (w * 8 + .5).astype(int) % 3 == 1); rope(m, (1.3, 20.6, -7.4), (18.5, 2.8, 0), .6, .09, 6, 3); rope(m, (1.3, 20.6, -7.4), (-12, 5.8, -4.5), .6, .09, 6, 3); v, f, n, t, a = lathe([(1.5, 0), (1.85, 1.5), (1.65, 1.5), (1.3, .15), (.1, .1)], 9); R = rotm(unit(V(-1, 0, .25)), 17); m.add(v @ R.T + V(1.7, 15.9, -5.7), f, mix(A, B_, np.clip(.5 + .5 * np.sin(a * 9), 0, 1)), n @ R.T)
    for x, z in ((8.5, 1.5), (10.4, -1.4)): e = barrel(); m.merge(e, R=rotm(V(1, 0, 0), 90) if z < 0 else None, t=V(x, -1.3 if z > 0 else -.1, z), s=.85)
    for i in range(16): t = rng.uniform(-.9, .9); s = rng.choice([-1, 1]); drape(m, P(t, 1.02, s, .15), V(0, 0, s), rng.uniform(1.4, 3.4), rng) if not hole(t, .97, s) else None
    k = np.clip((-3.4 - m.v[:, 1]) / 2.4 + .3 * noise(m.v * .5, 9), 0, .8); m.c = mix(m.c, mix(MO0, MO1, .3), k * .8); return m
def chest():
    m = Mesh(); rng = np.random.RandomState(19); [plank(m, (0, .36 + i * .62, z * 1.08), (3.3, .58, .2), W0, W1, rng=rng) for i in range(3) for z in (-1, 1)]; [plank(m, (x * 1.62, .36 + i * .62, 0), (.2, .58, 2.1), W0, W1, rng=rng) for i in range(3) for x in (-1, 1)]; R = rotm(V(1, 0, 0), -62)
    for i in range(5): a = np.pi * (i + .5) / 5; p = V(0, .55 * np.sin(a), 1.1 - 1.1 * np.cos(a)); plank(m, R @ p + V(0, 1.95, 1.05) - R @ V(0, 0, 0) + V(0, 0, -.1), (3.3, .2, .72), W0, W1, R=R @ rotm(V(1, 0, 0), -np.degrees(np.pi / 2 - a)), rng=rng)
    g = lambda n: mix(GOLD_[0], GOLD_[1], n[:, 1] * .5 + .55); [plank(m, (x, .95, z * 1.2), (.34, 2.0, .1), GOLD_[0], GOLD_[1], rng=rng) for x in (-1.2, 1.2) for z in (-1, 1)]; plank(m, (0, 1.45, -1.24), (.7, .8, .14), GOLD_[0], GOLD_[1], rng=rng); v, f, n = ellipsoid(V(0, 1.55, 0), (1.45, .55, .92), 1, amp=.2); m.add(v, f, g(n), n)
    for i in range(26): x, z = rng.uniform(-1.3, 1.3), rng.uniform(-.8, .8); y = 1.72 + .42 * (1 - (x / 1.5) ** 2 - (z / 1.) ** 2) if i < 18 else .06; (x, z) = (x, z) if i < 18 else (rng.uniform(-2.6, 2.6), -1.6 - rng.uniform(0, 1.2)); v, f, n, t, a = lathe([(.24, -.05), (.24, .05), (.02, .05)], 7); R = euler(rng.uniform(-35, 35), 0, rng.uniform(-35, 35)) if i < 18 else np.eye(3); m.add(v @ R.T + V(x, y, z), f, mix(GOLD_[0], H('ffe98a'), np.clip(n[:, 1] * .5 + .6, 0, 1)), n @ R.T)
    for x, z, c in ((.7, -.3, H('ff3a5a')), (-.6, .2, H('3affc0')), (.1, .5, H('5aa0ff'))): v, f = ico(0); m.add(v * .28 + V(x, 2.12, z), f, c, v)
    return m
def shapes():
    M, X = {}, {}
    def put(n, m, mat='Rock', d=2.6, ground=0., **k): m.bake(d, 40, .03, ground=ground, dark=(.50, .50, .56), power=.85); m.sky(.10); m.clean(); M['c' + n] = m; X['c' + n] = dict(m=mat, **k)
    put('Temple', temple(), d=4.); put('Idol', idol(), 'Metal', 1.4); put('Column', column()); put('Plinth', plinth()); put('Rubble', rubble()); put('Wreck', wreck(), 'Plaster', 3.4, ground=None); put('Rowboat', rowboat(), 'Plaster', 1.6, ground=None); put('Chest', chest(), 'Plaster', 1.6); a, b = brazier(); put('Brazier', a); M['cBrazierG'] = b.clean(); X['cBrazierG'] = dict(m='Neon'); M['cIdolG'] = idoleyes().clean(); X['cIdolG'] = dict(m='Neon'); return M, X
