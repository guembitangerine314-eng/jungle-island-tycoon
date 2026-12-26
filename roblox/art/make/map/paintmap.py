# Paints the island map from the baked terrain: python3 paintmap.py -> Shared/MapArt.luau + parts
import numpy as np, cv2, json, re, zstandard, base64, glob, os, cairocffi as cairo, math
R = '/home/claude/rbx/'; N = 1152; W = 1024; S = 2; T = W * S
A = np.vstack([np.frombuffer(open(f'{R}terrain/band_{b:02d}.txt', 'rb').read(), np.uint8).reshape(32, N, 4) for b in range(36)]).astype(np.int32)
H = (((A[..., 0] - 35) * 90 + A[..., 1] - 35) / 16 - 64).astype(np.float32); M = (A[..., 2] - 35).astype(np.uint8)
up = lambda a, s=0.: cv2.GaussianBlur(cv2.resize(a, (T, T), interpolation=cv2.INTER_CUBIC), (0, 0), s) if s else cv2.resize(a, (T, T), interpolation=cv2.INTER_CUBIC)
rng = np.random.RandomState(3)
def noise(cell): return up(rng.rand(T // cell + 2, T // cell + 2).astype(np.float32))
Hs = up(cv2.GaussianBlur(H, (0, 0), .8)); land = np.clip(Hs / 1.6 + .5, 0, 1)
hx = lambda c: np.float32([int(c[i:i + 2], 16) for i in (4, 2, 0)])
COL = {0: 'b4cc4e', 1: '4ea23c', 2: 'f3d793', 3: '8a7a48', 4: '3f8f3c', 5: 'a89c8c', 6: '4c4248', 7: 'ff7a1e', 8: '978f8c', 9: 'cdbf9e', 10: 'dfae6c'}
base = np.zeros((T, T, 3), np.float32); tot = np.zeros((T, T), np.float32)
for m, c in COL.items():
    w = np.clip(up((M == m).astype(np.float32), 2.2), 0, 1) ** 1.5 + 1e-5; base += w[..., None] * hx(c); tot += w
base /= tot[..., None]
n1, n2 = noise(64), noise(14); base *= (.90 + .14 * n1 + .08 * n2)[..., None]
# light from the north west, warm on the lit side and blue in the shade
gy, gx = np.gradient(Hs, 4608 / T); big = cv2.GaussianBlur(Hs, (0, 0), 7); by, bx = np.gradient(big, 4608 / T); l = (-(gx + bx) * .62 - (gy + by) * .62 + .55) / np.sqrt(1 + gx ** 2 + gy ** 2 + bx ** 2 + by ** 2); l = np.clip(l / .55, 0, 1.9)
lit = np.float32([.80, .96, 1.0]); shade = np.float32([.92, .70, .62]); k = np.clip(l, 0, 1)[..., None]; base = base * (shade * .62 * (1 - k) + 1.0 * k) * (1 + np.clip(l - 1, 0, 1)[..., None] * .42 * lit)
base *= (1 + np.clip(Hs, 0, 260) / 260 * .16)[..., None]
occ = np.clip((cv2.GaussianBlur(Hs, (0, 0), 16) - Hs) / 26, 0, 1); base *= (1 - .38 * occ)[..., None]
# sea: deep teal to turquoise, pale lines where waves run up the shore
d = cv2.distanceTransform((Hs < 0).astype(np.uint8), cv2.DIST_L2, 5) / S; depth = np.clip(d / 46, 0, 1) ** .75; n3 = noise(90); n4 = noise(30)
sea = hx('62d8cf') * (1 - np.clip(depth * 3, 0, 1))[..., None] + np.clip(depth * 3, 0, 1)[..., None] * (hx('2ba4b8') * (1 - depth[..., None]) + hx('125f8c') * depth[..., None]); sea *= (.93 + .12 * n3)[..., None]
dd = d + (n4 - .5) * 3
for at, a in ((3.2, .75), (8.5, .42), (15.5, .22)): sea += (np.exp(-((dd - at) / .75) ** 2) * a * (.35 + .65 * (n4 > .42)))[..., None] * 105
out = sea * (1 - land[..., None]) + base * land[..., None]
rim = np.exp(-(np.clip(Hs + .2, -9, 9) / .9) ** 2) * (np.abs(Hs) < 4); out = out * (1 - .30 * rim[..., None]) + hx('fff3cf') * .30 * rim[..., None]
# lava glows
lava = np.clip(up((M == 7).astype(np.float32), 1.5) * 1.4, 0, 1); g = cv2.GaussianBlur(lava, (0, 0), 16); out += g[..., None] * hx('ff7a20') * .75; out = out * (1 - lava[..., None]) + (hx('ffe066') * (n2[..., None] > .55) + hx('ff8a1e') * (n2[..., None] <= .55)) * lava[..., None]
px = lambda v: (np.asarray(v, float) + 2304) / 4608 * T
# trees: a soft shadow, a dark crown, a lit side
trees = np.array([[float(q) for q in r.split(',')] for r in open(R + 'terrain/trees.txt').read().split()]); trees = trees[np.argsort(trees[:, 3])]
sh = np.zeros((T, T), np.float32)
for k_, x, y, z, *r in trees: cv2.circle(sh, (int(px(x) + 3.4), int(px(z) + 4)), 6, 1., -1, cv2.LINE_AA)
out *= (1 - .36 * cv2.GaussianBlur(sh, (0, 0), 1.6))[..., None]; out = np.clip(out, 0, 255).astype(np.uint8).copy()
tone = [('1f6b2c', '3f9e3a', '8ad04c'), ('1d6433', '37954a', '7fcf62'), ('2b7030', '57ab3c', 'a8dc56'), ('1a5c3a', '2f8a58', '6cc98a')]
for i, (k_, x, y, z, a, sc) in enumerate(trees):
    u, v = px(x), px(z); r = 4.6 * sc ** .7 * (1.15 if k_ == 3 else 1); p = tone[int(k_) % 4]; q = rng.rand()
    if q < .035: p = ('6a3f9c', '9a68d0', 'd0a8f4')
    elif q < .07: p = ('a8541a', 'e08a2c', 'ffc860')
    elif q < .095: p = ('b03a68', 'e8709a', 'ffb4cc')
    for (du, dv, f), c in zip(((0, 0, 1.), (-.6, -.8, .76), (-1.3, -1.7, .38)), p): cv2.circle(out, (int((u + du) * 16), int((v + dv) * 16)), int(r * f * 16), tuple(map(float, hx(c))), -1, cv2.LINE_AA, 4)
# lines and signs with cairo
buf = np.dstack([out, np.full((T, T), 255, np.uint8)]).copy(order='C'); sf = cairo.ImageSurface.create_for_data(memoryview(buf).cast('B'), cairo.FORMAT_RGB24, T, T, T * 4); c = cairo.Context(sf); c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_join(cairo.LINE_JOIN_ROUND)
src = lambda s, a=1: c.set_source_rgba(*(int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)), a)
md = open(R + 'src/Shared/MapData.luau').read(); way = lambda n: np.array(re.findall(r'-?\d+\.?\d*', re.search('MapData.%s = {(.*?)}' % n, md).group(1)), float).reshape(-1, 3)[:, [0, 2]]
site = json.load(open(R + 'terrain/sites.json')); hub = (site['base']['x'], site['base']['z'])
def path(p, w, col, a=1, dash=None):
    p = px(p); c.move_to(*p[0]); 
    for i in range(1, len(p) - 1): m = (p[i] + p[i + 1]) / 2; c.curve_to(*(p[i] * .67 + np.array(c.get_current_point()) * .33), *(p[i] * .67 + m * .33), *m)
    c.line_to(*p[-1]); src(col, a); c.set_line_width(w); c.set_dash(dash or []); c.stroke(); c.set_dash([])
for p in (way('toDeep')[1:], way('toLost')): path(p, 9, '5a3a1c', .55); path(p, 5.5, 'f4d79a', 1)
for b in site['bridges']:
    u, v = px(b['x']), px(b['z']); c.save(); c.translate(u, v); c.rotate(math.atan2(b['tz'], b['tx'])); src('4a2c14'); c.rectangle(-15, -5.5, 30, 11); c.fill(); src('c88a4c'); [(c.rectangle(-13.5 + i * 4, -4, 3, 8), c.fill()) for i in range(7)]; c.restore()
def tent(x, z, s=1., col=('ee7a34', 'fff0d8')):
    c.save(); c.translate(px(x), px(z)); c.scale(s, s); src('1a2a14', .45); c.arc(1.5, 6, 11, 0, 7); c.fill()
    for q, e in ((2.6, '2a1a10'), (0, None)): 
        c.move_to(-10 - q, 7 + q); c.line_to(0, -10 - q * 1.6); c.line_to(10 + q, 7 + q); c.close_path(); src(e or col[0]); c.fill()
    c.move_to(-3.4, 7); c.line_to(0, -3); c.line_to(3.4, 7); c.close_path(); src('3a2010'); c.fill(); c.move_to(0, -10); c.line_to(-10, 7); c.line_to(-5.4, 7); c.close_path(); src(col[1]); c.fill(); c.restore()
u, v = px(hub[0]), px(hub[1]); src('ead9a8', .8); c.arc(u, v, 11, 0, 7); c.fill(); src('d06ab0'); c.arc(u, v, 7.5, 0, 7); c.fill(); src('f4a4d8'); c.arc(u - 1.6, v - 2, 4, 0, 7); c.fill()
for i in range(8): a = i / 8 * 2 * math.pi; tent(hub[0] + math.cos(a) * 125, hub[1] + math.sin(a) * 125, .92, (('ee7a34', 'fff0d8'), ('d84a3a', 'ffe6d0'), ('3a9ad8', 'e8f6ff'), ('e8b02c', 'fff6d0'))[i % 4])
def temple(x, z):
    c.save(); c.translate(px(x), px(z)); c.scale(1.5, 1.5); 
    for q, e in ((2.2, '241c18'), (0, None)):
        for i, (w, h, y) in enumerate(((19, 5, 7), (14, 5, 2), (9, 5, -3), (5, 5, -8))): src(e or ('a89a84', 'bcae96', 'd0c2a8', 'e6dac0')[i]); c.rectangle(-w - q, y - q, 2 * w + 2 * q, h + 2 * q); c.fill()
    src('6a5a48'); c.rectangle(-2.6, -3, 5.2, 15); c.fill(); src('54e08a'); c.arc(0, -6, 2, 0, 7); c.fill(); c.restore()
temple(-563, -443)
def ship(x, z):
    c.save(); c.translate(px(x), px(z)); c.rotate(-.22); c.scale(1.5, 1.5)
    for q, e in ((2, '24160c'), (0, None)):
        c.move_to(-17 - q, -1 - q); c.curve_to(-12, 11 + q, 10, 12 + q, 18 + q, -4 - q); c.line_to(12, -1 - q); c.close_path(); src(e or '8a5428'); c.fill()
    src('24160c'); c.set_line_width(2.4); c.move_to(-3, 0); c.line_to(1, -18); c.stroke(); c.move_to(0, -17); c.curve_to(12, -14, 11, -7, 8, -5); c.line_to(-1, -4); c.close_path(); src('f2e6c8'); c.fill_preserve(); src('24160c'); c.set_line_width(1.4); c.stroke(); c.restore()
ship(-778, 80)
c.save(); c.translate(px(480), px(1250)); src('3a2210'); c.rectangle(-5, -20, 10, 38); c.fill(); src('d0965a'); [(c.rectangle(-3.6, -18.5 + i * 4.4, 7.2, 3.2), c.fill()) for i in range(8)]; c.restore()
# a wind rose, little waves and two far-off fins on the open sea
def rose(x, y, r):
    c.save(); c.translate(x, y); src('0c3a56', .35); c.arc(0, 4, r * .92, 0, 7); c.fill(); src('f6e4b4', .95); c.set_line_width(5); c.arc(0, 0, r * .66, 0, 7); c.stroke(); c.set_line_width(2); c.arc(0, 0, r * .56, 0, 7); c.stroke()
    for k in (1, 0):
        for i in range(4):
            c.save(); c.rotate(i * math.pi / 2 + (math.pi / 4 if k else 0)); L = r * (.62 if k else 1.02); b = r * (.13 if k else .19); c.move_to(0, -L); c.line_to(b, -b); c.line_to(0, 0); c.close_path(); src('b8482e' if i == 0 and not k else '7a5230'); c.fill(); c.move_to(0, -L); c.line_to(-b, -b); c.line_to(0, 0); c.close_path(); src('f07a4a' if i == 0 and not k else 'fff0c8'); c.fill(); c.restore()
    c.select_font_face('DejaVu Sans', cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(r * .42); src('0c3a56'); c.move_to(-r * .17, -r * 1.12); c.text_path('N'); c.set_line_width(9); c.stroke_preserve(); src('fff0c8'); c.fill(); c.restore()
rose(T * .105, T * .15, 92)
free = cv2.distanceTransform((Hs < 0).astype(np.uint8), cv2.DIST_L2, 5)
n = 0
for _ in range(4000):
    x, y = rng.randint(40, T - 60, 2)
    if free[y, x] > 90 and math.hypot(x - T * .105, y - T * .15) > 190 and n < 90:
        n += 1; s = rng.uniform(.8, 1.4); src('d4f4f4', .5); c.set_line_width(3.2 * s); c.move_to(x - 15 * s, y); c.curve_to(x - 10 * s, y - 8 * s, x - 5 * s, y - 8 * s, x, y); c.curve_to(x + 5 * s, y - 8 * s, x + 10 * s, y - 8 * s, x + 15 * s, y); c.stroke()
im = cv2.resize(buf[..., :3], (W, W), interpolation=cv2.INTER_AREA); im = np.clip(im.astype(np.float32) + (im.astype(np.float32) - cv2.GaussianBlur(im, (0, 0), 1.2)) * .45, 0, 255).astype(np.uint8)
hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV); hsv[..., 1] = np.clip(hsv[..., 1] * 1.10, 0, 255); im = cv2.cvtColor(hsv, cv2.COLOR_HSV2BGR); cv2.imwrite('map.png', im)
from PIL import Image
q = Image.fromarray(im[..., ::-1]).quantize(256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE); pal = np.array(q.getpalette(), np.uint8).reshape(-1, 3); pal = np.vstack([pal, np.zeros((256 - len(pal), 3), np.uint8)]); idx = np.array(q)
raw = np.hstack([pal, np.full((256, 1), 255, np.uint8)]).tobytes() + idx.tobytes(); z = base64.b64encode(zstandard.ZstdCompressor(level=19).compress(raw)).decode(); K = 190000; n = -(-len(z) // K); D = R + 'src/Shared/'
for f in glob.glob(D + 'MapArt*.luau'): os.remove(f)
for i in range(n): open(f'{D}MapArt{i+1}.luau', 'w').write(f'-- Baked by art/make/map/paintmap.py: part {i+1} of {n} of the painted map (zstd, base64)\nreturn "{z[i*K:(i+1)*K]}"\n')
open(D + 'MapArt.luau', 'w').write(f'-- Baked by art/make/map/paintmap.py: the painted map, {W} x {W}, 256 colours and then one byte a dot, in `parts` pieces.\nreturn {{ size = {W}, parts = {n} }}\n'); print(len(z), n); Image.fromarray(pal[idx]).save('map_q.png')
