/* =====================================================================
   the player's zoo. Built once on the cleared ground inland of the camp. Inside its walls: the plant deck
   (12 beds under a thatched pavilion), the tree grove (8 plots) and the animal enclosure.
   A plant placed on a bed pays its value every 5 seconds. Plants are carried overhead.
   ===================================================================== */
// BASE is the whole zoo. x,z = its centre; ZW,ZD = half its width and depth inside the walls.
// Three sections: the plant deck (west, centred on px,pz), the tree grove (north-west) and the animal enclosure (east).
const BASE={x:SITES.base.x,z:SITES.base.z,g:4.8,HW:23,HD:19,ZW:62,ZD:40,built:false,t:-1,plots:[]};BASE.D=BASE.g+1.8;BASE.px=BASE.x-32;BASE.pz=BASE.z-6;BASE.sx=BASE.x;BASE.sz=BASE.z+BASE.ZD+20;
const PLANT_N=12,PLOT_N=12,plotSp=new Array(PLOT_N).fill(-1),plotT=new Array(PLOT_N).fill(0),found={},GROW_MS=180000;let growTick=0;
const growth=i=>Math.min(1,(Date.now()-plotT[i])/GROW_MS);let held=-1,holdT=0,bDirty=true,incomeT=0,hShown=false,tapT=0;
// the zoo holds only what you gather: 12 plant beds (plants and fish) and the animal pasture. No tree grove.
for(let r=0;r<3;r++)for(let c=0;c<4;c++)BASE.plots.push({x:BASE.x-50+c*12,z:BASE.z-21+r*15,tree:false});
const bLayer=DynLayer({wood:1900,slab:100,thatch:24,rock:700,stem:2000,box:2200,cyl:1300,sph:1500,cone:1500,card:1300,strip:600,gcard:400,glow:520,aura:1500});
const hLayer=DynLayer({box:60,cyl:400,sph:500,cone:300,stem:60,rock:40,card:160,strip:300,gcard:200,glow:120,aura:8});
thatchMat.side=THREE.DoubleSide;

const ZOO_SIGNS=[];
/* =====================================================================
   the zoo, laid out like a Grow a Garden plot: one clean lawn inside a low wooden fence, a sand path up the
   middle and across, a soil field with 12 beds (Plants), round soil rings for saplings (Trees), a fenced
   pasture with a pond and a red barn (Animals), and a striped shop stall by the entrance.
   Every part: [build order 0-1, kind, x, y, z, sx, sy, sz, colour, ry, rx, rz, brightness, tile].
   ===================================================================== */
