# the standing trees as one compact string: Shared/ForestData
import struct, base64, zstandard, numpy as np
gone = set(map(int, "2239,2345,2346,2422,2462,2463,2504,2505,2533,2691,2719,2749,2762,2773,2790,2818,2819,2838,2899,2983,3019,3050,3063,3092,3184,3279,3352,3442,3481,3656,3840,3893,3939,4049,4106,4107,4158,4206,4208,4260,4261,4264,4265,4319,4361,4403,4404,4478,4549,4550,4583,4584,4642,4643,4644,4679,4730,4841,4872,4939,4972,5039,5110,5176,5201,5261,5312,5313,5314,5346,5409,5418,5419,5451,5461,5462,5492,5493,5562,5563,5589,5590,5625,5657,6207".split(',')))
rows = [l.strip().split(',') for l in open('/home/claude/rbx/terrain/trees.txt') if l.strip()]
import sys; sys.path.insert(0, '/home/claude/mesh')
from landart import lava, FALL, DIR, ACROSS
hot = [np.column_stack([L, w]) for L, w in lava()[1]]
def clear(x, z):  # nothing stands in the lava or under the waterfall
    if any((np.hypot(s[:, 0] - x, s[:, 1] - z) < s[:, 2] + 4).any() for s in hot): return False
    d = np.array([x, 0, z]) - FALL; return not (-112 < d @ DIR < 6 and abs(d @ ACROSS) < 15)
out, n = [], 0; sc = []
for i, r in enumerate(rows, 1):
    if i in gone: continue
    k, x, y, z, rot, s = int(r[0]), *map(float, r[1:])
    if not clear(x, z): continue
    sc.append(s); n += 1
    out.append(struct.pack('<BhhhBB', k, round(x * 14), round(z * 14), round(y * 32), round(rot / 360 * 256) % 256, round((s - .4) / 2 * 255)))
print(n, 'trees, scale', min(sc), max(sc)); raw = b''.join(out); z = base64.b64encode(zstandard.ZstdCompressor(level=19).compress(raw)).decode(); print(len(raw), len(z))
open('/home/claude/rbx/src/Shared/ForestData.luau', 'w').write('-- Baked by art/forest_data.py from terrain/trees.txt: where every tree, bush and rock stands. zstd + base64, 9 bytes each.\nreturn { count = %d, data = "%s" }\n' % (n, z))
