/* =====================================================================
   dynamic instanced layer: things that appear and disappear near the player
   ===================================================================== */
const DKIND={puff:[puffGeo,puffMat],gstem:[stemGeo,gbarkMat],box:[boxGeo,partMat],cyl:[cylGeo,partMat],sph:[sphGeo,partMat],cone:[coneGeo,partMat],stem:[stemGeo,barkMat],rock:[rockGeo,rockMat],
  wood:[boxGeo,woodMat],slab:[boxGeo,slabMat],thatch:[pyrGeo,thatchMat],
  card:[cardGeo,leafMat,leafDepth],strip:[stripGeo,leafMat,leafDepth],gcard:[cardGeo,gathMat,gathDepth],glow:[sphGeo,glowMat,null,false],aura:[quadGeo,auraMat,null,false]};
function DynLayer(caps,target){const L={m:{},n:{}};
  for(const k in caps){const def=DKIND[k],cap=caps[k];let geo=def[0],tA=null;
    if(def[2]){tA=new THREE.InstancedBufferAttribute(new Float32Array(cap*2),2);tA.setUsage(THREE.DynamicDrawUsage);geo=tileGeo(geo,tA);}
    const im=new THREE.InstancedMesh(geo,def[1],cap);im.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
    im.instanceColor=new THREE.InstancedBufferAttribute(new Float32Array(cap*3),3);im.instanceColor.setUsage(THREE.DynamicDrawUsage);
    im.frustumCulled=false;im.castShadow=def[3]!==false;im.receiveShadow=def[3]!==false;if(def[2])im.customDepthMaterial=def[2];im.count=0;(target||scene).add(im);L.m[k]={im,tA,cap};L.n[k]=0;}
  L.begin=()=>{for(const k in L.n)L.n[k]=0;};
  L.put=(kind,x,y,z,sx,sy,sz,hex,ry,rx,rz,f,tile)=>{const o=L.m[kind],n=L.n[kind];if(n>=o.cap)return;
    dummy.position.set(x,y,z);dummy.rotation.set(rx||0,ry||0,rz||0,'YXZ');dummy.scale.set(sx,sy,sz);dummy.updateMatrix();dummy.matrix.toArray(o.im.instanceMatrix.array,n*16);
    tc.setHex(hex).convertSRGBToLinear();const m=f===undefined?1:f,ca=o.im.instanceColor.array;ca[n*3]=tc.r*m;ca[n*3+1]=tc.g*m;ca[n*3+2]=tc.b*m;
    if(o.tA){o.tA.array[n*2]=tile%4;o.tA.array[n*2+1]=tile>>2;}L.n[kind]=n+1;};
  // upload only the instances in use (the buffers are sized for the worst case, often 10-50x what is drawn), and nothing for an empty kind that was already empty
  L.end=()=>{for(const k in L.m){const o=L.m[k],n=L.n[k],was=o.im.count;o.im.count=n;if(!n&&!was)continue;if(!n)continue;
    const up=(at,w)=>{at.updateRange.offset=0;at.updateRange.count=n*w;at.needsUpdate=true;};up(o.im.instanceMatrix,16);up(o.im.instanceColor,3);if(o.tA)up(o.tA,2);}};
  return L;}

/* =====================================================================
   gatherables: real tropical plants and fungi, rarity from how common they are in the wild
   ===================================================================== */
const RAR=['Common','Rare','Epic','Legendary','Mythic','Celestial','God','Singularity'],RARCOL=[0x5ecbff,0xff6fb5,0xa66bff,0xff3b3b,0xff9a1f,0xffd23f,0xfff2c0,0xff2bd6],RARCSS=['#5ecbff','#ff6fb5','#a66bff','#ff3b3b','#ff9a1f','#ffd23f','#fff2c0','#ff4fe0'];
const gC=(p,x,y,z,r,h,hex,ry,rx,rz,f)=>p('cyl',x,y,z,r,h,r,hex,ry,rx,rz,f);
const gS=(p,x,y,z,sx,sy,sz,hex,ry,rx,rz,f)=>p('sph',x,y,z,sx,sy,sz,hex,ry,rx,rz,f);
const gK=(p,x,y,z,r,h,hex,ry,rx,rz,f)=>p('cone',x,y,z,r,h,r,hex,ry,rx,rz,f);
const gG=(p,x,y,z,w,h,tile,ry,rx)=>p('gcard',x,y,z,w,h,1,0xffffff,ry,rx||0,0,1,tile);
const gX=(p,x,y,z,w,h,tile,ry)=>{gG(p,x,y,z,w,h,tile,ry);gG(p,x,y,z,w,h,tile,ry+1.5708);};
const gFlat=(p,x,y,z,s,tile,ry)=>p('gcard',x-Math.sin(ry)*s/2,y,z-Math.cos(ry)*s/2,s,s,1,0xffffff,ry,1.5708,0,1,tile);
const gL=(p,x,y,z,w,len,tile,hex,ry,rx,f)=>p('strip',x,y,z,w,len,len,hex,ry,rx,0,f===undefined?0.9:f,tile);
const gP=(q,a)=>a[(q()*a.length)|0];
// a fallen log centred on x,z; at(t, side, up) gives a point along it
function gLog(p,x,y,z,q,len,hex){const ry=q()*6.283,sx=Math.sin(ry),cz=Math.cos(ry);p('stem',x-sx*len/2,y+0.5,z-cz*len/2,0.65,len,0.65,hex||0xcfc4b4,ry,1.5708,0,0.8);
  return{ry,at:(t,side,up)=>[x+sx*len*t+cz*side,y+0.5+(up||0),z+cz*len*t-sx*side]};}
