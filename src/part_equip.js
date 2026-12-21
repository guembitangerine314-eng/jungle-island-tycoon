/* =====================================================================
   economy, equipment (the Forge), backpack (inventory + codex), combat
   ===================================================================== */
let coins=0;const inv={};
const TIERC=['#c9925a','#ff8f4a','#d5dde4','#6fb1ff','#5ef3ff','#b07cff'],TIER3=[0x8a5a34,0xc87a3a,0xb8bec4,0x6f8fb8,0x5fd8e0,0x6a4aa8];
const eq={active:null};   // the old fixed-price gear is gone; the Shop (part_shop) owns equipment now
let ST={def:0,hp:100,atk:0,spd:0,block:0,auto:0};
// v2 save: coins, what is in the backpack, every species ever found, and the base with what is planted on it
let lastSeen=0;
function saveGame(){try{localStorage.setItem('jungle-island-save-v2',JSON.stringify({sv:3,seen:Date.now(),nm:SPECIES.map(s=>s.nm),coins,inv,found,hb:hbPins,shop:SHOP,hbMap,meta:metaSave(),base:{built:BASE.built||ZP.owned,plots:plotSp,plotT,pen:PEN.on,animals:PEN.list.map(a=>a.sp),cap:BASE.cap}}));}catch(_){ }}
function loadGame(){try{let d=JSON.parse(localStorage.getItem('jungle-island-save-v2')||'null');lastSeen=d&&+d.seen||0;if(!d){d=JSON.parse(localStorage.getItem('jungle-island-save-v1')||'null');if(d)d={coins:d.coins,inv:d.inv};}if(!d)return;
    // species are saved by index: map old indices onto today's list (by name when the save has names, else by the known shift)
    {let M=null;if(Array.isArray(d.nm)){const at={};SPECIES.forEach((s,i)=>{if(!(s.nm in at))at[s.nm]=i;});M=v=>{const n=d.nm[v];return n in at?at[n]:-1;};}else if(!d.sv)M=v=>v>=G_OLD?v+G_ADD:v;
      if(M){const mo=o=>{const r={};for(const k in o||{}){const j=M(+k);if(j>=0)r[j]=o[k];}return r;},ma=a=>Array.isArray(a)?a.map(v=>v>=0?M(v):v):a;
        d.inv=mo(d.inv);d.found=mo(d.found);d.hb=ma(d.hb);if(d.base){d.base.plots=ma(d.base.plots);d.base.animals=(d.base.animals||[]).map(M).filter(v=>v>=0);}}}
    coins=d.coins|0;for(const k in d.inv||{})if(SPECIES[k]&&(d.inv[k]|0)>0){inv[k]=d.inv[k]|0;found[k]=1;}for(const k in d.found||{})if(SPECIES[k])found[k]=1;
    if(Array.isArray(d.hb))hbPins=d.hb.slice(0,9).map(v=>SPECIES[v]?v|0:-1);
    if(Array.isArray(d.hbMap)&&d.hbMap.length===9){const m=d.hbMap.map(r=>r==='weapon'?'sword':r);if(m.every(r=>r==='item'||WKINDS.includes(r))&&WKINDS.every(r=>m.filter(x=>x===r).length<=1))hbMap=m;}
    if(d.shop){const S=d.shop;SHOP.items=(S.items||[]).filter(x=>WT[x.t]&&!WT[x.t].off&&x.tier>=0&&x.tier<=10);if(S.up)for(const q of STATS)SHOP.up[q.k]=Math.max(0,Math.min(q.max,S.up[q.k]|0));for(const k of['weapon','axe','rod','pet'])SHOP.load[k]=S.load&&itemById(S.load[k])?S.load[k]:null;if(S.load&&itemById(S.load.tool)){const it=itemById(S.load.tool);SHOP.load[WT[it.t].slot]=it.id;}SHOP.kit=S.kit|0;SHOP.admin=S.admin|0;SHOP.stk=S.stk&&typeof S.stk==='object'?S.stk:{};SHOP.scope=Math.max(0,Math.min(10,S.scope|0));SHOP.gel=[0,1,2,3].map(i=>Math.max(0,(S.gel&&S.gel[i])|0));SHOP.gsel=Math.max(0,Math.min(3,S.gsel|0));SHOP.petOff=!!S.petOff;
      SHOP.next=Math.max(S.next|0,1+SHOP.items.reduce((m,x)=>Math.max(m,x.id),0));}
    if(d.base&&d.base.built){ZP.owned=true;(d.base.plots||[]).forEach((v,i)=>{if(i<PLOT_N&&SPECIES[v]){plotSp[i]=v|0;found[v]=1;plotT[i]=(d.base.plotT&&d.base.plotT[i])||1;}});
      if(d.base.cap)for(const k of['plant','tree','animal'])BASE.cap[k]=Math.max(BASE.cap[k],Math.min(CAPMAX[k],d.base.cap[k]|0));
      // older saves: whatever is already placed stays unlocked
      for(let i=0;i<PLOT_N;i++)if(plotSp[i]>=0){if(i<PLANT_N)BASE.cap.plant=Math.max(BASE.cap.plant,i+1);else BASE.cap.tree=Math.max(BASE.cap.tree,i-PLANT_N+1);}
      BASE.cap.animal=Math.max(BASE.cap.animal,Math.min(CAPMAX.animal,(d.base.animals||[]).length));
      for(const v of d.base.animals||[])if(SPECIES[v]&&SPECIES[v].animal)penAdd(v|0);
      // trees are no longer grown in the zoo: saplings left on beds are cleared
      for(let i=0;i<PLOT_N;i++)if(plotSp[i]>=0&&SPECIES[plotSp[i]].sapling)plotSp[i]=-1;}
    if(inv[ITEM.SAP]){delete inv[ITEM.SAP];}bDirty=true;}catch(e){console.error('load failed: '+(e&&e.message));}}
const COIN='<span class="coin"></span>';

