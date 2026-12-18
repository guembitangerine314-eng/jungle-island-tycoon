/* =====================================================================
   hotbar (bottom centre): 1 weapon, 2 axe, 3 fishing rod, then the things you carry.
   Tap a slot or press its number. A tool only works while its slot is selected.
   ===================================================================== */
let hbSel=0,hbKey='';const hbEl=document.getElementById('hotbar'),HB_TOOLS=['weapon','axe','rod'],HB_LBL=['Weapon','Axe','Rod'];
// what each of hotbar slots 1-9 holds: a tool role (weapon / axe / rod) or 'item' (plants, fish, animals you carry). Set in Settings > Controls > Hotbar.
// Each slot holds a KIND of weapon or tool (sword, bow, axe, fishing rod...) or 'item'. The tier does not matter:
// the slot always uses the best one of that kind you own (or the one you equipped, if it is that kind).
let hbMap=['sword','axe','rod','item','item','item','item','item','item'],hbCur=-1;
const WKINDS=['sword','bow','staff','axe','rod'];
const roleOf=t=>WT[t].slot==='weapon'?t:WT[t].slot;   // hotbar key of an item type: its own kind for weapons, 'axe' / 'rod' for tools
const slotOf=role=>role==='weapon'?(eqItem('weapon')?hbMap.indexOf(eqItem('weapon').t):-1):hbMap.indexOf(role);
const itemSlots=()=>hbMap.reduce((a,r,i)=>(r==='item'&&a.push(i),a),[]);
function bestOf(t){const cur=eqItem(WT[t].slot);if(cur&&cur.t===t)return cur;let b=null;for(const it of SHOP.items)if(it.t===t&&(!b||(it.basic?-1:it.tier)>(b.basic?-1:b.tier)))b=it;return b;}
function slotItem(n){const r=hbMap[n];return r&&r!=='item'?bestOf(r):null;}
function slotOn(n){const r=hbMap[n];if(!r||r==='item'||held>=0)return false;if(r==='axe')return hbSel===1;if(r==='rod')return hbSel===2;const w=eqItem('weapon');return hbSel===0&&!!w&&w.t===r;}
function hbInit(){player.sword.visible=player.bow.visible=player.staff.visible=false;}
const hbHas=sp=>sp>=GEL_ID?SHOP.gel[sp-GEL_ID]>0:inv[sp]>0;
function hbList(){const max=itemSlots().length,out=new Array(max).fill(undefined),used=new Set();
  for(let k=0;k<max;k++){const sp=hbPins[k];if(sp>=0&&hbHas(sp)&&!used.has(sp)){out[k]=sp;used.add(sp);}}
  const rest=[0,1,2,3].filter(i=>SHOP.gel[i]>0).map(i=>GEL_ID+i).concat(Object.keys(inv).map(Number).filter(i=>inv[i]>0)).filter(i=>!used.has(i));for(let k=0;k<max&&rest.length;k++)if(out[k]===undefined)out[k]=rest.shift();
  if(held>=0&&inv[held]>0&&!out.includes(held))out[max-1]=held;return out;}
function hbRender(){const list=hbList(),IS=itemSlots();let h='';rbHot=['weapon','axe','rod'].some(k=>{const it=eqItem(k);return it&&!it.basic&&it.tier===10;});
  for(let n=0;n<9;n++){const role=hbMap[n];
    if(role!=='item'){const it=slotItem(n),on=slotOn(n);h+='<button class="hb'+(on?' on':'')+(it?'':' none')+'" data-n="'+n+'" style="--tc:'+(it?(it.basic?'#d8ccb8':TIERS[it.tier].u):'#888')+'" aria-label="'+WT[role].nm+'"><kbd>'+(n+1)+'</kbd>'+(it?'<img src="'+itemImg(it)+'" alt="" draggable="false">':'')+'<span>'+WT[role].nm+'</span></button>';continue;}
    const k=IS.indexOf(n),sp=list[k];if(sp===undefined){h+='<button class="hb none" data-n="'+n+'" data-k="'+k+'" tabindex="-1"><kbd>'+(n+1)+'</kbd></button>';continue;}if(sp>=GEL_ID){const g=sp-GEL_ID,G=GELS[g];h+='<button class="hb'+(hbGel===g?' on':'')+'" data-n="'+n+'" data-k="'+k+'" data-sp="'+sp+'" style="--tc:'+G.c+'" aria-label="'+G.nm+'"><kbd>'+(n+1)+'</kbd><img src="'+gelIcon(g)+'" alt="" draggable="false"><b>x'+SHOP.gel[g]+'</b><span>'+G.nm+'</span></button>';continue;}const S=SPECIES[sp];
    h+='<button class="hb'+(held===sp?' on':'')+'" data-n="'+n+'" data-k="'+k+'" data-sp="'+sp+'" style="--tc:'+RARCSS[S.rar]+'" aria-label="'+S.nm+'"><kbd>'+(n+1)+'</kbd><img src="'+SICON[sp]+'" alt="" draggable="false"><b>x'+inv[sp]+'</b><span>'+S.nm+'</span></button>';}
  {const it=eqItem('pet'),out=it&&!SHOP.petOff;h+='<button class="hb pet'+(it?'':' none')+(out?' on':'')+'" data-p="1" style="--tc:'+(it?(it.basic?'#d8ccb8':TIERS[it.tier].u):'#888')+'" aria-label="Pet"><kbd>0</kbd>'+(it?'<img src="'+itemImg(it)+'" alt="" draggable="false">':'')+'<span>'+(it?(out?'Pet out':'Pet away'):'Pet')+'</span></button>';}
  hbEl.innerHTML=h;
  wpnSync();}
// hbPick(role): 0 weapon, 1 axe, 2 rod. hbSlot(n): the n-th hotbar slot (0-based), whatever it holds.
// put a kind of weapon/tool into slot n (swapping with the slot that had it); optionally equip a specific item of that kind
function hbPutKind(n,t,id){const role=roleOf(t),j=hbMap.indexOf(role);if(j!==n){const old=hbMap[n];hbMap[n]=role;if(j>=0)hbMap[j]=old;}
  const it=id!==undefined?itemById(id):bestOf(t);if(it){SHOP.load[WT[it.t].slot]=it.id;eqApply();}held=-1;hbSel=role==='axe'?1:role==='rod'?2:0;fishStop();hbKey='';saveGame();sfx('equip');
  toast((it?itemName(it):WT[t].nm)+' · hotbar slot '+(n+1),'good');}
function hbSlot(n){const r=hbMap[n];if(r===undefined||P.dead)return;const gp=r==='item'?hbList()[itemSlots().indexOf(n)]:undefined;if(gp>=GEL_ID){const g=gp-GEL_ID;if(hbGel===g)hbGel=-1;else{if(held>=0)putAway();hbGel=g;hbSel=-1;fishStop();toast(GELS[g].nm+' ready · right click to eat');}sfx('equip');return;}hbGel=-1;
  if(r==='axe'||r==='rod'){hbPick(r==='axe'?1:2);return;}
  if(r!=='item'){const it=bestOf(r);if(!it){sfx('no');toast('You have no '+WT[r].nm.toLowerCase()+' yet · pull one in the Shop');return;}if(slotOn(n)){hbSel=-1;sfx('equip');return;}
    if(SHOP.load.weapon!==it.id){SHOP.load.weapon=it.id;eqApply();saveGame();}held=-1;hbSel=0;fishStop();sfx('equip');return;}const sp=hbList()[itemSlots().indexOf(n)];if(sp===undefined)return;fishStop();if(held===sp)putAway();else holdPlant(sp);}
function hbPick(n){if(P.dead)return;hbGel=-1;if(n<3){if(held>=0)held=-1;else if(hbSel===n){hbSel=-1;sfx('equip');return;}hbSel=n;if(n!==2)fishStop();sfx('equip');return;}
  const sp=hbList()[n-3];if(sp===undefined)return;fishStop();if(held===sp)putAway();else holdPlant(sp);}
function hbTick(){const l=SHOP.load,key=hbMap.join('')+hbSel+(ZP.on?'z':'')+'|'+held+'|'+hbGel+SHOP.gel.join('.')+'|'+l.weapon+','+l.axe+','+l.rod+','+l.pet+(SHOP.petOff?'x':'')+'|'+fishS.st+'|'+hbList().map(i=>i===undefined?'':i+':'+inv[i]).join(',');if(key!==hbKey){hbKey=key;hbRender();}wpnAnim(time);}
function petToggle(){const it=eqItem('pet');if(!it){toast('No pet yet · pets arrive with the Utility section of the Shop');return;}SHOP.petOff=!SHOP.petOff;sfx('equip');toast(SHOP.petOff?'Your pet goes back to the zoo':'Your pet follows you');hbKey='';saveGame();}
hbEl.addEventListener('click',e=>{const b=e.target.closest('.hb');if(!b)return;if(b.dataset.p!==undefined){petToggle();return;}if(b.dataset.sp===undefined&&b.dataset.n!==undefined&&hbMap[+b.dataset.n]!=='item')hbSlot(+b.dataset.n);else if(b.dataset.sp!==undefined){const sp=+b.dataset.sp;fishStop();if(held===sp)putAway();else holdPlant(sp);}});
addEventListener('keydown',e=>{const m=/^Digit([1-9])$/.exec(e.code);if(m&&!eqOpen&&!bagOpen)hbSlot(+m[1]-1);if(e.code==='Digit0'&&!eqOpen&&!bagOpen)petToggle();});