const BP=(function(){const B=BASE,X=B.x,Z=B.z,g=B.g,ZW=B.ZW,ZD=B.ZD,out=[],solids=[],q=mulberry32(4242);
  const A=(o,kind,x,y,z,sx,sy,sz,hex,ry,rx,rz,f,tile)=>out.push([o,kind,X+x,y,Z+z,sx,sy,sz,hex,ry||0,rx||0,rz||0,f===undefined?1:f,tile]);
  const S=(x,z,r)=>solids.push([X+x,Z+z,r]);
  const sign=(o,text,x,y,z,w,ry,cols)=>ZOO_SIGNS.push({o,text,x:X+x,y,z:Z+z,w,ry:ry||0,cols:cols||['#fff6c4','#ffb22a']});
  const GRASS=0x67c94a,GRASS2=0x5cbd42,SOIL=0x7a4a26,SOIL2=0x5e381c,PATH=0xe3d2a2,FENCE=0xe0ad6c,FENCE2=0xc48a4e,WHITE=0xf4efe4;
  // lawn, path, and a trim board round the edge
  A(0,'box',0,g+0.12,0,ZW*2,0.3,ZD*2,GRASS);
  for(let i=0;i<14;i++)A(0.02,'box',-ZW+5+i*(ZW*2-10)/13,g+0.29,0,(ZW*2-10)/13*0.5,0.02,ZD*2-4,GRASS2);   // mowing stripes
  A(0.1,'box',0,g+0.32,2,8,0.3,ZD*2-4,PATH);A(0.12,'box',0,g+0.26,-1,ZW*2-4,0.3,6,PATH);A(0.12,'box',0,g+0.34,ZD+6,8,0.3,12,PATH);
  // fence: posts every 3.2, two rails, a gap for the entrance
  const fence=(o0,x0,z0,x1,z1,h,cut)=>{const L=Math.hypot(x1-x0,z1-z0),n=Math.max(1,Math.round(L/3.2)),ax=z0===z1;
    for(let i=0;i<=n;i++){const x=lerp(x0,x1,i/n),z=lerp(z0,z1,i/n);if(cut&&cut(x,z))continue;A(o0+i/n*0.15,'wood',x,g+h/2,z,0.55,h,0.55,FENCE2);A(o0+i/n*0.15,'wood',x,g+h+0.12,z,0.75,0.24,0.75,FENCE);}
    for(let i=0;i<n;i++){const xa=lerp(x0,x1,i/n),za=lerp(z0,z1,i/n),xb=lerp(x0,x1,(i+1)/n),zb=lerp(z0,z1,(i+1)/n);if(cut&&(cut(xa,za)||cut(xb,zb)))continue;
      for(const y of[h*0.38,h*0.8])A(o0+0.05+i/n*0.15,'wood',(xa+xb)/2,g+y,(za+zb)/2,ax?L/n:0.3,0.32,ax?0.3:L/n,FENCE);}};
  const gate=(x,z)=>Math.abs(x)<5&&z>0;
  fence(0.2,-ZW,ZD,ZW,ZD,3,gate);fence(0.22,ZW,ZD,ZW,-ZD,3);fence(0.24,ZW,-ZD,-ZW,-ZD,3);fence(0.26,-ZW,-ZD,-ZW,ZD,3);
  // entrance: two posts and a hanging name board
  for(const s of[-1,1]){A(0.85,'wood',s*5.4,g+4,ZD,0.9,8,0.9,FENCE2);A(0.86,'wood',s*5.4,g+8.2,ZD,1.2,0.4,1.2,FENCE);}A(0.87,'wood',0,g+7.6,ZD,12,0.6,0.7,FENCE2);
  A(0.88,'wood',0,g+5.9,ZD,9,2.6,0.4,0x7a4e28);A(0.89,'wood',0,g+5.9,ZD+0.2,8.4,2.1,0.1,0xd8a868);for(const s of[-1,1])A(0.88,'box',s*3.6,g+7,ZD,0.08,0.9,0.08,0x3a2c20);
  sign(0.9,'YOUR ZOO',0,g+5.9,ZD+0.3,8.2,0,['#fff6c4','#ffb22a']);
  for(const s of[-1,1])for(let k=0;k<3;k++){const x=s*(8+k*3.2),z=ZD+2.5;for(let j=0;j<3;j++)A(0.9,'card',x+(q()-0.5)*1.6,g+0.3,z+(q()-0.5)*1.4,1.9,1.7,1,0xffffff,q()*6.28,(q()-0.5)*0.3,0,1,5);}

  // ---- PLANTS: a soil field with 12 raised beds ----
  const PF={x0:-ZW+6,x1:-8,z0:-ZD+6,z1:ZD-18};
  A(0.35,'box',(PF.x0+PF.x1)/2,g+0.36,(PF.z0+PF.z1)/2,PF.x1-PF.x0,0.32,PF.z1-PF.z0,SOIL);
  for(let z=PF.z0+1.5;z<PF.z1;z+=3)A(0.37,'box',(PF.x0+PF.x1)/2,g+0.53,z,PF.x1-PF.x0-1,0.04,0.5,SOIL2);
  fence(0.4,PF.x0-1.5,PF.z0-1.5,PF.x1+1.5,PF.z0-1.5,1.4);fence(0.4,PF.x0-1.5,PF.z0-1.5,PF.x0-1.5,PF.z1+1.5,1.4);fence(0.4,PF.x0-1.5,PF.z1+1.5,PF.x1+1.5,PF.z1+1.5,1.4,(x,z)=>Math.abs(x-(PF.x1-4))<3);
  fence(0.42,PF.x1+1.5,PF.z0-1.5,PF.x1+1.5,PF.z1+1.5,1.4,(x,z)=>Math.abs(z-(PF.z0+PF.z1)/2)<3);
  for(const pl of B.plots)if(!pl.tree){const x=pl.x-X,z=pl.z-Z,o=0.5+((x-PF.x0)/(PF.x1-PF.x0))*0.15;A(o,'box',x,g+0.65,z,10.4,0.5,7.2,SOIL2);A(o+0.01,'box',x,g+0.92,z,9.6,0.1,6.4,0x6a4022);
    for(const s of[-1,1]){A(o+0.02,'wood',x,g+0.75,z+s*3.75,11,0.7,0.35,FENCE2);A(o+0.02,'wood',x+s*5.35,g+0.75,z,0.35,0.7,7.8,FENCE2);}}
  sign(0.6,'PLANTS',PF.x1-4,g+3.4,PF.z1+2.2,5.2,0,['#ffe8f4','#ff6fb5']);A(0.58,'wood',PF.x1-4,g+1.4,PF.z1+2,0.4,2.8,0.4,FENCE2);A(0.59,'wood',PF.x1-4,g+3.4,PF.z1+2,5.6,1.6,0.3,0x7a4e28);

  // ---- ANIMALS: a fenced pasture with a pond and a barn ----
  const PX0=8,PX1=ZW-6,PZ0=-ZD+6,PZ1=ZD-18;
  A(0.4,'box',(PX0+PX1)/2,g+0.33,(PZ0+PZ1)/2,PX1-PX0,0.3,PZ1-PZ0,0x77d454);
  fence(0.45,PX0,PZ0,PX1,PZ0,2.4);fence(0.46,PX1,PZ0,PX1,PZ1,2.4);fence(0.47,PX1,PZ1,PX0,PZ1,2.4);fence(0.48,PX0,PZ1,PX0,PZ0,2.4,(x,z)=>Math.abs(z)<4);
  const QX=PX1-16,QZ=PZ0+15,QW=12,QD=11;
  A(0.5,'box',QX,g+0.34,QZ,QW*2+3,0.3,QD*2+3,0xe8d6a0);A(0.52,'box',QX,g+0.42,QZ,QW*2,0.3,QD*2,0x3ab0e8,0,0,0,1.15);A(0.53,'box',QX,g+0.5,QZ,QW*2-3,0.1,QD*2-3,0x7fd6f8);A(0.54,'aura',QX,g+0.62,QZ,QW*1.6,1,4,0x8fe0ff);
  for(let k=0;k<6;k++)A(0.55,'card',QX-QW+2+k*4,g+0.4,QZ+QD+0.6,2.6,4,1,0xffffff,q()*6.28,0,0,0.95,6);
  // red barn
  const BX=PX1-10,BZ=PZ1-11;A(0.6,'box',BX,g+3.6,BZ,12,6.6,9,0xc8322a);A(0.62,'box',BX,g+3.6,BZ+4.56,4.4,5.2,0.12,WHITE);A(0.63,'box',BX,g+3.6,BZ+4.6,3.8,4.6,0.1,0x9a2418);
  for(const s of[-1,1])A(0.63,'box',BX,g+3.6,BZ+4.64,0.25,4.6*1.15,0.06,WHITE,0,0,s*0.68);
  for(const s of[-1,1]){A(0.66,'wood',BX+s*3.25,g+8.7,BZ,7.2,0.5,10.4,0x5a2a22,0,0,s*-0.62);A(0.67,'box',BX+s*6.05,g+3.6,BZ,0.12,6.6,9.1,WHITE);}
  A(0.68,'box',BX,g+11,BZ,0.6,0.6,10.5,0x3a1a14);A(0.66,'box',BX,g+0.6,BZ+4.9,13,0.2,0.2,WHITE);S(BX-4,BZ,4);S(BX+4,BZ,4);
  A(0.7,'wood',BX-9,g+0.9,BZ+2,1.6,1.2,5,0x8a5c34);A(0.71,'box',BX-9,g+1.52,BZ+2,1.2,0.1,4.4,0xe8c060);
  sign(0.72,'ANIMALS',PX0-0.4,g+3.6,0,6.4,-Math.PI/2,['#ffe2b8','#ff8a3a']);A(0.7,'wood',PX0-0.3,g+1.5,-4.5,0.5,3.6,0.5,FENCE2);A(0.7,'wood',PX0-0.3,g+1.5,4.5,0.5,3.6,0.5,FENCE2);A(0.71,'wood',PX0-0.25,g+3.6,0,0.3,1.7,7,0x7a4e28);
  // a few round shade trees on the lawn, kept to the edges
  const pA=o=>(kind,x,y,z,sx,sy,sz,hex,ry,rx,rz,f,tile)=>out.push([o,kind,x,y,z,sx,sy,sz,hex,ry||0,rx||0,rz||0,f===undefined?1:f,tile]);
  for(const t of[[PX0+8,PZ1-8],[PX0+18,PZ0+30]])drawTree(pA(0.7),X+t[0],g+0.3,Z+t[1],1,6100+t[0],1.4,true);

  // ---- the shop stall by the entrance: counter, striped awning, sign ----
  const SX=22,SZ=ZD-13;A(0.8,'wood',SX,g+1.5,SZ,10,2.4,3.2,0xb87a46);A(0.81,'wood',SX,g+2.8,SZ+0.2,10.6,0.3,3.8,0xe0ad6c);
  for(const a of[-1,1])for(const b of[-1,1])A(0.8,'wood',SX+a*4.7,g+3.3,SZ+b*1.6,0.4,6.6,0.4,0x8a5c34);
  for(let k=0;k<8;k++)A(0.84,'box',SX-4.4+k*1.26,g+6.9,SZ+0.6,1.26,0.25,5,k%2?WHITE:0xe8483f,0,-0.32);
  for(let k=0;k<8;k++)A(0.85,'box',SX-4.4+k*1.26,g+6.2,SZ+3.1,1.26,0.9,0.12,k%2?WHITE:0xe8483f);
  A(0.86,'wood',SX,g+9,SZ-1,8,1.9,0.3,0x7a4e28);sign(0.88,'SHOP',SX,g+9,SZ-0.75,6.4,0,['#fff6c4','#ffb22a']);
  for(let k=0;k<5;k++){const c=[0xe8483f,0xffc93a,0x6ad15a,0x3fb5e8,0xc77dff][k];A(0.9,'box',SX-3.6+k*1.8,g+3.35,SZ+0.6,1.2,0.9,1.2,c);A(0.9,'aura',SX-3.6+k*1.8,g+3.4,SZ+0.6,2,2,1,c);}
  S(SX-3,SZ,2.2);S(SX+3,SZ,2.2);
  B.shop={x:X+SX,z:Z+SZ+3};
  B.pen={x0:X+PX0,x1:X+PX1,z0:Z+PZ0,z1:Z+PZ1,qx:X+QX,qz:Z+QZ,qw:QW,qd:QD};
  return{parts:out,solids};})();

