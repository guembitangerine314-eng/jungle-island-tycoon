/* ---------- math helpers ---------- */
const lerp=(a,b,t)=>a+(b-a)*t;
const smooth=(a,b,x)=>{let t=(x-a)/(b-a);t=t<0?0:t>1?1:t;return t*t*(3-2*t);};
function mulberry32(a){return function(){a|=0;a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296;};}
const R=mulberry32(20261215);
const pick=a=>a[(R()*a.length)|0];
function hash2(ix,iz,seed){let h=Math.imul(ix,374761393)+Math.imul(iz,668265263)+Math.imul(seed,1274126177);h=Math.imul(h^(h>>>13),1274126177);h^=h>>>16;return(h>>>0)/4294967296;}
function vnoise(x,z,seed){const ix=Math.floor(x),iz=Math.floor(z),fx=x-ix,fz=z-iz,u=fx*fx*(3-2*fx),v=fz*fz*(3-2*fz);
  const a=hash2(ix,iz,seed),b=hash2(ix+1,iz,seed),c=hash2(ix,iz+1,seed),d=hash2(ix+1,iz+1,seed);return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v;}
function fbm(x,z,seed,oct){let s=0,a=0.5,f=1,n=0;for(let i=0;i<oct;i++){s+=a*vnoise(x*f,z*f,seed+i*17);n+=a;a*=0.5;f*=2.03;}return s/n;}

/* ---------- island layout (x east, z south) ---------- */
const IR=1180;
const VOLC={x:610,z:-570,r:380,h:300,rim:0.84,crater:205};
const PLAT={x:-560,z:-430,r:290,h:74};
const RAMP_ANG=Math.atan2(1,0.3);
const SWAMP_C={x:600,z:480,r:280};
const GRASS_C={x:-520,z:430,r:330};
const BAMB_C={x:450,z:30,r:205};
const HIGH_C={x:30,z:-770,rx:440,rz:235,h:150};
const LAGOON_C={x:-860,z:1010,r:210};
const BAY={x:-1090,z:90,r:390};
const BAYS=[[BAY.x,BAY.z,BAY.r,1.3],[1130,820,300,1.1],[-640,-1150,260,1.0],[1235,-60,230,0.9]];
// three new lands in the widened sea (about +30% land): a savanna in the north-west, wild jungle in the north, a bamboo coast in the east
const NEWLANDS=[{nm:'Savanna',x:-1330,z:-760,r:600,col:'#d8d27a'},{nm:'North Wilds',x:520,z:-1500,r:470,col:'#8fe08a'},{nm:'Bamboo Coast',x:1560,z:340,r:440,col:'#a8d86a'},
  // and three more (another +30%): golden plains in the south-west, a lost coast in the south-east, wild cliffs in the north-east
  {nm:'Southern Plains',x:-1650,z:1420,r:720,col:'#e0d880'},{nm:'Lost Coast',x:1520,z:1600,r:740,col:'#7fd0a0'},{nm:'Storm Cliffs',x:1780,z:-1320,r:700,col:'#b0c0d8'}];