/* ---------- drag an item from the backpack onto a hotbar slot to pin it there ---------- */
let hbPins=[],drag=null;const ghost=document.createElement('img');ghost.id='dragGhost';ghost.alt='';document.body.appendChild(ghost);
function hbPin(k,sp){for(let i=0;i<9;i++)if(hbPins[i]===sp)hbPins[i]=-1;hbPins[k]=sp;hbKey='';sfx('place');saveGame();}
function dragEnd(){if(!drag)return;if(drag.el)drag.el.classList.remove('lift');drag=null;ghost.style.display='none';hbEl.classList.remove('drop');for(const c of hbEl.children)c.classList.remove('over');}
// Touch: press and hold a slot for a moment to pick it up (a quick swipe still scrolls the backpack). Mouse: just drag.
// A plant or fish dropped on slots 4-9 is pinned there. A weapon or tool dropped on the hotbar goes into its own slot
// (weapons 1, axe 2, rod 3) and whatever was there goes back into the backpack.
const invGridEl=document.getElementById('invGrid');let holdTimer=0;
const gearSlot=id=>{const it=itemById(id);return it&&WT[it.t].slot!=='pet'?hbMap.indexOf(roleOf(it.t)):-1;};
function dragArm(){if(!drag)return;drag.armed=true;if(drag.el)drag.el.classList.add('lift');try{navigator.vibrate&&navigator.vibrate(12);}catch(_){ }}
invGridEl.addEventListener('pointerdown',e=>{const b=e.target.closest('.slot.has');if(!b)return;const id=b.dataset.id,k=id.slice(0,2);if(k!=='s:'&&k!=='g:')return;
  drag={sp:k==='s:'?+id.slice(2):-1,gid:k==='g:'?+id.slice(2):-1,x:e.clientX,y:e.clientY,on:false,armed:false,img:b.querySelector('img').src,id:e.pointerId,el:b};
  clearTimeout(holdTimer);if(e.pointerType==='mouse')dragArm();else holdTimer=setTimeout(dragArm,230);});
invGridEl.addEventListener('dragstart',e=>e.preventDefault());   // stop the browser's own image drag, which swallowed the drop
invGridEl.addEventListener('touchmove',e=>{if(drag&&drag.armed)e.preventDefault();},{passive:false});
function dropTarget(x,y){const el=document.elementFromPoint(x,y);return el&&el.closest('.hb');}
addEventListener('pointermove',e=>{if(!drag||e.pointerId!==drag.id)return;const moved=Math.hypot(e.clientX-drag.x,e.clientY-drag.y);
  if(!drag.armed){if(moved>10){clearTimeout(holdTimer);drag=null;}return;}
  if(!drag.on&&moved>6){drag.on=true;ghost.src=drag.img;ghost.style.display='block';hbEl.classList.add('drop');}
  if(drag.on){ghost.style.transform='translate('+(e.clientX-34)+'px,'+(e.clientY-34)+'px)';const h=dropTarget(e.clientX,e.clientY),gs=drag.gid>=0?gearSlot(drag.gid):-1;
    const isPet=drag.gid>=0&&WT[itemById(drag.gid).t].slot==='pet';for(const c of hbEl.children)c.classList.toggle('over',drag.gid>=0?(!!h&&(isPet?c.dataset.p!==undefined:c===h&&c.dataset.n!==undefined)):c===h&&c.dataset.k!==undefined);}});
addEventListener('pointerup',e=>{if(!drag||e.pointerId!==drag.id)return;clearTimeout(holdTimer);
  if(drag.on){const h=dropTarget(e.clientX,e.clientY);
    if(h&&drag.gid>=0){const it=itemById(drag.gid);if(WT[it.t].slot==='pet'){equipTo(it.id);toast('Pet: '+itemName(it));}else{const n=h.dataset.n!==undefined?+h.dataset.n:gearSlot(drag.gid);if(n>=0)hbPutKind(n,it.t,it.id);else{equipTo(it.id);toast('Equipped '+itemName(it));}}bagSel=null;hbKey='';if(bagOpen)bagRender();}
    else if(h&&drag.sp>=0&&h.dataset.k!==undefined)hbPin(+h.dataset.k,drag.sp);}
  dragEnd();});
addEventListener('pointercancel',()=>{clearTimeout(holdTimer);dragEnd();});

/* =====================================================================
   weapons in the hand: real shapes (bevelled blades, guards, wrapped grips, gems), coloured by tier.
   From Diamond up they glow; from Obsidian up sparks orbit them; Void is black steel lit purple; Primal is wrapped in vines.
   ===================================================================== */
const glowTex=(function(){const c=document.createElement('canvas');c.width=c.height=64;const g=c.getContext('2d'),r=g.createRadialGradient(32,32,0,32,32,32);r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(0.25,'rgba(255,255,255,.55)');r.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=r;g.fillRect(0,0,64,64);return new THREE.CanvasTexture(c);})();
/* ---------- the five weapon kinds, drawn in seven looks that climb with the tier ----------
   Bronze/Silver plain steel · Gold/Platinum ornate · Diamond/Emerald crystal with a lit core · Ruby/Obsidian jagged with orbiting shards
   Celestial a living blue-black nebula · Void pitch black around a black hole · Primal full rainbow. Shape and material do the work; only one glow sprite each. */
const WBAND=[0,0,1,1,2,2,3,3,4,5,6];
// what polished metal reflects: a small painted sky (bright overhead, warm horizon, dark jungle floor) baked into an environment map once
let _wenv;function wpnEnv(){if(_wenv!==undefined)return _wenv;try{const c=document.createElement('canvas');c.width=256;c.height=128;const g=c.getContext('2d'),gr=g.createLinearGradient(0,0,0,128);
    gr.addColorStop(0,'#ffffff');gr.addColorStop(0.22,'#bfe4ff');gr.addColorStop(0.46,'#fff2cc');gr.addColorStop(0.52,'#8a9a7a');gr.addColorStop(0.75,'#4a5a48');gr.addColorStop(1,'#1a221a');g.fillStyle=gr;g.fillRect(0,0,256,128);
    for(const p of[[40,26,22,'#ffffff'],[150,18,30,'#fffbe0'],[210,40,14,'#ffffff'],[100,52,10,'#ffe9b0']]){const r=g.createRadialGradient(p[0],p[1],0,p[0],p[1],p[2]);r.addColorStop(0,p[3]);r.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=r;g.fillRect(0,0,256,128);}
    g.fillStyle='#2a3a2c';for(let x=0;x<256;x+=9)g.fillRect(x,58+Math.sin(x*0.7)*5,5,26);
    const tx=new THREE.CanvasTexture(c);tx.mapping=THREE.EquirectangularReflectionMapping;tx.encoding=THREE.sRGBEncoding;const pm=new THREE.PMREMGenerator(renderer);_wenv=pm.fromEquirectangular(tx).texture;pm.dispose();tx.dispose();}catch(e){_wenv=null;}return _wenv;}
/* ---------- tier shader: one program, five looks (gem · nebula · void · rainbow · accretion disc) ----------
   Colours are written straight to the screen, so a strong blue stays a strong blue at night and under tone mapping.
   gp is each vertex in weapon space (baked once the weapon is assembled) so the pattern runs unbroken across every part. */
const WPT={value:0};
const TIER_VS='attribute vec3 gp;varying vec3 vG;varying vec3 vV;varying vec3 vN;varying vec3 vL;void main(){vG=gp;vL=position;vec4 mv=modelViewMatrix*vec4(position,1.);vV=mv.xyz;vN=normalMatrix*normal;gl_Position=projectionMatrix*mv;}';
const TIER_FS=[
'uniform float uT,uMode,uGloss,uGlow,uSeed,uFacet,uAlpha;uniform vec3 cA,cB,cR;varying vec3 vG;varying vec3 vV;varying vec3 vN;varying vec3 vL;',
'float h31(vec3 p){p=fract(p*.3183099+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}',
'float vn(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}',
'float fbm(vec3 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*vn(p);p=p*2.03+vec3(1.7,9.2,3.1);a*=.5;}return s;}',
'vec3 hue(float h){return clamp(abs(fract(h+vec3(0.,.6667,.3333))*6.-3.)-1.,0.,1.);}',
'void main(){',
' vec3 Nf=normalize(cross(dFdx(vV),dFdy(vV)));vec3 Ns=normalize(vN);if(dot(Ns,Nf)<0.)Ns=-Ns;vec3 N=normalize(mix(Ns,Nf,uFacet));',
' vec3 V=isOrthographic?vec3(0.,0.,1.):normalize(-vV);float nv=max(dot(N,V),0.),fr=pow(1.-nv,3.);',
' vec3 L1=normalize(vec3(.45,.8,.55)),L2=normalize(vec3(-.7,.25,.6));float d=max(dot(N,L1),0.)*.7+.3;',
' float s1=pow(max(dot(N,normalize(L1+V)),0.),80.),s2=pow(max(dot(N,normalize(L2+V)),0.),36.);',
' float sw=vG.y*.55+vG.x*.4+vG.z*.3-mod(uT*1.7+uSeed*3.,4.5)*2.6+4.;float band=exp(-sw*sw*7.);',
' float tw=h31(floor(vG*13.+uSeed*7.));float spk=step(.93,tw)*pow(.5+.5*sin(uT*(3.+tw*7.)+tw*50.),10.);',
' vec3 col;float al=uAlpha;',
' if(uMode<.5){float f=h31(floor(Nf*3.+.5)+floor(vG*1.5));col=mix(cB,cA,d)*(.72+.56*f)+cA*uGlow;col+=cR*fr*.7;col=mix(col,vec3(1.),clamp((s1*1.6+s2*.22+band*.6+spk*1.8)*uGloss,0.,1.));}',
' else if(uMode<1.5){vec3 p=vG*.85+uSeed;float t=uT*.22;',
'  vec3 q=p+1.5*vec3(fbm(p*1.2+vec3(0.,t,0.)),fbm(p*1.2+vec3(5.2,-t,1.3)),fbm(p*1.2+vec3(t,2.,7.)));float n=fbm(q+vec3(0.,-t*1.5,0.));',
'  col=mix(vec3(0.,.004,.02),vec3(.02,.14,.95),smoothstep(.32,.5,n));col=mix(col,vec3(.25,.82,1.),smoothstep(.5,.66,n));col=mix(col,vec3(.9,.98,1.),smoothstep(.7,.84,n));',
'  float st=h31(floor(vG*24.));col+=step(.975,st)*(.4+.6*sin(uT*2.5+st*60.))*(1.-smoothstep(.45,.6,n))*vec3(.8,.95,1.);',
'  col+=vec3(.2,.75,1.)*fr*1.5+vec3(1.)*(s1*1.2+band*.5)*uGloss;}',
' else if(uMode<2.5){float n=fbm(vec3(vG.x*1.6,vG.y*.7+uT*.5,vG.z*1.6+uSeed));col=vec3(.10,.03,.22)*smoothstep(.6,.8,n)*.45;',
'  col+=vec3(.5,.3,1.)*pow(1.-nv,2.5)*.85+vec3(1.)*pow(1.-nv,7.)*1.6;col+=vec3(.75,.7,1.)*s1*.3*uGloss;}',
' else if(uMode<3.5){float h=vG.y*.085+vG.x*.07+vG.z*.07-uT*.16+uSeed*.45+(1.-nv)*.18;vec3 rb=mix(vec3(.86),hue(h),.62);col=rb*(.55+.45*d)+rb*uGlow*.45;',
'  col+=mix(vec3(.8),hue(h+.25),.5)*fr*.5+vec3(1.)*(s1*1.2+s2*.3+band*.5+spk*1.1)*uGloss;}',
' else{float r=length(vL.xy),a=atan(vL.y,vL.x)+uT*uGlow-r*5.;float k=vn(vec3(cos(a)*2.5,sin(a)*2.5,r*7.))*.6+vn(vec3(cos(a*2.)*4.,sin(a*2.)*4.,r*14.+3.))*.4;',
'  float inner=smoothstep(.3,.36,r),outer=1.-smoothstep(.55,1.,r),hot=exp(-(r-.37)*(r-.37)*90.);',
'  col=mix(cA,cB,smoothstep(.36,.8,r))*(.25+k*1.2)+vec3(1.)*hot*.8;al=(inner*outer*(.18+k*.8)+hot*inner*.7)*uAlpha;}',
' gl_FragColor=vec4(col,al);}'].join('\n');
function tierMat(o){const U=(v,d)=>({value:v===undefined?d:v}),m=new THREE.ShaderMaterial({uniforms:{uT:WPT,uMode:U(o.mode,0),uGloss:U(o.gloss,1),uGlow:U(o.glow,0.08),uSeed:U(o.seed,0),uFacet:U(o.facet,1),uAlpha:U(o.alpha,1),
    cA:{value:new THREE.Color(o.a||'#ffffff')},cB:{value:new THREE.Color(o.b||'#000000')},cR:{value:new THREE.Color(o.r||'#ffffff')}},vertexShader:TIER_VS,fragmentShader:TIER_FS,side:THREE.DoubleSide,extensions:{derivatives:true}});
  m.userData.tier=1;if(o.add){m.transparent=true;m.blending=THREE.AdditiveBlending;m.depthWrite=false;}return m;}
