/* =====================================================================
   wildlife economy. Fish, animal bodies, logs and saplings are items like plants.
   - defeat an animal: its body stays where it fell; gather it, carry it home, release it and it lives in the pen
   - the first animal makes the base grow an animal wing next to the plant deck
   - fishing: cast into any water, wait for the bite, reel in; the fish goes on a plant bed in a tub
   - chopping: fell a tree for logs (sold once, on the spot) and a sapling (plant it on a bed and it grows back)
   ===================================================================== */
const fishDraw=(len,tall,body,back,fin,bill)=>(p,x,y,z)=>{const h=y+len*0.2*tall+0.3;
  p('sph',x,h,z,len*0.5,len*0.17*tall,len*0.085,body);p('sph',x-len*0.02,h+len*0.05*tall,z,len*0.45,len*0.125*tall,len*0.07,back);
  p('cone',x-len*0.6,h+len*0.12,z,len*0.035,len*0.3,len*0.1,fin,0,0,0.9);p('cone',x-len*0.6,h-len*0.12,z,len*0.035,len*0.3,len*0.1,fin,0,0,2.25);
  p('cone',x-len*0.04,h+len*0.2*tall,z,len*0.03,len*0.2*tall+0.06,len*0.14,fin,0,0,0.35);
  for(const s of[-1,1]){p('sph',x+len*0.37,h+len*0.035,z+s*len*0.06,len*0.03,len*0.03,len*0.02,0x101010);p('cone',x+len*0.14,h-len*0.11*tall,z+s*len*0.08,len*0.02,len*0.17,len*0.07,fin,0,s*0.9,2.3);}
  if(bill)p('cone',x+len*0.74,h+len*0.02,z,len*0.018,len*0.5,len*0.018,back,0,0,-1.5708);};
const ITEM={},A_IDX={};
[['Sardine','Sardinella longiceps',0,8,1,1.6,0.9,0xc9d6e2,0x4f7fa8,0x8fa6b8,0,'Swims in shoals of millions; a staple catch across the Indian Ocean.'],
 ['Indian Mackerel','Rastrelliger kanagurta',0,10,1,2,1,0xd8dfd0,0x2f8a78,0x7a9a8a,0,'Filters plankton with its mouth wide open as it swims.'],
 ['Tilapia','Oreochromis mossambicus',0,9,0,1.8,1.5,0xa8a890,0x5a6a58,0x8a8a70,0,'The mother carries her eggs, and then her young, inside her mouth.'],
 ['Mangrove Snapper','Lutjanus argentimaculatus',1,60,1,2.4,1.4,0xd85a4a,0xa8322a,0xc8463a,0,'Grows up in mangrove creeks and moves out to the reef as an adult.'],
 ['Great Barracuda','Sphyraena barracuda',1,90,1,3.6,0.7,0xc8d0d4,0x5a7078,0x6a7a80,0,'An ambush hunter built like a torpedo, with fang-like teeth.'],
 ['Mahi-mahi','Coryphaena hippurus',2,380,1,3.4,1.3,0xe8d84a,0x2fa88a,0x2f7ad8,0,'Flashes gold, green and blue, and fades to grey soon after leaving the water.'],
 ['Giant Trevally','Caranx ignobilis',2,450,1,3.4,1.6,0xc8ccd0,0x6a7480,0x4a525a,0,'Known to leap out of the water to snatch seabirds.'],
 ['Asian Arowana','Scleropages formosus',3,1600,0,3,1.1,0xe8b84a,0xc8442a,0xe85a3a,0,'The "dragon fish": endangered in the wild and prized as a symbol of luck.'],
 ['Blue Marlin','Makaira nigricans',3,2200,1,5.2,1,0xd0d8e0,0x1f4fa8,0x1f3f88,1,'Slashes through schools of fish with its bill to stun them.']
].forEach(f=>SPECIES.push({nm:f[0],sci:f[1],rar:f[2],val:f[3],sea:!!f[4],len:f[5],top:f[5]*0.45*f[6]+0.5,fish:true,bio:[],fact:f[11],draw:fishDraw(f[5],f[6],f[7],f[8],f[9],f[10])}));
[['boar','Wild Boar','Sus scrofa',0,40,'Roots up the forest floor with its snout; its tusks never stop growing.'],
 ['cobra','King Cobra','Ophiophagus hannah',1,120,'The longest venomous snake in the world, and it eats other snakes.'],
 ['komodo','Komodo Dragon','Varanus komodoensis',1,200,'The largest living lizard, with a venomous bite.'],
 ['croc','Saltwater Crocodile','Crocodylus porosus',2,520,'The largest living reptile and the strongest bite ever measured in an animal.'],
 ['tiger','Tiger','Panthera tigris',2,900,'No two tigers have the same stripes, and the skin under the fur is striped too.'],
 ['shark','Shark','Carcharhinus leucas',3,2400,'Bull sharks can swim far up rivers into fresh water.']
].forEach(a=>{A_IDX[a[0]]=SPECIES.length;SPECIES.push({nm:a[1],sci:a[2],rar:a[3],val:a[4],top:3,animal:a[0],bio:[],fact:a[5],draw(){}});});
ITEM.LOG=SPECIES.length;SPECIES.push({nm:'Hardwood Log',sci:'timber',rar:0,val:0,sell:30,top:1.4,misc:true,bio:[],fact:'Sell it for coins, once. It earns nothing sitting in your backpack.',
  draw(p,x,y,z){p('stem',x,y+0.75,z-1.6,0.7,3.2,0.7,0x9a7448,0,1.5708,0,0.9);p('cyl',x,y+0.75,z+1.62,0.66,0.06,0.66,0xe2c08a,0,1.5708);p('cyl',x,y+0.75,z-1.62,0.66,0.06,0.66,0xe2c08a,0,1.5708);}});
ITEM.SAP=SPECIES.length;SPECIES.push({nm:'Sapling',sci:'young tree',rar:0,val:0,sapling:true,top:2.4,misc:true,bio:[],fact:'Plant it in the Tree grove of your zoo. In about 3 minutes it is a tree you can harvest for logs, again and again.',
  draw(p,x,y,z){p('sph',x,y+0.3,z,0.55,0.42,0.55,0x5a4028);p('stem',x,y+0.3,z,0.09,1.7,0.09,0x8a6a42);for(let k=0;k<5;k++)p('card',x,y+1.1+k*0.16,z,1.5,1.4,1,k%2?0x9fe07a:0x6fc85a,k*1.257,(k%2?0.5:-0.4),0,1,0);}});
// a tree on a bed, drawn at growth g (0 = just planted, 1 = full grown)
function drawTree(p,x,y,z,g,seed,sc,still){sc=sc||1;const q=mulberry32(seed),s=(0.14+0.86*g)*sc,H=9.5*s,r=0.5*s+0.06;p('stem',x,y-0.1,z,r,H,r*0.8,0x9a8468);
  for(let k=0;k<3;k++){const a=k*2.1+q();p('stem',x+Math.cos(a)*r*1.6,y-0.2,z+Math.sin(a)*r*1.6,r*0.4,r*3,r*0.4,0x9a8468,Math.atan2(-Math.cos(a),-Math.sin(a)),0.6);}
  for(let i=0,n=Math.round(3+8*g);i<n;i++){const a=q()*6.283,rr=q()*3.4*s,w=(3.2+2.8*q())*s+0.7;p('card',x+Math.cos(a)*rr,y+H*0.6+q()*H*0.32,z+Math.sin(a)*rr,w,w,1,[0x8fd86a,0x6fbf55,0xa8e07a][i%3],q()*6.283,(q()-0.5)*0.9,0,0.9+q()*0.2,0);}
  if(g>=1&&!still)p('aura',x,y+0.4,z,7*sc,1,4,0x7dffb0);}
