
/* =====================================================================
   REWARDS: the reasons to come back and to stay.
   daily streak, playtime ladder (the first 60 minutes of each day), rebirth, gems and boosts, codes.
   Gems are the premium currency: earned here by playing; in the Roblox build the same store is where Robux go.
   ===================================================================== */
const GEM='<span class="gem">💎</span>';
const REB_MAX=18,rebNeed=r=>Math.round(25000*Math.pow(2.6,r)/1000)*1000,rebMul=()=>1+0.5*(META.reb|0);
const dayNow=()=>Math.floor((Date.now()-new Date().getTimezoneOffset()*60000)/86400000);
const DAILY=[{c:500,t:'500+ coins'},{g:5,t:'5 gems'},{c:2500,t:'2,500+ coins'},{g:10,t:'10 gems'},{pot:1,t:'Luck Potion'},{g:20,t:'20 gems'},{g:40,charm:1,t:'40 gems + Golden Charm'}];
const PTIME=[[2,{c:300}],[5,{g:3}],[10,{c:1500}],[15,{g:5}],[20,{pot:1}],[30,{g:10}],[45,{rush:1}],[60,{g:20,charm:1}]];
const BOOSTS=[
  {k:'pot',nm:'Luck Potion',ic:'🍀',cost:25,d:'Luck ×2 for 10 minutes'},
  {k:'rush',nm:'Coin Rush',ic:'💰',cost:25,d:'Zoo income ×2 for 10 minutes'},
  {k:'totem',nm:'Event Totem',ic:'🗿',cost:45,d:'Start a random jungle event right now'},
  {k:'charm',nm:'Golden Charm',ic:'✨',cost:70,d:'Your next gather is Golden or better'}];
const CODES={'1755986404':{g:30,c:2000},'1853987418':{g:15,pot:1}};   // fnv hashes; the codes themselves are handed out with updates
function rwGive(r,why){const got=[];
  if(r.c){const c=Math.max(r.c,Math.round(incomeRate()/5*90*(r.c/500)**0.5));coins+=c;got.push('+'+fmtN(c)+' '+COIN);}
  if(r.g){META.gems+=r.g;got.push('+'+r.g+' '+GEM);}
  if(r.pot){META.inv.pot+=r.pot;got.push('Luck Potion');}if(r.rush){META.inv.rush+=r.rush;got.push('Coin Rush');}if(r.charm){META.charm+=r.charm;got.push('Golden Charm');}
  toast((why?why+' · ':'')+got.join(' · '),'good');sfx('buy');eqRender();saveGame();rwRender();}
function boostUse(k){if(k==='pot'){META.potT=Math.max(0,META.potT)+600;toast('🍀 Luck ×2 for 10 minutes','good');}
  else if(k==='rush'){META.rushT=Math.max(0,META.rushT)+600;toast('💰 Zoo income ×2 for 10 minutes','good');}
  else if(k==='totem'){rwToggle(false);evStart(evPick());}
  else if(k==='charm'){META.charm++;toast('✨ Golden Charm ready · your next gather is Golden or better','good');}
  sfx('reveal',3);}
