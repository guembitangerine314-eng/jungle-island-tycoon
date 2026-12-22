// Bakes the web prototype's island (its sample() function, unchanged) into data the Studio terrain builder reads.
// One web unit = one stud. Columns are 4 studs wide, sampled at their centres.
const fs = require('fs');
const src = fs.readFileSync(process.argv[2], 'utf8').split('/*@BAKE@*/')[0]
  // the camp meadow has to hold eight camps and a hub, so its flat area is wider than the prototype's single zoo
  .replace('FLATS.push({x:SITES.base.x,z:SITES.base.z,r:225,h:4.8});', 'FLATS.push({x:SITES.base.x,z:SITES.base.z,r:330,h:4.8});');
if (!src.includes('r:330,h:4.8')) throw new Error('meadow patch did not apply');
const prelude = 'const MS=1,WORLD=2304,CELL=8,N=576,NV=577;const OCEAN=0,BEACH=1,JUNGLE=2,DEEP=3,SWAMP=4,RIVER=5,LAKE=6,PLATEAU=7,VOLCANO=8,ISLET=9,BAMBOO=10,GRASS=11,HIGH=12,BLACK=13,LAGOON=14;';
const W = new Function(prelude + src + ';return {sample,biomeOf,I,SITES,LOOKS,LAKES,RIVERS,VOLC,PLAT,HIGH_C,SWAMP_C,LAGOON_C,NEWLANDS,ISLETS,trailAt};')();