[['Clownfish','Amphiprion ocellaris',0,9,1,1.3,1.3,0xff8a2a,0xf4f4f4,0xff7a1a,0,'Lives among the stinging tentacles of a sea anemone, protected by a coat of mucus.'],
 ['Tinfoil Barb','Barbonymus schwanenfeldii',0,8,0,1.7,1.4,0xd8dde0,0xb8c0c4,0xe84a3a,0,'A silvery river fish of Southeast Asia with red fins.'],
 ['Climbing Perch','Anabas testudineus',0,10,0,1.4,1.2,0x8a7a52,0x5a5238,0x7a6a42,0,'Can breathe air and wriggle over land from one pool to the next.'],
 ['Giant Gourami','Osphronemus goramy',0,12,0,2.4,1.7,0xb8a890,0x7a6e5a,0x9a8a70,0,'Gulps air at the surface and builds a nest out of plants.'],
 ['Striped Snakehead','Channa striata',1,70,0,2.8,0.8,0x6a5a42,0x2a2a22,0x4a4232,0,'An air-breathing ambush hunter that can survive for a while out of water.'],
 ['Clown Featherback','Chitala ornata',1,85,0,3,1.5,0xc8ccc8,0x8a9088,0xa8aca8,0,'Swims by rippling the long fin that runs along its belly.'],
 ['Blue-barred Parrotfish','Scarus ghobban',1,75,1,2.4,1.4,0x3fb8c8,0x2f8ad8,0xf08a5a,0,'Bites coral with a beak of fused teeth and grinds it into sand.'],
 ['Red Lionfish','Pterois volitans',1,95,1,1.8,1.5,0xc8523a,0xf0e4d8,0xa83a2a,0,'Its long fin spines carry venom.'],
 ['Orange-spotted Grouper','Epinephelus coioides',1,110,1,3,1.3,0xa89a7a,0x6a5a42,0xd8823a,0,'Starts life as a female and can change into a male later.'],
 ['Yellowfin Tuna','Thunnus albacares',2,480,1,4.2,1.2,0xc8d0d8,0x1f3f78,0xf0d02a,0,'Built for speed, and it keeps its swimming muscles warmer than the sea around it.'],
 ['Malayan Mahseer','Tor tambroides',2,420,0,3.2,1.1,0xd8b85a,0x8a7a3a,0xc8923a,0,'The "kelah": a powerful river fish prized by anglers in Malaysia.'],
 ['Giant Snakehead','Channa micropeltes',2,520,0,3.8,0.8,0x3a4a52,0x1a2228,0xd85a3a,0,'The "toman": the parents fiercely guard their bright red young.'],
 ['Indo-Pacific Sailfish','Istiophorus platypterus',3,2600,1,5,1.5,0xc8d4e0,0x2a3f9a,0x3a2a8a,1,'Among the fastest fish in the sea; it raises its sail-like fin while hunting.'],
 ['Humphead Wrasse','Cheilinus undulatus',3,1900,1,4.4,1.6,0x3fa8a0,0x2f6aa8,0x4fc8b0,0,'A giant reef fish that can reach about two metres, with a bump on its forehead.']
].forEach(f=>SPECIES.push({nm:f[0],sci:f[1],rar:f[2],val:f[3],sea:!!f[4],len:f[5],top:f[5]*0.45*f[6]+0.5,fish:true,bio:[],fact:f[11],draw:fishDraw(f[5],f[6],f[7],f[8],f[9],f[10])}));
// 24 more animals (appended, so saved backpacks keep their item numbers)
[['mousedeer','Lesser Mouse-deer','Tragulus kanchil',0,30,'One of the smallest hoofed animals in the world, about the size of a rabbit.'],
 ['junglefowl','Red Junglefowl','Gallus gallus',0,25,'The wild ancestor of the farmyard chicken.'],
 ['macaque','Long-tailed Macaque','Macaca fascicularis',0,35,'Also called the crab-eating macaque; it swims well and forages along the shore.'],
 ['sambar','Sambar Deer','Rusa unicolor',0,55,'A large forest deer. A stag usually grows three points on each antler.'],
 ['porcupine','Malayan Porcupine','Hystrix brachyura',0,50,'Rattles its quills as a warning, then charges backwards at an attacker.'],
 ['buffalo','Water Buffalo','Bubalus arnee',1,150,'Wallows in mud to keep cool and to keep biting insects off its skin.'],
 ['pangolin','Sunda Pangolin','Manis javanica',1,220,'Its scales are made of keratin, and it rolls into a ball when threatened.'],
 ['proboscis','Proboscis Monkey','Nasalis larvatus',1,200,'Lives only on the island of Borneo. Males have a large, hanging nose.'],
 ['gibbon','White-handed Gibbon','Hylobates lar',1,190,'Swings through the canopy by its long arms and sings loud duets in the morning.'],
 ['dhole','Dhole','Cuon alpinus',1,170,'The Asian wild dog. It hunts in packs and keeps in touch with whistles.'],
 ['peafowl','Green Peafowl','Pavo muticus',1,180,'The male fans out a train of long feathers marked with eyespots.'],
 ['python','Reticulated Python','Malayopython reticulatus',1,210,'The longest snake in the world. It kills by squeezing, not with venom.'],
 ['turtle','Green Sea Turtle','Chelonia mydas',1,160,'Females return to the region where they hatched to lay their own eggs.'],
 ['hornbill','Rhinoceros Hornbill','Buceros rhinoceros',1,200,'The national bird of Malaysia, with a horn-shaped casque on top of its bill.'],
 ['tapir','Malayan Tapir','Tapirus indicus',2,600,'The only tapir in Asia. Calves are born brown with pale stripes and spots.'],
 ['sunbear','Sun Bear','Helarctos malayanus',2,650,'The smallest bear, with a very long tongue for licking up honey and insects.'],
 ['orangutan','Bornean Orangutan','Pongo pygmaeus',2,950,'The largest animal that lives mainly in trees. Its name means "person of the forest" in Malay.'],
 ['leopard','Leopard','Panthera pardus',2,800,'Strong enough to haul its prey up into a tree.'],
 ['clouded','Clouded Leopard','Neofelis nebulosa',2,750,'Has the longest canine teeth, for its size, of any living cat.'],
 ['cassowary','Southern Cassowary','Casuarius casuarius',2,700,'A flightless bird with a dagger-like claw on each foot.'],
 ['dolphin','Indo-Pacific Bottlenose Dolphin','Tursiops aduncus',2,850,'Finds its prey by echolocation, using rapid clicks.'],
 ['elephant','Asian Elephant','Elephas maximus',3,3000,'The largest land animal in Asia. It breathes, smells, drinks and grasps with its trunk.'],
 ['rhino','Sumatran Rhinoceros','Dicerorhinus sumatrensis',3,2800,'The smallest and hairiest rhinoceros, and one of the rarest large mammals on Earth.'],
 ['panther','Black Panther','Panthera pardus',3,2600,'A leopard with a dark coat. Its spots still show faintly in strong light.']
].forEach(a=>{A_IDX[a[0]]=SPECIES.length;SPECIES.push({nm:a[1],sci:a[2],rar:a[3],val:a[4],top:3,animal:a[0],bio:[],fact:a[5],draw(){}});});
// 70 more animals (table in the fauna section), then two deep-sea fish; appended so old saves keep their item numbers
for(const k of NEWA){const r=ROSTER[k];A_IDX[k]=SPECIES.length;SPECIES.push({nm:r[0],sci:r[1],rar:r[2],val:r[3],top:3,animal:k,bio:[],fact:r[r.length-1],draw(){}});}
[['Giant Oarfish','Regalecus glesne',5,14000,1,6.4,0.42,0xd8dde4,0x9aa4b0,0xe8322a,0,'The longest bony fish in the world. A red crest runs the whole length of its ribbon of a body.'],
 ['Coelacanth','Latimeria menadoensis',7,150000,1,3.6,1.25,0x3a4a6a,0x22304a,0x5a6a8a,0,'A "living fossil" thought extinct for 66 million years until one was caught in 1938. Its fins have bones like limbs.']
].forEach(f=>SPECIES.push({nm:f[0],sci:f[1],rar:f[2],val:f[3],sea:!!f[4],len:f[5],top:f[5]*0.45*f[6]+0.5,fish:true,bio:[],fact:f[11],draw:fishDraw(f[5],f[6],f[7],f[8],f[9],f[10])}));
{const T={'Mangrove Snapper':[1,60],'Great Barracuda':[1,90],'Striped Snakehead':[1,70],'Clown Featherback':[1,85],'Blue-barred Parrotfish':[1,75],'Red Lionfish':[1,95],
  'Orange-spotted Grouper':[2,300],'Mahi-mahi':[2,380],'Giant Trevally':[2,450],'Malayan Mahseer':[2,420],'Yellowfin Tuna':[3,1500],'Giant Snakehead':[3,1400],
  'Asian Arowana':[4,5000],'Humphead Wrasse':[4,4500],'Blue Marlin':[5,12000],'Indo-Pacific Sailfish':[6,45000]};
  for(const s of SPECIES){const t=s.fish&&T[s.nm];if(t){s.rar=t[0];s.val=t[1];}}}