const CAPES=[[120,1210,260,0.5],[-1010,620,240,0.45],[1050,-900,240,0.4],...NEWLANDS.map(L=>[L.x,L.z,L.r,Math.pow(Math.hypot(L.x,L.z)/IR,2.4)+0.5])];
const GRASS_CS=[{x:-520,z:430,r:330},{x:-1330,z:-760,r:330},{x:-1650,z:1420,r:340}],BAMB_CS=[{x:450,z:30,r:205},{x:1560,z:340,r:250},{x:1780,z:-1320,r:230}];
const nearC=(L,x,z)=>{let b=L[0],bd=1e9;for(const c of L){const d=Math.hypot(x-c.x,z-c.z)-c.r;if(d<bd){bd=d;b=c;}}return b;};
const ISLETS=[{x:-1450,z:480,r:95,h:15},{x:1400,z:900,r:115,h:26},{x:-300,z:-1500,r:88,h:17},{x:1500,z:-240,r:80,h:14},{x:330,z:1530,r:90,h:16}];
const LAKES=[{x:-175,z:-255,r:120},{x:200,z:-470,r:44},{x:-430,z:300,r:48}];
const LAKE_C=LAKES[0];
// rivers wander: a straight line from source to sea, pushed sideways by noise plus a slow sine
function makeRiver(sx,sz,tx,tz,seed,amp){const L=Math.hypot(tx-sx,tz-sz),ux=(tx-sx)/L,uz=(tz-sz)/L,n=Math.ceil(L/45);let p=[];
  for(let i=0;i<=n;i++){const t=i/n,s=t*L,off=((fbm(s*0.0036+seed*3.1,seed*1.7,seed,3)-0.5)*2.4*amp+Math.sin(s*0.0125+seed)*amp*0.55)*smooth(0,0.14,t);
    p.push({x:sx+ux*s-uz*off,z:sz+uz*s+ux*off});}
  for(let it=0;it<2;it++){const o=[p[0]];for(let i=0;i<p.length-1;i++){const a=p[i],b=p[i+1];o.push({x:a.x*.75+b.x*.25,z:a.z*.75+b.z*.25},{x:a.x*.25+b.x*.75,z:a.z*.25+b.z*.75});}o.push(p[p.length-1]);p=o;}
  const r={p,w:1,x0:1e9,x1:-1e9,z0:1e9,z1:-1e9};for(const q of p){r.x0=Math.min(r.x0,q.x);r.x1=Math.max(r.x1,q.x);r.z0=Math.min(r.z0,q.z);r.z1=Math.max(r.z1,q.z);}return r;}
const RIVERS=[makeRiver(LAKES[0].x,LAKES[0].z,90,1480,3,105),makeRiver(LAKES[1].x,LAKES[1].z,1400,150,7,95),makeRiver(LAKES[2].x,LAKES[2].z,-930,1120,11,80)];
// The Amazon is water first: one broad main river, and a web of winding tributaries (igarapés) that cut the forest into blocks.
RIVERS[0].w=1.7;
for(const q of[[-700,-80,-1180,160,21,120,1],[330,300,1120,860,23,130,1.15],[-120,-900,-650,-1230,25,90,0.9],[-300,720,-80,1250,27,110,0.85],[760,-150,1260,-60,29,90,0.85],
  [-1330,-760,-2050,-520,31,150,1.2],[-1150,-1050,-900,-1600,33,110,0.9],[520,-1500,330,-2150,35,120,1.1],[1560,340,2180,520,37,110,1],[-1650,1420,-2250,1900,39,170,1.3],[-1500,1150,-1250,2050,41,130,0.9],
  [1520,1600,2150,2050,43,170,1.3],[1350,1300,900,2150,45,150,1],[1780,-1320,2280,-1720,47,140,1.1],[1650,-1050,1300,-1900,49,120,0.9]]){const r=makeRiver(q[0],q[1],q[2],q[3],q[4],q[5]);r.w=q[6];RIVERS.push(r);}
function riverDist(px,pz){let d=1e9;for(const r of RIVERS){const m=125*r.w;if(px<r.x0-m||px>r.x1+m||pz<r.z0-m||pz>r.z1+m)continue;const p=r.p,w=r.w;
    for(let i=0;i<p.length-1;i++){const a=p[i],b=p[i+1],vx=b.x-a.x,vz=b.z-a.z;let t=((px-a.x)*vx+(pz-a.z)*vz)/(vx*vx+vz*vz);t=t<0?0:t>1?1:t;const q=Math.hypot(px-a.x-vx*t,pz-a.z-vz*t)/w;if(q<d)d=q;}}return d;}   // in units of each river's own width
const LOOKS=[];   // lookout hills {x,z,r,h}: bald tops that stand above the canopy
// game trails: thin winding bands where nothing grows, so the forest reads as corridors and walls
function trailAt(x,z){const a=Math.abs(fbm(x*0.0042+7,z*0.0042+61,302,2)-0.5),b=Math.abs(fbm(x*0.0042+57,z*0.0042+11,303,2)-0.5);return a<b?a:b;}
const FLATS=[];   // flattened building sites {x,z,r,h}