// a four-point glint and a soft black blot: the sparkle on a gem and the darkness around a void
const starTex=(function(){const c=document.createElement('canvas');c.width=c.height=64;const g=c.getContext('2d');g.translate(32,32);const r=g.createRadialGradient(0,0,0,0,0,14);r.addColorStop(0,'rgba(255,255,255,1)');r.addColorStop(1,'rgba(255,255,255,0)');g.fillStyle=r;g.fillRect(-32,-32,64,64);
  g.fillStyle='#fff';for(let k=0;k<4;k++){g.rotate(Math.PI/2);g.beginPath();g.moveTo(-2.2,0);g.lineTo(0,-31);g.lineTo(2.2,0);g.fill();}g.rotate(Math.PI/4);g.globalAlpha=0.6;for(let k=0;k<4;k++){g.rotate(Math.PI/2);g.beginPath();g.moveTo(-1.4,0);g.lineTo(0,-15);g.lineTo(1.4,0);g.fill();}return new THREE.CanvasTexture(c);})();
let _wwood;function wpnWood(){if(_wwood)return _wwood;const c=document.createElement('canvas');c.width=64;c.height=256;const g=c.getContext('2d');g.fillStyle='#b8b0a4';g.fillRect(0,0,64,256);
  for(let k=0;k<70;k++){g.strokeStyle='rgba('+(k%3?'60,40,24':'255,240,220')+','+(0.1+Math.random()*0.25)+')';g.lineWidth=0.6+Math.random()*1.6;const x=Math.random()*64;g.beginPath();g.moveTo(x,0);g.bezierCurveTo(x+(Math.random()-0.5)*10,85,x+(Math.random()-0.5)*10,170,x+(Math.random()-0.5)*6,256);g.stroke();}
  _wwood=new THREE.CanvasTexture(c);_wwood.encoding=THREE.sRGBEncoding;_wwood.wrapS=_wwood.wrapT=THREE.RepeatWrapping;return _wwood;}
