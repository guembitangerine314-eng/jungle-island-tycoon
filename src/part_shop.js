/* =====================================================================
   SHOP: a gacha. Every pull gives a random item from the open banner at a random tier.
   11 tiers, Bronze to Primal; stats scale with the tier. Pity: Diamond+ within 80 pulls, Ruby+ within 300.
   A 10-pull guarantees Gold or better. Three copies of one item at one tier merge into the next tier.
   Three slots: Weapon, Tool, Pet. Banners open as you progress.
   ===================================================================== */
// c: the tier's colour for 3D and canvas work · u: what the interface uses (Primal cycles through the rainbow via --rb)
const TIERS=[['Bronze','#d18b4a',45],['Silver','#d5dde4',25],['Gold','#ffcf3a',14],['Platinum','#22bfff',8],['Diamond','#2a5cff',4.5],['Emerald','#10f060',2],['Ruby','#ff1436',0.9],
  ['Obsidian','#9aa0b4',0.4],['Celestial','#3fc0ff',0.15],['Void','#cdb8ff',0.04],['Primal','#ff4fd8',0.01]].map((a,i)=>({nm:a[0],c:a[1],p:a[2],i,u:i===10?'var(--rb)':a[1]}));
// the rainbow only ticks while something Primal is on screen (the shop, a box opening, or a Primal tool on the hotbar)
let rbHot=false;{let h=0;setInterval(()=>{if(document.hidden||!(rbHot||pfBusy||eqOpen||bagOpen))return;h=(h+12)%360;document.documentElement.style.setProperty('--rb','hsl('+h+',85%,68%)');},130);}
const TMUL=[1,1.25,1.55,1.95,2.45,3.05,3.8,4.7,5.8,7.2,9];
const WT={
  sword:{nm:'Sword',slot:'weapon',kind:'melee',dmg:6,cd:1.1,reach:5.6,desc:'Slashes everything in an arc in front of you.'},
  dagger:{off:1,nm:'Dagger',slot:'weapon',kind:'melee',dmg:4.5,cd:0.55,reach:4.2,desc:'Very fast stabs at close range.'},
  machete:{off:1,nm:'Machete',slot:'weapon',kind:'melee',dmg:7.5,cd:0.9,reach:5.4,desc:'A heavy jungle blade: wide, fast cuts.'},
  spear:{off:1,nm:'Spear',slot:'weapon',kind:'melee',dmg:9,cd:1.25,reach:8.5,desc:'Slow, but reaches much further than a sword.'},
  bow:{nm:'Bow',slot:'weapon',kind:'shot',vis:'bow',dmg:5,cd:1.4,range:46,sp:150,desc:'Shoots the nearest animal in front of you.'},
  crossbow:{off:1,nm:'Crossbow',slot:'weapon',kind:'shot',vis:'bow',dmg:12,cd:2.4,range:56,sp:190,desc:'Slow to reload, hits very hard, very far.'},
  blowgun:{off:1,nm:'Blowgun',slot:'weapon',kind:'shot',vis:'bow',dmg:2.5,cd:1.3,range:36,sp:120,poison:1,desc:'A poisoned dart: little damage up front, then venom for 5 seconds.'},
  staff:{nm:'Staff',slot:'weapon',kind:'shot',vis:'staff',dmg:20,cd:2.5,range:42,sp:85,aoe:7,desc:'A ball of magic that bursts on everything around its target.'},
  wand:{off:1,nm:'Wand',slot:'weapon',kind:'shot',vis:'staff',dmg:6,cd:0.85,range:40,sp:110,desc:'Rapid magic bolts that never miss.'},
  tome:{off:1,nm:'Tome',slot:'weapon',kind:'nova',vis:'staff',dmg:13,cd:3.2,radius:12,desc:'Reads a spell that blasts every animal around you.'},
  whistle:{nm:'Beast Whistle',slot:'pet',dps:5,desc:'Calls the strongest animal in your zoo to follow you and fight for you.'},
  axe:{nm:'Axe',slot:'axe',chop:1,desc:'Chops trees in fewer hits, and higher tiers give extra logs.'},
  rod:{nm:'Fishing Rod',slot:'rod',desc:'Fish bite sooner, and higher tiers catch rarer fish.'}};
/* The shop has three sections: STATS (permanent multipliers bought with coins), WEAPONS (boxes, one set per kind of weapon) and UTILITY (later). */
const KINDS5=['sword','axe','rod','staff','bow'];
// stats go up 0.01 at a time; every step costs more than the last. Caps: attack x1.30, health x2.00, defense x1.50, speed x2.00
const STATS=[{k:'atk',nm:'Attack',ic:'⚔️',col:'#ff8a3a',max:30,base:150,g:1.6,d:'Every weapon you use hits harder'},
  {k:'hp',nm:'Health',ic:'❤️',col:'#ff4b6e',max:100,base:100,g:1.15,d:'More maximum health (base 100)'},
  {k:'def',nm:'Defense',ic:'🛡️',col:'#5ecbff',max:50,base:120,g:1.34,d:'The same hit takes less of your health'},
  {k:'spd',nm:'Speed',ic:'👟',col:'#7dffb0',max:100,base:100,g:1.15,d:'You move faster'}];
const statCost=(S,l)=>{const v=S.base*Math.pow(S.g,l),m=Math.pow(10,Math.max(0,Math.floor(Math.log10(v))-1));return Math.round(v/m)*m;};
const statMul=k=>1+(SHOP.up[k]|0)/100;
function statBuy(k,n){const S=STATS.find(x=>x.k===k);let got=0;while(got<n&&SHOP.up[k]<S.max){const c=statCost(S,SHOP.up[k]);if(coins<c)break;coins-=c;SHOP.up[k]++;got++;}
  if(!got){sfx('no');toast(SHOP.up[k]>=S.max?S.nm+' is already at its maximum':'You need '+(statCost(S,SHOP.up[k])-coins).toLocaleString()+' more '+COIN,'bad');return;}
  if(k==='hp')P.hp+=got;sfx('buy');eqApply();}
// eight grades of box. p = chance in % of each of the 11 weapon tiers, Bronze first. The odds are meant to be brutal.
const BOXES=[
  {nm:'Wooden',col:'#b07a4a',cost:300,p:[80,16,3.5,0.45,0.05,0,0,0,0,0,0]},
  {nm:'Stone',col:'#9aa3ad',cost:1500,p:[62,27,8.5,2,0.45,0.05,0,0,0,0,0]},
  {nm:'Iron',col:'#c8d2dc',cost:8000,p:[40,35,17,6,1.6,0.35,0.05,0,0,0,0]},
  {nm:'Golden',col:'#ffcf3a',cost:40000,p:[15,35,30,14,4.5,1.2,0.27,0.03,0,0,0]},
  {nm:'Crystal',col:'#6fe3ff',cost:250000,p:[0,20,36,26,12,4.5,1.2,0.27,0.03,0,0]},
  {nm:'Enchanted',col:'#c77dff',cost:1500000,p:[0,0,25,35,24,11,3.8,1,0.18,0.02,0]},
  {nm:'Royal',col:'#ff4b6e',cost:10000000,p:[0,0,0,28,34,22,11,4,0.9,0.09,0.01]},
  {nm:'Cosmic',col:'#8f9bff',cost:100000000,p:[0,0,0,0,30,32,21,11,5,0.9,0.1]}];
const KDESC={sword:'Slashes everything in front of you',axe:'Fells trees faster, gives extra logs, and bites in a fight',rod:'Fish bite sooner and rarer fish turn up',staff:'A ball of magic that bursts on everything near its target',bow:'Shoots the nearest animal in front of you'};
const SHOP={items:[],load:{weapon:null,axe:null,rod:null,pet:null},kit:0,up:{atk:0,hp:0,def:0,spd:0},next:1,stk:{},scope:0,gel:[0,0,0,0],gsel:0};
/* ---- box stock: each box has a first stock at the normal price, then a smaller second stock at double price, then it is sold out.
   The restock clock starts with the first box bought after a restock; when it runs out everything is back. Rarer boxes: less stock, longer clock. ---- */
const STK=[40,30,24,18,12,8,5,3],STK2=STK.map(n=>Math.round(n*2/3)),RST=[5,6,8,10,15,20,30,45];
const bxS=b=>{const s=SHOP.stk[b]||(SHOP.stk[b]={u:0,t:0});if(s.t&&Date.now()>=s.t){s.u=0;s.t=0;}return s;};
const bxLeft=b=>{const s=bxS(b);return{n1:Math.max(0,STK[b]-s.u),n2:Math.max(0,STK[b]+STK2[b]-Math.max(s.u,STK[b])),t:s.t};};
const bxCost=(b,n)=>{const s=bxS(b);let c=0;for(let i=0;i<n;i++)c+=BOXES[b].cost*(s.u+i<STK[b]?1:2);return c;};
const mmss=ms=>{const t=Math.max(0,Math.ceil(ms/1000));return(t/60|0)+':'+String(t%60).padStart(2,'0');};
/* ---- utility: the telescope and the gels ---- */
const SCOPE_Z=[1.6,2.5,3.2,4,5,6,7.2,8.5,10,12,14],scopeCost=l=>4000*Math.pow(3,l);
const GELS=[{nm:'Gold Gel',cost:2500,dur:5,reg:3,atk:1.1,c:'#ffd23f',e:'#c98a00'},{nm:'Diamond Gel',cost:60000,dur:6,reg:9,atk:1.25,c:'#5fd8ff',e:'#1a6ad0'},
  {nm:'Titanium Gel',cost:1500000,dur:8,reg:25,atk:1.5,c:'#d5dde8',e:'#6a7890'},{nm:'Gel of GOD',cost:40000000,dur:10,reg:80,atk:2.2,c:'#fff6d0',e:'#ff9a1f'}];
const GELIC=[];function gelIcon(i){if(GELIC[i])return GELIC[i];const G=GELS[i],cv=document.createElement('canvas');cv.width=cv.height=128;const g=cv.getContext('2d');g.translate(64,66);
  if(i===3){const h=g.createRadialGradient(0,0,8,0,0,62);h.addColorStop(0,'rgba(255,240,170,.95)');h.addColorStop(1,'rgba(255,200,80,0)');g.fillStyle=h;g.fillRect(-64,-66,128,128);g.save();g.globalAlpha=0.5;for(let k=0;k<12;k++){g.rotate(Math.PI/6);g.fillStyle='hsl('+k*30+',100%,65%)';g.beginPath();g.moveTo(-3,0);g.lineTo(3,0);g.lineTo(0,-62);g.fill();}g.restore();}
  const star=(R,r)=>{g.beginPath();for(let k=0;k<10;k++){const a=-Math.PI/2+k*Math.PI/5,q=k%2?r:R;g.lineTo(Math.cos(a)*q,Math.sin(a)*q);}g.closePath();};
  g.lineJoin='round';star(50,25);g.lineWidth=13;g.strokeStyle='#1a0e04';g.stroke();g.lineWidth=7;g.strokeStyle=G.e;g.stroke();const gr=g.createRadialGradient(-12,-16,4,0,0,52);gr.addColorStop(0,'#ffffff');gr.addColorStop(0.3,G.c);gr.addColorStop(1,G.e);g.fillStyle=gr;g.fill();
  // stickers set inside the gel: little hearts, dots, stars and moons in every colour
  g.save();star(44,22);g.clip();const cols=i===1?['#ffffff','#bfe8ff','#3f7bff','#9d7dff','#7df0ff']:i===2?['#ffffff','#9aa6b8','#4a5568','#ff7a7a','#7ad0ff']:['#ff4b6e','#3fa8ff','#5fe07a','#c77dff','#ff9a2e','#ffffff','#ff7ad0'];
  for(let k=0;k<(i===3?16:11);k++){const a=k*2.4+i,d=6+(k*7%24),x=Math.cos(a)*d,y=Math.sin(a)*d*0.9+3,c=cols[k%cols.length],s=3.2+(k%3)*1.3;g.fillStyle=c;g.strokeStyle='rgba(255,255,255,.9)';g.lineWidth=1.3;g.beginPath();
    if(k%4===0){g.arc(x-s*0.5,y,s*0.62,0,7);g.arc(x+s*0.5,y,s*0.62,0,7);g.moveTo(x-s*1.05,y+s*0.3);g.lineTo(x,y+s*1.5);g.lineTo(x+s*1.05,y+s*0.3);}
    else if(k%4===1){for(let q=0;q<10;q++){const b=-Math.PI/2+q*Math.PI/5,rr=q%2?s*0.5:s*1.15;g.lineTo(x+Math.cos(b)*rr,y+Math.sin(b)*rr);}g.closePath();}
    else if(k%4===2)g.arc(x,y,s,0,7);else{g.arc(x,y,s,0.6,5.2);g.arc(x+s*0.45,y-s*0.1,s*0.75,4.6,1.1,true);}
    g.fill();g.stroke();}
  g.globalAlpha=0.55;g.fillStyle='#fff';g.beginPath();g.ellipse(-13,-19,13,6,-0.6,0,7);g.fill();g.restore();GELIC[i]=cv.toDataURL();return GELIC[i];}
function gelBuy(i,n){const G=GELS[i],c=G.cost*n;if(coins<c){sfx('no');toast('You need '+(c-coins).toLocaleString()+' more '+COIN,'bad');return;}coins-=c;SHOP.gel[i]+=n;SHOP.gsel=i;sfx('buy');toast('+'+n+' '+G.nm,'good');gelHud();eqRender();saveGame();}
function gelEat(){let i=SHOP.gsel|0;if(!(SHOP.gel[i]>0)){i=SHOP.gel.findIndex(n=>n>0);if(i<0){toast('No gels · buy some in Shop › Utility');return;}SHOP.gsel=i;}if(P.dead)return;
  const G=GELS[i];SHOP.gel[i]--;P.gelT=G.dur;P.gelR=G.reg;P.gelA=G.atk;sfx('pick',Math.min(7,2+i*2));toast(G.nm+' · +'+G.reg+' health a second and attack ×'+G.atk+' for '+G.dur+' s','good');gelHud();saveGame();}