/* the painted name boards are real meshes (canvas text), not instances */
function signTex(txt,cols){const W=1024,H=256,c=document.createElement('canvas');c.width=W;c.height=H;const x=c.getContext('2d'),t=new THREE.CanvasTexture(c);t.encoding=THREE.sRGBEncoding;t.anisotropy=4;
  const draw=()=>{x.clearRect(0,0,W,H);let fs=H*0.66;x.font='400 '+fs+'px "Lilita One","Arial Black",sans-serif';const w=x.measureText(txt).width;if(w>W*0.92){fs*=W*0.92/w;x.font='400 '+fs+'px "Lilita One","Arial Black",sans-serif';}
    x.textAlign='center';x.textBaseline='middle';x.lineJoin='round';x.lineWidth=fs*0.16;x.strokeStyle='#241204';x.strokeText(txt,W/2,H*0.54);
    const gr=x.createLinearGradient(0,H*0.5-fs*0.4,0,H*0.5+fs*0.4);gr.addColorStop(0,cols[0]);gr.addColorStop(1,cols[1]);x.fillStyle=gr;x.fillText(txt,W/2,H*0.54);t.needsUpdate=true;};
  draw();if(document.fonts&&document.fonts.ready)document.fonts.ready.then(draw);return t;}
let ZOO_MADE=false;
function zooExtras(prog,built){
  if(!ZOO_MADE){ZOO_MADE=true;for(const z of ZOO_SIGNS){z.mesh=new THREE.Mesh(new THREE.PlaneGeometry(z.w,z.w/4),new THREE.MeshBasicMaterial({map:signTex(z.text,z.cols),transparent:true,alphaTest:0.04}));z.mesh.position.set(z.x,z.y,z.z);z.mesh.rotation.y=z.ry;scene.add(z.mesh);}}
  for(const z of ZOO_SIGNS){const k=built?1:backOut((prog-z.o-0.05)/0.2);z.mesh.visible=k>0.01;z.mesh.scale.setScalar(Math.max(0.01,k));}}

/* walkable deck, steps, and everything that should stop you */
function baseSolid(){PEN.on=true;for(const s of BP.solids)addCollider(s[0],s[1],s[2]);}

