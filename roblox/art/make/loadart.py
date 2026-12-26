# the soft picture behind the loading screen: the island from the air, small, warm and out of focus
import sys, base64, zstandard; sys.path.insert(0,'/home/claude/art')
from collage import *
from compose import grade
im = cv2.imread(find('izek54')); h, w = im.shape[:2]
im = im[int(h*.08):int(h*.92), :]; W, H = 240, 126
s = cv2.resize(im, (W, H), interpolation=cv2.INTER_AREA); s = cv2.GaussianBlur(s, (0, 0), 1.5); s = grade(s, 1.2, 1.05, 0).astype(np.float32)
y = np.linspace(0, 1, H)[:, None, None]; x = np.linspace(-1, 1, W)[None, :, None]
warm = np.float32([70, 150, 235]); s = s*1.22*(1-.42*(1-y)) + warm*.42*(1-y)               # low sun in the sky
s *= np.clip(1.06 - .3*x**2 - .5*np.abs(y-.42)**1.5, .35, 1.08); s = np.clip(s, 0, 255).astype(np.uint8)
rgb = cv2.cvtColor(s, cv2.COLOR_BGR2RGB); d = rgb.astype(np.int16).copy(); d[:, 1:] -= rgb[:, :-1]; raw = (d % 256).astype(np.uint8)   # differences pack better
raw = np.ascontiguousarray(raw.transpose(2, 0, 1)).tobytes(); z = base64.b64encode(zstandard.ZstdCompressor(level=19).compress(raw)).decode()
open('/home/claude/rbx/src/First/LoadingArt.luau', 'w').write('-- Baked by art/loadart.py: the soft picture behind the loading screen. Three planes of differences along each row, zstd + base64.\nreturn { width = %d, height = %d, data = "%s" }\n' % (W, H, z))
print(len(raw), len(z)); cv2.imwrite('/tmp/la.jpg', cv2.resize(s, (960, 504), interpolation=cv2.INTER_LINEAR))