(function(){const st=document.createElement('style');st.textContent=`
.gem{filter:drop-shadow(0 0 3px #6fd8ff)}
#btnRw{position:fixed;right:calc(16px + env(safe-area-inset-right));bottom:calc(170px + env(safe-area-inset-bottom));z-index:4;width:62px;height:62px;--sc:#ffcf5a;display:block;overflow:visible}
#btnRw b{font-size:24px;margin-top:7px}#btnRw span{font-size:11px}
#btnRw u{position:absolute;right:-5px;top:-5px;min-width:20px;height:20px;border-radius:10px;background:#ff3b55;color:#fff;font:800 12px/20px var(--ui);text-decoration:none;display:none;box-shadow:0 0 8px #ff3b55}
#btnRw.dot u{display:block;animation:rwPulse 1s infinite}@keyframes rwPulse{50%{transform:scale(1.25)}}
body.touch #btnRw{width:54px;height:54px;border-radius:15px;bottom:auto;top:calc(276px + env(safe-area-inset-top))}
body.bagopen #btnRw{opacity:0;pointer-events:none}
#boosts{position:fixed;left:50%;top:calc(128px + env(safe-area-inset-top));transform:translateX(-50%);z-index:5;display:flex;gap:6px;pointer-events:none;font:800 12px var(--ui);white-space:nowrap}
#boosts span{padding:3px 9px;border-radius:999px;background:rgba(8,18,12,.7);border:1.5px solid var(--c);color:var(--c);font-variant-numeric:tabular-nums}
#rw{position:fixed;inset:0;z-index:45;display:none;align-items:center;justify-content:center;background:rgba(2,8,5,.55)}
#rw.open{display:flex}
#rwBox{width:min(720px,96vw);max-height:min(88vh,720px);display:flex;flex-direction:column;border-radius:22px;background:linear-gradient(180deg,#12241a,#0a1510);border:2px solid #ffcf5a;box-shadow:0 0 40px rgba(255,207,90,.25);color:#eaf3ee;font:600 14px/1.4 var(--ui);overflow:hidden}
#rwTop{display:flex;align-items:center;gap:12px;padding:14px 18px 10px}#rwTop h2{margin:0;flex:1;font:900 22px var(--ui);letter-spacing:2px;color:#ffcf5a}
#rwTop .bal{font:800 16px var(--ui);padding:5px 12px;border-radius:999px;background:rgba(111,216,255,.12);border:1.5px solid #6fd8ff;color:#dff6ff}
#rwTop button{width:38px;height:38px;border-radius:12px;border:1.5px solid rgba(255,255,255,.3);background:rgba(255,255,255,.06);color:#fff;font:800 18px var(--ui);cursor:pointer}
#rwTabs{display:flex;gap:6px;padding:0 14px;overflow-x:auto}#rwTabs button{position:relative;flex:1;min-width:86px;padding:9px 6px;border-radius:12px 12px 0 0;border:1.5px solid rgba(255,255,255,.16);border-bottom:none;background:rgba(255,255,255,.04);color:#b9cbc0;font:800 13px var(--ui);cursor:pointer}
#rwTabs button.on{background:rgba(255,207,90,.16);border-color:#ffcf5a;color:#ffe9a8}#rwTabs button.dot:after{content:'';position:absolute;right:7px;top:6px;width:9px;height:9px;border-radius:9px;background:#ff3b55}
#rwBody{padding:14px 16px 18px;overflow-y:auto;border-top:1.5px solid #ffcf5a;min-height:260px}
#rwBody h3{margin:0 0 4px;font:800 17px var(--ui);color:#fff}#rwBody p{margin:0 0 12px;color:#a9bdb0;font-weight:500}
.rwGrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(88px,1fr));gap:8px}
.rwC{position:relative;padding:10px 6px 9px;border-radius:14px;text-align:center;background:rgba(255,255,255,.05);border:1.5px solid rgba(255,255,255,.14);font:700 12.5px/1.25 var(--ui)}
.rwC small{display:block;font:800 10.5px var(--ui);letter-spacing:1px;color:#8fa697;margin-bottom:4px}.rwC b{display:block;font-size:24px;margin-bottom:3px}
.rwC.got{opacity:.42}.rwC.got:after{content:'✓';position:absolute;right:7px;top:4px;color:#9be7a8;font:900 15px var(--ui)}
.rwC.now{border-color:#ffcf5a;background:rgba(255,207,90,.14);box-shadow:0 0 14px rgba(255,207,90,.3)}
.rwBtn{display:inline-block;margin-top:6px;padding:6px 14px;border-radius:10px;border:1.5px solid #9be7a8;background:rgba(155,231,168,.2);color:#e4ffe9;font:800 13px var(--ui);cursor:pointer}
.rwBtn[disabled]{border-color:rgba(255,255,255,.2);background:rgba(255,255,255,.05);color:#8fa697;cursor:default}
.rwBig{font-size:17px;padding:11px 26px;border-color:#ffcf5a;background:linear-gradient(180deg,rgba(255,207,90,.35),rgba(255,150,40,.25));color:#fff3cf;box-shadow:0 0 18px rgba(255,207,90,.3)}
.rwBar{height:14px;border-radius:14px;background:rgba(255,255,255,.1);overflow:hidden;margin:8px 0 4px}.rwBar u{display:block;height:100%;background:linear-gradient(90deg,#ffcf5a,#ff8a3c)}
.rwRow{display:grid;grid-template-columns:44px 1fr auto;gap:12px;align-items:center;padding:10px 12px;border-radius:14px;background:rgba(255,255,255,.05);border:1.5px solid rgba(255,255,255,.12);margin-bottom:8px}
.rwRow>b{font-size:28px;text-align:center}.rwRow strong{display:block;font:800 15px var(--ui);color:#fff}.rwRow span{color:#a9bdb0;font-weight:500}.rwRow em{font-style:normal;color:#ffe9a8;font-weight:800}
.rwStat{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin:10px 0 14px}.rwStat div{padding:10px;border-radius:14px;background:rgba(255,255,255,.05);text-align:center}.rwStat b{display:block;font:900 22px var(--ui);color:#ffcf5a}
#rwCode{display:flex;gap:8px;margin-top:14px}#rwCode input{flex:1;min-width:0;padding:9px 12px;border-radius:10px;border:1.5px solid rgba(255,255,255,.25);background:rgba(0,0,0,.3);color:#fff;font:700 15px var(--ui);letter-spacing:1px;text-transform:uppercase}
@media(max-width:560px){#boosts{top:calc(126px + env(safe-area-inset-top));font-size:11px}#quest{right:auto;left:calc(10px + env(safe-area-inset-left));top:calc(156px + env(safe-area-inset-top));width:min(215px,58vw)}#quest p,#quest .rw{display:none}#feed{top:calc(250px + env(safe-area-inset-top));max-width:58vw}#feed div:nth-last-child(n+3){display:none}#toast{top:calc(340px + env(safe-area-inset-top))!important}.rwStat{grid-template-columns:1fr 1fr 1fr;font-size:12px}}`;
  document.head.appendChild(st);
  const b=document.createElement('button');b.id='btnRw';b.className='skB on';b.setAttribute('aria-label','Rewards');b.innerHTML='<b>🎁</b><span>Rewards</span><u></u>';document.body.appendChild(b);
  const bo=document.createElement('div');bo.id='boosts';document.body.appendChild(bo);
  const w=document.createElement('div');w.id='rw';w.innerHTML='<div id="rwBox" role="dialog" aria-label="Rewards"><div id="rwTop"><h2>REWARDS</h2><span class="bal" id="rwBal"></span><button id="rwX" aria-label="Close">✕</button></div><div id="rwTabs"></div><div id="rwBody"></div></div>';document.body.appendChild(w);})();
