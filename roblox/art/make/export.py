# builds the whole art pack: python3 export.py
import sys; sys.path.insert(0, '/home/claude/mesh')
from under import *; import pack, time, importlib
t = time.time(); M, X = {}, {}
for k in KINDS:
    for lod in range(3):
        T, L = build(k, lod)
        if lod == 0:
            if T.tris: M[k + 'T'] = T; X[k + 'T'] = dict(m='Rock')
            M[k + 'C'] = L
            if k.startswith('Rock'): X[k + 'C'] = dict(m='Rock', h=1)
        else:
            if T.tris and L.tris: L.merge(T)
            M[k + 'MF'[lod - 1]] = L
            if k.startswith('Rock'): X[k + 'MF'[lod - 1]] = dict(m='Rock')
for k in KINDS: M[k + 'S'] = shade(k)
for k, f in UNDER.items(): M['u' + k] = f()
X['uLog'] = dict(m='Rock', h=1); X['uPebbles'] = dict(m='Rock')
for name in ('animals', 'plants', 'weapons', 'props', 'landart', 'landmarks'):
    try: mod = importlib.import_module(name)
    except ModuleNotFoundError: continue
    if name == 'weapons': import swords; mod.sword, mod.axe = swords.sword, swords.axe
    a, b = mod.shapes(); M.update(a); X.update(b)
print(pack.write('/home/claude/jungle-island-tycoon/roblox/art/pack.txt', M, X), round(time.time() - t, 1), 's')