const WORLD = 2304, STEP = 4, NC = (WORLD * 2) / STEP;           // 1152 columns each way
const H = new Float32Array(NC * NC), B = new Uint8Array(NC * NC), VT = new Float32Array(NC * NC), MZ = new Float32Array(NC * NC), E = new Float32Array(NC * NC);
for (let j = 0; j < NC; j++) for (let i = 0; i < NC; i++) {
  const I = W.sample(-WORLD + i * STEP + 2, -WORLD + j * STEP + 2), k = j * NC + i;
  H[k] = I.h; VT[k] = I.vt; MZ[k] = I.mz; E[k] = I.e; B[k] = W.biomeOf();
}
// Materials: index into the list the Studio builder uses
const MAT = { Grass: 0, LeafyGrass: 1, Sand: 2, Mud: 3, Ground: 4, Rock: 5, Basalt: 6, CrackedLava: 7, Slate: 8, Limestone: 9, Sandstone: 10 };
const M = new Uint8Array(NC * NC);
const hAt = (i, j) => H[Math.max(0, Math.min(NC - 1, j)) * NC + Math.max(0, Math.min(NC - 1, i))];
for (let j = 0; j < NC; j++) for (let i = 0; i < NC; i++) {
  const k = j * NC + i, h = H[k], b = B[k], x = -WORLD + i * STEP + 2, z = -WORLD + j * STEP + 2;
  const slope = Math.hypot(hAt(i + 1, j) - hAt(i - 1, j), hAt(i, j + 1) - hAt(i, j - 1)) / (2 * STEP);
  let m;
  if (h < -0.25) {
    if (b === 6) m = MAT.Ground; else if (b === 5 || b === 4) m = MAT.Mud; else if (b === 14) m = h > -2.5 ? MAT.Limestone : MAT.Sand;
    else m = h > -14 ? MAT.Sand : MAT.Ground;
    if (VT[k] > 0.02 && h > -14) m = MAT.Basalt;
  } else if (b === 8) m = (VT[k] > W.VOLC.rim + 0.03) ? MAT.CrackedLava : MAT.Basalt;
  else if (b === 13) m = MAT.Basalt;
  else if (b === 1) m = MAT.Sand;
  else if (b === 4) m = MAT.Mud;
  else if (b === 9) m = h < 3 ? MAT.Sand : MAT.Grass;
  else if (slope > 1.05) m = (b === 12 || b === 7) ? MAT.Slate : MAT.Rock;                  // cliffs and ridge walls
  else if (b === 12) m = h > 150 ? MAT.Slate : (slope > 0.6 ? MAT.Rock : MAT.Grass);
  else if (b === 7) m = MAT.Grass;
  else if (b === 11) m = MAT.Grass;                                                       // open grassland
  else if (b === 10) m = MAT.Grass;                                                       // bamboo forest floor
  else if (W.trailAt(x, z) < 0.012 && slope < 0.5) m = MAT.Ground;                          // game trails through the jungle
  else m = MAT.LeafyGrass;                                                                // jungle and deep jungle
  M[k] = m;
}
// Text encoding: 4 characters per column, printable ASCII from '#' (35). Height in 1/16 stud from -64.
const BASE = 90, OFF = 35, ROWS = 32;
const outDir = process.argv[3];
let hmin = 1e9, hmax = -1e9, land = 0;
for (let band = 0; band < NC / ROWS; band++) {
  const buf = Buffer.alloc(ROWS * NC * 4);
  let p = 0;
  for (let j = band * ROWS; j < (band + 1) * ROWS; j++) for (let i = 0; i < NC; i++) {
    const k = j * NC + i, h = H[k];
    if (h < hmin) hmin = h; if (h > hmax) hmax = h; if (h >= -0.25) land++;
    const q = Math.max(0, Math.min(BASE * BASE - 1, Math.round((h + 64) * 16)));
    buf[p++] = OFF + Math.floor(q / BASE); buf[p++] = OFF + (q % BASE); buf[p++] = OFF + M[k]; buf[p++] = OFF + B[k];
  }
  fs.writeFileSync(`${outDir}/band_${String(band).padStart(2, '0')}.txt`, buf);
}
const round = v => Math.round(v * 10) / 10;
const sites = {
  world: WORLD, step: STEP, columns: NC, rowsPerBand: ROWS, bands: NC / ROWS, heightMin: round(hmin), heightMax: round(hmax),
  materials: Object.keys(MAT), biomes: ['Ocean','Beach','Jungle','DeepJungle','Swamp','River','Lake','Plateau','Volcano','Islet','Bamboo','Grassland','Highlands','BlackSand','Lagoon'],
  spawn: W.SITES.spawn, base: W.SITES.base, temple: W.SITES.temple, bridges: W.SITES.bridges.map(b => ({ x: round(b.x), z: round(b.z), tx: b.tx, tz: b.tz })),
  volcano: W.VOLC, plateau: W.PLAT, highlands: W.HIGH_C, swamp: W.SWAMP_C, lagoon: W.LAGOON_C,
  lookouts: W.LOOKS.map(l => ({ x: l.x, z: l.z, r: round(l.r), h: round(l.h) })), lakes: W.LAKES.map(l => ({ x: round(l.x), z: round(l.z), r: round(l.r) })),
  lands: W.NEWLANDS.map(l => ({ name: l.nm, x: l.x, z: l.z, r: l.r })), islets: W.ISLETS,
};
fs.writeFileSync(`${outDir}/sites.json`, JSON.stringify(sites));