for(const v of VARS){A_IDX[v[0]]=SPECIES.length;SPECIES.push({nm:v[2],sci:v[3],rar:v[4],val:0,top:3,animal:v[0],bio:[],fact:v[7],draw(){}});}
for(const s of SPECIES)if(s.animal&&TSTAT[s.animal]){s.rar=TSTAT[s.animal].tier;s.val=TSTAT[s.animal].val;}
// income: every tier has one band, and every plant, fish and animal in it earns a different amount (weakest first, never two alike)
const VBAND=[[3,60],[70,240],[280,900],[1000,3600],[4000,11500],[12000,36000],[40000,125000],[140000,480000]];
{const by=[[],[],[],[],[],[],[],[]];SPECIES.forEach((s,i)=>{if(!s.misc&&!s.sell&&!s.sapling&&s.val>0&&s.rar>=0&&s.rar<8)by[s.rar].push(s);});
  by.forEach((L,t)=>{L.sort((a,b)=>a.val-b.val||(a.animal?2:a.fish?1:0)-(b.animal?2:b.fish?1:0)||a.nm.localeCompare(b.nm));const lo=VBAND[t][0],hi=VBAND[t][1],n=L.length;let prev=0;
    L.forEach((s,i)=>{let v=lo*Math.pow(hi/lo,n>1?i/(n-1):0.5);const m=Math.pow(10,Math.max(0,Math.floor(Math.log10(v))-2));v=Math.round(v/m)*m;if(v<=prev)v=prev+m;s.val=prev=v;if(s.animal&&TSTAT[s.animal])TSTAT[s.animal].val=v;});});}
function give(i,n){inv[i]=(inv[i]|0)+n;found[i]=1;}
function harvestTree(bi){give(ITEM.LOG,2);plotT[bi]=Date.now();bDirty=true;sfx('fell');toast('+2 Hardwood Logs · the tree is growing back','good');eqRender();saveGame();}
function sellAll(i){const n=inv[i]|0,sp=SPECIES[i];if(!n||!sp.sell)return;coins+=n*sp.sell;delete inv[i];if(held===i)held=-1;sfx('buy');toast('Sold '+n+' '+sp.nm+(n>1?'s':'')+' · +'+(n*sp.sell).toLocaleString()+' '+COIN,'good');eqRender();saveGame();}

/* ---------- the animal pen: a fenced wing beside the deck, with a pool for the swimmers ---------- */
const PEN={on:false,list:[],get max(){return BASE.cap.animal;},x0:BASE.pen.x0,x1:BASE.pen.x1,z0:BASE.pen.z0,z1:BASE.pen.z1,parts:null};BASE.penT=-1;
const PSC={tiger:1.4,boar:1.4,cobra:1.4,komodo:1.2,croc:1.0,shark:0.95},CSC={tiger:0.5,boar:0.6,cobra:0.7,komodo:0.42,croc:0.32,shark:0.34};for(const k in FAUNA){PSC[k]=FAUNA[k][3];CSC[k]=FAUNA[k][4];}
function penBuild(){const out=[],q=mulberry32(808),X0=PEN.x0,X1=PEN.x1,Z0=PEN.z0,Z1=PEN.z1,LOGC=0xcdb89c,DK=0x7b5230;
  const A=(o,kind,x,y,z,sx,sy,sz,hex,ry,rx,rz,f,tile)=>out.push([o,kind,x,y,z,sx,sy,sz,hex,ry||0,rx||0,rz||0,f===undefined?1:f,tile]);
  for(let i=0;i<3;i++)for(let j=0;j<6;j++){const x=X0+2.5+i*5,z=Z0+2.67+j*5.33;A(0.03*j,'slab',x,getHeight(x,z)+0.05,z,5.15,0.3,5.45,(i+j)%2?0xa88a54:0xb89a62);}
  const segs=[[X0,Z0,X1,Z0],[X1,Z0,X1,Z1],[X1,Z1,X0,Z1],[X0,Z1,X0,BASE.z+4.5],[X0,BASE.z-4.5,X0,Z0]];
  for(const s of segs){const L=Math.hypot(s[2]-s[0],s[3]-s[1]),n=Math.max(1,Math.round(L/4)),ax=s[1]===s[3];
    for(let i=0;i<=n;i++){const x=lerp(s[0],s[2],i/n),z=lerp(s[1],s[3],i/n);A(0.25+q()*0.2,'stem',x,getHeight(x,z)-0.3,z,0.3,3.7,0.3,LOGC,q()*6);
      if(i<n){const mx=lerp(s[0],s[2],(i+0.5)/n),mz=lerp(s[1],s[3],(i+0.5)/n),l=L/n,yy=getHeight(mx,mz);for(const h of[1.2,2.3,3.1])A(0.5,'wood',mx,yy+h,mz,ax?l:0.3,0.26,ax?0.3:l,h>3?DK:0xa87a46);}}}
  for(const sz of[-4.5,4.5]){A(0.55,'stem',X0,BASE.g-0.3,BASE.z+sz,0.44,6.4,0.44,LOGC);A(0.7,'glow',X0,BASE.g+5.3,BASE.z+sz*0.86,0.4,0.4,0.4,0xffd27a);A(0.7,'aura',X0,BASE.g+5.3,BASE.z+sz*0.86,3,3,1,0xffb65a);}
  A(0.62,'wood',X0,BASE.g+6,BASE.z,0.6,0.6,10.4,DK);A(0.66,'wood',X0,BASE.g+4.7,BASE.z,0.3,1.5,5.6,0x6a4526);
  A(0.58,'wood',BASE.x+BASE.HW+1.5,BASE.g+0.9,BASE.z,3.9,0.3,6.4,0xc4955c,0,0,-0.5);
  const pcx=(X0+X1)/2,pcz=Z0+5.6,py=getHeight(pcx,pcz);A(0.35,'box',pcx,py+0.14,pcz,12.2,0.34,8.6,0x1f7fc0);A(0.37,'box',pcx,py+0.33,pcz,11.4,0.05,7.8,0x7fd0f2);
  for(let k=0;k<16;k++){const a=k/16*6.283,x=pcx+Math.cos(a)*6.4,z=pcz+Math.sin(a)*4.6;A(0.4+q()*0.1,'rock',x,py+0.2,z,0.9+q()*0.7,0.6+q()*0.4,0.9+q()*0.7,0xa9a498,q()*6);}
  const sx=X1-3.4,sz=Z1-3.6,sy=getHeight(sx,sz);for(const a of[-1,1])for(const b of[-1,1])A(0.6,'stem',sx+a*2.4,sy-0.3,sz+b*2.4,0.3,5.2,0.3,LOGC);A(0.75,'thatch',sx,sy+4.8,sz,3.9/0.7071,2.8,3.9/0.7071,0xe2c57e);
  A(0.8,'wood',sx,sy+0.7,sz,2.4,1.4,1.6,0xe2c060,0.3);A(0.82,'wood',sx-0.4,sy+1.9,sz+0.2,1.8,1,1.4,0xd8b452,0.9);A(0.8,'wood',X0+3,getHeight(X0+3,Z1-4)+0.6,Z1-4,1.2,1.1,4.2,0x8a5c34);A(0.82,'box',X0+3,getHeight(X0+3,Z1-4)+1.12,Z1-4,0.8,0.1,3.7,0x3fa8e0);
  return out;}
function penDraw(p){if(!PEN.on)return;if(!PEN.parts)PEN.parts=penBuild();const prog=BASE.penT>=1?9:BASE.penT*1.25;
  for(const a of PEN.parts){let k=1;if(prog<2){k=backOut((prog-a[0])/0.2);if(k<=0.001)continue;}p(a[1],a[2],a[3],a[4],a[5]*k,a[6]*k,a[7]*k,a[8],a[9],a[10],a[11],a[12],a[13]);}
  if(prog<2){const q=mulberry32(21);for(let i=0;i<30;i++)p('aura',lerp(PEN.x0,PEN.x1,q()),BASE.g+q()*5,lerp(PEN.z0,PEN.z1,q()),0.9+q()*0.6,8+q()*6,3,i%2?0xffe9a8:0xffffff);}}
