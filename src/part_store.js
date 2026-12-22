
/* =====================================================================
   STORE: what Robux buys, and what it never buys.
   Coins and gems are not sold for Robux. Coins open weapon boxes and gems buy luck, so selling either would turn all of
   that into paid random items. Robux only buys things whose result is known before you pay.
   Items marked rng change odds (Roblox counts luck boosts as paid random items): they show the full odds, before and after,
   and disappear for players whose region or age does not allow them (PolicyService in the Roblox build).
   Nothing here can be paid for: on this page only the owner can press buy, as a free test.
   ===================================================================== */
const STORE=[
  {k:'starter',g:'once',nm:'Explorer Pack',ic:'gift',r:49,d:'Telescope +1 level, 3 Coin Rushes and 3 Gold Gels. One per player.'},
  {k:'fast',g:'pass',nm:'Fast Travel',ic:'home',r:79,d:'Return home every 60 seconds instead of every 6 minutes'},
  {k:'rest',g:'pass',nm:'Night Shift',ic:'moon',r:149,d:'While you are away the zoo earns 1/2 instead of 1/3, for up to 24 hours instead of 12'},
  {k:'gild',g:'pass',nm:'Gilded Zoo',ic:'star',r:149,d:'Gold fence and marble paths. Looks only, switch it on and off whenever you like'},
  {k:'luck',g:'pass',nm:'Lucky Explorer',ic:'clover',r:249,rng:1,d:'Luck ×1.25, on top of all your other luck'},
  {k:'vip',g:'pass',nm:'VIP',ic:'medal',r:299,d:'Zoo income +20%, a free Coin Rush every day and a gold VIP tag by your name'},
  {k:'dbl',g:'pass',nm:'Double Income',ic:'coin',r:399,d:'Zoo income ×2, online and offline'},
  {k:'rush1',g:'use',nm:'Coin Rush',ic:'bag',r:25,d:'Zoo income ×2 for 10 minutes. Start it when you want'},
  {k:'rush6',g:'use',nm:'6 Coin Rushes',ic:'bag',r:99,d:'An hour of double income, in 10-minute pieces'},
  {k:'pot1',g:'use',nm:'Luck Potion',ic:'clover',r:35,rng:1,d:'Luck ×2 for 10 minutes. Start it when you want'},
  {k:'pot6',g:'use',nm:'6 Luck Potions',ic:'clover',r:149,rng:1,d:'An hour of double luck, in 10-minute pieces'},
  {k:'ev_golden',g:'ev',nm:'Golden Hour',ic:'sun',r:79,rng:1},{k:'ev_monsoon',g:'ev',nm:'Monsoon',ic:'rain',r:79,rng:1},
  {k:'ev_blood',g:'ev',nm:'Blood Moon',ic:'moon',r:129,rng:1},{k:'ev_star',g:'ev',nm:'Starfall',ic:'comet',r:199,rng:1}];
const STG=[['once','Start here'],['pass','Yours forever'],['use','Boosts'],['ev','Start an event for the whole server']];
const passOn=k=>!!META.pass[k],passMul=()=>(passOn('dbl')?2:1)*(passOn('vip')?1.2:1);
const homeCd=()=>passOn('fast')?60:HOME_CD,offCap=()=>passOn('rest')?86400:43200,offDiv=()=>passOn('rest')?2:3;
const youTag=()=>'<b>You</b>'+(passOn('vip')?' <i class="vipT">VIP</i>':'');
const canTest=()=>!!SHOP.admin;let rngBlock=false;   // rngBlock stands in for PolicyService: ArePaidRandomItemsRestricted
const stOwned=I=>I.g==='pass'?passOn(I.k):I.k==='starter'?!!META.starter:false;

/* ---------- odds: worked out from the same numbers the game rolls with ---------- */
function oddsMut(L,e){const out=new Array(MUT.length).fill(0);let none=1;
  for(const m of MUT.map((_,i)=>i).slice(1).sort((a,b)=>MUL(b)-MUL(a))){const M=MUT[m];if(M.ev&&(!e||e.k!==M.ev))continue;const p=Math.min(0.5,(M.ev?1/M.n:1/M.n*(e&&e.mutK&&e.mutK[m]||1))*L);out[m]=none*p;none*=1-p;}
  out[0]=none;return out;}