function gelTick(dt){if(!(P.gelT>0))return;P.gelT-=dt;if(!P.dead&&P.hp<ST.hp)P.hp=Math.min(ST.hp,P.hp+P.gelR*dt);if(P.gelT<=0){P.gelT=0;gelHud();}}
const gelBtn=document.getElementById('btnGel');gelBtn.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();gelEat();});
function gelHud(){let i=SHOP.gsel|0;if(!(SHOP.gel[i]>0))i=SHOP.gel.findIndex(n=>n>0);const has=i>=0&&SHOP.gel[i]>0;gelBtn.classList.toggle('has',has);if(has){const k=i+':'+SHOP.gel[i];if(gelBtn._k!==k){gelBtn._k=k;gelBtn.innerHTML='<img src="'+gelIcon(i)+'" alt="'+GELS[i].nm+'"><i>'+SHOP.gel[i]+'</i>';}}}
function scopeBuy(){const l=SHOP.scope|0;if(l>=10)return;const c=scopeCost(l);if(coins<c){sfx('no');toast('You need '+(c-coins).toLocaleString()+' more '+COIN,'bad');return;}coins-=c;SHOP.scope=l+1;sfx('buy');toast('Telescope ×'+SCOPE_Z[l+1]+' · hold C (or the 🔭 button) to look','good');eqRender();saveGame();}
setInterval(()=>{if(!eqOpen||shopTab!==1)return;let re=false;document.querySelectorAll('#eqList [data-rs]').forEach(el=>{const b=+el.dataset.rs,s=bxS(b);if(!s.t){re=true;return;}el.textContent=mmss(s.t-Date.now());});if(re)eqRender();},1000);
const itemName=it=>(it.basic?'Basic':TIERS[it.tier].nm)+' '+WT[it.t].nm;
const itemImg=it=>itemIcon(it.t,it.tier,it.basic);
// everyone starts with a basic sword, axe and fishing rod
function starterKit(){if(SHOP.kit)return;SHOP.kit=1;for(const t of['sword','axe','rod']){const it={id:SHOP.next++,t,tier:0,basic:true};SHOP.items.push(it);const s=WT[t].slot;if(!SHOP.load[s])SHOP.load[s]=it.id;}}
// admin: a secret code (only its hash is stored) puts one of every weapon and tool, at every tier, into your gear
const ADMIN_H=2248058969;function fnv(s){let h=0x811c9dc5;for(const c of new TextEncoder().encode(s)){h^=c;h=Math.imul(h,0x01000193)>>>0;}return h;}
function adminGrant(){let n=0;for(const t of KINDS5)for(let tier=0;tier<TIERS.length;tier++){SHOP.items.push({id:SHOP.next++,t,tier});n++;}SHOP.admin=1;sfx('reveal');toast('Owner · '+n+' weapons and tools added · open your Backpack','good');eqRender();if(bagOpen)bagRender();saveGame();}
// the artifact's owner gets them automatically, once: the page asks Claude who is viewing it
(async()=>{try{const c=window.claude;if(!c||!c.use)return;const u=await c.use('user');if(u&&(await u.isOwner())&&!SHOP.admin)adminGrant();}catch(_){ }})();
function adminTry(code){if(fnv(String(code||'').trim().toUpperCase())!==ADMIN_H){sfx('no');toast('Wrong code','bad');return false;}if(SHOP.admin){toast('Admin gear was already given to this device');return true;}adminGrant();return true;}
const itemById=id=>SHOP.items.find(x=>x.id===id)||null;
const eqItem=slot=>itemById(SHOP.load[slot]);
const tmul=it=>it.basic?0.5:TMUL[it.tier];
function itemStat(it){const w=WT[it.t],m=tmul(it);
  if(w.slot==='weapon')return w.kind==='nova'?Math.round(w.dmg*m)+' damage to all around':(w.poison?Math.round(w.dmg*m)+' + '+Math.round(1.5*m)+'/s venom':Math.round(w.dmg*m)+(w.aoe?' area damage':' damage'));
  if(it.t==='whistle')return Math.round(w.dps*m)+' pet damage / s';
  if(it.t==='rod')return it.basic?'Fish notice the float · 16% a look':'Fish notice the float · '+Math.round((0.18+it.tier*0.03)*100)+'% a look · swim in '+Math.round(it.tier*4)+'% faster';
  if(it.t==='axe')return(it.basic?1:chopFor(it.tier))+' chop power · +'+Math.floor(it.tier/3)+' logs';
  return 'Bites '+Math.round(rodSpeed(it.tier)*100)+'% faster · rare-fish luck +'+Math.round(rodLuck(it.tier)*100)+'%';}
const chopFor=t=>2+Math.floor(t/2),rodSpeed=t=>Math.min(0.7,0.08+t*0.06),rodLuck=t=>Math.min(0.6,0.05+t*0.05);
function chopPower(){const t=eqItem('axe');return hbSel===1&&t?(t.basic?1:chopFor(t.tier)):1;}
const canChop=()=>hbSel===1&&!!eqItem('axe');   // only an axe can fell a tree
const canFish=()=>hbSel===2&&!!eqItem('rod');
function logBonus(){const t=eqItem('axe');return t?Math.floor(t.tier/3):0;}
function rodMods(){const t=eqItem('rod');return t&&!t.basic?{bite:0.18+t.tier*0.03,sp:1+t.tier*0.04}:{bite:0.16,sp:1};}

/* ---------- opening boxes ---------- */
function rollBox(b){const p=BOXES[b].p;let r=Math.random()*100;for(let t=0;t<11;t++){r-=p[t];if(r<0)return t;}for(let t=10;t>=0;t--)if(p[t])return t;return 0;}
function doOpen(kind,b,n){if(pfBusy||!KINDS5.includes(kind)||!BOXES[b])return;const L=bxLeft(b),tot=L.n1+L.n2;if(!tot){sfx('no');toast(BOXES[b].nm+' Box is sold out · restock in '+mmss(L.t-Date.now()),'bad');return;}if(n>tot)n=tot;const cost=bxCost(b,n);if(coins<cost){sfx('no');toast('You need '+(cost-coins).toLocaleString()+' more '+COIN,'bad');return;}
  coins-=cost;{const st=bxS(b);if(!st.t)st.t=Date.now()+RST[b]*60000;st.u+=n;}const res=[];for(let i=0;i<n;i++)res.push({id:SHOP.next++,t:kind,tier:rollBox(b),isNew:false});
  for(const r of res){r.isNew=!SHOP.items.some(x=>x.t===r.t&&x.tier===r.tier&&!x.basic);SHOP.items.push({id:r.id,t:r.t,tier:r.tier});const w=WT[r.t],cur=eqItem(w.slot);if(!cur||(cur.t===r.t&&(cur.basic||r.tier>cur.tier)))SHOP.load[w.slot]=r.id;}   // a better one of the kind you use equips itself
  eqApply();saveGame();pullShow(res,b);}
function mergeItems(t,tier){if(tier>=10)return;const same=SHOP.items.filter(x=>x.t===t&&x.tier===tier&&!x.basic);if(same.length<3)return;
  same.sort((a,b)=>(SHOP.load[WT[t].slot]===a.id)-(SHOP.load[WT[t].slot]===b.id));const used=same.slice(0,3),wasEq=used.some(x=>SHOP.load[WT[t].slot]===x.id);
  SHOP.items=SHOP.items.filter(x=>!used.includes(x));const it={id:SHOP.next++,t,tier:tier+1};SHOP.items.push(it);if(wasEq)SHOP.load[WT[t].slot]=it.id;
  sfx('buy');toast('Merged into a <b style="color:'+TIERS[tier+1].u+'">'+itemName(it)+'</b>','good');shopSel=it.id;eqApply();saveGame();}
function equipItem(id){const it=itemById(id);if(!it)return;const s=WT[it.t].slot;SHOP.load[s]=SHOP.load[s]===id?null:id;sfx('equip');eqApply();saveGame();}
function checkUnlocks(){}