const FOR=[JUNGLE,DEEP];
const SPECIES=[
 // ---- plants: common
 {nm:"Coconut",sci:'Cocos nucifera',rar:0,val:6,top:1.8,bio:[BEACH,ISLET,BLACK],fact:"Drifts across oceans and takes root on almost any tropical shore.",
  draw(p,x,y,z,q){for(let i=0;i<3;i++)gS(p,x+(q()-0.5)*2.2,y+0.6,z+(q()-0.5)*2.2,0.7,0.82,0.7,i?0x7a5a36:0x7a9a4a,q()*6,q()*0.6);gL(p,x,y+0.1,z,2.2,5,1,0xd8c890,q()*6,-1.25);}},
 {nm:"Wild Banana",sci:'Musa acuminata',rar:0,val:7,top:4.6,bio:[JUNGLE,DEEP,BAMBOO],fact:"Wild ancestor of the dessert banana. The trunk is really rolled-up leaf stalks.",
  draw(p,x,y,z,q){p('stem',x,y-0.2,z,0.38,3.2,0.38,0xa9bf74,0,0,0,1);for(let k=0;k<5;k++)gL(p,x,y+2.9,z,2.4,5.5,7,0xe9f4dc,k*1.257+q(),-(0.2+q()*0.7));
   gC(p,x+0.75,y+2.5,z,0.07,1.3,0x6a7a3a,0,0,0.55);for(let k=0;k<8;k++){const a=k*0.785;gC(p,x+1.05+Math.cos(a)*0.26,y+1.95-(k%2)*0.3,z+Math.sin(a)*0.26,0.15,0.95,0xe8c93a,a,0.3,0.15);}}},
 {nm:"Taro",sci:'Colocasia esculenta',rar:0,val:6,top:3.2,bio:[SWAMP,JUNGLE,GRASS],fact:"Elephant-ear leaves by the water. One of the oldest crops of tropical Asia.",
  draw(p,x,y,z,q){for(let k=0;k<4;k++){const a=k*1.57+q();gC(p,x+Math.cos(a)*0.3,y+0.9,z+Math.sin(a)*0.3,0.07,1.8,0x7a9a52,0,(q()-0.5)*0.4,(q()-0.5)*0.4);gL(p,x,y+0.3,z,2.6,3.2,7,0xdcecd0,a,-(0.45+q()*0.4));}}},
 {nm:"Fiddlehead Fern",sci:'Diplazium esculentum',rar:0,val:5,top:2.4,bio:[JUNGLE,DEEP,HIGH,SWAMP],fact:"Eaten as greens across Asia and Oceania. You pick the curled young shoots.",
  draw(p,x,y,z,q){for(let k=0;k<2;k++)gL(p,x,y,z,1.8,3.6,2,0xe9f4dc,q()*6,-(0.6+q()*0.4));
   for(let k=0;k<5;k++){const a=q()*6.283,d=0.4+q()*0.7,h=1+q()*0.9,px=x+Math.cos(a)*d,pz=z+Math.sin(a)*d;gC(p,px,y+h/2,pz,0.08,h,0x7aa84a,0,(q()-0.5)*0.3,(q()-0.5)*0.3);gS(p,px,y+h+0.1,pz,0.13,0.24,0.24,0x8fbf5a,a);gS(p,px,y+h+0.1,pz,0.15,0.11,0.11,0x56753a,a);}}},
 {nm:"Bamboo Shoot",sci:'Bambusa (young culm)',rar:0,val:6,top:2.8,bio:[BAMBOO],fact:"New culms pushing up through the bamboo floor. After rain they shoot up fast.",
  draw(p,x,y,z,q){for(let k=0;k<3;k++){const px=x+(q()-0.5)*2,pz=z+(q()-0.5)*2,h=1.2+q()*1.4;gK(p,px,y+h/2-0.1,pz,0.4,h,0x5a3f34);gK(p,px,y+h*0.32,pz,0.5,h*0.7,0x3f2c30,q()*3);gK(p,px,y+h*0.2,pz,0.57,h*0.45,0x6b5a3a,q()*3);}}},
 {nm:"Hibiscus",sci:'Hibiscus rosa-sinensis',rar:0,val:7,top:4.2,bio:[JUNGLE,PLATEAU,GRASS,ISLET],fact:"National flower of Malaysia (bunga raya). Each bloom lasts a single day.",
  draw(p,x,y,z,q){for(let i=0;i<4;i++)p('card',x+(q()-0.5)*2.4,y-0.3,z+(q()-0.5)*2.4,4.6,3.8,1,0xe9f4dc,q()*6.283,(q()-0.5)*0.7,0,0.8,4);
   for(let i=0;i<5;i++)gG(p,x+(q()-0.5)*2.6,y+0.9+q()*1.9,z+(q()-0.5)*2.6,1.3,1.3,GT.HIB,q()*6.283,(q()-0.5)*0.9);}},
 {nm:"Lemongrass",sci:'Cymbopogon citratus',rar:0,val:5,top:4,bio:[GRASS,PLATEAU],fact:"Crush a blade and it smells of lemon. Grows in tight clumps on open grassland.",
  draw(p,x,y,z,q){for(let i=0;i<6;i++)p('card',x+(q()-0.5)*1.2,y-0.1,z+(q()-0.5)*1.2,2.4,3.8,1,0xe6f2a8,q()*6.283,(q()-0.5)*0.35,0,0.95,3);for(let i=0;i<5;i++)gC(p,x+(q()-0.5)*0.9,y+0.3,z+(q()-0.5)*0.9,0.11,0.7,0xe8e6c8,0,(q()-0.5)*0.4,(q()-0.5)*0.4);}},
 {nm:"Turmeric",sci:'Curcuma longa',rar:0,val:7,top:3.4,bio:[JUNGLE,DEEP,BAMBOO],fact:"A ginger relative. Cut the underground rhizome and it is vivid orange.",
  draw(p,x,y,z,q){for(let k=0;k<4;k++)gL(p,x+(q()-0.5)*0.5,y,z+(q()-0.5)*0.5,1.15,3.2,7,0xd8eac4,k*1.6+q(),-(0.08+q()*0.3));for(let k=0;k<4;k++)gS(p,x+(q()-0.5)*1.3,y+0.14,z+(q()-0.5)*1.3,0.2,0.2,0.36,k%2?0xd8a24a:0xe08a2a,q()*3);}},
 // ---- plants: rare (showy but widespread)
 {nm:"Lobster-claw Heliconia",sci:'Heliconia rostrata',rar:1,val:22,top:5.6,bio:[JUNGLE,DEEP,SWAMP],fact:"Chains of red, claw-shaped bracts hang from the stem.",
  draw(p,x,y,z,q){for(let k=0;k<4;k++)gL(p,x,y,z,1.9,5.4,7,0xe9f4dc,k*1.57+q(),-(0.1+q()*0.35));for(let k=0;k<2;k++){const a=q()*6.283,px=x+Math.cos(a)*0.9,pz=z+Math.sin(a)*0.9;gX(p,px,y+1.3,pz,1.5,3.4,GT.HELI,a);}}},
 {nm:"Torch Ginger",sci:'Etlingera elatior',rar:1,val:24,top:6.4,bio:FOR,fact:"Waxy pink flower head. The bud is sliced into Malay laksa.",
  draw(p,x,y,z,q){for(let k=0;k<4;k++)gL(p,x,y,z,1.5,6.2,7,0xd8eac4,k*1.57+q(),-(0.06+q()*0.22));gX(p,x+1.1,y-0.05,z+0.5,1.7,3.6,GT.TORCH,q()*3);gX(p,x-0.9,y-0.05,z-0.7,1.4,3,GT.TORCH,q()*3);}},
 {nm:"Pandan",sci:'Pandanus amaryllifolius',rar:1,val:20,top:3.4,bio:[SWAMP,BEACH,ISLET],fact:"Blade-like leaves knotted into rice and desserts for their fragrance.",
  draw(p,x,y,z,q){for(let k=0;k<13;k++)gL(p,x,y+0.2,z,0.62,3.4,7,0xdff0b0,k*0.97+q()*0.3,-(0.15+(k%4)*0.28));}},
 {nm:"Cacao",sci:'Theobroma cacao',rar:1,val:28,top:6.8,bio:FOR,fact:"The pods grow straight from the trunk. The seeds become chocolate.",
  draw(p,x,y,z,q){p('stem',x,y-0.2,z,0.4,6,0.4,0xd9cfc4,0,(q()-0.5)*0.1,0,0.9);for(let i=0;i<5;i++)p('card',x+(q()-0.5)*2.6,y+3.6+q()*1.5,z+(q()-0.5)*2.6,3.8,3.8,1,0xe9f4dc,q()*6.283,(q()-0.5)*1.2,0,0.85,0);
   for(let i=0;i<6;i++){const a=q()*6.283;gS(p,x+Math.cos(a)*0.52,y+1+q()*3.2,z+Math.sin(a)*0.52,0.26,0.52,0.26,gP(q,[0xd8a82a,0xb5522a,0x8a2f3a,0x9aaa3a]));}}},
 {nm:"Durian",sci:'Durio zibethinus',rar:1,val:34,top:2.4,bio:[DEEP,JUNGLE],fact:"The spiky king of fruits. Ripe ones drop by themselves, so mind your head.",
  draw(p,x,y,z,q){for(let i=0;i<2;i++){const px=x+(i?1.5:-0.6)+(q()-0.5),pz=z+(q()-0.5)*1.6;p('rock',px,y+0.75,pz,0.8,0.92,0.8,0x9a9a44,q()*6);
    for(let k=0;k<14;k++){const a=q()*6.283,el=q()*1.7,dx=Math.sin(el)*Math.cos(a),dy=Math.cos(el),dz=Math.sin(el)*Math.sin(a);gK(p,px+dx*0.95,y+0.75+dy*0.98,pz+dz*0.95,0.14,0.38,0x86863a,Math.atan2(Math.cos(a),Math.sin(a)),el);}}}},
 {nm:"Sacred Lotus",sci:'Nelumbo nucifera',rar:1,val:26,top:2.8,bio:[],water:1,fact:"Rises from mud to flower above the water. Root, seeds and leaves are all eaten.",
  draw(p,x,y,z,q){for(let i=0;i<3;i++)gC(p,x+(q()-0.5)*3,0.07,z+(q()-0.5)*3,1.1+q()*0.5,0.06,0x4f8a3a,q()*6);gC(p,x,0.5,z,0.06,1.2,0x5d8a3a);gX(p,x,0.75,z,1.8,1.8,GT.LOTUS,q()*3);}},
 // ---- plants: rare (scarcer)
 {nm:"Pitcher Plant",sci:'Nepenthes',rar:1,val:95,top:4.6,bio:[HIGH,PLATEAU,SWAMP],fact:"Leaf tips turn into pitchers that drown and digest insects.",
  draw(p,x,y,z,q){for(let k=0;k<3;k++)gL(p,x,y,z,1,2.8,7,0xd8eac4,k*2.1+q(),-(0.3+q()*0.4));for(let k=0;k<3;k++){const a=k*2.1+1+q()*0.5,px=x+Math.cos(a)*0.9,pz=z+Math.sin(a)*0.9;gG(p,px,y+0.5+k*0.6,pz,1.5,2.8,GT.PITCH,a);gG(p,px,y+0.5+k*0.6,pz,1.5,2.8,GT.PITCH,a+1.5708);}}},
 {nm:"Black Bat Flower",sci:'Tacca chantrieri',rar:1,val:110,top:4.4,bio:[DEEP,JUNGLE],fact:"Black, wing-like bracts with long trailing whiskers. Already scarce in the wild.",
  draw(p,x,y,z,q){for(let k=0;k<4;k++)gL(p,x,y,z,1.7,3.4,7,0xd8eac4,k*1.57+q(),-(0.3+q()*0.4));gX(p,x,y+0.7,z,3.2,3.4,GT.BAT,q()*3);}},
 {nm:"Jewel Orchid",sci:'Macodes petola',rar:1,val:120,top:2.2,bio:[DEEP,HIGH],fact:"Dark leaves shot through with gold veins like lightning. Prized for its leaves, not its flowers.",
  draw(p,x,y,z,q){gFlat(p,x,y+0.22,z,2.6,GT.JEWEL,q()*6.283);gC(p,x,y+0.9,z,0.04,1.4,0x8a6a5a);for(let k=0;k<5;k++)gS(p,x+(k%2?0.1:-0.1),y+1+k*0.18,z,0.09,0.09,0.09,0xfff8f0);}},
 {nm:"Silversword",sci:'Argyroxiphium sandwicense',rar:1,val:130,top:3,bio:[VOLCANO],fact:"Silver sword-leaves on high volcanic slopes. Lives for decades, flowers once, then dies.",
  draw(p,x,y,z,q){const r=q()*3;gX(p,x,y-0.6,z,2.9,2.7,GT.SILVER,r);gG(p,x,y-0.6,z,2.9,2.7,GT.SILVER,r+0.785);}},
 // ---- plants: epic (endangered)
 {nm:"Agarwood",sci:'Aquilaria malaccensis',rar:2,val:380,top:3.4,bio:[DEEP,JUNGLE],fact:"The dark resin an infected tree makes is the agarwood of incense and perfume. IUCN: Critically Endangered.",
  draw(p,x,y,z,q){p('stem',x,y-0.3,z,0.95,2.4,0.95,0xb9a890,0,(q()-0.5)*0.2,0,0.85);for(let k=0;k<5;k++){const a=k*1.257+q();p('box',x+Math.cos(a)*0.88,y+0.9+q()*0.7,z+Math.sin(a)*0.88,0.3,1.5,0.22,0x1e140e,Math.PI/2-a);}
   p('stem',x+1.8,y+0.35,z-1.2,0.42,2.8,0.42,0x4a3424,q()*6,1.5708,0,0.6);for(let k=0;k<3;k++)p('box',x-1.2+q()*0.8,y+0.15,z+1+q()*0.6,0.5,0.22,0.3,0x2a1c12,q()*3);}},
 {nm:"Jade Vine",sci:'Strongylodon macrobotrys',rar:2,val:420,top:6.6,bio:FOR,fact:"Long hanging trusses of turquoise, claw-shaped flowers. Native only to the Philippines; pollinated by bats.",
  draw(p,x,y,z,q){const a=q()*6.283,ux=Math.cos(a),uz=Math.sin(a);p('stem',x-ux*2.2,y-0.3,z-uz*2.2,0.3,6.2,0.3,0xc9c6b4,0,0,0,0.85);p('stem',x+ux*2.2,y-0.3,z+uz*2.2,0.26,6.2,0.26,0xc9c6b4,0,0,0,0.85);
   p('stem',x-ux*2.5,y+5.7,z-uz*2.5,0.2,5,0.2,0x8a7a66,Math.atan2(ux,uz),1.5708,0,0.8);for(let k=0;k<4;k++)p('card',x+ux*(k-1.5)*1.3,y+5.2,z+uz*(k-1.5)*1.3,3,2.6,1,0xe9f4dc,q()*6.283,(q()-0.5)*1.4,0,0.85,4);
   for(let k=0;k<3;k++)gX(p,x+ux*(k-1)*1.5,y+2.2,z+uz*(k-1)*1.5,1.25,3.5,GT.JADE,q()*3);}},
 {nm:"Corpse Flower",sci:'Amorphophallus titanum',rar:2,val:450,top:7.6,bio:[DEEP],fact:"The largest unbranched flower spike on Earth. Opens for about two days every few years and reeks of rotting meat.",
  draw(p,x,y,z,q){gX(p,x,y-0.2,z,4.2,7,GT.TITAN,q()*3);}},
 // ---- plants: legendary
 {nm:"Rafflesia",sci:'Rafflesia arnoldii',rar:3,val:1500,top:2.4,bio:[DEEP],fact:"The largest single flower in the world, about a metre across. No leaves, stem or roots: it lives as a parasite inside a vine.",
  draw(p,x,y,z,q){const r0=q()*6.283;for(let k=0;k<5;k++){const a=r0+k*1.2566;gS(p,x+Math.cos(a)*1.55,y+0.35,z+Math.sin(a)*1.55,1.05,0.34,1.25,0x9a3418,Math.atan2(Math.cos(a),Math.sin(a)),-0.12);}
   gC(p,x,y+0.42,z,1,0.72,0x7a2410);gC(p,x,y+0.8,z,0.62,0.08,0x1e0705);gFlat(p,x,y+0.74,z,5.5,GT.RAFF,Math.PI/2-r0);}},
 {nm:"Rothschild's Slipper Orchid",sci:'Paphiopedilum rothschildianum',rar:3,val:2000,top:5,bio:[HIGH,PLATEAU],fact:"Wild only on Mount Kinabalu. Critically Endangered, and a plant can take 15 years to flower.",
  draw(p,x,y,z,q){const r=q()*6.283;for(let k=0;k<6;k++)gL(p,x,y,z,0.6,2,7,0xd8eac4,k*1.05+q()*0.3,-(0.7+q()*0.4));gC(p,x,y+1.3,z,0.05,2.6,0x6a5a4a);gG(p,x,y+1,z,3.6,2.5,GT.SLIP,r);gG(p,x,y+2.3,z,3.2,2.2,GT.SLIP,r+0.6);}},
 // ---- fungi: common
 {nm:"Oyster Mushroom",sci:'Pleurotus',rar:0,val:6,top:2.2,fungus:1,bio:[JUNGLE,DEEP,BAMBOO,SWAMP,HIGH],fact:"Grows in overlapping shelves on dead wood. Named for its oyster-shell shape.",
  draw(p,x,y,z,q){const L=gLog(p,x,y,z,q,5);for(let k=0;k<8;k++){const sd=q()<0.5?-1:1,c=L.at((q()-0.5)*0.8,sd*0.75,0.1+q()*0.5);gS(p,c[0],c[1],c[2],0.5,0.14,0.62,k%2?0xd9d2c4:0xb9b0a4,L.ry+sd*1.5708);}}},
 {nm:"Wood Ear",sci:'Auricularia',rar:0,val:6,top:2.2,fungus:1,bio:[JUNGLE,DEEP,SWAMP],fact:"Rubbery and ear-shaped when wet. Common on rotting branches in damp forest.",
  draw(p,x,y,z,q){const L=gLog(p,x,y,z,q,4.5);for(let k=0;k<8;k++){const sd=q()<0.5?-1:1,c=L.at((q()-0.5)*0.8,sd*0.62,0.25+q()*0.4);gS(p,c[0],c[1],c[2],0.34,0.2,0.42,k%3?0x5a3424:0x6e4230,L.ry+sd*1.5708,0.5);}}},
 {nm:"Split Gill",sci:'Schizophyllum commune',rar:0,val:5,top:2.2,fungus:1,bio:[JUNGLE,DEEP,GRASS,BAMBOO,PLATEAU,SWAMP],fact:"Often called the most widespread fungus on Earth. Eaten in Malaysia and Myanmar.",
  draw(p,x,y,z,q){const L=gLog(p,x,y,z,q,4.5,0xb8ad9c);for(let k=0;k<14;k++){const sd=k%2?-1:1,c=L.at(-0.42+k*0.062,sd*(0.55+q()*0.12),0.25+q()*0.45);gS(p,c[0],c[1],c[2],0.2,0.07,0.27,0xe8e4dc,L.ry+sd*1.5708);}}},
 {nm:"Turkey Tail",sci:'Trametes versicolor',rar:0,val:7,top:2.2,fungus:1,bio:[JUNGLE,DEEP,HIGH,BAMBOO],fact:"Concentric bands of brown, grey-blue and cream, like a fanned turkey tail.",
  draw(p,x,y,z,q){const L=gLog(p,x,y,z,q,5);for(let k=0;k<6;k++){const sd=k%2?-1:1,c=L.at(-0.38+k*0.15,sd*0.5,0.25+(k%3)*0.2);p('gcard',c[0],c[1],c[2],1.5,1.1,1,0xffffff,L.ry+sd*1.5708,1.15,0,1,GT.TURKEY);}}},
 // ---- fungi: rare (scarcer)
 {nm:"Cup Fungus",sci:'Cookeina',rar:1,val:22,top:2,fungus:1,bio:[DEEP,JUNGLE,SWAMP],fact:"Pink and orange goblets on fallen twigs in tropical forest.",
  draw(p,x,y,z,q){const ry=q()*6.283;p('stem',x-Math.sin(ry)*1.3,y+0.15,z-Math.cos(ry)*1.3,0.12,2.6,0.12,0x8a7a66,ry,1.5708,0,0.7);
   for(let k=0;k<5;k++){const t=(k-2)*0.45,px=x+Math.sin(ry)*t+(q()-0.5)*0.3,pz=z+Math.cos(ry)*t+(q()-0.5)*0.3;gC(p,px,y+0.5,pz,0.04,0.5,0xf6efe6);gK(p,px,y+0.95,pz,0.3,0.44,k%2?0xf08a6a:0xf2a07a,0,Math.PI);}}},
 {nm:"Termite Mushroom",sci:'Termitomyces',rar:1,val:30,top:4,fungus:1,bio:[GRASS,BAMBOO,PLATEAU],fact:"Farmed by termites inside their nest. Pops up around the mound after rain and is prized for its flavour.",
  draw(p,x,y,z,q){p('rock',x,y+1.2,z,1.5,2.6,1.5,0xb98a5e,q()*6);for(let k=0;k<5;k++){const a=q()*6.283,d=1.7+q()*0.9,px=x+Math.cos(a)*d,pz=z+Math.sin(a)*d,h=0.9+q()*0.5;gC(p,px,y+h/2,pz,0.09,h,0xf0ead8);gK(p,px,y+h+0.1,pz,0.55,0.34,0xdccdb0);gS(p,px,y+h+0.24,pz,0.13,0.1,0.13,0x7a5a3c);}}},
 // ---- fungi: rare
 {nm:"Reishi",sci:'Ganoderma lucidum',rar:1,val:100,top:3,fungus:1,bio:[DEEP,JUNGLE,HIGH],fact:"A lacquered, red-brown bracket. Wild ones are rare finds on old trees.",
  draw(p,x,y,z,q){p('stem',x,y-0.3,z,0.9,1.7,0.9,0xa89880,q()*6,0,0,0.8);for(let k=0;k<2;k++){const a=q()*6.283,px=x+Math.cos(a)*1.2,pz=z+Math.sin(a)*1.2,py=y+0.6+k*0.5,ry=Math.atan2(Math.cos(a),Math.sin(a));
    gS(p,px,py-0.05,pz,0.82,0.1,0.98,0xe8c05a,ry);gS(p,px-Math.cos(a)*0.08,py,pz-Math.sin(a)*0.08,0.72,0.15,0.88,0x8a2a1a,ry);}}},
 {nm:"Bridal Veil Stinkhorn",sci:'Phallus indusiatus',rar:1,val:115,top:3.2,fungus:1,bio:[BAMBOO,DEEP],fact:"Drops a white lace skirt from under its cap. Fruits in bamboo forest after heavy rain; a delicacy in Chinese cooking.",
  draw(p,x,y,z,q){gX(p,x,y-0.05,z,1.8,2.5,GT.VEIL,q()*3);gX(p,x+1.2,y-0.05,z+0.7,1.25,1.75,GT.VEIL,q()*3);}},
 {nm:"Indigo Milk Cap",sci:'Lactarius indigo',rar:1,val:105,top:2,fungus:1,bio:[HIGH,DEEP],fact:"Blue all over, and it bleeds blue milk when cut. An edible blue mushroom.",
  draw(p,x,y,z,q){for(let k=0;k<2;k++){const px=x+(k?1:-0.4),pz=z+(q()-0.5)*1.2;gC(p,px,y+0.35,pz,0.17,0.7,0x6f8ac8);gS(p,px,y+0.75,pz,0.62,0.2,0.62,0x3f5fae);gS(p,px,y+0.84,pz,0.26,0.08,0.26,0x2c4590);}}},
 // ---- fungi: epic
 {nm:"Night-light Mushroom",sci:'Mycena chlorophos',rar:2,val:340,top:2.6,fungus:1,bio:[DEEP,BAMBOO,SWAMP],fact:"Its cap and gills give off a pale green light. Grows in clusters on rotting twigs in subtropical Asia.",
  draw(p,x,y,z,q){const L=gLog(p,x,y,z,q,4,0x8a9a7a);for(let k=0;k<9;k++){const c=L.at((q()-0.5)*0.85,(q()-0.5)*0.8,0.6),h=0.3+q()*0.4;gC(p,c[0],c[1]+h/2,c[2],0.025,h,0xe8f4e0);gS(p,c[0],c[1]+h,c[2],0.2,0.13,0.2,0xd8f6c8);p('glow',c[0],c[1]+h,c[2],0.36,0.28,0.36,0x66ff8a);}}},
 {nm:"Zombie-ant Fungus",sci:'Ophiocordyceps unilateralis',rar:2,val:360,top:2.8,fungus:1,bio:[DEEP,JUNGLE],fact:"Takes over an ant, makes it bite a leaf and die, then grows a stalk from its head to rain spores.",
  draw(p,x,y,z,q){const ry=q()*6.283;gL(p,x,y+0.2,z,1.5,3,7,0xd8eac4,ry,-0.85);const ax=x-Math.sin(ry)*1.75,az=z-Math.cos(ry)*1.75,ay=y+1.5;
   gS(p,ax,ay,az,0.16,0.14,0.22,0x1a1410,ry);gS(p,ax+Math.sin(ry)*0.3,ay+0.02,az+Math.cos(ry)*0.3,0.14,0.13,0.18,0x1a1410,ry);gS(p,ax-Math.sin(ry)*0.28,ay+0.03,az-Math.cos(ry)*0.28,0.12,0.11,0.12,0x241a12);
   gC(p,ax-Math.sin(ry)*0.3,ay+0.5,az-Math.cos(ry)*0.3,0.035,0.95,0x7a5240,ry,0.3);gS(p,ax-Math.sin(ry)*0.42,ay+0.62,az-Math.cos(ry)*0.42,0.1,0.1,0.1,0x9a6a48);}},
 // ---- fungi: legendary
 {nm:"Titan Termite Mushroom",sci:'Termitomyces titanicus',rar:3,val:1300,top:4.6,fungus:1,bio:[GRASS],fact:"The largest edible mushroom in the world. The cap can reach a metre across and it only grows from termite nests.",
  draw(p,x,y,z,q){p('rock',x+2.6,y+1.6,z,2.2,3.4,2.2,0xb98a5e,q()*6);gC(p,x,y+1.3,z,0.42,2.6,0xf2ecd8);gC(p,x,y+2.56,z,2.3,0.14,0xf5efe0);gS(p,x,y+2.76,z,2.6,0.5,2.6,0xe2d2ae);gS(p,x,y+3.05,z,0.9,0.3,0.9,0x8a6a48);}},
];
/*FLORA*/
const GSP=[],gGrid=new Map(),GCELL=64;let gRespawn=()=>{};
(function(){const q=mulberry32(77123),STEP=24,WT=[0.6969,0.9069,0.9719,0.9887,0.9967,0.9991,0.9999,1],WTR=[0.73394,0.93667,0.98373,0.99346,0.99810,0.99949,0.99995,1]   // WT: the odds a plant ends up with. WTR: the roll before Common/Rare/Epic are thinned (kept 55/60/80%) at the first planting;   // Epic, Mythic, Celestial and God at 0.6x, the rest went to Common
  // inside a tier the commonest (rank 0) turns up about three times as often as the rarest (rank 9)
  const wPick=(L,u)=>{let T=0;for(const i of L)T+=1-0.07*(SPECIES[i].rank|0);u*=T;for(const i of L){u-=1-0.07*(SPECIES[i].rank|0);if(u<=0)return i;}return L[L.length-1];};
  const WATG=[[],[],[],[],[],[],[],[]];SPECIES.forEach((s,i)=>{if(s.water&&!s.retired)WATG[s.rar].push(i);});
  const byBio=[];for(let b=0;b<15;b++)byBio[b]=[[],[],[],[],[],[],[],[]];SPECIES.forEach((s,i)=>s.bio.forEach(b=>byBio[b][s.rar].push(i)));
  for(let gz=-WORLD+60;gz<WORLD-60;gz+=STEP)for(let gx=-WORLD+60;gx<WORLD-60;gx+=STEP){
    const x=gx+(q()-0.5)*STEP*0.9,z=gz+(q()-0.5)*STEP*0.9,roll=q(),tr=q(),pk=q(),seed=(q()*1e9)|0;if(roll>0.36)continue;
    const k=nearIdx(x,z),b=B[k],h=getHeight(x,z);let sp=-1,y=h;
    if(Math.hypot(x-SITES.spawn.x,z-SITES.spawn.z)<48)continue;
    let t=0;while(tr>WTR[t])t++;
    if(h<-0.2){if((b===SWAMP||b===LAKE)&&h>-3.2&&WATG[t].length){sp=wPick(WATG[t],pk);y=0;}else continue;}
    else{if(slopeAt(x,z)>0.9||blockedVeg(x,z))continue;if(b===VOLCANO&&VTa[k]>VOLC.rim-0.04)continue;
      while(t>=0&&!byBio[b][t].length)t--;if(t<0)continue;if(t<3&&hash2(Math.round(x),Math.round(z),977)>[0.55,0.6,0.8][t])continue;const list=byBio[b][t];sp=wPick(list,pk);}
    if(hash2(Math.round(x),Math.round(z),4441)>0.667)continue;   // overall density x0.75, same tier mix
    addG(sp,x,y,z,seed);}
  // every Common, Rare and Epic plant grows in at least two spots; Legendary and up follow the odds alone and may be missing from a map
  const cnt=new Array(SPECIES.length).fill(0);for(const s of GSP)cnt[s.sp]++;
  SPECIES.forEach((S,i)=>{if(S.water&&!S.retired){for(let tries=0,need=S.rar>=3?0:2;cnt[i]<need&&tries<60000;tries++){const x=(q()*2-1)*(WORLD-80),z=(q()*2-1)*(WORLD-80),k=nearIdx(x,z),h=getHeight(x,z);
      if((B[k]!==SWAMP&&B[k]!==LAKE)||h>=-0.2||h<=-3.2)continue;addG(i,x,0,z,(q()*1e9)|0);cnt[i]++;}return;}
    if(!S.bio.length)return;for(let tries=0,need=S.rar>=3?0:2;cnt[i]<need&&tries<40000;tries++){const x=(q()*2-1)*(WORLD-80),z=(q()*2-1)*(WORLD-80),k=nearIdx(x,z),h=getHeight(x,z);
      if(S.bio.indexOf(B[k])<0||h<0.3||slopeAt(x,z)>0.9||blockedVeg(x,z)||Math.hypot(x-SITES.spawn.x,z-SITES.spawn.z)<48)continue;addG(i,x,h,z,(q()*1e9)|0);cnt[i]++;}});
  // the island keeps the same number of gatherables: each one picked is replaced somewhere random, with a tier drawn
  // from the island's own starting mix, so the share of every tier never drifts
  const TW=[0,0,0,0,0,0,0,0];for(const g of GSP)TW[SPECIES[g.sp].rar]++;const TWS=TW.reduce((a,b)=>a+b,0);
  // a replacement plant rolls its tier on the same odds as the map did (WT), so rare tiers can turn up even on a map that started without them
  gRespawn=function(o){const r=Math.random,near=o&&o.near,forced=o&&o.t>0;let t=forced?Math.max(o.t,tierRoll()):tierRoll();
    for(let tries=0;tries<600;tries++){if(near&&!forced&&tries%200===199&&t>0)t--;let x,z;if(near){const a=r()*6.283,d=60+r()*(260+tries*2.5);x=P.x+Math.cos(a)*d;z=P.z+Math.sin(a)*d;if(Math.abs(x)>WORLD-80||Math.abs(z)>WORLD-80)continue;}else{x=(r()*2-1)*(WORLD-80);z=(r()*2-1)*(WORLD-80);if(Math.hypot(x-P.x,z-P.z)<90)continue;}if(Math.hypot(x-SITES.spawn.x,z-SITES.spawn.z)<48)continue;
      const k=nearIdx(x,z),b=B[k],h=getHeight(x,z);
      if(h<-0.2){if((b===SWAMP||b===LAKE)&&h>-3.2&&WATG[t].length){const s=addG(wPick(WATG[t],r()),x,0,z,(r()*1e9)|0);if(o&&o.ev)s.ev=1;return;}continue;}
      if(h<0.3||slopeAt(x,z)>0.9||blockedVeg(x,z)||(b===VOLCANO&&VTa[k]>VOLC.rim-0.04)||!byBio[b][t].length)continue;
      {const s=addG(wPick(byBio[b][t],r()),x,h,z,(r()*1e9)|0);if(o&&o.ev)s.ev=1;}return;}};
  function addG(sp,x,y,z,seed){const s={sp,x,y,z,seed,until:0};GSP.push(s);const key=Math.floor(x/GCELL)*4096+Math.floor(z/GCELL);let a=gGrid.get(key);if(!a){a=[];gGrid.set(key,a);}a.push(s);return s;}
})();
// the light show around anything gatherable: halo, rune ring on the ground, rising sparkles, and a beam for epic and legendary
const GSCALE=1.7;   // everything gatherable is drawn this much larger than life so it reads from a distance
function plantFx(put,x,y,z,sp,seed,lite,nb){const col=RARCOL[sp.rar],w=sp.top*1.25+3.4,hh=sp.top*1.15+2.6,q=mulberry32(seed+17);
  if(!lite)put('aura',x,y+sp.top*0.45,z,w,hh,1,col);put('aura',x,y+0.5,z,w*0.7,1.8,1,col);put('aura',x,y+0.4,z,w*1.75,1,4,col);
  for(let i=0,n=5+Math.min(sp.rar,5)*3;i<n;i++){const a=q()*6.283,r=q()*w*0.45;put('aura',x+Math.cos(a)*r,y+0.2+q()*1.4,z+Math.sin(a)*r,0.55+q()*0.45+sp.rar*0.14,hh+1.5+sp.rar*1.6,3,col);}
  if(sp.rar>=2&&!nb){const bh=[0,0,18,34,46,60,78,100][sp.rar];put('aura',x,y+bh/2,z,1.6+sp.rar*0.5,bh,2,col);if(sp.rar>=5)put('aura',x,y+bh*0.3,z,4+sp.rar,bh*0.6,2,sp.rar===7?0x6a5cff:0xffffff);}
  if(sp.rar>=4&&!lite)for(let i=0;i<sp.rar;i++){const a=i/sp.rar*6.283;put('glow',x+Math.cos(a)*w*0.42,y+hh*0.5+Math.sin(a*2)*1.2,z+Math.sin(a)*w*0.42,0.35,0.35,0.35,col);}}
