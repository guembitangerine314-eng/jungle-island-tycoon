/* =====================================================================
   instanced world pieces
   kinds: box/cyl/sph = built parts, trunk/stem = bark, rock, card/strip = foliage
   ===================================================================== */
const boxGeo=new THREE.BoxGeometry(1,1,1),cylGeo=new THREE.CylinderGeometry(1,1,1,10),sphGeo=new THREE.SphereGeometry(1,10,7);
// trunk profile: a flared root collar, a slight belly, and a taper; 14 sides so it reads round up close
const trunkGeo=new THREE.LatheGeometry([[1.95,0],[1.5,0.018],[1.24,0.05],[1.08,0.1],[1.0,0.2],[0.96,0.45],[0.9,0.7],[0.8,1]].map(p=>new THREE.Vector2(p[0],p[1])),14);
const stemGeo=new THREE.CylinderGeometry(0.85,1,1,7,1,true);stemGeo.translate(0,0.5,0);
// distant stand-ins: the same trunk and ball with fewer sides, used past the nearest chunks and in the shadow map
const trunkLo=new THREE.LatheGeometry([[1.95,0],[1.24,0.05],[1.0,0.2],[0.9,0.7],[0.8,1]].map(p=>new THREE.Vector2(p[0],p[1])),7),sphLo=new THREE.SphereGeometry(1,6,4);
const rockGeo=(function(){const g=new THREE.SphereGeometry(1,12,9),p=g.attributes.position;
  for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i),z=p.getZ(i),n=fbm(x*1.3+7+y*0.9,z*1.3+3-y*0.7,301,3),m=vnoise(x*3.1+y*2.3,z*3.1-y*1.7,302),k=0.72+n*0.5+(m-0.5)*0.16;p.setXYZ(i,x*k,y*k*0.85,z*k);}
  g.computeVertexNormals();return g;})();
const cardGeo=new THREE.PlaneGeometry(1,1);cardGeo.translate(0,0.5,0);
// arched strip for fronds and big leaves: grows up from its base and bows over toward -z, edges drooping
const stripGeo=(function(){const g=new THREE.PlaneGeometry(1,1,2,4),p=g.attributes.position,bend=1.55;
  for(let i=0;i<p.count;i++){const x=p.getX(i),t=p.getY(i)+0.5,ph=bend*t,dr=Math.abs(x)*0.24*(0.35+t);p.setXYZ(i,x,Math.sin(ph)/bend-dr*Math.sin(ph),-(1-Math.cos(ph))/bend-dr*Math.cos(ph));}return g;})();
const KIND={puff:[puffGeo,puffMat],gtrunk:[trunkGeo,gbarkMat],gstem:[stemGeo,gbarkMat],box:[boxGeo,partMat],cyl:[cylGeo,partMat],sph:[sphGeo,partMat],cone:[coneGeo,partMat],trunk:[trunkGeo,barkMat],stem:[stemGeo,barkMat],rock:[rockGeo,rockMat],card:[cardGeo,leafMat],strip:[stripGeo,leafMat],grass:[cardGeo,leafMat]};
const LODS={puff:[puffGeo,puffMid,puffLo,puffFar],gtrunk:[trunkGeo,trunkLo],trunk:[trunkGeo,trunkLo],sph:[sphGeo,sphLo]};

const CH=24,CHS=2*WORLD/CH,chunks=[];
for(let j=0;j<CH;j++)for(let i=0;i<CH;i++)chunks.push({k:{},cx:-WORLD+(i+0.5)*CHS,cz:-WORLD+(j+0.5)*CHS,group:null});
const dummy=new THREE.Object3D(),tc=new THREE.Color();
function chunkAt(x,z){let i=Math.floor((x+WORLD)/CHS),j=Math.floor((z+WORLD)/CHS);i=i<0?0:i>CH-1?CH-1:i;j=j<0?0:j>CH-1?CH-1:j;return chunks[j*CH+i];}
// every instance remembers which tree (if any) it belongs to, so felling a tree can hide exactly its own trunk, branches and leaves
let curTree=0,treeSeq=0;const TREES=[];
function put(kind,x,y,z,sx,sy,sz,hex,ry,rx,rz,f,tile){const c=chunkAt(x,z);let a=c.k[kind];if(!a)a=c.k[kind]={m:[],c:[],g:[],t:tile===undefined?null:[]};a.g.push(curTree);
  dummy.position.set(x-c.cx,y,z-c.cz);dummy.rotation.set(rx||0,ry||0,rz||0,'YXZ');dummy.scale.set(sx,sy,sz);dummy.updateMatrix();
  const e=dummy.matrix.elements;for(let k=0;k<16;k++)a.m.push(e[k]);tc.setHex(hex).convertSRGBToLinear();const m=f===undefined?1:f;a.c.push(tc.r*m,tc.g*m,tc.b*m);
  if(a.t)a.t.push(tile%4,tile>>2);}
const addBox=(x,y,z,sx,sy,sz,hex,ry,rx,rz,f)=>put('box',x,y,z,sx,sy,sz,hex,ry,rx,rz,f);
const addCyl=(x,y,z,r,h,hex,ry,rx,rz,f)=>put('cyl',x,y,z,r,h,r,hex,ry,rx,rz,f);
const stem=(x,y,z,r,len,hex,ry,rx,f)=>put('stem',x,y,z,r,len,r,hex,ry,rx,0,f);
// a leaf card whose centre sits at p, yawed ry and tipped rx from vertical
function leafCard(px,py,pz,w,h,tile,hex,f,ry,rx){const oy=Math.cos(rx)*h*0.5,oh=Math.sin(rx)*h*0.5;put('card',px-Math.sin(ry)*oh,py-oy,pz-Math.cos(ry)*oh,w,h,1,hex,ry,rx,0,f,tile);}

/* ---------- collision data ---------- */
const colGrid=new Map(),CG_S=20;
const camGrid=new Map();
function addCamBlock(x,z,r,h){const k=Math.floor(x/CG_S)*4096+Math.floor(z/CG_S);let a=camGrid.get(k);if(!a){a=[];camGrid.set(k,a);}a.push(x,z,r,h);}
function addTrunk(x,z,r){addCollider(x,z,r);addCamBlock(x,z,r,24);if(curTree){TREES.push({id:curTree,x,z,r,hp:0,down:0});curTree=0;}}
function addCollider(x,z,r){const k=Math.floor(x/CG_S)*4096+Math.floor(z/CG_S);let a=colGrid.get(k);if(!a){a=[];colGrid.set(k,a);}a.push(x,z,r);}
const platforms=[];
function addPlatform(x,z,hw,hd,ry,top,bot){platforms.push({x,z,hw,hd,c:Math.cos(ry||0),s:Math.sin(ry||0),top,bot,rad:Math.hypot(hw,hd)+2});}
const noGrow=[];   // keep-out circles for vegetation
let ZR=null;   // the placed zoo's footprint: nothing grows inside it
const blockedVeg=(x,z)=>{if(ZR&&x>ZR.x0&&x<ZR.x1&&z>ZR.z0&&z<ZR.z1)return true;for(const o of noGrow)if((x-o.x)*(x-o.x)+(z-o.z)*(z-o.z)<o.r*o.r)return true;return false;};
const LANDMARKS=[];
const animated=[];

/* ---------- plants ---------- */
const TINT={jungle:[0xffffff,0xeaffd8,0xdcffc0,0xf6ffc8],deep:[0xc4e0b8,0xb4d8a8,0xd0ecc0],olive:[0xcfcf9e,0xbabd8c,0xd6d4a4],dry:[0xece4a4,0xdcdc94]};
const BARK=[0xffffff,0xd9cfc4,0xc9c6b4,0xe6d6c2,0xb9c2a6];
// Grow a Garden canopy: one big ball of leaves, a ring of smaller ones around it and a cap on top, all one colour family
const PUFF={jungle:[0x50c23c,0x48b636,0x5acb46,0x42ac36,0x64d24e],deep:[0x3fae3a,0x379f39,0x46b842,0x2f9440,0x50c046],olive:[0x8fcc4a,0x9ad452,0x84c246],cloud:[0x4cbf78,0x58c886,0x44b070],
  bloom:[0xff9cc8,0xffb0d6,0xf6e05a,0xffc24a,0xb48cff],fruit:[0xff4a3a,0xffa52a,0xffe04a,0xff6fa8,0x9a5ad8]};
function puffCanopy(cx,cy,cz,Rr,pal,n,flat,fruit){flat=flat||0.78;const base=pick(pal),ry=R()*6.283;put('puff',cx,cy,cz,Rr,Rr*flat,Rr,base,ry,0,0,0.95+R()*0.1);
  for(let i=0;i<n;i++){const a=ry+i*6.283/n+(R()-0.5)*0.6,d=Rr*(0.62+R()*0.16),s=Rr*(0.5+R()*0.2);put('puff',cx+Math.cos(a)*d,cy-Rr*(0.12+R()*0.18),cz+Math.sin(a)*d,s,s*flat*1.05,s,R()<0.75?base:pick(pal),R()*6.283,0,0,0.86+R()*0.2);}
  put('puff',cx+(R()-0.5)*Rr*0.3,cy+Rr*flat*0.55,cz+(R()-0.5)*Rr*0.3,Rr*0.58,Rr*0.58*flat,Rr*0.58,base,R()*6.283,0,0,1.06);
  if(fruit){const fc=pick(PUFF.fruit);for(let i=0,m=5+(R()*4|0);i<m;i++){const a=R()*6.283,e=-0.2-R()*0.5,d=Rr*(0.9+R()*0.15);put('sph',cx+Math.cos(a)*Math.cos(e)*d,cy+Math.sin(e)*d*flat,cz+Math.sin(a)*Math.cos(e)*d,Rr*0.085,Rr*0.1,Rr*0.085,fc,0,0,0,1.1);}}}
