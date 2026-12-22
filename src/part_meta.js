
/* =====================================================================
   META: the collecting game on top of the island.
   variants (a second roll on every gather), luck, timed jungle events, the big-find moment and the
   server feed, the Index with titles and rewards, and the first-minutes guide.
   There is no player-versus-player anywhere: weapons are for wild animals only.
   ===================================================================== */
const TIERP=[0.6969,0.21,0.065,0.0168,0.008,0.0024,0.0008,0.0001];
const cMix=(h,t,k)=>{const r=h>>16&255,g=h>>8&255,b=h&255,R=t>>16&255,G=t>>8&255,B=t&255;return(Math.round(r+(R-r)*k)<<16)|(Math.round(g+(G-g)*k)<<8)|Math.round(b+(B-b)*k);};
const cLum=h=>((h>>16&255)*0.3+(h>>8&255)*0.59+(h&255)*0.11)/255;
const cRamp=(h,lo,hi)=>cMix(lo,hi,Math.min(1,cLum(h)*1.25));
function cHue(d){d=((d%360)+360)%360;const c=n=>{const k=(n+d/30)%12;return Math.round(255*(0.55-0.45*Math.max(-1,Math.min(k-3,9-k,1))));};return(c(0)<<16)|(c(8)<<8)|c(4);}
// n = "1 in n" on an ordinary day. mul = how many times the plain plant's income it earns. ev = only during that event.
const MUT=[null,
  {nm:'Shiny',mul:2,n:25,css:'#dff6ff',tint:h=>cMix(h,0xffffff,0.42),glow:0xe8fbff},
  {nm:'Shocked',mul:3,n:10,ev:'monsoon',css:'#6fe6ff',tint:h=>cMix(cRamp(h,0x0a3a6a,0x9ff4ff),h,0.25),glow:0x6fe6ff},
  {nm:'Golden',mul:5,n:150,css:'#ffd23f',tint:h=>cRamp(h,0x7a4a00,0xffe066),glow:0xffc21a},
  {nm:'Bloodlit',mul:6,n:14,ev:'blood',css:'#ff4460',tint:h=>cRamp(h,0x3a0008,0xff5a6a),glow:0xff2a44},
  {nm:'Starstruck',mul:10,n:18,ev:'star',css:'#9db4ff',tint:h=>cRamp(h,0x0a1050,0xdfe8ff),glow:0x8fa8ff},
  {nm:'Rainbow',mul:20,n:2000,css:'var(--rb)',tint:(h,x,y,z)=>cMix(cHue(x*23+y*37+z*17),h,0.18),glow:0xff7ad9},
  {nm:'Void',mul:60,n:15000,css:'#b48cff',tint:h=>cRamp(h,0x05000c,0x7a3cff),glow:0x7a3cff}];
const MUL=m=>m?MUT[m].mul:1;
const mutPut=(put,m)=>!m?put:(kind,x,y,z,sx,sy,sz,hex,...r)=>put(kind,x,y,z,sx,sy,sz,typeof hex==='number'?MUT[m].tint(hex,x,y,z):hex,...r);
const mutSpan=m=>m?'<span class="mu" style="'+(MUT[m].css.startsWith('var')?'background:'+MUT[m].css+';-webkit-background-clip:text;background-clip:text;color:transparent':'color:'+MUT[m].css)+'">'+MUT[m].nm+'</span> ':'';
const oddsOf=(rar,m)=>Math.round((1/TIERP[rar])*(m?MUT[m].n:1));
const fmtN=n=>n>=1e9?(n/1e9).toFixed(n<1e10?1:0)+'B':n>=1e6?(n/1e6).toFixed(n<1e7?1:0)+'M':n.toLocaleString();