/* ---------- relic auras (shader in part_gfx2): the higher the tier, the bigger the show ----------
   Epic: rune circle and orbiting sparks · Legendary: a ring of fire · Mythic: vortex, pillar and helix · Celestial: golden pillar, halos, a ring in the sky
   God: a column to the heavens, turning god-rays, a stair of sky rings, lightning · Singularity: a black hole with its disc, jets, and everything falling in. */
function relicLayer(MAX){const g=new THREE.InstancedBufferGeometry();g.index=quadGeo.index;g.setAttribute('position',quadGeo.attributes.position);g.setAttribute('uv',quadGeo.attributes.uv);
  const mk=(nm,k)=>{const a=new THREE.InstancedBufferAttribute(new Float32Array(MAX*k),k);a.setUsage(THREE.DynamicDrawUsage);g.setAttribute(nm,a);return a;};
  const aC=mk('aC',3),aS=mk('aS',4),aQ=mk('aQ',4),aA=mk('aCol',3),aB=mk('aCol2',3),aFd=mk('aF',1),mesh=new THREE.Mesh(g,relicMat);mesh.frustumCulled=false;mesh.renderOrder=6;mesh.visible=false;scene.add(mesh);
  let n=0;const c1=new THREE.Color(),c2=new THREE.Color();
  const put=(mode,x,y,z,sx,sy,col,col2,q0,q1,q2,q3,fade,sd)=>{if(n>=MAX)return;if(fade!==undefined&&fade<=0.004)return;aFd.array[n]=fade===undefined?1:Math.min(1,fade);c1.setHex(col);c2.setHex(col2===undefined?col:col2);
    aC.array[n*3]=x;aC.array[n*3+1]=y;aC.array[n*3+2]=z;aS.array[n*4]=sx;aS.array[n*4+1]=sy;aS.array[n*4+2]=mode;aS.array[n*4+3]=sd===undefined?(n*1.618+x*0.37+z*0.21)%97:sd%97;
    aQ.array[n*4]=q0||0;aQ.array[n*4+1]=q1||0;aQ.array[n*4+2]=q2||0;aQ.array[n*4+3]=q3===undefined?1:q3;aA.array[n*3]=c1.r;aA.array[n*3+1]=c1.g;aA.array[n*3+2]=c1.b;aB.array[n*3]=c2.r;aB.array[n*3+1]=c2.g;aB.array[n*3+2]=c2.b;n++;};
  return{put,begin(){n=0;},end(){g.instanceCount=n;mesh.visible=n>0;if(!n)return;for(const[a,k]of[[aC,3],[aS,4],[aQ,4],[aA,3],[aB,3],[aFd,1]]){a.updateRange.offset=0;a.updateRange.count=n*k;a.needsUpdate=true;}},count:()=>n,mesh,geo:g};}