/* ---------- icons, drawn per item and tier ---------- */
const ICON={},WREND={};   // WREND: cut-outs of the real 3D weapon models, rendered once at start
function itemIcon(k,t,basic){const key=k+t+(basic?'b':'');if(ICON[key])return ICON[key];const ready=!!WREND[key];if(!ready)icWant(k+'|'+t+'|'+(basic?1:0));const T=TIERS[t],col=basic?'#a99a84':T.c,cv=document.createElement('canvas');cv.width=cv.height=128;const g=cv.getContext('2d');
  const hi=mixc(col,'#ffffff',0.6),lo=mixc(col,'#000000',0.5),OL='#120a04';g.translate(64,64);g.lineJoin=g.lineCap='round';
  // backdrop: halo; rays from Diamond up; a dark swirl for Void
  const RG=(r0,r1,st)=>{const v=g.createRadialGradient(0,0,r0,0,0,r1);st.forEach(q=>v.addColorStop(q[0],q[1]));g.fillStyle=v;g.fillRect(-64,-64,128,128);};
  if(!basic&&t===7){RG(4,62,[[0,'rgba(0,0,0,.96)'],[0.55,'rgba(0,0,0,.72)'],[0.8,'rgba(170,176,196,.3)'],[1,'rgba(0,0,0,0)']]);}
  else if(!basic&&t===8){RG(2,62,[[0,'rgba(140,230,255,.85)'],[0.3,'rgba(20,80,255,.7)'],[0.62,'rgba(0,4,20,.9)'],[0.82,'rgba(60,190,255,.45)'],[1,'rgba(0,0,0,0)']]);
    g.save();g.lineWidth=2;for(let k=0;k<5;k++){g.rotate(1.2566);g.strokeStyle=k%2?'rgba(120,220,255,.5)':'rgba(30,80,255,.6)';g.beginPath();g.arc(8,0,38+k*3,0.2,1.7);g.stroke();}g.restore();}
  else if(!basic&&t===9){RG(30,63,[[0,'rgba(0,0,0,1)'],[0.34,'rgba(0,0,0,1)'],[0.4,'rgba(255,255,255,.95)'],[0.47,'rgba(160,110,255,.7)'],[0.7,'rgba(40,10,90,.5)'],[1,'rgba(0,0,0,0)']]);g.fillStyle='#000';g.beginPath();g.arc(0,0,42,0,7);g.fill();}
  else if(!basic&&t===10){RG(4,60,[[0,'rgba(255,255,255,.6)'],[0.6,'rgba(255,255,255,.12)'],[1,'rgba(255,255,255,0)']]);g.save();g.globalAlpha=0.6;for(let i=0;i<18;i++){g.rotate(Math.PI/9);g.fillStyle='hsl('+i*20+',100%,58%)';g.beginPath();g.moveTo(-4.5,0);g.lineTo(4.5,0);g.lineTo(0,-63);g.fill();}g.restore();}
  else{const halo=g.createRadialGradient(0,0,6,0,0,58);halo.addColorStop(0,rgbaC(col,0.55));halo.addColorStop(0.6,rgbaC(col,0.15));halo.addColorStop(1,rgbaC(col,0));g.fillStyle=halo;g.fillRect(-64,-64,128,128);
    if(t>=4){g.save();g.globalAlpha=0.18+t*0.03;g.fillStyle=col;for(let i=0;i<12;i++){g.rotate(Math.PI/6);g.beginPath();g.moveTo(-3,0);g.lineTo(3,0);g.lineTo(0,-62);g.fill();}g.restore();}}
  const M=(x0,y0,x1,y1)=>{const m=g.createLinearGradient(x0,y0,x1,y1);m.addColorStop(0,hi);m.addColorStop(0.45,col);m.addColorStop(1,lo);return m;};
  const W=()=>{const m=g.createLinearGradient(-6,0,6,0);m.addColorStop(0,'#b07a4a');m.addColorStop(1,'#4a2c16');return m;};
  const fs=(f,w)=>{g.fillStyle=f;g.fill();g.strokeStyle=OL;g.lineWidth=w||3;g.stroke();};
  const rr=(x,y,w,h,r)=>{g.beginPath();g.moveTo(x+r,y);g.arcTo(x+w,y,x+w,y+h,r);g.arcTo(x+w,y+h,x,y+h,r);g.arcTo(x,y+h,x,y,r);g.arcTo(x,y,x+w,y,r);g.closePath();};
  const circ=(x,y,r)=>{g.beginPath();g.arc(x,y,r,0,7);};
  const line=(x0,y0,x1,y1,c,w)=>{g.beginPath();g.moveTo(x0,y0);g.lineTo(x1,y1);g.strokeStyle=c;g.lineWidth=w;g.stroke();};
  const grip=(y0,y1)=>{rr(-4.5,y0,9,y1-y0,2.5);fs(W(),2.4);for(let y=y0+4;y<y1-1;y+=4.5)line(-4.5,y,4.5,y+2,'rgba(0,0,0,.45)',1.4);};
  g.save();
  if(WREND[key]){g.drawImage(WREND[key],-61,-61,122,122);}
  else if(k==='sword'||k==='dagger'){const s=k==='dagger'?0.7:1;g.rotate(Math.PI/4);g.scale(s,s);g.translate(0,k==='dagger'?8:0);
    g.beginPath();g.moveTo(0,-52);g.lineTo(8,-40);g.lineTo(8,12);g.lineTo(-8,12);g.lineTo(-8,-40);g.closePath();fs(M(-8,0,8,0));line(0,-42,0,10,'rgba(255,255,255,.6)',1.8);
    rr(-20,11,40,8,3.5);fs(M(0,11,0,19));grip(19,38);circ(0,43,6.5);fs(M(-6,36,6,49));if(t>=5){circ(0,15,3.2);g.fillStyle='#fff';g.fill();}}
  else if(k==='machete'){g.rotate(Math.PI/4);g.beginPath();g.moveTo(-7,12);g.lineTo(-7,-30);g.quadraticCurveTo(-6,-52,16,-48);g.quadraticCurveTo(14,-20,9,12);g.closePath();fs(M(-7,0,16,0));
    line(-2,-34,-2,8,'rgba(255,255,255,.55)',1.6);rr(-11,10,22,6,2.5);fs(M(0,10,0,16));grip(16,40);}
  else if(k==='spear'){g.rotate(Math.PI/4);rr(-3.5,-22,7,74,3);fs(W(),2.4);for(const y of[-20,-14])line(-4,y,4,y+2,'#e3cf9f',2.5);
    g.beginPath();g.moveTo(0,-58);g.quadraticCurveTo(11,-40,6,-24);g.lineTo(-6,-24);g.quadraticCurveTo(-11,-40,0,-58);g.closePath();fs(M(-10,-50,10,-24));line(0,-52,0,-27,'rgba(255,255,255,.6)',1.6);circ(0,54,4.5);fs(M(-4,50,4,58));}
  else if(k==='bow'){g.rotate(-0.5);const limb=()=>{g.beginPath();g.moveTo(-16,-46);g.bezierCurveTo(34,-34,34,34,-16,46);};limb();g.strokeStyle=OL;g.lineWidth=12;g.stroke();limb();g.strokeStyle=M(0,-46,0,46);g.lineWidth=7;g.stroke();
    line(-16,-46,-16,46,'rgba(255,255,255,.9)',1.6);line(20,-8,20,8,'#5a3620',9);line(-36,0,38,0,'#3a2a18',4.6);line(-36,0,38,0,'#e3cf9f',2.6);g.beginPath();g.moveTo(46,0);g.lineTo(31,-7);g.lineTo(31,7);g.closePath();fs(hi,2);}
  else if(k==='crossbow'){g.rotate(-0.6);rr(-5,-14,10,62,3);fs(W(),2.4);g.beginPath();g.moveTo(-44,-6);g.quadraticCurveTo(0,-28,44,-6);g.strokeStyle=OL;g.lineWidth=11;g.stroke();g.beginPath();g.moveTo(-44,-6);g.quadraticCurveTo(0,-28,44,-6);g.strokeStyle=M(-44,0,44,0);g.lineWidth=6;g.stroke();
    line(-44,-6,0,10,'#e3cf9f',2);line(44,-6,0,10,'#e3cf9f',2);line(0,-40,0,12,'#3a2a18',4);g.beginPath();g.moveTo(0,-50);g.lineTo(-6,-38);g.lineTo(6,-38);g.closePath();fs(hi,2);rr(-6,26,12,14,3);fs(M(-6,26,6,40),2);}
  else if(k==='blowgun'){g.rotate(Math.PI/4);rr(-4.5,-54,9,108,4);fs('#c9b06a',2.4);for(let y=-40;y<50;y+=18)line(-4.5,y,4.5,y,'#7a6a32',3);rr(-6,-58,12,8,3);fs(M(-6,-58,6,-50),2.2);
    g.save();g.translate(22,-6);g.rotate(-Math.PI/2);line(0,-16,0,14,'#3a2a18',2.4);g.beginPath();g.moveTo(0,-22);g.lineTo(-3,-14);g.lineTo(3,-14);g.closePath();fs('#ddd',1.5);g.beginPath();g.moveTo(0,8);g.lineTo(-7,18);g.lineTo(7,18);g.closePath();fs(col,1.8);g.restore();}
  else if(k==='staff'||k==='wand'){const s=k==='wand'?0.62:1;g.rotate(0.55);g.scale(s,s);rr(-4,-14,8,66,3);fs(W(),2.2);
    g.beginPath();g.arc(0,-31,16,0.12*Math.PI,0.88*Math.PI);g.strokeStyle=OL;g.lineWidth=8;g.stroke();g.beginPath();g.arc(0,-31,16,0.12*Math.PI,0.88*Math.PI);g.strokeStyle=M(-16,-31,16,-15);g.lineWidth=4.6;g.stroke();
    const gl=g.createRadialGradient(0,-33,2,0,-33,32);gl.addColorStop(0,rgbaC(col,0.95));gl.addColorStop(1,rgbaC(col,0));g.fillStyle=gl;g.fillRect(-34,-66,68,68);
    const ob=g.createRadialGradient(-3,-37,1,0,-33,12);ob.addColorStop(0,'#fff');ob.addColorStop(0.45,col);ob.addColorStop(1,lo);circ(0,-33,11.5);g.fillStyle=ob;g.fill();}
  else if(k==='tome'){g.rotate(-0.18);rr(-32,-40,62,78,6);fs(M(-32,-40,30,38),3);rr(26,-36,10,72,3);fs('#f4ecd8',2);rr(-32,-40,10,78,4);fs(lo,2.4);
    circ(2,-2,15);g.fillStyle='rgba(0,0,0,.25)';g.fill();g.beginPath();for(let i=0;i<10;i++){const a=i*Math.PI/5-Math.PI/2,r=i%2?6:14;g.lineTo(2+Math.cos(a)*r,-2+Math.sin(a)*r);}g.closePath();fs(hi,2);
    for(const y of[-30,26])line(-20,y,22,y,'rgba(255,255,255,.4)',2);}
  else if(k==='whistle'){g.rotate(-0.4);g.beginPath();g.moveTo(-40,10);g.quadraticCurveTo(-10,-30,34,-22);g.lineTo(40,-6);g.quadraticCurveTo(-4,-10,-30,24);g.closePath();fs(M(-40,-30,40,24),3);
    for(let i=0;i<4;i++){circ(-14+i*12,-8-i*2.5,2.6);g.fillStyle=OL;g.fill();}rr(32,-26,12,24,4);fs('#e8dcc0',2.2);g.beginPath();g.arc(-34,20,12,0,Math.PI*1.6);g.strokeStyle='#c8322a';g.lineWidth=3;g.stroke();}
  else if(k==='axe'){g.rotate(Math.PI/4);rr(-4,-34,8,86,3);fs(W(),2.4);g.beginPath();g.moveTo(2,-46);g.quadraticCurveTo(34,-44,34,-16);g.quadraticCurveTo(30,-8,2,-14);g.closePath();fs(M(2,-46,34,-10),3);
    line(30,-40,31,-18,'rgba(255,255,255,.6)',2.2);rr(-8,-46,12,34,3);fs(M(-8,-46,4,-12),2.4);}
  else if(k==='rod'){g.rotate(-Math.PI/4);rr(-3,-56,6,110,3);fs(W(),2.2);for(const y of[-30,-6,18])line(-4,y,4,y,col,3.4);circ(9,30,9);fs(M(0,22,18,38),2.4);circ(9,30,3);g.fillStyle=OL;g.fill();
    g.beginPath();g.moveTo(0,-56);g.quadraticCurveTo(40,-50,40,8);g.strokeStyle='#eee';g.lineWidth=1.6;g.stroke();circ(40,14,6);fs('#e8322a',2);rr(37,8,6,3,1);g.fillStyle='#fff';g.fill();}
  g.restore();
  // tier extras: sparkles from Emerald, a vine for Primal
  const star=(x,y,r,c)=>{g.save();g.translate(x,y);g.fillStyle='#fff';g.shadowColor=c;g.shadowBlur=9;g.beginPath();for(let i=0;i<8;i++){const a=i*Math.PI/4,q=i%2?r*0.22:r;g.lineTo(Math.cos(a)*q,Math.sin(a)*q);}g.closePath();g.fill();g.restore();};
  if(t>=5)star(40,-40,6+t*0.6,col);if(t>=6)star(-42,36,5,col);if(t>=8){star(-40,-42,5,col);star(44,38,4,col);}
  if(t===10&&!WREND[key]){g.save();g.lineWidth=5;g.strokeStyle='#0f3313';g.beginPath();g.moveTo(-56,40);g.bezierCurveTo(-20,10,10,60,56,-30);g.stroke();g.lineWidth=2.6;g.strokeStyle='#8dff3a';g.stroke();
    for(const p of[[-36,28],[-6,32],[24,16],[46,-14]]){g.save();g.translate(p[0],p[1]);g.rotate(p[0]*0.05);g.beginPath();g.ellipse(0,-6,4,8,0,0,7);g.fillStyle='#6fdc55';g.fill();g.strokeStyle='#0f3313';g.lineWidth=1.4;g.stroke();g.restore();}g.restore();}
  const url=cv.toDataURL();if(ready)ICON[key]=url;return url;}   // a stand-in drawn before the 3D cut-out exists is not kept

/* ---------- the shop window ---------- */
let shopTab=0,shopKind='sword',shopSel=null;
const tierChip=t=>'<span class="tchip tk'+t+'" style="--tc:'+TIERS[t].u+'">'+TIERS[t].nm+'</span>';
const BOXICON=[];
function boxIcon(i){if(BOXICON[i])return BOXICON[i];const X=BOXES[i],c=X.col,cv=document.createElement('canvas');cv.width=cv.height=128;const g=cv.getContext('2d'),hi=mixc(c,'#ffffff',0.55),lo=mixc(c,'#000000',0.55),OL='#120a04';g.lineJoin='round';
  const halo=g.createRadialGradient(64,68,6,64,68,62);halo.addColorStop(0,rgbaC(c,0.25+i*0.07));halo.addColorStop(1,rgbaC(c,0));g.fillStyle=halo;g.fillRect(0,0,128,128);
  if(i>=3){g.save();g.translate(64,70);g.globalAlpha=0.12+i*0.035;g.fillStyle=c;for(let k=0;k<12;k++){g.rotate(Math.PI/6);g.beginPath();g.moveTo(-4,0);g.lineTo(4,0);g.lineTo(0,-64);g.fill();}g.restore();}
  const body=g.createLinearGradient(0,60,0,110);body.addColorStop(0,c);body.addColorStop(1,lo);const lid=g.createLinearGradient(0,28,0,62);lid.addColorStop(0,hi);lid.addColorStop(1,c);
  if(i===7){for(const G2 of[body,lid]){G2.addColorStop(0.25,'#ff7ad9');G2.addColorStop(0.5,'#7ad9ff');G2.addColorStop(0.75,'#9dff8a');}}
  const P2=(pts,f)=>{g.beginPath();pts.forEach((p,k)=>k?g.lineTo(p[0],p[1]):g.moveTo(p[0],p[1]));g.closePath();g.fillStyle=f;g.fill();g.strokeStyle=OL;g.lineWidth=3.5;g.stroke();};
  P2([[20,62],[108,62],[104,108],[24,108]],body);g.beginPath();g.moveTo(18,62);g.bezierCurveTo(18,22,110,22,110,62);g.closePath();g.fillStyle=lid;g.fill();g.strokeStyle=OL;g.lineWidth=3.5;g.stroke();
  const trim=i>=3?'#fff3c4':i>=2?'#e8eef4':'#5a3a1c';for(const x of[36,88]){g.fillStyle=trim;g.fillRect(x-4,33,8,74);g.strokeStyle=OL;g.lineWidth=2;g.strokeRect(x-4,33,8,74);}
  g.fillStyle=trim;g.fillRect(19,58,90,8);g.strokeStyle=OL;g.lineWidth=2;g.strokeRect(19,58,90,8);
  g.beginPath();g.arc(64,68,10,0,7);g.fillStyle=i>=4?'#ffffff':'#ffd84a';g.shadowColor=c;g.shadowBlur=i>=4?16:0;g.fill();g.shadowBlur=0;g.stroke();g.fillStyle=OL;g.beginPath();g.arc(64,66,3,0,7);g.fill();g.fillRect(62.6,66,2.8,7);
  g.beginPath();g.moveTo(30,40);g.quadraticCurveTo(50,28,74,30);g.strokeStyle='rgba(255,255,255,.6)';g.lineWidth=3;g.stroke();
  const star=(x,y,r)=>{g.save();g.translate(x,y);g.fillStyle='#fff';g.shadowColor=c;g.shadowBlur=9;g.beginPath();for(let k=0;k<8;k++){const a=k*Math.PI/4,q=k%2?r*0.22:r;g.lineTo(Math.cos(a)*q,Math.sin(a)*q);}g.closePath();g.fill();g.restore();};
  if(i>=4)star(104,28,9);if(i>=5)star(22,36,6);if(i>=6){star(112,84,6);star(64,14,5);}if(i>=7){star(16,90,6);star(92,12,4);}
  return BOXICON[i]=cv.toDataURL();}