const rwEl=document.getElementById('rw'),rwBody=document.getElementById('rwBody'),rwBtn=document.getElementById('btnRw'),boostEl=document.getElementById('boosts');
let rwOpen=false,rwTab=0;
function rwReady(){const d=dayNow(),a=[META.dLast!==d?1:0,0,0,0];for(let i=0;i<PTIME.length;i++)if(META.pt>=PTIME[i][0]*60&&!(META.ptC>>i&1))a[1]++;
  if((META.reb|0)<REB_MAX&&coins>=rebNeed(META.reb|0))a[2]=1;return a;}
let rwDotKey='';
function rwDot(){const a=rwReady(),n=a[0]+a[1]+a[2],k=a.join();if(k===rwDotKey)return;rwDotKey=k;rwBtn.classList.toggle('dot',n>0);rwBtn.lastChild.textContent=n||'';if(rwOpen)rwRender();}
function rwToggle(on){rwOpen=on===undefined?!rwOpen:on;rwEl.classList.toggle('open',rwOpen);if(rwOpen){if(document.pointerLockElement)document.exitPointerLock();keysClear();rwRender();sfx('ui');}}
function rwRender(){if(!rwOpen)return;const a=rwReady(),d=dayNow();document.getElementById('rwBal').innerHTML=fmtN(META.gems)+' '+GEM;
  document.getElementById('rwTabs').innerHTML=['Daily','Playtime','Rebirth','Boosts'].map((n,i)=>'<button data-t="'+i+'" class="'+(i===rwTab?'on ':'')+(a[i]?'dot':'')+'">'+n+'</button>').join('');
  let h='';
  if(rwTab===0){const can=META.dLast!==d,st=can&&META.dLast===d-1?META.streak:can?0:META.streak-1,pos=((st%7)+7)%7;
    h='<h3>Daily reward · day '+(can?st+1:META.streak)+' streak</h3><p>Come back every day. Miss a day and the streak starts over. Day 7 is the big one.</p><div class="rwGrid">';
    DAILY.forEach((r,i)=>{const got=can?i<pos:i<=pos,now=can&&i===pos;h+='<div class="rwC'+(got?' got':'')+(now?' now':'')+'"><small>DAY '+(i+1)+'</small><b>'+(r.charm?'✨':r.pot?'🍀':r.g?'💎':'🪙')+'</b>'+r.t+(now?'<br><button class="rwBtn" data-daily="1">Claim</button>':'')+'</div>';});
    h+='</div><div id="rwCode"><input id="rwCodeIn" maxlength="20" placeholder="ENTER A CODE" aria-label="Code"><button class="rwBtn" data-code="1" style="margin:0">Redeem</button></div>';}
  else if(rwTab===1){const m=META.pt/60;h='<h3>Playtime rewards · '+Math.floor(m)+' min today</h3><p>Stay and play. The ladder resets every day.</p><div class="rwGrid">';
    PTIME.forEach(([mn,r],i)=>{const got=META.ptC>>i&1,rdy=!got&&m>=mn;h+='<div class="rwC'+(got?' got':'')+(rdy?' now':'')+'"><small>'+mn+' MIN</small><b>'+(r.charm?'✨':r.pot?'🍀':r.rush?'💰':r.g?'💎':'🪙')+'</b>'+(r.charm?r.g+' gems + Charm':r.pot?'Luck Potion':r.rush?'Coin Rush':r.g?r.g+' gems':fmtN(r.c)+'+ coins')+(rdy?'<br><button class="rwBtn" data-pt="'+i+'">Claim</button>':got?'':'<br><span style="color:#8fa697">in '+Math.ceil(mn-m)+' min</span>')+'</div>';});h+='</div>';}
  else if(rwTab===2){const r=META.reb|0,need=rebNeed(r),ok=coins>=need&&r<REB_MAX;
    h='<h3>Rebirth '+r+' / '+REB_MAX+'</h3><p>Start the climb again, permanently stronger. Your zoo, plants, weapons and Index all stay.</p>'+
      '<div class="rwStat"><div><b>×'+rebMul().toFixed(1)+'</b>zoo income now</div><div><b>×'+(1+0.5*(r+1)).toFixed(1)+'</b>after rebirth</div><div><b>+'+(8*(r+1))+'%</b>luck after</div></div>'+
      (r>=REB_MAX?'<p>You have reached the final rebirth.</p>':'<div class="rwBar"><u style="width:'+Math.min(100,coins/need*100).toFixed(1)+'%"></u></div><p>'+fmtN(Math.floor(coins))+' / '+fmtN(need)+' '+COIN+'</p>'+
      '<p><b style="color:#ff9a8a">You give up:</b> all your coins and your Attack, Health, Defense, Speed and Luck levels.<br><b style="color:#9be7a8">You gain forever:</b> zoo income ×'+(1+0.5*(r+1)).toFixed(1)+' (also offline), +8% luck, '+(20+10*r)+' '+GEM+'.</p>'+
      '<button class="rwBtn rwBig" data-reb="1"'+(ok?'':' disabled')+'>'+(ok?'REBIRTH':'Need '+fmtN(need-Math.floor(coins))+' more')+'</button>');}
  else{h='<h3>Boosts</h3><p>Gems come from daily rewards, playtime, rebirths and codes.</p>';
    for(const B of BOOSTS){const have=B.k==='charm'?META.charm:META.inv[B.k]|0;
      h+='<div class="rwRow"><b>'+B.ic+'</b><div><strong>'+B.nm+(have?' <em>×'+have+(B.k==='charm'?' ready':'')+'</em>':'')+'</strong><span>'+B.d+'</span></div><div>'+(have&&B.k!=='charm'?'<button class="rwBtn" data-use="'+B.k+'" style="margin:0 6px 0 0">Use</button>':'')+'<button class="rwBtn" data-buy="'+B.k+'" style="margin:0"'+(META.gems>=B.cost?'':' disabled')+'>'+B.cost+' '+GEM+'</button></div></div>';}}
  rwBody.innerHTML=h;const inp=document.getElementById('rwCodeIn');if(inp)inp.addEventListener('keydown',e=>{e.stopPropagation();if(e.key==='Enter')codeTry();});}