const pctF=p=>p<=0?'0%':(+(p*100).toPrecision(5))+'%';
function oddsHtml(I){const cur=EV.cur,base=luckMul(),bare=base/(cur&&cur.luck||1);let L1=base,e1=cur,L0=base,note='';
  if(I.k==='luck')L1=passOn('luck')?base:base*1.25;
  else if(I.k.startsWith('pot')){L1=META.potT>0?base:base*2;if(META.potT>0)note='A potion is running now, so another one adds time, not more luck. ';}
  else{e1=EVENTS[I.k.slice(3)];L1=bare*(e1.luck||1);L0=bare;note=e1.sure?'It also sprouts '+e1.sure+' guaranteed '+RAR[e1.minT]+' or rarer near you. ':'';}
  const e0=I.g==='ev'?null:cur,t0=oddsTier(L0,e0),t1=oddsTier(L1,e1),m0=oddsMut(L0,e0),m1=oddsMut(L1,e1);
  const row=(n,a,b)=>'<tr'+(b-a>1e-12?' class="ch"':'')+'><td>'+n+'</td><td>'+pctF(a)+'</td><td>'+pctF(b)+'</td></tr>';
  let h='<div class="odTabs"><table><caption>Variant on each gather</caption><tr><th></th><th>Now</th><th>With it</th></tr>'+row('No variant',m0[0],m1[0]);for(let m=1;m<MUT.length;m++)if(m0[m]||m1[m])h+=row(MUT[m].nm,m0[m],m1[m]);
  h+='</table><table><caption>Plant that grows back</caption><tr><th></th><th>Now</th><th>With it</th></tr>';for(let r=0;r<8;r++)h+=row(RAR[r],t0[r],t1[r]);
  return h+'</table></div><p class="odN">'+note+'Worked out for your luck right now, ×'+(+L0.toFixed(3))+' to ×'+(+L1.toFixed(3))+'. Plant odds stop improving at ×3 luck. Rounded, so a column may not add up to exactly 100%.</p>';}

/* ---------- the tab ---------- */
let stView=null;   // null = the list, {k,odds} = one item
const stDesc=I=>I.d||(EVENTS[I.k.slice(3)].d+', for 4 minutes');
function storeHtml(){const list=STORE.filter(I=>!(I.rng&&rngBlock));
  if(stView){const I=STORE.find(x=>x.k===stView);if(I&&!(I.rng&&rngBlock)){const own=stOwned(I),busy=I.g==='ev'&&EV.cur;
    return'<div class="stOne"><div class="tile big">'+ic(I.ic,56)+'</div><h3>'+I.nm+'</h3><p>'+stDesc(I)+'</p>'+(I.rng?oddsHtml(I):'')+
      '<div class="stBtns"><button class="jb sm" data-stback="1">Back</button>'+(own?'<button class="jb rbx" disabled>You own this</button>':busy?'<button class="jb rbx" disabled>An event is already running</button>':canTest()?'<button class="jb rbx" data-stbuy="'+I.k+'">Test for '+I.r+' Robux</button>':'<button class="jb rbx" disabled>'+I.r+' Robux on Roblox</button>')+'</div>'+
      '<p class="stFine">'+(canTest()?'Owner test. Nothing is charged.':'This is the preview version, so nothing can be bought here.')+'</p></div>';}stView=null;}
  let h='<p>Everything in the game can be reached by playing. These save time or change how your zoo looks. Coins and gems are never sold.</p>';
  for(const[g,t]of STG){const L=list.filter(I=>I.g===g&&!(g==='once'&&(META.starter||SHOP.scope>=10)));if(!L.length)continue;h+='<h4 class="stH">'+t+'</h4><div class="stG">';
    for(const I of L){const own=stOwned(I);h+='<button class="stI2'+(own?' own':'')+'" data-stv="'+I.k+'"><span class="tile">'+ic(I.ic,34)+'</span><span class="tx"><strong>'+I.nm+'</strong><span>'+stDesc(I)+'</span></span><em>'+(own?'Owned':I.r+' Robux')+'</em></button>';}
    h+='</div>';}
  if(rngBlock)h+='<p class="stFine">Luck items and paid events are not available in your region. You can still earn Luck Potions and see every event by playing.</p>';
  if(passOn('gild'))h+='<div class="stBtns l"><button class="jb sm" data-stgild="1">Gilded Zoo: '+(META.gildOff?'off':'on')+'</button></div>';
  if(canTest())h+='<div class="stDev"><b>Owner tools</b><button class="jb sm" data-strng="1">Restricted region: '+(rngBlock?'on':'off')+'</button><button class="jb sm" data-stclr="1">Remove test passes</button></div>';
  return h;}