// how tall and how wide a species' model is, measured once from its own draw calls, so a bed can show it as large as fits
// zoo display size by rarity: every tier up is drawn a step bigger (no glow at the zoo, size shows the rank)
const ZSZ=[1,1.12,1.26,1.42,1.6,1.8,2.03,2.3];
function zooK(s){const e=plantExt(s);return Math.max(1.2,Math.min(6,6.4/e.t,3.9/e.r))*ZSZ[SPECIES[s].rar];}
const PEXT={};function plantExt(i){if(!PEXT[i]){let r=0.3,t=0.3;SPECIES[i].draw((kind,x,y,z,sx,sy,sz)=>{r=Math.max(r,Math.hypot(x,z)+Math.max(sx,sz)*0.5);t=Math.max(t,y+sy*0.8);},0,0,0,mulberry32(5));PEXT[i]={r,t};}return PEXT[i];}
function drawScaled(put,sp,ax,ay,az,k,seed){sp.draw((kind,x,y,z,sx,sy,sz,...r)=>put(kind,ax+(x-ax)*k,ay+(y-ay)*k,az+(z-az)*k,sx*k,sy*k,sz*k,...r),ax,ay,az,mulberry32(seed));}
const backOut=x=>{x=x<0?0:x>1?1:x;const c=1.70158;return 1+(c+1)*Math.pow(x-1,3)+c*Math.pow(x-1,2);};
const GILD={0xe0ad6c:0xffd640,0xc48a4e:0xe8ab1c,0xe3d2a2:0xf3efe6};
function bRebuild(){const B=BASE,p=bLayer.put,g=B.g;bLayer.begin();
  if(!B.built&&B.t<0){if(ZP.on)zooGhost(p);}
  else{const prog=B.built?9:B.t*1.25;
    const gl=passOn('gild')&&!META.gildOff;for(const a of BP.parts){let k=1;if(prog<2){k=backOut((prog-a[0])/0.2);if(k<=0.001)continue;}const G=gl&&GILD[a[8]];p(G?'box':a[1],a[2],a[3],a[4],a[5]*k,a[6]*k,a[7]*k,G||a[8],a[9],a[10],a[11],G?1.12:a[12],G?undefined:a[13]);}
    if(!B.built){const q=mulberry32(11);for(let i=0;i<120;i++)p('aura',B.x+(q()-0.5)*B.ZW*2.1,g+q()*8,B.z+(q()-0.5)*B.ZD*2.1,1+q()*0.8,9+q()*10,3,i%3?0xffe9a8:0xffffff);p('aura',B.x,g+0.5,B.z,180,1,4,0xffcf5a);}
    else for(let i=0;i<PLOT_N;i++){const s=plotSp[i],pl=B.plots[i];if(s<0&&!plotOpen(i)){const y=pl.tree?g+0.8:g+1.1;if(pl.tree){p('cyl',pl.x,y,pl.z,3.5,0.25,3.5,0x4a3a2a);}else{for(let k=0;k<4;k++)p('wood',pl.x,y,pl.z-2.4+k*1.6,10,0.28,1.4,k%2?0x6a4a2c:0x5a3e24);}
        p('aura',pl.x,y+0.2,pl.z,pl.tree?7:9,1,4,0xffc83a);continue;}
      if(s<0){if(pl.tree&&held===ITEM.SAP)p('aura',pl.x,g+0.4,pl.z,8,1,4,0x7dffb0);continue;}const sp=SPECIES[s],y=pl.tree?g+0.55:g+0.95;
      if(sp.sapling){drawTree(p,pl.x,y,pl.z,growth(i),700+i,1.5);continue;}
      if(sp.fish){const T=Math.min(1.6,ZSZ[sp.rar]);p('cyl',pl.x,y+0.55,pl.z,2.5*T,1.1,2.5*T,0x7a5230);p('cyl',pl.x,y+1.02,pl.z,2.3*T,0.2,2.3*T,0x3fa8e0);p('cyl',pl.x,y+0.3,pl.z,2.56*T,0.16,2.56*T,0x3a3a3c);p('cyl',pl.x,y+0.85,pl.z,2.56*T,0.16,2.56*T,0x3a3a3c);
        const k=Math.min(2.4,3.6/sp.len)*ZSZ[sp.rar];drawScaled(p,sp,pl.x,y+1.2,pl.z,k,300+i*7+s);continue;}
      {const mu=plotMu[i]|0;drawScaled(mutPut(p,mu),sp,pl.x,y,pl.z,zooK(s),300+i*7+s);if(mu){const hh=plantExt(s).t*zooK(s);p('aura',pl.x,y+hh*0.5,pl.z,hh+3,hh+3,1,MUT[mu].glow);p('aura',pl.x,y+0.2,pl.z,9,1,4,MUT[mu].glow);}}}
    }
  bLayer.end();zooExtras(B.built?9:B.t*1.25,B.built);}

/* ---------- placing the zoo: every visit starts with your zoo in your hands. A ghost of it stands in front of you,
   green where it fits (flat open meadow), red where it does not; Place sets it down there. ---------- */
const ZP={on:true,x:BASE.x,z:BASE.z,ok:null,owned:false},zooBan=document.getElementById('zooBan');
function zooShift(dx,dz,dy){dy=dy||0;if(!dx&&!dz&&!dy)return;const B=BASE;B.g+=dy;B.D+=dy;B.x+=dx;B.z+=dz;B.px+=dx;B.pz+=dz;B.sx+=dx;B.sz+=dz;
  for(const p of B.plots){p.x+=dx;p.z+=dz;}B.shop.x+=dx;B.shop.z+=dz;for(const k of['x0','x1','qx'])B.pen[k]+=dx;for(const k of['z0','z1','qz'])B.pen[k]+=dz;
  for(const a of BP.parts){a[2]+=dx;a[3]+=dy;a[4]+=dz;}for(const q of BP.solids){q[0]+=dx;q[1]+=dz;}
  for(const z of ZOO_SIGNS){z.x+=dx;z.y+=dy;z.z+=dz;if(z.mesh){z.mesh.position.x+=dx;z.mesh.position.y+=dy;z.mesh.position.z+=dz;}}
  const L=LANDMARKS.find(l=>l.name==='Your Zoo');if(L){L.x+=dx;L.z+=dz;}
  PEN.x0=B.pen.x0;PEN.x1=B.pen.x1;PEN.z0=B.pen.z0;PEN.z1=B.pen.z1;PEN.parts=null;for(const a of PEN.list){a.x+=dx;a.z+=dz;a.tx+=dx;a.tz+=dz;}}
// the zoo can go almost anywhere, water included: not on the camp, and not where the ground is too steep
function zooFits(cx,cz){const B=BASE,sp=SITES.spawn;if(Math.abs(sp.x-cx)<B.ZW+22&&sp.z-cz>-B.ZD-22&&sp.z-cz<B.ZD+44)return false;if(Math.abs(cx)>WORLD-B.ZW-60||Math.abs(cz)>WORLD-B.ZD-60)return false;
  // over water is allowed: the zoo is raised on its own patch of land. Sea floor counts as water level for the steepness test.
  let mn=1e9,mx=-1e9,sum=0;for(let i=0;i<=12;i++)for(let j=0;j<=12;j++){const h=Math.max(0,getHeight(cx-B.ZW-3+i*(B.ZW*2+6)/12,cz-B.ZD-3+j*(B.ZD*2+20)/12));if(h<mn)mn=h;if(h>mx)mx=h;sum+=h;}
  if(mx-mn>26)return false;ZP.g=Math.max(1.6,Math.round(sum/169*10)/10);return true;}