/* ---------- icons: gear is painted on a 2D canvas in its tier colour; every plant and fungus is photographed from its own 3D model ---------- */
const GICON={};
function hx(c){const n=parseInt(c.slice(1),16);return[n>>16&255,n>>8&255,n&255];}
function mixc(a,b,t){const A=hx(a),B=hx(b);return'rgb('+A.map((v,i)=>Math.round(v+(B[i]-v)*t)).join(',')+')';}
function rgbaC(c,a){const A=hx(c);return'rgba('+A[0]+','+A[1]+','+A[2]+','+a+')';}
function gearIcon(k,ci,ti){const cv=document.createElement('canvas');cv.width=cv.height=128;const g=cv.getContext('2d'),col=TIERC[ci],hi=mixc(col,'#ffffff',0.62),lo=mixc(col,'#000000',0.52),dk=mixc(col,'#000000',0.78);
  g.translate(64,64);g.scale(1.12,1.12);g.lineJoin=g.lineCap='round';
  const halo=g.createRadialGradient(0,0,6,0,0,56);halo.addColorStop(0,rgbaC(col,0.5));halo.addColorStop(0.6,rgbaC(col,0.14));halo.addColorStop(1,rgbaC(col,0));g.fillStyle=halo;g.fillRect(-58,-58,116,116);
  const M=(x0,y0,x1,y1)=>{const m=g.createLinearGradient(x0,y0,x1,y1);m.addColorStop(0,hi);m.addColorStop(0.42,col);m.addColorStop(1,lo);return m;};
  const fs=(fill,w)=>{g.fillStyle=fill;g.fill();g.strokeStyle=dk;g.lineWidth=w||2.6;g.stroke();};
  const rr=(x,y,w,h,r)=>{g.beginPath();g.moveTo(x+r,y);g.arcTo(x+w,y,x+w,y+h,r);g.arcTo(x+w,y+h,x,y+h,r);g.arcTo(x,y+h,x,y,r);g.arcTo(x,y,x+w,y,r);g.closePath();};
  const circ=(x,y,r)=>{g.beginPath();g.arc(x,y,r,0,7);};
  const line=(x0,y0,x1,y1,c,w)=>{g.beginPath();g.moveTo(x0,y0);g.lineTo(x1,y1);g.strokeStyle=c;g.lineWidth=w;g.stroke();};
  const star=(x,y,r)=>{g.save();g.translate(x,y);g.fillStyle='#fff';g.shadowColor=col;g.shadowBlur=8;g.beginPath();for(let i=0;i<8;i++){const a=i*Math.PI/4,q=i%2?r*0.22:r;g.lineTo(Math.cos(a)*q,Math.sin(a)*q);}g.closePath();g.fill();g.restore();};
  const wood=()=>{const m=g.createLinearGradient(-5,0,5,0);m.addColorStop(0,'#a8744a');m.addColorStop(1,'#4a2c16');return m;};
  g.save();
  if(k==='sword'){g.rotate(Math.PI/4);g.beginPath();g.moveTo(0,-50);g.lineTo(7.5,-38);g.lineTo(7.5,12);g.lineTo(-7.5,12);g.lineTo(-7.5,-38);g.closePath();fs(M(-8,0,8,0));
    line(0,-40,0,10,'rgba(255,255,255,.55)',1.6);line(-5,-36,-5,10,'rgba(255,255,255,.35)',1.2);rr(-19,11,38,7.5,3.5);fs(M(0,11,0,19));rr(-4,18.5,8,18,2);fs(wood(),2);
    for(let y=23;y<36;y+=4.5)line(-4,y,4,y+2,'rgba(0,0,0,.4)',1.2);circ(0,41,6);fs(M(-6,35,6,47));if(ci>=3){circ(0,14.8,3);g.fillStyle='#fff';g.fill();}}
  else if(k==='bow'){g.rotate(-0.5);const limb=()=>{g.beginPath();g.moveTo(-16,-44);g.bezierCurveTo(32,-32,32,32,-16,44);};limb();g.strokeStyle=dk;g.lineWidth=11;g.stroke();limb();g.strokeStyle=M(0,-44,0,44);g.lineWidth=6.5;g.stroke();
    line(-16,-44,-16,44,'rgba(255,255,255,.9)',1.5);line(19.5,-8,19.5,8,'#5a3620',9);line(-34,0,36,0,'#3a2a18',4.6);line(-34,0,36,0,'#e3cf9f',2.6);g.beginPath();g.moveTo(44,0);g.lineTo(30,-7);g.lineTo(30,7);g.closePath();fs(hi,2);
    line(-34,0,-41,-6,hi,2.4);line(-34,0,-41,6,hi,2.4);line(-29,0,-36,-6,hi,2.4);line(-29,0,-36,6,hi,2.4);}
  else if(k==='staff'){const oc=['#ff8a3a','#8ad8ff','#e0b0ff'][ti]||col;g.rotate(0.55);rr(-3.6,-14,7.2,62,3);fs(wood(),2.2);g.beginPath();g.arc(0,-31,16,0.12*Math.PI,0.88*Math.PI);g.strokeStyle=dk;g.lineWidth=8;g.stroke();
    g.beginPath();g.arc(0,-31,16,0.12*Math.PI,0.88*Math.PI);g.strokeStyle=M(-16,-31,16,-15);g.lineWidth=4.6;g.stroke();const gl=g.createRadialGradient(0,-33,2,0,-33,30);gl.addColorStop(0,rgbaC(oc,0.9));gl.addColorStop(1,rgbaC(oc,0));g.fillStyle=gl;g.fillRect(-32,-64,64,64);
    const ob=g.createRadialGradient(-3,-37,1,0,-33,12);ob.addColorStop(0,'#fff');ob.addColorStop(0.45,oc);ob.addColorStop(1,mixc(oc,'#000000',0.45));circ(0,-33,11.5);g.fillStyle=ob;g.fill();g.rotate(-0.55);star(-22,-34,7);star(30,-14,5);star(6,-48,4);}
  else if(k==='shield'){const sh=()=>{g.beginPath();g.moveTo(-33,-38);g.lineTo(33,-38);g.lineTo(33,-2);g.bezierCurveTo(33,24,13,38,0,47);g.bezierCurveTo(-13,38,-33,24,-33,-2);g.closePath();};sh();fs(M(-33,-38,33,47),3);
    g.save();g.scale(0.78,0.78);g.translate(0,-1);sh();g.strokeStyle='rgba(255,255,255,.42)';g.lineWidth=2.4;g.stroke();g.restore();line(0,-30,0,36,'rgba(0,0,0,.22)',5);line(-25,-8,25,-8,'rgba(0,0,0,.22)',5);
    circ(0,-8,9.5);fs(M(-9,-17,9,1),2.2);for(const p of[[-24,-29],[24,-29],[-22,12],[22,12]]){circ(p[0],p[1],2.6);g.fillStyle=hi;g.fill();}}
  else if(k==='helm'){g.beginPath();g.moveTo(-31,10);g.bezierCurveTo(-31,-48,31,-48,31,10);g.lineTo(31,34);g.lineTo(15,34);g.lineTo(15,10);g.lineTo(5,10);g.lineTo(5,31);g.lineTo(-5,31);g.lineTo(-5,10);g.lineTo(-15,10);g.lineTo(-15,34);g.lineTo(-31,34);g.closePath();fs(M(-31,-34,31,34),3);
    rr(-32.5,1,65,8,3);fs(M(0,1,0,9),2.2);for(let x=-26;x<=26;x+=13){circ(x,5,1.7);g.fillStyle=dk;g.fill();}g.beginPath();g.moveTo(-18,-6);g.bezierCurveTo(-18,-26,-8,-32,2,-33);g.strokeStyle='rgba(255,255,255,.5)';g.lineWidth=2.4;g.stroke();
    if(ci>=2){g.beginPath();g.moveTo(-4,-34);g.lineTo(0,-49);g.lineTo(14,-37);g.bezierCurveTo(8,-36,4,-36,-4,-34);g.closePath();fs(M(-4,-49,14,-34),2.2);}}
  else if(k==='armor'){g.beginPath();g.moveTo(-15,-40);g.quadraticCurveTo(0,-27,15,-40);g.lineTo(37,-32);g.lineTo(42,-11);g.lineTo(28,-6);g.lineTo(26,37);g.quadraticCurveTo(0,47,-26,37);g.lineTo(-28,-6);g.lineTo(-42,-11);g.lineTo(-37,-32);g.closePath();fs(M(-36,-40,30,44),3);
    line(0,-31,0,42,'rgba(0,0,0,.28)',2.2);g.beginPath();g.arc(-13,-12,13,0.1*Math.PI,0.9*Math.PI);g.strokeStyle='rgba(0,0,0,.26)';g.lineWidth=2.2;g.stroke();g.beginPath();g.arc(13,-12,13,0.1*Math.PI,0.9*Math.PI);g.stroke();
    line(-21,16,21,16,'rgba(0,0,0,.2)',2);line(-22,27,22,27,'rgba(0,0,0,.2)',2);line(-33,-29,-20,-35,'rgba(255,255,255,.55)',2.4);line(20,-35,33,-29,'rgba(255,255,255,.3)',2.4);}
  else if(k==='gloves'){g.rotate(-0.16);const fh=[-37,-43,-41,-34];for(let i=0;i<4;i++){rr(-17+i*8.3,fh[i],7.6,26,3.6);fs(M(-17+i*8.3,fh[i],-9+i*8.3,fh[i]+26),2.2);}g.save();g.translate(18,-4);g.rotate(0.6);rr(-4.5,-12,9.5,25,4.5);fs(M(-4,-12,5,13),2.2);g.restore();
    rr(-18,-21,34,37,8);fs(M(-18,-21,16,16),2.6);line(-13,-12,11,-12,'rgba(0,0,0,.25)',2);g.beginPath();g.moveTo(-19,14);g.lineTo(17,14);g.lineTo(22,44);g.lineTo(-24,44);g.closePath();fs(M(-24,14,22,44),2.6);line(-21,24,19,24,'rgba(255,255,255,.4)',2);}
  else if(k==='boots'){g.translate(-8,0);g.beginPath();g.moveTo(-15,-42);g.lineTo(11,-42);g.lineTo(11,4);g.quadraticCurveTo(36,8,39,26);g.lineTo(39,34);g.lineTo(-17,34);g.closePath();fs(M(-17,-42,39,34),3);rr(-20,33,62,8,3.5);fs(dk,2);
    rr(-17.5,-43,31,10,3);fs(M(0,-43,0,-33),2.2);for(let y=-22;y<4;y+=9)line(-9,y,8,y+2,'rgba(0,0,0,.3)',2.2);g.beginPath();g.moveTo(15,10);g.quadraticCurveTo(30,13,34,25);g.strokeStyle='rgba(255,255,255,.45)';g.lineWidth=2.2;g.stroke();}
  else{g.beginPath();for(let i=0;i<16;i++){const a0=i*Math.PI/8-0.12,a1=a0+0.24,r=i%2?32:41;g.lineTo(Math.cos(a0)*r,Math.sin(a0)*r);g.lineTo(Math.cos(a1)*r,Math.sin(a1)*r);}g.closePath();fs(M(-40,-40,40,40),3);
    circ(0,0,25);g.fillStyle='#07110d';g.fill();g.strokeStyle=dk;g.lineWidth=2.4;g.stroke();for(const r of[8,15,22]){circ(0,0,r);g.strokeStyle=rgbaC(col,0.55);g.lineWidth=1.4;g.stroke();}
    g.beginPath();g.moveTo(0,0);g.arc(0,0,23,-1.3,-0.2);g.closePath();g.fillStyle=rgbaC(col,0.5);g.fill();circ(0,0,3.6);g.fillStyle='#fff';g.shadowColor=col;g.shadowBlur=10;g.fill();g.shadowBlur=0;
    for(let i=0;i<=ti;i++){circ(Math.cos(2.2+i*0.95)*16,Math.sin(2.2+i*0.95)*16,2.2);g.fillStyle='#fff';g.fill();}}
  g.restore();if(ci>=3){star(36,-38,ci>=4?9:7);star(-40,30,5);}if(ci>=4)star(-34,-40,5);if(ci>=5){star(40,34,6);star(-8,-48,3.5);}
  return cv.toDataURL();}