const RELIC=relicLayer(3200);
const RELIC_FAR=[0,0,150,170,650,1800,1e9,1e9];   // how far away each tier's aura is still drawn
function relicFx(x,y,z,rar,T,W){const R=RELIC.put,N=(k,f)=>{for(let i=0;i<k;i++)f(i);},mid=y+T*0.55,WH=0xffffff;
  if(rar===2){const c=0xa66bff,d=0xd08cff;R(0,x,mid,z,W*1.9,W*1.9,c,d,0,0,0,0.55);R(20,x,y+0.35,z,W*2.6,0,c,d,0.3,0,3,1.2);R(22,x,y+0.4,z,W*3.4,0,c,d,0.4,0,0,0.8);N(6,()=>R(3,x,y,z,0.9,0.9,c,d,W*0.55,T*0.6,1.4,0.5));return;}
  if(rar===3){const c=0xff3b3b,d=0xffb03a,e=0xffe27a;R(20,x,y+0.35,z,W*3,0,c,d,0.35,0,4,1);R(1,x,mid,z,W*3.2,W*3.2,c,d,8,0.5,0,0.55);
    N(3,i=>{const a=i*2.094+x;R(13,x+Math.cos(a)*W*0.2,y,z+Math.sin(a)*W*0.2,W*0.95,T*1.3+7,c,e,0,0,0,1);});N(12,()=>R(2,x,y+0.3,z,0.8,0.8,d,e,W*0.45,T+12,0.35));N(8,()=>R(3,x,y,z,0.85,0.85,c,d,W*0.6,T*0.6,1.6,0.6));return;}
  if(rar===4){const c=0xff8a14,d=0xff4a1a;R(21,x,y+0.3,z,W*4.4,0,c,d,3,6,1.2,0.9);R(20,x,y+0.42,z,W*3.2,0,c,d,0.35,0,5,1);R(22,x,y+0.5,z,W*6,0,c,d,0.5,0,0,1);
    R(1,x,mid,z,W*4.2,W*4.2,c,d,12,0.5,0,0.65);R(10,x,y,z,4.5,62,c,d,1.4,10,4,1);R(11,x,y,z,W*0.9+2,30,d,c,16,3,2,1);
    N(2,i=>{const a=i*3.14+z;R(13,x+Math.cos(a)*W*0.22,y,z+Math.sin(a)*W*0.22,W*0.9,T*1.2+6,c,d,0,0,0,0.9);});
    N(12,i=>R(3,x,y,z,0.95,0.95,c,d,W*0.7,T*0.7,1.5,i%2?0.4:1.1));N(12,()=>R(2,x,y+0.3,z,0.85,0.85,c,0xffd23f,W*0.5,T+16,0.33));R(7,x,y+T+1.5,z,5,5,0xffb84a,c,0,0,0,0.9);return;}
  if(rar===5){const c=0xffd23f,d=0x7fd8ff,e=0xfff6d0;R(21,x,y+0.3,z,W*5.5,0,c,d,4,7,1,0.9);R(20,x,y+0.42,z,W*4.2,0,c,e,0.3,0,6,1.1);R(22,x,y+0.5,z,W*8,0,c,d,0.45,0,0,1);
    R(1,x,mid,z,W*5.5+8,W*5.5+8,c,e,12,0.4,0,0.7);R(10,x,y,z,8,130,c,d,1.25,14,5,1);R(10,x,y,z,3,130,e,WH,1.1,22,8,0.9);R(11,x,y,z,W+3,60,c,d,20,3,3,1);
    N(3,i=>R(24,x,mid+2+i*5.5,z,W*(1.6+i*0.75),0,c,e,[0.18,-0.15,0.1][i],[-0.12,0.2,0.1][i],[1,-0.8,0.6][i],1));R(24,x,y+70,z,30,0,c,d,0.05,0.04,0.5,0.8);
    R(7,x,y+T+2,z,9,9,e,WH,0,0,0,1);N(16,i=>R(3,x,y,z,1,1,i%3?c:d,WH,W*0.8,T*0.7,1.4,i%2?0.35:1.2));N(14,()=>R(2,x,y+0.3,z,0.9,0.9,c,WH,W*0.55,T+22,0.3));N(12,()=>R(5,x,y,z,0.9,0.9,d,WH,W*1.2,45,0.12));return;}
  if(rar===6){const c=0xfff2c0,d=0xffd23f;R(21,x,y+0.3,z,W*7,0,c,d,6,8,0.8,1);R(20,x,y+0.42,z,W*5.5,0,d,c,0.25,0,6,1.2);R(20,x,y+0.5,z,W*3,0,c,WH,-0.6,0,3,1);N(2,()=>R(22,x,y+0.55,z,W*10,0,c,d,0.6,0,0,1));
    R(1,x,mid+4,z,58,58,c,d,16,0.35,0,0.9);R(1,x,mid+4,z,34,34,d,WH,8,-0.6,0,0.7);R(8,x,mid+T*0.5+10,z,64,64,WH,d,0,0,0,1);R(10,x,y,z,18,260,d,c,1.1,16,5,1);R(10,x,y,z,6,260,c,WH,1,26,9,1.1);R(11,x,y,z,W+5,90,c,d,22,3.5,3,1.1);
    N(3,i=>R(24,x,mid+3+i*7,z,W*(2+i*0.9),0,c,d,[0.2,-0.16,0.12][i],[-0.14,0.22,0.1][i],[1.2,-0.9,0.7][i],1.1));N(3,i=>R(24,x,y+55+i*28,z,34-i*11,0,c,d,0.03*i,0.05,0.5+i*0.3,0.9));
    N(5,i=>{const a=i*1.2566+x;R(12,x+Math.cos(a)*W*0.8,y,z+Math.sin(a)*W*0.8,9,38,c,d,7,7,0,1);});R(7,x,y+T+3,z,16,16,c,WH,0,0,0,1.1);
    N(20,i=>R(3,x,y,z,1.1,1.1,i%3?c:d,WH,W*0.9,T*0.7,1.3,i%2?0.3:1.25));N(16,()=>R(2,x,y+0.3,z,1,1,c,WH,W*0.6,T+30,0.28));N(26,()=>R(5,x,y,z,1,1,c,WH,W*1.6,70,0.1));return;}
  if(rar===7){const c=0xff2bd6,d=0x5a3bff,e=0x39e6ff,hy=y+T+8,hh=hy-y;R(0,x,hy,z,58,58,0x000000,0x000000,0,0,0,1.8);
    R(21,x,y+0.3,z,W*8.5,0,c,d,5,-9,-1.6,1);R(20,x,y+0.42,z,W*6,0,e,c,-0.5,0,7,1.1);N(2,()=>R(22,x,y+0.55,z,W*11,0,c,e,-0.55,0,0,1));
    R(1,x,hy,z,46,46,c,e,16,0.25,0,0.22);R(10,x,y,z,10,360,c,d,1.05,18,7,1);R(10,x,y,z,3.4,360,e,WH,1,30,12,1);
    R(6,x,hy,z,22,22,c,d,0,0,0,1);R(23,x,hy,z,24,0,c,e,0.42,0.2,2.2,1.15);R(24,x,hy,z,34,0,e,c,1.15,-0.4,2,0.9);R(24,x,hy,z,30,0,d,c,-0.9,0.7,-1.6,0.8);
    N(44,i=>R(4,x,y,z,1.1,1.1,i%3?c:e,WH,34,hh,0.22));N(14,i=>R(3,x,y,z,0.9,0.9,i%2?e:c,WH,8,hh,2.4,0.4+i*0.15));N(10,()=>R(2,x,y+0.3,z,0.9,0.9,d,e,W*0.6,hh,0.3));
    N(6,i=>{const a=i*1.047+z,rr=5+(i%3)*2.2;R(12,x+Math.cos(a)*rr,hy-13,z+Math.sin(a)*rr,8,26,i%2?e:d,c,8,9,0,1);});}}
