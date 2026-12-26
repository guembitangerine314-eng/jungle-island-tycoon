# one 1024 x 1024 picture with every icon, frame and button of the interface -> Shared/UiArt (pieces) + Shared/UiKit's list of places
import cv2, numpy as np, json, base64, zstandard, os, glob
from PIL import Image
A = np.zeros((1024, 1024, 4), np.uint8); where = {}
def put(n, im, x, y, sl=None): h, w = im.shape[:2]; A[y:y+h, x:x+w] = im; where[n] = [x, y, w, h] + (sl or [])
def fit(im, w, h):  # premultiplied, so that no dark or white halo creeps in
    f = im.astype(np.float32); f[..., :3] *= f[..., 3:] / 255; f = cv2.resize(f, (w, h), interpolation=cv2.INTER_AREA); a = np.maximum(f[..., 3:], 1e-3); f[..., :3] = f[..., :3] * 255 / a; return f.clip(0, 255).round().astype(np.uint8)
names = [os.path.basename(p)[:-4] for p in sorted(glob.glob('out/*.png')) if not os.path.basename(p).startswith('_')]
for i, n in enumerate(names): put(n, fit(cv2.imread(f'out/{n}.png', -1), 126, 126), i % 8 * 128 + 1, i // 8 * 128 + 1)
put('panel', fit(cv2.imread('out/_panel.png', -1), 382, 382), 1, 641, [123, 123, 259, 259]); put('ring', fit(cv2.imread('out/_ring.png', -1), 254, 254), 385, 641)
pl = cv2.imread('out/_plank.png', -1); ys = np.where(pl[..., 3].max(1) > 0)[0]; pl = pl[ys[0]:ys[-1]+1]; ph = round(380 * pl.shape[0] / pl.shape[1]); put('plank', fit(pl, 380, ph), 641, 641, [103, 60, 277, ph - 22])
# drawn from exact distances: rounded boxes with soft edges
S = 4
def sdf(w, h, r, x0=0, y0=0, x1=None, y1=None):
    W, H = w * S, h * S; x1 = w if x1 is None else x1; y1 = h if y1 is None else y1; Y, X = np.mgrid[0:H, 0:W].astype(np.float32); X, Y = (X + .5) / S, (Y + .5) / S
    qx = np.abs(X - (x0 + x1) / 2) - (x1 - x0) / 2 + r; qy = np.abs(Y - (y0 + y1) / 2) - (y1 - y0) / 2 + r; return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r, X, Y
cov = lambda d, s=.5: np.clip(.5 - d / (2 * s), 0, 1)
def over(b, c, a): a = a[..., None]; ba = b[..., 3:]; o = a + ba * (1 - a); b[..., :3] = np.where(o > 1e-6, (np.float32(c) * a + b[..., :3] * ba * (1 - a)) / np.maximum(o, 1e-6), 0); b[..., 3:] = o
new = lambda w, h: np.zeros((h * S, w * S, 4), np.float32); done = lambda b: fit((b.clip(0, 1) * 255).astype(np.uint8), b.shape[1] // S, b.shape[0] // S)
g3 = lambda v: np.stack([v, v, v], -1)
N = 94; y0 = 641 + ph + 6
# button: tinted by the game. Dark edge, thick lip below, a face that is lighter above
b = new(N, N); d, X, Y = sdf(N, N, 26); over(b, [.13] * 3, cov(d + 1)); d1, _, _ = sdf(N, N, 22, 5, 5, N - 5, N - 5); over(b, [.6] * 3, cov(d1)); d2, _, _ = sdf(N, N, 21, 5, 5, N - 5, N - 14)
face = 1 - .2 * np.clip((Y - 8) / (N - 24), 0, 1) ** 1.3; over(b, g3(face), cov(d2)); over(b, [1] * 3, cov(np.abs(d2 + 2.2) - .9, .9) * np.clip(1.25 - Y / 46, 0, 1)); put('button', done(b), 641, y0, [34, 34, 60, 56])
# gloss laid over a button, never tinted: the wet shine of jelly
b = new(N, N); d3, _, _ = sdf(N, N, 15, 10, 9, N - 10, 43); over(b, [1] * 3, cov(d3, .8) * (.42 - .30 * np.clip((Y - 9) / 34, 0, 1))); e = np.hypot((X - 19) / 6.2, (Y - 17) / 3.8) - 1; over(b, [1] * 3, np.clip(-e * 3, 0, 1) * .9); e = np.hypot((X - 28.5) / 2.2, (Y - 15.6) / 2) - 1; over(b, [1] * 3, np.clip(-e * 3, 0, 1) * .8)
d4, _, _ = sdf(N, N, 20, 6, 6, N - 6, N - 15); over(b, [1] * 3, cov(np.abs(d4 + 3) - .7, 1.2) * np.clip((Y - 60) / 18, 0, 1) * .38); put('gloss', done(b), 737, y0, [36, 45, 58, 56])
# tile and well: light grey here, the game gives them their colour. One stands on a panel, the other is pressed into it
b = new(N, N); d, X, Y = sdf(N, N, 18, 2, 2, N - 2, N - 2); over(b, [.3] * 3, cov(d)); d1, _, _ = sdf(N, N, 15, 5, 5, N - 5, N - 5); over(b, [.62] * 3, cov(d1)); d2, _, _ = sdf(N, N, 15, 5, 5, N - 5, N - 9); over(b, g3(.93 - .15 * np.clip(Y / N, 0, 1)), cov(d2)); over(b, [1] * 3, cov(np.abs(d2 + 1.6) - .7, .8) * np.clip(1.15 - Y / 40, 0, 1)); put('tile', done(b), 833, y0, [28, 28, 66, 62])
b = new(N, N); d, X, Y = sdf(N, N, 20, 2, 2, N - 2, N - 2); over(b, [1] * 3, cov(d) * .30 * np.clip((Y - 40) / 40, 0, 1)); d1, _, _ = sdf(N, N, 18, 4, 4, N - 4, N - 5); over(b, [1] * 3, cov(d1)); over(b, [.25] * 3, np.clip(1 + d1 / 8, 0, 1) * cov(d1) * np.clip(1.1 - Y / 50, 0, 1) * .75); put('well', done(b), 929, y0, [30, 30, 64, 64])
# pill: what floats over the world. A dark, see-through seed with a fine light edge
y1 = y0 + 96
b = new(62, 62); d, X, Y = sdf(62, 62, 30, 1, 1, 61, 61); over(b, np.float32([26, 34, 8]) / 255, cov(d) * .74); over(b, np.float32([190, 235, 170]) / 255, cov(np.abs(d + 2) - .55, .8) * (.5 - .32 * np.clip(Y / 62, 0, 1))); put('pill', done(b), 641, y1, [30, 30, 32, 32])
# a soft round glow
b = new(62, 62); Yg, Xg = np.mgrid[0:62*S, 0:62*S] / S; r = np.hypot(Xg - 31, Yg - 31) / 30; over(b, [1] * 3, (np.clip(1 - r, 0, 1) ** 2).astype(np.float32)); put('glow', done(b), 705, y1)
# arrow head for the small map
b = new(62, 62); P = np.float32([[31, 4], [56, 55], [31, 43], [6, 55]]) * S; m = np.zeros(b.shape[:2], np.uint8); cv2.fillPoly(m, [P.astype(np.int32)], 255); di = cv2.distanceTransform(255 - m, cv2.DIST_L2, 5) / S; over(b, np.float32([14, 30, 18]) / 255, cov(di - 4)); over(b, [1] * 3, m / 255.); m2 = m.copy(); m2[:, :31*S] = 0; over(b, np.float32([206, 206, 206]) / 255, cv2.GaussianBlur(m2, (0, 0), 1) / 255.); put('arrow', done(b), 769, y1)
cv2.imwrite('atlas.png', A)
# colours: 256 of them for each piece
pal, idx = [], np.zeros((1024, 1024), np.uint8); tiles = {}
for n, w in where.items():
    if n == 'glow':  # white all over, 256 steps of see-through: stays smooth however large it is drawn
        x, y, ww, h = w[:4]; idx[y:y+h, x:x+ww] = A[y:y+h, x:x+ww, 3]; pal.append(np.dstack([np.full(256, 255, np.uint8)] * 3 + [np.arange(256, dtype=np.uint8)])[0]); continue
    x, y, ww, h = w[:4]; q = Image.fromarray(cv2.cvtColor(A[y:y+h, x:x+ww], cv2.COLOR_BGRA2RGBA)).quantize(256, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.FLOYDSTEINBERG if n in ('panel', 'plank', 'ring') else Image.Dither.NONE); p = np.array(q.getpalette('RGBA'), np.uint8).reshape(-1, 4); p = np.vstack([p, np.zeros((256 - len(p), 4), np.uint8)]); idx[y:y+h, x:x+ww] = np.array(q); pal.append(p); 
raw = b''.join(p.tobytes() for p in pal) + b''.join(idx[w[1]:w[1]+w[3], w[0]:w[0]+w[2]].tobytes() for w in where.values()); z = base64.b64encode(zstandard.ZstdCompressor(level=19).compress(raw)).decode(); print(len(where), 'pieces', len(raw), len(z))
D = '/home/claude/rbx/src/Shared/'; K = 190000; n = -(-len(z) // K)
for f in glob.glob(D + 'UiArt*.luau'): os.remove(f)
for i in range(n): open(f'{D}UiArt{i+1}.luau', 'w').write(f'-- Baked by art/make/ui/atlas.py: part {i+1} of {n} of the interface\'s pictures (zstd, base64)\nreturn "{z[i*K:(i+1)*K]}"\n')
open(D + 'UiArt.luau', 'w').write('-- Baked by art/make/ui/atlas.py: where each picture lies on the 1024 x 1024 sheet. x, y, width, height and, for frames, the middle that stretches: x0, y0, x1, y1.\n-- `parts`: how many pieces the pixels come in. `list`: the order they were packed in.\nreturn {\n\tparts = %d,\n\tlist = { %s },\n\tplaces = {\n%s\n\t},\n}\n' % (n, ', '.join(f'"{k}"' for k in where), '\n'.join('\t\t%s = { %s },' % (k, ', '.join(map(str, v))) for k, v in where.items())))
# look at it, the way the decoder will see it
bg = np.zeros((1024, 1024, 3), np.float32); bg[:] = (120, 150, 90); a = A[..., 3:] / 255.; cv2.imwrite('/tmp/atlas.jpg', (A[..., :3] * a + bg * (1 - a)).astype(np.uint8))