function canopy(cx,cy,cz,rad,radY,n,tile,pal,cs){for(let i=0;i<n;i++){const a=R()*6.283,u=R()*1.75-0.75,q=Math.sqrt(1-Math.min(1,u*u)),k=0.5+0.5*R();
    const s=cs*(0.8+R()*0.45),top=u>0.45,rx=top?(R()<0.5?1:-1)*(0.95+R()*0.55):(R()-0.5)*2.3;
    leafCard(cx+Math.cos(a)*q*rad*k,cy+u*radY*k,cz+Math.sin(a)*q*rad*k,s,s,tile,pick(pal),0.5+0.5*(u*0.5+0.5)+R()*0.14,R()*6.283,rx);}}
const pick2=(a,h)=>a[Math.floor((h*7.13)%1*a.length)%a.length];
const FLOW=[0xffffff,0xffb0d4,0xfff09a,0xd0b8ff,0xff9a8a,0xa8e0ff];
function flowers(x,z,g){const c=pick(FLOW);for(let i=0,n=4+(R()*4|0);i<n;i++){const px=x+(R()-0.5)*5,pz=z+(R()-0.5)*5;leafCard(px,getHeight(px,pz)+0.9,pz,2.3,2.1,5,R()<0.75?c:pick(FLOW),1.15,R()*6.283,(R()-0.5)*0.3);}}
function liana(x,y,z,len){put('stem',x,y,z,0.13+R()*0.1,len,0.13,0x8a7a66,R()*6,Math.PI+(R()-0.5)*0.08,(R()-0.5)*0.08,0.8);}
const GBARK=[0x7a5436,0x6e4a30,0x86603e,0x704c32];
const gst=(x,y,z,r,len,hex,ry,rx,f)=>put('gstem',x,y,z,r,len,r,hex,ry,rx,0,f);
// lowest ground under a trunk's flare, so trunks on slopes reach the ground on the downhill side too
function gLow(x,z,r){let m=getHeight(x,z);for(let k=0;k<12;k++){const a=k*0.5236;for(const f of[0.5,1])m=Math.min(m,getHeight(x+Math.cos(a)*r*f,z+Math.sin(a)*r*f));}return m;}
let HK=1;   // canopy height factor of the patch of forest being planted
function jungleTree(x,z,g,deep){curTree=++treeSeq;const Ht=((deep?40:28)+R()*18)*HK,tr=(1.0+R()*0.9)*(deep?1.2:1),cr=(deep?13:11)+R()*6,pal=deep?TINT.deep:TINT.jungle,bk=pick(GBARK);
  {const gl=gLow(x,z,tr*2.2);put('gtrunk',x,gl-0.9,z,tr,Ht+3.2+(g-gl),tr,bk,R()*6,(R()-0.5)*0.07,(R()-0.5)*0.07,0.85+R()*0.3);}
  const nb=2+(R()*2|0);for(let i=0;i<nb;i++)gst(x,g+Ht*(0.6+R()*0.28),z,tr*0.36,cr*(0.7+R()*0.4),bk,R()*6.283,0.7+R()*0.55,0.8);
  {const bl=!deep&&R()<0.07;puffCanopy(x,g+Ht+cr*0.22,z,cr*0.74,bl?PUFF.bloom:deep?PUFF.deep:PUFF.jungle,deep?5:4,0.8,!bl&&R()<0.28);}
  if(R()<0.45)for(let i=0;i<1+(R()*2|0);i++){const a=R()*6.283,d=cr*(0.3+R()*0.5),l=Ht*(0.35+R()*0.5);liana(x+Math.cos(a)*d,g+Ht,z+Math.sin(a)*d,l);}
  {const h0=hash2(Math.round(x*3),Math.round(z*3),811),nr=4+(h0*3|0);for(let k=0;k<nr;k++){const a=k*6.283/nr+h0*6,d=tr*(2.1+hash2(k,Math.round(x),812)*0.9);gst(x+Math.cos(a)*d,Math.min(g,getHeight(x+Math.cos(a)*d,z+Math.sin(a)*d))-1,z+Math.sin(a)*d,tr*0.36,tr*(3.6+hash2(k,Math.round(z),813)*1.6),bk,Math.atan2(-Math.cos(a),-Math.sin(a)),0.58,0.78);}
    for(let k=0;k<3;k++){const a=h0*9+k*2.1;gst(x,g+Ht*(0.42+k*0.13),z,tr*0.24,cr*(0.45+hash2(k,Math.round(x),814)*0.4),bk,a,1.0+hash2(k,Math.round(z),815)*0.4,0.75);}
    for(let k=0;k<2;k++){const a=h0*5+k*3.3;put('strip',x+Math.cos(a)*tr*0.85,g+Ht*(0.25+k*0.2),z+Math.sin(a)*tr*0.85,2.2,5,5,pick2(pal,k+h0),Math.atan2(-Math.cos(a),-Math.sin(a)),-(0.6+k*0.3),0,0.9,2);}}
  addTrunk(x,z,tr+0.3);shadeGround(x,z,cr*0.72,0.88);}
function giantTree(x,z,g){curTree=++treeSeq;const Ht=(78+R()*28)*Math.min(1.2,HK),tr=4.2+R()*1.8,bk=pick(GBARK);
  {const gl=gLow(x,z,tr*2.2);put('gtrunk',x,gl-1.4,z,tr,Ht+4.2+(g-gl),tr,bk,R()*6,0,0,0.85+R()*0.25);}
  for(let k=0;k<5;k++){const a=k*1.2566+R()*0.5;put('gtrunk',x+Math.cos(a)*tr*0.95,Math.min(g,getHeight(x+Math.cos(a)*tr*2.5,z+Math.sin(a)*tr*2.5))-0.8,z+Math.sin(a)*tr*0.95,0.75,15+R()*8,3.4,bk,Math.PI/2-a,-0.2,0,0.8);}
  for(let i=0;i<5;i++)gst(x,g+Ht*(0.62+R()*0.3),z,tr*0.3,20+R()*12,bk,R()*6.283,0.75+R()*0.5,0.8);
  puffCanopy(x,g+Ht+6,z,22+R()*5,PUFF.deep,8,0.72);puffCanopy(x,g+Ht*0.8,z,12,PUFF.deep,4,0.7);
  for(let i=0;i<4;i++){const a=R()*6.283;put('strip',x+Math.cos(a)*tr*0.9,g+10+R()*30,z+Math.sin(a)*tr*0.9,2.6,6.5,6.5,pick(TINT.jungle),Math.atan2(-Math.cos(a),-Math.sin(a)),-(0.5+R()*0.5),0,0.9,2);}
  for(let i=0;i<4;i++){const a=R()*6.283,d=8+R()*16;liana(x+Math.cos(a)*d,g+Ht,z+Math.sin(a)*d,Ht*(0.4+R()*0.5));}
  addTrunk(x,z,tr+1.2);shadeGround(x,z,30,0.8);}
function understory(x,z,g,pal){curTree=++treeSeq;const Ht=(9+R()*8)*HK,tr=0.35+R()*0.3;{const gl=gLow(x,z,tr*1.3);put('gstem',x,gl-0.5,z,tr,Ht+1.1+(g-gl),tr,pick(GBARK),R()*6,(R()-0.5)*0.25,0,0.9);}
  puffCanopy(x,g+Ht+1.6,z,3.4+R()*1.8,pal===TINT.deep?PUFF.deep:PUFF.jungle,3,0.85,R()<0.2);addTrunk(x,z,tr+0.2);shadeGround(x,z,5,0.9);}
function palm(x,z,g){curTree=++treeSeq;const Ht=24+R()*16,lean=R()*6.283,L=0.14+R()*0.24,segs=5,sl=Ht/segs;let px=x,py=gLow(x,z,1.6)-0.7,pz=z,r=0.95+R()*0.25;
  for(let i=0;i<segs;i++){const t=L*(i+0.5)/segs*1.7;stem(px,py,pz,r,sl*1.05,0xd8cdb8,Math.PI/2-lean,t,0.95);px+=Math.sin(t)*Math.cos(lean)*sl;py+=Math.cos(t)*sl;pz+=Math.sin(t)*Math.sin(lean)*sl;r*=0.87;}
  for(let k=0;k<13;k++){const ry=k*0.4833+R()*0.3,len=15+R()*6;put('strip',px,py-0.3,pz,5.6+R()*1.6,len,len,pick(TINT.jungle),ry,-(0.15+(k%4)*0.33+R()*0.2),0,0.82+R()*0.3,1);}
  for(let k=0;k<3;k++)put('sph',px+(R()-0.5)*1.6,py-1.2-R()*0.5,pz+(R()-0.5)*1.6,0.8,0.95,0.8,0x6b4a28);
  addTrunk(x,z,1.2);}