const inPool=(x,z,m)=>Math.abs(x-BASE.pen.qx)<BASE.pen.qw+m&&Math.abs(z-BASE.pen.qz)<BASE.pen.qd+m;
function penSpot(a){const Q=BASE.pen;if(a.aq)return[Q.qx+(Math.random()*2-1)*(Q.qw-3.5),Q.qz+(Math.random()*2-1)*(Q.qd-3.5)];
  for(let k=0;k<30;k++){const x=PEN.x0+4+Math.random()*(PEN.x1-PEN.x0-8),z=PEN.z0+4+Math.random()*(PEN.z1-PEN.z0-8);if(!inPool(x,z,3))return[x,z];}return[PEN.x0+6,PEN.z1-6];}
function penAdd(sp){const type=SPECIES[sp].animal,a={sp,type,aq:!!SPEC[type].aq,face:Math.random()*6.28,wt:0,go:false,ph:Math.random()*6,M:null,on:false,born:1.2};const s=penSpot(a);a.x=a.tx=s[0];a.z=a.tz=s[1];PEN.list.push(a);return a;}
function penUpdate(dt,t){const near=Math.hypot(P.x-BASE.x,P.z-BASE.z)<380&&BASE.built;
  for(const a of PEN.list){if(!near){if(a.on){scene.remove(a.M.g);a.on=false;}continue;}
    if(!a.M){a.M=BUILD[a.type]();a.M.g.scale.setScalar(PSC[a.type]);}if(!a.on){scene.add(a.M.g);a.on=true;}
    a.wt-=dt;if(a.wt<=0){a.wt=2+Math.random()*5;a.go=Math.random()<0.78;const s=penSpot(a);a.tx=s[0];a.tz=s[1];}
    let moved=0;if(a.go){const want=Math.atan2(a.tx-a.x,a.tz-a.z);let d=want-a.face;while(d>Math.PI)d-=2*Math.PI;while(d<-Math.PI)d+=2*Math.PI;a.face+=Math.max(-2.2*dt,Math.min(2.2*dt,d));
      const sp=SPEC[a.type].walk*0.5*(Math.abs(d)>1.2?0.3:1);a.x+=Math.sin(a.face)*sp*dt;a.z+=Math.cos(a.face)*sp*dt;moved=sp;if(Math.hypot(a.tx-a.x,a.tz-a.z)<1.2)a.go=false;}
    if(a.aq){const Q=BASE.pen;a.x=Math.max(Q.qx-Q.qw+2,Math.min(Q.qx+Q.qw-2,a.x));a.z=Math.max(Q.qz-Q.qd+2,Math.min(Q.qz+Q.qd-2,a.z));}
    else a.x=Math.max(PEN.x0+1.5,Math.min(PEN.x1-1.5,a.x)),a.z=Math.max(PEN.z0+1.5,Math.min(PEN.z1-1.5,a.z));a.ph+=moved*dt*SPEC[a.type].phk/PSC[a.type];
    const M=a.M,gy=getHeight(a.x,a.z)+(a.aq?(M.fish?-0.4:-0.1):0.2),amp=Math.min(1,moved/(SPEC[a.type].walk*0.5));a.born=Math.max(0,a.born-dt);
    if(M.o){poseQuad(M,a.ph,amp,t);poseExtra(M,a.ph,amp,t,false,dt);}
    else if(M.snake){for(let i=0;i<M.segs.length;i++){const kk=1-Math.max(0,(i-11)/9)*0.85,lift=i<5?(5-i)/5:0;M.segs[i].position.set(Math.sin(a.ph*2.2-i*0.6+t*0.7)*0.4*(1-lift),0.26+lift*1.5,-i*0.46+lift*0.5);M.segs[i].rotation.x=-lift*1.1;M.segs[i].scale.set(0.3*kk*(1+(M.hood&&i>=1&&i<=3?0.8:0)),0.26*kk,0.52);}
      const h0=M.segs[0].position;M.head.position.set(h0.x,h0.y+0.2,h0.z+0.2);M.tongue.scale.z=Math.sin(t*15+a.ph)>0.5?1:0.01;}
    else{M.tail.rotation[M.vert?'x':'y']=Math.sin(t*3+a.ph)*0.3;M.body.rotation.y=Math.sin(t*3+a.ph+1.2)*0.06;}
    M.g.position.set(a.x,gy+(M.fish?0.2:0)+a.born*a.born*2,a.z);M.g.rotation.set(0,a.face,0);}}
// a carried animal uses its real model, lying on its side across the raised hands
let carryM=null,carryT=null;
function carryModel(type){if(type!==carryT){if(carryM){scene.remove(carryM.g);freeModel(carryM);}carryM=null;carryT=type;if(type){carryM=BUILD[type]();if(carryM.o)poseQuad(carryM,0,0,0);carryM.g.scale.setScalar(CSC[type]);scene.add(carryM.g);}}
  if(!carryM)return;const u=holdU(),bob=P.onGround&&!P.swim?Math.abs(Math.sin(P.phase))*0.14*P.moving:0,fpo=fp?1.75:0;carryM.g.position.set(P.x+Math.sin(P.face)*fpo,fp?P.y+(4.75-1.35*P.cr)*AV+lerp(-0.5,0.85,u):P.y+lerp(2.6,6.5,u)*AV+bob+(carryM.fish?0.6:0),P.z+Math.cos(P.face)*fpo);HOLDP.copy(carryM.g.position);carryM.g.rotation.set(0,P.face+Math.PI/2,carryM.fish||carryM.snake?0:1.45);}
function releaseAnimal(){const i=held,sp=SPECIES[i];if(i<0||!sp.animal||(inv[i]|0)<=0||PEN.list.length>=PEN.max)return;inv[i]--;if(inv[i]<=0){delete inv[i];held=-1;}else holdT=0;sfx('place');
  penAdd(i);bDirty=true;toast(sp.nm+' is alive again in your zoo · <span class="r'+sp.rar+'">+'+sp.val+' / 5s</span>','good');eqRender();saveGame();}
function penTake(k){const a=PEN.list[k];if(!a)return;if(a.on)scene.remove(a.M.g);PEN.list.splice(k,1);give(a.sp,1);held=a.sp;holdT=0;sfx('lift');eqRender();saveGame();}

/* ---------- fishing ---------- */
const fishS={st:0,t:0,c:0,rx:0.95,sp:0,wait:0,bx:0,bz:0,sea:false},fLayer=DynLayer({stem:2,box:2,sph:4,aura:4});let fShown=false;
function waterAhead(){if(P.under||(!P.swim&&!P.onGround))return null;const fx=Math.sin(P.face),fz=Math.cos(P.face);
  for(const d of(P.swim?[3,5,7,9]:[4,7,10,13])){const x=P.x+fx*d,z=P.z+fz*d;if(getHeight(x,z)<-0.35){const b=B[nearIdx(x,z)];return{x:x+fx*2.5,z:z+fz*2.5,sea:b===OCEAN||b===LAGOON||b===BEACH||b===BLACK||b===ISLET};}}return null;}
function fishCast(){const w=waterAhead();if(!w)return;fishS.dry=false;fishS.st=1;fishS.t=0;fishS.c=0;fishS.wait=1e9;fishS.fish=null;fishS.bx=w.x;fishS.bz=w.z;fishS.sea=w.sea;sfx('swing');setTimeout(()=>{if(fishS.st===1)sfx('tap');},480);}
function fishStop(msg){if(fishS.st&&msg)toast(msg);fishS.st=0;fishS.dry=false;if(fishS.fish){fishS.fish.st=0;fishS.fish.wt=0;fishS.fish=null;}}
// any water within reach, in any direction (the rod turns you toward it)
function waterNear(){if(P.under||(!P.swim&&!P.onGround))return null;let best=null,bd=1e9;for(const r of[5,8,11,14,17])for(let k=0;k<16;k++){const a=k/16*6.2832,x=P.x+Math.sin(a)*r,z=P.z+Math.cos(a)*r;if(getHeight(x,z)<-0.35&&r<bd){bd=r;best={x,z};}}return best;}
// no water around: the line still flies out and lands on the ground, then you reel it back in
function dryCast(){if(P.under)return;const fx=Math.sin(P.face),fz=Math.cos(P.face);fishS.st=1;fishS.dry=true;fishS.t=0;fishS.c=0;fishS.wait=99;fishS.bx=P.x+fx*11;fishS.bz=P.z+fz*11;fishS.sea=false;sfx('swing');}
const FISHW=[0.58,0.86,0.94,0.97,0.988,0.996,0.9992,1];   // Common 58, Rare 28, Epic 8, Legendary 3, Mythic 1.8, Celestial 0.8, God 0.32, Singularity 0.08 %
function fishReel(){if(fishS.st!==2){fishStop('You reeled in too early.');return;}
  if(fishS.fish){const f=fishS.fish,q=WF.indexOf(f);if(q>=0)WF.splice(q,1);fishS.fish=null;fishS.st=3;fishS.t=0;fishS.sp=f.sp;sfx('swing');sfx('bite');camShake=Math.max(camShake,0.12);return;}
  const r=Math.random();let rar=0;while(rar<7&&r>=FISHW[rar])rar++;
  let pool=[];for(;rar>=0&&!pool.length;rar--)SPECIES.forEach((s,i)=>{if(s.fish&&s.rar===rar&&s.sea===fishS.sea)pool.push(i);});
  if(!pool.length)SPECIES.forEach((s,i)=>{if(s.fish&&s.rar===0)pool.push(i);});
  // the rod jerks up and the fish flies out of the water into your hands; it is yours when it lands
  fishS.st=3;fishS.t=0;fishS.sp=pool[(Math.random()*pool.length)|0];sfx('swing');sfx('bite');camShake=Math.max(camShake,0.12);}