/* ---------- what you carry, what stands on each bed, what you have ever found ---------- */
const invMu={},plotMu=[],foundMu={};
const META={g:0,tut:0,tutDone:false,claim:{},best:0,bestNm:'',title:0,gems:0,reb:0,potT:0,rushT:0,charm:0,inv:{pot:0,rush:0},dLast:0,streak:0,pt:0,ptC:0,ptDay:0,codes:{},pass:{},starter:0,gildOff:0,vipDay:0,played:0,offD:0,offN:0,offX:{}};
const muCount=sp=>{const a=invMu[sp];let n=0;if(a)for(let m=1;m<MUT.length;m++)n+=a[m]|0;return n;};
const muBest=sp=>{const a=invMu[sp];let b=0;if(a)for(let m=1;m<MUT.length;m++)if((a[m]|0)>0&&MUL(m)>MUL(b))b=m;return b;};
function muGive(sp,m){if(!m)return;const a=invMu[sp]||(invMu[sp]=[]);a[m]=(a[m]|0)+1;}
function muTake(sp){const m=muBest(sp);if(m){invMu[sp][m]--;}return m;}
function muFix(){for(const k in invMu){const have=inv[k]|0;let over=muCount(k)-have;for(let m=1;m<MUT.length&&over>0;m++){const a=invMu[k],c=Math.min(over,a[m]|0);a[m]=(a[m]|0)-c;over-=c;}if(!have)delete invMu[k];}}
function muText(sp){const a=invMu[sp];if(!a||!muCount(sp))return'';let h=[];for(let m=MUT.length-1;m>0;m--)if((a[m]|0)>0)h.push(a[m]+' '+mutSpan(m).trim()+' (×'+MUT[m].mul+')');return'<b>Variants: '+h.join(', ')+'.</b> The best one is planted first. ';}
const plotVal=i=>plotSp[i]>=0?SPECIES[plotSp[i]].val*MUL(plotMu[i]|0):0;

/* ---------- luck ---------- */
const isGath=s=>!s.misc&&!s.retired&&!s.animal&&!s.fish;
let IDX=null;
function idxCalc(){const tot=[0,0,0,0,0,0,0,0],got=[0,0,0,0,0,0,0,0];let all=0,have=0,vars=0;
  SPECIES.forEach((s,i)=>{if(s.misc||s.retired)return;all++;if(found[i])have++;if(isGath(s)){tot[s.rar]++;if(found[i])got[s.rar]++;}});
  for(const k in foundMu){let b=foundMu[k]|0;while(b){vars+=b&1;b>>=1;}}
  let ti=0;for(let i=0;i<TITLES.length;i++)if(have>=Math.ceil(TITLES[i].f*all))ti=i;
  let tl=0;for(let r=0;r<8;r++)if(META.claim[r])tl+=TIERLUCK[r];
  IDX={tot,got,all,have,vars,ti,bonus:TITLES[ti].luck+tl+Math.floor(vars/3)};return IDX;}
const TITLES=[{nm:'Newcomer',f:0,luck:0},{nm:'Forager',f:0.02,luck:3},{nm:'Collector',f:0.06,luck:6},{nm:'Botanist',f:0.12,luck:10},{nm:'Naturalist',f:0.2,luck:15},
  {nm:'Explorer',f:0.32,luck:22},{nm:'Curator',f:0.48,luck:30},{nm:'Jungle Legend',f:0.68,luck:42},{nm:'Keeper of the Island',f:0.9,luck:60},{nm:'Living Index',f:1,luck:100}];
const TIERLUCK=[2,4,6,10,15,20,30,50],TIERCOIN=[500,4000,20000,80000,300000,1200000,5000000,25000000];
const luckMul=()=>(1+(SHOP.up.luck|0)/100)*(1+(IDX||idxCalc()).bonus/100)*(EV.cur&&EV.cur.luck||1)*(1+0.08*(META.reb|0))*(META.potT>0?2:1)*(META.pass.luck?1.25:1);
// tier of a plant that grows back: every tier above Common is `luck` times likelier (capped), an event can lift the top tiers further
// chance of each tier: every tier above Common is multiplied by luck (at most x3), an event multiplies its own tiers again, Common gives way.
// if that would pass 100%, the tiers the event does not lift give way next, so an event's multiplier is always the real one
function oddsTier(L,e){L=Math.min(3,L);const p=[0];let up=0,lo=0;for(let k=1;k<8;k++){const b=e&&e.tb&&k>=e.minT;p[k]=TIERP[k]*L*(b?e.tb:1);if(b)up+=p[k];else lo+=p[k];}
  if(up+lo>1){const f=Math.max(0,1-up)/lo;for(let k=1;k<8;k++)if(!(e&&e.tb&&k>=e.minT))p[k]*=f;lo*=f;}p[0]=Math.max(0,1-up-lo);return p;}