function banana(x,z,g,pal){const sh=3.5+R()*3.5;stem(x,g-0.3,z,0.5,sh,0xa9bf74,R()*6,(R()-0.5)*0.12,1);const n=5+(R()*3|0);
  for(let k=0;k<n;k++){const len=8.5+R()*5;put('strip',x,g+sh-0.4,z,3.4+R()*1.4,len,len,pick(pal),k*6.283/n+R()*0.4,-(0.12+R()*0.85),0,0.8+R()*0.3,7);}
  shadeGround(x,z,4,0.9);}
function fernCluster(x,z,g,pal){const n=6+(R()*3|0);for(let k=0;k<n;k++){const len=5+R()*3.5;put('strip',x,g-0.1,z,2.1+R()*0.9,len,len,pick(pal),k*6.283/n+R()*0.5,-(0.55+R()*0.6),0,0.75+R()*0.3,2);}}
function bush(x,z,g,pal){const n=4+(R()*3|0);for(let i=0;i<n;i++){const s=4.5+R()*3.2;put('card',x+(R()-0.5)*3.4,g-0.35,z+(R()-0.5)*3.4,s*1.15,s,1,pick(pal),R()*6.283,(R()-0.5)*0.9,0,0.7+R()*0.4,4);}}
function reedsPatch(x,z,g){for(let i=0;i<3;i++)put('card',x+(R()-0.5)*2.2,g-0.2,z+(R()-0.5)*2.2,3.6+R(),6+R()*2,1,pick(TINT.olive),R()*6.283,(R()-0.5)*0.25,0,0.9,6);}
function rock(x,z,g,hex,big){const s=(big?3.4:1.3)+R()*(big?5.5:2.2);put('rock',x,g+s*0.12,z,s*(0.8+R()*0.6),s*(0.55+R()*0.4),s*(0.8+R()*0.6),hex,R()*6.283,(R()-0.5)*0.6,(R()-0.5)*0.6,0.8+R()*0.35);if(s>2)addCollider(x,z,s*0.6);if(s>3.4)addCamBlock(x,z,s*0.55,s*0.6-3);}
function mangrove(x,z,g){for(let k=0;k<6;k++){const a=k*1.047+R()*0.5;stem(x+Math.cos(a)*2.8,g-0.8,z+Math.sin(a)*2.8,0.26,7,0xb8a890,Math.atan2(-Math.cos(a),-Math.sin(a)),0.46+R()*0.1,0.85);}
  stem(x,g+4.6,z,0.55,7,0xb8a890,R()*6,(R()-0.5)*0.2,0.9);canopy(x,g+14,z,7.5,3.2,8,4,TINT.olive,7.5);addCollider(x,z,1.7);shadeGround(x,z,6,0.86);}
function bamboo(x,z,g){const n=6+(R()*5|0);for(let i=0;i<n;i++){const ox=(R()-0.5)*4.5,oz=(R()-0.5)*4.5,hh=18+R()*14,rx=(R()-0.5)*0.16,rz=(R()-0.5)*0.16;
    addCyl(x+ox,g+hh/2-0.5,z+oz,0.27+R()*0.1,hh,pick([0x7fa64a,0x94b45a,0x6f9a42]),0,rx,rz,0.9+R()*0.2);
    for(let q=0;q<2;q++)leafCard(x+ox+(R()-0.5)*2,g+hh*(0.72+q*0.2),z+oz+(R()-0.5)*2,5,5,4,0xeaf6b6,0.95,R()*6.283,(R()-0.5)*1.6);}
  addCollider(x,z,2);shadeGround(x,z,4,0.9);}
function deadTree(x,z,g){const hh=13+R()*9;put('trunk',x,gLow(x,z,1.4)-0.6,z,0.9,hh+(g-gLow(x,z,1.4)),0.9,0x8f8780,R()*6,(R()-0.5)*0.2,(R()-0.5)*0.2,0.6);
  for(let i=0;i<3;i++)stem(x,g+hh*(0.5+R()*0.35),z,0.26,5+R()*4,0x8f8780,R()*6.283,0.8+R()*0.5,0.6);addCollider(x,z,1.1);}
function mushroom(x,z,g){const s=0.6+R()*0.7;addCyl(x,g+0.6*s,z,0.22*s,1.3*s,0xe8dfc8);put('sph',x,g+1.25*s,z,0.95*s,0.42*s,0.95*s,R()<0.25?0xb8322a:pick([0x8a5a34,0xb08a56,0x6e4a2e]));}
function umbrellaTree(x,z,g){curTree=++treeSeq;const Ht=14+R()*8,tr=0.8+R()*0.5,bk=pick(GBARK);{const gl=gLow(x,z,tr*2.2);put('gtrunk',x,gl-0.7,z,tr,Ht+0.2+(g-gl),tr,bk,R()*6,(R()-0.5)*0.15,(R()-0.5)*0.15,0.9);}
  for(let i=0;i<4;i++)gst(x,g+Ht*0.8,z,tr*0.4,9+R()*4,bk,i*1.57+R(),1.05+R()*0.25,0.85);
  puffCanopy(x,g+Ht+3.5,z,9+R()*3,PUFF.olive,6,0.42);addTrunk(x,z,tr+0.3);shadeGround(x,z,9,0.9);}
function termiteMound(x,z,g){const s=2+R()*1.6;put('rock',x,g+s*0.9,z,s*0.75,s*1.9,s*0.75,0xb98a5e,R()*6,(R()-0.5)*0.15,(R()-0.5)*0.15,0.95);put('rock',x+s*0.6,g+s*0.4,z+s*0.3,s*0.5,s*0.9,s*0.5,0xb98a5e,R()*6);addCollider(x,z,s*0.85);}
function treeFern(x,z,g){const Ht=7+R()*7,gl=gLow(x,z,0.9);stem(x,gl-0.5,z,0.55,Ht+(g-gl),0x8a7a66,R()*6,(R()-0.5)*0.2,0.75);const n=9;
  for(let k=0;k<n;k++){const len=7+R()*3;put('strip',x,g+Ht-0.4,z,2.6+R(),len,len,pick(TINT.deep),k*6.283/n+R()*0.3,-(0.35+R()*0.5),0,0.85+R()*0.25,2);}addCollider(x,z,0.8);shadeGround(x,z,5,0.9);}
function cloudTree(x,z,g){curTree=++treeSeq;const Ht=15+R()*10,tr=0.9+R()*0.7;{const gl=gLow(x,z,tr*2.2);put('gtrunk',x,gl-0.8,z,tr,Ht+2.2+(g-gl),tr,pick(GBARK),R()*6,(R()-0.5)*0.25,(R()-0.5)*0.25,0.8);}
  for(let i=0;i<3;i++)gst(x,g+Ht*(0.5+R()*0.35),z,tr*0.4,7+R()*4,pick(GBARK),R()*6.283,0.9+R()*0.5,0.75);
  puffCanopy(x,g+Ht+3,z,6.5+R()*2.5,PUFF.cloud,4,0.8);if(R()<0.6)liana(x+(R()-0.5)*8,g+Ht,z+(R()-0.5)*8,Ht*0.6);addTrunk(x,z,tr+0.3);shadeGround(x,z,8,0.86);}
function coral(x,z,g){const cols=[0xe86a8a,0xf0a04a,0x9a6ad8,0xf2e6c8,0x4ab8c8,0xe85a4a],n=2+(R()*3|0);
  for(let i=0;i<n;i++){const s=0.8+R()*1.6;put('rock',x+(R()-0.5)*4,g+s*0.4,z+(R()-0.5)*4,s,s*(0.6+R()*0.9),s,pick(cols),R()*6,(R()-0.5)*0.5,(R()-0.5)*0.5,1.1);}
  if(R()<0.5)put('card',x+(R()-0.5)*3,g-0.1,z+(R()-0.5)*3,2.4,2.6,1,0x9fe0b0,R()*6,0,0,0.9,6);}
function totem(x,z,g){addBox(x,g+1.5,z,4.4,3,4.4,0x8f8c7a);const cs=[0xa8642a,0x2f8585,0xb5433a],ry=R()*6.28;
  for(let i=0;i<3;i++){addBox(x,g+4.7+i*3.4,z,3.4,3.4,3.4,cs[i],ry);for(const sd of[0.8,-0.8])addBox(x+Math.sin(ry)*1.75+Math.cos(ry)*sd,g+5.2+i*3.4,z+Math.cos(ry)*1.75-Math.sin(ry)*sd,0.7,0.7,0.2,0xf2ede0,ry);}
  addBox(x,g+13.6,z,9.5,1.3,1.1,0xc9a03a,ry);addCollider(x,z,2.6);}

/* ---------- landmarks ---------- */
function flame(x,y,z,s){const cols=[0xff6b1a,0xffa51f,0xffe066];for(let i=0;i<3;i++){const m=new THREE.Mesh(sphGeo,basicMat(cols[i]));const bs=s*(0.6-i*0.16);scene.add(m);
    const ph=R()*6;animated.push(t=>{const k=1+Math.sin(t*9+ph+i)*0.18;m.scale.set(bs*k,bs*(1.5+Math.sin(t*13+ph)*0.3),bs*k);m.position.set(x+Math.sin(t*7+ph)*0.1,y+i*s*0.42+bs*0.4,z);});}}