// ---------- vegetation: where each tree stands. Jittered grid, one candidate per cell, kept or dropped by biome. ----------
// kind: 0 canopy tree, 1 emergent (very tall), 2 understory, 3 palm, 4 bamboo clump, 5 acacia, 6 mangrove, 7 bush, 8 highland pine, 9 boulder
const rnd = W.R ? W.R : null;
let seed = 20261222; const rand = () => { seed = (seed + 0x6D2B79F5) | 0; let t = Math.imul(seed ^ (seed >>> 15), 1 | seed); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
const colOf = (x, z) => { const i = Math.max(0, Math.min(NC - 1, Math.floor((x + WORLD) / STEP))), j = Math.max(0, Math.min(NC - 1, Math.floor((z + WORLD) / STEP))); return j * NC + i; };
const slopeAt = (x, z) => { const i = Math.floor((x + WORLD) / STEP), j = Math.floor((z + WORLD) / STEP); return Math.hypot(hAt(i + 1, j) - hAt(i - 1, j), hAt(i, j + 1) - hAt(i, j - 1)) / (2 * STEP); };
const base = W.SITES.base, spawn = W.SITES.spawn, temple = W.SITES.temple;
const trees = []; const perKind = {};
const G = 14;   // grid cell in studs
for (let gz = -WORLD; gz < WORLD; gz += G) for (let gx = -WORLD; gx < WORLD; gx += G) {
  const x = gx + rand() * G, z = gz + rand() * G, k = colOf(x, z), h = H[k], b = B[k], u = rand();
  if (h < 1.3) { if (b === 4 && h > -1.6 && u < 0.10) trees.push([6, x, h, z]); continue; }        // mangroves stand in the swamp shallows
  if (Math.hypot(x - base.x, z - base.z) < 205 || Math.hypot(x - spawn.x, z - spawn.z) < 45 || Math.hypot(x - temple.x, z - temple.z) < 70) continue;
  const sl = slopeAt(x, z); if (sl > 0.95) { if (u < 0.012 && b !== 1) trees.push([9, x, h, z]); continue; }
  const trail = W.trailAt(x, z) < 0.014;
  let kind = -1;
  if (b === 2) { if (trail) kind = -1; else if (u < 0.26) kind = 0; else if (u < 0.285) kind = 1; else if (u < 0.36) kind = 2; else if (u < 0.44) kind = 7; }
  else if (b === 3) { if (trail) kind = -1; else if (u < 0.33) kind = 0; else if (u < 0.37) kind = 1; else if (u < 0.45) kind = 2; else if (u < 0.52) kind = 7; }
  else if (b === 1 || b === 9) { if (u < 0.14 && h > 1.8) kind = 3; }
  else if (b === 10) { if (u < 0.30) kind = 4; else if (u < 0.33) kind = 7; }
  else if (b === 11) { if (u < 0.03) kind = 5; else if (u < 0.05) kind = 7; else if (u < 0.055) kind = 9; }
  else if (b === 4) { if (u < 0.12) kind = 6; else if (u < 0.16) kind = 7; }
  else if (b === 7) { if (u < 0.05) kind = 2; else if (u < 0.08) kind = 7; else if (u < 0.09) kind = 0; }
  else if (b === 12) { if (h < 150 && u < 0.22) kind = 8; else if (u < 0.25) kind = 9; }
  else if (b === 8 || b === 13) { if (u < 0.012) kind = 9; }
  if (kind >= 0) trees.push([kind, x, h, z]);
}
let txt = '';
for (const t of trees) { perKind[t[0]] = (perKind[t[0]] || 0) + 1; txt += `${t[0]},${t[1].toFixed(1)},${t[2].toFixed(1)},${t[3].toFixed(1)},${Math.floor(rand() * 360)},${(0.78 + rand() * 0.6).toFixed(2)}\n`; }
fs.writeFileSync(`${outDir}/trees.txt`, txt);
console.log("trees", trees.length, JSON.stringify(perKind), Math.round(txt.length / 1024) + ' KB');
const counts = {}; for (const b of B) counts[sites.biomes[b]] = (counts[sites.biomes[b]] || 0) + 1;
console.log(`columns ${NC}x${NC}, height ${round(hmin)}..${round(hmax)}, land ${(land / (NC * NC) * 100).toFixed(1)}% = ${Math.round(land * 16 / 1e6 * 10) / 10}M studs2`);
console.log('biomes %', Object.fromEntries(Object.entries(counts).map(([k, v]) => [k, +(v / (NC * NC) * 100).toFixed(1)])));
console.log('base', W.SITES.base, 'spawn', W.SITES.spawn, 'temple', W.SITES.temple, 'lookouts', W.LOOKS.length, 'lakes', W.LAKES.length);
