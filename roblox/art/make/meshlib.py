# Geometry kit for the game's art: every shape is built here as triangles with smooth normals and painted vertex colours.
import numpy as np, ctypes, os
_lib = ctypes.CDLL(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ao.so'))
F32 = np.ctypeslib.ndpointer(dtype=np.float32, flags='C')
_lib.ao.argtypes = [F32, ctypes.c_int, F32, F32, ctypes.c_int, ctypes.c_int, ctypes.c_float, ctypes.c_float, ctypes.c_int, ctypes.c_float, F32]
_lib.ao.restype = None
UP = np.array([0., 1, 0])

def V(*a): return np.array(a, float)
def rgb(*a): return np.array(a, float) / 255
def hexc(s): s = s.lstrip('#'); return np.array([int(s[i:i+2], 16) for i in (0, 2, 4)], float) / 255
def unit(v):
    v = np.asarray(v, float); l = np.linalg.norm(v, axis=-1, keepdims=True); return v / np.maximum(l, 1e-9)
def mix(a, b, t):
    t = np.asarray(t, float)
    if t.ndim: t = t[..., None]
    return np.asarray(a, float) * (1 - t) + np.asarray(b, float) * t
def smooth(a, b, x): t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def rotm(axis, deg):
    a = unit(axis); t = np.radians(deg); c, s = np.cos(t), np.sin(t); x, y, z = a
    return np.array([[c+x*x*(1-c), x*y*(1-c)-z*s, x*z*(1-c)+y*s], [y*x*(1-c)+z*s, c+y*y*(1-c), y*z*(1-c)-x*s], [z*x*(1-c)-y*s, z*y*(1-c)+x*s, c+z*z*(1-c)]])
def euler(x, y, z): return rotm(V(1,0,0), x) @ rotm(V(0,1,0), y) @ rotm(V(0,0,1), z)
def frame(d, up=UP):  # columns: side, up, forward(d)
    d = unit(d); s = np.cross(up, d)
    if np.linalg.norm(s) < 1e-4: s = np.cross(V(1, 0, 0), d)
    s = unit(s); return np.stack([s, np.cross(d, s), d], 1)

def normals(v, f):
    n = np.zeros_like(v); a, b, c = v[f[:, 0]], v[f[:, 1]], v[f[:, 2]]; fn = np.cross(b - a, c - a)
    for k in range(3): np.add.at(n, f[:, k], fn)
    return unit(n)

# value noise in 3D, smooth, about -1..1
_perm = np.random.RandomState(7).permutation(256); _perm = np.concatenate([_perm, _perm, _perm]); _val = np.random.RandomState(9).uniform(-1, 1, 256)
def noise(p, seed=0):
    p = np.asarray(p, float) + seed * 17.13; i = np.floor(p).astype(int); f = p - i; u = f * f * (3 - 2 * f); i &= 255; out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                h = _val[_perm[_perm[_perm[(i[..., 0]+dx) & 255] + ((i[..., 1]+dy) & 255)] + ((i[..., 2]+dz) & 255)]]
                out = out + h * (u[..., 0] if dx else 1-u[..., 0]) * (u[..., 1] if dy else 1-u[..., 1]) * (u[..., 2] if dz else 1-u[..., 2])
    return out
def fbm(p, oct=3, seed=0): return sum(noise(np.asarray(p) * 2**k, seed + k) / 2**k for k in range(oct)) / 1.6

_ico = {}
def ico(sub):
    if sub in _ico: return _ico[sub]
    t = (1 + 5 ** .5) / 2
    v = unit(np.array([[-1,t,0],[1,t,0],[-1,-t,0],[1,-t,0],[0,-1,t],[0,1,t],[0,-1,-t],[0,1,-t],[t,0,-1],[t,0,1],[-t,0,-1],[-t,0,1]], float))
    f = np.array([[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]])
    for _ in range(sub):
        e = {}; vl = list(v)
        def mid(a, b):
            k = (min(a, b), max(a, b))
            if k not in e: e[k] = len(vl); vl.append(unit(vl[a] + vl[b]))
            return e[k]
        nf = []
        for a, b, c in f:
            x, y, z = mid(a, b), mid(b, c), mid(c, a); nf += [[a, x, z], [b, y, x], [c, z, y], [x, y, z]]
        v, f = np.array(vl), np.array(nf)
    _ico[sub] = (v, f); return v, f

class Mesh:
    def __init__(self): self.v = np.zeros((0, 3)); self.n = np.zeros((0, 3)); self.c = np.zeros((0, 3)); self.f = np.zeros((0, 3), int); self.g = np.zeros(0, int); self.group = 0
    def add(self, v, f, c, n=None):
        v = np.asarray(v, float); f = np.asarray(f, int)
        if n is None: n = normals(v, f)
        c = np.broadcast_to(np.asarray(c, float), v.shape).copy()
        o = len(self.v); self.v = np.vstack([self.v, v]); self.n = np.vstack([self.n, n]); self.c = np.vstack([self.c, c]); self.f = np.vstack([self.f, f + o]); self.g = np.concatenate([self.g, np.full(len(f), self.group)])
        return slice(o, o + len(v))
    def merge(self, m, R=None, t=None, s=1.0):
        v, n = m.v * s, m.n
        if R is not None: v, n = v @ R.T, n @ R.T
        if t is not None: v = v + t
        return self.add(v, m.f, m.c, n)
    @property
    def tris(self): return len(self.f)
    def bake(self, dist=8., rays=48, bias=.05, ground=None, dark=(.36, .42, .5), power=1., sel=None, normal=None):
        out = np.zeros(len(self.v), np.float32); tri = self.v[self.f].reshape(-1, 9).astype(np.float32).copy()
        nn = (self.n if normal is None else normal).astype(np.float32).copy()
        _lib.ao(tri, len(self.f), self.v.astype(np.float32).copy(), nn, len(self.v), rays, dist, bias, int(ground is not None), float(ground or 0), out)
        a = np.clip(out, 0, 1) ** power; k = np.asarray(dark) * (1 - a[:, None]) + a[:, None]
        if sel is not None: k[~sel] = 1
        self.c = self.c * k; self.ao = a; return a
    def sky(self, amt=.22):  # lighter on top, a little cooler underneath: reads as soft sky light even in shade
        t = self.n[:, 1:2] * .5 + .5; self.c = self.c * (1 - amt + amt * 1.6 * t)
    def bounds(self): return self.v.min(0), self.v.max(0)
    def clean(self):  # drop slivers and unused points, weld exact doubles
        key = np.round(np.hstack([self.v * 2000, self.n * 60, self.c * 255])).astype(np.int64)
        _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.reshape(-1)
        f = inv[self.f]; good = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2]); f = f[good]; g = self.g[good]
        used = np.unique(f); m = np.full(len(first), -1); m[used] = np.arange(len(used))
        self.v, self.n, self.c, self.f, self.g = self.v[first][used], unit(self.n[first][used]), np.clip(self.c[first][used], 0, 1), m[f], g
        return self

