# the island's heights as numbers, from the terrain bands: height(x, z), surface normal, material
import numpy as np, glob
N = 1152; _r = b''.join(open(f'/home/claude/rbx/terrain/band_{b:02d}.txt', 'rb').read() for b in range(36)); _a = np.frombuffer(_r, np.uint8).reshape(N, N, 4).astype(int)
H = ((_a[..., 0] - 35) * 90 + (_a[..., 1] - 35)) / 16 - 64; MAT = _a[..., 2] - 35
def height(x, z, off=2.):
    i = (np.asarray(x, float) + 2304 - off) / 4; j = (np.asarray(z, float) + 2304 - off) / 4; i0 = np.clip(np.floor(i).astype(int), 0, N - 2); j0 = np.clip(np.floor(j).astype(int), 0, N - 2); a, b = np.clip(i - i0, 0, 1), np.clip(j - j0, 0, 1)
    return (H[j0, i0] * (1 - a) + H[j0, i0 + 1] * a) * (1 - b) + (H[j0 + 1, i0] * (1 - a) + H[j0 + 1, i0 + 1] * a) * b