function codeTry(){const inp=document.getElementById('rwCodeIn');if(!inp)return;const v=inp.value.trim().toUpperCase();if(!v)return;let hsh=2166136261;for(let i=0;i<v.length;i++){hsh^=v.charCodeAt(i);hsh=Math.imul(hsh,16777619);}const k=String(hsh>>>0),r=CODES[k];
  if(!r){toast('That code is not valid','bad');sfx('no');return;}if(META.codes[k]){toast('You already used that code','bad');sfx('no');return;}META.codes[k]=1;rwGive(r,'Code redeemed');}
function rebirth(){const r=META.reb|0;if(r>=REB_MAX||coins<rebNeed(r))return;coins=0;for(const q of STATS)SHOP.up[q.k]=0;META.reb=r+1;META.gems+=20+10*r;P.hp=Math.min(P.hp,100);eqApply();IDX=null;
  sfx('reveal',9);camShake=0.6;slowT=1.2;rwToggle(false);bigEl.classList.remove('on','cine');void bigEl.offsetWidth;bigEl.style.setProperty('--bc','#ffcf5a');
  document.getElementById('bfTier').textContent='REBIRTH '+META.reb;document.getElementById('bfTier').className='';document.getElementById('bfName').textContent='Zoo income ×'+rebMul().toFixed(1)+' forever';document.getElementById('bfOdds').textContent='+8% luck · +'+(20+10*r)+' gems';document.getElementById('bfNew').style.display='none';
  bigEl.classList.add('on','cine');clearTimeout(bigT);bigT=setTimeout(()=>bigEl.classList.remove('on','cine'),3400);feed('♻️ <b>You</b> reached <b style="color:#ffcf5a">Rebirth '+META.reb+'</b>','#ffcf5a');saveGame();}
