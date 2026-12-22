
/* =====================================================================
   REWARDS: the reasons to come back and to stay.
   daily streak, playtime ladder (the first 60 minutes of each day), rebirth, gems and boosts, codes.
   Gems are earned by playing and are never sold: see part_store.js for why.
   ===================================================================== */
const GEM=ic('gem',16);
const REB_MAX=18,rebNeed=r=>Math.round(25000*Math.pow(2.6,r)/1000)*1000,rebMul=()=>1+0.5*(META.reb|0);
const dayNow=()=>Math.floor((Date.now()-new Date().getTimezoneOffset()*60000)/86400000);
const DAILY=[{c:500,t:'500+ coins'},{g:5,t:'5 gems'},{c:2500,t:'2,500+ coins'},{g:10,t:'10 gems'},{pot:1,t:'Luck Potion'},{g:20,t:'20 gems'},{g:40,charm:1,t:'40 gems + Golden Charm'}];
const PTIME=[[2,{c:300}],[5,{g:3}],[10,{c:1500}],[15,{g:5}],[20,{pot:1}],[30,{g:10}],[45,{rush:1}],[60,{g:20,charm:1}]];
const BOOSTS=[
  {k:'pot',nm:'Luck Potion',ic:'clover',cost:25,d:'Luck ×2 for 10 minutes'},
  {k:'rush',nm:'Coin Rush',ic:'bag',cost:25,d:'Zoo income ×2 for 10 minutes'},
  {k:'totem',nm:'Event Totem',ic:'totem',cost:45,d:'Start a random jungle event right now'},
  {k:'charm',nm:'Golden Charm',ic:'spark',cost:70,d:'Your next gather is Golden or better'}];
const CODES={'1755986404':{g:30,c:2000},'1853987418':{g:15,pot:1}};   // fnv hashes; the codes themselves are handed out with updates
function rwGive(r,why){const got=[];
  if(r.c){const c=Math.max(r.c,Math.round(incomeRate()/5*90*(r.c/500)**0.5));coins+=c;got.push('+'+fmtN(c)+' '+COIN);}
  if(r.g){META.gems+=r.g;got.push('+'+r.g+' '+GEM);}
  if(r.pot){META.inv.pot+=r.pot;got.push('Luck Potion');}if(r.rush){META.inv.rush+=r.rush;got.push('Coin Rush');}if(r.charm){META.charm+=r.charm;got.push('Golden Charm');}
  toast((why?why+'<br>':'')+'<small>'+got.join(', ')+'</small>','good');sfx('buy');eqRender();saveGame();rwRender();}
function boostUse(k){if(k==='pot'){META.potT=Math.max(0,META.potT)+600;toast('Luck ×2 for 10 minutes','good');}
  else if(k==='rush'){META.rushT=Math.max(0,META.rushT)+600;toast('Zoo income ×2 for 10 minutes','good');}
  else if(k==='totem'){rwToggle(false);evStart(evPick());}
  else if(k==='charm'){META.charm++;toast('Golden Charm ready<br><small>Your next gather is Golden or better</small>','good');}
  sfx('reveal',3);}
(function(){
  const b=document.createElement('button');b.id='btnRw';b.className='hudB';b.setAttribute('aria-label','Rewards');b.innerHTML=ic('gift',34)+'<span>Rewards</span><kbd>N</kbd><u></u>';document.body.appendChild(b);
  const bo=document.createElement('div');bo.id='boosts';document.body.appendChild(bo);
  const w=document.createElement('div');w.id='rw';w.innerHTML='<div id="rwBox" role="dialog" aria-label="Rewards"><div id="rwTop"><h2>Rewards</h2><span class="bal" id="rwBal"></span><button id="rwX" class="xBtn" aria-label="Close">✕</button></div><div id="rwTabs" class="tabs"></div><div id="rwBody"></div></div>';document.body.appendChild(w);})();
const rwEl=document.getElementById('rw'),rwBody=document.getElementById('rwBody'),rwBtn=document.getElementById('btnRw'),boostEl=document.getElementById('boosts');
let rwOpen=false,rwTab=0;
function rwReady(){const d=dayNow(),a=[META.dLast!==d?1:0,0,0,0];for(let i=0;i<PTIME.length;i++)if(META.pt>=PTIME[i][0]*60&&!(META.ptC>>i&1))a[1]++;
  if((META.reb|0)<REB_MAX&&coins>=rebNeed(META.reb|0))a[2]=1;return a;}