def ellipsoid(c, r, sub=2, R=None, amp=0, freq=.4, seed=0, squash=None):
    v, f = ico(sub); r = np.broadcast_to(np.asarray(r, float), (3,)); p = v * r
    if amp: p = p * (1 + amp * fbm(p * freq + 5, 2, seed))[:, None]
    n = normals(p, f)
    if R is not None: p, n = p @ R.T, n @ R.T
    return p + c, f, n

def tube(path, rad, sides=8, shape=None, cap=True, cap0=False, col=None, turn=0.):
    path = np.asarray(path, float); k = len(path); rad = np.broadcast_to(np.asarray(rad, float), (k,))
    d = np.gradient(path, axis=0); d = unit(d); s = np.cross(UP, d[0]); s = V(1, 0, 0) if np.linalg.norm(s) < 1e-3 else unit(s)
    vs = []; ang = np.linspace(0, 2 * np.pi, sides, endpoint=False) + turn
    for i in range(k):
        s = unit(s - d[i] * (s @ d[i])); b = np.cross(d[i], s)
        r = rad[i] * (np.ones(sides) if shape is None else shape(i / (k - 1), ang))
        vs.append(path[i] + (np.cos(ang) * r)[:, None] * s + (np.sin(ang) * r)[:, None] * b)
    v = np.vstack(vs); f = []
    for i in range(k - 1):
        for j in range(sides):
            a, b_ = i * sides + j, i * sides + (j + 1) % sides; f += [[a, b_, a + sides], [b_, b_ + sides, a + sides]]
    if cap: v = np.vstack([v, path[-1]]); o = (k - 1) * sides; f += [[o + j, o + (j + 1) % sides, len(v) - 1] for j in range(sides)]
    if cap0: v = np.vstack([v, path[0]]); f += [[(j + 1) % sides, j, len(v) - 1] for j in range(sides)]
    f = np.array(f); t = np.concatenate([np.repeat(np.linspace(0, 1, k), sides), [1.] * cap, [0.] * cap0]); a = np.concatenate([np.tile(ang, k), [0.] * (cap + cap0)])
    n = normals(v, f)
    if np.einsum('ij,ij->', n[:sides], v[:sides] - path[0]) < 0: f = f[:, ::-1]; n = -n
    return v, f, n, t, a