function deck(cx,cz,dx,dz,len,wid,top,c1,c2){const ry=Math.atan2(-dz,dx),n=Math.round(len/4);
  for(let i=0;i<n;i++){const o=-len/2+(i+0.5)*len/n;addBox(cx+dx*o,top-0.35,cz+dz*o,len/n-0.18,0.7,wid,i%2?c1:c2,ry,0,0,0.85+R()*0.25);}
  addPlatform(cx,cz,len/2,wid/2,ry,top,top-1);return ry;}

function buildCamp(){const s=SITES.spawn,g=getHeight(s.x,s.z),x=s.x,z=s.z;
  addBox(x,g+0.5,z,14,1,14,0x55585c);addBox(x,g+1.04,z,12,0.12,12,0x73777c);addCyl(x,g+1.12,z,3.4,0.1,0xd9b23a);addCyl(x,g+1.16,z,2.3,0.1,0x73777c);
  addPlatform(x,z,7,7,0,g+1.05,g);
  addCyl(x-13,g+13,z-11,0.35,26,0xb9b9b4);addBox(x-9.3,g+23.5,z-11,7,4.4,0.2,0xc23a34);addCollider(x-13,z-11,0.8);
  const tx=x+22,tz=z-8;addBox(tx-2.7,g+3.6,tz,0.3,9.4,13,0xb99a5e,0,0,-0.62);addBox(tx+2.7,g+3.6,tz,0.3,9.4,13,0xad8f54,0,0,0.62);addBox(tx,g+0.15,tz,9,0.3,12,0x6e5636);addCollider(tx-4,tz,1.5);addCollider(tx+4,tz,1.5);
  const fx=x+9,fz=z+14;for(let k=0;k<8;k++){const a=k*0.785;put('rock',fx+Math.cos(a)*2.8,g+0.3,fz+Math.sin(a)*2.8,0.9,0.7,0.9,0xa9a49a,a*3);}
  for(let k=0;k<3;k++)put('stem',fx-Math.sin(k*1.05)*2,g+0.5,fz-Math.cos(k*1.05)*2,0.4,4.2,0.4,0x8a6a4a,k*1.05,1.45,0,0.7);flame(fx,g+0.9,fz,2.1);addCollider(fx,fz,2.8);
  put('stem',fx-7,g+0.7,fz-1,0.8,6.5,0.8,0xc9b8a0,0.5,1.5708,0,0.9);put('stem',fx+6,g+0.7,fz+2,0.8,6.5,0.8,0xc9b8a0,-0.7,1.5708,0,0.9);
  for(const t of[0.25,0.75]){addCollider(fx-7+Math.sin(0.5)*6.5*t,fz-1+Math.cos(0.5)*6.5*t,1);addCollider(fx+6+Math.sin(-0.7)*6.5*t,fz+2+Math.cos(-0.7)*6.5*t,1);}addCollider(x+5,z-12,0.6);addCollider(x-19.5,z+12,2);
  addBox(x-15,g+2,z+9,4,4,4,0x96703e,0.2);addBox(x-15.4,g+5.5,z+9.4,3,3,3,0xa37a42,0.7);addBox(x-19.5,g+1.5,z+12,3,3,3,0x8b6638,-0.3);addCyl(x-11,g+2,z+13,1.6,4,0x6e4c2a);addCollider(x-15,z+10,3.4);
  addCyl(x+5,g+2.2,z-12,0.3,4.4,0x6f4e2a);addBox(x+5,g+4.6,z-11.7,7,3,0.4,0xb9965a);
  for(const o of[[-9,-9],[9,-9],[-9,9],[9,9]]){addCyl(x+o[0]*1.7,g+3,z+o[1]*1.7,0.22,6,0x5a3b1c);flame(x+o[0]*1.7,g+6,z+o[1]*1.7,0.9);}
  noGrow.push({x,z,r:44});LANDMARKS.push({name:'Base Camp',x,z,col:'#ffd23f',r:46});
  // the plot where the player builds: kept clear, with stepping stones leading to it from the camp
  const bs=SITES.base;noGrow.push({x:bs.x,z:bs.z,r:150});noGrow.push({x:(x+bs.x)/2,z:(z+bs.z+72)/2,r:30});LANDMARKS.push({name:'Your Zoo',x:bs.x,z:bs.z,col:'#7dffb0',r:96});
  for(let i=0;i<18;i++){const t=i/17,px=lerp(x-5,bs.x,t)+Math.sin(i*2.1)*1.4,pz=lerp(z-13,bs.z+84,t);put('rock',px,getHeight(px,pz)+0.05,pz,1.7+hash2(i,3,9)*0.7,0.28,1.5+hash2(i,4,9)*0.6,0xb5b0a4,i*1.3,0,0,1);}}

function buildDock(){const s=SITES.spawn;let r=0;for(;r<200;r+=2){if(getHeight(s.x+s.dx*r,s.z+s.dz*r)<1.3)break;}
  const x0=s.x+s.dx*(r-6),z0=s.z+s.dz*(r-6),len=104,top=3.4,px=-s.dz,pz=s.dx;
  const cx=x0+s.dx*len/2,cz=z0+s.dz*len/2;deck(cx,cz,s.dx,s.dz,len,10,top,0x9a7244,0x8a653c);
  for(let o=10;o<=len;o+=18)for(const sd of[-5,5])addCyl(x0+s.dx*o+px*sd,-4.5,z0+s.dz*o+pz*sd,0.6,17,0x5e4630);
  const ex=x0+s.dx*(len+9),ez=z0+s.dz*(len+9);deck(ex,ez,px,pz,32,18,top,0x9a7244,0x8a653c);
  for(const a of[-15,15])for(const b of[-8,8])addCyl(ex+px*a+s.dx*b,-4.5,ez+pz*a+s.dz*b,0.6,17,0x5e4630);
  const lx=ex+px*19,lz=ez+pz*19;addBox(lx,0.1,lz,6,0.8,10,0x7a5630,Math.atan2(-s.dz,s.dx)+Math.PI/2);addPlatform(lx,lz,5,3,Math.atan2(-s.dz,s.dx),0.5,-1.5);
  addCyl(ex+px*14+s.dx*7,top+4,ez+pz*14+s.dz*7,0.25,8,0x4a3a2a);flame(ex+px*14+s.dx*7,top+8,ez+pz*14+s.dz*7,0.9);
  addBox(ex-px*9,top+1,ez-pz*9,3,2,3,0x96703e,0.4);addCyl(ex-px*12+s.dx*4,top+1.4,ez-pz*12+s.dz*4,1.3,2.8,0x6e4c2a);
  const bx=cx-px*13,bz=cz-pz*13,bry=Math.atan2(-s.dz,s.dx)+0.25;addBox(bx,0.2,bz,11,1.5,4.2,0x7a5630,bry);addBox(bx,1.1,bz,11.6,0.5,0.5,0xb99a5e,bry);addBox(bx,0.95,bz,1.2,0.4,4,0xb99a5e,bry);
  for(let o=0;o<len;o+=12)noGrow.push({x:x0+s.dx*o,z:z0+s.dz*o,r:14});
  LANDMARKS.push({name:'Fishing Dock',x:ex,z:ez,col:'#7fd4ff',r:50});}

function buildBridge(b){const nx=-b.tz,nz=b.tx,len=116,top=6.4,ry=deck(b.x,b.z,nx,nz,len,12,top,0x9a7244,0x805c36);
  for(const sd of[-6,6]){for(let o=-len/2;o<=len/2;o+=11.6)addCyl(b.x+nx*o+b.tx*sd,top+1.6,b.z+nz*o+b.tz*sd,0.3,3.2,0x5e4630);
    addBox(b.x+b.tx*sd,top+3.1,b.z+b.tz*sd,len,0.4,0.4,0x6e5232,ry);addBox(b.x+b.tx*sd,top+1.7,b.z+b.tz*sd,len,0.25,0.25,0x6e5232,ry);
    for(const o of[-34,-12,12,34])addCyl(b.x+nx*o+b.tx*sd*0.8,-1.5,b.z+nz*o+b.tz*sd*0.8,0.8,15,0x4e3a26);}
  for(const o of[-len/2,len/2])for(const sd of[-6,6]){addCyl(b.x+nx*o+b.tx*sd,top+3,b.z+nz*o+b.tz*sd,0.6,7,0x4e3a26);flame(b.x+nx*o+b.tx*sd,top+6.6,b.z+nz*o+b.tz*sd,0.8);}
  for(let o=-70;o<=70;o+=14)noGrow.push({x:b.x+nx*o,z:b.z+nz*o,r:13});
  LANDMARKS.push({name:'Bridge',x:b.x,z:b.z,col:'#d9a45f',r:0});}