/* sample(): the single source of truth for terrain. Fills I. */
const I={h:0,e:0,pf:0,vt:0,lf:0,rf:0,sf:0,isl:0,deep:0,gf:0,bf:0,hf:0,lg:0,mz:0,lk:0};
function sample(X,Z){const x=X/MS,z=Z/MS;   // layout below is written in the original, unstretched coordinates
  const wx=x+(fbm(x*0.0016+11.3,z*0.0016+4.1,5,3)-0.5)*560+(fbm(x*0.0055+3.3,z*0.0055+8.8,6,2)-0.5)*150;
  const wz=z+(fbm(x*0.0016+71.7,z*0.0016+33.9,9,3)-0.5)*560+(fbm(x*0.0055+13.3,z*0.0055+28.8,7,2)-0.5)*150;
  let e=1-Math.pow(Math.hypot(wx,wz)/IR,2.4);
  for(const b of BAYS){const d=Math.hypot(x-b[0],z-b[1]);if(d<b[2])e-=b[3]*smooth(b[2],b[2]*0.22,d);}
  for(const c of CAPES){const d=Math.hypot(x-c[0],z-c[1]);if(d<c[2])e+=c[3]*smooth(c[2],c[2]*0.2,d);}
  let h;
  if(e<0)h=Math.max(-42,e*70);
  else{
    const hills=fbm(x*0.0045+2.2,z*0.0045+9.1,21,4),rid=1-Math.abs(fbm(x*0.0034+30,z*0.0034+12,23,3)-0.5)*2,detail=fbm(x*0.02,z*0.02,33,3);
    const cliff=smooth(0.6,0.74,fbm(x*0.003+50,z*0.003+60,14,2)),land=smooth(0.08,0.34,e);
    h=3.4*smooth(0,0.12,e)+land*(5+Math.pow(hills,1.6)*70+Math.pow(rid,3)*36*hills+(detail-0.5)*9)+cliff*smooth(0.012,0.05,e)*24;
  }
  I.deep=(e>0.3&&fbm(x*0.0026+40,z*0.0026+17,91,2)>0.5)?1:0;
  // highlands: a ridged mountain range
  let hf=0;if(e>0){const d=Math.hypot((x-HIGH_C.x)/HIGH_C.rx,(z-HIGH_C.z)/HIGH_C.rz)+(fbm(x*0.006+1,z*0.006+2,71,2)-0.5)*0.45;
    if(d<1.2){hf=smooth(1.12,0.4,d)*smooth(0,0.15,e);const r2=1-Math.abs(fbm(x*0.0027+9,z*0.0027+4,72,4)-0.5)*2;h+=hf*(34+HIGH_C.h*Math.pow(r2,1.35)*(0.5+0.5*hf));}}
  // plateau: cliffs all round except one walkable ramp
  let pf=0;{const dx=x-PLAT.x,dz=z-PLAT.z,dist=Math.hypot(dx,dz);
    if(dist<PLAT.r+230){let da=Math.abs(Math.atan2(dz,dx)-RAMP_ANG);if(da>Math.PI)da=2*Math.PI-da;
      const ramp=smooth(0.6,0.15,da),w=18+ramp*150,dp=dist+(fbm(x*0.012+3,z*0.012+8,44,2)-0.5)*70*(1-ramp);
      pf=smooth(PLAT.r+w,PLAT.r,dp);if(pf>0)h=lerp(h,14,pf*0.75)+pf*PLAT.h;}}
  // volcano cone + crater
  let vt=0;{const dist=Math.hypot(x-VOLC.x,z-VOLC.z);
    if(dist<VOLC.r+30){const dv=dist+(fbm(x*0.015+5,z*0.015+1,55,2)-0.5)*40*smooth(30,90,dist);
      vt=Math.max(0,1-dv/VOLC.r);
      if(vt>0){h=lerp(h,Math.max(h,2),smooth(0,0.15,vt));h=lerp(h,12,smooth(0,0.5,vt));
        h+=VOLC.h*Math.pow(Math.min(vt,VOLC.rim),1.5);
        if(vt>VOLC.rim)h=lerp(h,VOLC.crater,smooth(VOLC.rim,VOLC.rim+0.06,vt));}}}
  // open grassland
  let gf=0;if(e>0){const GRASS_C=nearC(GRASS_CS,x,z),d=Math.hypot(x-GRASS_C.x,z-GRASS_C.z);
    if(d<GRASS_C.r+60){gf=smooth(GRASS_C.r,GRASS_C.r-100,d+(fbm(x*0.012+4,z*0.012+6,73,2)-0.5)*110)*smooth(0.02,0.14,e)*(1-pf);
      if(gf>0)h=lerp(h,8+fbm(x*0.006+8,z*0.006+3,74,3)*20,gf*0.85);}}
  // bamboo forest
  let bf=0;if(e>0){const BAMB_C=nearC(BAMB_CS,x,z),d=Math.hypot(x-BAMB_C.x,z-BAMB_C.z);if(d<BAMB_C.r+50)bf=smooth(BAMB_C.r,BAMB_C.r-70,d+(fbm(x*0.014+2,z*0.014+7,75,2)-0.5)*80)*smooth(0.05,0.2,e);}
  // swamp
  let sf=0;if(e>0){const dist=Math.hypot(x-SWAMP_C.x,z-SWAMP_C.z);
    if(dist<SWAMP_C.r+40){const ds=dist+(fbm(x*0.015+9,z*0.015+2,77,2)-0.5)*70;
      sf=smooth(SWAMP_C.r,SWAMP_C.r-70,ds)*smooth(0,0.1,e);
      if(sf>0)h=lerp(h,0.55+(fbm(x*0.045,z*0.045,78,2)-0.5)*6,sf);}}
  // Amazon relief: the jungle floor is cut into basins by steep terra-firme ridges. The ridges follow the borders of warped cells,
  // drop away where a "gate" opens a pass, and rise gently out of each pass so their flat crests can be walked for a view.
  let mz=0,lk=0;
  if(e>0.14){const mask=smooth(0.16,0.3,e)*(1-pf)*(1-smooth(0,0.06,vt))*(1-hf)*(1-gf)*(1-sf)*(1-bf*0.6);
    if(mask>0.01){const cs=310,qx=x+(fbm(x*0.004+3,z*0.004+7,201,2)-0.5)*190,qz=z+(fbm(x*0.004+13,z*0.004+27,202,2)-0.5)*190,ci=Math.floor(qx/cs),cj=Math.floor(qz/cs);let f1=1e9,f2=1e9;
      for(let dj=-1;dj<=1;dj++)for(let di=-1;di<=1;di++){const px=(ci+di+0.15+0.7*hash2(ci+di,cj+dj,211))*cs,pz=(cj+dj+0.15+0.7*hash2(ci+di,cj+dj,212))*cs,d=Math.hypot(qx-px,qz-pz);if(d<f1){f2=f1;f1=d;}else if(d<f2)f2=d;}
      const gate=fbm(x*0.0048+40,z*0.0048+9,213,2),wall=smooth(64,24,f2-f1)*smooth(0.4,0.54,gate);
      mz=wall*mask;if(mz>0)h+=mz*(26+40*fbm(x*0.003+5,z*0.003+50,214,2));}}
  for(const L of LOOKS){const d=Math.hypot(x-L.x,z-L.z);if(d<L.r){const f=smooth(L.r,L.r*0.22,d);if(f>lk)lk=f;h+=L.h*f;}}
  // offshore islets
  let isl=0;for(const s of ISLETS){const dist=Math.hypot(x-s.x,z-s.z);
    if(dist<s.r*2.2){const ih=s.h*(1-Math.pow(dist/s.r,2))+(fbm(x*0.05,z*0.05,99,2)-0.5)*3;if(ih>h){h=ih;isl=1;}}}
  // coral lagoon: a shallow shelf ringed by a reef
  let lg=0;{const d=Math.hypot(x-LAGOON_C.x,z-LAGOON_C.z)+(fbm(x*0.012+6,z*0.012+1,81,2)-0.5)*50;
    if(d<LAGOON_C.r+45&&h<-0.8){lg=smooth(LAGOON_C.r,LAGOON_C.r-30,d);const tf=-5+(fbm(x*0.03,z*0.03,82,2)-0.5)*3.4;if(h<tf)h=lerp(h,tf,lg);
      const reef=smooth(LAGOON_C.r+36,LAGOON_C.r+6,d)*smooth(LAGOON_C.r-44,LAGOON_C.r-12,d);if(h<-1)h=lerp(h,-1,reef);}}
  // building sites
  for(const f of FLATS){const dist=Math.hypot(X-f.x,Z-f.z);if(dist<f.r)h=lerp(h,f.h,smooth(f.r,f.r*0.6,dist));}
  // lakes and ponds
  let lf=0;for(let li=0;li<LAKES.length;li++){const L=LAKES[li],dist=Math.hypot(x-L.x,z-L.z);
    if(dist<L.r+110){const dl=dist+(fbm(x*0.02+7,z*0.02+3,66+li,2)-0.5)*(li?18:40),f=smooth(L.r+26,L.r-14,dl);
      h=lerp(h,Math.min(h,5),smooth(L.r+95,L.r+20,dl)*(1-pf)*0.9);h=lerp(h,li?-6:-10,f);if(f>lf)lf=f;}}
  // rivers
  let rf=0;if(e>-0.5){const rd=riverDist(x,z);
    if(rd<118){h=lerp(h,Math.min(h,7),smooth(115,34,rd)*0.9);rf=smooth(34,10,rd);h=lerp(h,Math.min(h,-5.5),rf);
      // flooded forest (igapó): stretches of low bank lie just under water, trees and all
      if(e>0.1&&h>-0.9&&h<11){const fl=smooth(118,62,rd)*smooth(0.55,0.65,fbm(x*0.006+33,z*0.006+71,215,2))*(1-pf)*(1-lk);if(fl>0){h=lerp(h,-0.85+(fbm(x*0.05,z*0.05,216,2)-0.5)*1.9,fl);if(fl>sf)sf=fl;}}}}
  I.mz=mz;I.lk=lk;I.h=h;I.e=e;I.pf=pf;I.vt=vt;I.lf=lf;I.rf=rf;I.sf=sf;I.isl=isl;I.gf=gf;I.bf=bf;I.hf=hf;I.lg=lg;return I;
}
function biomeOf(){const h=I.h;
  if(h<-0.25){if(I.lf>0.4)return LAKE;if(I.rf>0.25&&I.e>0.03)return RIVER;if(I.sf>0.5)return SWAMP;if(I.lg>0.5)return LAGOON;return OCEAN;}
  if(I.isl)return ISLET;
  if(I.vt>0.1&&h>8)return VOLCANO;
  if(I.pf>0.55)return PLATEAU;
  if(I.hf>0.3)return HIGH;
  if(I.sf>0.45)return SWAMP;
  if(I.e<0.13&&h<5)return I.vt>0.02?BLACK:BEACH;
  if(I.gf>0.5)return GRASS;
  if(I.bf>0.5)return BAMBOO;
  return I.deep?DEEP:JUNGLE;
}

