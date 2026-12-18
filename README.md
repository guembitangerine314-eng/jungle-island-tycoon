# Jungle Island Tycoon

A 3D jungle-island tycoon prototype that runs in the browser (three.js). Gather plants, fish and animals, bring them to your zoo, earn coins, open weapon boxes and use weapon skills. The final version is planned for Roblox; this is the playable prototype.

## Play

Open `index.html` in a browser. It is one self-contained page (three.js loads from cdnjs).

To play it from a link, turn on **GitHub Pages** (Settings → Pages → Deploy from branch → `main` / root).

## Controls (PC)

| Key | Action |
|---|---|
| WASD | Move |
| Space | Jump |
| Shift | Run |
| Z | Crouch / dive |
| Left click / J | Attack |
| Right click / R | Place / gather |
| B / T / F / P | Weapon skills (Platinum+ / Emerald+ / Obsidian–Void / Primal) |
| Y | Return to your zoo (6 min cooldown) |
| Hold C | Zoom (telescope) |
| E | Backpack |
| G | Shop |
| M | Map |
| Q | Drop held item |
| H | Eat a gel |
| L | Mouse lock |
| 1–9, 0 | Hotbar, pet |

All keys can be changed in the in-game Settings.

## Source layout

`index.html` is built from the parts in `src/`:

- `head.html` – page, styles and HUD markup
- `part_world.js` – terrain, rivers, ridges, lookout hills
- `part_gfx.js`, `part_gfx2.js` – shared geometry and shaders (auras, skills)
- `part_veg.js` – jungle layout and trees
- `part_life.js`, `fauna.js`, `fauna2.js`, `flora.js` – animals, plants and their auras
- `part_equip.js`, `part_shop.js`, `part_hotbar.js` – items, shop, boxes, weapons, skills
- `part_base.js` – the zoo
- `part_wild.js` – chopping, fishing, effects
- `part_ctrl.js`, `part_game.js` – controls, camera, main loop

After editing anything in `src/`, rebuild:

```
python3 build.py
```