function fishLand(){const i=fishS.sp,sp=SPECIES[i],first=!found[i];give(i,1);held=i;holdT=0;fishS.st=0;sfx('pick',sp.rar);
  toast('Caught a '+sp.nm+' <span class="r'+sp.rar+'">'+RAR[sp.rar]+'</span>'+(first?' · NEW':'')+' · put it on a bed in your zoo','good');eqRender();saveGame();}
/* the attack button with a tool out: the axe hits animals and chops the tree in front of you;
   the rod hooks a creature and drags it to you, or casts into water (the fish lands by itself after a wait) */
let hook=null;
function toolAttack(){if(hbSel===1&&eqItem('axe')){axeSwing();return true;}
  if(hbSel===2&&eqItem('rod')){setCd(0.5);if(fishS.st===3)return true;if(fishS.st===2){fishReel();return true;}if(fishS.st===1){fishStop('You pulled the line in.');return true;}
    // aim with the crosshair: the animal whose body is closest to the screen centre (and within 60 studs) is hooked
    let best=null,bs=0.16;const v=new THREE.Vector3();for(const A of ANIMALS){if(!A.on||A.deadT)continue;const d=Math.hypot(A.x-P.x,A.z-P.z);if(d<4||d>60)continue;
      v.set(A.x,A.y+ASTAT[A.t].r*0.5,A.z).project(camera);if(v.z>1)continue;const sd=Math.hypot(v.x*camera.aspect,v.y)-ASTAT[A.t].r/Math.max(8,d)*0.9;if(sd<bs){bs=sd;best=A;}}
    if(best){hook={A:best,t:0};P.swing=P.swingT=0.35;sfx('bow');toast('Hooked the '+SPEC[best.t].name.toLowerCase()+'!','good');return true;}
    if(!waterAhead()){const w=waterNear();if(w)P.face=Math.atan2(w.x-P.x,w.z-P.z);}
    if(waterAhead()){fishCast();return true;}
    dryCast();return true;}
  return false;}
function hookUpdate(dt){const A=hook.A;hook.t+=dt;const dx=P.x-A.x,dz=P.z-A.z,d=Math.hypot(dx,dz),stop=ASTAT[A.t].r+4.5;
  if(A.deadT||!A.on||P.dead||hook.t>2.5||d<=stop){hook=null;fLayer.begin();fLayer.end();fShown=false;return;}
  const v=Math.min(d-stop,70*dt);A.x+=dx/d*v;A.z+=dz/d*v;A.face=Math.atan2(dx,dz);
  const hx=P.x+Math.sin(P.face),hy=P.y+5.5*AV,hz=P.z+Math.cos(P.face),ax=A.x,ay=A.y+ASTAT[A.t].r*0.6+0.6,az=A.z,ex=ax-hx,ey=ay-hy,ez=az-hz,len=Math.hypot(ex,ey,ez);
  fLayer.begin();fLayer.put('box',(hx+ax)/2,(hy+ay)/2,(hz+az)/2,0.06,0.06,len,0xf0f0f0,Math.atan2(ex,ez),-Math.asin(ey/len));fLayer.put('sph',ax,ay,az,0.4,0.4,0.4,0xe8322a);fLayer.put('aura',ax,ay,az,3,3,1,0xffffff);fLayer.end();fShown=true;}
const flyL=DynLayer({sph:40,cone:40,stem:6,box:6,cyl:6,aura:20});let flyShown=false;
/* ---------- wild fish: real fish swim in the water around you. A cast only catches one that notices the float, swims over, nibbles and bites.
   A better rod makes fish notice sooner and swim in a little faster; what you catch is the fish that actually took it. ---------- */
const WF=[],wfL=DynLayer({sph:90,cone:120,aura:28}),WF_PICKY=[1,0.8,0.6,0.45,0.32,0.22,0.14,0.09];let wfT=0,wfShown=false;
const isSea=b=>b===OCEAN||b===LAGOON||b===BEACH||b===BLACK||b===ISLET;
function wfSpawn(){const a=Math.random()*6.283,d=30+Math.random()*55,x=P.x+Math.sin(a)*d,z=P.z+Math.cos(a)*d;if(getHeight(x,z)>-1.4)return;const sea=isSea(B[nearIdx(x,z)]),r=Math.random();let rar=0;while(rar<7&&r>=FISHW[rar])rar++;
  let pool=[];for(;rar>=0&&!pool.length;rar--)SPECIES.forEach((s,i)=>{if(s.fish&&s.rar===rar&&s.sea===sea)pool.push(i);});if(!pool.length)return;
  WF.push({sp:pool[(Math.random()*pool.length)|0],x,z,tx:x,tz:z,face:Math.random()*6.283,sea,ph:Math.random()*6,wt:0,st:0,nib:0});}
function wfUpdate(dt,t){wfT-=dt;const M=rodMods();
  if(wfT<=0){wfT=1.2;for(let i=WF.length-1;i>=0;i--){const f=WF[i];if(f!==fishS.fish&&Math.hypot(f.x-P.x,f.z-P.z)>120)WF.splice(i,1);}if(WF.length<11)wfSpawn();
    if(fishS.st===1&&!fishS.dry&&!fishS.fish&&fishS.c>1.2)for(const f of WF){const d=Math.hypot(f.x-fishS.bx,f.z-fishS.bz);if(d>26||f.sea!==fishS.sea)continue;
      if(Math.random()<M.bite*WF_PICKY[SPECIES[f.sp].rar]*(d<10?1.6:1)){fishS.fish=f;f.st=1;break;}}}
  let any=false;wfL.begin();
  for(const f of WF){let sp=1.5;
    if(f.st&&(fishS.fish!==f||fishS.st!==1)){f.st=0;f.wt=0;}
    if(f.st===1){f.tx=fishS.bx;f.tz=fishS.bz;sp=3.4*M.sp;if(Math.hypot(f.x-f.tx,f.z-f.tz)<1.3){f.st=2;f.nib=0.6+Math.random()*2.4;}}
    else if(f.st===2){sp=0;f.nib-=dt;f.face+=Math.sin(t*9)*dt*2;if(f.nib<=0){f.st=3;fishS.st=2;fishS.t=0;sfx('bite');}}
    else if(f.st===3)sp=0;
    else{f.wt-=dt;if(f.wt<=0){f.wt=2.5+Math.random()*5;for(let k=0;k<5;k++){const a=Math.random()*6.283,d=4+Math.random()*12,x=f.x+Math.sin(a)*d,z=f.z+Math.cos(a)*d;if(getHeight(x,z)<-1.4){f.tx=x;f.tz=z;break;}}}}
    const dx=f.tx-f.x,dz=f.tz-f.z,d=Math.hypot(dx,dz);if(sp&&d>0.4){let da=Math.atan2(dx,dz)-f.face;while(da>Math.PI)da-=6.2832;while(da<-Math.PI)da+=6.2832;f.face+=Math.max(-3*dt,Math.min(3*dt,da));const v=Math.min(sp,d*2);f.x+=Math.sin(f.face)*v*dt;f.z+=Math.cos(f.face)*v*dt;f.ph+=v*dt*2.2;}
    if(Math.hypot(f.x-P.x,f.z-P.z)>75)continue;any=true;const S=SPECIES[f.sp],k=Math.min(1.5,3.2/S.len),th=f.face-Math.PI/2+Math.sin(f.ph)*0.22,c=Math.cos(th),sn=Math.sin(th),tall=(S.top-0.5)/(S.len*0.45),y=WATER-0.08-k*(S.len*0.37*tall+0.3);
    S.draw((kind,px,py,pz,sx,sy,sz,col,ry,rx,rz)=>{const ox=(px-f.x)*k,oz=(pz-f.z)*k;wfL.put(kind,f.x+ox*c+oz*sn,y+(py-y)*k,f.z-ox*sn+oz*c,sx*k,sy*k,sz*k,col,(ry||0)+th,rx||0,rz||0);},f.x,y,f.z,mulberry32(7+f.sp));
    wfL.put('aura',f.x,WATER+0.11,f.z,S.len*k*(0.9+0.25*Math.sin(f.ph*0.7)),1,4,0xd8f4ff);
    if(f.st===2)wfL.put('aura',fishS.bx,WATER+0.13,fishS.bz,1.2+(t*3%1)*3,1,4,0xffffff);}
  wfL.end();wfShown=any;}