function wpnFancy(t,tier,basic){const G=new THREE.Group(),B=basic?0:WBAND[tier],acc=!basic&&tier<8&&tier%2===1,css=basic?'#a99a84':TIERS[tier].c,col=new THREE.Color(css).convertSRGBToLinear(),VOID=B===5,PRIM=B===6,CEL=B===4;
  const e=basic?0:[0.02,0.12,0.3,0.5,0.6,0.9,0.7][B];
  let metal=new THREE.MeshPhongMaterial({color:VOID?LC(0x0b0614):col.clone(),emissive:VOID?LC(0x2a0a4a):col.clone().multiplyScalar(e),shininess:120,specular:0xffffff,flatShading:true});
  let crystal=B>=2?new THREE.MeshPhongMaterial({color:VOID?LC(0x140a22):col.clone(),emissive:VOID?LC(0x3a0f66):col.clone().multiplyScalar(0.45),shininess:220,specular:0xffffff,flatShading:true,transparent:!VOID,opacity:VOID?1:0.88}):metal;
  let core=new THREE.MeshBasicMaterial({color:col.clone().lerp(new THREE.Color(1,1,1),VOID?0.12:0.55),toneMapped:false});let gem=new THREE.MeshBasicMaterial({color:col,toneMapped:false});
  let gold=new THREE.MeshPhongMaterial({color:LC(basic?0x8a8478:VOID?0x34204e:PRIM?0x7a5630:CEL?0xfff0b0:B>=1?0xe8b84a:0x9a8a70),emissive:LC(CEL?0x6a5a20:0x000000),shininess:100,specular:0xffffff});
  let dark=new THREE.MeshPhongMaterial({color:LC(VOID?0x120a1c:0x2a1c12),shininess:20});let wood=new THREE.MeshLambertMaterial({color:LC(VOID?0x1a1026:PRIM?0x5a4226:0x8a5c34)});let cream=new THREE.MeshLambertMaterial({color:LC(0xf0e6cc)});
  let plume=new THREE.MeshPhongMaterial({color:LC(0xffffff),emissive:LC(0x8a8468),shininess:60,side:THREE.DoubleSide});let vine=new THREE.MeshLambertMaterial({color:LC(0x4fbf3a)});let leaf=new THREE.MeshLambertMaterial({color:LC(0x8dff3a),emissive:LC(0x1a4a0a),side:THREE.DoubleSide});
  let cur=G,gcol=col,big=1;G.userData.fx=[];const FX=G.userData.fx;
  const add=(geo,mat,x,y,z,rx,ry,rz)=>{const m=new THREE.Mesh(geo,mat);m.position.set(x||0,y||0,z||0);m.rotation.set(rx||0,ry||0,rz||0);m.castShadow=true;cur.add(m);return m;};
  const sub=(x,y,z,rx,ry,rz,fn)=>{const g=new THREE.Group();g.position.set(x,y,z);g.rotation.set(rx,ry,rz);cur.add(g);const p=cur;cur=g;fn();cur=p;return g;};
  const prof=(pts,d,mat,bt,bs)=>{const s=new THREE.Shape();pts.forEach((p,i)=>i?s.lineTo(p[0],p[1]):s.moveTo(p[0],p[1]));const g=new THREE.ExtrudeGeometry(s,{depth:d,bevelEnabled:true,bevelThickness:bt===undefined?d*0.9:bt,bevelSize:bs===undefined?0.09:bs,bevelSegments:1});g.translate(0,0,-d/2);return add(g,mat);};
  const mir=pts=>pts.concat(pts.slice(0,-1).reverse().map(p=>[-p[0],p[1]]));
  const cyl=(r0,r1,h,mat,y,x,z,rx,rz)=>add(new THREE.CylinderGeometry(r0,r1,h,10),mat,x||0,y,z||0,rx||0,0,rz||0);
  const tube=(pts,r,mat)=>add(new THREE.TubeGeometry(new THREE.QuadraticBezierCurve3(...pts.map(p=>new THREE.Vector3(p[0],p[1],p[2]))),16,r,7),mat);
  const glow=(x,y,z,s,op)=>{const sp=new THREE.Sprite(new THREE.SpriteMaterial({map:glowTex,color:gcol,blending:THREE.AdditiveBlending,depthWrite:false,transparent:true,opacity:op||0.7}));sp.position.set(x,y,z);sp.scale.setScalar(s);G.add(sp);return sp;};
  const O=r=>new THREE.OctahedronGeometry(r),C=(r,h,n)=>new THREE.ConeGeometry(r,h,n||5),T=(R,r,n,arc)=>new THREE.TorusGeometry(R,r,6,n||24,arc||Math.PI*2);
  const grip=(y0,len)=>{cyl(0.13,0.13,len,dark,y0-len/2);for(let k=0;k<3;k++)cyl(0.15,0.15,0.07,gold,y0-len*(0.2+k*0.3));};
  // shared ornaments
  const feathers=(n,len,s)=>{for(let k=0;k<n;k++){const L=len*(1-k*0.17),m=prof([[0,0],[-0.17,L*0.3],[0,L],[0.17,L*0.3]],0.03,plume,0.02,0.02);m.position.set(s*0.12*k,-0.1*k,0);m.rotation.z=-s*(0.45+k*0.42);}};
  const shards=(x,y,z,n,rad,sz,spd,mat)=>{for(let k=0;k<n;k++){const m=add(O(sz),mat||core);m.scale.y=1.9;FX.push({m,orbit:[x,y,z,rad,k*6.283/n,spd||2.2]});}};
  const ring=(x,y,z,R,r,rx,spd)=>{const m=add(T(R,r,32),core,x,y,z,rx);FX.push({m,spin:spd});return m;};
  const star=(x,y,z,s)=>{const m=add(O(s),core,x,y,z);m.scale.set(1,2,0.5);const m2=add(O(s),core,x,y,z,0,0,Math.PI/2);m2.scale.set(1,2,0.5);FX.push({m,float:[y,0.12,0]},{m:m2,float:[y,0.12,0]});};
  const vines=(y0,y1,r,turns)=>{const pts=[];for(let i=0;i<=24;i++){const u=i/24,a=u*turns*6.283;pts.push(new THREE.Vector3(Math.cos(a)*r,y0+(y1-y0)*u,Math.sin(a)*r));}
    add(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts),48,0.04,5),vine);for(let i=2;i<24;i+=4){const p=pts[i],m=add(C(0.11,0.36,4),leaf,p.x*1.7,p.y,p.z*1.7,0,0,p.x>0?-1.1:1.1);m.scale.z=0.35;}};
  const antler=(s,x,y,k)=>{tube([[x,y,0],[x+s*0.7*k,y+0.05*k,0],[x+s*0.85*k,y+0.95*k,0]],0.075*k,wood);tube([[x+s*0.5*k,y+0.1*k,0],[x+s*1.2*k,y+0.3*k,0],[x+s*1.38*k,y+0.9*k,0]],0.055*k,wood);
    add(C(0.1,0.34,4),leaf,x+s*0.85*k,y+1.08*k,0).scale.z=0.4;add(C(0.09,0.3,4),leaf,x+s*1.38*k,y+1.02*k,0).scale.z=0.4;add(O(0.1*k),gem,x+s*0.62*k,y+0.12*k,0);};
  const runes=(y0,y1,n,z)=>{for(let k=0;k<n;k++){const y=y0+(y1-y0)*k/(n-1);for(const s of[-1,1]){add(new THREE.BoxGeometry(0.13,0.05,0.02),core,0,y,s*z);add(new THREE.BoxGeometry(0.04,0.2,0.02),core,k%2?0.05:-0.05,y,s*z);}}};
  let cy=1.6,rot=Math.PI/2,hand='R',aura=true;
  // ---- realistic sword, axe and staff: forged steel that mirrors the sky, grained wood, wrapped leather ----
  const ENV=wpnEnv(),SM=(hex,o)=>new THREE.MeshStandardMaterial(Object.assign({color:hex,metalness:1,roughness:0.26,envMap:ENV,envMapIntensity:1.5,flatShading:true,side:THREE.DoubleSide},o||{}));
  let tintK=[0.06,0.22,0.45,0.55,0.5,0,0.5][B],steelC=new THREE.Color(0xd9dee6).convertSRGBToLinear().lerp(col,basic?0:tintK);
  let steel=VOID?SM(LC(0x16101f),{roughness:0.3,emissive:LC(0x2a0a4a),emissiveIntensity:0.6}):SM(steelC,{emissive:col.clone().multiplyScalar(basic?0:[0,0.03,0.12,0.2,0.22,0,0.25][B])});
  let dsteel=SM(steelC.clone().multiplyScalar(0.35),{roughness:0.45});let brass=SM(LC(basic?0x8f8a80:VOID?0x3a2456:PRIM?0x8a6a3a:CEL?0xfff0b8:B>=1?0xe6b54a:0xa9a49a),{roughness:0.3,flatShading:false});
  let grain=new THREE.MeshStandardMaterial({map:wpnWood(),color:LC(VOID?0x3a2a4a:PRIM?0x9a7a4a:0xb98a5a),roughness:0.78,metalness:0});let leather=new THREE.MeshStandardMaterial({color:LC(VOID?0x1a1024:0x3a2416),roughness:0.92,metalness:0});
  let glass=B>=2?new THREE.MeshStandardMaterial({color:VOID?LC(0x1a0a2e):col.clone(),metalness:0.15,roughness:0.06,envMap:ENV,envMapIntensity:1.6,flatShading:true,transparent:!VOID,opacity:0.86,emissive:VOID?LC(0x4a14a0):col.clone().multiplyScalar(0.55),side:THREE.DoubleSide}):steel;
    // ---- tier looks from Platinum up: each tier owns its colour and its surface ----
  const BM=hex=>new THREE.MeshBasicMaterial({color:LC(hex),toneMapped:false});
  if(!basic&&tier>=3){const g=o=>tierMat(Object.assign({mode:0},o)),blk=(hex,r)=>SM(LC(hex),{roughness:r,flatShading:false});
    if(tier===3){steel=metal=crystal=g({a:'#22bfff',b:'#0a5cc0',r:'#e0f8ff',gloss:1.1,glow:0.1,facet:0.3});dsteel=g({a:'#0f78c8',b:'#052a55',r:'#9fe0ff',gloss:0.5,glow:0,facet:0.3});glass=steel;gem=BM(0x7fe0ff);core=BM(0xd0f4ff);gcol=LC(0x22bfff);}
    else if(tier===4){glass=crystal=g({a:'#0c3cff',b:'#01083e',r:'#4f8cff',gloss:1.5,glow:0.16});steel=metal=g({a:'#0c3cff',b:'#01083e',r:'#4f8cff',gloss:1.2,glow:0.1,facet:0.4});core=BM(0x9cc0ff);gem=BM(0x2a66ff);gcol=LC(0x1a4cff);}
    else if(tier===5){glass=crystal=g({a:'#00e65c',b:'#003a16',r:'#5cff9a',gloss:2.4,glow:0.3});steel=metal=g({a:'#00e65c',b:'#003a16',r:'#5cff9a',gloss:2,glow:0.2,facet:0.4});core=BM(0xc8ffd8);gem=BM(0x1aff6e);gcol=LC(0x10f060);}
    else if(tier===6){glass=crystal=g({a:'#ff0a28',b:'#4a0008',r:'#ff5a70',gloss:2.4,glow:0.3});steel=metal=g({a:'#ff0a28',b:'#4a0008',r:'#ff5a70',gloss:2,glow:0.2,facet:0.4});core=BM(0xffd0d4);gem=BM(0xff2040);gcol=LC(0xff1030);}
    else if(tier===7){glass=crystal=steel=metal=g({a:'#0d0d12',b:'#000000',r:'#8a90ac',gloss:2.1,glow:0});core=g({a:'#17171e',b:'#000000',r:'#9a9fb4',gloss:2.3,glow:0,seed:0.5});gem=BM(0x8a90a4);
      brass=blk(0x15151a,0.18);dsteel=blk(0x050507,0.3);gold=new THREE.MeshPhongMaterial({color:LC(0x101014),shininess:200,specular:0xffffff});grain=new THREE.MeshStandardMaterial({map:wpnWood(),color:LC(0x1c1a1c),roughness:0.6,metalness:0});leather=new THREE.MeshStandardMaterial({color:LC(0x060606),roughness:0.85,metalness:0});wood=new THREE.MeshLambertMaterial({color:LC(0x141214)});dark=new THREE.MeshPhongMaterial({color:LC(0x050505),shininess:30});gcol=LC(0x000000);}
    else if(tier===8){glass=crystal=steel=metal=tierMat({mode:1,gloss:1,facet:0.5});plume=tierMat({mode:1,seed:2.3,gloss:0.6,facet:0});core=BM(0x8fe2ff);gem=BM(0x38b8ff);
      brass=SM(LC(0x0a1c4a),{roughness:0.2,flatShading:false,emissive:LC(0x0a3a8a),emissiveIntensity:0.6});gold=new THREE.MeshPhongMaterial({color:LC(0x0a1c4a),emissive:LC(0x06205a),shininess:160,specular:0xffffff});dsteel=blk(0x04060f,0.3);
      grain=new THREE.MeshStandardMaterial({map:wpnWood(),color:LC(0x101830),roughness:0.55,metalness:0.2});leather=new THREE.MeshStandardMaterial({color:LC(0x05070f),roughness:0.85,metalness:0});wood=new THREE.MeshLambertMaterial({color:LC(0x0c1430)});dark=new THREE.MeshPhongMaterial({color:LC(0x04060c),shininess:40});gcol=LC(0x2aa8ff);}
    else if(tier===9){const V=tierMat({mode:2,gloss:1,facet:0.35});glass=crystal=steel=metal=dsteel=brass=gold=grain=leather=dark=wood=V;core=BM(0xe6dcff);gem=BM(0xb48cff);cream=core;gcol=LC(0x000000);big=1.3;}
    else{const R=tierMat({mode:3,gloss:1.3,glow:0.25,facet:0.8});glass=crystal=steel=metal=R;brass=gold=tierMat({mode:3,seed:0.33,gloss:1.5,glow:0.1,facet:0});vine=tierMat({mode:3,seed:0.5,gloss:0.6,glow:0.3,facet:0});leaf=tierMat({mode:3,seed:0.66,gloss:0.6,glow:0.5,facet:0});
      wood=grain=tierMat({mode:3,seed:0.15,gloss:0.6,glow:0,facet:0});dsteel=tierMat({mode:3,seed:0.4,gloss:0.6,glow:0});core=gem=tierMat({mode:3,seed:0.8,gloss:0.5,glow:0.9,facet:0});gcol=new THREE.Color(1,1,1);big=1.12;}}