/* ---------- icons, drawn when first needed ----------
   Every plant, animal and weapon icon is a cut-out of its real 3D model: drawn once on black and once on white, alpha recovered from the difference.
   Drawing all ~300 at start used to take most of the loading time, so now an icon is drawn the first time something asks for it,
   a few per frame, and the rest are filled in quietly in the background. Until then a blank placeholder shows. */
const IC_BLANK='data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7',ICQ=[],ICQS=new Set();let icAll=null,icDirty=false;
function icWant(key){if(ICQS.has(key))return;ICQS.add(key);ICQ.unshift(key);}
const SICONS=[];const SICON=new Proxy(SICONS,{get(o,p){if(typeof p==='string'&&p.length<5&&p>='0'&&p<='9'){const v=o[p];if(v)return v;icWant('s'+p);return IC_BLANK;}return o[p];},set(o,p,v){o[p]=v;return true;}});
// icons render into their own offscreen target, so the game canvas is never resized (that used to stall the GPU every frame)
let IC_RT=null,IC_A=null,IC_B=null;const IC_SZ=320;
function icBegin(){const SZ=IC_SZ,ico=DynLayer({box:80,cyl:500,sph:600,cone:400,stem:80,rock:60,card:260,strip:360,gcard:260,glow:160}),cam=new THREE.OrthographicCamera(-1,1,1,-1,0.1,400),lit=[];
  if(!IC_RT){IC_RT=new THREE.WebGLRenderTarget(SZ,SZ,{depthBuffer:true});IC_RT.texture.encoding=THREE.sRGBEncoding;IC_A=new Uint8Array(SZ*SZ*4);IC_B=new Uint8Array(SZ*SZ*4);}
  for(const k in ico.m)ico.m[k].im.layers.set(1);cam.layers.set(1);scene.traverse(o=>{if(o.isLight&&!o.layers.test(cam.layers)){o.layers.enable(1);lit.push(o);}});
  const oldCol=new THREE.Color();renderer.getClearColor(oldCol);const oldA=renderer.getClearAlpha(),sm=renderer.shadowMap.autoUpdate,fog=scene.fog;renderer.shadowMap.autoUpdate=false;scene.fog=null;
  const a=document.createElement('canvas');a.width=a.height=SZ;return{SZ,ico,cam,lit,oldCol,oldA,sm,fog,a,ax:a.getContext('2d'),Y0:6000};}