function fishUpdate(dt,t){wfUpdate(dt,t);if(hook){hookUpdate(dt);return;}
  if(!fishS.st){if(fShown){fLayer.begin();fLayer.end();fShown=false;}if(flyShown){flyL.begin();flyL.end();flyShown=false;}return;}
  if(fishS.st!==3&&(P.moving>0.5||P.under||P.dead||!canFish())){fishStop();return;}fishS.t+=dt;fishS.c=(fishS.c||0)+dt;
  if(fishS.dry){if(fishS.c>1.6){fishStop('Nothing bites on dry land · cast into water to catch fish');return;}}
  else if(fishS.st===1&&fishS.t>fishS.wait){fishS.st=2;fishS.t=0;sfx('bite');}else if(fishS.st===2&&fishS.t>0.9){fishReel();return;}
  // rod angle: a cast swings it back over the shoulder and flicks it forward; a catch snaps it straight up
  let rx=0.95;const c=fishS.c;if(fishS.st===1&&c<0.5)rx=c<0.18?lerp(0.95,-0.35,eOut(c/0.18)):lerp(-0.35,1.15,eOut((c-0.18)/0.32));else if(fishS.st===3)rx=lerp(0.95,0.05,eOut(Math.min(1,fishS.t/0.14)));fishS.rx=rx;
  // in first person the rod is held out in front, low and to the right, where you can see it
  const fx=Math.sin(P.face),fz=Math.cos(P.face),fo=fp?1.5:0.9,so=fp?0.55:0.6,hx=P.x+fx*fo+fz*so,hy=fp?P.y+4.75*AV-0.75:P.y+3.7*AV,hz=P.z+fz*fo-fx*so;FISHH.set(hx,hy,hz);const tx=hx+fx*Math.sin(rx)*7,ty=hy+Math.cos(rx)*7,tz=hz+fz*Math.sin(rx)*7;
  const line=(ax,ay,az,bx,by,bz)=>{const dx=bx-ax,dy=by-ay,dz=bz-az,len=Math.hypot(dx,dy,dz)||0.01;fLayer.put('box',(ax+bx)/2,(ay+by)/2,(az+bz)/2,0.03,0.03,len,0xf0f0f0,Math.atan2(dx,dz),-Math.asin(dy/len));};
  fLayer.begin();fLayer.put('stem',hx,hy,hz,0.07,7,0.07,0xb89a5a,P.face,rx);flyL.begin();
  if(fishS.st===3){const u=Math.min(1,fishS.t/0.9),sp=SPECIES[fishS.sp],k=Math.min(2.4,3.8/sp.len),ex=P.x+fx*1.6,ey=P.y+5.4*AV,ez=P.z+fz*1.6;
    const x=lerp(fishS.bx,ex,eOut(u)),y=lerp(0.2,ey,u)+7*Math.sin(Math.PI*u),z=lerp(fishS.bz,ez,eOut(u));line(tx,ty,tz,x,y,z);
    drawScaled(flyL.put,sp,x,y-1,z,k,88+fishS.sp);flyL.put('aura',x,y,z,6,6,1,RARCOL[sp.rar]);
    if(fishS.t<0.6){const v=fishS.t/0.6;flyL.put('aura',fishS.bx,0.15,fishS.bz,3+v*14,1,4,0xffffff);for(let i=0;i<10;i++){const a=i*0.628,r=1+v*5,h=Math.sin(v*Math.PI)*(3+(i%3)*1.5);flyL.put('sph',fishS.bx+Math.cos(a)*r,0.2+h,fishS.bz+Math.sin(a)*r,0.22*(1-v)+0.05,0.22*(1-v)+0.05,0.22*(1-v)+0.05,0xe8f6ff);}}
    if(u>=1){fLayer.end();flyL.end();fishLand();return;}}
  else{let bx=fishS.bx,by=0.12+(fishS.st===2?-0.45+Math.sin(t*26)*0.12:Math.sin(t*2.6)*0.07),bz=fishS.bz;
    const gy=fishS.dry?getHeight(fishS.bx,fishS.bz)+0.3:0.12;if(fishS.dry)by=gy;
    if(fishS.st===1&&c<0.5){const u=Math.max(0,(c-0.18)/0.32);bx=lerp(tx,fishS.bx,u);bz=lerp(tz,fishS.bz,u);by=lerp(ty,gy,u)+5*Math.sin(Math.PI*u);}
    else if(fishS.dry&&c>1.1){const u=Math.min(1,(c-1.1)/0.5);bx=lerp(fishS.bx,tx,u);bz=lerp(fishS.bz,tz,u);by=lerp(gy,ty,u);}
    line(tx,ty,tz,bx,by,bz);fLayer.put('sph',bx,by,bz,0.34,0.34,0.34,0xe8322a);fLayer.put('sph',bx,by+0.24,bz,0.22,0.22,0.22,0xffffff);
    if(fishS.dry){if(c>=0.5&&c<0.9)fLayer.put('aura',fishS.bx,gy,fishS.bz,2+(c-0.5)*8,1,4,0xd8c8a8);}
    else if(fishS.st===1&&c>=0.5&&c<1.1){const v=(c-0.5)/0.6;fLayer.put('aura',fishS.bx,0.14,fishS.bz,2+v*8,1,4,0xffffff);}
    else fLayer.put('aura',fishS.bx,0.12,fishS.bz,fishS.st===2?5:2.6,1,4,fishS.st===2?0xffffff:0x8fd8ff);}
  fLayer.end();flyL.end();fShown=flyShown=true;}

/* ---------- chopping trees ---------- */
const TGRID=new Map(),TG=40,felled=[],tLayer=DynLayer({stem:160,cyl:160});let chopCd=0,tDirty=false,regrowT=0;
for(const T of TREES){const k=Math.floor(T.x/TG)*4096+Math.floor(T.z/TG);let a=TGRID.get(k);if(!a){a=[];TGRID.set(k,a);}a.push(T);}
const treeHits=T=>T.r<1?2:T.r<1.9?3:T.r<3.2?4:8,treeLogs=T=>T.r<1?1:T.r<1.9?2:T.r<3.2?3:7;
function nearTree(){const fx=Math.sin(P.face),fz=Math.cos(P.face),ci=Math.floor(P.x/TG),cj=Math.floor(P.z/TG);let best=null,bd=1e9;
  for(let a=-1;a<=1;a++)for(let b=-1;b<=1;b++){const arr=TGRID.get((ci+a)*4096+(cj+b));if(!arr)continue;for(const T of arr){if(T.down)continue;const dx=T.x-P.x,dz=T.z-P.z,d=Math.hypot(dx,dz);if(d>T.r+4.4||(dx*fx+dz*fz)/(d||1)<0.35)continue;if(d<bd){bd=d;best=T;}}}return best;}