rwBtn.addEventListener('click',()=>rwToggle());document.getElementById('rwX').addEventListener('click',()=>rwToggle(false));rwEl.addEventListener('pointerdown',e=>{if(e.target===rwEl)rwToggle(false);});
rwEl.addEventListener('click',e=>{const t=e.target.closest('button');if(!t)return;const D=t.dataset;
  if(D.t!==undefined){rwTab=+D.t;sfx('ui');rwRender();}
  else if(D.daily){const d=dayNow();if(META.dLast===d)return;META.streak=META.dLast===d-1?META.streak+1:1;META.dLast=d;rwGive(DAILY[(META.streak-1)%7],'Day '+META.streak+' reward');rwDotKey='';rwDot();}
  else if(D.pt!==undefined){const i=+D.pt;if(META.ptC>>i&1||META.pt<PTIME[i][0]*60)return;META.ptC|=1<<i;rwGive(PTIME[i][1],'Playtime reward');rwDotKey='';rwDot();}
  else if(D.reb)rebirth();
  else if(D.code)codeTry();
  else if(D.use){if((META.inv[D.use]|0)<1)return;META.inv[D.use]--;boostUse(D.use);saveGame();rwRender();}
  else if(D.buy){const B=BOOSTS.find(b=>b.k===D.buy);if(!B||META.gems<B.cost){sfx('no');return;}META.gems-=B.cost;if(B.k==='charm'||B.k==='totem')boostUse(B.k);else{META.inv[B.k]=(META.inv[B.k]|0)+1;toast(B.nm+' added · press Use when you want it','good');sfx('buy');}saveGame();rwRender();}});
addEventListener('keydown',e=>{if(e.code==='KeyN'&&!e.repeat&&!e.metaKey&&!e.ctrlKey&&!(e.target&&/INPUT|TEXTAREA/.test(e.target.tagName))&&!bagOpen&&!eqOpen&&!mapOpen)rwToggle();else if(e.code==='Escape'&&rwOpen)rwToggle(false);});
let rwT=0,boostKey='';
function rwTick(dt){const d=dayNow();if(META.ptDay!==d){META.ptDay=d;META.pt=0;META.ptC=0;}META.pt+=dt;if(META.potT>0)META.potT-=dt;if(META.rushT>0)META.rushT-=dt;
  rwT-=dt;if(rwT>0)return;rwT=0.5;rwDot();const f=s=>(s/60|0)+':'+('0'+Math.floor(s%60)).slice(-2);let h='';
  if(META.potT>0)h+='<span style="--c:#9be7a8">🍀 Luck ×2 · '+f(META.potT)+'</span>';if(META.rushT>0)h+='<span style="--c:#ffcf5a">💰 Income ×2 · '+f(META.rushT)+'</span>';if(META.charm>0)h+='<span style="--c:#ffd23f">✨ Golden Charm'+(META.charm>1?' ×'+META.charm:'')+'</span>';if(META.reb>0)h+='<span style="--c:#ffb36b">♻️ '+META.reb+'</span>';
  if(h!==boostKey){boostKey=h;boostEl.innerHTML=h;}}