function tierRoll(){const p=oddsTier(luckMul(),EV.cur);let v=Math.random();for(let k=7;k>0;k--){if(v<p[k])return k;v-=p[k];}return 0;}
function mutRoll(){const L=luckMul(),e=EV.cur;let best=0;
  for(let m=1;m<MUT.length;m++){const M=MUT[m];let p;if(M.ev){if(!e||e.k!==M.ev)continue;p=1/M.n;}else p=(1/M.n)*(e&&e.mutK&&e.mutK[m]||1);
    if(Math.random()<Math.min(0.5,p*L)&&MUL(m)>MUL(best))best=m;}
  if(META.g===0&&MUL(best)<5)best=3;   // the very first gather of a new player is Golden: the hook
  if(META.charm>0){META.charm--;if(MUL(best)<5)best=3;}return best;}

/* ---------- HUD pieces made here: event bar, server feed, big find, guide ---------- */
(function(){
  const mk=(id,html)=>{const d=document.createElement('div');d.id=id;d.innerHTML=html||'';document.body.appendChild(d);return d;};
  mk('evBar','<b></b><i></i><u></u>');mk('feed');mk('bigFind','<div id="bfTier"></div><div id="bfName"></div><div id="bfOdds"></div><div id="bfNew"></div>');
  mk('quest');const tn=mk('evTint');tn.style.cssText='position:fixed;inset:0;pointer-events:none;opacity:0;z-index:1';})();
const evBar=document.getElementById('evBar'),feedEl=document.getElementById('feed'),bigEl=document.getElementById('bigFind'),questEl=document.getElementById('quest'),tintEl=document.getElementById('evTint');
// the feed is what every player on the server reads: big finds and events. (Here you are the only one on it.)
function feed(html,col){const d=document.createElement('div');d.innerHTML=html;if(col)d.style.setProperty('--fc',col);feedEl.appendChild(d);while(feedEl.children.length>4)feedEl.firstChild.remove();
  setTimeout(()=>{d.style.opacity='0';setTimeout(()=>d.remove(),650);},14000);}

/* ---------- the find: every gather is a roll ---------- */
let slowT=0,bigT=null;
const slowK=raw=>{if(slowT<=0)return 1;slowT-=raw;return slowT>0.45?0.22:0.22+0.78*(1-Math.max(0,slowT)/0.45);};
function findShow(i,m,first,firstVar){const sp=SPECIES[i],N=oddsOf(sp.rar,m),col=m&&MUL(m)>=5?MUT[m].css.startsWith('var')?'#ff7ad9':MUT[m].css:RARCSS[sp.rar],nm=mutSpan(m)+sp.nm;
  if(N>META.best){META.best=N;META.bestNm=(m?MUT[m].nm+' ':'')+sp.nm;}
  const val=sp.val*MUL(m);
  toast('+1 '+nm+' <span class="r'+sp.rar+'">'+RAR[sp.rar]+'</span>'+(first?' <i class="nw">New</i>':firstVar?' <i class="nw">New variant</i>':'')+(N>=10?'<br><small>1 in '+fmtN(N)+'</small>':''),first||firstVar||m?'good':'');
  if(N<100&&!(first&&META.g<=1))return;
  feed(ic('star',16)+youTag()+' found '+nm+' <span class="r'+sp.rar+'">'+RAR[sp.rar]+'</span> <small>1 in '+fmtN(N)+'</small>',col);
  const cine=N>=1000||sp.rar>=5;bigEl.classList.remove('on','cine');void bigEl.offsetWidth;bigEl.style.setProperty('--bc',col);
  document.getElementById('bfTier').innerHTML=m&&MUL(m)>=5?MUT[m].nm:RAR[sp.rar];document.getElementById('bfTier').className=m&&MUT[m].css.startsWith('var')?'r7':'';
  document.getElementById('bfName').innerHTML=nm+(m&&MUL(m)>=5?' <span class="r'+sp.rar+'">'+RAR[sp.rar]+'</span>':'');
  document.getElementById('bfOdds').innerHTML='1 in '+N.toLocaleString()+'<small>earns '+fmtN(val)+' every 5 s</small>';const nw=document.getElementById('bfNew');nw.textContent=first?'New in your Index':firstVar?'New variant':'';nw.style.display=first||firstVar?'':'none';
  bigEl.classList.add('on');if(cine)bigEl.classList.add('cine');clearTimeout(bigT);bigT=setTimeout(()=>bigEl.classList.remove('on','cine'),cine?3400:2400);
  sfx('reveal',Math.min(9,sp.rar+(m?2:0)+(cine?1:0)));if(cine){slowT=1.5;camShake=Math.max(camShake,0.55);}}

