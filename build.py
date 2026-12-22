# Joins the source parts in src/ into the single playable page index.html.
# Run from the repo root:  python3 build.py
import os
S='src'
parts=['head.html','part_world.js','part_icons.js','part_gfx.js','part_gfx2.js','part_audio.js','part_veg.js','part_life.js','part_equip.js','part_shop.js','part_base.js','part_wild.js','part_meta.js','part_meta2.js','part_store.js','part_ui.js','part_hotbar.js','part_ctrl.js','part_game.js']
rd=lambda p:open(os.path.join(S,p),encoding='utf-8').read()
out=''.join(rd(p) for p in parts)
assert out.count('/*FAUNA*/')==1 and out.count('/*FLORA*/')==1
out=out.replace('/*FAUNA*/',rd('fauna.js')+rd('fauna2.js')).replace('/*FLORA*/',rd('flora.js'))
open('index.html','w',encoding='utf-8').write(out)
print('index.html',len(out),'bytes')