const pct=p=>p>=1?(+p.toFixed(1))+'%':p+'%';
function shopRender(enter){const L=eqListEl;eqListEl.classList.toggle('enter',!!enter);
  eqStatsEl.innerHTML=['weapon','axe','rod'].map(s=>{const it=eqItem(s);return'<button class="ld" data-slot="'+s+'" style="--tc:'+(it?(it.basic?'#a99a84':TIERS[it.tier].u):'#3a5a40')+'"><small>'+(s==='rod'?'FISHING ROD':s.toUpperCase())+'</small>'+
    (it?'<img src="'+itemImg(it)+'" alt=""><b>'+itemName(it)+'</b><i>'+itemStat(it)+'</i>':'<b class="empty">Empty</b><i>open a box</i>')+'</button>';}).join('');
  document.getElementById('eqTabs').innerHTML=[['Stats','#ff9d2e'],['Weapons','#5ecbff'],['Utility','#c77dff']].map((T,i)=>'<button data-tab="'+i+'" aria-selected="'+(shopTab===i)+'" style="--bc:'+T[1]+'">'+T[0]+'</button>').join('');
  let h='';
  if(shopTab===0){h+='<p class="shNote">Permanent boosts. Each step adds ×0.01 and costs more than the one before.</p>';
    for(const S of STATS){const l=SHOP.up[S.k]|0,full=l>=S.max,c=full?0:statCost(S,l);
      h+='<div class="stc" style="--bc:'+S.col+'"><div class="stI">'+S.ic+'</div><div class="stM"><h4>'+S.nm+' <b>×'+(1+l/100).toFixed(2)+'</b></h4><p>'+S.d+'</p><div class="stBar"><u style="width:'+(l/S.max*100).toFixed(1)+'%"></u></div><small>Level '+l+' / '+S.max+' · max ×'+(1+S.max/100).toFixed(2)+'</small></div>'+
        (full?'<div class="stB"><span class="stMax">MAX</span></div>':'<div class="stB"><button class="sb'+(coins<c?' no':'')+'" data-k="'+S.k+'" data-n="1"><b>+0.01</b><span>'+COIN+c.toLocaleString()+'</span></button><button class="sb ten" data-k="'+S.k+'" data-n="10">Buy up to 10</button></div>')+'</div>';}}
  else if(shopTab===1){
    h+='<div class="kchips">'+KINDS5.map(k=>'<button data-kind="'+k+'" aria-selected="'+(shopKind===k)+'"><img src="'+itemIcon(k,6)+'" alt="">'+WT[k].nm+'</button>').join('')+'<button data-kind="gear" aria-selected="'+(shopKind==='gear')+'" class="gearChip">My gear <i>'+SHOP.items.length+'</i></button></div>';
    if(shopKind!=='gear'){const k=shopKind;
      h+='<div class="kHero"><div class="kShow">'+[2,5,8,9,10].map((t,j)=>'<img style="--d:'+j+'" src="'+itemIcon(k,t)+'" alt="'+TIERS[t].nm+'">').join('')+'</div><h3>'+WT[k].nm.toUpperCase()+' BOXES</h3><p>'+KDESC[k]+' · 11 tiers, Bronze to Primal · 3 of the same tier merge into the next</p></div><div class="bxGrid">';
      BOXES.forEach((X,i)=>{const L=bxLeft(i),tot=L.n1+L.n2,dbl=!L.n1&&tot>0,unit=X.cost*(dbl?2:1),n10=Math.min(10,tot),c10=tot?bxCost(i,n10):0,clock=L.t?' · ⟳ <u data-rs="'+i+'">'+mmss(L.t-Date.now())+'</u>':'';
        h+='<div class="bx'+(tot?'':' out')+'" style="--bc:'+X.col+'"><div class="bxH"><img src="'+boxIcon(i)+'" alt=""><div><h4>'+X.nm+' Box</h4><span class="bxP">'+COIN+unit.toLocaleString()+(dbl?' <em>2×</em>':'')+'</span></div></div>'+
        '<div class="bxS '+(tot?dbl?'dbl':'ok':'out')+'">'+(tot?dbl?'Double price · '+L.n2+' / '+STK2[i]+' left':'In stock · '+L.n1+' / '+STK[i]:'SOLD OUT')+clock+'</div>'+
        '<div class="odds">'+X.p.map((p,t)=>p?'<span class="tk'+t+'" style="--tc:'+TIERS[t].u+'">'+TIERS[t].nm+'<b>'+pct(p)+'</b></span>':'').join('')+'</div>'+
        '<div class="bxB"><button class="bo'+(!tot||coins<unit?' no':'')+'" data-box="'+i+'" data-n="1">'+(tot?'OPEN':'SOLD OUT')+'</button><button class="bo ten'+(!tot||coins<c10?' no':'')+'" data-box="'+i+'" data-n="10">×'+(n10||10)+'<small>'+(tot?COIN+c10.toLocaleString():'—')+'</small></button></div></div>';});
      h+='</div>';}
    else{const items=SHOP.items.slice().sort((a,b)=>b.tier-a.tier||a.t.localeCompare(b.t));
      if(!items.length)h+='<div class="noItems">No equipment yet. Open a box to get some!</div>';
      else{const sel=itemById(shopSel);
        if(sel){const w=WT[sel.t],cnt=SHOP.items.filter(x=>x.t===sel.t&&x.tier===sel.tier&&!x.basic).length,on=SHOP.load[w.slot]===sel.id;
          h+='<div class="detail" style="--tc:'+(sel.basic?'#a99a84':TIERS[sel.tier].u)+'"><img src="'+itemImg(sel)+'" alt=""><div><h4>'+itemName(sel)+'</h4>'+(sel.basic?'<span class="tchip" style="--tc:#a99a84">Basic</span>':tierChip(sel.tier))+'<p class="st">'+itemStat(sel)+'</p><p>'+w.desc+'</p>'+(sel.basic?'':skListHTML(sel.tier))+'</div><div class="dBtns">'+
            '<button class="act eqb" data-id="'+sel.id+'">'+(on?'Unequip':'Equip')+'</button>'+(sel.tier<10&&!sel.basic?'<button class="act mrg" data-t="'+sel.t+'" data-tier="'+sel.tier+'"'+(cnt<3?' disabled':'')+'>Merge 3 → '+TIERS[sel.tier+1].nm+' <small>('+Math.min(cnt,3)+'/3)</small></button>':'')+'</div></div>';}
        h+='<div class="igrid">'+items.map(it=>{const on=SHOP.load[WT[it.t].slot]===it.id;return'<button class="icard'+(on?' on':'')+(shopSel===it.id?' sel':'')+(it.basic?'':' k'+it.tier)+'" data-id="'+it.id+'" style="--tc:'+(it.basic?'#a99a84':TIERS[it.tier].u)+'"><img src="'+itemImg(it)+'" alt=""><b>'+WT[it.t].nm+'</b><i>'+(it.basic?'Basic':TIERS[it.tier].nm)+'</i>'+(on?'<em>E</em>':'')+'</button>';}).join('')+'</div>';}}}
  else{const l=SHOP.scope|0,full=l>=10,c=full?0:scopeCost(l);
    h+='<p class="shNote">Gear that helps out in the wild. Hold <b>C</b> (or the 🔭 button) to zoom in; let go to zoom back out.</p>';
    h+='<div class="stc" style="--bc:#7dd0ff"><div class="stI">🔭</div><div class="stM"><h4>Telescope <b>×'+SCOPE_Z[l]+'</b></h4><p>'+(l?'See further, through the haze. Spot rare glints above the trees from a lookout hill.':'Without one you can only squint (×1.6). Buy it to see far across the jungle.')+'</p><div class="stBar"><u style="width:'+(l*10)+'%"></u></div><small>Level '+l+' / 10 · '+(full?'max zoom':'next ×'+SCOPE_Z[l+1])+'</small></div>'+
      (full?'<div class="stB"><span class="stMax">MAX</span></div>':'<div class="stB"><button class="sb'+(coins<c?' no':'')+'" data-scope="1"><b>'+(l?'Upgrade':'Buy')+'</b><span>'+COIN+c.toLocaleString()+'</span></button></div>')+'</div>';
    GELS.forEach((G,i)=>{const n=SHOP.gel[i]|0,sel=(SHOP.gsel|0)===i&&n>0;
      h+='<div class="stc gelc'+(sel?' sel':'')+'" style="--bc:'+G.c+'" data-gsel="'+i+'"><div class="stI"><img src="'+gelIcon(i)+'" alt=""></div><div class="stM"><h4>'+G.nm+' <b>'+n+' owned</b></h4><p>Eat it: +'+G.reg+' health a second and attack ×'+G.atk+' for '+G.dur+' seconds.</p><small>'+(sel?'Ready on the gel button · key H':n?'Tap to make it the one you eat':'One use each')+'</small></div>'+
        '<div class="stB"><button class="sb'+(coins<G.cost?' no':'')+'" data-gel="'+i+'" data-n="1"><b>Buy 1</b><span>'+COIN+G.cost.toLocaleString()+'</span></button><button class="sb ten'+(coins<G.cost*5?' no':'')+'" data-gel="'+i+'" data-n="5">×5</button></div></div>';});}
  L.innerHTML=h;}
eqStatsEl.addEventListener('click',e=>{const b=e.target.closest('.ld');if(!b)return;const it=eqItem(b.dataset.slot);shopTab=1;shopKind='gear';shopSel=it?it.id:null;sfx('ui');shopRender(true);});
eqListEl.addEventListener('click',e=>{const t=e.target;let b;
  if((b=t.closest('[data-scope]')))scopeBuy();else if((b=t.closest('[data-gel]')))gelBuy(+b.dataset.gel,+b.dataset.n);
  else if((b=t.closest('.sb')))statBuy(b.dataset.k,+b.dataset.n);
  else if((b=t.closest('.bo')))doOpen(shopKind,+b.dataset.box,+b.dataset.n);
  else if((b=t.closest('[data-gsel]'))){const i=+b.dataset.gsel;if(SHOP.gel[i]>0){SHOP.gsel=i;gelHud();eqRender();saveGame();}}
  else if((b=t.closest('.kchips button'))){shopKind=b.dataset.kind;sfx('ui');shopRender(true);eqListEl.scrollTop=0;}
  else if((b=t.closest('.icard'))){shopSel=+b.dataset.id===shopSel?null:+b.dataset.id;sfx('ui');shopRender();}
  else if((b=t.closest('.eqb')))equipItem(+b.dataset.id);
  else if((b=t.closest('.mrg'))&&!b.disabled)mergeItems(b.dataset.t,+b.dataset.tier);});
document.getElementById('eqTabs').addEventListener('click',e=>{const t=e.target.closest('button');if(!t)return;shopTab=+t.dataset.tab;sfx('ui');shopRender(true);eqListEl.scrollTop=0;});

/* ---------- the pull: the totem shakes, cracks open in the colour of the best tier, and the cards flip ---------- */
const pfEl=document.getElementById('pullFx'),pfCards=document.getElementById('pfCards'),pfBtn=document.getElementById('pfBtn');let pfBusy=false,pfTimers=[],pfStage=0;
function pfAt(ms,fn){pfTimers.push(setTimeout(fn,ms));}
// the chest itself: a layered drawing with a lid that really swings open (grade decides metal, gems, runes, crown, stars)
function chestHTML(b){const X=BOXES[b]||BOXES[0],c=X.col,hi=mixc(c,'#ffffff',0.55),lo=mixc(c,'#000000',0.5),lo2=mixc(c,'#000000',0.72),u='cg'+b,OL='#170b03';
  const T=b>=3?['#fff6c8','#ffcf3a','#a86a08']:b===2?['#ffffff','#c8d2dc','#5a6672']:b===1?['#d8dde2','#8a939c','#3e464e']:['#c89a5a','#7a4a22','#3a2008'];
  const defs='<defs><linearGradient id="'+u+'b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="'+c+'"/><stop offset=".55" stop-color="'+lo+'"/><stop offset="1" stop-color="'+lo2+'"/></linearGradient>'+
    '<linearGradient id="'+u+'l" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="'+hi+'"/><stop offset=".6" stop-color="'+c+'"/><stop offset="1" stop-color="'+lo+'"/></linearGradient>'+
    '<linearGradient id="'+u+'t" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="'+T[0]+'"/><stop offset=".5" stop-color="'+T[1]+'"/><stop offset="1" stop-color="'+T[2]+'"/></linearGradient>'+
    '<radialGradient id="'+u+'g" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="#fff"/><stop offset=".4" stop-color="'+(b>=3?c:'#ffd84a')+'"/><stop offset="1" stop-color="'+lo+'"/></radialGradient></defs>';
  const st=' stroke="'+OL+'" stroke-width="6" stroke-linejoin="round"',riv=(x,y)=>'<circle cx="'+x+'" cy="'+y+'" r="5" fill="'+T[0]+'" stroke="'+OL+'" stroke-width="2.5"/>';
  let body='<svg class="chBody" viewBox="0 0 300 176">'+defs+'<path d="M22 10H278L266 154Q265 168 252 168H48Q35 168 34 154Z" fill="url(#'+u+'b)"'+st+'/>'+
    '<path d="M30 62H270M33 112H267" stroke="rgba(0,0,0,.28)" stroke-width="4"/><path d="M40 26H96L88 150H50Z" fill="#fff" opacity=".13"/>';
  if(b>=5)body+='<g class="chRune" fill="none" stroke="'+hi+'" stroke-width="5" stroke-linecap="round"><path d="M100 60l10 14-10 14M112 120l-8 12h16zM196 58l-10 16h20zM190 118l8 8-8 8 8 8"/></g>';
  for(const x of[58,216])body+='<rect x="'+x+'" y="8" width="26" height="160" fill="url(#'+u+'t)"'+st.replace('"6"','"4.5"')+'/>'+riv(x+13,40)+riv(x+13,90)+riv(x+13,140);
  body+='<rect x="14" y="2" width="272" height="24" rx="7" fill="url(#'+u+'t)"'+st.replace('"6"','"5"')+'/>'+
    '<path d="M120 14H180V64Q180 92 150 102Q120 92 120 64Z" fill="url(#'+u+'t)"'+st.replace('"6"','"5"')+'/><circle class="chGem" cx="150" cy="52" r="17" fill="url(#'+u+'g)" stroke="'+OL+'" stroke-width="4"/><path d="M150 46a5 5 0 1 1 .1 0M147 50h6l2 12h-10z" fill="'+OL+'"/>'+
    '<path d="M36 150l14 16H38Q35 162 34.500 154zM264 150l-14 16h12q3-4 3.500-12z" fill="url(#'+u+'t)" stroke="'+OL+'" stroke-width="3"/></svg>';
  let lid='<svg class="chLidS" viewBox="0 0 300 124">'+defs.replace(/id="cg\d+/g,m=>m+'x').replace(/x([blgt])"/g,'x$1"')+'<path d="M16 120V74Q16 8 150 8Q284 8 284 74V120Z" fill="url(#'+u+'xl)"'+st+'/>'+
    '<path d="M34 78Q40 30 120 22" fill="none" stroke="#fff" stroke-width="9" stroke-linecap="round" opacity=".5"/><path d="M22 70Q150 40 278 70" fill="none" stroke="rgba(0,0,0,.22)" stroke-width="4"/>';
  for(const x of[58,216])lid+='<path d="M'+x+' 120V'+(x<150?44:44)+'Q'+(x+13)+' 30 '+(x+26)+' '+(x<150?30:44)+'V120Z" fill="url(#'+u+'xt)"'+st.replace('"6"','"4.5"')+'/>'+riv(x+13,70);
  lid+='<rect x="10" y="100" width="280" height="22" rx="7" fill="url(#'+u+'xt)"'+st.replace('"6"','"5"')+'/>';
  if(b>=3)for(const x of[110,150,190])lid+='<circle class="chGem" cx="'+x+'" cy="'+(x===150?52:60)+'" r="'+(x===150?13:9)+'" fill="url(#'+u+'xg)" stroke="'+OL+'" stroke-width="3.5"/>';
  if(b===6)lid+='<path d="M112 30l10-26 14 18 14-24 14 24 14-18 10 26z" fill="url(#'+u+'xt)" stroke="'+OL+'" stroke-width="4" stroke-linejoin="round"/>';
  if(b===7)for(const p of[[40,60],[90,34],[240,50],[200,30],[262,86]])lid+='<path transform="translate('+p[0]+' '+p[1]+')" d="M0-9l2.500 6.500 6.500 2.500-6.500 2.500-2.500 6.500-2.500-6.500-6.500-2.500 6.500-2.500z" fill="#fff"/>';
  lid+='</svg>';
  let sp='';for(let k=0;k<(b>=4?10:5);k++)sp+='<i class="chStar" style="left:'+(Math.random()*110-5).toFixed(0)+'%;top:'+(Math.random()*90-10).toFixed(0)+'%;--dl:-'+(Math.random()*2).toFixed(2)+'s;--s:'+(10+Math.random()*16).toFixed(0)+'px">✦</i>';
  return '<div class="chShadow"></div><div class="chBeam"></div><div class="chBack" style="background:'+lo2+'"></div><div class="chLight"></div><div class="chLid">'+lid+'</div>'+body+sp;}