let rwDotKey='';
function rwDot(){const a=rwReady(),n=a[0]+a[1]+a[2],k=a.join();if(k===rwDotKey)return;rwDotKey=k;rwBtn.classList.toggle('dot',n>0);rwBtn.lastChild.textContent=n||'';if(rwOpen)rwRender();}
function rwToggle(on){rwOpen=on===undefined?!rwOpen:on;rwEl.classList.toggle('open',rwOpen);if(rwOpen){if(document.pointerLockElement)document.exitPointerLock();keysClear();rwRender();sfx('ui');}}
function rwRender(){if(!rwOpen)return;const a=rwReady(),d=dayNow();document.getElementById('rwBal').innerHTML=GEM+fmtN(META.gems);document.querySelector('#rwTop h2').textContent=rwTab===4?'Store':'Rewards';
  document.getElementById('rwTabs').innerHTML=['Daily','Playtime','Rebirth','Boosts','Store'].map((n,i)=>'<button data-t="'+i+'" aria-selected="'+(i===rwTab)+'"'+(a[i]?' class="dot"':'')+'>'+n+'</button>').join('');
  const rIc=r=>ic(r.charm?'spark':r.pot?'clover':r.rush?'bag':r.g?'gem':'coin',38);let h='';
  if(rwTab===0){const can=META.dLast!==d,st=can&&META.dLast===d-1?META.streak:can?0:META.streak-1,pos=((st%7)+7)%7;
    h='<h3>Day '+(can?st+1:META.streak)+' of your streak</h3><p>Come back every day. Miss a day and the streak starts over.</p><div class="rwGrid">';
    DAILY.forEach((r,i)=>{const got=can?i<pos:i<=pos,now=can&&i===pos;h+='<div class="rwC'+(got?' got':'')+(now?' now':'')+(i===6?' top':'')+'"><small>Day '+(i+1)+'</small>'+rIc(r)+'<b>'+r.t+'</b>'+(now?'<button class="jb gold sm" data-daily="1">Claim</button>':'')+'</div>';});
    h+='</div><label id="rwCode"><span>Have a code?</span><input id="rwCodeIn" maxlength="20" placeholder="Type it here" aria-label="Code"><button class="jb sm" data-code="1">Redeem</button></label>';}
  else if(rwTab===1){const m=META.pt/60;h='<h3>'+Math.floor(m)+' minutes played today</h3><p>Rewards unlock as you play. The ladder starts over every day.</p><div class="rwGrid g4">';
    PTIME.forEach(([mn,r],i)=>{const got=META.ptC>>i&1,rdy=!got&&m>=mn;h+='<div class="rwC'+(got?' got':'')+(rdy?' now':'')+(i===7?' top':'')+'"><small>'+mn+' min</small>'+rIc(r)+'<b>'+(r.charm?r.g+' gems + Charm':r.pot?'Luck Potion':r.rush?'Coin Rush':r.g?r.g+' gems':fmtN(r.c)+'+ coins')+'</b>'+(rdy?'<button class="jb gold sm" data-pt="'+i+'">Claim</button>':got?'':'<em>in '+Math.ceil(mn-m)+' min</em>')+'</div>';});h+='</div>';}
  else if(rwTab===2){const r=META.reb|0,need=rebNeed(r),ok=coins>=need&&r<REB_MAX;
    h='<h3>Rebirth '+r+' of '+REB_MAX+'</h3><p>Start the climb again, stronger for good. Your zoo, plants, weapons and Index all stay.</p>'+
      (r>=REB_MAX?'<div class="rwCmp"><div><small>Zoo income</small><b>×'+rebMul().toFixed(1)+'</b></div></div><p>You have reached the final rebirth.</p>':
      '<div class="rwCmp"><div><small>Zoo income now</small><b>×'+rebMul().toFixed(1)+'</b></div>'+ic('arrow',26)+'<div class="to"><small>After rebirth</small><b>×'+(1+0.5*(r+1)).toFixed(1)+'</b><i>and '+(8*(r+1))+'% luck</i></div></div>'+
      '<div class="rwBar"><u style="width:'+Math.min(100,coins/need*100).toFixed(1)+'%"></u><span>'+fmtN(Math.floor(coins))+' of '+fmtN(need)+'</span></div>'+
      '<ul class="rwList"><li class="lose">You give up all your coins and your Attack, Health, Defense, Speed and Luck levels.</li><li>You keep the income boost forever, even while offline, and get '+(20+10*r)+' '+GEM+'.</li></ul>'+
      '<button class="jb gold big" data-reb="1"'+(ok?'':' disabled')+'>'+(ok?'Rebirth now':'Need '+fmtN(need-Math.floor(coins))+' more coins')+'</button>');}
  else if(rwTab===4)h=storeHtml();
  else{h='<h3>Boosts</h3><p>Earn gems from daily rewards, playtime, rebirths and codes.</p>';
    for(const B of BOOSTS){const have=B.k==='charm'?META.charm:META.inv[B.k]|0;
      h+='<div class="rwRow"><div class="tile">'+ic(B.ic,36)+'</div><div><strong>'+B.nm+(have?' <em>'+have+(B.k==='charm'?' ready':' owned')+'</em>':'')+'</strong><span>'+B.d+'</span></div><div class="btns">'+(have&&B.k!=='charm'?'<button class="jb sm" data-use="'+B.k+'">Use</button>':'')+'<button class="jb blue sm" data-buy="'+B.k+'"'+(META.gems>=B.cost?'':' disabled')+'>'+GEM+B.cost+'</button></div></div>';}}
  rwBody.innerHTML=h;const inp=document.getElementById('rwCodeIn');if(inp)inp.addEventListener('keydown',e=>{e.stopPropagation();if(e.key==='Enter')codeTry();});}