/* ---------- forest ponds and lookout hills go wherever there is plain jungle ---------- */
(function(){const ok=(x,z)=>{sample(x,z);return I.e>0.36&&I.pf<0.02&&I.vt<0.005&&I.hf<0.02&&I.lf<0.01&&I.rf<0.01&&I.gf<0.3&&I.sf<0.1&&I.bf<0.3&&I.h>4;};
  const clear=(x,z,m)=>LOOKS.every(o=>Math.hypot(o.x-x,o.z-z)>m)&&LAKES.every(o=>Math.hypot(o.x-x,o.z-z)>m);
  for(const c of[[-260,260],[280,680],[-760,-60],[930,230],[-1250,-560],[560,-1330],[1500,520],[-1480,1560],[1380,1760],[1730,-1130],[40,960],[-930,700],[1000,-700],[-560,-900],[1750,1350],[-1900,1150]])
    if(ok(c[0],c[1])&&clear(c[0],c[1],330))LOOKS.push({x:c[0],z:c[1],r:185+hash2(c[0],c[1],421)*40,h:74+hash2(c[0],c[1],422)*30});
  let n=0;for(let k=0;k<500&&n<16;k++){const x=(hash2(k,1,401)-0.5)*4300,z=(hash2(k,2,402)-0.5)*4300;if(!ok(x,z)||!clear(x,z,270))continue;LAKES.push({x,z,r:24+hash2(k,3,403)*36});n++;}
})();