// a blade lofted through cross-sections [y, half-width, half-thickness, x-offset]: flat faces, bevelled edges, a true point
  const loft=(secs,mat)=>{const Pp=[],I=[];for(const q of secs){const y=q[0],w=q[1],th=q[2],x0=q[3]||0;for(const p of[[-w,0],[-w*0.42,th],[w*0.42,th],[w,0],[w*0.42,-th],[-w*0.42,-th]])Pp.push(x0+p[0],y,p[1]);}
    for(let a=0;a<secs.length-1;a++)for(let k=0;k<6;k++){const p0=a*6+k,p1=a*6+(k+1)%6;I.push(p0,p1,p0+6,p1,p1+6,p0+6);}
    let g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(Pp,3));g.setIndex(I);g=g.toNonIndexed();g.computeVertexNormals();return add(g,mat);};
  // an axe head: a profile that is thick at the eye and ground down to nothing at the edge
  const wedge=(pts,th,mat)=>{const sh=new THREE.Shape();pts.forEach((p,k)=>k?sh.lineTo(p[0],p[1]):sh.moveTo(p[0],p[1]));const g=new THREE.ExtrudeGeometry(sh,{depth:1,bevelEnabled:false}),a=g.attributes.position;let mx=0;for(let k=0;k<a.count;k++)mx=Math.max(mx,Math.abs(a.getX(k)));
    for(let k=0;k<a.count;k++){const u=1-Math.abs(a.getX(k))/mx;a.setZ(k,(a.getZ(k)-0.5)*2*(0.012+th*Math.pow(u,0.8)));}g.computeVertexNormals();return add(g,mat);};
  const path=(pts,r,mat,seg)=>add(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts.map(p=>new THREE.Vector3(p[0],p[1],p[2]||0))),seg||24,r,9),mat);
  const wrap=(y0,y1,r,n)=>{cyl(r,r,y1-y0,leather,(y0+y1)/2);for(let k=0;k<n;k++)add(T(r+0.012,0.018,10),k%2?leather:dsteel,0,y0+(y1-y0)*(k+0.5)/n,0,Math.PI/2+0.18);};
  if(t==='sword'){const L=[3.5,3.9,4.2,4.4,4.6,4.6,5.0][B],w=[0.24,0.26,0.3,0.3,0.36,0.34,0.4][B],th=0.055;
    if(VOID){for(const s of[-1,1])loft([[0,w*0.5,th,s*w*0.62],[0.5,w*0.55,th,s*w*0.7],[L*0.5,w*0.5,th,s*w*0.66],[L-1.3,w*0.34,th*0.8,s*w*0.5],[L-0.5,0.01,0.01,s*w*0.2]],glass);add(new THREE.BoxGeometry(0.08,L-0.7,0.05),core,0,L/2-0.2,0);
      for(let k=0;k<3;k++){const m=loft([[0,0.12,0.03],[0.4-k*0.08,0.01,0.01]],glass);m.position.set((k-1)*0.16,L-0.25+k*0.36,0);m.rotation.z=(k-1)*-0.4;FX.push({m,float:[L-0.25+k*0.36,0.07,k*1.3]});}}
    else{const secs=[[0,w*0.82,th*1.2],[0.18,w,th*1.15]];
      if(B===3){const n=9;for(let k=1;k<=n;k++){const y=0.18+(L-1.2)*k/n;secs.push([y,w*(k%2?1.22:0.86)*(1-k/n*0.25),th*(1-k/n*0.3)]);}}
      else if(CEL||PRIM){secs.push([L*0.3,w*0.86,th],[L*0.62,w*1.12,th*0.95],[L-0.9,w*0.8,th*0.8]);}
      else secs.push([L*0.5,w*0.9,th],[L-0.9,w*0.7,th*0.8]);
      secs.push([L-0.3,w*0.34,th*0.55],[L,0.008,0.008]);loft(secs,B>=2?glass:steel);
      add(new THREE.BoxGeometry(w*0.34,L*0.58,th*2+0.012),B>=2?core:dsteel,0,L*0.33+0.1,0);if(B<2)for(const z of[-1,1])add(new THREE.BoxGeometry(0.02,L*0.82,0.004),SM(LC(0xffffff),{roughness:0.1}),w*0.55,L*0.42,z*th*0.72);}
    // hilt: a ricasso block, swept quillons with finials, a wire-bound leather grip and a weighted pommel
    add(new THREE.BoxGeometry(w*1.9,0.2,0.2),brass,0,-0.02,0);const gw=[0.85,0.95,1.05,1.1,1.0,1.0,1.1][B],up=[0,0.1,0.22,0.3,0.1,-0.25,0.3][B];
    if(!CEL)for(const s of[-1,1]){path([[s*0.1,-0.04,0],[s*gw*0.6,-0.06+up*0.25,0],[s*gw,-0.04+up,0]],0.075,brass,10);add(new THREE.SphereGeometry(0.11,10,8),brass,s*gw,-0.04+up,0);if(B===3||acc)add(C(0.06,0.42,6),steel,s*gw*0.72,0.2+up*0.6,0,0,0,-s*0.5);}
    else{for(const s of[-1,1])sub(s*0.3,-0.02,0,0,0,0,()=>feathers(4,1.75,s));add(T(0.66,0.045,28),core,0,1.0,0,Math.PI/2);star(0,L+0.55,0,0.16);}
    if(VOID){ring(0,0.5,0,1.05,0.035,1.15,1.6);shards(0,L*0.55,0,4,0.85,0.085,1.5);}
    if(PRIM){for(const s of[-1,1])antler(s,s*0.3,0,0.9);vines(-1.1,1.7,0.19,3);runes(1.4,L-1.5,5,th+0.02);shards(0,L*0.55,0,3,1.0,0.09,1.3,leaf);}
    if(B===3)shards(0,L*0.5,0,3,0.85,0.08,2.4);
    if(B>=1)for(const z of[-1,1])add(O(0.13+B*0.012),gem,0,-0.02,z*0.13);
    wrap(-1.05,-0.12,0.1,9);cyl(0.13,0.11,0.1,brass,-0.14);const pm=add(new THREE.SphereGeometry(0.2,14,10),brass,0,-1.22,0);pm.scale.set(1,0.8,1);cyl(0.07,0.1,0.12,brass,-1.4);if(B>=1)for(const z of[-1,1])add(O(0.09),gem,0,-1.22,z*0.19);cy=L*0.55;}
  else if(t==='axe'){const s=[1,1.08,1.12,1.2,1.25,1.25,1.4][B],hy=2.55,jag=B===3||VOID;
    path([[0.05,-1.0,0],[-0.05,0.3,0],[0.07,1.6,0],[0,3.05,0]],0.105,grain);wrap(-0.95,-0.05,0.115,8);const kn=add(new THREE.SphereGeometry(0.16,12,8),brass,0.05,-1.05,0);kn.scale.y=0.7;
    const head=sd=>{const pts=(jag?[[0.1,-0.4],[0.42,-0.46],[0.7,-0.82],[0.92,-1.34],[1.22,-0.96],[1.14,-0.5],[1.44,-0.3],[1.5,0.02],[1.38,0.4],[1.2,0.82],[0.62,0.44],[0.1,0.36]]:[[0.1,-0.4],[0.42,-0.46],[0.7,-0.82],[0.95,-1.3],[1.28,-0.92],[1.44,-0.3],[1.46,0.1],[1.22,0.78],[0.62,0.42],[0.1,0.36]]).map(p=>[p[0]*s*sd,p[1]*s]);
      wedge(pts,0.17,B>=2?glass:steel).position.y=hy;
      if(B>=2){const c=wedge([[0.3,-0.2],[0.8,-0.6],[1.1,-0.2],[1.12,0.1],[0.8,0.38],[0.3,0.2]].map(p=>[p[0]*s*sd,p[1]*s]),0.2,core);c.position.y=hy;}
      else for(const z of[-1,1]){const e=wedge([[1.2,-0.98],[1.3,-0.92],[1.46,-0.3],[1.48,0.1],[1.24,0.78],[1.14,0.72],[1.34,0.08],[1.32,-0.3]].map(p=>[p[0]*s*sd,p[1]*s]),0.02,SM(LC(0xffffff),{roughness:0.08}));e.position.set(0,hy,z*0.012);}};
    head(1);if(B>=2)head(-1);else{add(new THREE.BoxGeometry(0.34,0.6,0.36),steel,-0.2,hy,0);if(B)add(C(0.13,0.7,6),steel,-0.68,hy,0,0,0,Math.PI/2);else add(new THREE.BoxGeometry(0.16,0.5,0.4),dsteel,-0.42,hy,0);}
    add(new THREE.BoxGeometry(0.3,0.86*s,0.4),B>=1?brass:dsteel,0,hy,0);for(const z of[-1,1]){add(new THREE.BoxGeometry(0.12,1.3,0.03),dsteel,0,hy-0.95,z*0.105);if(B>=1)add(O(0.14+B*0.012),gem,0,hy,z*0.23);}
    cyl(0.135,0.135,0.12,brass,hy-0.5*s);cyl(0.13,0.13,0.1,brass,hy+0.48*s);if(B>=2)add(C(0.15,1.0,6),glass,0,hy+0.5*s+0.55,0);else add(new THREE.SphereGeometry(0.12,10,8),grain,0,hy+0.5*s+0.08,0);
    if(acc)cyl(0.125,0.125,0.1,brass,0.6);if(B===3)shards(0,hy,0,3,1.85,0.09,2.2);
    if(CEL){for(const sd of[-1,1])sub(sd*0.15,hy+0.45*s,-0.24,0,0,0,()=>feathers(3,1.6,sd));add(T(0.42,0.04,24),core,0,hy+0.5*s+1.2,0,Math.PI/2);star(0,hy+0.5*s+1.7,0,0.13);}
    if(VOID){ring(0,hy,0,2.05,0.035,1.3,1.4);shards(0,hy,0,4,1.7,0.085,1.5);}
    if(PRIM){vines(-0.4,2.0,0.17,3.5);for(const sd of[-1,1])antler(sd,sd*0.1,hy+0.55*s,0.8);shards(0,hy,0,3,2.0,0.09,1.2,leaf);}
    cy=hy;}
  else if(t==='staff'){const H=5.4,top=3.3,hc=top+0.85,bot=top-H;
    path([[0,bot,0],[0.07,bot+H*0.3,0.04],[-0.06,bot+H*0.62,-0.04],[0.03,top-0.4,0.02],[0,top,0]],0.1,grain,32);add(C(0.1,0.5,8),steel,0,bot-0.2,0,Math.PI);cyl(0.12,0.12,0.14,brass,bot+0.08);
    wrap(top-3.0,top-2.0,0.125,8);for(const k of[[0.09,bot+H*0.42,0.07],[-0.08,bot+H*0.74,-0.06]])add(new THREE.SphereGeometry(0.09,8,6),grain,k[0],k[1],k[2]).scale.set(1,1.5,1);
    cyl(0.125,0.14,0.18,brass,top-0.12);if(B>=1)cyl(0.125,0.125,0.08,brass,top-1.7);if(acc)add(O(0.14),gem,0,top-1.7,0.14);
    const hs=[1,1.1,1.25,1.3,1.4,1.4,1.5][B],hg=sub(0,top*(1-hs),0,0,0,0,()=>{
      const twig=(a,r,h,rad,m)=>path([[Math.cos(a)*0.07,top-0.1,Math.sin(a)*0.07],[Math.cos(a+0.7)*r*0.8,top+h*0.3,Math.sin(a+0.7)*r*0.8],[Math.cos(a+1.5)*r,top+h*0.62,Math.sin(a+1.5)*r],[Math.cos(a+2.3)*r*0.45,top+h,Math.sin(a+2.3)*r*0.45]],rad,m||grain,18);
      const gemstone=(r,y,sy)=>{const m=add(new THREE.IcosahedronGeometry(r,0),B>=2?glass:SM(col.clone(),{metalness:0.2,roughness:0.08,emissive:col.clone().multiplyScalar(basic?0.1:0.5)}),0,y,0);m.scale.y=sy;FX.push({m,spin:1.2});const c=add(O(r*0.45),core,0,y,0);c.scale.y=sy*1.2;return m;};
      if(B<=1){for(let k=0;k<(B?3:2);k++)twig(k*(B?2.094:3.14),0.5,1.25,0.055);gemstone(B?0.34:0.26,hc-0.1,1.5);if(B)shards(0,hc,0,2,0.8,0.07,2.4,gem);}
      else if(B===2){for(let k=0;k<3;k++)twig(k*2.094,0.62,1.3,0.06,brass);gemstone(0.4,hc+0.05,2.1);for(let k=0;k<4;k++){const a=k*1.571+0.4;add(O(0.17),glass,Math.cos(a)*0.4,top+0.25,Math.sin(a)*0.4,Math.sin(a)*0.6,0,-Math.cos(a)*0.6).scale.y=2;}shards(0,hc+0.2,0,3,0.95,0.07,2);}
      else if(B===3){for(let k=0;k<4;k++){twig(k*1.571,0.78,1.6,0.06,brass);const a=k*1.571+2.3;add(C(0.07,0.34,6),glass,Math.cos(a)*0.35,top+1.74,Math.sin(a)*0.35);}gemstone(0.42,hc+0.05,1.8);shards(0,hc+0.05,0,4,1.05,0.085,2.3);}
      else if(CEL){add(T(0.8,0.07,32),brass,0,hc+0.25,0);add(T(0.62,0.03,32),core,0,hc+0.25,0);for(let k=0;k<8;k++){const a=k*0.7854;add(C(0.09,k%2?0.4:0.62,4),k%2?brass:core,Math.cos(a)*(k%2?1.05:1.16),hc+0.25+Math.sin(a)*(k%2?1.05:1.16),0,0,0,a-Math.PI/2);}
        gemstone(0.36,hc+0.25,1.3);for(const s of[-1,1])sub(s*0.1,top-0.35,0,0,0,0,()=>feathers(3,1.5,s));}
      else if(VOID){add(new THREE.SphereGeometry(0.44,18,14),new THREE.MeshBasicMaterial({color:0x040106}),0,hc+0.1,0);ring(0,hc+0.1,0,0.78,0.07,1.25,1.8);ring(0,hc+0.1,0,1.0,0.03,0.4,-1.2);for(let k=0;k<3;k++)twig(k*2.094,0.85,1.5,0.06,steel);shards(0,hc+0.1,0,4,1.3,0.08,1.2);}
      else{for(let k=0;k<4;k++){twig(k*1.571+0.3,0.95,1.75,0.08);const a=k*1.571+2.6;add(C(0.12,0.4,4),leaf,Math.cos(a)*0.45,top+1.95,Math.sin(a)*0.45).scale.z=0.4;add(C(0.1,0.34,4),leaf,Math.cos(a-0.8)*0.98,top+1.1,Math.sin(a-0.8)*0.98,0,0,-Math.cos(a)).scale.z=0.4;}
        gemstone(0.42,hc+0.15,1.9);vines(top-3.9,top-0.2,0.17,4);shards(0,hc+0.2,0,3,1.25,0.09,1.2,leaf);}
    });hg.scale.setScalar(hs);
    if(B>=1)glow(0,top+(hc+0.1-top)*hs,0,2.2+B*0.3,0.7);aura=false;rot=0.3;cy=hc;}
  else if(t==='bow'){const ls=[1,1.05,1.12,1.18,1.25,1.25,1.32][B],Y=2*ls,lr=[0.1,0.11,0.13,0.13,0.14,0.13,0.15][B],bz=u=>-0.55*(1-u)*(1-u)+2*u*(1-u)*1.25-0.55*u*u,by=u=>-Y+2*Y*u;
    tube([[0,-Y,-0.55],[0,0,1.25],[0,Y,-0.55]],lr,PRIM?wood:B>=2?crystal:metal);cyl(B>=2?0.024:0.014,B>=2?0.024:0.014,2*Y,B>=2?core:cream,0,0,-0.55);add(new THREE.BoxGeometry(0.26,0.9,0.3),dark,0,0,0.33);
    for(const s of[-1,1]){cyl(0.13,0.13,0.12,B>=1?gold:dark,s*0.5,0,0.33);if(B>=1)add(O(0.16+B*0.012),gem,0,s*(Y+0.02),-0.55);
      if(B>=2&&!PRIM)for(const u of(B>=3?[0.12,0.24,0.36]:[0.2]))add(C(0.12,0.62,4),crystal,0,s*-by(u),bz(u)+0.24,Math.PI/2-s*0.55).scale.x=0.45;
      if(PRIM)for(const u of[0.1,0.22,0.34]){const y=s*-by(u),z=bz(u);tube([[0,y,z],[0,y+s*0.15,z+0.5],[0,y+s*0.55,z+0.7]],0.05,wood);add(C(0.1,0.32,4),leaf,0,y+s*0.62,z+0.78,s>0?0:Math.PI).scale.x=0.4;}
      if(CEL)sub(0,s*Y*0.82,-0.25,s<0?Math.PI:0,Math.PI/2,0,()=>feathers(3,1.5,1));}
    cyl(0.03,0.03,2.2,wood,0,0,0.5,Math.PI/2);add(C(0.09+B*0.008,0.34,5),B>=3?gem:metal,0,0,1.75,Math.PI/2);if(acc)cyl(0.13,0.13,0.1,gold,0,0,0.33);
    if(B===3)shards(0,0,0.5,3,1.0,0.08,2.3);if(CEL){add(T(0.6,0.04,24),core,0,0,0.95);star(0,0,2.25,0.11);}
    if(VOID){const r=add(T(1.0,0.035,32),core,0,0,0.6);FX.push({m:r,spinZ:1.8});shards(0,0,0.4,4,1.35,0.08,1.4);}
    if(PRIM){for(const y of[-0.3,0,0.3])add(T(0.2,0.04,10),vine,0,y,0.33,Math.PI/2);shards(0,0,0.4,3,1.4,0.09,1.2,leaf);}
    rot=0;hand='L';cy=0;}
  else{/* rod */cyl(0.03,0.09,6.6,!basic&&tier>=3?(B>=2?crystal:metal):wood,3);cyl(0.12,0.12,0.9,dark,0);add(new THREE.CylinderGeometry(0.26+B*0.015,0.26+B*0.015,0.16,12),B>=2?crystal:metal,0.2,0.75,0,0,0,Math.PI/2);if(B>=2)add(new THREE.CylinderGeometry(0.12,0.12,0.22,8),core,0.2,0.75,0,0,0,Math.PI/2);
    for(const y of[1.6,3.2,4.6,6.1])add(T(0.07,0.02,8),gold,0,y,0.06);cyl(B>=2?0.018:0.008,B>=2?0.018:0.008,1.6,B>=2?core:cream,5.5,0,0.06);
    if(B<2)add(new THREE.SphereGeometry(0.14,8,6),new THREE.MeshLambertMaterial({color:LC(0xe8322a)}),0,4.7,0.06);else{const m=add(O(0.18),gem,0,4.7,0.06);m.scale.y=1.6;FX.push({m,spin:2});}
    if(B>=1){add(O(0.16),gem,0,-0.56,0);for(const y of[-0.35,0.35])cyl(0.135,0.135,0.08,gold,y);}if(acc)cyl(0.1,0.1,0.08,gold,1.1);
    if(B>=2){add(C(0.09,0.7,5),crystal,0,6.6,0);for(const y of[2.4,3.9,5.3])add(O(0.1),crystal,0,y,0).scale.y=2;}
    if(B===3){for(const s of[-1,1]){const m=prof(mir([[-0.1,0],[0,0.85]]),0.05,crystal,0.03,0.03);m.position.set(s*0.1,0.5,0);m.rotation.z=-s*1.9;}shards(0,6.2,0,3,0.5,0.06,2.4);}
    if(CEL){for(const s of[-1,1])sub(s*0.1,0.55,0,0,0,0,()=>feathers(3,1.3,s));add(T(0.3,0.035,20),core,0,6.35,0,Math.PI/2);star(0,6.95,0,0.1);}
    if(VOID){ring(0.2,0.75,0,0.6,0.03,1.3,1.8);shards(0,6.3,0,4,0.55,0.06,1.5);}
    if(PRIM){vines(-0.3,4.6,0.11,7);for(const s of[-1,1])antler(s,s*0.08,0.5,0.6);shards(0,6.2,0,3,0.6,0.07,1.2,leaf);}
    rot=0.9;cy=3;}
  if(!basic){const SP={sword:[0.3,3.6],axe:[1.3,1.9],staff:[0.7,1.6],bow:[0.25,3.4],rod:[0.25,5.2]}[t],bz=t==='bow'?0.4:0;
    const spr=(tex,c,blend,x,y,z,sc,op)=>{const sp=new THREE.Sprite(new THREE.SpriteMaterial({map:tex,color:c,blending:blend,depthWrite:false,transparent:true,opacity:op}));sp.position.set(x,y,z);sp.scale.setScalar(sc);G.add(sp);return sp;};
    const glints=(n,c,sc)=>{for(let k=0;k<n;k++){const u=n>1?k/(n-1):0.5,sp=spr(starTex,c,THREE.AdditiveBlending,(k%2?1:-1)*SP[0]*(0.5+0.5*((k*37)%10)/10),cy+(u-0.5)*SP[1],bz+(k%3-1)*0.2,0.01,1);FX.push({m:sp,tw:[sc*(0.7+0.6*((k*53)%10)/10),k*1.9,1.6+((k*29)%10)/8]});}};
    const blot=(sc,op)=>spr(glowTex,0x000000,THREE.NormalBlending,0,cy,bz,sc,op);
    if(aura&&B>=2&&tier!==7&&tier!==9)glow(0,cy,0,2.2+tier*0.28,tier===5||tier===6?0.62:0.3+tier*0.03);
    if(tier===4)glints(3,0xbfd8ff,0.9);
    if(tier===5||tier===6){glints(7,0xffffff,1.25);spr(glowTex,gcol,THREE.AdditiveBlending,0,cy,bz,5.2,0.22);}
    if(tier===7){blot(4.4,0.55);glints(3,0xffffff,0.8);}
    if(tier===8){spr(glowTex,LC(0x1030ff),THREE.AdditiveBlending,0,cy,bz,6,0.4);glints(6,0xcff2ff,1.1);
      for(let k=0;k<6;k++){const m=add(O(0.07),core);m.userData.nf=1;m.scale.set(1,2.2,0.5);FX.push({m,orbit:[0,cy+(k%3-1)*SP[1]*0.3,bz,Math.max(0.9,SP[0]*2.2)+0.25*(k%2),k*1.047,1.1+0.25*(k%3)]});}
      for(const q of[[1.15,0.7],[-0.9,-0.5]]){const m=add(T(Math.max(1.1,SP[0]*2.6),0.016,48),core,0,cy,bz,q[0]);m.userData.nf=1;FX.push({m,spinZ:q[1]});}}
    if(tier===9){blot(8.5,0.8);blot(4.6,0.95);const vc={sword:[0,0.05,0,0.62],axe:[0,cy,0,0.8],staff:[0,4.63,0,1.25],bow:[0,0,0.75,0.7],rod:[0.2,0.75,0,0.6]}[t],R=vc[3];
      if(t!=='staff')add(new THREE.SphereGeometry(R*0.31,20,14),new THREE.MeshBasicMaterial({color:0x000000}),vc[0],vc[1],vc[2]);
      for(const q of[[1.2,0,1,2.4],[1.75,0.9,0.72,-3.1]]){const m=add(new THREE.RingGeometry(0.3,1,56,1),tierMat({mode:4,a:'#f4ecff',b:'#5a1ed0',glow:q[3],add:true}),vc[0],vc[1],vc[2],q[0],q[1],0);m.scale.setScalar(R*q[2]*1.9);m.castShadow=false;}
      for(let k=0;k<14;k++){const m=add(O(0.05),core);m.castShadow=false;m.userData.nf=1;FX.push({m,suck:[vc[0],vc[1],vc[2],2.1+0.9*((k*7)%5)/5,k/14,0.3+0.12*(k%3),k*2.4]});}}
    if(tier===10){const h1=spr(glowTex,new THREE.Color().setHSL(0.86,0.7,0.7),THREE.AdditiveBlending,0,cy,bz,4.6,0.16);FX.push({m:h1,hue:0});glints(4,0xffffff,0.95);for(const f of FX)if(f.tw)f.hue=f.tw[1]*0.13;
      for(const sp of G.children)if(sp.isSprite&&sp!==h1&&sp.material.map===glowTex&&!FX.some(f=>f.m===sp))FX.push({m:sp,hue:0.5});
      const m=add(T(Math.max(1.2,SP[0]*2.8),0.03,56),tierMat({mode:3,seed:0.2,gloss:0.3,glow:0.3,facet:0}),0,cy,bz,1.25);m.userData.nf=1;FX.push({m,spinZ:1.4});}}
  // weapon-space positions for the tier shader, so its pattern flows across every part as one piece
  G.updateMatrixWorld(true);{const v=new THREE.Vector3();G.traverse(m=>{if(m.isMesh&&m.material.userData.tier){const p=m.geometry.attributes.position,a=new Float32Array(p.count*3);for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i).applyMatrix4(m.matrixWorld);a[i*3]=v.x;a[i*3+1]=v.y;a[i*3+2]=v.z;}m.geometry.setAttribute('gp',new THREE.BufferAttribute(a,3));}});}
  G.userData.rot=rot;G.userData.hand=hand;G.userData.big=big;G.scale.setScalar(1.25*big);return G;}
