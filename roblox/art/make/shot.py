import base64, json, numpy as np, os
from playwright.sync_api import sync_playwright
B = lambda a, t: base64.b64encode(np.ascontiguousarray(a, t).tobytes()).decode()
def pack(m): return {'v': B(m.v, np.float32), 'n': B(m.n, np.float32), 'c': B(np.clip(m.c, 0, 1), np.float32), 'f': B(m.f, np.uint32)}
class Studio:
    def __enter__(s):
        s.p = sync_playwright().start(); s.b = s.p.chromium.launch(executable_path='/usr/bin/google-chrome', args=['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']); return s
    def __exit__(s, *a): s.b.close(); s.p.stop()
    def shot(s, out, meshes, items, eye, at, size=(1200, 750), **k):
        pg = s.b.new_page(viewport={'width': size[0], 'height': size[1]}); pg.set_content('<body style="margin:0"></body>'); pg.add_script_tag(path='/home/claude/mesh/view/bundle.js')
        r = pg.evaluate('S=>shoot(S)', dict(size=size, meshes={n: pack(m) for n, m in meshes.items()}, items=items, eye=list(map(float, eye)), at=list(map(float, at)), **k))
        pg.screenshot(path=out, type='jpeg' if out.endswith('.jpg') else 'png', **({'quality': 90} if out.endswith('.jpg') else {})); pg.close(); return r