// set the zoo down: level the ground under it (blending out over 30 studs) and clear every tree, rock and plant in the way
function zooClear(cx,cz,g){const B=BASE,x0=cx-B.ZW-4,x1=cx+B.ZW+4,z0=cz-B.ZD-4,z1=cz+B.ZD+16,M=30,pa=terrain.children[0].geometry.attributes.position;
  for(let j=Math.max(0,Math.floor((z0-M+WORLD)/CELL));j<=Math.min(N,Math.ceil((z1+M+WORLD)/CELL));j++)for(let i=Math.max(0,Math.floor((x0-M+WORLD)/CELL));i<=Math.min(N,Math.ceil((x1+M+WORLD)/CELL));i++){
    const x=-WORLD+i*CELL,z=-WORLD+j*CELL,d=Math.hypot(Math.max(0,x0-x,x-x1),Math.max(0,z0-z,z-z1));if(d>=M)continue;const k=j*NV+i;H[k]=lerp(g,H[k],smooth(0,M,d));pa.array[k*3+1]=H[k];}
  pa.needsUpdate=true;
  const X0=x0-8,X1=x1+8,Z0=z0-8,Z1=z1+8,inR=(x,z)=>x>X0&&x<X1&&z>Z0&&z<Z1;ZR={x0:X0,x1:X1,z0:Z0,z1:Z1};
  for(const c of chunks){if(!c.m||c.cx+CHS/2<X0-40||c.cx-CHS/2>X1+40||c.cz+CHS/2<Z0-40||c.cz-CHS/2>Z1+40)continue;
    for(const kind in c.m){const im=c.m[kind],a=im.instanceMatrix.array;let hit=false;for(let o=0;o<a.length;o+=16)if(inR(a[o+12]+c.cx,a[o+14]+c.cz)){for(let q=0;q<12;q++)a[o+q]=0;a[o+13]=-999;hit=true;}if(hit)im.instanceMatrix.needsUpdate=true;}}
  const strip=(grid,n)=>{for(const[k,a]of grid){let w=0;for(let o=0;o<a.length;o+=n){if(inR(a[o],a[o+1]))continue;for(let q=0;q<n;q++)a[w++]=a[o+q];}a.length=w;}};strip(colGrid,3);strip(camGrid,4);
  for(const[k,a]of TGRID){for(let q=a.length-1;q>=0;q--)if(inR(a[q].x,a[q].z))a.splice(q,1);}
  for(let q=GSP.length-1;q>=0;q--)if(inR(GSP[q].x,GSP[q].z)){const s=GSP[q];gUnlist(s);gRespawn();}gDirty=true;}
function zooAim(){const B=BASE,fx=Math.sin(P.face),fz=Math.cos(P.face),d=Math.abs(fx)*(B.ZW+30)+Math.abs(fz)*(B.ZD+30),x=Math.round(P.x+fx*d),z=Math.round(P.z+fz*d);
  if(x!==ZP.x||z!==ZP.z||ZP.ok===null){ZP.x=x;ZP.z=z;ZP.ok=zooFits(x,z);bDirty=true;}}
function zooGhost(p){const B=BASE,col=ZP.ok?0x3ce87a:0xff4a4a,rail=ZP.ok?0xb8ffcc:0xffb0b0,W=B.ZW,D=B.ZD,NX=12,NZ=11;
  for(let i=0;i<NX;i++)for(let j=0;j<NZ;j++){const x=ZP.x-W+(i+0.5)*W*2/NX,z=ZP.z-D+(j+0.5)*D*2/NZ;p('box',x,getHeight(x,z)+0.12,z,W*2/NX*0.94,0.16,D*2/NZ*0.94,(i+j)%2?col:(ZP.ok?0x30d06a:0xe83a3a));}
  const post=(x,z)=>{const g=getHeight(x,z);p('box',x,g+2,z,0.7,4,0.7,col);p('box',x,g+4.2,z,1,0.4,1,rail);};
  for(let i=0;i<=16;i++){const x=ZP.x-W+i*W*2/16;post(x,ZP.z-D);if(Math.abs(x-ZP.x)>5)post(x,ZP.z+D);}for(let j=1;j<16;j++){const z=ZP.z-D+j*D*2/16;post(ZP.x-W,z);post(ZP.x+W,z);}
  for(const s of[-1,1]){const gz=getHeight(ZP.x,ZP.z+s*D);p('box',ZP.x,gz+3.4,ZP.z+s*D,s>0?0.01:W*2,0.3,0.3,rail);p('box',ZP.x+s*W,getHeight(ZP.x+s*W,ZP.z)+3.4,ZP.z,0.3,0.3,D*2,rail);}
  for(const s of[-1,1]){const x=ZP.x+s*5,z=ZP.z+D,g=getHeight(x,z);p('box',x,g+4,z,1,8,1,col);}p('box',ZP.x,getHeight(ZP.x,ZP.z+D)+8.2,ZP.z+D,12,1.6,0.6,rail);
  // the barn and the pavilion as big blocks so the shape reads from a distance
  p('box',ZP.x+46,getHeight(ZP.x+46,ZP.z+11)+3,ZP.z+11,12,6,9,col);p('box',ZP.x-32,getHeight(ZP.x-32,ZP.z-6)+2.5,ZP.z-6,48,0.5,56,rail);}
function zooPlace(){if(!ZP.on)return;if(!ZP.ok){toast("Can't build here: the ground is too steep","bad");sfx('block');return;}
  zooClear(ZP.x,ZP.z,ZP.g);zooShift(ZP.x-BASE.x,ZP.z-BASE.z,ZP.g-BASE.g);ZP.on=false;const B=BASE;
  if(ZP.owned){B.built=true;B.t=2;baseSolid();sfx('buy');toast('Zoo placed!','good');}else{B.t=-1;baseBuild();}bDirty=true;saveGame();}
function miniZoo(x,y,z){const p=hLayer.put;p('box',x,y,z,3.4,0.4,3,0x67c94a);p('box',x,y+0.22,z+0.4,0.5,0.06,2.2,0xe3d2a2);
  for(const sx of[-1,1])for(const sz of[-1,1])p('box',x+sx*1.6,y+0.5,z+sz*1.4,0.16,0.6,0.16,0xe0ad6c);
  for(const s of[-1,1]){p('box',x,y+0.55,z+s*1.4,3.2,0.09,0.09,0xe0ad6c);p('box',x+s*1.6,y+0.55,z,0.09,0.09,2.8,0xe0ad6c);}
  p('box',x+0.85,y+0.65,z-0.65,1.1,0.8,0.9,0xd8483a);p('cone',x+0.85,y+1.3,z-0.65,0.8,0.5,0.8,0x7a3a2a);p('cyl',x-0.85,y+0.24,z+0.6,0.55,0.06,0.55,0x3fa8e0);
  p('cyl',x-0.9,y+0.55,z-0.7,0.12,0.5,0.12,0x8a5a2a);p('sph',x-0.9,y+1,z-0.7,0.55,0.45,0.55,0x4aa83a);}
