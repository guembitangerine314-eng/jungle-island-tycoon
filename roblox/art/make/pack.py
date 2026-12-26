# writes meshes as one text file: line 1 a JSON list, line 2 the shapes (zstd, base64). Read by Server/MeshBuilder.
import zlib, struct, json, base64, zstandard, numpy as np
def blob(m):
    lo, hi = m.v.min(0), m.v.max(0); size = np.maximum(hi - lo, 1e-3)
    q = np.round((m.v - lo) / size * 65535).astype('<u2'); n = np.clip(np.round(m.n * 127), -127, 127).astype('i1'); c = np.clip(np.round(m.c * 255), 0, 255).astype('u1')
    assert len(m.v) < 60000 and m.tris <= 20000, (len(m.v), m.tris)
    return struct.pack('<HH6f', len(m.v), m.tris, *lo, *size) + q.tobytes() + n.tobytes() + c.tobytes() + m.f.astype('<u2').tobytes()
def write(path, meshes, extra=None):
    out, info = b'', []; extra = extra or {}
    for name, m in meshes.items():
        assert np.isfinite(m.v).all() and np.isfinite(m.n).all() and np.isfinite(m.c).all(), name
        b = blob(m); lo, hi = m.v.min(0), m.v.max(0); info.append(dict(n=name, o=len(out), k=format(zlib.crc32(b), 'x'), t=m.tris, c=[round(float(x), 4) for x in (lo + hi) / 2], s=[round(float(x), 4) for x in np.maximum(hi - lo, 1e-3)], **extra.get(name, {}))); out += b
        if len(out) % 2: out += b'\0'
    z = zstandard.ZstdCompressor(level=19).compress(out)
    open(path, 'w').write(json.dumps(dict(raw=len(out), list=info), separators=(',', ':')) + '\n' + base64.b64encode(z).decode() + '\n'); return len(meshes), sum(m.tris for m in meshes.values()), len(out), len(z)