/* ---------- choose building sites before the grid is baked ---------- */
const SITES={};
(function(){
  // base camp on the south coast
  const d=Math.hypot(0.36,0.93),sx=0.36/d,sz=0.93/d;let r=600;
  for(;r<1650*MS;r+=4){sample(sx*r,sz*r);if(I.e<0.2&&I.h<4.2)break;}
  SITES.spawn={x:sx*(r-34),z:sz*(r-34),dx:sx,dz:sz,g:4.8};
  FLATS.push({x:SITES.spawn.x,z:SITES.spawn.z,r:60,h:4.8});
  SITES.base={x:SITES.spawn.x-15,z:SITES.spawn.z-150,g:4.8};FLATS.push({x:SITES.base.x,z:SITES.base.z,r:225,h:4.8});   // the zoo meadow: wide enough to set the zoo down in many spots
  // bridges
  const br=(ri,f)=>{const p=RIVERS[ri].p,i=Math.max(1,Math.min(p.length-2,Math.round(f*(p.length-1)))),a=p[i-1],c=p[i+1];let tx=c.x-a.x,tz=c.z-a.z;const l=Math.hypot(tx,tz);
    const s={x:p[i].x*MS,z:p[i].z*MS,tx:tx/l,tz:tz/l};FLATS.push({x:s.x,z:s.z,r:84,h:5});return s;};
  SITES.bridges=[br(0,0.27),br(0,0.6),br(1,0.45),br(2,0.5)];
  // temple on the plateau
  const tx=(PLAT.x-10)*MS,tz=(PLAT.z-25)*MS;sample(tx,tz);SITES.temple={x:tx,z:tz,g:Math.round(I.h)};
  FLATS.push({x:tx,z:tz,r:100,h:SITES.temple.g});
})();