function icEnd(C){for(const k in C.ico.m)scene.remove(C.ico.m[k].im);for(const o of C.lit)o.layers.disable(1);renderer.setRenderTarget(null);renderer.setClearColor(C.oldCol,C.oldA);renderer.shadowMap.autoUpdate=C.sm;scene.fog=C.fog;}
function icShot(C){const{SZ,ax,cam}=C;renderer.setRenderTarget(IC_RT);renderer.setClearColor(0x000000,1);renderer.clear();renderer.render(scene,cam);renderer.readRenderTargetPixels(IC_RT,0,0,SZ,SZ,IC_A);
  renderer.setClearColor(0xffffff,1);renderer.clear();renderer.render(scene,cam);renderer.readRenderTargetPixels(IC_RT,0,0,SZ,SZ,IC_B);renderer.setRenderTarget(null);
  const A=ax.createImageData(SZ,SZ),d=A.data,s1=IC_A,w=IC_B;let u0=SZ,u1=0,v0=SZ,v1=0;
  for(let y=0;y<SZ;y++){const ro=(SZ-1-y)*SZ*4,wo=y*SZ*4;for(let x=0;x<SZ;x++){const p=ro+x*4,q=wo+x*4;let al=255-((w[p]-s1[p])+(w[p+1]-s1[p+1])+(w[p+2]-s1[p+2]))/3;al=Math.max(al,Math.max(s1[p],s1[p+1],s1[p+2])*0.9);al=al<6?0:Math.min(255,al);
    if(al){const f=255/al;d[q]=Math.min(255,s1[p]*f);d[q+1]=Math.min(255,s1[p+1]*f);d[q+2]=Math.min(255,s1[p+2]*f);if(al>40){if(x<u0)u0=x;if(x>u1)u1=x;if(y<v0)v0=y;if(y>v1)v1=y;}}d[q+3]=al;}}
  ax.putImageData(A,0,0);return[u0,u1,v0,v1];}
function icSpecies(C,i){const sp=SPECIES[i],{ico,cam,Y0}=C;let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9,z1=-1e9,mdl=null;ico.begin();
  if(sp.animal){mdl=BUILD[sp.animal]();if(mdl.o)poseQuad(mdl,0.6,0.5,0);mdl.g.position.set(0,Y0,0);mdl.g.rotation.y=-0.9;mdl.g.traverse(o=>o.layers.set(1));scene.add(mdl.g);mdl.g.updateMatrixWorld(true);const bb=new THREE.Box3().setFromObject(mdl.g);x0=bb.min.x;x1=bb.max.x;y0=bb.min.y;y1=bb.max.y;z0=bb.min.z;z1=bb.max.z;}
  else sp.draw((kind,x,y,z,sx,sy,sz,...r)=>{const e=Math.max(sx,sy,sz)*0.75;x0=Math.min(x0,x-e);x1=Math.max(x1,x+e);y0=Math.min(y0,y-e*0.4);y1=Math.max(y1,y+e);z0=Math.min(z0,z-e);z1=Math.max(z1,z+e);ico.put(kind,x,y,z,sx,sy,sz,...r);},0,Y0,0,mulberry32(77+i));ico.end();
  const cx=(x0+x1)/2,cy=(y0+y1)/2,cz=(z0+z1)/2,R=Math.hypot(x1-x0,y1-y0,z1-z0)/2+0.3;cam.left=-R;cam.right=R;cam.top=R;cam.bottom=-R;cam.position.set(cx+60,cy+46,cz+86);cam.lookAt(cx,cy,cz);cam.updateProjectionMatrix();
  const[u0,u1,v0,v1]=icShot(C),out=document.createElement('canvas');out.width=out.height=128;if(u1>u0){const s=Math.max(u1-u0,v1-v0)*1.12+6,mx=(u0+u1)/2,my=(v0+v1)/2;out.getContext('2d').drawImage(C.a,mx-s/2,my-s/2,s,s,0,0,128,128);}
  SICONS[i]=out.toDataURL();if(mdl){scene.remove(mdl.g);if(typeof freeModel==='function')freeModel(mdl);}ico.begin();ico.end();}