function setSolid(T,on){for(const pair of[[colGrid,3,-1.1],[camGrid,4,-0.7]]){const arr=pair[0].get(Math.floor(T.x/CG_S)*4096+Math.floor(T.z/CG_S));if(!arr)continue;for(let k=0;k<arr.length;k+=pair[1])if(arr[k]===T.x&&arr[k+1]===T.z)arr[k+2]=on?T.r:pair[2];}}
function chopTree(T){if(!T||T.down||chopCd>0||P.dead)return;chopCd=0.42;sfx('chop');T.hp+=chopPower();chips(T);if(T.hp<treeHits(T))return;
  // fell it: hide exactly this tree's instances (each one remembers its tree), leave a stump, and let it grow back later
  const saved=[],half=CHS/2+50;for(const c of chunks){if(Math.abs(c.cx-T.x)>half||Math.abs(c.cz-T.z)>half)continue;for(const kind in c.m){const im=c.m[kind],tag=im.userData.tag;if(!tag)continue;const arr=im.instanceMatrix.array;let hit=false;
      for(let i=0;i<tag.length;i++)if(tag[i]===T.id){const o=i*16;saved.push([im,i,arr.slice(o,o+12)]);for(let k=0;k<12;k++)arr[o+k]=0;hit=true;}if(hit)im.instanceMatrix.needsUpdate=true;}}
  T.saved=saved;T.down=time+300;T.hp=0;setSolid(T,false);felled.push(T);tDirty=true;const n=treeLogs(T)+logBonus();give(ITEM.LOG,n);sfx('creak');renderer.shadowMap.needsUpdate=true;
  FALLS.push({T,a:Math.atan2(T.x-P.x,T.z-P.z)+(Math.random()-0.5)*0.5,H:Math.min(44,12+T.r*7.5),r:Math.max(0.5,T.r*0.8),g:getHeight(T.x,T.z),t:0,n,hit:false});
  toast('Tree felled · +'+n+' Hardwood Log'+(n>1?'s':'')+' · +1 Sapling','good');eqRender();saveGame();}
function regrow(T){for(const s of T.saved){const arr=s[0].instanceMatrix.array,o=s[1]*16;for(let k=0;k<12;k++)arr[o+k]=s[2][k];s[0].instanceMatrix.needsUpdate=true;}T.saved=null;T.down=0;setSolid(T,true);}
function treesUpdate(dt){chopCd=Math.max(0,chopCd-dt);fxUpdate(dt);regrowT+=dt;if(regrowT>1.5){regrowT=0;for(let i=felled.length-1;i>=0;i--){const T=felled[i];if(time>T.down&&Math.hypot(T.x-P.x,T.z-P.z)>12){regrow(T);felled.splice(i,1);tDirty=true;}}}
  if(tDirty){tDirty=false;tLayer.begin();for(const T of felled){const g=getHeight(T.x,T.z),r=Math.max(0.45,T.r*0.85);tLayer.put('stem',T.x,g-0.4,T.z,r,1.7,r,0x8a7458,T.x);tLayer.put('cyl',T.x,g+1.32,T.z,r*0.93,0.08,r*0.93,0xe2c08a);}tLayer.end();}}


/* ---------- felling effects: wood chips on each hit; the tree topples, hits the ground, and the logs burst out ---------- */
const FALLS=[],BITS=[],fxLayer=DynLayer({stem:60,cyl:20,box:160,card:180,sph:40,aura:40,puff:40}),fxE=new THREE.Euler(0,0,0,'YXZ'),fxV=new THREE.Vector3();let fxShown=false;
const LEAFO=[];{const q=mulberry32(31);for(let i=0;i<16;i++)LEAFO.push([(q()-0.5)*2,q()*0.9-0.25,(q()-0.5)*2,q()*6.28,q()]);}
function chips(T){const a=Math.atan2(P.x-T.x,P.z-T.z),g=getHeight(T.x,T.z);for(let i=0;i<7;i++){const s=a+(Math.random()-0.5)*1.6,v=8+Math.random()*10;
  BITS.push({k:'chip',x:T.x+Math.sin(a)*T.r,y:g+2.4*AV+Math.random(),z:T.z+Math.cos(a)*T.r,vx:Math.sin(s)*v,vy:6+Math.random()*12,vz:Math.cos(s)*v,ry:Math.random()*6,rx:0,sp:(Math.random()-0.5)*20,t:0,c:Math.random()<0.5?0xe2c08a:0x9a7448});}}
function burst(F){const T=F.T,dx=Math.sin(F.a),dz=Math.cos(F.a);
  for(let i=0;i<F.n;i++){const u=0.25+0.6*(i+0.5)/F.n,x=T.x+dx*F.H*u,z=T.z+dz*F.H*u,s=Math.random()*6.283,v=4+Math.random()*7;
    BITS.push({k:'log',x,y:getHeight(x,z)+1.5,z,vx:Math.cos(s)*v,vy:20+Math.random()*12,vz:Math.sin(s)*v,ry:Math.random()*6,rx:0,sp:(Math.random()-0.5)*9,t:0,c:0});}
  for(let i=0;i<16;i++){const u=Math.random(),x=T.x+dx*F.H*u,z=T.z+dz*F.H*u,s=Math.random()*6.283,v=5+Math.random()*9;BITS.push({k:'chip',x,y:getHeight(x,z)+1,z,vx:Math.cos(s)*v,vy:8+Math.random()*12,vz:Math.sin(s)*v,ry:s,rx:0,sp:(Math.random()-0.5)*20,t:0,c:i%2?0xe2c08a:0x6fbf55});}}
function fxUpdate(dt){if(!FALLS.length&&!BITS.length&&!NOVAS.length){if(fxShown){fxLayer.begin();fxLayer.end();fxShown=false;}return;}
  fxLayer.begin();const p=fxLayer.put;
  for(let i=FALLS.length-1;i>=0;i--){const F=FALLS[i];F.t+=dt;const tt=F.t;let th,k=1;
    if(tt<1.05)th=1.52*Math.pow(tt/1.05,2.2);else{th=1.52-0.07*Math.abs(Math.sin((tt-1.05)*9))*Math.exp(-(tt-1.05)*5);if(!F.hit){F.hit=true;sfx('fell');burst(F);renderer.shadowMap.needsUpdate=true;}}
    if(tt>1.5)k=Math.max(0,1-(tt-1.5)/0.7);if(tt>2.2){FALLS.splice(i,1);continue;}
    const T=F.T;fxE.set(th,F.a,0,'YXZ');p('stem',T.x,F.g-0.3-(1-k)*2,T.z,F.r*k,F.H,F.r*k,0x8a7458,F.a,th);
    const cr=3+F.r*2.2;for(let i=0;i<6;i++){const L=LEAFO[i];fxV.set(L[0]*cr*0.55,F.H*(0.9+L[1]*0.2),L[2]*cr*0.55).applyEuler(fxE);const w=cr*(0.45+L[4]*0.25)*k;p('puff',T.x+fxV.x,F.g+fxV.y-(1-k)*2,T.z+fxV.z,w,w*0.8,w,i%2?0x5fd04a:0x4cbb40,L[3],0,0,1);}
    if(F.hit&&tt<1.6){const u=(tt-1.05)/0.55;fxV.set(Math.sin(F.a)*F.H*0.55,0,Math.cos(F.a)*F.H*0.55);p('aura',T.x+fxV.x,F.g+1.2,T.z+fxV.z,F.H*(0.5+u*0.9),5+u*3,1,0xd8c8a8);}}
  for(let i=BITS.length-1;i>=0;i--){const b=BITS[i];b.t+=dt;
    if(b.k!=='chip'&&b.t>1.9){// fly into the player
      const tx=P.x,ty=P.y+3.2*AV,tz=P.z,dx=tx-b.x,dy=ty-b.y,dz=tz-b.z,d=Math.hypot(dx,dy,dz),v=Math.min(d,(18+(b.t-1.9)*90)*dt);if(d<1.4){BITS.splice(i,1);sfx('coin');continue;}b.x+=dx/d*v;b.y+=dy/d*v;b.z+=dz/d*v;b.ry+=dt*8;}
    else{b.vy-=70*dt;b.x+=b.vx*dt;b.y+=b.vy*dt;b.z+=b.vz*dt;b.ry+=b.sp*dt;b.rx+=b.sp*dt*0.7;const gr=Math.max(getHeight(b.x,b.z),WATER-0.2)+(b.k==='chip'?0.1:0.45);
      if(b.y<gr){b.y=gr;b.vy=Math.abs(b.vy)>4?-b.vy*0.35:0;b.vx*=0.55;b.vz*=0.55;b.sp*=0.5;if(b.k!=='chip')b.rx=b.k==='sap'?0:1.5708;}}
    if(b.k==='chip'){if(b.t>1.1){BITS.splice(i,1);continue;}const s=0.32*Math.min(1,(1.1-b.t)*4);p('box',b.x,b.y,b.z,s,s*0.5,s*1.4,b.c,b.ry,b.rx);}
    else if(b.k==='log'){p('stem',b.x,b.y,b.z,0.55,2.8,0.55,0x9a7448,b.ry,b.t<1.9&&b.vy!==0?b.rx:1.5708);p('aura',b.x,b.y,b.z,3.2,3.2,1,0xffe3a0);}
    else{SPECIES[ITEM.SAP].draw((kind,x,y,z,sx,sy,sz,hex,ry,rx,rz,f,tile)=>p(kind,x,y,z,sx*1.4,sy*1.4,sz*1.4,hex,(ry||0)+b.ry,rx,rz,f,tile),b.x,b.y-0.4,b.z);p('aura',b.x,b.y+1,b.z,3.6,3.6,1,0x7dffb0);}}
  novaDraw(p);fxLayer.end();fxShown=true;}