function storeGrant(k){const I=STORE.find(x=>x.k===k);if(!I||stOwned(I))return false;
  if(I.g==='pass')META.pass[k]=1;
  else if(k==='starter'){META.starter=1;SHOP.scope=Math.min(10,(SHOP.scope|0)+1);META.inv.rush+=3;SHOP.gel[0]+=3;}
  else if(k==='rush1'||k==='rush6')META.inv.rush+=k==='rush6'?6:1;
  else if(k==='pot1'||k==='pot6')META.inv.pot+=k==='pot6'?6:1;
  else if(I.g==='ev'){if(EV.cur)return false;evStart(k.slice(3));feed(ic(I.ic,16)+youTag()+' started '+I.nm+' for everyone',EV.cur.c);}
  if(k==='gild'){META.gildOff=0;bDirty=true;}if(k==='vip')vipDaily();
  return true;}
function storeBuy(k){if(!canTest())return;const I=STORE.find(x=>x.k===k);if(!I||(I.rng&&rngBlock)||!storeGrant(k))return;
  sfx('reveal',4);toast(I.nm+(I.g==='pass'?' is yours':I.g==='ev'?' started':' added')+'<br><small>'+(I.g==='use'?'Use it from Boosts':'Test purchase, nothing charged')+'</small>','good');stView=null;if(I.g==='ev')rwToggle(false);eqRender();hbKey='';saveGame();rwRender();}
function vipDaily(){const d=dayNow();if(!passOn('vip')||META.vipDay===d)return;META.vipDay=d;META.inv.rush++;toast('VIP: today\'s free Coin Rush<br><small>Use it from Rewards, Boosts</small>','good');}
rwEl.addEventListener('click',e=>{const t=e.target.closest('button');if(!t)return;const D=t.dataset;
  if(D.t!==undefined)stView=null;
  else if(D.stv){stView=D.stv;sfx('ui');rwRender();rwBody.scrollTop=0;}
  else if(D.stback){stView=null;sfx('ui');rwRender();}
  else if(D.stbuy)storeBuy(D.stbuy);
  else if(D.stgild){META.gildOff=META.gildOff?0:1;bDirty=true;sfx('ui');saveGame();rwRender();}
  else if(D.strng){rngBlock=!rngBlock;sfx('ui');rwRender();}
  else if(D.stclr){META.pass={};META.starter=0;META.gildOff=0;bDirty=true;sfx('ui');toast('Test passes removed');saveGame();rwRender();}},true);

/* ---------- suggestions: a small card, only at the moment the item would have helped ----------
   never in the first 10 minutes, at most one every 15 minutes and 2 a day, "No thanks" silences that item for a week,
   never for luck items, never a countdown, never over the game. */
const offEl=document.createElement('div');offEl.id='offer';document.body.appendChild(offEl);let offT=0,offLast=-1e9,offK=null;
function offerTry(k,txt){const I=STORE.find(x=>x.k===k),d=dayNow();if(!I||I.rng||stOwned(I)||offK||!META.tutDone||META.played<600||time-offLast<900||rwOpen||bagOpen||eqOpen)return false;
  if(META.offD!==d){META.offD=d;META.offN=0;}if(META.offN>=2||(META.offX[k]|0)>d)return false;
  META.offN++;offLast=time;offK=k;offT=12;offEl.innerHTML='<div class="tile">'+ic(I.ic,30)+'</div><div><strong>'+I.nm+'</strong><span>'+txt+'</span></div><div class="ob"><button class="jb sm" data-o="1">See it</button><button class="no" data-o="0">No thanks</button></div>';offEl.classList.add('on');return true;}
function offClose(){offK=null;offEl.classList.remove('on');}
offEl.addEventListener('click',e=>{const b=e.target.closest('button');if(!b||!offK)return;const k=offK;offClose();if(b.dataset.o==='1'){rwTab=4;stView=k;rwToggle(true);}else{META.offX[k]=dayNow()+7;saveGame();}});
let offAway=null;
function storeTick(dt){META.played+=dt;if(offK){offT-=dt;if(offT<=0)offClose();}
  if(offAway&&time>8){const a=offAway;offAway=null;offerTry('rest','Your zoo earned '+fmtN(a.got)+' coins while you were away. With this it would have been '+fmtN(a.would)+'.');}}