let pfBestTxt='',pfRes=[],pfIdx=0,pfB=0;const pfSpot=document.getElementById('pfSpot'),pfChest=document.getElementById('pfChest');
const cardHTML=(r,i)=>'<div class="back"></div><div class="front"><div class="beam"></div><img src="'+itemIcon(r.t,r.tier)+'" alt=""><b>'+WT[r.t].nm+'</b>'+tierChip(r.tier)+(r.isNew?'<em>NEW</em>':'')+'</div>';
function pfSparks(el,n,col,cls){const R=Math.random,C=['#ff3b5c','#ff9a2e','#ffe45c','#7dff5a','#3ae0d8','#5e8cff','#c77dff','#ff5ad0'];let h='';
  for(let i=0;i<n;i++){const lf=i%5===0;h+='<i class="'+(cls||'')+(lf?' lf':'')+'" style="--a:'+(R()*360|0)+'deg;--d:'+(14+R()*44).toFixed(0)+'vmin;--r:'+((R()-0.5)*1400|0)+'deg;--s:'+(7+R()*12).toFixed(0)+'px;--t:'+(0.7+R()*0.9).toFixed(2)+'s;--c:'+(col&&i%2?col:C[i%8])+'">'+(lf?'🍃':'')+'</i>';}el.innerHTML=h;}
function pullShow(res,b){pfBusy=true;pfStage=1;pfRes=res;pfIdx=0;pfB=BOXES[b]?b:0;const best=res.reduce((m,r)=>Math.max(m,r.tier),0),bc=best>=4?TIERS[best].c:'#ffe9a8',R=Math.random,X=BOXES[b]||BOXES[0];
  pfEl.style.setProperty('--pc',bc);pfEl.style.setProperty('--bc',X.col);pfEl.className='on stage1'+(best>=9?' special':'')+(b===7?' cosmic':'');pfBtn.textContent='Skip';pfSpot.innerHTML='';pfSpot.className='';
  pfChest.className='pfChest';pfChest.innerHTML=chestHTML(BOXES[b]?b:0);
  document.getElementById('pfTitle').textContent=X.nm.toUpperCase()+' '+WT[res[0].t].nm.toUpperCase()+' BOX'+(res.length>1?' ×'+res.length:'');pfBestTxt=TIERS[best].nm.toUpperCase()+' '+WT[res[0].t].nm.toUpperCase()+'!';
  let h='';for(let i=0;i<18;i++)h+='<i style="left:'+(R()*100).toFixed(1)+'%;--s:'+(3+R()*5).toFixed(1)+'px;--t:'+(4+R()*5).toFixed(1)+'s;--dl:-'+(R()*8).toFixed(1)+'s;--dx:'+((R()-0.5)*160|0)+'px"></i>';
  for(let i=0;i<10;i++)h+='<i class="lf" style="left:'+(R()*100).toFixed(1)+'%;--t:'+(5+R()*5).toFixed(1)+'s;--dl:-'+(R()*9).toFixed(1)+'s;--dx:'+((R()-0.5)*260|0)+'px">'+(i%3?'🍃':'🍂')+'</i>';document.getElementById('pfFlies').innerHTML=h;
  document.getElementById('pfBurst').innerHTML='';pfCards.classList.toggle('ten',res.length>1);pfCards.classList.toggle('one',res.length===1);
  pfCards.innerHTML=res.map((r,i)=>'<div class="pfCard wait t'+r.tier+'" style="--tc:'+TIERS[r.tier].u+';--i:'+i+'">'+cardHTML(r,i)+'</div>').join('');
  sfx('rumble',best);let t0=1700;pfAt(550,()=>pfChest.classList.add('rattle'));
  if(best===9){pfAt(1100,()=>{pfEl.classList.add('void');sfx('voidhit');});t0=3600;}
  if(best===10){pfAt(1100,()=>{pfEl.classList.add('primal');sfx('roar');});t0=3800;}
  pfAt(t0,()=>pfOpen());}
// the lid flies open, light pours out, then the weapons come out one at a time
function pfOpen(){pfStage=2;pfEl.classList.remove('stage1','void','primal');pfEl.classList.add('stage2');pfChest.classList.remove('rattle');pfChest.classList.add('open');sfx('crack');pfSparks(document.getElementById('pfBurst'),50);
  pfAt(650,pfNext);}
// each weapon is stamped down in turn: a card slams onto the stage, the ground jolts, then it snaps into its slot (about 0.8 s apiece)
function pfNext(){if(pfStage!==2)return;const i=pfIdx,r=pfRes[i];if(!r){pfDone();return;}pfEl.classList.add('tray');const T=TIERS[r.tier],big=r.tier>=4,huge=r.tier>=6,many=pfRes.length>1;
  pfSpot.className='';void pfSpot.offsetWidth;pfSpot.style.transform='';pfSpot.style.setProperty('--tc',T.u);
  pfSpot.innerHTML='<div class="spRays"></div><div class="spRing"></div><div class="spRing r2"></div><div class="spBurst"></div><div class="pfCard spCard flip quick t'+r.tier+'" style="--tc:'+T.u+';--i:0">'+cardHTML(r,0)+'</div><div class="spName">'+T.nm.toUpperCase()+(r.isNew?' · NEW!':'')+'</div>';
  pfSpot.className='stamp t'+r.tier+(big?' big':'')+(huge?' huge':'');pfChest.classList.remove('spit');void pfChest.offsetWidth;pfChest.classList.add('spit');sfx('swing');
  pfAt(170,()=>{pfSpot.classList.add('hit');sfx('fell');sfx('reveal',r.tier);pfSparks(pfSpot.querySelector('.spBurst'),big?30:14,T.c,'sp');pfEl.classList.remove('thud','quake');void pfEl.offsetWidth;pfEl.classList.add(huge?'quake':'thud');});
  pfAt(170+(many?440:1500)+(many?(huge?350:big?120:0):r.tier*90),()=>{const slot=pfCards.children[i],a=pfSpot.querySelector('.spCard').getBoundingClientRect(),q=slot.getBoundingClientRect();
    pfSpot.classList.add('stow');pfSpot.style.transform='translate('+((q.left+q.width/2)-(a.left+a.width/2)).toFixed(0)+'px,'+((q.top+q.height/2)-(a.top+a.height/2)).toFixed(0)+'px) scale('+(q.width/a.width).toFixed(3)+')';
    pfAt(170,()=>{slot.classList.remove('wait');slot.classList.add('flip','quick','land');sfx('tap');pfIdx++;pfNext();});});}
function pfDone(){pfStage=3;pfSpot.className='';pfSpot.innerHTML='';pfSpot.style.transform='';document.getElementById('pfTitle').textContent=pfBestTxt;pfEl.classList.add('done');pfBtn.textContent='Continue';}
pfBtn.addEventListener('click',()=>{if(pfStage===3){pfEl.className='';pfBusy=false;pfStage=0;shopRender();return;}
  for(const t of pfTimers)clearTimeout(t);pfTimers=[];pfEl.classList.remove('stage1','void','primal');pfEl.classList.add('stage2');pfChest.classList.remove('rattle');pfChest.classList.add('open');for(const c of pfCards.children){c.classList.remove('wait');c.classList.add('flip','quick');}pfDone();});

/* ---------- combat with shop weapons, venom, tome blasts, the pet ---------- */
function wpnVis(){const w=held<0&&hbSel===0?eqItem('weapon'):null;return w?(WT[w.t].vis||'sword'):null;}
const NOVAS=[];
function shopAttack(){const it=eqItem('weapon'),fx=Math.sin(P.face),fz=Math.cos(P.face),mul=1+ST.atk/100;
  if(!it){setCd(0.7);startAnim('stab',()=>meleeHit(3*mul,3.6));return;}
  const w=WT[it.t],m=tmul(it),dmg=w.dmg*m*mul;setCd(w.cd);
  if(w.kind==='melee'){const reach=w.reach+it.tier*0.25,col=it.basic?'#ffffff':TIERS[it.tier].c;startAnim(it.t==='dagger'?'stab':it.t==='spear'?'thrust':'slash',()=>{meleeHit(dmg,reach);slashAdd(reach,col);});}
  else if(w.kind==='nova'){sfx('staff');P.swing=P.swingT=0.45;NOVAS.push({x:P.x,y:P.y+0.5,z:P.z,t:0,r:w.radius,c:TIERS[it.tier].c});for(const A of ANIMALS){if(!A.on||A.deadT)continue;if(Math.hypot(A.x-P.x,A.z-P.z)<w.radius+ASTAT[A.t].r)hitAnimal(A,dmg);}}
  else{sfx(w.vis==='bow'?'bow':'staff');P.swing=P.swingT=0.4;let best=null,bd=1e9;
    for(const A of ANIMALS){if(!A.on||A.deadT)continue;const dx=A.x-P.x,dz=A.z-P.z,d=Math.hypot(dx,dz);if(d>w.range+it.tier*4||d<0.5||(dx*fx+dz*fz)/d<0.75)continue;if(d<bd){bd=d;best=A;}}
    shots.push({x:P.x+fx,y:P.y+3.6*AV,z:P.z+fz,vx:fx,vy:0,vz:fz,A:best,life:1.2,dmg,aoe:w.aoe?w.aoe+it.tier*0.6:0,sp:w.sp,kind:w.vis,ti:it.tier,venom:w.poison?1.5*m:0});}}
function meleeHit(dmg,reach){const fx=Math.sin(P.face),fz=Math.cos(P.face);for(const A of ANIMALS){if(!A.on||A.deadT)continue;const dx=A.x-P.x,dz=A.z-P.z,d=Math.hypot(dx,dz);if(d>reach+ASTAT[A.t].r||Math.abs(A.y-P.y)>7)continue;if(d>1.5&&(dx*fx+dz*fz)/d<0.3)continue;hitAnimal(A,dmg);}}
let petM=null,petT=null,petPh=0,petHitT=0;const petP={x:0,z:0,face:0};
function petType(){let best=null;for(const a of PEN.list)if(!best||SPECIES[a.sp].rar>SPECIES[best.sp].rar)best=a;return best?best.type:'boar';}
let unlT=0;
function shopUpdate(dt,t){unlT+=dt;if(unlT>2){unlT=0;checkUnlocks();}
  for(const A of ANIMALS){if(!A.venom||A.deadT)continue;A.venom.t-=dt;if(A.hp===undefined)A.hp=ASTAT[A.t].hp;A.hp-=A.venom.dps*dt;if(A.hp<=0){A.hp=0.01;hitAnimal(A,1);}if(A.venom.t<=0)A.venom=null;}
  slashUpdate(dt);
  for(let i=NOVAS.length-1;i>=0;i--){NOVAS[i].t+=dt;if(NOVAS[i].t>0.6)NOVAS.splice(i,1);}
  // pet
  const pit=SHOP.petOff?null:eqItem('pet'),want=pit&&!P.dead&&!fp?petType():null;
  if(want!==petT){if(petM){scene.remove(petM.g);freeModel(petM);}petM=null;petT=want;if(want){petM=BUILD[want]();petM.g.scale.setScalar(Math.min(1,PSC[want]*1.1));scene.add(petM.g);petP.x=P.x-3;petP.z=P.z-3;}}
  if(!petM)return;let tx=P.x-Math.sin(P.face+0.9)*5,tz=P.z-Math.cos(P.face+0.9)*5,tgt=null,bd=30;
  for(const A of ANIMALS){if(!A.on||A.deadT)continue;const d=Math.hypot(A.x-P.x,A.z-P.z);if(d<bd&&(A.state==='chase'||A.state==='wind'||A.state==='strike'||A===foe)){bd=d;tgt=A;}}
  if(tgt){tx=tgt.x;tz=tgt.z;}const dx=tx-petP.x,dz=tz-petP.z,d=Math.hypot(dx,dz);let sp=0;
  if(d>(tgt?2.5+ASTAT[tgt.t].r:1.5)){sp=Math.min(d*3,tgt?34:Math.max(18,d*2));petP.face=Math.atan2(dx,dz);petP.x+=dx/d*sp*dt;petP.z+=dz/d*sp*dt;}
  if(d>120){petP.x=P.x-3;petP.z=P.z-3;}
  if(tgt&&d<3.5+ASTAT[tgt.t].r){petHitT-=dt;if(petHitT<=0){petHitT=0.5;hitAnimal(tgt,WT.whistle.dps*TMUL[pit.tier]*0.5);}}
  petPh+=sp*dt*0.35;const M=petM,gy=Math.max(getHeight(petP.x,petP.z),WATER-0.5);
  if(M.o){poseQuad(M,petPh,Math.min(1,sp/14),t);poseExtra(M,petPh,Math.min(1,sp/14),t,sp>16,dt);}else if(M.snake){for(let i=0;i<M.segs.length;i++){M.segs[i].position.set(Math.sin(petPh*2-i*0.6)*0.4,0.26,-i*0.46);M.segs[i].scale.set(0.3,0.26,0.52);}}else M.tail.rotation[M.vert?'x':'y']=Math.sin(t*3)*0.3;
  M.g.position.set(petP.x,gy+0.2,petP.z);M.g.rotation.set(0,petP.face,0);}