/* ---------- jungle events ---------- */
const EVENTS={
  monsoon:{k:'monsoon',nm:'Monsoon',ic:'rain',c:'#6fe6ff',w:4,luck:1.5,regrow:3,burst:28,d:'Luck ×1.5, plants regrow 3× faster, Shocked variants appear',
    look:{sun:0xbfd0e0,si:0.5,hi:0.7,hc:0xa8b8c8,vg:'40,60,80',fog:0x8fa3ad,hor:0x9fb1b8,zen:0x55697a},rain:[0x9fd8ff,520,1]},
  golden:{k:'golden',nm:'Golden Hour',ic:'sun',c:'#ffd23f',w:4,inc:2,mutK:{3:12},burst:20,d:'Zoo income ×2, Golden variants 12× likelier',
    look:{sun:0xffa040,si:1.15,hi:0.9,hc:0xffd9a0,vg:'255,170,40',fog:0xf1c98a,hor:0xf6cf96,zen:0x5a8fc9}},
  blood:{k:'blood',nm:'Blood Moon',ic:'moon',c:'#ff4460',w:2,tb:6,minT:3,sure:2,burst:30,d:'Legendary and rarer plants ×6, Bloodlit variants appear',
    look:{sun:0xff6a55,si:0.75,hi:0.55,hc:0xe8a0a0,vg:'120,0,20',fog:0x5a1c22,hor:0x6a2026,zen:0x1a0a14}},
  star:{k:'star',nm:'Starfall',ic:'comet',c:'#9db4ff',w:1,tb:25,minT:5,sure:1,burst:26,d:'Celestial and rarer plants ×25, Starstruck variants appear',
    look:{sun:0x8fa4ff,si:0.6,hi:0.42,hc:0x7f90ff,vg:'20,30,140',fog:0x1c2450,hor:0x283070,zen:0x060a24},rain:[0xdfe8ff,60,0]}};
const EV={cur:null,t:0,next:150,k:0,look:null,n:0};
const evLook=(function(){const hemi=scene.children.find(o=>o.isHemisphereLight),B={sun:sun.color.clone(),si:sun.intensity,hi:hemi?hemi.intensity:1,hc:hemi?hemi.color.clone():null,fog:scene.fog.color.clone(),hor:sky.material.uniforms.uHor.value.clone(),zen:sky.material.uniforms.uZen.value.clone()},c=new THREE.Color();
  return function(L,k){if(!L)return;sun.color.copy(B.sun).lerp(LC(L.sun),k);sun.intensity=B.si*(1+(L.si-1)*k);if(hemi){hemi.intensity=B.hi*(1+(L.hi-1)*k);hemi.color.copy(B.hc).lerp(LC(L.hc),k);}tintEl.style.opacity=(k*0.9).toFixed(2);if(tintEl._v!==L.vg){tintEl._v=L.vg;tintEl.style.background='radial-gradient(ellipse at 50% 45%,rgba('+L.vg+',.04) 35%,rgba('+L.vg+',.3) 100%)';}
    scene.fog.color.copy(B.fog).lerp(c.setHex(L.fog),k);sky.material.uniforms.uHor.value.copy(B.hor).lerp(c.setHex(L.hor),k);sky.material.uniforms.uZen.value.copy(B.zen).lerp(c.setHex(L.zen),k);};})();