const gLayer=DynLayer({box:260,cyl:1500,sph:2000,cone:1100,stem:320,rock:160,card:700,strip:900,gcard:700,glow:400,aura:1600});
let gLastX=1e9,gLastZ=1e9,gDirty=true,gNear=[],gTick=0;
function gRebuild(now){gLayer.begin();gNear=[];const RAD=150,i0=Math.floor((P.x-RAD)/GCELL),i1=Math.floor((P.x+RAD)/GCELL),j0=Math.floor((P.z-RAD)/GCELL),j1=Math.floor((P.z+RAD)/GCELL);
  for(let i=i0;i<=i1;i++)for(let j=j0;j<=j1;j++){const a=gGrid.get(i*4096+j);if(!a)continue;
    for(const s of a){if(s.until>now||Math.hypot(s.x-P.x,s.z-P.z)>RAD)continue;const sp=SPECIES[s.sp];drawScaled(gLayer.put,sp,s.x,s.y,s.z,GSCALE,s.seed);
      plantFx(gLayer.put,s.x,s.y,s.z,{rar:sp.rar,top:sp.top*GSCALE},s.seed,false,sp.rar>=4);gNear.push(s);}}
  gLayer.end();beacon.rebuild(now);
  RELIC.begin();for(const s of GSP){const sp=SPECIES[s.sp];if(sp.rar<2||s.until>now||Math.hypot(s.x-P.x,s.z-P.z)>RELIC_FAR[sp.rar])continue;const T=sp.top*GSCALE;relicFx(s.x,s.y,s.z,sp.rar,T,T*1.25+3.4);}RELIC.end();}
// Rare glints: every Mythic-or-better plant in the world throws a small light above the canopy in its tier colour.
// Too faint to read from far off with the naked eye; through the telescope, from a lookout, they tell you where to go.
const beacon=(function(){const MAXB=200,geo=new THREE.BufferGeometry(),pos=new Float32Array(MAXB*3),col=new Float32Array(MAXB*3);geo.setAttribute('position',new THREE.BufferAttribute(pos,3));geo.setAttribute('color',new THREE.BufferAttribute(col,3));geo.setDrawRange(0,0);
  const c=document.createElement('canvas');c.width=c.height=64;const g=c.getContext('2d'),r=g.createRadialGradient(32,32,0,32,32,32);r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(0.2,'rgba(255,255,255,.7)');r.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=r;g.fillRect(0,0,64,64);
  g.fillStyle='rgba(255,255,255,.9)';g.fillRect(31,2,2,60);g.fillRect(2,31,60,2);
  const m=new THREE.Points(geo,new THREE.PointsMaterial({size:15,map:new THREE.CanvasTexture(c),vertexColors:true,transparent:true,blending:THREE.AdditiveBlending,depthWrite:false,fog:false,sizeAttenuation:true,toneMapped:false}));m.frustumCulled=false;scene.add(m);
  const tc=new THREE.Color();return{rebuild(now){let n=0;for(const s of GSP){const sp=SPECIES[s.sp];if(sp.rar<4||s.until>now||n>=MAXB)continue;pos[n*3]=s.x;pos[n*3+1]=s.y+66+sp.rar*4;pos[n*3+2]=s.z;tc.setHex(RARCOL[sp.rar]);col[n*3]=tc.r;col[n*3+1]=tc.g;col[n*3+2]=tc.b;n++;}
    geo.setDrawRange(0,n);geo.attributes.position.needsUpdate=true;geo.attributes.color.needsUpdate=true;}};})();
function gUpdate(now,dt){gTick+=dt;if(gTick>6){gTick=0;gDirty=true;}
  if(gDirty||Math.abs(P.x-gLastX)>12||Math.abs(P.z-gLastZ)>12){gLastX=P.x;gLastZ=P.z;gDirty=false;gRebuild(now);}
  let best=null,bd=64;for(const s of gNear){if(s.until>now)continue;const d=(s.x-P.x)*(s.x-P.x)+(s.z-P.z)*(s.z-P.z);if(d<bd){bd=d;best=s;}}return best;}

/* =====================================================================
   animals
   ===================================================================== */
function mk(geo,mat,sx,sy,sz,x,y,z,parent){const m=new THREE.Mesh(geo,mat);m.scale.set(sx,sy,sz);m.position.set(x,y,z);m.castShadow=true;parent.add(m);return m;}
// One continuous skin instead of separate blobs: rings [z, half-width, half-height, y] are smoothed with a spline and
// joined into a single tube, so the torso flows from rump to chest with a real ribcage, waist tuck and shoulders.
function loft(rings,mat,parent,seg){seg=seg||20;const cz=[],cw=[],ch=[],cy=[];
  const pts=rings.map(r=>new THREE.Vector3(r[1],r[2],r[0])),ys=rings.map(r=>new THREE.Vector3(r[3]||0,0,r[0])),c1=new THREE.CatmullRomCurve3(pts,false,'centripetal'),c2=new THREE.CatmullRomCurve3(ys,false,'centripetal'),n=rings.length*5;
  for(let i=0;i<=n;i++){const p=c1.getPoint(i/n),q=c2.getPoint(i/n);cz.push(p.z);cw.push(Math.max(0.001,p.x));ch.push(Math.max(0.001,p.y));cy.push(q.x);}
  const pos=[],uv=[],idx=[];for(let i=0;i<=n;i++)for(let j=0;j<=seg;j++){const u=j/seg,a=(u-0.25)*6.2832-1.5708;pos.push(Math.cos(a)*cw[i],cy[i]+Math.sin(a)*ch[i]*(Math.sin(a)<0?1:0.92),cz[i]);uv.push(u,i/n);}
  for(let i=0;i<n;i++)for(let j=0;j<seg;j++){const a=i*(seg+1)+j,b=a+1,c=a+seg+1,d=c+1;idx.push(a,b,c,b,d,c);}
  const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uv,2));g.setIndex(idx);g.computeVertexNormals();g.userData.own=1;
  const nr=g.attributes.normal;for(let i=0;i<=n;i++){const a=i*(seg+1),b=a+seg,x=nr.getX(a)+nr.getX(b),y=nr.getY(a)+nr.getY(b),z=nr.getZ(a)+nr.getZ(b),l=Math.hypot(x,y,z)||1;nr.setXYZ(a,x/l,y/l,z/l);nr.setXYZ(b,x/l,y/l,z/l);}
  const m=new THREE.Mesh(g,mat);m.castShadow=true;parent.add(m);return m;}
// legs use the back half of the skin only, so the pale belly colour never wraps onto them
const LEGM=new Map();function legMat(m){if(!m.map)return m;if(!LEGM.has(m)){const c=m.clone(),t=m.map.clone();t.repeat.set(0.3,1);t.offset.set(0.6,0);t.needsUpdate=true;c.map=t;c.bumpMap=t;LEGM.set(m,c);}return LEGM.get(m);}
function buildQuad(o){const lm=o.matL||legMat(o.mat),mh=o.matH||o.mat,tl=o.tilt||0;const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();body.position.y=o.hgt;g.add(body);const mat=o.mat,L=o.len;
  {const w=o.bw,h=o.bh,lo=o.sprawl?0.4:1;loft([[-L*0.54,w*0.2,h*0.25,h*0.1],[-L*0.47,w*0.72,h*0.78,h*0.04],[-L*0.3,w*1.06,h*1.02,0],[-L*0.08,w*0.9,h*(1-0.14*lo),h*0.07*lo],[L*0.16,w*1.02,h*(1+0.1*lo),-h*0.05*lo],[L*0.34,w*1.04,h*1.04,h*0.02],[L*0.46,w*0.74,h*0.82,h*0.12],[L*0.54,w*0.4,h*0.5,h*0.22]],mat,body,22);}
  const neck=new THREE.Group();neck.position.set(0,o.bh*o.neckUp,L*0.4);body.add(neck);
  {const nk=o.neckK||1;loft([[-o.neckL*0.45,o.bw*0.6*nk,o.bh*0.66*nk,-o.bh*0.08],[o.neckL*0.1,o.bw*0.66*nk,o.bh*0.72*nk,0],[o.neckL*0.55,Math.max(o.headW*0.92,o.bw*0.56*nk),Math.max(o.headW*0.86,o.bh*0.6*nk),0],[o.neckL*1.0,o.headW*0.9,o.headW*0.8,0]],mh,neck,18);}
  const head=new THREE.Group();head.position.set(0,0,o.neckL*0.85);neck.add(head);
  const sz0=o.headL*0.6+o.snoutL*0.4;
  {const hw=o.headW,hl=o.headL,sw=o.snoutW,sl=o.snoutL;loft([[-hl*0.3,hw*0.7,hw*0.66,0],[hl*0.05,hw*1.0,hw*0.88,hw*0.02],[hl*0.42,hw*0.96,hw*0.8,0],[hl*0.66,Math.max(sw*1.15,hw*0.7),sw*0.72+hw*0.12,-hw*0.06],[sz0+sl*0.1,sw*1.02,sw*0.6,-hw*0.1],[sz0+sl*0.5,sw*0.94,sw*0.52,-hw*0.1],[sz0+sl*0.66,sw*0.5,sw*0.3,-hw*0.1]],mh,head,18);
    for(const sd of[-1,1]){mk(bodyGeo,mh,o.eye*1.7,o.eye*0.7,o.eye*2,sd*hw*o.eyeX*0.9,hw*o.eyeY+o.eye*1.05,hl*0.45,head);}}
  mk(bodyGeo,mouthMat,o.snoutW*0.82,o.snoutW*0.2,o.snoutL*0.56,0,-o.headW*0.3,sz0-o.snoutL*0.04,head);
  const jaw=new THREE.Group();jaw.position.set(0,-o.headW*0.36,o.headL*0.3);head.add(jaw);
  const jz=o.headL*0.28+o.snoutL*0.42;mk(bodyGeo,mh,o.snoutW*0.86,o.snoutW*0.28,o.snoutL*0.6,0,0,jz,jaw);
  for(let i=0;i<o.teeth;i++){const u=i/(o.teeth-1),sd=i%2?1:-1,zz=(u-0.35)*o.snoutL*1.05,xx=sd*o.snoutW*(0.72-u*0.3);
    const t1=mk(coneGeo,toothMat,o.tooth,o.tooth*3.2,o.tooth,xx,-o.headW*0.34,sz0+zz,head);t1.rotation.x=Math.PI;mk(coneGeo,toothMat,o.tooth,o.tooth*2.8,o.tooth,xx*0.9,o.snoutW*0.24,jz+zz,jaw);}
  for(const sd of[-1,1]){mk(sphGeo,eyeMat,o.eye,o.eye,o.eye,sd*o.headW*o.eyeX,o.headW*o.eyeY,o.headL*0.45,head);
    if(o.ears){const e=o.earRound?mk(sphGeo,mh,o.ears,o.ears,o.ears*0.4,sd*o.headW*0.8,o.headW*0.72,o.headL*0.05,head):mk(coneGeo,mh,o.ears,o.ears*1.5,o.ears*0.55,sd*o.headW*0.62,o.headW*0.85,o.headL*0.05,head);e.rotation.z=-sd*0.3;}}
  const legs=[],hipY=-o.bh*0.25;
  for(const q of[[1,1],[-1,1],[1,-1],[-1,-1]]){const tot=o.hgt+hipY*Math.cos(tl)-q[1]*L*0.3*Math.sin(tl),up=o.sprawl?o.legU:tot*0.52,lo=o.sprawl?tot-Math.cos(o.sprawl)*o.legU:tot*0.5,LR=o.legR;o={...o,legR:LR*(q[1]>0?(o.armK||1):1)};const hip=new THREE.Group();hip.position.set(q[0]*o.bw*0.72,hipY,q[1]*L*0.3);body.add(hip);
    const th=o.sprawl?1.25:1.75;mk(limbGeo,lm,o.legR*th,up,o.legR*th*1.25,0,0,0,hip);if(!o.sprawl)mk(bodyGeo,lm,o.legR*1.9,up*0.55,o.legR*2.4,0,-up*0.12,0,hip);const knee=new THREE.Group();knee.position.y=-up*0.96;hip.add(knee);
    mk(limbGeo,lm,o.legR*1.12,lo,o.legR*1.12,0,0,0,knee);if(o.pad)mk(bodyGeo,lm,o.legR*1.3,o.legR*0.5,o.legR*1.4,0,-lo,o.legR*0.1,knee);else mk(bodyGeo,o.pawMat||lm,o.legR*1.45,o.legR*0.62,o.legR*1.95,0,-lo,o.legR*0.55,knee);
    legs.push({hip,knee,sx:q[0],sz:q[1],r:o.legR});o={...o,legR:LR};}
  // muscle over the shoulders and haunches, a deep chest, nose pad, eye glints, toes and claws
  for(const sd of[-1,1]){if(!o.noMuscle){mk(bodyGeo,mat,o.bw*0.4,o.bh*0.62,L*0.13,sd*o.bw*0.74,-o.bh*0.1,L*0.3,body);mk(bodyGeo,mat,o.bw*0.44,o.bh*0.7,L*0.15,sd*o.bw*0.72,-o.bh*0.08,-L*0.29,body);}
    mk(sphGeo,glintMat,o.eye*0.3,o.eye*0.3,o.eye*0.3,sd*o.headW*o.eyeX*1.02+o.eye*0.25,o.headW*o.eyeY+o.eye*0.4,o.headL*0.45+o.eye*0.75,head);
    mk(bodyGeo,noseMat,o.snoutW*0.09,o.snoutW*0.07,o.snoutW*0.06,sd*o.snoutW*0.2,-o.headW*0.04,sz0+o.snoutL*0.6,head);}
  if(!o.sprawl&&!o.noNose)mk(bodyGeo,noseMat,o.snoutW*0.36,o.snoutW*0.26,o.snoutW*0.26,0,o.snoutW*0.05,sz0+o.snoutL*0.58,head);
  for(const l of legs){const lo2=l.knee.children[0].scale.y,R=l.r;if(o.hoof){mk(bodyGeo,clawMat,R*1.5,R*0.66,R*1.7,0,-lo2+R*0.1,R*0.6,l.knee);continue;}
    if(o.pad){for(let j=-1;j<=1;j++)mk(sphGeo,toothMat,R*0.24,R*0.2,R*0.14,j*R*0.62,-lo2+R*0.05,R*1.38,l.knee);continue;}
    for(let j=-1;j<=1;j++){mk(sphGeo,o.pawMat||mat,R*0.42,R*0.4,R*0.62,j*R*0.82,-lo2-R*0.05,R*1.75,l.knee);
    const cl=mk(coneGeo,clawMat,R*0.16,R*0.7,R*0.16,j*R*0.82,-lo2-R*0.1,R*2.45,l.knee);cl.rotation.x=1.75;}}
  const tail=[];let par=body,tp=[0,o.bh*0.2,-L*0.5];const nT=o.tailN,segL=o.tailL/nT;
  for(let i=0;i<nT;i++){const tg=new THREE.Group();tg.position.set(tp[0],tp[1],tp[2]);par.add(tg);const k=1-i/nT*0.82;mk(bodyGeo,o.matT||mat,o.tailR*k,o.tailR*k*(o.sprawl?1.25:1),segL*(o.tailR>segL*0.22?1.05:0.74),0,0,-segL*0.5,tg);tail.push(tg);par=tg;tp=[0,0,-segL];}
  return{g,body,neck,head,jaw,legs,tail,o};}