function icWeapon(C,k,t,bs){const{cam,Y0}=C,m=wpnBuild(k,t,bs),wrap=new THREE.Group();if(k==='bow')m.rotation.y=Math.PI/2;wrap.add(m);wrap.rotation.set(0,k==='bow'?0:-0.5,k==='bow'?0.6:-0.78);wrap.position.set(0,Y0,0);wrap.traverse(o=>o.layers.set(1));scene.add(wrap);wrap.updateMatrixWorld(true);
  const bb=new THREE.Box3();wrap.traverse(o=>{if(o.isMesh&&!o.userData.nf)bb.expandByObject(o);});const c=bb.getCenter(new THREE.Vector3()),R=bb.getSize(new THREE.Vector3()).length()/2+0.2;cam.left=-R;cam.right=R;cam.top=R;cam.bottom=-R;cam.position.set(c.x+20,c.y+12,c.z+90);cam.lookAt(c);cam.updateProjectionMatrix();
  const[u0,u1,v0,v1]=icShot(C),cv=document.createElement('canvas');cv.width=cv.height=200;if(u1>u0){const sz=Math.max(u1-u0,v1-v0)*1.06+4,mx=(u0+u1)/2,my=(v0+v1)/2;cv.getContext('2d').drawImage(C.a,mx-sz/2,my-sz/2,sz,sz,0,0,200,200);}
  const key=k+t+(bs?'b':'');WREND[key]=cv;delete ICON[key];scene.remove(wrap);wpnFree(wrap);}
// once a frame: icons something asked for. The rest are only filled in while a menu is open (the game is paused then anyway).
function icPump(budget,fill){if(!ICQ.length&&!(fill&&icAll&&icAll.length))return;const t0=performance.now();let C=null,n=0;
  try{while(n===0||performance.now()-t0<budget){let key=ICQ.shift();if(key===undefined){if(!fill||!icAll||!icAll.length)break;key=icAll.pop();}
      if(key[0]==='s'?SICONS[+key.slice(1)]:WREND[key.split('|').slice(0,2).join('')+(key.split('|')[2]==='1'?'b':'')])continue;
      ICQS.add(key);n++;if(!C)C=icBegin();
      if(key[0]==='s'){const i=+key.slice(1);if(SPECIES[i])icSpecies(C,i);}else{const q=key.split('|');icWeapon(C,q[0],+q[1],q[2]==='1');}}}
  catch(e){console.error('icon',e);}finally{if(C){icEnd(C);icDirty=true;}}}
// the background fill: weapons first (shop and hotbar), then plants and animals
function icQueueAll(){const L=[];for(let i=SPECIES.length-1;i>=0;i--)L.push('s'+i);for(const k of KINDS5){for(let t=10;t>=0;t--)L.push(k+'|'+t+'|0');if(k==='sword'||k==='axe'||k==='rod')L.push(k+'|0|1');}icAll=L;}
// redraw what is on screen once new icons have arrived (at most a few times a second)
let icLast=0;function icRefresh(){const nw=performance.now()/1000;if(!icDirty||nw-icLast<0.3)return;icDirty=false;icLast=nw;hbKey='';if(bagOpen)bagRender();if(eqOpen&&!pfBusy)shopRender();}

for(const box of document.querySelectorAll('.embers')){let h='';for(let i=0;i<16;i++){const z=3+Math.random()*4;h+='<i style="left:'+(Math.random()*100).toFixed(1)+'%;width:'+z.toFixed(1)+'px;height:'+z.toFixed(1)+'px;--dx:'+((Math.random()-0.5)*160|0)+'px;animation-duration:'+(5+Math.random()*7).toFixed(1)+'s;animation-delay:-'+(Math.random()*12).toFixed(1)+'s"></i>';}box.innerHTML=h;}

/* ---------- toasts ---------- */
const toastEl=document.getElementById('toast');
function toast(html,kind){const d=document.createElement('div');d.className='chip';d.innerHTML=html;if(kind==='bad')d.style.borderColor='#ff6a5c';else if(kind==='good')d.style.borderColor='#9be7a8';toastEl.appendChild(d);
  while(toastEl.children.length>3)toastEl.firstChild.remove();setTimeout(()=>{d.style.transition='opacity .4s';d.style.opacity='0';setTimeout(()=>d.remove(),420);},2300);}

/* ---------- gathering ---------- */
// gathering puts the plant in the backpack and lifts it overhead; it earns nothing until it is planted on the base
function gUnlist(s){const i=GSP.indexOf(s);if(i>=0)GSP.splice(i,1);const a=gGrid.get(Math.floor(s.x/GCELL)*4096+Math.floor(s.z/GCELL));if(a){const j=a.indexOf(s);if(j>=0)a.splice(j,1);}}
function gCollect(s){const sp=SPECIES[s.sp];s.until=Infinity;gUnlist(s);if(!s.ev)setTimeout(()=>{gRespawn();gDirty=true;},(15000+Math.random()*30000)/evRegrow());gDirty=true;const first=!found[s.sp];found[s.sp]=1;inv[s.sp]=(inv[s.sp]||0)+1;sfx('pick',sp.rar);if(held!==s.sp)holdT=0;held=s.sp;
  const m=mutRoll(),firstVar=m&&!((foundMu[s.sp]|0)>>m&1);muGive(s.sp,m);if(m)foundMu[s.sp]=(foundMu[s.sp]|0)|(1<<m);META.g++;findShow(s.sp,m,first,firstVar);if(first||firstVar)titleCheck();if(bagOpen)bagRender();saveGame();}

/* ---------- applying equipment to stats and to the avatar ---------- */
function eqApply(){gelHud();const U=SHOP.up;ST={def:U.def|0,hp:100+(U.hp|0),atk:U.atk|0,spd:U.spd|0,block:0,auto:0};if(P.hp>ST.hp)P.hp=ST.hp;
  for(const g of player.gl)g.visible=false;player.shield.visible=false;
  {const it=eqItem('weapon');if(it)player.orb.material.color.set(it.basic?'#ffb86a':TIERS[it.tier].c).convertSRGBToLinear();}wKey='?';
  hbKey='';eqRender();saveGame();}