def lathe(prof, sides=12, c=(0, 0, 0), R=None, shape=None):
    prof = np.asarray(prof, float); ang = np.linspace(0, 2 * np.pi, sides, endpoint=False); v = []
    for i, (r, y) in enumerate(prof):
        rr = r * (np.ones(sides) if shape is None else shape(i / (len(prof) - 1), ang)); v.append(np.stack([np.cos(ang) * rr, np.full(sides, y), np.sin(ang) * rr], 1))
    v = np.vstack(v); f = []
    for i in range(len(prof) - 1):
        for j in range(sides):
            a, b = i * sides + j, i * sides + (j + 1) % sides; f += [[a, a + sides, b], [b, a + sides, b + sides]]
    f = np.array(f); n = normals(v, f); t = np.repeat(np.linspace(0, 1, len(prof)), sides)
    if R is not None: v, n = v @ R.T, n @ R.T
    return v + np.asarray(c, float), f, n, t, np.tile(ang, len(prof))

def sheet(base, d, up, length, width, nu=5, nv=2, prof=None, bend=0., cup=0., curl=0., ruffle=0., waves=3, twist=0., both=True, thick=0., seed=0):
    """A petal or leaf blade. It leaves `base` along `d`, its face towards `up`; bend turns it up (+) or down (-) along its length in degrees,
    cup lifts the edges, curl rolls the tip. Returns v,f,n,u,w (u along, w across -1..1)."""
    u = np.linspace(0, 1, nu + 1); w = np.linspace(-1, 1, nv + 1); prof = prof or (lambda t: np.sin(np.pi * np.clip(t, 0, 1) ** .7) ** .8)
    F = frame(d, up); side, upv, fw = F[:, 0], F[:, 1], F[:, 2]; pos = np.zeros(3); a = 0.; cen, ups, fws = [], [], []; step = length / nu
    for i in range(nu + 1):
        cen.append(pos.copy()); f_ = fw * np.cos(a) + upv * np.sin(a); ups.append(upv * np.cos(a) - fw * np.sin(a)); fws.append(f_)
        a += np.radians(bend / nu + curl / nu * (u[i] ** 2) * 3); pos = pos + (fw * np.cos(a) + upv * np.sin(a)) * step
    v = np.zeros((nu + 1, nv + 1, 3)); hw = width / 2 * np.array([max(prof(t), 0.) for t in u])
    for i in range(nu + 1):
        tw = np.radians(twist * u[i]); s2 = side * np.cos(tw) + ups[i] * np.sin(tw); u2 = ups[i] * np.cos(tw) - side * np.sin(tw)
        h = cup * width * (w ** 2) * np.sin(np.pi * min(1, u[i] * 1.1 + .1)) + ruffle * width * np.sin(waves * 2 * np.pi * u[i] + (w > 0) * 1.3) * np.abs(w) ** 2
        v[i] = cen[i] + (w * hw[i])[:, None] * s2 + h[:, None] * u2
    v = v.reshape(-1, 3) + base; f = []; m = nv + 1
    for i in range(nu):
        for j in range(nv):
            a_, b, c_, d_ = i * m + j, i * m + j + 1, (i + 1) * m + j, (i + 1) * m + j + 1
            f += [[a_, c_, b], [b, c_, d_]] if (i + j) % 2 else [[a_, c_, d_], [a_, d_, b]]
    f = np.array(f); n = normals(v, f)
    if (n @ np.mean(ups, 0)).sum() < 0: f = f[:, ::-1]; n = -n
    U, W = np.repeat(u, m), np.tile(w, nu + 1)
    if both:
        o = len(v); v = np.vstack([v, v - n * thick]); f = np.vstack([f, f[:, ::-1] + o]); n = np.vstack([n, -n]); U = np.concatenate([U, U]); W = np.concatenate([W, W])
    return v, f, n, U, W

def fib(n, jitter=0., rng=None):
    i = np.arange(n) + .5; y = 1 - 2 * i / n; r = np.sqrt(1 - y * y); a = i * 2.399963
    if jitter and rng is not None: a = a + rng.uniform(-jitter, jitter, n); y = np.clip(y + rng.uniform(-jitter, jitter, n) / n, -1, 1); r = np.sqrt(1 - y * y)
    return np.stack([np.cos(a) * r, y, np.sin(a) * r], 1)

def curve(pts, n):  # Catmull-Rom through the points
    p = np.asarray(pts, float); p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); out = []; m = len(p) - 3
    for t in np.linspace(0, m - 1e-9, n):
        i = int(t); x = t - i; a, b, c, d = p[i], p[i+1], p[i+2], p[i+3]
        out.append(.5 * (2*b + (c-a)*x + (2*a-5*b+4*c-d)*x*x + (3*b-a-3*c+d)*x**3))
    return np.array(out)