function poseQuad(M,ph,amp,t){const o=M.o;
  for(const l of M.legs){const off=(l.sx*l.sz>0)?0:Math.PI,s=Math.sin(ph+off),c=Math.cos(ph+off);
    if(o.sprawl){l.hip.rotation.set(0,-s*0.55*amp*l.sx,l.sx*o.sprawl);l.knee.rotation.set(0,0,-l.sx*(o.sprawl-Math.max(0,c)*0.35*amp));}
    else{l.hip.rotation.set(-s*0.62*amp-(o.tilt||0),0,0);l.knee.rotation.set((l.sz>0?1:-0.7)*Math.max(0,c)*0.95*amp,0,0);}}
  M.body.position.y=o.hgt+Math.abs(Math.sin(ph))*0.07*amp*(o.sprawl?0.3:1);M.body.rotation.set(o.tilt||0,o.sprawl?Math.sin(ph)*0.11*amp:0,0);
  for(let i=0;i<M.tail.length;i++)M.tail[i].rotation.set(i===0?o.tailDroop:o.tailCurl,Math.sin((o.sprawl?ph:t*2.2)-i*0.7)*(o.sprawl?0.24*amp+0.05:0.16),0);
  M.neck.rotation.set(o.neckTilt,0,0);M.head.rotation.set(o.headTilt,0,0);M.jaw.rotation.set(0.04,0,0);M.g.rotation.z=0;
  const br=Math.sin(t*1.9+o.len)*0.018;M.body.scale.set(1+br,1+br,1);}   // breathing
const BUILD={
  tiger(){const M=buildQuad({mat:AMAT.tiger,len:5.6,hgt:2.9,bw:0.76,bh:0.86,neckUp:0.3,neckL:1.1,headW:0.74,headL:1.3,snoutW:0.46,snoutL:0.62,teeth:6,tooth:0.07,eye:0.11,eyeX:0.6,eyeY:0.32,ears:0.24,legR:0.36,tailN:6,tailL:3.3,tailR:0.2,tailDroop:0.7,tailCurl:-0.22,neckTilt:-0.3,headTilt:0.25});
    const wh=new THREE.MeshLambertMaterial({color:LC(0xf2ecdf)});for(const sd of[-1,1]){mk(bodyGeo,wh,0.26,0.2,0.3,sd*0.2,-0.2,1.5,M.head);mk(bodyGeo,wh,0.2,0.34,0.26,sd*0.62,-0.12,0.72,M.head);
      mk(coneGeo,noseMat,0.1,0.24,0.05,sd*0.46,0.74,0.12,M.head);for(let k=0;k<3;k++){const w=mk(boxGeo,wh,0.62,0.012,0.012,sd*0.5,-0.16-k*0.05,1.56,M.head);w.rotation.set(0,sd*0.25,sd*(0.12-k*0.14));}}return M;},
  boar(){const M=buildQuad({mat:AMAT.boar,len:4.3,hgt:2.2,bw:0.82,bh:0.98,neckUp:0.05,neckL:0.55,headW:0.62,headL:1.3,snoutW:0.34,snoutL:1.0,teeth:4,tooth:0.05,eye:0.08,eyeX:0.66,eyeY:0.4,ears:0.26,legR:0.2,tailN:2,tailL:0.9,tailR:0.07,tailDroop:1.1,tailCurl:0.2,neckTilt:0.15,headTilt:0.2});
    mk(bodyGeo,AMAT.boar,0.26,0.36,2.1,0,1.0,0.3,M.body);for(let k=0;k<9;k++){const br=mk(coneGeo,AMAT.boar,0.07,0.5,0.07,0,1.28,1.5-k*0.36,M.body);br.rotation.x=-0.5;}for(const sd of[-1,1]){const tk=mk(coneGeo,toothMat,0.07,0.5,0.07,sd*0.3,0.2,1.15,M.jaw);tk.rotation.z=-sd*0.5;}
    mk(cylGeo,new THREE.MeshLambertMaterial({color:LC(0x8a6a62)}),0.27,0.12,0.27,0,-0.06,2.0,M.head).rotation.x=Math.PI/2;return M;},
  komodo(){const M=buildQuad({mat:AMAT.komodo,len:5.6,hgt:0.98,bw:0.74,bh:0.5,neckUp:0.2,neckL:1.1,headW:0.42,headL:1.15,snoutW:0.33,snoutL:0.9,teeth:8,tooth:0.035,eye:0.06,eyeX:0.8,eyeY:0.5,ears:0,legR:0.2,legU:0.75,sprawl:1.05,tailN:7,tailL:6,tailR:0.36,tailDroop:0.12,tailCurl:0.02,neckTilt:-0.18,headTilt:0.12});
    M.tongue=mk(boxGeo,new THREE.MeshLambertMaterial({color:LC(0xe8c84a)}),0.05,0.02,0.9,0,-0.14,1.75,M.head);M.tongue.userData.keep=1;return M;},
  croc(){const M=buildQuad({mat:AMAT.croc,len:7.2,hgt:0.82,bw:1.02,bh:0.5,neckUp:0.1,neckL:0.7,headW:0.6,headL:1.4,snoutW:0.42,snoutL:2.3,teeth:14,tooth:0.05,eye:0.09,eyeX:0.55,eyeY:0.85,ears:0,legR:0.24,legU:0.7,sprawl:1.1,tailN:8,tailL:7.2,tailR:0.52,tailDroop:0.06,tailCurl:0.01,neckTilt:0,headTilt:0});
    for(let i=0;i<9;i++)for(const sd of[-0.4,0.4])mk(coneGeo,AMAT.croc,0.14,0.26,0.24,sd,0.5,2.4-i*0.6,M.body);for(let i=0;i<M.tail.length;i++)mk(coneGeo,AMAT.croc,0.1,0.42*(1-i/10),0.3,0,0.42*(1-i/9),-0.45,M.tail[i]);return M;},
  cobra(){return buildSnake(AMAT.cobra,1);},
  _snake(SM,hood){const g=new THREE.Group();g.rotation.order='YXZ';const segs=[];for(let i=0;i<20;i++){const k=1-Math.max(0,(i-11)/9)*0.85,s=mk(bodyGeo,SM,0.3*k,0.26*k,0.52,0,0.26,-i*0.46,g);s.userData.keep=1;segs.push(s);}
    const head=new THREE.Group();g.add(head);mk(bodyGeo,SM,0.3,0.2,0.5,0,0,0.25,head);for(const sd of[-1,1]){mk(sphGeo,eyeMat,0.06,0.06,0.06,sd*0.22,0.1,0.42,head);const f=mk(coneGeo,toothMat,0.035,0.24,0.035,sd*0.12,-0.16,0.55,head);f.rotation.x=Math.PI;}
    const jaw=new THREE.Group();jaw.position.set(0,-0.08,0.05);head.add(jaw);mk(bodyGeo,mouthMat,0.24,0.06,0.4,0,0,0.3,jaw);
    const tongue=mk(boxGeo,new THREE.MeshLambertMaterial({color:LC(0x4a1218)}),0.04,0.02,0.6,0,-0.06,0.95,head);tongue.userData.keep=1;return{g,segs,head,jaw,tongue,snake:true,hood:hood?1:0};},
  shark(){const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();g.add(body);const m=AMAT.shark;
    loft([[-4.2,0.22,0.3,0],[-3,0.55,0.66,0],[-1,1.0,1.16,0],[1.2,1.04,1.14,0],[2.9,0.84,0.82,-0.04],[4.2,0.52,0.42,-0.1],[4.95,0.1,0.08,-0.14]],m,body,22);for(let k=0;k<5;k++)for(const sd of[-1,1])mk(boxGeo,eyeMat,0.03,0.5,0.06,sd*(0.86-k*0.012),-0.05,2.55-k*0.17,body);const d=mk(coneGeo,m,0.14,2,0.95,0,1.75,-0.3,body);d.rotation.x=-0.4;
    for(const sd of[-1,1]){const f=mk(coneGeo,m,0.75,2.3,0.12,sd*1.55,-0.75,1.1,body);f.rotation.set(-0.5,0,sd*2.2);mk(sphGeo,eyeMat,0.1,0.1,0.1,sd*0.66,0.2,3.6,body);}
    const tail=new THREE.Group();tail.position.z=-3.5;body.add(tail);mk(bodyGeo,m,0.48,0.6,1.7,0,0,-1.1,tail);const c1=mk(coneGeo,m,0.12,2.6,0.75,0,1.05,-2.6,tail);c1.rotation.x=-0.75;const c2=mk(coneGeo,m,0.12,1.7,0.6,0,-0.75,-2.45,tail);c2.rotation.x=Math.PI+0.75;
    mk(bodyGeo,mouthMat,0.66,0.1,0.85,0,-0.56,3.05,body);const jaw=new THREE.Group();jaw.position.set(0,-0.58,2.3);body.add(jaw);mk(bodyGeo,m,0.64,0.2,0.85,0,-0.04,0.75,jaw);
    for(let i=0;i<9;i++){const a=(i/8-0.5)*2.2;const t1=mk(coneGeo,toothMat,0.06,0.2,0.06,Math.sin(a)*0.56,-0.62,3.2+Math.cos(a)*0.62,body);t1.rotation.x=Math.PI;mk(coneGeo,toothMat,0.06,0.18,0.06,Math.sin(a)*0.52,0.14,0.85+Math.cos(a)*0.58,jaw);}
    return{g,body,tail,jaw,fish:true};}
};
function buildSnake(m,hood){return BUILD._snake(m,hood);}
const SPEC={
  tiger:{cat:1,name:'Tiger',a:'A tiger',verb:'mauled you',n:13,gap:220,sense:85,walk:5,run:24.5,range:15,wind:0.7,strike:0.45,lunge:40,hitR:4.6,dmg:38,rec:1,leash:300,phk:0.5,bio:[DEEP,JUNGLE,HIGH]},
  boar:{charge:1,name:'Wild Boar',a:'A wild boar',verb:'gored you',n:22,gap:110,sense:60,walk:4,run:18,range:24,wind:0.8,strike:1.1,lunge:35,hitR:3.6,dmg:22,rec:1.4,leash:240,phk:0.75,bio:[JUNGLE,GRASS,BAMBOO,PLATEAU]},
  cobra:{name:'King Cobra',a:'A king cobra',verb:'bit you',n:18,gap:120,sense:26,walk:2.5,run:6.5,range:8.5,wind:0.42,strike:0.22,lunge:0,hitR:8.5,dmg:14,poison:[6,4],rec:1.1,leash:70,phk:1,bio:[JUNGLE,BAMBOO,SWAMP,PLATEAU,GRASS,DEEP]},
  croc:{aq:1,name:'Saltwater Crocodile',a:'A crocodile',verb:'bit you',n:16,gap:110,sense:58,walk:3,run:9,swim:21,range:9,wind:0.35,strike:0.32,lunge:36,hitR:4.6,dmg:34,rec:1.5,leash:170,phk:0.85},
  komodo:{name:'Komodo Dragon',a:'A Komodo dragon',verb:'bit you',n:14,gap:130,sense:60,walk:3.5,run:15.5,range:6.5,wind:0.45,strike:0.25,lunge:26,hitR:3.8,dmg:18,poison:[8,2.5],rec:0.9,leash:330,phk:0.85,bio:[BEACH,BLACK,GRASS,VOLCANO]},
  shark:{sea:1,aq:1,name:'Shark',a:'A shark',verb:'bit you',n:18,gap:260,sense:95,walk:8,run:23,range:13,wind:0.45,strike:0.5,lunge:40,hitR:4.8,dmg:45,rec:1.8,leash:420,phk:0.22}
};
/*FAUNA*/
const ASCALE=1.5;for(const k in SPEC){SPEC[k].hitR*=1.35;SPEC[k].range*=1.25;}
const SAFE_R=115,ANIMALS=[],CARCASS_T=90;
// ---------- population: the island always holds POP animals. Each one is drawn by tier odds, then a species of that tier,
// then a spot that suits it. When one dies, a fresh random animal appears somewhere else on the island.
// which special each strong animal has
{const R0=k=>(FAUNA[k]?FAUNA[k][2]:4)*ASCALE*(SPEC[k].sc||1);
  const mk={slam:k=>({type:'slam',nm:'Ground Slam',tel:0.9,cd:7,near:0,far:R0(k)*1.3+9,R:R0(k)*1.5+8,mul:1.3,kb:34}),
    sweep:k=>({type:'sweep',nm:'Tail Sweep',tel:1.1,cd:8,near:0,far:R0(k)*1.2+14,R:R0(k)*1.4+13,mul:1,kb:60}),
    pounce:k=>({type:'pounce',nm:SPEC[k].sea?'Breach':'Pounce',tel:0.7,cd:6,near:13,far:46,R:6+R0(k)*0.4,mul:1.2,kb:26}),
    roar:k=>({type:'roar',nm:'Roar',tel:0.8,cd:11,near:8,far:60,R:60}),roll:k=>({type:'roll',nm:'Death Roll',tel:0.5,cd:7,near:0,far:SPEC[k].hitR*1.4,mul:0.6})};
  const L={slam:'gorilla polar grizzly cavebear megath giganto elephant wele forestele mammoth steppe woolly rhino blackrhino hippo glypto trice styraco',
    sweep:'brachio argen diplo patago titanoboa',pounce:'tiger wtiger gtiger smilodon lioness cavelion direwolf terrorbird quetz megalania megalodon mosa lioplo orca greatwhite tigershark bluewhale finwhale whaleshark',
    roar:'trex giga allo spino',roll:'sarco deino'};
  for(const ty in L)for(const k of L[ty].split(' '))if(SPEC[k]&&SPEC[k].tier>=4)SPEC[k].sp=mk[ty](k);}
