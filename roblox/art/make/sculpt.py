# Clay: soft-blended shapes turned into meshes, painted per point. Used for the animals.
from plants import *
from skimage.measure import marching_cubes
import fast_simplification

class Clay:
    def __init__(s, k=.25): s.p = []; s.k = k
    def cap(s, a, b, ra, rb=None, k=None): s.p.append(('c', np.array(a, float), np.array(b, float), float(ra), float(ra if rb is None else rb), k or s.k)); return s
    def path(s, pts, rads, k=None):
        for i in range(len(pts) - 1): s.cap(pts[i], pts[i + 1], rads[i], rads[i + 1], k)
        return s
    def ell(s, c, r, R=None, k=None): s.p.append(('e', np.array(c, float), np.array(np.broadcast_to(r, 3), float), None if R is None else np.array(R, float), None, k or s.k)); return s
    def two(s, c, r, R=None, k=None):  # the same on both sides
        s.ell(c, r, R, k); q = np.array(c, float) * V(-1, 1, 1); s.ell(q, r, None if R is None else np.diag([-1., 1, 1]) @ R @ np.diag([-1., 1, 1]), k); return s
    def box(s):
        lo, hi = np.full(3, 1e9), np.full(3, -1e9)
        for q in s.p:
            if q[0] == 'c':
                for e, r in ((q[1], q[3]), (q[2], q[4])): lo, hi = np.minimum(lo, e - r), np.maximum(hi, e + r)
            else: r = q[2] if q[3] is None else np.full(3, q[2].max()); lo, hi = np.minimum(lo, q[1] - r), np.maximum(hi, q[1] + r)
        return lo, hi
    def field(s, P):
        d = None
        for q in s.p:
            if q[0] == 'c':
                a, b = q[1].astype(np.float32), q[2].astype(np.float32); ba = b - a; h = np.clip(((P - a) @ ba) / max(ba @ ba, 1e-9), 0, 1); e = np.sqrt((((P - a) - h[..., None] * ba) ** 2).sum(-1)) - (q[3] + (q[4] - q[3]) * h)
            else:
                x = P - q[1].astype(np.float32); x = x if q[3] is None else x @ q[3].astype(np.float32); r = q[2].astype(np.float32); k0 = np.sqrt(((x / r) ** 2).sum(-1)); k1 = np.sqrt(((x / r ** 2) ** 2).sum(-1)); e = k0 * (k0 - 1) / np.maximum(k1, 1e-6)
            if d is None: d = e
            else: k = q[5]; h = np.maximum(k - np.abs(d - e), 0) / k; d = np.minimum(d, e) - h * h * k * .25
        return d
    def mesh(s, tris=600, res=46):
        lo, hi = s.box(); pad = (hi - lo).max() / res * 2 + s.k * .3; lo, hi = lo - pad, hi + pad; step = (hi - lo).max() / res; n = np.ceil((hi - lo) / step).astype(int) + 1
        g = np.stack(np.meshgrid(*[lo[i] + np.arange(n[i]) * step for i in range(3)], indexing='ij'), -1).astype(np.float32); d = s.field(g); v, f, _, _ = marching_cubes(d, 0, spacing=(step,) * 3); v = v + lo
        if len(f) > tris: v, f = fast_simplification.simplify(v.astype(np.float32), f.astype(np.uint32), target_count=int(tris), agg=4); v, f = np.asarray(v, float), np.asarray(f, int)
        e = step * .5; P = v.astype(np.float32); n = np.stack([s.field(P + V(*[(e if i == j else 0) for j in range(3)]).astype(np.float32)) - s.field(P - V(*[(e if i == j else 0) for j in range(3)]).astype(np.float32)) for i in range(3)], 1).astype(float); n = unit(n)
        fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]); bad = (fn * n[f].mean(1)).sum(1) < 0; f[bad] = f[bad][:, ::-1]; return v, f, n

class Beast:
    """parts by joint; a joint is (pivot, kind, phase, amp, turn)"""
    def __init__(s, id, h, l): s.id, s.h, s.l, s.joints, s.groups, s.uses, s.mat = id, h, l, {}, {}, [], {}
    def joint(s, name, pivot, kind, phase=0., amp=1., turn=0.): s.joints[name] = (np.array(pivot, float), kind, phase, amp, turn)
    def group(s, name): return s.groups.setdefault(name, Mesh())
    def use(s, name, joint=None, at=(0, 0, 0), yaw=0., scale=1.): s.uses.append((name, joint, np.array(at, float), yaw, scale))
    def clay(s, name, c, paint, tris=600, res=46): v, f, n = c.mesh(tris, res); s.group(name).add(v, f, paint(v, n), n); return v, n