function baseBuild(){const B=BASE;if(B.built||B.t>=0)return;B.t=0;tapT=0;sfx('equip');toast('Building your zoo…','good');}
/* locked plots: a big polished gold padlock floats over the back edge of the bed, bobbing, turning and throwing sparkles */
const LOCKS=[];let lockGeo=null;
function lockMake(){if(!lockGeo){const gold=new THREE.MeshStandardMaterial({color:0xffb000,metalness:0.55,roughness:0.22,emissive:0xb85c00,emissiveIntensity:0.42}),
    trim=new THREE.MeshStandardMaterial({color:0xfff0a0,metalness:0.6,roughness:0.15,emissive:0xc88a10,emissiveIntensity:0.6}),
    steel=new THREE.MeshStandardMaterial({color:0xeef4ff,metalness:0.8,roughness:0.12,emissive:0x8aa0c0,emissiveIntensity:0.5}),dark=new THREE.MeshBasicMaterial({color:0x3a2206});
    const sh=new THREE.Shape(),w=1.5,h=1.25,r=0.42;sh.moveTo(-w+r,-h);sh.lineTo(w-r,-h);sh.quadraticCurveTo(w,-h,w,-h+r);sh.lineTo(w,h-r);sh.quadraticCurveTo(w,h,w-r,h);sh.lineTo(-w+r,h);sh.quadraticCurveTo(-w,h,-w,h-r);sh.lineTo(-w,-h+r);sh.quadraticCurveTo(-w,-h,-w+r,-h);
    const body=new THREE.ExtrudeGeometry(sh,{depth:0.9,bevelEnabled:true,bevelThickness:0.16,bevelSize:0.16,bevelSegments:4,curveSegments:8});body.translate(0,0,-0.45);
    lockGeo={gold,trim,steel,dark,body,band:new THREE.BoxGeometry(3.36,0.22,1.3),shack:new THREE.TorusGeometry(0.92,0.24,12,28,Math.PI),leg:new THREE.CylinderGeometry(0.24,0.24,0.7,12),
      hole:new THREE.CircleGeometry(0.3,20),slot:new THREE.PlaneGeometry(0.24,0.62),plate:new THREE.CircleGeometry(0.62,24)};}
  const G=lockGeo,g=new THREE.Group(),M=(geo,mat,x,y,z)=>{const m=new THREE.Mesh(geo,mat);m.position.set(x||0,y||0,z||0);g.add(m);return m;};
  M(G.body,G.gold);M(G.band,G.trim,0,0.78);M(G.band,G.trim,0,-0.78);M(G.shack,G.steel,0,1.75);M(G.leg,G.steel,-0.92,1.42);M(G.leg,G.steel,0.92,1.42);
  for(const s of[1,-1]){const pz=s*0.63;const a=M(G.plate,G.trim,0,-0.05,pz),b=M(G.hole,G.dark,0,0.1,pz+s*0.01),c=M(G.slot,G.dark,0,-0.28,pz+s*0.01);if(s<0){a.rotation.y=b.rotation.y=c.rotation.y=Math.PI;}}
  const sp=(col,sz,op)=>{const q=new THREE.Sprite(new THREE.SpriteMaterial({map:glowTex,color:col,blending:THREE.AdditiveBlending,depthWrite:false,transparent:true,opacity:op}));q.scale.setScalar(sz);g.add(q);return q;};
  g.halo=sp(0xffd24a,8.5,0.55);g.halo.position.y=0.4;g.stars=[];for(let k=0;k<6;k++)g.stars.push(sp(0xffffff,1,0.9));
  g.scale.setScalar(1.25);scene.add(g);return g;}
function locksUpdate(){const B=BASE,t=performance.now()/1000;
  for(let i=0;i<PLOT_N;i++){const on=B.built&&!ZP.on&&plotSp[i]<0&&!plotOpen(i);let g=LOCKS[i];if(!on){if(g)g.visible=false;continue;}if(!g)g=LOCKS[i]=lockMake();
    const pl=B.plots[i],ph=i*1.7;g.visible=true;g.position.set(pl.x,B.g+5.4+Math.sin(t*1.6+ph)*0.55,pl.z-(pl.tree?3.9:4.6));g.rotation.y=Math.sin(t*0.9+ph)*0.55;g.rotation.z=Math.sin(t*1.3+ph)*0.07;
    g.halo.material.opacity=0.45+0.2*Math.sin(t*3+ph);
    g.stars.forEach((q,k)=>{const u=(t*0.55+k/6+ph*0.13)%1,a=k*2.4+ph;q.position.set(Math.cos(a)*(1.9+k%2*0.7),-1.2+u*4.2,Math.sin(a)*1.1);const tw=Math.sin(u*Math.PI);q.scale.setScalar(0.3+tw*1.5*(0.6+0.4*Math.sin(t*9+k)));q.material.opacity=tw;});}}
function baseUpdate(dt){const B=BASE;locksUpdate();if(ZP.on&&!P.dead)zooAim();zooBan.classList.toggle('on',ZP.on);
  if(B.t>=0&&!B.built){B.t+=dt/5.5;bDirty=true;tapT-=dt;if(tapT<=0){tapT=0.16;sfx('tap');}
    if(B.t>=1){B.built=true;baseSolid();sfx('buy');toast('Your zoo is open! Plants and fish go on the soil beds, animals in the pasture.','good');saveGame();}}
  growTick+=dt;if(growTick>3){growTick=0;for(let i=0;i<PLOT_N;i++)if(plotSp[i]>=0&&SPECIES[plotSp[i]].sapling&&plotT[i]&&Date.now()-plotT[i]<GROW_MS+6000)bDirty=true;}
  if(bDirty){bDirty=false;bRebuild();}}

/* the one context action the base offers right now (build, place, pick up), or null */
function baseAction(){const B=BASE;
  if(ZP.on)return ZP.ok?{key:'zp1',html:'Place your Zoo here<small>green means it fits</small>',col:'#7dffb0',fn:zooPlace}:{key:'zp0',html:"Can't build here<small>too steep or in the water · move until the ghost turns green</small>",col:'#ff7a7a',fn:zooPlace};
  if(!B.built)return null;
  // nearest bed within reach, leaning toward the one you are facing so the lane between two rows is never ambiguous
  let bi=-1,bd=1e9;const fx=Math.sin(P.face),fz=Math.cos(P.face);for(let i=0;i<PLOT_N;i++){const p=B.plots[i],dx=p.x-P.x,dz=p.z-P.z,d=Math.hypot(dx,dz);if(d>7.2)continue;const sc=d-2.6*(dx*fx+dz*fz)/(d||1);if(sc<bd){bd=sc;bi=i;}}
  if(bi<0)return null;const pl=B.plots[bi];if(P.y>B.g+4)return null;const s=plotSp[bi];
  if(s<0&&!plotOpen(bi))return capOffer(pl.tree?'tree':'plant',pl.tree?'Tree grove':'Plant beds');
  if(s<0&&held>=0&&(SPECIES[held].animal||SPECIES[held].sell))return null;
  if(s<0&&held>=0&&pl.tree!==!!SPECIES[held].sapling)return{key:'wrong'+bi+':'+held,html:pl.tree?'Tree plot<small>only saplings grow here · plants go on the deck</small>':'Saplings go in the Tree grove<small>north-west corner of your zoo</small>',col:'#9db3a2',fn:()=>{}};
  if(s<0&&held<0&&pl.tree)return{key:'tempty'+bi,html:'Empty tree plot<small>chop a tree in the wild to get a sapling</small>',col:'#9db3a2',fn:()=>toggleBag(true)};
  if(s>=0&&SPECIES[s].sapling){const g=growth(bi);return g>=1?{key:'harv'+bi,html:'Harvest the grown tree<small>+2 logs, and it starts growing again</small>',col:'#7dffb0',fn:()=>harvestTree(bi)}
    :{key:'grow'+bi+':'+Math.floor(g*20),html:'Sapling growing · '+Math.floor(g*100)+'%<small>tap to dig it up</small>',col:'#9db3a2',fn:()=>pickPlant(bi)};}
  if(s<0){if(held<0)return{key:'empty'+bi,html:'Empty bed<small>hold a plant from your backpack to place it</small>',col:'#9db3a2',fn:()=>toggleBag(true)};
    const sp=SPECIES[held];return{key:'place'+bi+':'+held,html:sp.sapling?'Plant the sapling<small>it grows into a tree you can harvest for logs</small>':'Place '+sp.nm+' <span class="r'+sp.rar+'">+'+sp.val+' / 5s</span>',col:RARCSS[sp.rar],fn:()=>placePlant(bi)};}
  const sp=SPECIES[s];return{key:'pick'+bi+':'+s,html:'Pick up '+sp.nm+'<small>earning '+sp.val+' every 5 s</small>',col:RARCSS[sp.rar],fn:()=>pickPlant(bi)};}