let eqOpen=false,bagOpen=false;const eqSheet=document.getElementById('eqSheet'),eqStatsEl=document.getElementById('eqStats'),eqListEl=document.getElementById('eqList');
function eqRender(enter){const cs=coins.toLocaleString();if(bagOpen)bagRender();if(!eqOpen)return;document.getElementById('eqCoins').textContent=cs;if(!pfBusy)shopRender(enter);}
function toggleEq(v){const was=eqOpen;eqOpen=v===undefined?!eqOpen:v;if(eqOpen&&bagOpen)toggleBag(false);eqSheet.classList.toggle('open',eqOpen);if(eqOpen){checkUnlocks();if(!was)sfx('ui');eqRender(!was);}else view.focus();}
document.getElementById('eqBar').addEventListener('click',()=>toggleEq(true));
document.getElementById('eqClose').addEventListener('click',()=>toggleEq(false));
eqSheet.addEventListener('click',e=>{if(e.target===eqSheet)toggleEq(false);});
{let h='';for(let i=0;i<22;i++)h+='<i style="left:'+(3+Math.random()*94).toFixed(1)+'%;top:'+(3+Math.random()*94).toFixed(1)+'%;--dx:'+((Math.random()-0.5)*90|0)+'px;--dy:'+((Math.random()-0.5)*90|0)+'px;animation-duration:'+(4+Math.random()*5).toFixed(1)+'s;animation-delay:-'+(Math.random()*6).toFixed(1)+'s"></i>';document.getElementById('eqFlies').innerHTML=h;}

/* ---------- backpack: a slot grid of what you actually carry, plus the codex of every species ---------- */
let bagTab=0,bagSel=null,bagHot=null;const HSLOT=['weapon','axe','rod','pet'],HNAME=['Weapon','Axe','Fishing rod','Pet'],hkey=i=>i>=3?'0':(slotOf(HSLOT[i])>=0?String(slotOf(HSLOT[i])+1):'–');
const ikey=it=>WT[it.t].slot==='pet'?'0':(hbMap.indexOf(roleOf(it.t))>=0?String(hbMap.indexOf(roleOf(it.t))+1):null);
function equipTo(id){const it=itemById(id);if(!it)return;SHOP.load[WT[it.t].slot]=id;sfx('equip');eqApply();saveGame();if(typeof hbKey!=='undefined')hbKey='';}
function hotHtml(it,i){return'<button class="slot hot'+(it?' has':'')+(bagHot===i?' hsel':'')+'" data-hs="'+i+'" style="--rc:'+(it?it.col:'#5a6a5a')+'" aria-label="Hotbar slot '+hkey(i)+'"><kbd>'+hkey(i)+'</kbd>'+(it?'<img src="'+it.img+'" alt="" draggable="false">':'<em>'+HNAME[i]+'</em>')+'</button>';}const bagOverlay=document.getElementById('bagOverlay'),invInfo=document.getElementById('invInfo');
function slotHtml(it){if(!it)return'<button class="slot" tabindex="-1" aria-hidden="true"></button>';const sel=bagSel===it.id?' sel':'';
  return'<button class="slot has'+sel+'" style="--rc:'+it.col+'" data-id="'+it.id+'" aria-label="'+it.name+(it.n>1?' x'+it.n:'')+'"><img src="'+it.img+'" alt="">'+(it.n>1?'<b>'+it.n+'</b>':'')+'</button>';}
function gearItem(it){return{id:'g:'+it.id,gid:it.id,name:itemName(it),col:it.basic?'#a99a84':TIERS[it.tier].u,img:itemImg(it),n:1,sub:WT[it.t].slot.toUpperCase()+' · '+itemStat(it),text:WT[it.t].desc};}
function invItems(){const hot=['weapon','axe','rod','pet'].map(s=>eqItem(s)?gearItem(eqItem(s)):null),items=[],on=new Set(Object.values(SHOP.load));
  // every weapon and tool you own is in the backpack too (best first); tap one and Equip it
  SHOP.items.filter(it=>!on.has(it.id)).sort((a,b)=>(b.basic?-1:b.tier)-(a.basic?-1:a.tier)||a.t.localeCompare(b.t)).forEach(it=>items.push(gearItem(it)));
  SPECIES.map((s,i)=>i).filter(i=>inv[i]>0).sort((a,b)=>SPECIES[b].rar-SPECIES[a].rar||SPECIES[b].val-SPECIES[a].val).forEach(i=>{const s=SPECIES[i];
    items.push({id:'s:'+i,sp:i,name:s.nm,col:RARCSS[s.rar],img:SICON[i],n:inv[i],sub:s.sell?'Sells for '+s.sell+' each, once':s.sapling?'Plant it in the Tree grove of your zoo and it grows into a tree':RAR[s.rar]+' '+(s.animal?'animal · earns '+s.val+' every 5 s in your zoo':(s.fish?'fish':s.fungus?'fungus':'plant')+' · earns '+s.val+' every 5 s on a bed in your zoo'),text:muText(i)+s.fact});});
  return{hot,items};}
// the Equip button for a weapon or tool: it always goes into its own hotbar slot (weapons 1, axe 2, rod 3)
function gearBtn(gid){const it=itemById(gid),si=HSLOT.indexOf(WT[it.t].slot),on=SHOP.load[HSLOT[si]]===gid;if(on)return'<button class="act" data-gid="'+gid+'">Unequip</button>';
  const k=ikey(it);return'<button class="act" data-eq="'+gid+'">'+(k?'Equip · slot '+k:'Equip')+'</button>';}