function buildTemple(){const t=SITES.temple,g=t.g,x=t.x,z=t.z,sizes=[68,54,40,26],sc=[0x8f8c7a,0x9a9783,0x8a8775,0xa09d89];
  sizes.forEach((s,i)=>{addBox(x,g+5*i+2.5,z,s,5,s,sc[i]);addPlatform(x,z,s/2,s/2,0,g+5*(i+1),g);
    for(let k=0;k<9;k++){const a=(R()-0.5)*s*0.9,side=(R()*4)|0,m=s/2-1.6;const mx=side<2?a:(side===2?-m:m),mz=side<2?(side?-m:m):a;addBox(x+mx,g+5*(i+1)+0.08,z+mz,3+R()*4,0.16,3+R()*4,0x56783a,0,0,0,0.8);}
    for(let k=0;k<6;k++){const a=(R()-0.5)*s*0.8,side=(R()*4)|0,m=s/2+0.2,ry=[Math.PI,0,Math.PI/2,-Math.PI/2][side];const mx=side<2?a:(side===2?-m:m),mz=side<2?(side?-m:m):a;put('card',x+mx,g+5*i+0.6,z+mz,5,4.6,1,pick(TINT.jungle),ry,0,0,0.8,4);}});
  for(let k=0;k<16;k++){const top=g+1.25*(k+1),zc=z+54.6-2.6*(k+0.5);addBox(x,g+(top-g)/2,zc,10,top-g,2.6,k%2?0xa29f8c:0xaeab96);addPlatform(x,zc,5,1.3,0,top,g);}
  for(const sd of[-6.2,6.2])addBox(x+sd,g+5,z+41,2.4,10,27,0x8a8775);
  const y0=g+20;for(const o of[[-8,-8],[8,-8],[-8,8],[8,8]]){addCyl(x+o[0],y0+4.7,z+o[1],1.1,9.4,0xaeab96);addBox(x+o[0],y0+0.4,z+o[1],3,0.8,3,0x8a8775);}
  addBox(x,y0+10.1,z,22,1.6,22,0x7d7a69);addBox(x,y0+11.6,z,15,1.4,15,0x8f8c7a);addBox(x,y0+12.9,z,8,1.2,8,0x9a9783);
  addBox(x,y0+0.9,z,4.4,1.8,4.4,0x6f6c5d);addBox(x,y0+3.4,z,2.4,3.2,2.4,0xd9ae3a);addBox(x,y0+5.5,z,3.2,1,3.2,0xc79c34);
  const gem=new THREE.Mesh(new THREE.OctahedronGeometry(1.5),basicMat(0x3cffa0));gem.position.set(x,y0+8,z);scene.add(gem);animated.push(tm=>{gem.rotation.y=tm*1.6;gem.position.y=y0+8+Math.sin(tm*2)*0.5;});
  for(let k=0;k<12;k++){const a=k*0.5236+R()*0.3,d=58+R()*26,px=x+Math.cos(a)*d,pz=z+Math.sin(a)*d,pg=getHeight(px,pz);if(Math.abs(Math.cos(a))<0.3&&Math.sin(a)>0)continue;
    if(R()<0.6){const hh=4+R()*11;addCyl(px,pg+hh/2,pz,1.6,hh,0xa09d89,0,0,0,0.85+R()*0.2);addBox(px,pg+0.5,pz,4.4,1,4.4,0x8a8775);addCollider(px,pz,2.2);}
    else{addCyl(px,pg+1.4,pz,1.6,9,0x9a9783,R()*6,Math.PI/2,0);addBox(px+4,pg+1.2,pz+3,2.6,2.4,2.6,0x8f8c7a,R()*3,0.3,0.2);addCollider(px,pz,3);addCollider(px+4,pz+3,2);}}
  for(let k=0;k<9;k++){const pz=z+58+k*5.4,px=x+(R()-0.5)*1.5;addBox(px,getHeight(px,pz)+0.12,pz,6.5,0.24,4.4,k%2?0x9a9783:0x8a8775,(R()-0.5)*0.2);}
  noGrow.push({x,z,r:72},{x,z:z+80,r:20});LANDMARKS.push({name:'Forgotten Temple',x,z,col:'#e8e2c4',r:95});}

function buildVolcano(){const y=VOLC.crater+10,g=new THREE.CircleGeometry(64*MS,32);g.rotateX(-Math.PI/2);
  const cv=document.createElement('canvas');cv.width=cv.height=256;const c=cv.getContext('2d');c.fillStyle='#e8560f';c.fillRect(0,0,256,256);
  for(let i=0;i<60;i++){const x=R()*256,yy=R()*256,r=10+R()*36,gr=c.createRadialGradient(x,yy,0,x,yy,r);gr.addColorStop(0,pick(['#ffd84d','#ffb02e','#ff8a1f']));gr.addColorStop(1,'rgba(232,86,15,0)');c.fillStyle=gr;c.beginPath();c.arc(x,yy,r,0,7);c.fill();}
  for(let i=0;i<34;i++){const x=R()*256,yy=R()*256,r=12+R()*30,gr=c.createRadialGradient(x,yy,0,x,yy,r);gr.addColorStop(0,'rgba(40,14,8,0.9)');gr.addColorStop(1,'rgba(60,20,10,0)');c.fillStyle=gr;c.beginPath();c.arc(x,yy,r,0,7);c.fill();}
  const tx=new THREE.CanvasTexture(cv);tx.wrapS=tx.wrapT=THREE.RepeatWrapping;tx.encoding=THREE.sRGBEncoding;tx.repeat.set(2,2);
  const lava=new THREE.Mesh(g,new THREE.MeshBasicMaterial({map:tx,fog:false,toneMapped:false}));lava.position.set(VOLC.x,y,VOLC.z);scene.add(lava);
  animated.push(t=>{tx.offset.set(t*0.006,Math.sin(t*0.2)*0.04);lava.material.color.setScalar(0.86+Math.sin(t*1.7)*0.14);});
  const sm=new THREE.MeshLambertMaterial({color:LC(0x8a8580),transparent:true,opacity:0.5,depthWrite:false});
  for(let i=0;i<16;i++){const m=new THREE.Mesh(sphGeo,sm);scene.add(m);const ph=i/16,ox=(R()-0.5)*30,oz=(R()-0.5)*30;
    animated.push(t=>{const u=(t*0.04+ph)%1,s=9+u*40;m.position.set(VOLC.x+ox+u*90,y+10+u*250,VOLC.z+oz+u*30);m.scale.setScalar(s*Math.min(1,u*6)*Math.min(1,(1-u)*3));});}
  LANDMARKS.push({name:'Volcano Crater',x:VOLC.x,z:VOLC.z,col:'#ff7a3a',r:62});}

function buildWaterfall(){let dx=LAKE_C.x-PLAT.x,dz=LAKE_C.z-PLAT.z;const l=Math.hypot(dx,dz);dx/=l;dz/=l;const px=-dz,pz=dx,W=7;
  const pos=[],uv=[],idx=[];let n=0,u=0,prev=null,end=null;
  for(let d=PLAT.r-95;d<l+20;d+=2){const cx=PLAT.x+dx*d,cz=PLAT.z+dz*d,hc=getHeight(cx,cz);
    const yl=Math.max(getHeight(cx+px*W,cz+pz*W),hc-3)+0.7,yr=Math.max(getHeight(cx-px*W,cz-pz*W),hc-3)+0.7;
    if(prev!==null)u+=Math.hypot(2,hc-prev)/14;prev=hc;
    pos.push(cx+px*W,Math.max(yl,0.2),cz+pz*W,cx-px*W,Math.max(yr,0.2),cz-pz*W);uv.push(0,u,1,u);
    if(n>0){const a=(n-1)*2;idx.push(a,a+2,a+1,a+1,a+2,a+3);}n++;noGrow.push({x:cx,z:cz,r:13});
    if(hc<-1){end={x:cx,z:cz};break;}}
  const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));g.setIndex(idx);
  const cv=document.createElement('canvas');cv.width=64;cv.height=256;const c=cv.getContext('2d');c.fillStyle='rgba(150,205,225,0.75)';c.fillRect(0,0,64,256);
  for(let i=0;i<150;i++){c.fillStyle=`rgba(255,255,255,${0.25+R()*0.6})`;c.fillRect((R()*62)|0,(R()*256)|0,1+R()*3,14+R()*60);}
  const tx=new THREE.CanvasTexture(cv);tx.wrapS=tx.wrapT=THREE.RepeatWrapping;tx.encoding=THREE.sRGBEncoding;
  const m=new THREE.Mesh(g,new THREE.MeshBasicMaterial({map:tx,side:THREE.DoubleSide,transparent:true,opacity:0.95,toneMapped:false}));scene.add(m);
  animated.push(t=>{tx.offset.y=t*1.5;});
  const sx=PLAT.x+dx*(PLAT.r-99),sz=PLAT.z+dz*(PLAT.r-99),sg=getHeight(sx,sz);
  for(let k=0;k<7;k++){const a=k*0.9+2;put('rock',sx+Math.cos(a)*6,sg+1,sz+Math.sin(a)*6,3+R()*2.5,2.5+R()*2,3+R()*2.5,0xa9a498,R()*6,R()*0.4,R()*0.4);}
  if(end){const mist=basicMat(0xffffff,{transparent:true,opacity:0.5,depthWrite:false});
    for(let i=0;i<10;i++){const f=new THREE.Mesh(sphGeo,mist);scene.add(f);const ox=(R()-0.5)*20,oz=(R()-0.5)*16,ph=R()*6;
      animated.push(t=>{const s=3+Math.sin(t*2.6+ph)*1.4;f.scale.set(s,s*0.7,s);f.position.set(end.x+ox,0.6+Math.sin(t*3+ph)*0.5,end.z+oz);});}
    LANDMARKS.push({name:'Waterfall',x:end.x,z:end.z,col:'#bfeaff',r:45});}}