(function(){const st=document.createElement('style');st.textContent=`
.jb.rbx{color:#16240f;text-shadow:none;background:linear-gradient(180deg,#ffffff 0%,#f0ead6 50%,#dfd6ba 51%,#cfc4a2 100%);box-shadow:inset 0 2px 0 #fff,0 4px 0 #6d6448,0 7px 10px rgba(0,0,0,.35)}
.jb.rbx[disabled]{color:#c4cec7;background:linear-gradient(180deg,#56635a,#414b45);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 4px 0 #1f2622}
.vipT{font:400 11px var(--toon);font-style:normal;padding:0 6px 1px;border-radius:6px;background:#ffcb34;color:#3d2500}
.stH{margin:14px 0 8px;font:400 17px var(--toon);color:#ffd866;letter-spacing:.2px}
.stG{display:grid;grid-template-columns:1fr 1fr;gap:11px}
.stI2{display:grid;grid-template-columns:auto 1fr;gap:2px 11px;align-items:start;text-align:left;padding:10px 11px 11px;border-radius:14px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#235238,#173b27);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 4px 0 #06140c;color:#e6f2e8;cursor:pointer;transition:transform .07s,box-shadow .07s,filter .12s}
.stI2:hover{filter:brightness(1.08)}.stI2:active{transform:translateY(3px);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 1px 0 #06140c}.stI2:focus-visible{outline:3px solid #fff;outline-offset:2px}
.tile{display:grid;place-items:center;border-radius:13px;border:2.5px solid #0b1a0f;background:#0f2a1b}.tile .ic{margin:0}
.stI2 .tile{width:52px;height:52px;grid-row:1/3}.stI2 strong{display:block;font:400 17px var(--toon);color:#fff;letter-spacing:.2px}.stI2 .tx>span{display:block;font:600 13px/1.35 var(--ui);color:#a9bfae}
.stI2 em{grid-column:2;justify-self:start;margin-top:5px;padding:2px 10px 3px;border-radius:9px;border:2px solid #0b1a0f;background:#f0ead6;color:#16240f;font:400 14px var(--toon);font-style:normal}
.stI2.own em{background:#8be36a}
.stOne{display:flex;flex-direction:column;align-items:center;text-align:center}.stOne .tile.big{width:88px;height:88px;border-radius:20px;margin-bottom:8px}.stOne>p{max-width:46ch}
.stBtns{display:flex;flex-wrap:wrap;justify-content:center;gap:12px;margin:6px 0 8px}#rwTop,#rwTabs{flex:none}.stOne .stBtns{position:sticky;bottom:-18px;width:100%;margin:6px 0 0;padding:14px 0 12px;background:linear-gradient(180deg,rgba(13,41,25,0),rgba(13,41,25,.96) 30%)}.stBtns.l{justify-content:flex-start;margin-top:14px}
#rwBody .stFine{font-size:13px;margin:6px 0 0;color:#8fa697}
.odTabs{display:grid;grid-template-columns:1fr 1fr;gap:14px;width:100%;text-align:left}.odTabs table{width:100%;border-collapse:collapse;font:600 13px var(--ui);font-variant-numeric:tabular-nums;align-self:start}
.odTabs caption{text-align:left;font:400 15px var(--toon);color:#ffd866;padding-bottom:3px}.odTabs th{font:700 12px var(--ui);color:#8fa697;text-align:right;padding:2px 4px}.odTabs td{padding:3px 4px;border-top:1px solid rgba(255,255,255,.1);text-align:right;color:#a9bfae}.odTabs td:first-child{text-align:left;color:#e6f2e8}.odTabs .ch td:last-child{color:#a8f08a;font-weight:800}
#rwBody .odN{margin:9px 0 4px;font-size:12.5px;max-width:64ch}
.stDev{display:flex;flex-wrap:wrap;align-items:center;gap:10px;margin-top:18px;padding-top:12px;border-top:2px dashed rgba(255,255,255,.14)}.stDev b{font:400 15px var(--toon);color:#8fa697}
#offer{position:fixed;left:calc(12px + env(safe-area-inset-left));bottom:calc(104px + env(safe-area-inset-bottom));z-index:6;display:none;grid-template-columns:auto 1fr;gap:4px 11px;align-items:center;width:min(300px,64vw);padding:10px 12px 11px;border-radius:15px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#235238,#173b27);box-shadow:inset 0 2px 0 rgba(255,255,255,.14),0 4px 0 #06140c,0 9px 14px rgba(0,0,0,.35);color:#e6f2e8}
#offer.on{display:grid}#offer .tile{width:46px;height:46px}#offer strong{display:block;font:400 16px var(--toon);color:#fff}#offer span{display:block;font:600 13px/1.35 var(--ui);color:#b9cdbe}
#offer .ob{grid-column:1/-1;display:flex;align-items:center;gap:12px;margin-top:4px}#offer .no{border:0;background:none;color:#b9cdbe;font:700 14px var(--ui);padding:7px 6px;cursor:pointer;text-decoration:underline;text-underline-offset:3px}
body.bagopen #offer{opacity:0;pointer-events:none}
@media(max-width:560px){.stG,.odTabs{grid-template-columns:1fr}#rwTabs{overflow-x:auto}#rwTabs button{flex:1 0 auto;padding-left:9px;padding-right:9px}#offer{bottom:calc(150px + env(safe-area-inset-bottom))}}`;document.head.appendChild(st);})();