/* ---------- capacity: 8 plant beds, 6 tree plots and 7 animals to start; buy more with coins ---------- */
BASE.cap={plant:8,tree:0,animal:7};const CAPMAX={plant:PLANT_N,tree:0,animal:20};
const plotOpen=i=>i<PLANT_N?i<BASE.cap.plant:(i-PLANT_N)<BASE.cap.tree;
function capCost(kind){const c=BASE.cap[kind];if(c>=CAPMAX[kind])return 0;
  if(kind==='plant')return[2500,6000,15000,40000][c-8]||40000;if(kind==='tree')return[3000,9000][c-6]||9000;return Math.round(5000*Math.pow(1.75,c-7)/100)*100;}
const CAPNAME={plant:'plant bed',tree:'tree plot',animal:'animal space'};
function buyCap(kind){const cost=capCost(kind);if(!cost)return;if(coins<cost){sfx('no');toast('You need '+(cost-coins).toLocaleString()+' more '+COIN+' to expand','bad');return;}
  coins-=cost;BASE.cap[kind]++;bDirty=true;sfx('buy');toast('Zoo expanded · '+BASE.cap[kind]+' / '+CAPMAX[kind]+' '+CAPNAME[kind]+'s','good');eqRender();saveGame();}
function capOffer(kind,where){const cost=capCost(kind);if(!cost)return{key:'capmax'+kind,html:'All '+CAPNAME[kind]+'s unlocked<small>'+CAPMAX[kind]+' / '+CAPMAX[kind]+'</small>',col:'#9db3a2',fn:()=>{}};
  return{key:'cap'+kind+BASE.cap[kind]+(coins>=cost?1:0),html:'Expand: unlock a '+CAPNAME[kind]+' <span class="r5">'+cost.toLocaleString()+' '+COIN+'</span><small>'+where+' · now '+BASE.cap[kind]+' / '+CAPMAX[kind]+'</small>',col:'#ffd23f',fn:()=>buyCap(kind)};}
// a floating name and rarity over every plant, tree and animal in your zoo
const ZT=[],ztRoot=document.getElementById('ztags'),ztV=new THREE.Vector3();
function zooTags(){let n=0;const near=BASE.built&&Math.hypot(P.x-BASE.x,P.z-BASE.z)<170+Math.max(BASE.ZW||0,BASE.ZD||0);
  const add=(sp,x,y,z,mu)=>{mu=mu|0;ztV.set(x,y,z);const d=camera.position.distanceTo(ztV);if(d>120)return;ztV.project(camera);if(ztV.z>1||Math.abs(ztV.x)>1.1||Math.abs(ztV.y)>1.1)return;
    let e=ZT[n];if(!e){e=document.createElement('div');e.className='ztag';e.innerHTML='<b></b><i></i><s></s>';ztRoot.appendChild(e);ZT.push(e);e._k='';}
    const k=sp.nm+'|'+sp.rar+'|'+mu;if(e._k!==k){e._k=k;e.firstChild.innerHTML=mutSpan(mu)+sp.nm;e.children[1].textContent=sp.val?'+'+fmtR(sp.val*MUL(mu))+' / 5s':'';e.children[1].className='r'+sp.rar;e.lastChild.textContent=RAR[sp.rar];e.lastChild.className='r'+sp.rar;}
    const sc=Math.max(0.8,Math.min(1.2,55/d));e.style.transform='translate('+((ztV.x*0.5+0.5)*innerWidth).toFixed(1)+'px,'+((0.5-ztV.y*0.5)*innerHeight).toFixed(1)+'px) translate(-50%,-100%) scale('+sc.toFixed(2)+')';e.style.opacity=d>90?((120-d)/30).toFixed(2):'1';e.style.display='block';n++;};
  if(near){for(let i=0;i<PLOT_N;i++){const s=plotSp[i];if(s<0)continue;const sp=SPECIES[s],pl=BASE.plots[i];if(sp.sapling)continue;add(sp,pl.x,BASE.g+(pl.tree?11:sp.fish?5.5+ZSZ[sp.rar]*1.6:0.95+plantExt(s).t*zooK(s)+1.6),pl.z,plotMu[i]);}
    for(const a of PEN.list){if(!a.M)continue;const r=(FAUNA[a.type]?FAUNA[a.type][2]:ASTAT[a.type].r)*PSC[a.type]*0.55+3.5;add(SPECIES[a.sp],a.x,(a.M.g.position.y||BASE.g)+r,a.z);}}
  for(let i=n;i<ZT.length;i++)if(ZT[i].style.display!=='none')ZT[i].style.display='none';}
