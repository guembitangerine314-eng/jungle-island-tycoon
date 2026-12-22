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
const counts = {}; for (const b of B) counts[sites.biomes[b]] = (counts[sites.biomes[b]] || 0) + 1;
console.log(`columns ${NC}x${NC}, height ${round(hmin)}..${round(hmax)}, land ${(land / (NC * NC) * 100).toFixed(1)}% = ${Math.round(land * 16 / 1e6 * 10) / 10}M studs2`);
console.log('biomes %', Object.fromEntries(Object.entries(counts).map(([k, v]) => [k, +(v / (NC * NC) * 100).toFixed(1)])));
console.log('base', W.SITES.base, 'spawn', W.SITES.spawn, 'temple', W.SITES.temple, 'lookouts', W.LOOKS.length, 'lakes', W.LAKES.length);