def eye(m, c, r, out, iris=None, look=(0, 0, -1), lid=None):
    v, f, n = ellipsoid(np.asarray(c, float), r, 1 if r < .2 else 2); d = unit(unit(np.asarray(out, float)) * .8 + unit(np.asarray(look, float)) * .5); k = n @ d; col = np.tile(hexc('16110f'), (len(v), 1))
    if iris is not None: col = np.where((k > .25)[:, None], iris, col); col = np.where((k > .84)[:, None], hexc('0c0908'), col)
    m.add(v, f, col, n); v, f, n = ellipsoid(np.asarray(c, float) + unit(d + V(0, .55, 0)) * r * .86, r * .30, 0); m.add(v, f, hexc('ffffff'), n)
def both(fn):
    for s in (-1, 1): fn(s)
def ear(m, base, tip, w, outc, inc, facing=(0, .1, -1), fold=.25):
    d = np.asarray(tip, float) - base; L = np.linalg.norm(d); v, f, n, u, ww = sheet(np.asarray(base, float), d, np.asarray(facing, float), L, w, 3, 2, lambda t: np.interp(t, [0, .35, .75, 1], [.75, 1, .72, .10]), cup=fold, both=True, thick=.04); h = len(v) // 2; c = np.tile(np.asarray(outc, float), (len(v), 1)); c[:h] = mix(np.tile(np.asarray(inc, float), (h, 1)), outc, np.abs(ww[:h]) ** 2); m.add(v, f, c, n)
def claws(m, c, k, w, r, L, col=hexc('e8dcc0'), d=(0, -.35, -1)):
    for i in range(k): x = (i - (k - 1) / 2) * w; cone(m, np.asarray(c, float) + V(x, 0, 0), unit(V(*d)), r, L, 4, col * .75, col)
def shingles(m, clay_pts, size, wide, col, flow, rng, lift=.25, sink=.04, both_=False, tipmix=None, bend=0.):
    """hair, scales or feathers laid on given (point, normal) pairs"""
    P, N = clay_pts; vs, cs, ns, fs = [], [], [], []
    for p, n in zip(P, N):
        g = np.asarray(flow(p, n), float); g = g - n * (g @ n); L_ = np.linalg.norm(g)
        if L_ < 1e-3: continue
        g = unit(unit(g) + n * lift); s = unit(np.cross(n, g)); L = size(p) if callable(size) else size; L = L * rng.uniform(.85, 1.15); w = L * wide; c = np.asarray(col(p, n), float); b = p - n * sink - g * L * .15; mid_ = b + g * L * .55; z = len(vs); tp = b + g * L + V(0, -bend * L, 0); t = c * 1.12 if tipmix is None else mix(c, tipmix, .5)
        vs += [b - s * w * .3, b + s * w * .3, mid_ - s * w * .5, mid_ + s * w * .5, tp]; cs += [c * .78, c * .82, c * .96, c * 1.04, t]; ns += [unit(n + s * k + g * .15) for k in (-.25, .25, -.25, .25, 0)]
        for t3 in ([z, z+1, z+2], [z+1, z+3, z+2], [z+2, z+3, z+4]):
            fn = np.cross(vs[t3[1]] - vs[t3[0]], vs[t3[2]] - vs[t3[0]]); t3 = t3 if fn @ n > 0 else t3[::-1]; fs.append(t3)
            if both_: fs.append(t3[::-1])
    if vs: m.add(np.array(vs), np.array(fs), np.clip(np.array(cs), 0, 1), np.array(ns))
def scatter(v, n, f, k, rng, gap=0.):
    a = np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1); i = rng.choice(len(f), k * 3 if gap else k, p=a / a.sum()); r = rng.uniform(0, 1, (len(i), 2)); r = np.where((r.sum(1) > 1)[:, None], 1 - r, r); w = np.stack([1 - r.sum(1), r[:, 0], r[:, 1]], 1); P = (v[f[i]] * w[..., None]).sum(1); N = unit((n[f[i]] * w[..., None]).sum(1))
    if gap:
        keep = []
        for j in range(len(P)):
            if all(((P[j] - P[q]) ** 2).sum() > gap * gap for q in keep): keep.append(j)
            if len(keep) >= k: break
        P, N = P[keep], N[keep]
    return P, N
def finish_beast(b, dist=None, dark=(.52, .50, .58), sky=.14):
    """shade with everything in place, then centre every group"""
    full, sl = Mesh(), {}
    for name, joint, at, yaw, sc in b.uses:
        R = rotm(UP, yaw) if yaw else None; s_ = full.merge(b.groups[name], R, at, sc); sl.setdefault(name, s_)
    full.bake(dist or b.h * .35, 40, b.h * .008, ground=0. if b.mat.get('ground', True) else None, dark=(1, 1, 1), power=.8); a = full.ao[:, None]; dk = np.array(dark); full.c = full.c * (dk * (1 - a) + a); full.sky(sky)
    out = {}
    for name, m in b.groups.items():
        if name in sl: m.c = np.clip(full.c[sl[name]], 0, 1); out[name] = m.clean()
    return out