function holdPlant(i){if((inv[i]|0)<=0)return;hbGel=-1;if(held!==i)holdT=0;held=i;sfx('lift');}
function putAway(){held=-1;sfx('equip');}
function placePlant(bi){if(held<0||plotSp[bi]>=0||(inv[held]|0)<=0)return;const sp=SPECIES[held];if(sp.animal||sp.sell)return;const mu=muTake(held);plotSp[bi]=held;plotMu[bi]=mu;plotT[bi]=Date.now();inv[held]--;if(inv[held]<=0){delete inv[held];held=-1;}else holdT=0;bDirty=true;sfx('place');
  toast(sp.sapling?'Sapling planted. It takes about 3 minutes to grow.':mutSpan(mu)+sp.nm+' placed · <span class="r'+sp.rar+'">+'+fmtN(sp.val*MUL(mu))+' / 5s</span>','good');eqRender();saveGame();}
function pickPlant(bi){const s=plotSp[bi];if(s<0)return;plotSp[bi]=-1;muGive(s,plotMu[bi]|0);plotMu[bi]=0;inv[s]=(inv[s]|0)+1;held=s;holdT=0;bDirty=true;sfx('lift');eqRender();saveGame();}
// while you are away the zoo keeps earning at a third of its rate, for up to 12 hours
function offlineGrant(){if(!lastSeen||!(BASE.built||ZP.owned))return;const gone=Math.max(0,(Date.now()-lastSeen)/1000),away=Math.min(offCap(),gone);if(away<30)return;const earn=Math.floor(away*incomeRate()/5/offDiv());if(earn<=0)return;if(!passOn('rest')&&gone>3600)offAway={got:earn,would:Math.floor(Math.min(86400,gone)*incomeRate()/5/2)};coins+=earn;saveGame();
  const h=away/3600|0,m=(away%3600)/60|0;setTimeout(()=>toast('While you were away ('+(h?h+'h ':'')+m+'m) your zoo earned '+earn.toLocaleString()+' '+COIN+(away>=offCap()?' · '+offCap()/3600+' h max':''),'good'),1500);}
function incomeRate(){let sum=0;for(let i=0;i<PLOT_N;i++)sum+=plotVal(i);for(const a of PEN.list)sum+=SPECIES[a.sp].val;return Math.round(sum*rebMul()*passMul());}

/* carried plant: lifted from the chest to above the head, then it rides there */
const holdU=()=>held>=0?holdT*holdT*(3-2*holdT):ZP.on&&!P.dead?1:0;
function heldUpdate(dt){if(held>=0&&(inv[held]|0)<=0)held=-1;
  carryModel(held>=0&&!P.dead&&SPECIES[held].animal?SPECIES[held].animal:null);
  if(held<0&&ZP.on&&!P.dead&&!fp){const bob=P.onGround&&!P.swim?Math.abs(Math.sin(P.phase))*0.14*P.moving:0;hLayer.begin();miniZoo(P.x,P.y+6.4*AV+bob,P.z);hLayer.end();hShown=true;return;}
  if(held<0||P.dead||SPECIES[held].animal){if(hShown){hLayer.begin();hLayer.end();hShown=false;}if(held>=0)holdT=Math.min(1,holdT+dt/0.42);return;}
  holdT=Math.min(1,holdT+dt/0.42);const u=holdU(),sp=SPECIES[held],k=Math.max(0.75,Math.min(3.2,3.4/sp.top)),bob=P.onGround&&!P.swim?Math.abs(Math.sin(P.phase))*0.14*P.moving:0;
  // first person: held a little in front of and above your eyes, so looking up shows it in your raised hands
  const kk=fp?k*0.42:k,fpo=fp?1.75:0,ax=P.x+Math.sin(P.face)*((1-u)*1.3+fpo),az=P.z+Math.cos(P.face)*((1-u)*1.3+fpo),ay=fp?P.y+(4.75-1.35*P.cr)*AV+lerp(-0.6,0.8,u):P.y+lerp(2.4,6.2,u)*AV+bob;HOLDP.set(ax,ay,az);
  hLayer.begin();drawScaled(mutPut(hLayer.put,muBest(held)),sp,ax,ay,az,kk,900+held);if(!fp)hLayer.put('aura',ax,ay+sp.top*k*0.5,az,sp.top*k+2.8,sp.top*k+2.8,1,RARCOL[sp.rar]);hLayer.end();hShown=true;}

/* income: every 5 seconds each placed plant pays its value. A "+N" floats up from every bed you can see. */
const popsEl=document.getElementById('pops'),tv=new THREE.Vector3();
function baseIncome(dt,show){if(!BASE.built)return;incomeT+=dt;if(incomeT<5)return;incomeT=incomeT>10?0:incomeT-5;const sum=incomeRate()*evInc();if(!sum)return;coins+=sum;saveGame();
  if(!show||document.hidden||Math.hypot(P.x-BASE.x,P.z-BASE.z)>200)return;sfx('coin');
  for(let i=0;i<PLOT_N;i++){const s=plotSp[i];if(s<0)continue;const pl=BASE.plots[i];tv.set(pl.x,BASE.g+5,pl.z).project(camera);if(tv.z>1||Math.abs(tv.x)>1.05||Math.abs(tv.y)>1.05)continue;
    if(SPECIES[s].val<=0)continue;const el=document.createElement('b');el.className='pop';el.style.left=((tv.x*0.5+0.5)*innerWidth)+'px';el.style.top=((0.5-tv.y*0.5)*innerHeight)+'px';el.style.color=RARCSS[SPECIES[s].rar];el.textContent='+'+fmtN(Math.round(plotVal(i)*evInc()*rebMul()*passMul()));popsEl.appendChild(el);setTimeout(()=>el.remove(),1400);}}

/* a label that floats over the plot (before building) or over the arch (after) */
const wtag=document.getElementById('wtag');let wtagKey='';
function baseTag(){const B=BASE,busy=B.t>=0&&!B.built;tv.set(B.built?B.x:B.sx,B.built?B.g+23:B.g+10,B.built?B.z+B.ZD:B.sz);const d=tv.distanceTo(camera.position);tv.project(camera);
  const on=!busy&&!ZP.on&&!fp&&tv.z<1&&d<(B.built?260:560)&&Math.abs(tv.x)<1.1&&Math.abs(tv.y)<1.1;wtag.style.display=on?'block':'none';if(!on)return;
  const key=B.built?'b'+incomeRate():'p';if(key!==wtagKey){wtagKey=key;wtag.className=B.built?'built':'';wtag.innerHTML=B.built?'YOUR ZOO<small>+'+incomeRate().toLocaleString()+' / 5s</small>':'BUILD YOUR ZOO<small>walk here</small>';}
  wtag.style.transform='translate(-50%,-100%) translate('+((tv.x*0.5+0.5)*innerWidth).toFixed(1)+'px,'+((0.5-tv.y*0.5)*innerHeight).toFixed(1)+'px)';}