/* ---------- dying drops what you were holding; it lies where you fell, under a beam, until you pick it up ---------- */
const DROPS=[],dropLayer=DynLayer({box:60,cyl:400,sph:500,cone:300,stem:120,rock:40,card:300,strip:300,gcard:200,glow:120,aura:200});let dDirty=false;
function dropHeld(){if(held<0||(inv[held]|0)<=0)return null;const i=held,n=inv[i]|0,y=Math.max(getHeight(P.x,P.z),WATER);delete inv[i];held=-1;
  const D={sp:i,n,x:P.x,y,z:P.z,M:null,mu:invMu[i]};delete invMu[i];if(SPECIES[i].animal){D.M=BUILD[SPECIES[i].animal]();if(D.M.o)poseQuad(D.M,0,0,0);D.M.g.scale.setScalar(CSC[SPECIES[i].animal]*1.4);D.M.g.position.set(D.x,y+0.3,D.z);D.M.g.rotation.set(0,Math.random()*6,D.M.fish||D.M.snake?0:1.45);scene.add(D.M.g);}
  DROPS.push(D);if(DROPS.length>20){const o=DROPS.shift();if(o.M)scene.remove(o.M.g);}dDirty=true;saveGame();return SPECIES[i].nm+(n>1?' ×'+n:'');}
function dropsUpdate(){if(!dDirty)return;dDirty=false;dropLayer.begin();for(const D of DROPS){const sp=SPECIES[D.sp];
    if(!sp.animal){const k=sp.fish?Math.min(1.6,2.6/sp.len):sp.misc?1.3:Math.min(1.8,3/sp.top);drawScaled(dropLayer.put,sp,D.x,D.y,D.z,k,77+D.sp);}
    plantFx(dropLayer.put,D.x,D.y,D.z,{rar:sp.rar,top:2.4},D.sp,true);dropLayer.put('aura',D.x,D.y+18,D.z,2.6,36,2,0xffd27a);}dropLayer.end();}
function pickDrop(k){const D=DROPS[k];if(!D)return;DROPS.splice(k,1);if(D.M)scene.remove(D.M.g);give(D.sp,D.n);if(D.mu)for(let m=1;m<MUT.length;m++)for(let c=D.mu[m]|0;c>0;c--)muGive(D.sp,m);held=D.sp;holdT=0;dDirty=true;sfx('pick',SPECIES[D.sp].rar);toast('Picked up your '+SPECIES[D.sp].nm+(D.n>1?' ×'+D.n:''),'good');eqRender();saveGame();}

/* ---------- the context action for everything above ---------- */
function wildAction(hasGather){
  {const sh=shrineAction();if(sh)return sh;}
  for(let k=0;k<DROPS.length;k++){const D=DROPS[k];if(Math.hypot(D.x-P.x,D.z-P.z)<5){const sp=SPECIES[D.sp];return{key:'drop'+k+':'+D.sp,html:'Pick up your '+sp.nm+(D.n>1?' ×'+D.n:'')+'<small>dropped when you fell</small>',col:RARCSS[sp.rar],fn:()=>pickDrop(k)};}}
  // 1. a body lying nearby
  let ca=null,cd=1e9;for(const A of ANIMALS){if(!A.deadT||!A.on||A.taken||A.fall<0.5)continue;const d=Math.hypot(A.x-P.x,A.z-P.z);if(d<ASTAT[A.t].r+8&&d<cd){cd=d;ca=A;}}
  if(ca){const i=A_IDX[ca.t],sp=SPECIES[i];return{key:'body'+ca.hx,html:'Gather '+sp.nm+' <span class="r'+sp.rar+'">'+RAR[sp.rar]+'</span>'+incLine(sp)+'<small>carry it to your zoo and it comes back to life</small>',col:RARCSS[sp.rar],fn:()=>{ca.taken=true;const first=!found[i];give(i,1);held=i;holdT=0;sfx('pick',sp.rar);
      toast('+1 '+sp.nm+' <span class="r'+sp.rar+'">'+RAR[sp.rar]+'</span>'+(first?' · NEW':''),'good');eqRender();saveGame();}};}
  // 2. the pen
  const hs=held>=0?SPECIES[held]:null;
  if(BASE.built&&hs&&hs.animal){const atBase=Math.abs(P.x-BASE.x)<BASE.ZW+10&&Math.abs(P.z-BASE.z)<BASE.ZD+10;if(atBase){if(PEN.list.length>=PEN.max)return capOffer('animal','the enclosure is full');
      return{key:'rel'+held+(PEN.on?1:0),html:'Release '+hs.nm+' <span class="r'+hs.rar+'">+'+hs.val+' / 5s</span><small>it comes back to life in the animal enclosure</small>',col:RARCSS[hs.rar],fn:releaseAnimal};}}
  if(BASE.built&&held<0)for(let k=0;k<PEN.list.length;k++){const a=PEN.list[k];if(Math.hypot(a.x-P.x,a.z-P.z)<4.6){const sp=SPECIES[a.sp];return{key:'ptake'+k+':'+a.sp,html:'Pick up '+sp.nm+'<small>earning '+sp.val+' every 5 s</small>',col:RARCSS[sp.rar],fn:()=>penTake(k)};}}
  if(BASE.built&&held<0&&P.x>PEN.x0-2&&P.x<PEN.x1+2&&P.z>PEN.z0-2&&P.z<PEN.z1+2)return capOffer('animal','Animal enclosure · '+PEN.list.length+' animals');
  // 3. a line already in the water
  if(fishS.st===3)return null;
  if(fishS.st===2)return{key:'reel',html:'A bite!<small>reeling it in…</small>',col:'#ff3b3b',fn:fishReel};
  if(fishS.st===1){const f=fishS.fish,near=WF.some(q=>q.sea===fishS.sea&&Math.hypot(q.x-fishS.bx,q.z-fishS.bz)<26);return{key:'wait'+(f?f.st:near?'n':'x'),html:(f&&f.st===2?'Something is nibbling…':f?'A fish is swimming over…':near?'Waiting for a fish to notice…':'No fish near your float')+'<small>'+(near||f?'stay still':'try another spot')+' · tap to pull the line in</small>',col:'#5ecbff',fn:()=>fishStop()};}
  if(hasGather||(hs&&hs.animal))return null;
  // 4. logs in your hands; a tree or water in front of you, with the right tool out (or a prompt to take it out)
  if(held===ITEM.LOG){const n=inv[ITEM.LOG]|0;return{key:'sell'+n,html:'Sell '+n+' log'+(n>1?'s':'')+' <span class="r0">+'+(n*30).toLocaleString()+'</span><small>paid once, right here</small>',col:'#ffcf5a',fn:()=>sellAll(ITEM.LOG)};}
  const T=nearTree(),w=waterAhead();
  if(T&&canChop()){const left=Math.ceil((treeHits(T)-T.hp)/chopPower());return{key:'chop'+T.id+':'+left,html:'Chop the tree<small>'+left+' more hit'+(left>1?'s':'')+' · gives '+(treeLogs(T)+logBonus())+' logs</small>',col:'#d8a05a',fn:axeSwing};}
  if(w&&canFish())return{key:'cast'+(w.sea?1:0),html:'Cast your line<small>'+(w.sea?'sea':'fresh water')+' fishing</small>',col:'#5ecbff',fn:fishCast};
  if(held<0){if(T&&eqItem('axe'))return{key:'needaxe',html:'Take out your axe<small>'+(slotOf('axe')>=0?'slot '+(slotOf('axe')+1):'give it a hotbar slot in Settings')+' · to chop this tree</small>',col:'#d8a05a',fn:()=>hbPick(1)};
    if(w&&eqItem('rod'))return{key:'needrod',html:'Take out your fishing rod<small>'+(slotOf('rod')>=0?'slot '+(slotOf('rod')+1):'give it a hotbar slot in Settings')+' · to fish here</small>',col:'#5ecbff',fn:()=>hbPick(2)};}
  return null;}
function wildUpdate(dt,t){fishUpdate(dt,t);treesUpdate(dt);penUpdate(dt,t);dropsUpdate();}