function wpnBuild(t,tier,basic){if(KINDS5.includes(t))return wpnFancy(t,tier,basic);const G=new THREE.Group(),css=basic?'#a99a84':TIERS[tier].c,col=new THREE.Color(css).convertSRGBToLinear(),e=basic?0:tier>=9?1.2:tier>=6?0.75:tier>=4?0.4:tier>=2?0.14:0;
  const metal=new THREE.MeshPhongMaterial({color:!basic&&tier===9?new THREE.Color(0x0c0414):col.clone(),emissive:col.clone().multiplyScalar(e),shininess:110,specular:0xffffff,flatShading:true});
  const dark=new THREE.MeshPhongMaterial({color:LC(0x2a1c12),shininess:20}),wood=new THREE.MeshLambertMaterial({color:LC(0x8a5c34)}),gold=new THREE.MeshPhongMaterial({color:LC(basic?0x8a8478:0xe8b84a),shininess:90,specular:0xffffff}),gem=new THREE.MeshBasicMaterial({color:col,toneMapped:false}),cream=new THREE.MeshLambertMaterial({color:LC(0xf0e6cc)});
  const add=(geo,mat,x,y,z,rx,ry,rz)=>{const m=new THREE.Mesh(geo,mat);m.position.set(x||0,y||0,z||0);m.rotation.set(rx||0,ry||0,rz||0);m.castShadow=true;G.add(m);return m;};
  const blade=(pts,d,mat)=>{const s=new THREE.Shape();pts.forEach((p,i)=>i?s.lineTo(p[0],p[1]):s.moveTo(p[0],p[1]));const g=new THREE.ExtrudeGeometry(s,{depth:d,bevelEnabled:true,bevelThickness:d*0.9,bevelSize:0.09,bevelSegments:1});g.translate(0,0,-d/2);return add(g,mat||metal);};
  const cyl=(r0,r1,h,mat,y,x,z,rx,rz)=>add(new THREE.CylinderGeometry(r0,r1,h,10),mat,x||0,y,z||0,rx||0,0,rz||0);
  const tube=(pts,r,mat)=>add(new THREE.TubeGeometry(new THREE.QuadraticBezierCurve3(...pts.map(p=>new THREE.Vector3(p[0],p[1],p[2]))),16,r,7),mat);
  const glow=(x,y,z,s,op)=>{const sp=new THREE.Sprite(new THREE.SpriteMaterial({map:glowTex,color:col,blending:THREE.AdditiveBlending,depthWrite:false,transparent:true,opacity:op||0.7}));sp.position.set(x,y,z);sp.scale.setScalar(s);G.add(sp);return sp;};
  const grip=(y0,len)=>{cyl(0.13,0.13,len,dark,y0-len/2);for(let k=0;k<3;k++)cyl(0.15,0.15,0.07,gold,y0-len*(0.2+k*0.3));};
  let cy=1.6,rot=Math.PI/2,hand='R';G.userData.fx=[];
  if(t==='sword'||t==='dagger'){const L=t==='dagger'?1.9:3.5,w=t==='dagger'?0.24:0.3;blade([[-w*0.85,0],[-w,L-0.9],[0,L],[w,L-0.9],[w*0.85,0]],0.07);
    add(new THREE.BoxGeometry(0.07,L*0.62,0.2),tier>=4&&!basic?gem:dark,0,L*0.4,0);add(new THREE.BoxGeometry(1.5,0.24,0.36),gold,0,-0.06,0);for(const s of[-1,1])add(new THREE.OctahedronGeometry(0.2),gold,s*0.8,-0.06,0);
    add(new THREE.OctahedronGeometry(0.16),gem,0,-0.06,0.2);grip(-0.18,0.9);add(new THREE.OctahedronGeometry(0.24),gem,0,-1.28,0);cy=L*0.55;}
  else if(t==='machete'){blade([[-0.22,0],[-0.24,2.3],[0.05,3.2],[0.66,3.0],[0.56,1.6],[0.32,0]],0.06);add(new THREE.BoxGeometry(0.7,0.2,0.34),gold,0.05,-0.08,0);grip(-0.18,1);add(new THREE.BoxGeometry(0.34,0.24,0.3),gold,0.04,-1.26,0);cy=1.7;}
  else if(t==='spear'){cyl(0.09,0.1,5.6,wood,1.2);blade([[0,0],[-0.36,0.55],[0,1.9],[0.36,0.55]],0.07).position.y=4;cyl(0.15,0.15,0.3,gold,3.9);cyl(0.13,0.13,0.5,dark,0);
    add(new THREE.ConeGeometry(0.2,0.8,6),new THREE.MeshLambertMaterial({color:LC(0xc8322a)}),0,3.4,0,Math.PI);cyl(0.14,0.02,0.4,gold,-1.75);cy=4.9;}
  else if(t==='axe'){cyl(0.1,0.12,3.8,wood,1.0);blade([[0.08,-0.5],[0.95,-0.95],[1.25,0],[0.95,0.95],[0.08,0.5]],0.09).position.y=2.45;add(new THREE.BoxGeometry(0.5,0.7,0.34),metal,-0.2,2.45,0);
    add(new THREE.ConeGeometry(0.16,0.5,5),metal,-0.6,2.45,0,0,0,Math.PI/2);cyl(0.14,0.14,0.2,gold,1.9);cyl(0.14,0.14,0.2,gold,3.0);cyl(0.14,0.12,0.6,dark,-0.4);cy=2.45;}
  else if(t==='staff'||t==='wand'){const W=t==='wand',H=W?1.9:5.2,top=W?1.5:3.3;cyl(W?0.05:0.09,W?0.07:0.11,H,wood,top-H/2);cyl(W?0.08:0.13,W?0.08:0.13,0.14,gold,top-0.2);
    if(!W){const tr=add(new THREE.TorusGeometry(0.62,0.09,6,16,Math.PI*1.45),gold,0,top+0.72,0,0,0,-Math.PI*0.225);for(const s of[-1,1])add(new THREE.ConeGeometry(0.1,0.4,5),gold,s*0.47,top+1.32,0,0,0,s*-0.5);cyl(0.14,0.04,0.4,gold,top-H-0.1);}
    const orb=add(W?new THREE.OctahedronGeometry(0.2):new THREE.IcosahedronGeometry(0.36,0),gem,0,top+(W?0.35:0.72),0);if(W)orb.scale.y=1.8;G.userData.fx.push({m:orb,spin:2});glow(0,top+(W?0.35:0.72),0,W?1.6:2.8,0.85);
    for(let k=0;k<(W?2:3);k++){const sh=add(new THREE.OctahedronGeometry(W?0.07:0.11),gem,0,0,0);G.userData.fx.push({m:sh,orbit:[0,top+(W?0.35:0.72),0,W?0.42:0.85,k*2.1,2.4]});}rot=0.3;cy=top+0.6;}
  else if(t==='tome'){add(new THREE.BoxGeometry(1.5,1.9,0.4),metal,0,1.2,0);add(new THREE.BoxGeometry(1.34,1.74,0.3),cream,0.08,1.2,0);add(new THREE.BoxGeometry(0.16,1.94,0.46),gold,-0.72,1.2,0);
    for(const z of[-0.21,0.21]){add(new THREE.OctahedronGeometry(0.26),gem,0,1.2,z).scale.z=0.3;for(const a of[[-1,-1],[1,-1],[-1,1],[1,1]])add(new THREE.BoxGeometry(0.22,0.22,0.03),gold,a[0]*0.6,1.2+a[1]*0.8,z);}
    glow(0,1.2,0,3,0.6);for(let k=0;k<3;k++){const sh=add(new THREE.OctahedronGeometry(0.09),gem,0,0,0);G.userData.fx.push({m:sh,orbit:[0,1.2,0,1.15,k*2.1,1.8]});}rot=0.5;cy=1.2;}
  else if(t==='bow'){tube([[0,-2,-0.55],[0,0,1.25],[0,2,-0.55]],0.1,metal);cyl(0.014,0.014,4,cream,0,0,-0.55);add(new THREE.BoxGeometry(0.26,0.9,0.3),dark,0,0,0.33);for(const s of[-1,1]){add(new THREE.OctahedronGeometry(0.16),gem,0,s*2.02,-0.55);cyl(0.13,0.13,0.12,gold,s*0.5,0,0.33);}
    cyl(0.03,0.03,2.2,wood,0,0,0.5,Math.PI/2);add(new THREE.ConeGeometry(0.09,0.34,5),metal,0,0,1.75,Math.PI/2);rot=0;hand='L';cy=0;}
  else if(t==='crossbow'){add(new THREE.BoxGeometry(0.3,2.8,0.34),wood,0,-1.2,0);tube([[-1.5,-2.0,0],[0,-2.75,0],[1.5,-2.0,0]],0.09,metal);cyl(0.014,0.014,3,cream,-2.0,0,0,0,Math.PI/2);add(new THREE.BoxGeometry(0.4,0.3,0.4),gold,0,-2.5,0);
    cyl(0.03,0.03,1.5,metal,-1.6,0,0.2);add(new THREE.ConeGeometry(0.09,0.3,5),gem,0,-2.5,0.2,Math.PI);add(new THREE.BoxGeometry(0.2,0.5,0.5),dark,0,-0.3,-0.3);rot=0;hand='L';cy=-2;}
  else if(t==='blowgun'){cyl(0.11,0.11,3.6,new THREE.MeshLambertMaterial({color:LC(0xc9b06a)}),-0.8);for(const y of[0.6,-0.4,-1.4,-2.3])cyl(0.13,0.13,0.1,metal,y);cyl(0.16,0.12,0.3,gold,0.95);add(new THREE.ConeGeometry(0.05,0.4,5),gem,0,-2.8,0,Math.PI);rot=0;hand='L';cy=-1.5;}
  else if(t==='rod'){cyl(0.03,0.09,6.6,!basic&&tier>=3?(B>=2?crystal:metal):wood,3);cyl(0.12,0.12,0.9,dark,0);const rl=add(new THREE.CylinderGeometry(0.26,0.26,0.16,10),metal,0.2,0.75,0,0,0,Math.PI/2);for(const y of[1.6,3.2,4.6,6.1])add(new THREE.TorusGeometry(0.07,0.02,5,8),gold,0,y,0.06);
    cyl(0.008,0.008,1.6,cream,5.5,0,0.06);add(new THREE.SphereGeometry(0.14,8,6),new THREE.MeshLambertMaterial({color:LC(0xe8322a)}),0,4.7,0.06);rot=0.9;cy=3;}
  if(!basic&&tier>=4)glow(0,cy,0,2.2+tier*0.28,0.35+tier*0.03);
  if(!basic&&tier>=7)for(let k=0;k<4;k++){const sp=glow(0,0,0,0.5,1);G.userData.fx.push({m:sp,orbit:[0,cy,0,0.9+tier*0.05,k*1.57,3.2],bob:1});}
  if(!basic&&tier===10){const vine=new THREE.MeshLambertMaterial({color:LC(0x4fbf3a)}),leaf=new THREE.MeshLambertMaterial({color:LC(0x8dff3a),side:THREE.DoubleSide});
    for(let k=0;k<5;k++){const y=cy-1.4+k*0.7;add(new THREE.TorusGeometry(0.3,0.05,5,10),vine,0,y,0,Math.PI/2+0.4*(k%2?1:-1));add(new THREE.ConeGeometry(0.12,0.4,4),leaf,(k%2?0.36:-0.36),y+0.1,0.1,0,0,k%2?-1:1);}}
  G.userData.rot=rot;G.userData.hand=hand;G.scale.setScalar(1.25);return G;}