// rain and falling stars: one LineSegments around the camera
const rainFx=(function(){const MAX=520,pos=new Float32Array(MAX*6),sd=new Float32Array(MAX*3),geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.BufferAttribute(pos,3));
  const mat=new THREE.LineBasicMaterial({color:0xffffff,transparent:true,opacity:0.5,fog:false,depthWrite:false}),ln=new THREE.LineSegments(geo,mat);ln.frustumCulled=false;ln.visible=false;scene.add(ln);
  for(let i=0;i<MAX*3;i++)sd[i]=Math.random();
  return function(R,k,t){if(!R||k<=0.02){ln.visible=false;return;}ln.visible=true;mat.color.setHex(R[0]);mat.opacity=(R[2]?0.42:0.9)*k;const n=Math.min(MAX,R[1]);geo.setDrawRange(0,n*2);const cx=camera.position.x,cy=camera.position.y,cz=camera.position.z;
    for(let i=0;i<n;i++){const a=sd[i*3],b=sd[i*3+1],c=sd[i*3+2],o=i*6;
      if(R[2]){const x=cx+(a-0.5)*120,z=cz+(b-0.5)*120,y=cy+40-((c*70+t*(55+a*20))%70);pos[o]=x;pos[o+1]=y;pos[o+2]=z;pos[o+3]=x+0.5;pos[o+4]=y-2.6;pos[o+5]=z+0.2;}
      else{const u=(c+t*(0.12+a*0.1))%1,x=cx+(a-0.5)*1800+u*380,z=cz+(b-0.5)*1800,y=cy+520-u*430-a*120;pos[o]=x;pos[o+1]=y;pos[o+2]=z;pos[o+3]=x-34;pos[o+4]=y+38;pos[o+5]=z;}}
    geo.attributes.position.needsUpdate=true;};})();
const evInc=()=>(EV.cur&&EV.cur.inc||1)*(META.rushT>0?2:1),evRegrow=()=>EV.cur&&EV.cur.regrow||1;
function evStart(k){const e=EVENTS[k];if(!e)return;if(EV.cur)evEnd(true);EV.cur=e;EV.look=e.look;EV.rain=e.rain;EV.t=240;EV.n++;
  for(let i=0;i<e.burst;i++)gRespawn({near:true,ev:true,t:i<(e.sure|0)?e.minT:0});gDirty=true;
  sfx('reveal',6);toast('<b style="color:'+e.c+'">'+e.nm+'</b> has begun<br><small>'+e.d+' for 4 minutes</small>','good');
  feed(ic(e.ic,16)+'<b style="color:'+e.c+'">'+e.nm+'</b> began. '+e.burst+' plants sprouted near you',e.c);evHud(true);}
function evEnd(quiet){const e=EV.cur;if(!e)return;EV.cur=null;EV.next=360+Math.random()*180;let n=0;for(const s of GSP.filter(s=>s.ev)){gUnlist(s);n++;}gDirty=true;
  if(!quiet){toast(e.nm+' is over','');feed(ic(e.ic,16)+e.nm+' ended'+(n?'. '+n+' event plants withered':''),'#8aa');}evHud(true);}
let evKey='';
function evHud(force){const e=EV.cur,sec=Math.max(0,Math.ceil(e?EV.t:EV.next)),tm=(sec/60|0)+':'+('0'+sec%60).slice(-2),key=(e?e.k:'-')+tm;if(key===evKey&&!force)return;evKey=key;
  evBar.classList.toggle('live',!!e);if(e){evBar.style.setProperty('--ec',e.c);if(evBar._e!==e.k){evBar._e=e.k;evBar.children[0].innerHTML=ic(e.ic,22)+e.nm;evBar.children[1].textContent=e.d;}evBar.children[2].textContent=tm;}
  else{if(evBar._e!=='-'){evBar._e='-';evBar.children[0].innerHTML='';evBar.children[1].textContent='Next jungle event in';}evBar.children[2].textContent=tm;}}
function evPick(){let T=0;for(const k in EVENTS)T+=EVENTS[k].w;let u=Math.random()*T;for(const k in EVENTS){u-=EVENTS[k].w;if(u<=0)return k;}return'monsoon';}
function metaUpdate(dt,t){
  if(EV.cur){EV.t-=dt;if(EV.t<=0)evEnd();}else if(META.tutDone||META.tut>=3){EV.next-=dt;if(EV.next<=0)evStart(evPick());}
  const target=EV.cur?1:0,was=EV.k;if(EV.k!==target)EV.k+=Math.sign(target-EV.k)*Math.min(Math.abs(target-EV.k),dt/3);if(EV.k>0||was>0)evLook(EV.look,EV.k*EV.k*(3-2*EV.k));
  rainFx(EV.rain,EV.k,t);evHud();tutTick(dt);rwTick(dt);}