function buildWreck(){const d=Math.hypot(1,0.1),ux=-1/d,uz=0.1/d;let r=400;for(;r<1600*MS;r+=3){if(getHeight(ux*r,uz*r)<1.4)break;}
  const x=ux*(r-4),z=uz*(r-4),g=getHeight(x,z),ry=0.7,ax=Math.cos(ry),az=-Math.sin(ry);
  addBox(x,g+1.6,z,34,7,10,0x5e4630,ry,0.3,0.06);addBox(x,g+4.6,z-1,31,0.8,8.6,0x7d6040,ry,0.3,0.06);
  addBox(x+ax*18,g+2.6,z+az*18,9,6.4,7.4,0x54402a,ry+0.45,0.3,0.1);addBox(x-ax*18,g+3.4,z-az*18,7,9,10.5,0x664c30,ry,0.3,0.06);
  addCyl(x+ax*3,g+15,z+az*3,0.75,26,0x4a3a2a,ry,0.3,0.42);addBox(x+ax*3-3.5,g+22,z+az*3,9,0.6,0.6,0x4a3a2a,ry+1.57,0.1,0.42);
  addBox(x+ax*3-5,g+17,z+az*3+1,0.15,8,6,0xd8d0bc,ry+1.57,0.1,0.42);
  for(let k=-2;k<=2;k++)addBox(x+ax*k*6+az*6,g+2.4,z+az*k*6-ax*6,0.7,6.5,0.7,0x4e3a26,ry,-0.5,0);
  const chx=x-az*13+ax*4,chz=z+ax*13+az*4,cg=getHeight(chx,chz);addBox(chx,cg+1.1,chz,3.4,2.2,2.3,0x7a5630,0.4);addBox(chx,cg+2.35,chz,3.6,0.5,2.5,0xd9ae3a,0.4);addBox(chx,cg+1.3,chz,0.5,2.3,2.5,0xd9ae3a,0.4);
  for(const o of[-11,0,11])addCollider(x+ax*o,z+az*o,6);
  noGrow.push({x,z,r:30});LANDMARKS.push({name:'Shipwreck',x,z,col:'#c9a36b',r:55});}

buildCamp();buildDock();SITES.bridges.forEach(buildBridge);buildTemple();buildVolcano();buildWaterfall();buildWreck();
NEWLANDS.forEach(L=>LANDMARKS.push({name:L.nm,x:L.x*0.93,z:L.z*0.93,col:L.col,r:0}));
ISLETS.forEach((s,i)=>LANDMARKS.push({name:['West Islet','Southeast Islet','North Islet','East Islet','South Islet'][i],x:s.x,z:s.z,col:'#f0e2a8',r:0}));
LANDMARKS.push({name:'Swamp',x:SWAMP_C.x,z:SWAMP_C.z,col:'#9db35a',r:0},{name:'Lake',x:LAKE_C.x,z:LAKE_C.z,col:'#7fd4ff',r:0},{name:'Crescent Bay',x:BAY.x+60,z:BAY.z,col:'#7fd4ff',r:0},
  {name:'Grassland',x:GRASS_C.x,z:GRASS_C.z,col:'#d8d27a',r:0},{name:'Bamboo Forest',x:BAMB_C.x,z:BAMB_C.z,col:'#a8d86a',r:0},{name:'Cloud Forest',x:HIGH_C.x,z:HIGH_C.z,col:'#bcd0c0',r:0},{name:'Coral Lagoon',x:LAGOON_C.x,z:LAGOON_C.z,col:'#7fe8d8',r:0},
  {name:'Spring',x:LAKES[1].x,z:LAKES[1].z,col:'#7fd4ff',r:0},{name:'Watering Hole',x:LAKES[2].x,z:LAKES[2].z,col:'#7fd4ff',r:0});

/* ---------- how the rainforest is laid out ----------
   Not one even carpet of trees. Each spot belongs to a kind of forest, and the kinds sit in big irregular patches:
   cathedral forest (tall trunks, open floor, the odd emergent giant) · thicket (low tangled growth, bamboo, banana) ·
   palm swamp on low wet ground · ordinary mixed jungle. Game trails wind through all of it, tree-fall gaps open the canopy,
   and the canopy height itself rolls from patch to patch. */
const fallenLog=(x,z,h)=>{const ry=R()*6.283,len=13+R()*12,rr=0.9+R()*0.7;gst(x-Math.sin(ry)*len/2,h+rr*0.6,z-Math.cos(ry)*len/2,rr,len,pick(GBARK),ry,1.5708,0.7);if(R()<0.6)fernCluster(x,z,h,TINT.jungle);if(R()<0.5)mushroom(x+2,z+1,h);};
function forest(x,z,h,r,k,deep,totems){const pal=deep?TINT.deep:TINT.jungle;
  if(LKa[k]>0.5){if(r<0.08)rock(x,z,h,0xa9a498,R()<0.5);else if(r<0.16)bush(x,z,h,TINT.dry);else if(r<0.34)flowers(x,z,h);return;}
  if(trailAt(x,z)<0.017){if(r<0.035)rock(x,z,h,0xa9a498,false);else if(r<0.09)flowers(x,z,h);else if(r<0.115)mushroom(x,z,h);return;}
  {const gs=150,gi=Math.floor(x/gs),gj=Math.floor(z/gs),gh=hash2(gi,gj,311);if(gh<0.3){const gx=(gi+0.2+0.6*hash2(gi,gj,312))*gs,gz=(gj+0.2+0.6*hash2(gi,gj,313))*gs;
      if(Math.hypot(x-gx,z-gz)<16+gh*50){if(r<0.09)fallenLog(x,z,h);else if(r<0.3)flowers(x,z,h);else if(r<0.42)bush(x,z,h,pal);else if(r<0.5)banana(x,z,h,pal);else if(r<0.57)fernCluster(x,z,h,pal);else if(r<0.6)rock(x,z,h,0xa9a498,R()<0.3);return;}}}
  const th=fbm(x*0.006+91,z*0.006+17,301,3),ty=fbm(x*0.0023+200,z*0.0023+100,304,2);HK=0.5+1.1*fbm(x*0.0035+70,z*0.0035+80,305,2);
  if(ty<0.34&&h<9&&!deep){if(r<0.3){palm(x,z,h);stats.trees++;}else if(r<0.4)banana(x,z,h,pal);else if(r<0.55)fernCluster(x,z,h,pal);else if(r<0.62)reedsPatch(x,z,h);else if(r<0.7)bush(x,z,h,pal);}
  else if(th>0.6){HK*=0.7;if(r<0.27){jungleTree(x,z,h,deep);stats.trees++;}else if(r<0.6){understory(x,z,h,pal);stats.trees++;}else if(r<0.67){bamboo(x,z,h);stats.trees++;}else if(r<0.79)banana(x,z,h,pal);else if(r<0.93)bush(x,z,h,pal);else if(r<0.98)fernCluster(x,z,h,pal);}
  else if(th<0.4){HK*=1.22;if(r<0.014||(deep&&r<0.055)){giantTree(x,z,h);stats.trees++;}else if(r<0.36){jungleTree(x,z,h,deep);stats.trees++;}else if(r<0.41)fernCluster(x,z,h,pal);else if(r<0.43)mushroom(x,z,h);else if(r<0.46)rock(x,z,h,0x9aa08e,R()<0.4);else if(r<0.49)fallenLog(x,z,h);}
  else if(!deep){if(r<0.42){jungleTree(x,z,h,false);stats.trees++;}else if(r<0.55){understory(x,z,h,TINT.jungle);stats.trees++;}else if(r<0.63)bush(x,z,h,TINT.jungle);else if(r<0.72)banana(x,z,h,TINT.jungle);else if(r<0.8)fernCluster(x,z,h,TINT.jungle);else if(r<0.9)flowers(x,z,h);else if(r<0.93)rock(x,z,h,0xa9a498,R()<0.3);else if(r<0.945)mushroom(x,z,h);}
  else{if(r<0.075){let ok=true;for(const t of totems)if(Math.hypot(t.x-x,t.z-z)<170)ok=false;if(ok&&totems.length<7&&R()<0.05){totem(x,z,h);totems.push({x,z});LANDMARKS.push({name:'Totem',x,z,col:'#e8b63d',r:0});}else{giantTree(x,z,h);stats.trees++;}}
    else if(r<0.4){jungleTree(x,z,h,true);stats.trees++;}else if(r<0.5){understory(x,z,h,TINT.deep);stats.trees++;}else if(r<0.6)banana(x,z,h,TINT.deep);else if(r<0.7)fernCluster(x,z,h,TINT.deep);else if(r<0.8)bush(x,z,h,TINT.deep);else if(r<0.84)rock(x,z,h,0x9aa08e,R()<0.45);else if(r<0.87)mushroom(x,z,h);else if(r<0.96)flowers(x,z,h);}
  HK=1;}
