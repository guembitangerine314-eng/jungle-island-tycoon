import base64, cv2, numpy as np, sys, os
from playwright.sync_api import sync_playwright
os.makedirs('out', exist_ok=True); PX = 512; only = sys.argv[1:]
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']); pg = b.new_page(viewport={'width': PX, 'height': PX}); pg.on('pageerror', lambda e: print('ERR', e)); pg.set_content('<body style="margin:0"></body>'); pg.add_script_tag(path='bundle.js'); names = pg.evaluate('icons()')
    for n in only or names:
        im = cv2.imdecode(np.frombuffer(base64.b64decode(pg.evaluate('([n,p])=>icon(n,p)', [n, PX]).split(',')[1]), np.uint8), -1); a = im[..., 3]
        # a thick dark edge all round, heavier below: reads on any background
        k = lambda r: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2*r+1, 2*r+1)); e = cv2.GaussianBlur(cv2.dilate(a, k(17)), (0, 0), 1.6); low = np.roll(e, 9, 0); low[:9] = 0; e = np.maximum(e, low); w = cv2.GaussianBlur(cv2.dilate(a, k(2)), (0, 0), 1)
        E = np.float32([18, 30, 14]); h = cv2.cvtColor(im[..., :3], cv2.COLOR_BGR2HSV); h[..., 1] = cv2.LUT(h[..., 1], np.clip(np.arange(256) * 1.14, 0, 255).astype(np.uint8)); c = cv2.cvtColor(h, cv2.COLOR_HSV2BGR).astype(np.float32); af = a[..., None] / 255.; ef = e[..., None] / 255.; out = np.dstack([c * af + E * (1 - af), e]).clip(0, 255).astype(np.uint8); cv2.imwrite(f'out/{n}.png', out)
    for n, W, H, u in (('panel', 1536, 1536, 12.9), ('plank', 1280, 512, 13.6), ('ring', 1024, 1024, 13)):
        im = cv2.imdecode(np.frombuffer(base64.b64decode(pg.evaluate('([n,w,h,u])=>big(n,w,h,u)', [n, W, H, u]).split(',')[1]), np.uint8), -1); a = im[..., 3]; r = {'panel': 13, 'plank': 14, 'ring': 13}[n]
        e = cv2.GaussianBlur(cv2.dilate(a, k(r)), (0, 0), 1.5); af = a[..., None] / 255.; out = np.dstack([im[..., :3] * af + E * (1 - af), e]).clip(0, 255).astype(np.uint8); cv2.imwrite(f'out/_{n}.png', out)
    b.close()
T = 200; ims = [cv2.resize(cv2.imread(f'out/{n}.png', -1), (T, T), interpolation=cv2.INTER_AREA) for n in names]; rows = []
bg = np.zeros((T, T, 3), np.float32); bg[:] = (70, 96, 52)
t = [(i[..., :3] * (i[..., 3:] / 255.) + bg * (1 - i[..., 3:] / 255.)).astype(np.uint8) for i in ims]
while len(t) % 8: t.append(bg.astype(np.uint8))
cv2.imwrite('sheet.jpg', np.vstack([np.hstack(t[i:i+8]) for i in range(0, len(t), 8)])); print(len(names), names)