/*@BAKE@*/
/* ---------- bake the grid ---------- */
const H=new Float32Array(NV*NV),B=new Uint8Array(NV*NV),E=new Float32Array(NV*NV),RFa=new Float32Array(NV*NV),VTa=new Float32Array(NV*NV),LFa=new Float32Array(NV*NV),MZa=new Float32Array(NV*NV),LKa=new Float32Array(NV*NV);
const CR=new Float32Array(NV*NV),CG=new Float32Array(NV*NV),CB=new Float32Array(NV*NV),SP=new Float32Array(NV*NV*4); // SP = grass, litter, sand, rock
CACHED=await Promise.race([cacheLoad,new Promise(r=>setTimeout(()=>r(null),1500))]);
const TC=CACHED&&CACHED.get(WKEY);
if(TC&&TC.h.length===NV*NV){const c=TC;CSAVE.set(WKEY,TC);H.set(c.h);E.set(c.e);RFa.set(c.rf);VTa.set(c.vt);LFa.set(c.lf);MZa.set(c.mz);LKa.set(c.lk);B.set(c.b);}
else{{const bakeRows=(j0,j1)=>{for(let j=j0;j<j1;j++)for(let i=0;i<NV;i++){const k=j*NV+i;sample(-WORLD+i*CELL,-WORLD+j*CELL);H[k]=I.h;E[k]=I.e;RFa[k]=I.rf;VTa[k]=I.vt;LFa[k]=I.lf;MZa[k]=I.mz;LKa[k]=I.lk;B[k]=biomeOf();}};
  // shared out in bands of rows across the helper threads; a band that fails is baked here
  // this thread bakes its own share (the first rows) while the helpers do the rest
  if(POOL){const mine=Math.floor(NV/(POOL.n+1)),nb=POOL.n*3,step=Math.ceil((NV-mine)/nb),jobs=[];for(let j0=mine;j0<NV;j0+=step){const j1=Math.min(NV,j0+step);
      jobs.push(POOL.run({t:'terr',j0,j1}).then(r=>{const o=r.o,at=j0*NV;H.set(o.h,at);E.set(o.e,at);RFa.set(o.rf,at);VTa.set(o.vt,at);LFa.set(o.lf,at);MZa.set(o.mz,at);LKa.set(o.lk,at);B.set(o.b,at);},()=>bakeRows(j0,j1)));}
    bakeRows(0,mine);await Promise.all(jobs);}
  else bakeRows(0,NV);}
  CSAVE.set(WKEY,{h:H,e:E,rf:RFa,vt:VTa,lf:LFa,mz:MZa,lk:LKa,b:B});}