const POP=203,TIERW=[0.49,0.27,0.12,0.06,0.04,0.015,0.004,0.001],BYTIER=[[],[],[],[],[],[],[],[]];for(const k in SPEC)BYTIER[SPEC[k].tier].push(k);
function pickSpecies(rnd){let r=rnd(),t=0,acc=0;for(;t<7;t++){acc+=TIERW[t];if(r<acc)break;}while(!BYTIER[t].length)t--;const L=BYTIER[t];return L[(rnd()*L.length)|0];}
function spotOK(t,x,z){const S=SPEC[t],k=nearIdx(x,z),b=B[k],h=getHeight(x,z);
  if(S.sea)return b===OCEAN&&h<-14&&Math.hypot(x,z)<1620;
  if(S.river)return(b===RIVER||b===LAKE)&&h<-3.5;
  if(S.croc)return(b===RIVER||b===LAKE||b===SWAMP)&&h<0.3&&h>-7;
  if(h<0.5||S.bio.indexOf(b)<0||slopeAt(x,z)>0.8)return false;return!(b===VOLCANO&&VTa[k]>0.35);}
function spawnAnimal(rnd,away){for(let pick=0;pick<16;pick++){const t=pickSpecies(rnd),S=SPEC[t];
    for(let tries=0;tries<500;tries++){const x=(rnd()*2-1)*(WORLD-70),z=(rnd()*2-1)*(WORLD-70);
      if(Math.hypot(x-SITES.spawn.x,z-SITES.spawn.z)<(S.shy?150:340))continue;if(away&&Math.hypot(x-P.x,z-P.z)<260)continue;if(!spotOK(t,x,z))continue;
      let crowd=false;for(const A of ANIMALS)if(!A.deadT&&Math.abs(A.x-x)<60&&Math.abs(A.z-z)<60){crowd=true;break;}if(crowd&&tries<400)continue;
      const A={t,x,z,y:getHeight(x,z),hx:x,hz:z,face:rnd()*6.283,state:'idle',st:0,wt:rnd()*4,go:false,tx:x,tz:z,ph:rnd()*6,hit:false,lf:0,yOff:0,M:null,on:false,toss:0,roll:0,shake:0,rnd:mulberry32((rnd()*1e9)|0)};
      ANIMALS.push(A);return A;}}return null;}
(function(){const q=mulberry32(990017);for(let i=0;i<POP;i++)spawnAnimal(q,false);})();
function animalDied(A){const N=spawnAnimal(Math.random,true);if(N&&SPEC[N.t].tier>=4){const S=SPEC[N.t],r=S.tier;
    setTimeout(()=>{toast('✦ <span class="r'+r+'">'+RAR[r]+'</span> '+S.name+' has appeared somewhere on the island!','good');sfx('reveal');},2600);}}
function okA(A,x,z){if(Math.abs(x)>WORLD-40||Math.abs(z)>WORLD-40)return false;if(Math.hypot(x-SITES.spawn.x,z-SITES.spawn.z)<SAFE_R)return false;const h=getHeight(x,z);
  if(SPEC[A.t].sea)return h<-7&&B[nearIdx(x,z)]===OCEAN;
  const S=SPEC[A.t];if(S.river)return h<-2.6&&B[nearIdx(x,z)]!==OCEAN;
  if(S.croc)return h<12&&h>-25&&B[nearIdx(x,z)]!==OCEAN&&slopeAt(x,z)<1.1;
  return h>-60&&(h<0.25||slopeAt(x,z)<1.25);}   // land animals may enter water and swim
// steer toward a point: turn at a limited rate, then step along the facing direction
function moveA(A,tx,tz,sp,dt,turn){const want=Math.atan2(tx-A.x,tz-A.z);let d=want-A.face;while(d>Math.PI)d-=2*Math.PI;while(d<-Math.PI)d+=2*Math.PI;
  if(!SPEC[A.t].sea&&!SPEC[A.t].river&&!SPEC[A.t].croc&&getHeight(A.x,A.z)<-1.2)sp*=0.55;   // swimming
  A.face+=Math.max(-turn*dt,Math.min(turn*dt,d));const k=Math.abs(d)>1.3?0.3:1,nx=A.x+Math.sin(A.face)*sp*k*dt,nz=A.z+Math.cos(A.face)*sp*k*dt;
  if(okA(A,nx,nz)){A.x=nx;A.z=nz;return sp*k;}
  for(const o of[0.9,-0.9,1.8,-1.8]){const f=A.face+o,ax=A.x+Math.sin(f)*sp*dt,az=A.z+Math.cos(f)*sp*dt;if(okA(A,ax,az)){A.x=ax;A.z=az;A.face+=o*Math.min(1,dt*5);return sp;}}
  return 0;}
// Mythic and higher animals wear a beam and a ring of sparks in their tier colour, so you can spot them from afar
const aLayer=DynLayer({aura:200,glow:160});let aShown=false;
function auraUpdate(t){let any=false;for(const A of ANIMALS){if(A.on&&!A.deadT&&SPEC[A.t].tier>=4){any=true;break;}}if(!any){if(aShown){aLayer.begin();aLayer.end();aShown=false;}return;}
  aLayer.begin();const p=aLayer.put;for(const A of ANIMALS){if(!A.on||A.deadT)continue;const S=SPEC[A.t],T=S.tier;if(T<4)continue;const col=RARCOL[T],r=(FAUNA[A.t]?FAUNA[A.t][2]:3)*1.1,y=A.y+A.yOff;
    p('aura',A.x,y+45,A.z,2.2+T*0.6,90,2,col);p('aura',A.x,y+r*0.5,A.z,r*3,r*3,1,col);if(T===7){p('aura',A.x,y+60,A.z,6,120,2,0x6a5cff);p('aura',A.x,y+r,A.z,r*4.5,r*4.5,1,0x3fe8ff);}
    if(A.state==='sp1'&&S.sp){const Q=S.sp,u=Math.min(1,A.st/Q.tel),cx=Q.type==='pounce'?A.sx:A.x,cz=Q.type==='pounce'?A.sz:A.z,gy=Math.max(getHeight(cx,cz),WATER)+0.35,R=Q.type==='roar'?Q.R*0.5:Q.type==='roll'?S.hitR*1.5:Q.R;
      p('aura',cx,gy,cz,R*2,1,4,0xff2a2a);p('aura',cx,gy+0.05,cz,R*2*u,1,4,u>0.8?0xffffff:0xff7a3a);}
    const n=6+T*2;for(let i=0;i<n;i++){const a=i/n*6.283+t*(0.8+T*0.15),rr=r*1.7;p('glow',A.x+Math.cos(a)*rr,y+r*0.7+Math.sin(t*2.4+i)*r*0.4,A.z+Math.sin(a)*rr,0.32+T*0.04,0.32+T*0.04,0.32+T*0.04,i%3===0&&T>=6?0xffffff:col);}}
  aLayer.end();aShown=true;}