// the tome's blast ring, drawn with the felling effects
function novaDraw(p){for(const n of NOVAS){const u=n.t/0.6,c=parseInt(n.c.slice(1),16);p('aura',n.x,n.y,n.z,n.r*2*(0.3+u*0.9),1,4,c);p('aura',n.x,n.y+2,n.z,n.r*(1-u)*1.2,n.r*(1-u)*1.2,1,c);}}

/* ---------- the Totem Shrine in the zoo plaza opens the shop too ---------- */
function shrineAction(){if(!BASE.built||Math.hypot(P.x-BASE.shop.x,P.z-BASE.shop.z)>7)return null;return{key:'shrine',html:'Open the Shop<small>upgrade your stats and open weapon boxes</small>',col:'#ffcf5a',fn:()=>toggleEq(true)};}

/* =====================================================================
   WEAPON SKILLS
   The tool in your hand decides what you can cast. Every tier has its own set:
     Skill 1 (B)  Platinum and up      a quick trick
     Skill 2 (T)  Emerald and up       a bigger area move
     Skill 3 (F)  Obsidian to Void     a set piece
     Ultimate (P) Primal only
   Effects are drawn with the relic shader on their own layer and rebuilt every frame while anything is playing.
   ===================================================================== */
const SKFX=relicLayer(1800),SKL=[];let skShown=false;
const skE=(dur,fn,delay)=>SKL.push({t:-(delay||0),dur,fn});
const SR=SKFX.put,ease=u=>1-(1-u)*(1-u),gY=(x,z)=>Math.max(getHeight(x,z),0.2);
const _hx=new THREE.Color(),HX=(h,l)=>_hx.setHSL(((h%1)+1)%1,1,l||0.6).getHex();
function skTick(dt){if(skFa>0){skFa=Math.max(0,skFa-skFk*dt);skFl.style.opacity=skFa.toFixed(3);}
  if(!SKL.length){if(skShown){SKFX.begin();SKFX.end();skShown=false;}return;}
  SKFX.begin();for(let i=SKL.length-1;i>=0;i--){const e=SKL[i];e.t+=dt;if(e.t<0)continue;if(e.t>=e.dur){e.fn(1,e.dur,dt,true);SKL.splice(i,1);continue;}e.fn(e.t/e.dur,e.t,dt,false);}SKFX.end();skShown=true;}
const skFl=document.getElementById('skFlash');
let skFa=0,skFk=1;   // the screen flash fades on the game clock, so it never outlasts the effect it belongs to
function skFlash(col,op,ms){skFl.style.background=col;skFa=op;skFk=op/(ms/1000);skFl.style.opacity=op;}
const skStun=(A,o)=>{if(o&&o.stun)A.stun=Math.max(A.stun||0,o.stun);};
const skHit=(x,z,r,dmg,o)=>{for(const A of ANIMALS){if(!A.on||A.deadT)continue;if(Math.hypot(A.x-x,A.z-z)>r+ASTAT[A.t].r)continue;skStun(A,o);hitAnimal(A,dmg);}};
const skLine=(x,z,fx,fz,len,w,dmg,o)=>{for(const A of ANIMALS){if(!A.on||A.deadT)continue;const dx=A.x-x,dz=A.z-z,al=dx*fx+dz*fz;if(al<-2||al>len||Math.abs(dx*fz-dz*fx)>w+ASTAT[A.t].r)continue;skStun(A,o);hitAnimal(A,dmg);}};
const skCone=(x,z,fx,fz,len,cs,dmg)=>{for(const A of ANIMALS){if(!A.on||A.deadT)continue;const dx=A.x-x,dz=A.z-z,d=Math.hypot(dx,dz);if(d>len+ASTAT[A.t].r||(d>3&&(dx*fx+dz*fz)/d<cs))continue;hitAnimal(A,dmg);}};
const skPull=(x,z,r,sp,dt)=>{for(const A of ANIMALS){if(!A.on||A.deadT)continue;const dx=x-A.x,dz=z-A.z,d=Math.hypot(dx,dz);if(d>r||d<2)continue;const s=Math.min(d-1.5,sp*dt),nx=A.x+dx/d*s,nz=A.z+dz/d*s;if(okA(A,nx,nz)){A.x=nx;A.z=nz;}A.stun=Math.max(A.stun||0,0.25);}};
const shake=v=>{camShake=Math.max(camShake,v);};
const fxRing=(x,y,z,r0,r1,dur,c,c2,int,delay)=>skE(dur,u=>SR(25,x,y,z,2*(r0+(r1-r0)*ease(u)),0,c,c2,0,0,0,int||1,1-u*u),delay);
const fxFlare=(x,y,z,s,dur,c,c2,delay)=>skE(dur,u=>{const k=s*(0.6+0.6*ease(u));SR(7,x,y,z,k,k,c,c2,0,0,0,1,1-u);},delay);
const fxSparks=(x,y,z,n,rad,h,dur,c,c2,delay)=>{const id=Math.random()*80;skE(dur,u=>{for(let i=0;i<n;i++)SR(2,x,y,z,1,1,c,c2,rad,h,0.9/dur,1,Math.min(1,(1-u)*2),id+i*1.37);},delay);};

const SK_B={
 3:{nm:'Sky Dash',d:'Dash forward through everything in the way',go(c){const C=0x22bfff,W=0xffffff,done=new Set();P.inv=Math.max(P.inv,0.4);sfx('swing');
   skE(0.2,(u,t,dt)=>{tryMove(c.fx*170*dt,c.fz*170*dt,false);P.hvx=P.hvz=0;for(const A of ANIMALS){if(!A.on||A.deadT||done.has(A))continue;if(Math.hypot(A.x-P.x,A.z-P.z)<5+ASTAT[A.t].r){done.add(A);hitAnimal(A,c.dmg*1.5);}}
     const L=Math.hypot(P.x-c.x,P.z-c.z);SR(14,c.x,c.y+2.2,c.z,3.4,L+0.1,C,W,c.yaw,0,9,1,1);SR(7,P.x,P.y+2.4,P.z,8,8,C,W,0,0,0,1,1);});
   skE(0.45,u=>{const L=Math.hypot(P.x-c.x,P.z-c.z);SR(14,c.x,c.y+2.2,c.z,3.4*(1-u),L+0.1,C,W,c.yaw,0,9,1,1-u);},0.2);
   fxRing(c.x,c.y+0.4,c.z,1,7,0.4,C,W,1);fxSparks(c.x,c.y+0.5,c.z,10,3,5,0.6,C,W);}},
 4:{nm:'Shard Fan',d:'Five diamond lances fan out ahead',go(c){const C=0x2a5cff,D=0x9cc8ff,W=0xffffff;sfx('bow');shake(0.2);
   for(let i=-2;i<=2;i++){const a=c.yaw+i*0.17;skE(0.5,u=>{const L=30*Math.min(1,u*3.2),f=u<0.3?1:1-(u-0.3)/0.7;SR(14,c.x,c.y+2.6,c.z,2.3-Math.abs(i)*0.25,L+0.1,C,W,a,0.02,12,1,f);SR(7,c.x+Math.sin(a)*L,c.y+2.6,c.z+Math.cos(a)*L,5.5,5.5,D,W,0,0,0,1,f);});}
   skE(0.1,(u,t,dt,last)=>{if(last)skCone(c.x,c.z,c.fx,c.fz,30,0.86,c.dmg*1.8);});fxSparks(c.x+c.fx*14,c.y+2,c.z+c.fz*14,12,10,4,0.7,D,W);}},
 5:{nm:'Verdant Mend',d:'Heal 30% of your health over 3 seconds',go(c){const C=0x10f060,D=0xb8ffd0,heal=ST.hp*0.3;sfx('pick',3);
   skE(3,(u,t,dt)=>{if(!P.dead)P.hp=Math.min(ST.hp,P.hp+heal*dt/3);const f=Math.min(1,u*8)*Math.min(1,(1-u)*4),y=gY(P.x,P.z);SR(20,P.x,y+0.35,P.z,13,0,C,D,0.8,0,3,1,f);SR(11,P.x,y,P.z,5.5,9,C,D,9,5,2,1,f);SR(0,P.x,y+3,P.z,11,11,C,D,0,0,0,0.5,f);for(let i=0;i<10;i++)SR(2,P.x,y+0.2,P.z,0.9,0.9,C,D,3,8,0.5,1,f,i*1.7+3);});}},
 6:{nm:'Blood Flare',d:'A ring of fire bursts out around you',go(c){const C=0xff1436,D=0xff8a2a,Y=0xffe27a;sfx('staff');shake(0.35);skHit(c.x,c.z,14,c.dmg*2.2);
   skE(0.75,u=>{const r=3+11*ease(Math.min(1,u*2)),f=1-u*u;for(let i=0;i<10;i++){const a=i*0.628+0.3,x=c.x+Math.cos(a)*r,z=c.z+Math.sin(a)*r;SR(13,x,gY(x,z),z,4.6,7+3*Math.sin(i*2.1),C,Y,0,0,0,1,f,i*3.1);}SR(1,c.x,c.y+3,c.z,30,30,C,D,8,2,0,0.7,f*0.8);});
   fxRing(c.x,c.y+0.5,c.z,2,15,0.5,C,D,1.2);fxFlare(c.x,c.y+3,c.z,14,0.4,D,Y);fxSparks(c.x,c.y+0.5,c.z,14,9,9,0.9,D,Y);}},
 7:{nm:'Shadow Step',d:'Vanish and reappear ahead, cutting the line between',go(c){const V=0x7a4cff,K=0x000000,W=0xd8ccff,x0=P.x,z0=P.z,y0=c.y;for(let i=0;i<16;i++)tryMove(c.fx*2,c.fz*2,false);P.hvx=P.hvz=0;P.inv=Math.max(P.inv,0.5);
   const x1=P.x,z1=P.z,y1=gY(x1,z1),L=Math.hypot(x1-x0,z1-z0);sfx('swing');sfx('block');skLine(x0,z0,c.fx,c.fz,L,4,c.dmg*2.5);
   skE(0.75,u=>{const f=1-u;SR(0,x0,y0+3,z0,17,17,K,K,0,0,0,1.6,f);SR(0,x1,y1+3,z1,17,17,K,K,0,0,0,1.6,f);SR(14,x0,y0+2.4,z0,3.6*(1-u*0.6),L+0.1,V,K,c.yaw,0,6,1,f);SR(24,x1,y1+0.4,z1,10+8*u,0,V,W,0,0,2,1,f);SR(24,x0,y0+0.4,z0,10+8*u,0,V,W,0,0,-2,1,f);});
   fxSparks(x0,y0+0.5,z0,10,3,7,0.8,V,W);fxSparks(x1,y1+0.5,z1,12,4,7,0.8,V,W);}},
 8:{nm:'Starfall',d:'Six stars drop on the ground ahead',go(c){const C=0x3fc0ff,B2=0x1a3cff,W=0xffffff,ax=c.x+c.fx*20,az=c.z+c.fz*20;sfx('staff');
   for(let i=0;i<6;i++){const a=i*1.047+0.4,r=i?8:0,tx=ax+Math.cos(a)*r,tz=az+Math.sin(a)*r,ty=gY(tx,tz),sx=tx-c.fx*14+(i-2.5)*3,sz=tz-c.fz*14,yaw=Math.atan2(sx-tx,sz-tz),pit=Math.atan2(55,Math.hypot(sx-tx,sz-tz)||1);
     skE(0.32,(u,t,dt,last)=>{const k=u*u,x=sx+(tx-sx)*k,z=sz+(tz-sz)*k,y=ty+55*(1-k);SR(14,x,y,z,2.4,16*(1-k)+3,C,W,yaw,pit,10,1,0.9);SR(7,x,y,z,7.5,7.5,C,W,0,0,0,1,1);
       if(last){skHit(tx,tz,7,c.dmg*1.1);shake(0.3);sfx('fell');fxRing(tx,ty+0.4,tz,1,9,0.45,C,B2,1.2);fxFlare(tx,ty+2,tz,13,0.35,C,W);fxSparks(tx,ty+0.3,tz,8,5,8,0.7,C,W);skE(0.5,v=>SR(10,tx,ty,tz,3.6*(1-v),26,C,W,1.5,10,6,1,1-v));}},i*0.11);}}},
 9:{nm:'Gravity Well',d:'A small black hole drags animals in, then bursts',go(c){const M=0xb48cff,K=0x000000,C=0xff2bd6,W=0xffffff,x=c.x+c.fx*18,z=c.z+c.fz*18,y=gY(x,z)+4.5;sfx('staff');
   skE(1.6,(u,t,dt,last)=>{skPull(x,z,28,24,dt);const g=Math.min(1,u*5);SR(0,x,y,z,26*g,26*g,K,K,0,0,0,1.6,1);SR(21,x,y-4.2,z,34,0,M,C,4,-8,-2.5,0.8,g);SR(6,x,y,z,11*g,11*g,C,M,0,0,0,1,1);SR(23,x,y,z,13*g,0,C,M,0.5,0.2,3,1,1);for(let i=0;i<16;i++)SR(4,x,y-4,z,1,1,M,W,22,4,0.9,1,1,i*2.3);
     if(last){skHit(x,z,12,c.dmg*3.2);shake(0.4);sfx('fell');fxRing(x,y-4,z,12,1,0.3,C,M,1.3);fxFlare(x,y,z,16,0.35,M,W);}});}},
 10:{nm:'Prism Wave',d:'Four rainbow shockwaves roll out from you',go(c){sfx('staff');sfx('reveal',10);shake(0.4);skHit(c.x,c.z,32,c.dmg*4);const id=Math.random()*50;
   for(let i=0;i<4;i++)skE(0.7,u=>{const h=time*0.6+i*0.25;SR(25,c.x,c.y+0.5+i*0.4,c.z,2*(2+31*ease(u)),0,HX(h),HX(h+0.33),0,0,0,1.3,1-u*u);},i*0.09);
   skE(0.6,u=>{const k=50*ease(u)+10;SR(1,c.x,c.y+3,c.z,k,k,HX(time*0.8),HX(time*0.8+0.5),12,2,0,0.9,1-u);});
   skE(1,u=>{for(let i=0;i<18;i++)SR(2,c.x,c.y+0.4,c.z,1.1,1.1,HX(i/18+time*0.5),0xffffff,20,12,0.8,1,1-u,id+i*1.9);});}}};