// from here on everything else reads the layout in real (stretched) coordinates
for(const o of[VOLC,PLAT,SWAMP_C,GRASS_C,BAMB_C,HIGH_C,LAGOON_C,BAY,...ISLETS,...LAKES])for(const k of['x','z','r','rx','rz'])if(k in o)o[k]*=MS;
function getHeight(x,z){let gx=(x+WORLD)/CELL,gz=(z+WORLD)/CELL;
  if(gx<0)gx=0;else if(gx>N-0.001)gx=N-0.001;if(gz<0)gz=0;else if(gz>N-0.001)gz=N-0.001;
  const i=gx|0,j=gz|0,fx=gx-i,fz=gz-j,k=j*NV+i,a=H[k],b=H[k+1],c=H[k+NV],d=H[k+NV+1];
  return(fx+fz<=1)?a+(b-a)*fx+(c-a)*fz:d+(c-d)*(1-fx)+(b-d)*(1-fz);}
function nearIdx(x,z){let i=Math.round((x+WORLD)/CELL),j=Math.round((z+WORLD)/CELL);i=i<0?0:i>N?N:i;j=j<0?0:j>N?N:j;return j*NV+i;}
function slopeAt(x,z){return Math.hypot(getHeight(x+3,z)-getHeight(x-3,z),getHeight(x,z+3)-getHeight(x,z-3))/6;}

/* ---------- terrain colours + ground-texture weights ---------- */
const rgb=hex=>[(hex>>16&255)/255,(hex>>8&255)/255,(hex&255)/255];
const mix3=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t];
const T={sand:rgb(0xb5a37a),wet:rgb(0x8f8060),floor:rgb(0x1a3a4c),j1:rgb(0x55803a),j2:rgb(0x446e30),d1:rgb(0x526838),d2:rgb(0x465c33),
  p1:rgb(0x7a964a),p2:rgb(0x66863e),s1:rgb(0x5a6436),s2:rgb(0x48502c),mud:rgb(0x7a6444),rock:rgb(0x7a7368),basalt:rgb(0x3f3a37),ember:rgb(0x4c2c22),pit:rgb(0x2a1512),isl:rgb(0x709c48),lakebed:rgb(0x2a4a40),
  g1:rgb(0x97964c),g2:rgb(0x80883f),b1:rgb(0x5f7e3c),b2:rgb(0x516e35),h1:rgb(0x4a683e),h2:rgb(0x3e5838),black:rgb(0x3b3836),reef:rgb(0xcbbd94)};