let threat=null;
function animalsUpdate(dt,t){threat=null;let td=1e9,gone=false;
  const pSafe=P.dead||Math.hypot(P.x-SITES.spawn.x,P.z-SITES.spawn.z)<SAFE_R,pH=getHeight(P.x,P.z),pWater=P.swim||pH<-2.2,pOcean=B[nearIdx(P.x,P.z)]===OCEAN;
  for(const A of ANIMALS){const dx=P.x-A.x,dz=P.z-A.z,d=Math.hypot(dx,dz);
    if(A.deadT){if(t>A.deadT||(A.taken&&!A.on)||(!A.on&&A.fall>0)){if(A.M){if(A.on)scene.remove(A.M.g);freeModel(A.M);A.M=null;}A.on=false;A.gone=true;gone=true;continue;}
      if(A.on){A.fall+=dt;A.M.g.rotation.z=Math.min(1.45,A.fall*5);if(A.taken||A.fall>CARCASS_T){A.M.g.position.y-=dt*(A.taken?40:0.9);if(A.taken||A.fall>CARCASS_T+3){scene.remove(A.M.g);A.on=false;}}}continue;}
    if(d>340||(d>300&&!A.on)){if(A.on){scene.remove(A.M.g);freeModel(A.M);A.M=null;A.on=false;A.state='idle';}continue;}
    if(!A.M){A.M=BUILD[A.t]();A.M.g.scale.setScalar(ASCALE*(SPEC[A.t].sc||1));}if(!A.on){scene.add(A.M.g);A.on=true;}
    const S=SPEC[A.t],M=A.M;A.st+=dt;
    let sees=!pSafe&&d<S.sense*(P.cr>0.5?0.5:1);
    if(S.sea)sees=sees&&pWater&&pOcean;else if(S.croc)sees=sees&&(pH<0.6||d<28);else sees=sees&&!(P.swim&&pH<-6);
    if(A.aggro>0){A.aggro-=dt;if(!pSafe&&d<150)sees=true;}
    const dh=Math.hypot(A.x-A.hx,A.z-A.hz),inWater=getHeight(A.x,A.z)<-0.9;let moved=0;
    if(A.stun>0){A.stun-=dt;A.state='recover';A.st=0;}   // held in place by a weapon skill
    const set=s=>{A.state=s;A.st=0;};
    switch(A.state){
      case'idle':if(sees&&S.shy)set('flee');
        else if(sees&&dh<S.leash){set('chase');if(!M.snake&&!(t-A.told<25)){A.told=t;toast(ic('warn',18)+S.a+' has spotted you','bad');}}
        else{if(A.st>A.wt){A.st=0;A.wt=2+A.rnd()*6;A.go=A.rnd()<0.65;const a=A.rnd()*6.283,r=10+A.rnd()*(S.sea?120:40);A.tx=A.hx+Math.cos(a)*r;A.tz=A.hz+Math.sin(a)*r;}
          if(A.go){moved=moveA(A,A.tx,A.tz,S.walk,dt,1.6);if(Math.hypot(A.tx-A.x,A.tz-A.z)<3||!moved)A.go=false;}}break;
      case'chase':if(!sees||dh>S.leash)set('return');
        else if(S.sp&&t>(A.spT||0)&&A.st>0.5&&d<S.sp.far&&d>S.sp.near){A.spT=t+S.sp.cd;A.sx=P.x;A.sz=P.z;A.sn=0;set('sp1');if(!(t-(A.spSaid||-99)<30)){A.spSaid=t;toast(ic('warn',18)+S.name+': '+S.sp.nm+'!','bad');}}
        else if(d<S.range&&A.st>0.25){set('wind');}
        else moved=moveA(A,P.x,P.z,(S.croc&&inWater)?S.swim:S.run,dt,S.charge?2.6:4.5);break;
      case'flee':moved=moveA(A,A.x-dx/(d||1)*40,A.z-dz/(d||1)*40,S.run,dt,5);if(d>Math.max(70,S.sense*2.4)||A.st>10||pSafe)set('idle');break;
      case'wind':{const want=Math.atan2(dx,dz);let dd=want-A.face;while(dd>Math.PI)dd-=2*Math.PI;while(dd<-Math.PI)dd+=2*Math.PI;A.face+=dd*Math.min(1,dt*9);
        if(A.st>S.wind){set('strike');A.hit=false;A.lf=A.face;}break;}
      case'strike':{if(S.lunge){const nx=A.x+Math.sin(A.lf)*S.lunge*dt,nz=A.z+Math.cos(A.lf)*S.lunge*dt;if(okA(A,nx,nz)){A.x=nx;A.z=nz;moved=S.lunge;}}
        const k=A.st/S.strike;let inReach=d<S.hitR&&Math.abs(P.y-A.y)<6.5;
        if(M.snake){let aa=Math.atan2(dx,dz)-A.lf;while(aa>Math.PI)aa-=2*Math.PI;while(aa<-Math.PI)aa+=2*Math.PI;inReach=inReach&&k>0.3&&k<0.8&&Math.abs(aa)<0.75;}
        if(!A.hit&&inReach&&!pSafe){A.hit=true;if(S.charge)A.toss=0.35;if(S.lizard||S.cat||S.sea)A.shake=0.5;if(S.croc&&pWater)A.roll=1.1;
          hurt(S.dmg+(S.croc&&pWater?10:0),A,S);}
        if(A.st>S.strike)set('recover');break;}
      // special moves of Mythic and stronger animals: a warning on the ground first, then the blow
      case'sp1':{const Q=S.sp;if(Q.type!=='pounce'){let dd=Math.atan2(dx,dz)-A.face;while(dd>Math.PI)dd-=2*Math.PI;while(dd<-Math.PI)dd+=2*Math.PI;A.face+=dd*Math.min(1,dt*6);}
        if(A.st>Q.tel){
          if(Q.type==='slam'||Q.type==='sweep'){camShake=Math.max(camShake,d<Q.R*2?0.7:0.25);sfx('fell');if(d<Q.R&&!pSafe&&(Q.type==='sweep'||P.onGround||P.swim)){hurt(S.dmg*Q.mul,A,S);P.kx+=dx/(d||1)*Q.kb;P.kz+=dz/(d||1)*Q.kb;}set('recover');}
          else if(Q.type==='roar'){camShake=Math.max(camShake,0.9);sfx('roar');if(d<Q.R&&!pSafe){P.slowT=3.2;toast('The roar shakes you · you are slowed','bad');}set('chase');}
          else if(Q.type==='roll'){set('sp2');}
          else{A.lf=Math.atan2(A.sx-A.x,A.sz-A.z);A.sd=Math.hypot(A.sx-A.x,A.sz-A.z);set('sp2');}}break;}
      case'sp2':{const Q=S.sp;
        if(Q.type==='roll'){A.roll=0.3;if(A.st>A.sn*0.85){A.sn++;if(d<S.hitR*1.5&&!pSafe)hurt(S.dmg*Q.mul,A,S);}if(A.sn>=3)set('recover');}
        else{const v=Math.max(40,A.sd/0.42),nx=A.x+Math.sin(A.lf)*v*dt,nz=A.z+Math.cos(A.lf)*v*dt;A.face=A.lf;if(okA(A,nx,nz)){A.x=nx;A.z=nz;moved=v;}
          if(A.st>0.42||!moved){camShake=Math.max(camShake,0.5);sfx('fell');if(Math.hypot(P.x-A.x,P.z-A.z)<Q.R&&!pSafe){hurt(S.dmg*Q.mul,A,S);P.kx+=Math.sin(A.lf)*Q.kb;P.kz+=Math.cos(A.lf)*Q.kb;}set('recover');}}break;}
      case'recover':if(A.st>S.rec)set(sees&&dh<S.leash?'chase':'idle');break;
      case'return':moved=moveA(A,A.hx,A.hz,S.walk*1.8,dt,2);if(dh<22||!moved)set('idle');else if(sees&&dh<S.leash*0.55)set('chase');break;
    }
    if(!S.sea&&!S.croc&&!S.river&&moved){const ci=Math.floor(A.x/CG_S),cj=Math.floor(A.z/CG_S);for(let a=-1;a<=1;a++)for(let b=-1;b<=1;b++){const arr=colGrid.get((ci+a)*4096+(cj+b));if(!arr)continue;
        for(let k=0;k<arr.length;k+=3){const ex=A.x-arr[k],ez=A.z-arr[k+1],rr=arr[k+2]+1,d2=ex*ex+ez*ez;if(d2<rr*rr&&d2>1e-6){const e=Math.sqrt(d2);A.x=arr[k]+ex/e*rr;A.z=arr[k+1]+ez/e*rr;}}}}
    A.ph+=moved*dt*S.phk;const amp=Math.min(1,moved/(S.walk*1.2));
    const hunting=A.state==='chase'||A.state==='wind'||A.state==='strike'||A.state==='sp1'||A.state==='sp2';if(hunting&&d<td){td=d;threat=A;}
    // place + pose
    const gh=getHeight(A.x,A.z),k=A.state==='wind'?Math.min(1,A.st/S.wind):A.state==='strike'?Math.min(1,A.st/S.strike):0;
    A.toss=Math.max(0,A.toss-dt);A.shake=Math.max(0,A.shake-dt);A.roll=Math.max(0,A.roll-dt);
    if(M.fish){const up=A.state==='strike'?Math.sin(k*Math.PI)*1.3:A.state==='wind'?k*0.5:0;A.y=-(S.depth||1.7)+up;M.g.position.set(A.x,A.y,A.z);if(M.manta){const f=Math.sin(t*(hunting?4:2)+A.hx)*0.38;M.manta[0].rotation.z=f;M.manta[1].rotation.z=-f;}M.g.rotation.set(-up*0.35,A.face,0);
      if(M.vert){const lp=(t*0.45+A.hx*0.37)%5,up2=lp<1&&moved&&!M.noLeap?Math.sin(lp*Math.PI):0;A.y=-(S.depth||1.5)+up2*4.2;M.g.position.y=A.y;M.g.rotation.x=lp<1&&moved&&!M.noLeap?-Math.cos(lp*Math.PI)*0.75:0;M.tail.rotation.set(Math.sin(A.ph*5+t*3)*0.4,0,0);M.jaw.rotation.x=0.03;continue;}
      M.tail.rotation.y=Math.sin(A.ph*4+t*(hunting?9:2.5))*(hunting?0.5:0.3);M.body.rotation.y=Math.sin(A.ph*4+t*(hunting?9:2.5)+1.2)*0.07+(A.shake?Math.sin(t*34)*0.25:0);
      M.jaw.rotation.x=A.state==='wind'?k*0.6:A.state==='strike'?(k<0.6?0.75:0.75*(1-(k-0.6)/0.4)):0.05;}
    else if(M.snake){A.y=Math.max(gh,-0.25);const near=hunting||(!pSafe&&d<17),rear=A.state==='strike'||A.state==='wind'||A.state==='recover'?1:near?Math.min(1,(A.rear||0)+dt*3):Math.max(0,(A.rear||0)-dt*2);A.rear=rear;
      const strike=A.state==='strike'?(k<0.45?k/0.45:1-(k-0.45)/0.55):0,n=M.segs.length,sway=rear*Math.sin(t*2.4)*0.25;
      if(rear>0.5&&A.state==='idle'){let dd=Math.atan2(dx,dz)-A.face;while(dd>Math.PI)dd-=2*Math.PI;while(dd<-Math.PI)dd+=2*Math.PI;A.face+=dd*Math.min(1,dt*4);}
      for(let i=0;i<n;i++){const s=M.segs[i],lift=i<8?Math.sin((8-i)/8*Math.PI/2):0,z0=-i*0.46;
        s.position.set(Math.sin(A.ph*2.2-i*0.6+t*(moved?0:0.6))*0.42*(1-rear*lift)+sway*lift,0.26+rear*lift*2.8-strike*lift*1.9,lerp(z0,-3.2+Math.sin(lift*Math.PI)*0.75,rear*(lift>0?1:0))+strike*lift*6.2);
        s.rotation.x=-rear*lift*1.35*(1-strike);const hood=(M.hood&&i>=1&&i<=4)?rear*(1-strike*0.5)*[0,1.5,2.4,2,1][i]:0,kk=1-Math.max(0,(i-11)/9)*0.85;s.scale.set(0.3*kk*(1+hood),0.26*kk*(1-hood*0.12),0.52);}
      const h0=M.segs[0].position;M.head.position.set(h0.x,h0.y+rear*0.25,h0.z+0.2);M.head.rotation.x=rear*(0.15+strike*0.5);M.jaw.rotation.x=strike*0.9+(A.state==='wind'?k*0.5:0);
      M.tongue.scale.z=(Math.sin(t*17+A.hx)>0.55&&!strike)?1:0.01;M.g.position.set(A.x,A.y,A.z);M.g.rotation.set(0,A.face,0);}
    else{poseQuad(M,A.ph,amp,t);poseExtra(M,A.ph,amp,t,A.state==='flee'||A.state==='chase',dt);const o=M.o;let pitch=0;
      if(S.croc&&gh<-0.75){A.y=-0.75;}else if(gh<-(o.hgt*0.72)){A.y=-o.hgt*0.72+Math.sin(t*2.2+A.hx)*0.06;}else{A.y=gh;pitch=-Math.atan((getHeight(A.x+Math.sin(A.face)*2,A.z+Math.cos(A.face)*2)-getHeight(A.x-Math.sin(A.face)*2,A.z-Math.cos(A.face)*2))/4)*0.85;}
      A.yOff=0;
      if(S.cat){M.tail[1].rotation.y+=Math.sin(t*(hunting?11:3))*0.25;
        if(A.state==='wind'){M.body.position.y-=0.75*k;pitch+=0.13*k;M.jaw.rotation.x=0.3*k;M.neck.rotation.x=-0.05;for(const l of M.legs){l.hip.rotation.x=(l.sz>0?-0.5:0.55)*k;l.knee.rotation.x=(l.sz>0?1:-1)*0.9*k;}}
        else if(A.state==='strike'){A.yOff=Math.sin(k*Math.PI)*4.4;pitch+=-0.3+k*0.6;M.jaw.rotation.x=0.8;for(const l of M.legs){l.hip.rotation.x=l.sz>0?-1.25+k*0.9:1.0-k*0.7;l.knee.rotation.x=l.sz>0?0.25:-0.3;}}
        else if(A.state==='recover'&&A.shake)M.neck.rotation.y=Math.sin(t*30)*0.3;}
      else if(S.charge){if(A.state==='wind'){M.neck.rotation.x=0.45*k;M.legs[0].hip.rotation.x=Math.sin(A.st*20)*0.6;M.legs[0].knee.rotation.x=0.8+Math.sin(A.st*20)*0.4;}
        else if(A.state==='strike'){M.neck.rotation.x=0.4;pitch+=0.05;}
        if(A.toss)M.neck.rotation.x=-0.85*Math.sin(A.toss/0.35*Math.PI);}
      else if(S.lizard&&M.tongue){M.tongue.scale.z=Math.sin(t*5+A.hx)>0.7?1+Math.sin(t*40)*0.2:0.01;
        if(A.state==='wind'){M.neck.rotation.x=-0.4*k;M.jaw.rotation.x=0.55*k;}else if(A.state==='strike'){M.neck.rotation.x=-0.4+0.75*k;M.jaw.rotation.x=0.75*(1-k);}
        if(A.shake)M.neck.rotation.y=Math.sin(t*32)*0.4;}
      else if(S.croc){if(A.state==='wind'){M.head.rotation.x=-0.5*k;M.jaw.rotation.x=0.55*k;}else if(A.state==='strike'){const c=k<0.65?1:1-(k-0.65)/0.35;M.head.rotation.x=-0.5*c;M.jaw.rotation.x=0.55*c;pitch-=0.12*Math.sin(k*Math.PI);}
        if(A.roll)M.g.rotation.z=(1.1-A.roll)/1.1*Math.PI*4;}
      else if(A.state==='wind'){M.neck.rotation.x+=0.22*k;M.jaw.rotation.x=0.45*k;}else if(A.state==='strike'){M.neck.rotation.x+=0.22-0.5*Math.sin(k*Math.PI);M.jaw.rotation.x=0.6*(1-k);pitch+=-0.12*Math.sin(k*Math.PI);}
      M.g.position.set(A.x,A.y+A.yOff,A.z);M.g.rotation.x=pitch;M.g.rotation.y=A.face;}
  }
  if(gone){let w=0;for(let r=0;r<ANIMALS.length;r++)if(!ANIMALS[r].gone)ANIMALS[w++]=ANIMALS[r];ANIMALS.length=w;}
  auraUpdate(t);
}