const SK_T={
 5:{nm:'Thorn Garden',d:'Thorns erupt around you and root what they hit',go(c){const C=0x10f060,D=0x0a5a26,L=0xb8ffd0;sfx('fell');shake(0.5);skHit(c.x,c.z,18,c.dmg*4,{stun:2.4});
   const pts=[];for(let i=0;i<16;i++){const a=i*2.4,r=4+((i*7)%15),x=c.x+Math.cos(a)*r,z=c.z+Math.sin(a)*r;pts.push([x,gY(x,z),z,8+((i*5)%7)]);}
   skE(2.4,u=>{const g=Math.min(1,u*9),f=Math.min(1,(1-u)*3);SR(21,c.x,c.y+0.3,c.z,38,0,C,D,5,5,1.5,0.7,f);SR(20,c.x,c.y+0.4,c.z,38,0,C,L,0.5,0,6,1.1,f);for(let i=0;i<16;i++){const p=pts[i];SR(13,p[0],p[1],p[2],3.3,p[3]*g,D,C,0,0,0,1,f,i*2.7);}for(let i=0;i<14;i++)SR(2,c.x,c.y+0.3,c.z,1,1,C,L,16,10,0.5,1,f,i*1.3+9);});
   fxRing(c.x,c.y+0.5,c.z,2,19,0.45,C,L,1.2);}},
 6:{nm:'Inferno Pillar',d:'A column of fire burns the ground ahead',go(c){const C=0xff1436,D=0xff7a1a,Y=0xffe27a,W=0xffffff,x=c.x+c.fx*22,z=c.z+c.fz*22,y=gY(x,z);sfx('staff');sfx('roar');let nt=0;
   skE(2.6,(u,t)=>{if(t>=nt){nt+=0.4;skHit(x,z,11,c.dmg*1.6);shake(0.22);}const g=Math.min(1,u*8),f=Math.min(1,(1-u)*4);
     SR(21,x,y+0.3,z,26,0,C,D,4,6,3,1,f);SR(20,x,y+0.4,z,24,0,C,Y,1,0,4,1,f);SR(1,x,y+6,z,40,40,C,D,8,1.5,0,0.5,f*0.7);SR(10,x,y,z,10*g,75,C,D,1.3,12,9,1,f);SR(10,x,y,z,4*g,75,Y,W,1.1,20,14,1,f);
     for(let i=0;i<7;i++){const a=i*0.898+t*1.5;SR(13,x+Math.cos(a)*7,y,z+Math.sin(a)*7,5,10,C,Y,0,0,0,1,f,i*3.3);}for(let i=0;i<16;i++)SR(2,x,y+0.3,z,1,1,D,Y,8,26,0.7,1,f,i*1.9);});
   fxRing(x,y+0.5,z,1,13,0.4,C,D,1.2);}},
 7:{nm:'Obsidian Fangs',d:'A row of black spikes tears forward',go(c){const V=0x4a1fb8,K=0x020103,W=0xd8ccff;sfx('fell');
   for(let i=0;i<10;i++){const x=c.x+c.fx*(5+i*5.5),z=c.z+c.fz*(5+i*5.5),y=gY(x,z),h=9+i*0.9;let hit=false;
     skE(1.5,u=>{if(!hit){hit=true;skHit(x,z,4.5,c.dmg*2.75,{stun:1.2});shake(0.3);}const g=Math.min(1,u*14),f=Math.min(1,(1-u)*3.5);
       SR(25,x,y+0.4,z,6+8*Math.min(1,u*4),0,V,W,0,0,0,1,Math.max(0,1-u*4));SR(13,x,y,z,5.6,h*g,K,V,0,0,0,1,f,i*2.9);SR(13,x+c.fz*1.7,y,z-c.fx*1.7,3.6,h*0.7*g,K,V,0,0,0,1,f,i*2.9+1);SR(13,x-c.fz*1.7,y,z+c.fx*1.7,3.6,h*0.6*g,K,V,0,0,0,1,f,i*2.9+2);},i*0.045);}}},
 8:{nm:'Nova Ring',d:'Star pillars and three rings of light around you',go(c){const C=0x3fc0ff,B2=0x1a3cff,W=0xffffff;sfx('staff');sfx('reveal',8);shake(0.6);skHit(c.x,c.z,26,c.dmg*6.5,{stun:0.8});skFlash('#bfe8ff',0.35,350);
   for(let i=0;i<3;i++)fxRing(c.x,c.y+0.5+i*0.5,c.z,2,27,0.6,i%2?B2:C,W,1.3,i*0.12);
   const ps=[];for(let i=0;i<8;i++){const a=i*0.785,x=c.x+Math.cos(a)*16,z=c.z+Math.sin(a)*16;ps.push([x,gY(x,z),z]);}
   skE(1.3,u=>{const g=Math.min(1,u*8),f=Math.min(1,(1-u)*3);SR(20,c.x,c.y+0.4,c.z,52,0,C,W,0.6,0,8,1,f);SR(1,c.x,c.y+4,c.z,60,60,C,B2,16,1.2,0,0.6,f*0.8);
     for(let i=0;i<8;i++){const p=ps[i];SR(10,p[0],p[1],p[2],3.5*g,46,C,W,1.3,12,9,1,f);SR(7,p[0],p[1]+1.5,p[2],6,6,C,W,0,0,0,1,f);}
     SR(24,c.x,c.y+7,c.z,34,0,C,W,0,0,3,1,f);SR(24,c.x,c.y+11,c.z,22,0,B2,C,0.15,0.1,-4,1,f);for(let i=0;i<16;i++)SR(5,c.x,c.y,c.z,1,1,C,W,22,30,0.6,1,f,i*1.7);});
   fxFlare(c.x,c.y+4,c.z,26,0.5,C,W);}},
 9:{nm:'Void Rift',d:'A beam of nothing pierces everything in a line',go(c){const M=0xb48cff,C=0xff2bd6,K=0x000000,W=0xffffff,y=c.y+2.6,bx=c.x+c.fx*2,bz=c.z+c.fz*2;sfx('staff');let fired=false,nt=0.45;
   skE(1.1,(u,t)=>{const ch=t<0.25;if(!ch&&!fired){fired=true;skLine(c.x,c.z,c.fx,c.fz,82,6,c.dmg*6);shake(0.7);sfx('fell');skFlash('#7a3cff',0.25,300);}
     if(!ch&&t>=nt){nt+=0.2;skLine(c.x,c.z,c.fx,c.fz,82,6,c.dmg*0.5);}
     const f=Math.min(1,(1-u)*5),w=ch?0.8+t*3:9*(1-0.2*Math.sin(t*40));SR(0,bx,y,bz,22,22,K,K,0,0,0,1.5,f);SR(14,bx,y,bz,w*1.5,84,C,M,c.yaw,0,22,1,f*(ch?0.6:1));if(!ch)SR(14,bx,y,bz,w*0.6,84,M,K,c.yaw,0,30,1,f);
     SR(6,bx+c.fx,y,bz+c.fz,ch?5:9,ch?5:9,C,M,0,0,0,1,f);if(!ch)for(let i=0;i<12;i++)SR(3,c.x+c.fx*(8+i*6),y-1,c.z+c.fz*(8+i*6),1,1,i%2?C:M,W,3.5,1,5,0.9,f,i*2.3);});}},
 10:{nm:'Chromatic Storm',d:'Ten rainbow bolts strike the nearest animals',go(c){sfx('staff');sfx('reveal',10);const T=[];for(const A of ANIMALS){if(!A.on||A.deadT)continue;const d=Math.hypot(A.x-c.x,A.z-c.z);if(d<52)T.push([d,A]);}T.sort((a,b)=>a[0]-b[0]);
   for(let i=0;i<10;i++){const A=T[i%Math.max(1,T.length)]?T[i%Math.max(1,T.length)][1]:null,a=i*2.4,r=8+(i*13)%30,S={};
     skE(0.5,u=>{if(S.x===undefined){const ok=A&&!A.deadT;S.x=ok?A.x:c.x+Math.cos(a)*r;S.z=ok?A.z:c.z+Math.sin(a)*r;S.y=gY(S.x,S.z);skHit(S.x,S.z,6,c.dmg*9,{stun:0.6});shake(0.35);sfx('fell');fxRing(S.x,S.y+0.4,S.z,1,10,0.4,HX(i/10),HX(i/10+0.4),1.3);}
       const h=i/10+time*0.7,f=1-u;SR(10,S.x,S.y,S.z,3.2*(1-u),75,HX(h),0xffffff,1.1,14,10,1,f);SR(12,S.x,S.y,S.z,13,75,HX(h),0xffffff,7,14,0,1.2,f,i*4.1);SR(12,S.x,S.y,S.z,9,75,HX(h+0.3),0xffffff,11,17,0,1,f,i*4.1+2);SR(7,S.x,S.y+2,S.z,12,12,HX(h),0xffffff,0,0,0,1,f);},i*0.09);}
   skE(1.4,u=>SR(0,c.x,c.y+40,c.z,170,70,0x000000,0x000000,0,0,0,1.2,Math.min(1,(1-u)*3)*Math.min(1,u*6)));}}};