/* ---------- Index: progress, titles, tier rewards ---------- */
function indexHead(){META.sawIdx=true;const X=idxCalc(),T=TITLES[X.ti],nx=TITLES[X.ti+1];
  let h='<div id="ixHead"><div class="ttl"><b>'+T.nm+'</b><span>'+X.have+' of '+X.all+' species, '+X.vars+(X.vars===1?' variant':' variants')+'</span><em>'+ic('clover',18)+'Luck +'+X.bonus+'% from your Index</em>'+
    (nx?'<span style="flex-basis:100%">Next title: <b>'+nx.nm+'</b> at '+Math.ceil(nx.f*X.all)+' species (+'+nx.luck+'% luck). Every 3 variants add 1% luck.'+(META.best?' Best find: '+META.bestNm+', 1 in '+fmtN(META.best)+'.':'')+'</span>':'')+'</div>';
  for(let r=0;r<8;r++){if(!X.tot[r])continue;const full=X.got[r]>=X.tot[r];
    h+='<div class="tr" style="--rc:'+RARCSS[r]+'"><span class="r'+r+'">'+RAR[r]+'</span><div class="bar"><u style="width:'+(X.got[r]/X.tot[r]*100).toFixed(0)+'%"></u></div>'+
      (META.claim[r]?'<small>'+ic('check',14)+'+'+TIERLUCK[r]+'% luck</small>':full?'<button class="jb gold sm" data-claim="'+r+'">Claim '+fmtN(TIERCOIN[r])+' '+COIN+' and '+TIERLUCK[r]+'% luck</button>':'<small>'+X.got[r]+' of '+X.tot[r]+' plants for '+fmtN(TIERCOIN[r])+' '+COIN+' and '+TIERLUCK[r]+'% luck</small>')+'</div>';}
  return h+'</div>';}
function varBadges(i){if(!isGath(SPECIES[i]))return'';const b=foundMu[i]|0;let h='<div class="vr">';for(let m=1;m<MUT.length;m++)h+='<i class="'+(b>>m&1?'on':'')+'" style="--c:'+(MUT[m].css.startsWith('var')?'#ff7ad9':MUT[m].css)+'">'+MUT[m].nm+' ×'+MUT[m].mul+'</i>';return h+'</div>';}
document.getElementById('codexPanel').addEventListener('click',e=>{const b=e.target.closest('[data-claim]');if(!b)return;const r=+b.dataset.claim,X=idxCalc();if(META.claim[r]||X.got[r]<X.tot[r])return;
  META.claim[r]=1;coins+=TIERCOIN[r];IDX=null;sfx('reveal',r+2);toast('Every '+RAR[r]+' plant found<br><small>+'+fmtN(TIERCOIN[r])+' '+COIN+' and +'+TIERLUCK[r]+'% luck forever</small>','good');feed(ic('book',16)+youTag()+' completed the '+RAR[r]+' Index',RARCSS[r]);eqRender();saveGame();});
function titleCheck(){const old=META.title;IDX=null;const X=idxCalc();if(X.ti>old){META.title=X.ti;const T=TITLES[X.ti];toast('New title: <b style="color:#ffcf5a">'+T.nm+'</b><br><small>Luck +'+T.luck+'%</small>','good');feed(ic('medal',16)+youTag()+' earned the title <b style="color:#ffcf5a">'+T.nm+'</b>','#ffcf5a');sfx('reveal',4);}}