/* ---------- scatter the jungle ---------- */
const stats={trees:0,inst:0};
(function(){const STEP=13,totems=[];
  for(let gz=-WORLD+50;gz<WORLD-50;gz+=STEP)for(let gx=-WORLD+50;gx<WORLD-50;gx+=STEP){
    const x=gx+(R()-0.5)*STEP*0.9,z=gz+(R()-0.5)*STEP*0.9,k=nearIdx(x,z),b=B[k],h=getHeight(x,z),r=R();
    if(b===LAGOON){if(h<-1.6&&r<0.3)coral(x,z,h);continue;}
    if(b===OCEAN||b===LAKE||b===RIVER)continue;
    if(blockedVeg(x,z))continue;
    if(h<-0.2){if(b===SWAMP){if(r<0.22)addCyl(x,0.06,z,1.2+R()*0.9,0.08,pick([0x4f8a3a,0x5f9a42]),R()*6);else if(r<0.44&&h>-1.6)reedsPatch(x,z,h);else if(r<0.58&&h>-1.3){mangrove(x,z,h);stats.trees++;}else if(r<0.68&&h>-1.3&&Math.hypot(x-SWAMP_C.x,z-SWAMP_C.z)>SWAMP_C.r+40){HK=0.9;jungleTree(x,z,h,false);HK=1;stats.trees++;}}continue;}
    const sl=slopeAt(x,z);
    if(sl<0.95){// grass is thick only where it belongs (grassland, plateau meadow); everywhere else it is a rare tuft
      const gf=b===GRASS?5:b===PLATEAU?4:b===JUNGLE||b===HIGH?0.3:b===DEEP||b===SWAMP||b===ISLET?0.2:b===BAMBOO?0.1:(b===VOLCANO&&VTa[k]<0.3)?0.25:0,ci=Math.round(gx),cj=Math.round(gz),gn=Math.floor(gf)+(hash2(ci,cj,605)<gf%1?1:0);
      for(let i=0;i<gn;i++){const h1=hash2(ci,cj,610+i),h2=hash2(ci,cj,620+i),h3=hash2(ci,cj,630+i),px=gx+(h1-0.5)*STEP,pz=gz+(h2-0.5)*STEP,py=getHeight(px,pz);if(py<0.2||blockedVeg(px,pz))continue;
        const tall=b===GRASS||b===PLATEAU,tint=b===GRASS?0xf2e89a:b===PLATEAU?0xf0f0b8:b===DEEP||b===HIGH?0xbcd0b4:b===SWAMP?0xd0d09a:0xffffff,fern=(b===DEEP||b===HIGH)&&h3>0.6;
        put('grass',px,py-0.15,pz,(fern?3.4:3+h3*2.4)*(tall?1.15:1),(fern?2.8:2.2+h1*2)*(tall?1.3:1),1,tint,h2*6.283,(h3-0.5)*0.3,0,0.72+h1*0.4,fern?4:3);}}
    if(sl>1.05){if(r<0.12)rock(x,z,h,b===VOLCANO?0x5a5450:0xa9a498,true);continue;}
    const rf=RFa[k];
    if((b===JUNGLE||b===DEEP)&&rf>0.02&&rf<0.7&&h<4){if(r<0.26)bamboo(x,z,h);else if(r<0.42)reedsPatch(x,z,h);else if(r<0.5)rock(x,z,h,0xa9a498,R()<0.4);else if(r<0.58)fernCluster(x,z,h,TINT.jungle);continue;}
    switch(b){
      case BEACH:if(h>1.6&&r<0.075){palm(x,z,h);stats.trees++;}else if(r<0.09)rock(x,z,h,0xb5b0a4,R()<0.3);else if(r<0.105&&h>2.5)bush(x,z,h,TINT.dry);else if(r<0.115)put('stem',x,h+0.3,z,0.4+R()*0.3,6+R()*7,0.5,0xd9d2c4,R()*6,1.5708,0,1.1);else if(r<0.13)put('sph',x,h+0.1,z,0.4,0.2,0.5,pick([0xf5ead8,0xe8c9b8,0xf0e0b0]),R()*6);break;
      case BLACK:if(r<0.07)rock(x,z,h,0x4a4542,R()<0.5);else if(r<0.085)deadTree(x,z,h);else if(r<0.1&&h>2){palm(x,z,h);stats.trees++;}break;
      case GRASS:if(r<0.035){umbrellaTree(x,z,h);stats.trees++;}else if(r<0.055)termiteMound(x,z,h);else if(r<0.1)bush(x,z,h,TINT.dry);else if(r<0.12)rock(x,z,h,0xb5b0a4,R()<0.5);else if(r<0.3)flowers(x,z,h);break;
      case BAMBOO:if(r<0.5){bamboo(x,z,h);stats.trees++;}else if(r<0.58)fernCluster(x,z,h,TINT.jungle);else if(r<0.62)rock(x,z,h,0x9aa08e,R()<0.3);else if(r<0.64)mushroom(x,z,h);break;
      case HIGH:if(h>185){if(r<0.14)rock(x,z,h,0xa9a498,true);}else if(r<0.26){cloudTree(x,z,h);stats.trees++;}else if(r<0.38){treeFern(x,z,h);stats.trees++;}else if(r<0.5)fernCluster(x,z,h,TINT.deep);else if(r<0.6)bush(x,z,h,TINT.deep);else if(r<0.68)rock(x,z,h,0x8f9a84,R()<0.5);break;
      case ISLET:if(h>2&&r<0.3){palm(x,z,h);stats.trees++;}else if(r<0.38)rock(x,z,h,0xb5b0a4,R()<0.4);else if(r<0.5&&h>3)bush(x,z,h,TINT.jungle);break;
      case JUNGLE:forest(x,z,h,r,k,false,totems);break;
      case DEEP:forest(x,z,h,r,k,true,totems);break;
      case SWAMP:if(r<0.26){mangrove(x,z,h);stats.trees++;}else if(r<0.44)reedsPatch(x,z,h);else if(r<0.52)bush(x,z,h,TINT.olive);else if(r<0.56)fernCluster(x,z,h,TINT.olive);else if(r<0.58)mushroom(x,z,h);break;
      case PLATEAU:if(r<0.08){jungleTree(x,z,h,false);stats.trees++;}else if(r<0.13){understory(x,z,h,TINT.jungle);stats.trees++;}else if(r<0.22)bush(x,z,h,TINT.jungle);else if(r<0.27)rock(x,z,h,0xb5b0a4,R()<0.5);else if(r<0.45)flowers(x,z,h);break;
      case VOLCANO:{const vt=VTa[k];if(vt<0.3){if(r<0.2){jungleTree(x,z,h,false);stats.trees++;}else if(r<0.32)bush(x,z,h,TINT.jungle);else if(r<0.38)rock(x,z,h,0x6a6460,true);}
        else if(vt<0.6){if(r<0.06)deadTree(x,z,h);else if(r<0.22)rock(x,z,h,0x5a5450,R()<0.5);}
        else if(vt<VOLC.rim-0.02){if(r<0.14)rock(x,z,h,0x3f3a38,R()<0.5);}break;}
    }}
})();

// each lookout hill gets a cairn and a flag on its bald top, and a place on the map
for(const L of LOOKS){const g=getHeight(L.x,L.z);LANDMARKS.push({name:'Lookout Hill',x:L.x,z:L.z,col:'#ffe9a8',r:0});
  for(let k=0;k<7;k++){const a=k*0.9;put('rock',L.x+Math.cos(a)*(2.6-k*0.3),g+0.8+k*0.9,L.z+Math.sin(a)*(2.6-k*0.3),2.6-k*0.28,1.1,2.6-k*0.28,k%2?0xb5b0a4:0x9a958a,a,0,0,0.95);}
  addCyl(L.x,g+11,L.z,0.22,10,0x8a6a42);addBox(L.x+2.1,g+14.4,L.z,4,2.4,0.15,0xe8483a);addCollider(L.x,L.z,3);}

/* ---------- terrain: smooth shaded, textured, split into tiles so off-screen land is skipped ---------- */
const terrain=(function(){const pos=new Float32Array(NV*NV*3),col=new Float32Array(NV*NV*3),full=new Uint32Array(N*N*6);let o=0;
  for(let j=0;j<NV;j++)for(let i=0;i<NV;i++){const k=j*NV+i;pos[k*3]=-WORLD+i*CELL;pos[k*3+1]=H[k];pos[k*3+2]=-WORLD+j*CELL;col[k*3]=Math.pow(CR[k],2.2);col[k*3+1]=Math.pow(CG[k],2.2);col[k*3+2]=Math.pow(CB[k],2.2);}
  const live=(k)=>Math.max(H[k],H[k+1],H[k+NV],H[k+NV+1])>=-41.5;
  for(let j=0;j<N;j++)for(let i=0;i<N;i++){const k=j*NV+i;if(!live(k))continue;full[o++]=k;full[o++]=k+NV;full[o++]=k+1;full[o++]=k+1;full[o++]=k+NV;full[o++]=k+NV+1;}
  const master=new THREE.BufferGeometry();master.setAttribute('position',new THREE.BufferAttribute(pos,3));master.setAttribute('color',new THREE.BufferAttribute(col,3));master.setAttribute('splat',new THREE.BufferAttribute(SP,4));
  master.setIndex(new THREE.BufferAttribute(full.subarray(0,o),1));master.computeVertexNormals();stats.tris=o/3;
  const grp=new THREE.Group(),TC=12,per=N/TC;
  for(let cj=0;cj<TC;cj++)for(let ci=0;ci<TC;ci++){const idx=new Uint32Array(per*per*6);let n=0,mn=1e9,mx=-1e9;
    for(let j=cj*per;j<(cj+1)*per;j++)for(let i=ci*per;i<(ci+1)*per;i++){const k=j*NV+i;if(!live(k))continue;idx[n++]=k;idx[n++]=k+NV;idx[n++]=k+1;idx[n++]=k+1;idx[n++]=k+NV;idx[n++]=k+NV+1;
      mn=Math.min(mn,H[k],H[k+1],H[k+NV],H[k+NV+1]);mx=Math.max(mx,H[k],H[k+1],H[k+NV],H[k+NV+1]);}
    if(!n)continue;const g=new THREE.BufferGeometry();for(const an in master.attributes)g.setAttribute(an,master.attributes[an]);g.setIndex(new THREE.BufferAttribute(idx.subarray(0,n),1));
    g.boundingSphere=new THREE.Sphere(new THREE.Vector3(-WORLD+(ci+0.5)*per*CELL,(mn+mx)/2,-WORLD+(cj+0.5)*per*CELL),Math.hypot(per*CELL*0.71,(mx-mn)/2)+2);
    const m=new THREE.Mesh(g,terrMat);m.receiveShadow=true;m.matrixAutoUpdate=false;grp.add(m);}
  scene.add(grp);return grp;})();