function bagRender(){document.getElementById('bagCoins').textContent=coins.toLocaleString();for(const b of document.querySelectorAll('#bagTabs button'))b.setAttribute('aria-selected',(+b.dataset.tab)===bagTab);
  document.getElementById('invPanel').hidden=bagTab!==0;document.getElementById('codexPanel').hidden=bagTab!==1;
  if(bagTab===0){const I=invItems(),all=I.hot.concat(I.items),slots=Math.max(36,Math.ceil(I.items.length/18)*18);let h='';for(let i=0;i<slots;i++)h+=slotHtml(I.items[i]);
    document.getElementById('invHot').innerHTML=I.hot.map(hotHtml).join('');document.getElementById('invGrid').innerHTML=h;const it=all.find(x=>x&&x.id===bagSel);
    if(!it&&bagHot!==null){const cur=eqItem(HSLOT[bagHot]);invInfo.innerHTML='<div><h4>Slot '+hkey(bagHot)+' · '+HNAME[bagHot]+'</h4><p>'+(cur?'Now: '+itemName(cur)+'. ':'Empty. ')+'Pick a '+HNAME[bagHot].toLowerCase()+' below and press Equip to put it here; the one in the slot goes back into your backpack.</p></div>'+(cur?'<button class="act" data-gid="'+cur.id+'">Unequip</button>':'');}
    else if(!it){let total=0,kinds=0;for(const k in inv)if(inv[k]>0){kinds++;total+=inv[k];}const gear=SHOP.items.length;invInfo.innerHTML='<div><h4>'+(total||gear>3?(total?total+' carried · '+kinds+' kinds':'')+(total&&gear?' · ':'')+gear+' weapons and tools':'Your backpack is empty')+'</h4><p>'+(total||gear>3?'Tap a slot: Hold a plant and carry it to your zoo, or Equip a weapon or tool.':'Walk up to a glowing plant or mushroom and gather it.')+'</p></div>';}
    else invInfo.innerHTML='<img src="'+it.img+'" alt=""><div><h4 style="color:'+it.col+'">'+it.name+(it.n>1?' ×'+it.n:'')+'</h4><p>'+it.sub+'</p><p>'+it.text+'</p></div>'+(it.gid?gearBtn(it.gid):(SPECIES[it.sp].sell?'<button class="act" data-sell="'+it.sp+'">Sell all · +'+(SPECIES[it.sp].sell*it.n).toLocaleString()+'</button>':'<button class="act" data-sp="'+it.sp+'">'+(held===it.sp?'Put away':'Hold')+'</button>'));}
  else{let nf=0;for(const k in found)if(SPECIES[k]&&!SPECIES[k].misc&&!SPECIES[k].retired)nf++;
    document.getElementById('bagSum').innerHTML=indexHead();
    const order=SPECIES.map((s,i)=>i).filter(i=>!SPECIES[i].misc&&(!SPECIES[i].retired||found[i])).sort((a,b)=>SPECIES[a].rar-SPECIES[b].rar||(SPECIES[a].animal?2:SPECIES[a].fish?1:0)-(SPECIES[b].animal?2:SPECIES[b].fish?1:0)||(SPECIES[a].rank|0)-(SPECIES[b].rank|0));let h='';
    for(const i of order){const s=SPECIES[i],n=found[i]?1:0,where=s.animal?'the wild. Defeat one and gather the body':s.fish?(s.sea?'the sea':'rivers, lakes and swamps')+', by fishing':s.water?'floating on swamp and lake water':s.bio.map(b=>ZONE_NAME[b]).join(', ');
      h+=n?'<div class="sp" style="--rc:'+RARCSS[s.rar]+'"><img src="'+SICON[i]+'" alt=""><span>'+s.nm+'<i>'+s.sci+'</i></span><b>'+RAR[s.rar]+' · '+s.val+' '+COIN+' / 5s</b><p>'+s.fact+' Found in: '+where+'.</p>'+varBadges(i)+'</div>'
         :'<div class="sp lock" style="--rc:'+RARCSS[s.rar]+'"><img src="'+SICON[i]+'" alt=""><span>???<i>'+(s.animal?'animal':s.fish?'fish':s.fungus?'fungus':'plant')+'</i></span><b>'+RAR[s.rar]+'</b><p>Not found yet. Look in: '+where+'.</p></div>';}
    document.getElementById('bagList').innerHTML=h;}}
function toggleBag(v){const was=bagOpen;bagOpen=v===undefined?!bagOpen:v;document.body.classList.toggle('bagopen',bagOpen);if(bagOpen&&eqOpen)toggleEq(false);bagOverlay.classList.toggle('open',bagOpen);if(bagOpen){if(!was)sfx('ui');bagRender();}else view.focus();}
document.getElementById('btnBag').addEventListener('click',()=>toggleBag(true));
document.getElementById('btnBagClose').addEventListener('click',()=>toggleBag(false));
document.getElementById('bagTabs').addEventListener('click',e=>{const b=e.target.closest('button');if(b){bagTab=+b.dataset.tab;sfx('ui');bagRender();}});
document.getElementById('invPanel').addEventListener('click',e=>{const a=e.target.closest('.act');if(a){if(a.dataset.eq!==undefined){const id=+a.dataset.eq,it=itemById(id);if(bagHot!==null&&bagHot<3&&WT[it.t].slot!=='pet'){const n=hbMap.indexOf(roleOf(eqItem(HSLOT[bagHot])?eqItem(HSLOT[bagHot]).t:HSLOT[bagHot]));if(n>=0){hbPutKind(n,it.t,id);bagHot=null;bagSel=null;bagRender();return;}}
    equipTo(id);const k=ikey(it);toast('Equipped '+itemName(it)+(k?' · slot '+k:''));bagHot=null;bagSel=null;bagRender();return;}if(a.dataset.sell!==undefined){sellAll(+a.dataset.sell);bagRender();return;}if(a.dataset.sp!==undefined){const i=+a.dataset.sp;if(held===i)putAway();else{holdPlant(i);toggleBag(false);return;}bagRender();}else{equipItem(+a.dataset.gid);bagRender();}return;}const hs=e.target.closest('[data-hs]');if(hs){const i=+hs.dataset.hs;bagHot=bagHot===i?null:i;bagSel=null;sfx('ui');bagRender();return;}
  const b=e.target.closest('.slot.has');if(b){bagSel=bagSel===b.dataset.id?null:b.dataset.id;sfx('ui');bagRender();}});

/* ---------- damage taken ---------- */
const hurtEl=document.getElementById('hurt'),deadEl=document.getElementById('dead');let camShake=0;
function hurt(dmg,A,S){if(P.dead||P.inv>0)return;
  if(ST.block&&Math.random()*100<ST.block){P.inv=0.5;sfx('block');toast('Your shield blocked the '+S.name.toLowerCase(),'good');return;}
  const real=Math.max(1,Math.round(dmg*100/(100+ST.def)));P.hp-=real;P.inv=0.75;P.lastHit=time;camShake=0.45;
  const dx=P.x-A.x,dz=P.z-A.z,l=Math.hypot(dx,dz)||1;P.kx=dx/l*24;P.kz=dz/l*24;if(!P.swim){P.vy=18;P.onGround=false;}
  hurtEl.classList.remove('poison');hurtEl.style.transition='none';hurtEl.style.opacity='1';void hurtEl.offsetWidth;hurtEl.style.transition='';hurtEl.style.opacity='0';
  sfx('hurt');toast(S.a+' '+S.verb+' · −'+real,'bad');if(S.poison)P.poison={t:S.poison[0],dps:S.poison[1],by:'the '+S.name.toLowerCase()};
  if(P.hp<=0)die('Killed by '+S.a.toLowerCase());}