for(let j=0;j<NV;j++)for(let i=0;i<NV;i++){const k=j*NV+i,h=H[k],b=B[k],x=-WORLD+i*CELL,z=-WORLD+j*CELL;
  const n=vnoise(x*0.05,z*0.05,123),n2=fbm(x*0.011,z*0.011,321,2);
  const i0=i>0?i-1:i,i1=i<N?i+1:i,j0=j>0?j-1:j,j1=j<N?j+1:j;
  const sl=Math.hypot(H[j*NV+i1]-H[j*NV+i0],H[j1*NV+i]-H[j0*NV+i])/(2*CELL);
  let c,sg=0,sl2=0,ss=0,sr=0;
  if(h<-0.25){ss=1;c=mix3(T.wet,T.floor,smooth(0,26,-h));
    if(b===LAKE){c=mix3(c,T.lakebed,0.5);sl2=1;ss=0.35;}else if(b===RIVER){c=mix3(c,T.mud,0.35);sl2=1;ss=0.35;}else if(b===SWAMP){c=mix3(T.s2,T.mud,0.4);sl2=1;ss=0.35;}
    else if(b===LAGOON)c=mix3(T.reef,T.wet,smooth(2,10,-h));
    else if(VTa[k]>0.02)c=mix3(T.black,T.floor,smooth(0,20,-h));}
  else{
    const jung=mix3(T.j1,T.j2,n2);
    switch(b){
      case BEACH:c=mix3(T.wet,T.sand,smooth(0,1.4,h));ss=1;break;
      case BLACK:c=mix3(T.basalt,T.black,smooth(0,1.4,h));ss=1;break;
      case ISLET:if(h<3.2){c=mix3(T.wet,T.sand,smooth(0,1.4,h));ss=1;}else{c=T.isl;sg=1;}break;
      case DEEP:c=mix3(T.d1,T.d2,n2);sl2=0.7;sg=0.3;break;
      case PLATEAU:c=mix3(T.p1,T.p2,n2);sg=1;break;
      case SWAMP:c=mix3(T.s1,T.s2,n);sl2=0.7;sg=0.3;break;
      case GRASS:c=mix3(T.g1,T.g2,n2);sg=1;break;
      case BAMBOO:c=mix3(T.b1,T.b2,n2);sl2=0.65;sg=0.35;break;
      case HIGH:{const rk=smooth(150,205,h);c=mix3(mix3(T.h1,T.h2,n2),T.rock,rk);sg=0.55*(1-rk);sl2=0.45*(1-rk);sr=rk;break;}
      case VOLCANO:{const vt=VTa[k],rk=smooth(0.2,0.42,vt);c=mix3(jung,T.basalt,smooth(0.16,0.42,vt));c=mix3(c,T.ember,smooth(0.7,0.84,vt));if(vt>VOLC.rim)c=mix3(c,T.pit,smooth(VOLC.rim,VOLC.rim+0.05,vt));sr=rk;sg=(1-rk)*0.75;sl2=(1-rk)*0.25;break;}
      default:c=jung;sg=0.72;sl2=0.28;
    }
    if((RFa[k]>0.04||LFa[k]>0.04)&&h<2.6&&b!==BEACH&&b!==BLACK){c=mix3(c,T.mud,0.7);sl2=1;sg*=0.3;}
    if((b===JUNGLE||b===DEEP)&&sl<0.9){const tr=trailAt(x,z);if(tr<0.022){const q=smooth(0.022,0.011,tr)*0.62;c=mix3(c,T.mud,q);sl2=Math.max(sl2,q*1.4);sg*=1-q;}}   // trodden earth along the game trails
    if(LKa[k]>0.45&&b!==BEACH){const q=smooth(0.45,0.8,LKa[k]);c=mix3(c,mix3(T.g1,T.rock,0.35),q);sg=Math.max(sg,q);}
    if(sl>0.8&&h>2&&b!==VOLCANO)c=mix3(c,T.rock,smooth(0.8,1.25,sl));
    if(h>1.5){const rk=smooth(0.72,1.15,sl);sg*=1-rk;sl2*=1-rk;ss*=1-rk;sr=Math.max(sr,rk);}
  }
  const f=0.93+0.14*n;CR[k]=c[0]*f;CG[k]=c[1]*f;CB[k]=c[2]*f;SP[k*4]=sg;SP[k*4+1]=sl2;SP[k*4+2]=ss;SP[k*4+3]=sr;}
function shadeGround(x,z,rad,f){const i0=Math.max(0,Math.ceil((x-rad+WORLD)/CELL)),i1=Math.min(N,Math.floor((x+rad+WORLD)/CELL)),j0=Math.max(0,Math.ceil((z-rad+WORLD)/CELL)),j1=Math.min(N,Math.floor((z+rad+WORLD)/CELL));
  for(let j=j0;j<=j1;j++)for(let i=i0;i<=i1;i++){const k=j*NV+i;if(H[k]<0)continue;CR[k]*=f;CG[k]*=f;CB[k]*=f;SP[k*4+1]+=(1-f)*2.2;}}