let wR=null,wL=null,wCur=null,wKey='';
function wpnSync(){if(!wR){wR=new THREE.Group();wR.position.set(0,-1.85,0.2);player.armR.add(wR);wL=new THREE.Group();wL.position.set(0,-1.85,0.2);player.armL.add(wL);}
  const it=held<0&&!ZP.on&&hbSel>=0&&hbSel<3?eqItem(HB_TOOLS[hbSel]):null,show=it&&!(it.t==='rod'&&fishS.st),key=show?it.t+':'+it.tier+(it.basic?'b':''):'';
  if(key===wKey)return;wKey=key;if(wCur){wCur.parent.remove(wCur);wpnFree(wCur);wCur=null;}if(!show)return;wCur=wpnBuild(it.t,it.tier,it.basic);wCur.userData.k=[it.t,it.tier,!!it.basic];const h=wCur.userData.hand==='L'?wL:wR;h.rotation.set(wCur.userData.rot,0,0);h.add(wCur);}
let wFp=null;const _hc=new THREE.Color();
// a weapon that leaves the hand gives its GPU buffers and shader materials back (textures are shared and stay)
function wpnFree(g){g.traverse(o=>{if(o.isMesh){if(o.geometry)o.geometry.dispose();const m=o.material;if(m&&m.dispose)m.dispose();}else if(o.isSprite&&o.material)o.material.dispose();});}
function wpnAnim(t){WPT.value=t;for(const W of[wCur,wFp]){if(!W)continue;for(const f of W.userData.fx){if(f.spin)f.m.rotation.y=t*f.spin;if(f.spinZ)f.m.rotation.z=t*f.spinZ;if(f.float)f.m.position.y=f.float[0]+Math.sin(t*2+f.float[2])*f.float[1];
    if(f.orbit){const o=f.orbit,a=o[4]+t*o[5];f.m.position.set(o[0]+Math.cos(a)*o[3],o[1]+(f.bob?Math.sin(a*1.7)*0.9:Math.sin(a*2)*0.15),o[2]+Math.sin(a)*o[3]);}
    if(f.tw){const k=Math.pow(Math.max(0,Math.sin(t*f.tw[2]+f.tw[1])),6);f.m.scale.setScalar(0.01+f.tw[0]*k);f.m.material.rotation=t*0.6+f.tw[1];}
    if(f.suck){const o=f.suck,u=(t*o[5]+o[4])%1,r=o[3]*Math.pow(1-u,1.6),a=o[6]+u*11;f.m.position.set(o[0]+Math.cos(a)*r,o[1]+Math.sin(a)*r*0.55+Math.sin(o[6])*r*0.5,o[2]+Math.sin(a)*r*0.8);f.m.scale.setScalar(Math.min(1,u*8)*(0.35+1.3*(1-u)));}
    if(f.hue!==undefined)f.m.material.color.copy(_hc.setHSL((t*0.16+f.hue)%1,0.7,0.7));}}}
/* a glowing arc that follows every melee swing, in the colour of the weapon's tier */
const SLASH=[],slashGeo=new THREE.RingGeometry(0.55,1,24,1,-1.15,2.3);
function slashAdd(reach,css){const m=new THREE.Mesh(slashGeo,new THREE.MeshBasicMaterial({color:new THREE.Color(css).convertSRGBToLinear(),transparent:true,opacity:0.9,blending:THREE.AdditiveBlending,depthWrite:false,side:THREE.DoubleSide,toneMapped:false}));
  m.rotation.order='YXZ';m.rotation.set(-Math.PI/2-0.25,P.face-Math.PI/2,0);m.position.set(P.x,P.y+3*AV,P.z);m.scale.setScalar(reach);scene.add(m);SLASH.push({m,t:0,f:P.face});}
function slashUpdate(dt){for(let i=SLASH.length-1;i>=0;i--){const s=SLASH[i];s.t+=dt;const u=s.t/0.24;if(u>=1){scene.remove(s.m);s.m.material.dispose();SLASH.splice(i,1);continue;}s.m.material.opacity=0.9*(1-u);s.m.rotation.y=s.f-Math.PI/2+(0.9-u*1.8);s.m.position.set(P.x,P.y+3*AV,P.z);}}