const SK_F={
 7:{nm:'Eclipse',d:'A black sun hangs over the field for 5 seconds',go(c){const V=0x7a4cff,K=0x000000,W=0xd8ccff,x=c.x,z=c.z,y=c.y;sfx('roar');sfx('reveal',7);let nt=0.3;
   skE(5,(u,t)=>{if(t>=nt){nt+=0.5;skHit(x,z,28,c.dmg*2.6,{stun:0.7});shake(0.2);}const g=Math.min(1,u*6),f=Math.min(1,(1-u)*5)*g;
     SR(0,x,y+14,z,150,110,K,K,0,0,0,1.5,f);SR(21,x,y+0.3,z,60,0,V,K,6,-7,-1.4,1,f);SR(20,x,y+0.45,z,56,0,V,W,-0.4,0,7,1.1,f);SR(22,x,y+0.5,z,58,0,V,W,-0.6,0,0,1,f);
     SR(1,x,y+34,z,74,74,V,W,16,0.4,0,0.9,f);SR(6,x,y+34,z,42,42,V,W,0,0,0,1,f);SR(24,x,y+34,z,36,0,V,W,1.2,0.3,2,1,f);
     for(let i=0;i<10;i++){const a=i*0.628-t*0.5,px=x+Math.cos(a)*27,pz=z+Math.sin(a)*27;SR(13,px,gY(px,pz),pz,6,13,K,0x4a1fb8,0,0,0,1,f,i*2.1);}
     for(let i=0;i<6;i++){const a=i*1.047+t*0.7,r=10+((i*5)%14);SR(12,x+Math.cos(a)*r,y,z+Math.sin(a)*r,9,34,V,W,7,9,0,1,f,i*3.7);}for(let i=0;i<18;i++)SR(2,x,y+0.3,z,1,1,V,W,26,22,0.4,1,f,i*1.9);});}},
 8:{nm:'Supernova',d:'Gather a star overhead, then let it go',go(c){const C=0x3fc0ff,B2=0x1a3cff,W=0xffffff,G=0xffe9a8,x=c.x,z=c.z,y=c.y+9;sfx('staff');
   skE(0.75,(u,t,dt,last)=>{const s=4+16*u*u;SR(20,x,c.y+0.4,z,30*u+6,0,C,W,2,0,6,1,u);SR(0,x,y,z,s*2,s*2,B2,C,0,0,0,1,1);SR(7,x,y,z,s,s,C,W,0,0,0,1,1);for(let i=0;i<24;i++)SR(4,x,c.y,z,1,1,i%2?C:G,W,30,9,1.3,1,1,i*1.7);
     if(last){skHit(x,z,48,c.dmg*22,{stun:1.5});shake(1);sfx('fell');sfx('reveal',9);skFlash('#eaf6ff',0.85,700);
       skE(0.9,v=>{const e=ease(v),f=1-v;SR(0,x,y,z,50+60*e,50+60*e,W,C,0,0,0,1,f*f);SR(1,x,y,z,90+70*e,90+70*e,C,G,16,1.5,0,1,f);SR(1,x,y,z,60+40*e,60+40*e,W,C,8,-2,0,0.9,f);SR(7,x,y,z,60+60*e,60+60*e,C,W,0,0,0,1.2,f);});
       for(let i=0;i<5;i++)fxRing(x,c.y+0.5+i*0.6,z,3,50,0.75,i%2?B2:C,W,1.4,i*0.1);
       const ps=[];for(let i=0;i<14;i++){const a=i*2.4,r=8+((i*11)%36),px=x+Math.cos(a)*r,pz=z+Math.sin(a)*r;ps.push([px,gY(px,pz),pz]);}
       skE(1.6,v=>{const g=Math.min(1,v*10),f=Math.min(1,(1-v)*2.5);SR(21,x,c.y+0.3,z,96,0,C,B2,6,5,2,0.8,f);for(let i=0;i<14;i++){const p=ps[i];SR(10,p[0],p[1],p[2],4*g,60+i*4,i%3?C:G,W,1.2,12,10,1,f);}for(let i=0;i<30;i++)SR(5,x,c.y,z,1.1,1.1,i%2?C:G,W,44,50,0.5,1,f,i*1.3);});}});}},
 9:{nm:'Singularity',d:'Open a black hole ahead: it pulls, crushes, then collapses',go(c){const M=0xb48cff,C=0xff2bd6,K=0x000000,E=0x39e6ff,W=0xffffff,x=c.x+c.fx*28,z=c.z+c.fz*28,g0=gY(x,z),y=g0+12;sfx('staff');sfx('reveal',9);let nt=0.4;
   skE(4.2,(u,t,dt,last)=>{skPull(x,z,60,32,dt);if(t>=nt){nt+=0.4;skHit(x,z,16,c.dmg*5);shake(0.25);}const g=Math.min(1,u*5),pu=1+0.06*Math.sin(t*14);
     SR(0,x,y,z,90*g,90*g,K,K,0,0,0,1.8,1);SR(21,x,g0+0.3,z,84*g,0,C,M,5,-9,-2.2,1,1);SR(20,x,g0+0.45,z,60*g,0,E,C,-0.7,0,7,1.1,1);SR(22,x,g0+0.5,z,100,0,C,E,-0.7,0,0,1,g);
     SR(1,x,y,z,70,70,C,E,16,0.4,0,0.35,g);SR(10,x,g0,z,7*g,220,C,M,1.05,18,9,1,1);SR(6,x,y,z,34*g*pu,34*g*pu,C,M,0,0,0,1,1);SR(23,x,y,z,38*g,0,C,E,0.42,0.2,3,1.15,1);SR(24,x,y,z,52*g,0,E,C,1.15,-0.4,2.5,0.9,1);SR(24,x,y,z,46*g,0,M,C,-0.9,0.7,-2,0.8,1);
     for(let i=0;i<40;i++)SR(4,x,g0,z,1.1,1.1,i%3?C:E,W,55,12,0.5,1,1,i*1.9);for(let i=0;i<6;i++){const a=i*1.047+t,r=7+(i%3)*3;SR(12,x+Math.cos(a)*r,y-16,z+Math.sin(a)*r,9,32,i%2?E:M,C,8,11,0,1,1,i*3.3);}
     if(last){skHit(x,z,34,c.dmg*25,{stun:1.5});shake(1);sfx('fell');skFlash('#c13cff',0.7,650);for(let i=0;i<4;i++)fxRing(x,g0+0.5+i*0.5,z,2,40,0.7,i%2?E:C,W,1.4,i*0.09);fxFlare(x,y,z,70,0.7,C,W);skE(0.8,v=>{const k=60+80*ease(v);SR(1,x,y,z,k,k,C,E,16,2,0,1,1-v);});}});}}};

const SK_P={nm:'Genesis',d:'Seven seconds as the centre of the world. Nothing can hurt you, and nothing near you survives',go(c){const W=0xffffff,K=0x000000,heal=ST.hp;sfx('roar');sfx('reveal',10);toast('✦ GENESIS ✦','good');P.inv=Math.max(P.inv,7.3);let nt=0.9,nb=0.9,nr=0.8;skFlash('#ffffff',0.5,500);
  skE(7,(u,t,dt,last)=>{const x=P.x,z=P.z,g0=gY(x,z),h=time*0.25,ch=Math.min(1,t/0.8),on=t>0.8,f=Math.min(1,(1-u)*6);
    if(!P.dead)P.hp=Math.min(ST.hp,P.hp+heal*dt/3);P.inv=Math.max(P.inv,0.3);
    SR(0,x,g0+60,z,440,280,K,K,0,0,0,1.3,ch*f*0.9);SR(21,x,g0+0.3,z,150*ch,0,HX(h),HX(h+0.5),7,6,1.6,0.9,f);
    for(let i=0;i<3;i++)SR(20,x,g0+0.4+i*0.15,z,(24+i*32)*ch,0,HX(h+i*0.33),HX(h+i*0.33+0.2),(i%2?-1:1)*(0.5+i*0.2),0,[3,5,8][i],1.2,f);
    if(on){const pw=1+0.08*Math.sin(t*9);SR(1,x,g0+20,z,210,210,HX(h),HX(h+0.3),16,0.5,0,0.8,f);SR(1,x,g0+20,z,120,120,W,HX(h+0.6),8,-0.9,0,0.7,f);
      SR(10,x,g0,z,34*pw,460,HX(h),HX(h+0.4),1,14,8,1,f);SR(10,x,g0,z,13*pw,460,W,HX(h+0.2),1,24,13,1.1,f);SR(11,x,g0,z,40,150,HX(h+0.5),W,26,5,3,1.1,f);
      for(let i=0;i<4;i++)SR(24,x,g0+10+i*14+((t*8)%14),z,50-i*8,0,HX(h+i*0.2),W,0.1*i,0.08,2-i,1,f);
      for(let i=0;i<8;i++){const a=i*0.785+t*0.9,r=30+(i%3)*14;SR(12,x+Math.cos(a)*r,g0,z+Math.sin(a)*r,12,80,HX(i/8+h),W,7,12,0,1.1,f,i*3.3);}
      if(t>=nr){nr+=0.3;fxRing(x,g0+0.6,z,4,95,0.9,HX(nr*0.4),HX(nr*0.4+0.3),1.4);}
      if(t>=nb){nb+=0.16;const a=Math.random()*6.283,r=10+Math.random()*75,bx=x+Math.cos(a)*r,bz=z+Math.sin(a)*r,by=gY(bx,bz),hc=Math.random();skE(0.55,v=>{SR(10,bx,by,bz,7*(1-v*0.6),320,HX(hc),W,1.05,16,12,1,1-v);SR(7,bx,by+2,bz,14,14,HX(hc),W,0,0,0,1,1-v);});fxRing(bx,by+0.5,bz,1,12,0.45,HX(hc),W,1.2);}
      if(t>=nt){nt+=0.4;skHit(x,z,85,c.dmg*12,{stun:0.8});shake(0.35);}}
    SR(8,x,g0+16,z,74*ch,74*ch,W,HX(h+0.1),0,0,0,1,f);for(let i=0;i<26;i++)SR(on?2:4,x,g0+0.3,z,1.2,1.2,HX(i/26+h),W,on?14:40,on?60:4,on?0.5:1.2,1,f,i*1.9);
    if(last){skHit(x,z,105,c.dmg*60,{stun:2});shake(1.2);sfx('fell');sfx('kill');skFlash('#ffffff',1,1100);for(let i=0;i<6;i++)fxRing(x,g0+0.5+i*0.5,z,5,125,1,HX(i/6),HX(i/6+0.3),1.5,i*0.08);
      skE(1.1,v=>{const e=ease(v);SR(1,x,g0+20,z,200+200*e,200+200*e,HX(time+0.3),W,16,2,0,1,1-v);SR(7,x,g0+20,z,120+160*e,120+160*e,HX(time),W,0,0,0,1.3,1-v);});}});}};

const SKCDT=[7,16,40,120],skReady=[0,0,0,0],SKKEY=['sk1','sk2','sk3','sk4'];
function skItem(){const r=held<0?['weapon','axe','rod'][hbSel]:null,it=(r&&eqItem(r))||eqItem('weapon');return it&&!it.basic?it:null;}
function skOf(slot,tier){return slot===0?SK_B[tier]:slot===1?SK_T[tier]:slot===2?SK_F[tier]:tier===10?SK_P:null;}
function skCast(slot){if(P.dead||eqOpen||bagOpen||mapOpen||pfBusy)return;const it=skItem(),S=it?skOf(slot,it.tier):null;
  if(!S){if(!(time<(skCast.said||0))){skCast.said=time+6;toast(['Skill 1 needs a Platinum or better weapon in hand','Skill 2 needs an Emerald or better weapon in hand','Skill 3 belongs to Obsidian, Celestial and Void weapons','The ultimate belongs to Primal weapons'][slot]);}return;}
  if(time<skReady[slot]){sfx('no');return;}skReady[slot]=time+SKCDT[slot];
  const yaw=camYaw+Math.PI,fx=Math.sin(yaw),fz=Math.cos(yaw);P.face=yaw;P.swing=P.swingT=0.45;
  S.go({x:P.x,y:gY(P.x,P.z),z:P.z,fx,fz,yaw,dmg:(WT[it.t].dmg||6)*tmul(it)*(1+ST.atk/100),t:it.tier});}
// what a tier can cast, for the shop
function skListHTML(tier){let h='';for(let s=0;s<4;s++){const S=skOf(s,tier);if(S)h+='<div><b>'+keyName(KB[SKKEY[s]])+'</b>'+S.nm+' <span style="opacity:.7">· '+S.d+' · '+SKCDT[s]+' s</span></div>';}return h?'<div class="skList">'+h+'</div>':'';}
const skBar=document.getElementById('skBar');skBar.innerHTML=[0,1,2,3].map(s=>'<button class="skB s'+(s+1)+'" data-s="'+s+'"><b></b><span></span><i></i><em></em></button>').join('');
const skBtn=[...skBar.children];skBar.addEventListener('pointerdown',e=>{const b=e.target.closest('.skB');if(!b)return;e.preventDefault();e.stopPropagation();skCast(+b.dataset.s);});
let skKey='',skN=0;const skOn=[false,false,false,false];
function skHud(){if(skN++%4)return;   // a few times a second is plenty for buttons and cooldown numbers
  const it=skItem(),key=(it?it.t+it.tier:'-')+KB.sk1+KB.sk2+KB.sk3+KB.sk4;
  if(key!==skKey){skKey=key;for(let s=0;s<4;s++){const S=it?skOf(s,it.tier):null,b=skBtn[s];skOn[s]=!!S;b.classList.toggle('on',!!S);if(S){b.style.setProperty('--sc',TIERS[it.tier].u);b.children[0].textContent=keyName(KB[SKKEY[s]]);b.children[1].textContent=S.nm;b.title=S.nm+' · '+S.d;}}}
  for(let s=0;s<4;s++){if(!skOn[s])continue;const b=skBtn[s],left=Math.max(0,skReady[s]-time),cd=Math.round(left/SKCDT[s]*50)/50,tx=left>0?String(Math.ceil(left)):'';
    if(b._cd!==cd){if(b._cd>0&&cd===0){b.classList.remove('rdy');void b.offsetWidth;b.classList.add('rdy');}b._cd=cd;b.style.setProperty('--cd',cd);}if(b._tx!==tx){b._tx=tx;b.children[3].textContent=tx;b.classList.toggle('cd',!!tx);}}}

/* ---------- return home: straight back to your zoo, once every 6 minutes ---------- */
const HOME_CD=360;let homeReady=0;
const homeBtn=document.createElement('button');homeBtn.id='btnHome';homeBtn.className='skB on';homeBtn.innerHTML='<b></b><span>Home</span><i></i><em></em>';skBar.parentNode.insertBefore(homeBtn,skBar);
homeBtn.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();goHome();});
function goHome(){if(P.dead||eqOpen||bagOpen||mapOpen||pfBusy)return;if(!BASE.built||ZP.on){toast('Build your zoo first, then you can return to it');return;}
  if(time<homeReady){sfx('no');toast('Return home is ready in '+mmss((homeReady-time)*1000));return;}homeReady=time+HOME_CD;
  const C=0x8dffb0,W=0xffffff,x0=P.x,z0=P.z,y0=gY(x0,z0);fxRing(x0,y0+0.4,z0,1,12,0.5,C,W,1.2);skE(0.6,u=>SR(10,x0,y0,z0,5*(1-u),60,C,W,1.2,14,8,1,1-u));
  teleport(BASE.x,BASE.z+BASE.ZD+10);P.face=Math.PI;held=-1;sfx('reveal',4);skFlash('#c8ffd8',0.45,500);
  const y1=gY(P.x,P.z);fxRing(P.x,y1+0.4,P.z,12,1,0.5,C,W,1.2);fxSparks(P.x,y1+0.5,P.z,16,4,10,0.9,C,W);skE(0.8,u=>SR(10,P.x,y1,P.z,5*(1-u),60,C,W,1.2,14,8,1,1-u));toast('Welcome home 🏠','good');}
let homeKey='';function homeHud(){const left=Math.max(0,homeReady-time),cd=Math.round(left/HOME_CD*50)/50,tx=left>0?(left>=60?Math.ceil(left/60)+'m':String(Math.ceil(left))):'',k=keyName(KB.home)+'|'+cd+'|'+tx+'|'+BASE.built;
  if(k===homeKey)return;homeKey=k;homeBtn.children[0].textContent=keyName(KB.home);homeBtn.style.setProperty('--cd',cd);homeBtn.children[3].textContent=tx;homeBtn.classList.toggle('cd',!!tx);homeBtn.classList.toggle('off',!BASE.built);}