function die(why){if(P.dead)return;P.dead=true;P.hp=0;P.poison=null;P.deadT=2.8;const lost=dropHeld();if(lost)why+=' · you dropped your '+lost+' where you fell';document.getElementById('deadWhy').textContent=why;deadEl.classList.add('on');sfx('die');}
function respawn(){teleport(SITES.spawn.x,SITES.spawn.z);P.hp=ST.hp;P.air=8;P.drown=0;P.dead=false;P.inv=2;P.kx=P.kz=0;deadEl.classList.remove('on');}

/* ---------- dealing damage ---------- */
const ASTAT={tiger:{hp:160,coin:120,r:3.6},boar:{hp:80,coin:40,r:2.7},cobra:{hp:40,coin:35,r:1.8},croc:{hp:200,coin:110,r:4.2},komodo:{hp:120,coin:80,r:3.3},shark:{hp:240,coin:160,r:4.5}};for(const k in FAUNA)ASTAT[k]={hp:FAUNA[k][0],coin:FAUNA[k][1],r:FAUNA[k][2]};for(const k in TSTAT){ASTAT[k].hp=TSTAT[k].hp;ASTAT[k].coin=TSTAT[k].coin;}
let atkCd=0,atkMax=1,foe=null,foeT=0;const shots=[],shotPool=[];
function setCd(x){atkCd=x;atkMax=x;}
// staged swings: wind-up, strike, follow-through. Damage and sounds fire at set moments of the swing, so the hit lands on impact.
const ANIM={axe:{dur:0.7,whoosh:0.33,hit:0.44},slash:{dur:0.5,whoosh:0.13,hit:0.2},stab:{dur:0.32,whoosh:0.08,hit:0.15},thrust:{dur:0.6,whoosh:0.24,hit:0.32}};
function startAnim(type,hitFn){const D=ANIM[type];P.combo=(P.combo|0)+1;P.anim={type,dur:D.dur,t:0,side:P.combo%2,ev:[[D.whoosh,()=>sfx('swing')],[D.hit,hitFn]],fired:0};}
function animTick(dt){const A=P.anim;if(!A)return;if(P.dead){P.anim=null;return;}A.t+=dt;while(A.fired<A.ev.length&&A.t>=A.ev[A.fired][0]){A.ev[A.fired][1]();A.fired++;}if(A.t>=A.dur)P.anim=null;}
function axeSwing(){const it=eqItem('axe');if(!it||atkCd>0||P.dead)return;held=-1;setCd(0.85);
  startAnim('axe',()=>{meleeHit(5*tmul(it)*(1+ST.atk/100),5.2);const T=nearTree();if(T){chopCd=0;chopTree(T);camShake=Math.max(camShake,0.22);}else slashAdd(5.2,it.basic?'#ffffff':TIERS[it.tier].c);});}
function hitAnimal(A,dmg){if(A.deadT)return;if(P.gelT>0)dmg*=P.gelA;if(A.hp===undefined)A.hp=ASTAT[A.t].hp;A.hp-=dmg;A.aggro=8;if(A.state==='idle'||A.state==='return'){A.state=SPEC[A.t].shy?'flee':'chase';A.st=0;}
  const dx=A.x-P.x,dz=A.z-P.z,l=Math.hypot(dx,dz)||1,nx=A.x+dx/l*1.6,nz=A.z+dz/l*1.6;if(okA(A,nx,nz)){A.x=nx;A.z=nz;}
  sfx('hit');foe=A;foeT=4;if(A.hp<=0){sfx('kill');A.deadT=time+240;A.fall=0;A.taken=false;animalDied(A);toast(SPEC[A.t].name+' is down. Gather the body and carry it to your zoo.','good');foe=null;}}
function playerAttack(){if(P.dead||atkCd>0)return;hbGel=-1;if(held<0&&toolAttack())return;if(held>=0||hbSel!==0){held=-1;hbSel=0;fishStop();}shopAttack();}   // attacking always draws your weapon
const arrowMat=new THREE.MeshLambertMaterial({color:LC(0x6b4a2b)});
function shotsUpdate(dt){for(let i=shots.length-1;i>=0;i--){const s=shots[i];s.life-=dt;let done=s.life<=0;
    if(s.A&&!s.A.deadT){const tx=s.A.x-s.x,ty=s.A.y+1.4-s.y,tz=s.A.z-s.z,l=Math.hypot(tx,ty,tz)||1;s.vx=tx/l;s.vy=ty/l;s.vz=tz/l;if(l<2.4+s.sp*dt){done=true;
        if(s.aoe){for(const A of ANIMALS)if(A.on&&!A.deadT&&Math.hypot(A.x-s.A.x,A.z-s.A.z)<s.aoe)hitAnimal(A,s.dmg);}else{hitAnimal(s.A,s.dmg);if(s.venom)s.A.venom={t:5,dps:s.venom};}}}
    s.x+=s.vx*s.sp*dt;s.y+=s.vy*s.sp*dt;s.z+=s.vz*s.sp*dt;if(done)shots.splice(i,1);}
  for(let i=0;i<Math.max(shots.length,shotPool.length);i++){let m=shotPool[i];if(i>=shots.length){if(m)m.visible=false;continue;}
    if(!m){m=new THREE.Mesh(bodyGeo,arrowMat);scene.add(m);shotPool[i]=m;}const s=shots[i];m.visible=true;m.position.set(s.x,s.y,s.z);lookV.set(s.x+s.vx,s.y+s.vy,s.z+s.vz);m.lookAt(lookV);
    if(s.kind==='bow'){m.material=arrowMat;m.scale.set(0.07,0.07,1.2);}else{m.material=player.orb.material;const r=0.55+Math.sin(time*30)*0.1;m.scale.set(r,r,r);}}}