/* ---------- finalize instanced chunks ---------- */
// Every chunk mesh gets its own thin geometry (shared vertex data) carrying a bounding sphere around its instances, so three.js can cull it
// against whichever camera is drawing: the view frustum for the picture, the small sun box for the shadow map.
function tileGeo(base,arr,bs){const g=new THREE.BufferGeometry();g.index=base.index;for(const an in base.attributes)g.setAttribute(an,base.attributes[an]);if(arr)g.setAttribute('aTile',arr);g.boundingSphere=bs;return g;}
function instSphere(m,geo){if(!geo.boundingBox)geo.computeBoundingBox();const b=geo.boundingBox,X=[b.min.x,b.max.x],Y=[b.min.y,b.max.y],Z=[b.min.z,b.max.z];let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9,z1=-1e9;
  for(let i=0;i<m.length;i+=16)for(let c=0;c<8;c++){const px=X[c&1],py=Y[(c>>1)&1],pz=Z[c>>2],x=m[i]*px+m[i+4]*py+m[i+8]*pz+m[i+12],y=m[i+1]*px+m[i+5]*py+m[i+9]*pz+m[i+13],z=m[i+2]*px+m[i+6]*py+m[i+10]*pz+m[i+14];
    if(x<x0)x0=x;if(x>x1)x1=x;if(y<y0)y0=y;if(y>y1)y1=y;if(z<z0)z0=z;if(z>z1)z1=z;}
  return new THREE.Sphere(new THREE.Vector3((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),Math.hypot(x1-x0,y1-y0,z1-z0)/2+6);}
for(const c of chunks){const g=new THREE.Group();c.group=g;c.m={};g.position.set(c.cx,0,c.cz);g.updateMatrix();g.matrixAutoUpdate=false;
  for(const kind in c.k){const a=c.k[kind],n=a.m.length/16;let geo=KIND[kind][0];
    const bs=instSphere(a.m,geo),ta=a.t?new THREE.InstancedBufferAttribute(new Float32Array(a.t),2):null;
    if(LODS[kind]){(c.lod||(c.lod={}))[kind]=LODS[kind].map(g=>tileGeo(g,ta,bs));geo=c.lod[kind][0];}else geo=tileGeo(geo,ta,bs);
    const im=new THREE.InstancedMesh(geo,KIND[kind][1],n);im.instanceMatrix=new THREE.InstancedBufferAttribute(new Float32Array(a.m),16);im.instanceColor=new THREE.InstancedBufferAttribute(new Float32Array(a.c),3);
    im.userData.tag=Int32Array.from(a.g);im.frustumCulled=true;im.castShadow=true;im.receiveShadow=true;if(a.t)im.customDepthMaterial=leafDepth;if(kind==='grass')im.castShadow=false;im.matrixAutoUpdate=false;c.m[kind]=im;g.add(im);stats.inst+=n;}
  c.k=null;scene.add(g);}

/* ---------- ground cover that follows the player: grass, ferns, flowers, reeds ---------- */
const ring=(function(){const MAXN=coarse?3000:5200,RAD=coarse?74:100,CS=3.2;
  const tArr=new THREE.InstancedBufferAttribute(new Float32Array(MAXN*2),2);tArr.setUsage(THREE.DynamicDrawUsage);
  const im=new THREE.InstancedMesh(tileGeo(cardGeo,tArr),leafMat,MAXN);im.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  im.instanceColor=new THREE.InstancedBufferAttribute(new Float32Array(MAXN*3),3);im.instanceColor.setUsage(THREE.DynamicDrawUsage);
  im.frustumCulled=false;im.receiveShadow=true;im.count=0;scene.add(im);
  let lx=1e9,lz=1e9;const ca=im.instanceColor.array,ta=tArr.array;
  function add(n,x,y,z,w,h,ry,rx,tile,r,g,b){dummy.position.set(x,y,z);dummy.rotation.set(rx,ry,0,'YXZ');dummy.scale.set(w,h,1);dummy.updateMatrix();dummy.matrix.toArray(im.instanceMatrix.array,n*16);ca[n*3]=r;ca[n*3+1]=g;ca[n*3+2]=b;ta[n*2]=tile%4;ta[n*2+1]=tile>>2;}
  function rebuild(px,pz){lx=px;lz=pz;let n=0;const i0=Math.floor((px-RAD)/CS),i1=Math.ceil((px+RAD)/CS),j0=Math.floor((pz-RAD)/CS),j1=Math.ceil((pz+RAD)/CS);
    for(let j=j0;j<=j1&&n<MAXN-2;j++)for(let i=i0;i<=i1&&n<MAXN-2;i++){const h1=hash2(i,j,501),h2=hash2(i,j,502),h3=hash2(i,j,503),h4=hash2(i,j,504);
      const x=(i+h2)*CS,z=(j+h3)*CS,d=Math.hypot(x-px,z-pz);if(d>RAD||hash2(i,j,505)<Math.pow(d/RAD,1.4))continue;
      const b=B[nearIdx(x,z)];let dens,tile,w,hh,cr=1,cg=1,cb=1;
      if(b===JUNGLE){dens=0.1;if(h4<0.68){tile=3;w=2.8+h2*2.6;hh=2.2+h4*2.4;}else if(h4<0.74){tile=7;w=1.1+h2*0.8;hh=1.9+h2*1.5;}else if(h4<0.82){tile=5;w=2.6;hh=2.6;}else{tile=4;w=3.4;hh=2.8;}}
      else if(b===DEEP){dens=0.08;cr=0.8;cg=0.86;cb=0.76;if(h4<0.1){tile=7;w=1.2+h2;hh=2+h2*1.8;}else if(h4<0.6){tile=4;w=3.8;hh=3.1;}else if(h4<0.97){tile=3;w=3.2;hh=2.6;}else{tile=5;w=2.4;hh=2.4;}}
      else if(b===PLATEAU){dens=0.9;cr=1.06;cg=1.04;cb=0.8;if(h4<0.86){tile=3;w=3+h2*2.6;hh=2.6+h4*2.4;}else{tile=5;w=2.8;hh=2.9;}}
      else if(b===SWAMP){dens=0.08;cr=0.85;cg=0.85;cb=0.62;if(h4<0.5){tile=6;w=3;hh=5;}else{tile=3;w=3.4;hh=2.6;}}
      else if(b===BEACH){dens=0.05;cr=1.15;cg=1.1;cb=0.7;tile=3;w=2.6;hh=2.2;}
      else if(b===ISLET){dens=0.08;tile=3;w=3;hh=2.4;}
      else if(b===GRASS){dens=0.97;cr=1.2;cg=1.1;cb=0.62;if(h4<0.94){tile=3;w=3.2+h2*2.6;hh=3.2+h4*2.6;}else{tile=5;w=2.8;hh=2.8;}}
      else if(b===BAMBOO){dens=0.06;if(h4<0.6){tile=3;w=2.8;hh=2.2;}else{tile=4;w=3;hh=2.4;}}
      else if(b===HIGH){dens=0.09;cr=0.8;cg=0.88;cb=0.76;if(h4<0.45){tile=4;w=3.4;hh=2.8;}else if(h4<0.93){tile=3;w=3;hh=2.4;}else{tile=5;w=2.4;hh=2.4;}}
      else if(b===BLACK){dens=0.03;cr=1.1;cg=1.02;cb=0.7;tile=3;w=2.6;hh=2.2;}
      else if(b===VOLCANO){const vt=VTa[nearIdx(x,z)];dens=vt<0.3?0.1:vt<0.55?0.03:0;cr=1.1;cg=1.02;cb=0.7;tile=3;w=2.8;hh=2.2;}
      else continue;
      if(h1>dens)continue;const y=getHeight(x,z);if(y<0.15&&!(b===SWAMP&&y>-1.2))continue;if(b===BEACH&&y<2.2)continue;
      if(slopeAt(x,z)>0.95||blockedVeg(x,z))continue;
      const sh=0.72+h2*0.5,ry=h3*6.283;
      add(n++,x,y-0.15,z,w,hh,ry,tile===7?(h3-0.5)*1.1:(h4-0.5)*0.3,tile,cr*sh,cg*sh,cb*sh);
      if(tile===3)add(n++,x,y-0.15,z,w,hh*0.92,ry+1.57,(h1-0.5)*0.3,tile,cr*sh,cg*sh,cb*sh);}
    im.count=n;im.instanceMatrix.needsUpdate=true;im.instanceColor.needsUpdate=true;tArr.needsUpdate=true;}
  return{update(px,pz){if(Math.abs(px-lx)>7||Math.abs(pz-lz)>7)rebuild(px,pz);},mesh:im};})();