/* ---------- the first minutes: one step at a time, with an arrow ---------- */
const isTouch=()=>document.body.classList.contains('touch');
// how to do the main action, in the words of the device being played on
const doIt=()=>isTouch()?'tap the green button':'right click (or press '+keyName(KB.act)+')',keyB=k=>'<kbd>'+keyName(KB[k])+'</kbd>';
const bedsN=()=>plotSp.filter(v=>v>=0).length,homeAt=()=>BASE.built?{x:BASE.x,z:BASE.z}:null;
const inHand='Press its number on the bar below to hold it. ';
// el: the button to light up for this step
const TUT=[
  {t:'Build your zoo',p:()=>'Walk to flat, open ground. When the outline turns green, '+doIt()+'.',rw:50,ok:()=>BASE.built||ZP.owned||BASE.t>=0},
  {t:'Pick a plant',p:()=>'Follow the arrow to a plant. Stand next to it and '+doIt()+'.',rw:50,ok:()=>META.g>=1,at:()=>nearG()},
  {t:'Plant it in your zoo',p:()=>(held<0?inHand:'')+'Go home, stand at an empty soil bed and '+doIt()+'. It then pays you coins every 5 seconds.',rw:100,ok:()=>bedsN()>0,at:homeAt},
  {t:'Learn the hotkeys',p:()=>(mLocked()?'Click the mouse wheel to free the cursor. ':'')+(setWrap.classList.contains('open')?'Now click Keys and read the list. You can change any key there.':'Click the gear on the right, then Keys. Read the list, then close it.'),rw:150,skip:isTouch,ok:()=>META.sawKeys&&!ctrlBox.classList.contains('open'),el:()=>setWrap.classList.contains('open')?'btnHB':'btnSet'},
  {t:()=>'Fill 3 beds ('+bedsN()+' of 3)',p:()=>held>=0?'Take this plant home and put it in an empty bed.':'Pick more plants and plant them the same way. A beam of light marks a rare one.',rw:250,ok:()=>bedsN()>=3,at:()=>held>=0&&BASE.built?homeAt():nearG()},
  {t:'Buy 1 Luck',p:()=>{const c=statCost(STATS.find(x=>x.k==='luck'),0);return coins<c&&!eqOpen?'You need '+c+' coins. Your zoo is earning them, so keep planting.':(isTouch()?'Tap Shop':'Press '+keyB('shop')+' for the Shop')+', scroll down to Luck and buy one. Luck brings rarer plants.';},rw:300,ok:()=>(SHOP.up.luck|0)>=1,el:()=>'eqBar'},
  {t:'Open your Index',p:()=>(isTouch()?'Tap Bag':'Press '+keyB('bag')+' for your Backpack')+', then choose Index. Every new species you find is listed there.',rw:300,ok:()=>META.sawIdx,el:()=>'btnBag'},
  {t:'Claim your daily reward',p:()=>(isTouch()?'Tap Rewards':'Press <kbd>N</kbd> for Rewards')+' and claim Day 1. Come back tomorrow for Day 2.',rw:200,ok:()=>META.dLast===dayNow(),el:()=>'btnRw'}];
function nearG(){let b=null,bd=1e9;for(const s of GSP){const d=(s.x-P.x)*(s.x-P.x)+(s.z-P.z)*(s.z-P.z);if(d<bd){bd=d;b=s;}}return b;}
let tutT=0,tutKey='',tutHold=0;const tutV=new THREE.Vector3();
let tutEl=null;function tutGlow(id){if(id===tutEl)return;if(tutEl)document.getElementById(tutEl).classList.remove('tutGlow');tutEl=id;if(id)document.getElementById(id).classList.add('tutGlow');}
// the note sits in the gap between the coin counter and the Map button; where that gap is too small (phones) the sheet's own place is used
function tutPlace(){const a=document.getElementById('coins').getBoundingClientRect(),b=document.getElementById('btnMap').getBoundingClientRect(),l=a.right+16,w=Math.min(520,b.left-18-l),wide=w>=270;
  questEl.classList.toggle('wide',wide);questEl.style.left=wide?Math.round(l+(b.left-18-l-w)/2)+'px':'';questEl.style.width=wide?Math.round(w)+'px':'';}
function tutTick(dt){document.body.classList.toggle('guide',!META.tutDone);if(META.tutDone){if(questEl.classList.contains('on')&&tutHold<=0)questEl.classList.remove('on');tutHold-=dt;return;}
  tutT-=dt;if(tutT>0)return;tutT=0.2;tutPlace();if(tutHold>0){tutHold-=0.2;return;}
  while(TUT[META.tut]&&TUT[META.tut].skip&&TUT[META.tut].skip())META.tut++;
  const S=TUT[META.tut],T=S&&(typeof S.t==='function'?S.t():S.t);tutGlow(S&&S.el&&!S.ok()?S.el():null);if(!S){META.tutDone=true;saveGame();return;}
  if(S.ok()){coins+=S.rw;META.tut++;sfx('buy');questEl.classList.remove('done');void questEl.offsetWidth;questEl.classList.add('done','on');
    const last=META.tut>=TUT.length;questEl.innerHTML='<h5>Step '+META.tut+' of '+TUT.length+'</h5><i class="stamp">'+(last?'All done':'Done')+'</i><b>'+T+'</b><p>'+(last?'You know the basics. Jungle events start every few minutes, so watch the bar at the top.':'You earned '+S.rw+' '+COIN)+'</p>';
    tutKey='';tutHold=last?6:1.6;tutGlow(null);if(last)META.tutDone=true;eqRender();saveGame();return;}
  const tg=S.at&&S.at();let go='';
  if(tg){const dx=tg.x-P.x,dz=tg.z-P.z,d=Math.hypot(dx,dz);camera.getWorldDirection(tutV);const fx=tutV.x,fz=tutV.z,ang=Math.atan2(dx*-fz+dz*fx,dx*fx+dz*fz);
    go='<div class="go"><span style="transform:rotate('+ang.toFixed(2)+'rad)">'+ic('arrow',24)+'</span>'+(d<12?'Right here':Math.round(d/3)+' m away')+'</div>';}
  const h='<h5>Step '+(META.tut+1)+' of '+TUT.length+'<span class="rw">Reward '+S.rw+' '+COIN+'</span></h5><b>'+T+'</b>'+go+'<p>'+S.p()+'</p>';
  if(h===tutKey)return;tutKey=h;questEl.classList.add('on');questEl.innerHTML=h;}