function codeTry(){const inp=document.getElementById('rwCodeIn');if(!inp)return;const v=inp.value.trim().toUpperCase();if(!v)return;let hsh=2166136261;for(let i=0;i<v.length;i++){hsh^=v.charCodeAt(i);hsh=Math.imul(hsh,16777619);}const k=String(hsh>>>0),r=CODES[k];
  if(!r){toast('That code is not valid','bad');sfx('no');return;}if(META.codes[k]){toast('You already used that code','bad');sfx('no');return;}META.codes[k]=1;rwGive(r,'Code redeemed');}
function rebirth(){const r=META.reb|0;if(r>=REB_MAX||coins<rebNeed(r))return;coins=0;for(const q of STATS)SHOP.up[q.k]=0;META.reb=r+1;META.gems+=20+10*r;P.hp=Math.min(P.hp,100);eqApply();IDX=null;
  sfx('reveal',9);camShake=0.6;slowT=1.2;rwToggle(false);bigEl.classList.remove('on','cine');void bigEl.offsetWidth;bigEl.style.setProperty('--bc','#ffcf5a');
  document.getElementById('bfTier').textContent='Rebirth '+META.reb;document.getElementById('bfTier').className='';document.getElementById('bfName').textContent='Zoo income ×'+rebMul().toFixed(1)+' forever';document.getElementById('bfOdds').innerHTML='<small>+8% luck and '+(20+10*r)+' gems</small>';document.getElementById('bfNew').style.display='none';
  bigEl.classList.add('on','cine');clearTimeout(bigT);bigT=setTimeout(()=>bigEl.classList.remove('on','cine'),3400);feed(ic('rebirth',16)+youTag()+' reached <b style="color:#ffcf5a">Rebirth '+META.reb+'</b>','#ffcf5a');saveGame();}
rwBtn.addEventListener('click',()=>rwToggle());document.getElementById('rwX').addEventListener('click',()=>rwToggle(false));rwEl.addEventListener('pointerdown',e=>{if(e.target===rwEl)rwToggle(false);});
rwEl.addEventListener('click',e=>{const t=e.target.closest('button');if(!t)return;const D=t.dataset;
  if(D.t!==undefined){rwTab=+D.t;sfx('ui');rwRender();}
  else if(D.daily){const d=dayNow();if(META.dLast===d)return;META.streak=META.dLast===d-1?META.streak+1:1;META.dLast=d;rwGive(DAILY[(META.streak-1)%7],'Day '+META.streak+' reward');rwDotKey='';rwDot();}
  else if(D.pt!==undefined){const i=+D.pt;if(META.ptC>>i&1||META.pt<PTIME[i][0]*60)return;META.ptC|=1<<i;rwGive(PTIME[i][1],'Playtime reward');rwDotKey='';rwDot();}
  else if(D.reb)rebirth();
  else if(D.code)codeTry();
  else if(D.use){if((META.inv[D.use]|0)<1)return;META.inv[D.use]--;boostUse(D.use);saveGame();rwRender();}
  else if(D.buy){const B=BOOSTS.find(b=>b.k===D.buy);if(!B||META.gems<B.cost){sfx('no');return;}META.gems-=B.cost;if(B.k==='charm'||B.k==='totem')boostUse(B.k);else{META.inv[B.k]=(META.inv[B.k]|0)+1;toast(B.nm+' added<br><small>Press Use when you want it</small>','good');sfx('buy');}saveGame();rwRender();}});
addEventListener('keydown',e=>{if(e.code==='KeyN'&&!e.repeat&&!e.metaKey&&!e.ctrlKey&&!(e.target&&/INPUT|TEXTAREA/.test(e.target.tagName))&&!bagOpen&&!eqOpen&&!mapOpen)rwToggle();else if(e.code==='Escape'&&rwOpen)rwToggle(false);});
let rwT=0,boostKey='';
function rwTick(dt){const d=dayNow();if(META.ptDay!==d){META.ptDay=d;META.pt=0;META.ptC=0;}META.pt+=dt;storeTick(dt);if(META.potT>0)META.potT-=dt;if(META.rushT>0)META.rushT-=dt;
  rwT-=dt;if(rwT>0)return;rwT=0.5;rwDot();vipDaily();const f=s=>(s/60|0)+':'+('0'+Math.floor(s%60)).slice(-2);let h='';
  if(META.potT>0)h+='<span>'+ic('clover',16)+'Luck ×2<b>'+f(META.potT)+'</b></span>';if(META.rushT>0)h+='<span>'+ic('bag',16)+'Income ×2<b>'+f(META.rushT)+'</b></span>';if(META.charm>0)h+='<span>'+ic('spark',16)+'Golden Charm'+(META.charm>1?'<b>×'+META.charm+'</b>':'')+'</span>';if(META.reb>0)h+='<span>'+ic('rebirth',16)+'Rebirth '+META.reb+'</span>';
  if(h!==boostKey){boostKey=h;boostEl.innerHTML=h;}}