/* ---------- saving (by species name, so a changed species list never scrambles it) ---------- */
function metaSave(){const mu={},fm={};for(const k in invMu)if(muCount(k)>0)mu[SPECIES[k].nm]=invMu[k].map(v=>v|0);for(const k in foundMu)if(foundMu[k])fm[SPECIES[k].nm]=foundMu[k];
  return{mu,fm,pm:plotMu.map(v=>v|0),g:META.g,tut:META.tut,td:META.tutDone?1:0,cl:META.claim,best:META.best,bn:META.bestNm,ti:META.title,gm:META.gems,rb:META.reb,pT:Math.max(0,META.potT)|0,rT:Math.max(0,META.rushT)|0,ch:META.charm,bi:META.inv,dl:META.dLast,sk:META.streak,pt:META.pt|0,pc:META.ptC,pd:META.ptDay,cd:META.codes,ps:META.pass,st:META.starter,gf:META.gildOff,vd:META.vipDay,pl:META.played|0,od:META.offD,on:META.offN,ox:META.offX};}
function metaLoad(){let d=null;try{d=JSON.parse(localStorage.getItem('jungle-island-save-v2')||'null');}catch(_){ }const m=d&&d.meta;
  if(!m){if(d&&d.base&&d.base.built&&(d.base.plots||[]).some(v=>v>=0)){META.tutDone=true;META.tut=TUT.length;}IDX=null;META.title=idxCalc().ti;return;}
  const at={};SPECIES.forEach((s,i)=>{if(!(s.nm in at))at[s.nm]=i;});
  for(const n in m.mu||{})if(n in at)invMu[at[n]]=(m.mu[n]||[]).map(v=>Math.max(0,v|0)).slice(0,MUT.length);for(const n in m.fm||{})if(n in at)foundMu[at[n]]=m.fm[n]|0;
  (m.pm||[]).forEach((v,i)=>{if(i<PLOT_N&&plotSp[i]>=0&&MUT[v|0])plotMu[i]=v|0;});
  META.g=m.g|0;META.tut=Math.max(0,m.tut|0);META.tutDone=!!m.td;META.claim=m.cl||{};META.best=+m.best||0;META.bestNm=m.bn||'';META.gems=Math.max(0,m.gm|0);META.reb=Math.min(18,Math.max(0,m.rb|0));META.potT=m.pT|0;META.rushT=m.rT|0;META.charm=Math.max(0,m.ch|0);META.inv={pot:(m.bi&&m.bi.pot)|0,rush:(m.bi&&m.bi.rush)|0};META.dLast=m.dl|0;META.streak=m.sk|0;META.pt=m.pt|0;META.ptC=m.pc|0;META.ptDay=m.pd|0;META.codes=m.cd||{};META.pass={};for(const I of STORE)if(I.g==='pass'&&m.ps&&m.ps[I.k])META.pass[I.k]=1;META.starter=m.st|0;META.gildOff=m.gf|0;META.vipDay=m.vd|0;META.played=m.pl|0;META.offD=m.od|0;META.offN=m.on|0;META.offX=m.ox||{};muFix();IDX=null;META.title=Math.max(m.ti|0,idxCalc().ti);}
