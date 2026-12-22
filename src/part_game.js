/* =====================================================================
   map image (shared by minimap and full map)
   ===================================================================== */
const MAPPX=640,mapCanvas=document.createElement('canvas');mapCanvas.width=mapCanvas.height=MAPPX;
(function(){const c=mapCanvas.getContext('2d'),im=c.createImageData(MAPPX,MAPPX),d=im.data,s=2*WORLD/MAPPX;
  for(let py=0;py<MAPPX;py++)for(let px=0;px<MAPPX;px++){const x=-WORLD+(px+0.5)*s,z=-WORLD+(py+0.5)*s,h=getHeight(x,z),k=nearIdx(x,z);
    let r=CR[k],g=CG[k],b=CB[k];
    if(h<0){const t=smooth(0,14,-h);r=lerp(0.45,0.1,t);g=lerp(0.82,0.42,t);b=lerp(0.9,0.72,t);}
    else{const sh=1+Math.max(-0.3,Math.min(0.3,(getHeight(x-6,z-6)-getHeight(x+6,z+6))*0.03));r*=sh*1.12;g*=sh*1.12;b*=sh*1.12;}
    const o=(py*MAPPX+px)*4;d[o]=Math.min(255,r*255);d[o+1]=Math.min(255,g*255);d[o+2]=Math.min(255,b*255);d[o+3]=255;}
  c.putImageData(im,0,0);
  const P=v=>(v+WORLD)/s;c.fillStyle='#ff8a2a';c.beginPath();c.arc(P(VOLC.x),P(VOLC.z),10,0,7);c.fill();
  c.strokeStyle='#8f6233';c.lineWidth=3;for(const b of SITES.bridges){c.beginPath();c.moveTo(P(b.x+b.tz*50),P(b.z-b.tx*50));c.lineTo(P(b.x-b.tz*50),P(b.z+b.tx*50));c.stroke();}
  const sp=SITES.spawn;c.beginPath();c.moveTo(P(sp.x+sp.dx*40),P(sp.z+sp.dz*40));c.lineTo(P(sp.x+sp.dx*150),P(sp.z+sp.dz*150));c.stroke();
  c.fillStyle='#b9b5a0';c.fillRect(P(SITES.temple.x)-8,P(SITES.temple.z)-8,16,16);c.fillStyle='#ffd23f';c.fillRect(P(SITES.temple.x)-3,P(SITES.temple.z)-3,6,6);
})();

/* =====================================================================
   player (blocky avatar, as it will be in Roblox)
   ===================================================================== */
const player=(function(){const g=new THREE.Group(),M=h=>new THREE.MeshLambertMaterial({color:LC(h)});
  const skin=M(0xe8b98a),shirt=M(0xc9973a),pants=M(0x4a6238),hatM=M(0x80623a),pack=M(0xa8352b),boot=M(0x3a2c20);
  const box=(w,h,d,m)=>{const me=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);me.castShadow=true;me.receiveShadow=true;return me;};
  const torso=box(2,2,1,shirt);torso.position.y=3;g.add(torso);
  const cv=document.createElement('canvas');cv.width=cv.height=64;const c=cv.getContext('2d');c.fillStyle='#e8b98a';c.fillRect(0,0,64,64);
  c.fillStyle='#2b2118';c.fillRect(17,22,8,11);c.fillRect(39,22,8,11);c.fillRect(20,42,24,5);c.fillRect(16,38,5,5);c.fillRect(43,38,5,5);
  const ft=new THREE.CanvasTexture(cv);ft.magFilter=THREE.NearestFilter;ft.encoding=THREE.sRGBEncoding;const face=new THREE.MeshLambertMaterial({map:ft});
  const head=new THREE.Mesh(new THREE.BoxGeometry(1.25,1.25,1.25),[skin,skin,skin,skin,face,skin]);head.castShadow=true;head.position.y=4.65;g.add(head);
  const brim=box(2.3,0.2,2.3,hatM);brim.position.y=5.3;g.add(brim);const crown=box(1.4,0.65,1.4,hatM);crown.position.y=5.7;g.add(crown);const band=box(1.45,0.2,1.45,pack);band.position.y=5.5;g.add(band);
  // expedition backpack, always worn: canvas body with a flap and buckles, front and side pockets, bedroll on top, canteen, shoulder straps
  {const cvs=M(0x8a6238),dk=M(0x5a3d22),strap=M(0x3a2718),roll=M(0x5f8a45),brass=M(0xe0b84a),tin=M(0xa8b4bc),add=(m,x,y,z,rx,rz)=>{m.position.set(x,y,z);if(rx)m.rotation.x=rx;if(rz)m.rotation.z=rz;g.add(m);return m;};
    add(box(1.75,1.95,0.9,cvs),0,3.02,-0.97);add(box(1.83,0.55,0.98,dk),0,3.86,-0.97);add(box(1.83,0.5,0.1,dk),0,3.52,-1.45,0.12);
    add(box(1.2,0.85,0.32,dk),0,2.62,-1.55);add(box(1.26,0.22,0.36,cvs),0,3.02,-1.56);
    for(const s of[-1,1]){add(box(0.34,0.9,0.62,dk),s*1.03,2.7,-0.97);add(box(0.16,0.55,0.06,strap),s*0.42,3.5,-1.5);add(box(0.2,0.16,0.08,brass),s*0.42,3.3,-1.53);
      add(box(0.3,2.05,0.08,strap),s*0.62,3,0.54);add(box(0.3,0.08,1.2,strap),s*0.62,4.03,-0.02);add(box(0.12,0.5,0.98,strap),s*0.55,4.36,-0.97);}
    add(box(0.2,0.16,0.08,brass),0,2.82,-1.72);
    const rl=new THREE.Mesh(new THREE.CylinderGeometry(0.38,0.38,2.05,10),roll);rl.castShadow=true;add(rl,0,4.42,-0.97,0,Math.PI/2);
    const ct=new THREE.Mesh(new THREE.CylinderGeometry(0.26,0.26,0.6,8),tin);ct.castShadow=true;add(ct,1.3,2.55,-1.05);add(box(0.14,0.14,0.14,strap),1.3,2.92,-1.05);}
  const limb=(x,y,m,foot)=>{const p=new THREE.Group();p.position.set(x,y,0);const me=box(1,2,1,m);me.position.y=-1;p.add(me);if(foot){const f=box(1.04,0.5,1.04,foot);f.position.y=-1.76;p.add(f);}g.add(p);return p;};
  const o={group:g,armL:limb(-1.5,4,skin),armR:limb(1.5,4,skin),legL:limb(-0.5,2,pants,boot),legR:limb(0.5,2,pants,boot)};
  const sl=box(1.04,0.8,1.04,shirt);sl.position.y=-0.4;o.armL.add(sl);o.armR.add(sl.clone());
  // gear: gloves, sword, bow, staff, shield (shown when equipped, tinted by tier)
  const gm=M(0x8a5a34),wm=M(0xb8bec4),sm=M(0xb8bec4),wood=M(0x5a3b1c);o.mats={shirt,hatM,boot,gm};o.wm=wm;o.sm=sm;o.gl=[];
  for(const a of[o.armL,o.armR]){const gl=box(1.1,0.55,1.1,gm);gl.position.y=-1.78;gl.visible=false;a.add(gl);o.gl.push(gl);}
  const sw=new THREE.Group();sw.position.set(0,-1.85,0.2);sw.rotation.x=-Math.PI/2;const bl=box(0.16,2.7,0.44,wm);bl.position.y=-1.65;sw.add(bl);const gd=box(0.95,0.16,0.3,wood);gd.position.y=-0.3;sw.add(gd);o.armR.add(sw);o.sword=sw;
  const bw=new THREE.Group();bw.position.set(0,-1.85,0.45);for(const sd of[-1,1]){const l=box(0.14,1.5,0.14,wm);l.position.set(0,sd*0.7,-Math.abs(sd)*0.12);l.rotation.x=sd*0.28;bw.add(l);}const str=box(0.04,2.8,0.04,M(0xe8e0c8));str.position.z=-0.36;bw.add(str);o.armL.add(bw);o.bow=bw;
  const stf=new THREE.Group();stf.position.set(0,-1.85,0.3);const rod=box(0.16,4.4,0.16,wood);rod.position.y=0.9;stf.add(rod);const orb=new THREE.Mesh(new THREE.OctahedronGeometry(0.42),new THREE.MeshBasicMaterial({color:LC(0xff8a3a),toneMapped:false}));orb.position.y=3.4;stf.add(orb);o.armR.add(stf);o.staff=stf;o.orb=orb;
  const shd=box(0.22,2,1.6,sm);shd.position.set(-0.64,-1.1,0.1);o.armL.add(shd);o.shield=shd;
  g.scale.setScalar(AV);scene.add(g);return o;})();
const blob2=new THREE.Mesh(new THREE.CircleGeometry(1.7,16),new THREE.MeshBasicMaterial({color:0x000000,transparent:true,opacity:0.3,depthWrite:false}));blob2.rotation.x=-Math.PI/2;scene.add(blob2);

const P={x:SITES.spawn.x,y:0,z:SITES.spawn.z,vy:0,face:Math.PI,onGround:true,swim:false,onPlat:false,phase:0,moving:0,hp:100,inv:0,kx:0,kz:0,poison:null,dead:false,deadT:0,lastHit:-99,swing:0,swingT:0.3,air:8,drown:0,under:false};
P.y=getHeight(P.x,P.z)+1.1;
let camYaw=Math.atan2(SITES.spawn.dx,SITES.spawn.dz),camPitch=0.3,camDist=24,fp=false;const FP_AT=10;   // closer than this counts as first person
const camT=new THREE.Vector3(P.x,P.y+4.2,P.z);
P.face=camYaw+Math.PI;

function groundAt(x,z,y){let g=getHeight(x,z);P._plat=false;
  for(const p of platforms){const dx=x-p.x,dz=z-p.z;if(dx>p.rad||dx<-p.rad||dz>p.rad||dz<-p.rad)continue;
    const lx=dx*p.c-dz*p.s,lz=dx*p.s+dz*p.c;if(lx<=p.hw&&lx>=-p.hw&&lz<=p.hd&&lz>=-p.hd&&y>=p.top-2.7&&p.top>g){g=p.top;P._plat=true;}}
  return g;}
function wallAt(x,z,y){for(const p of platforms){const dx=x-p.x,dz=z-p.z;if(dx>p.rad||dx<-p.rad||dz>p.rad||dz<-p.rad)continue;
    const lx=dx*p.c-dz*p.s,lz=dx*p.s+dz*p.c;if(lx<=p.hw+0.7&&lx>=-p.hw-0.7&&lz<=p.hd+0.7&&lz>=-p.hd-0.7&&y<p.top-2.7&&y+5>p.bot)return true;}return false;}
function canGo(nx,nz,mx,mz,force){if(Math.abs(nx)>WORLD-14||Math.abs(nz)>WORLD-14)return false;
  if(wallAt(nx,nz,P.y))return false;
  const g=groundAt(nx,nz,P.y);if(g-P.y>2.7)return false;
  if(!force&&!P.swim&&P.onGround&&!P._plat){const l=Math.hypot(mx,mz)||1,ah=getHeight(nx+mx/l*1.5,nz+mz/l*1.5);if(ah>P.y+0.6&&(ah-getHeight(P.x,P.z))/(l+1.5)>1.5)return false;}
  return true;}
function tryMove(mx,mz,force){if(canGo(P.x+mx,P.z+mz,mx,mz,force)){P.x+=mx;P.z+=mz;}else if(mx&&canGo(P.x+mx,P.z,mx,0,force))P.x+=mx;else if(mz&&canGo(P.x,P.z+mz,0,mz,force))P.z+=mz;}
function pushOut(){const ci=Math.floor(P.x/CG_S),cj=Math.floor(P.z/CG_S);
  for(let a=-1;a<=1;a++)for(let b=-1;b<=1;b++){const arr=colGrid.get((ci+a)*4096+(cj+b));if(!arr)continue;
    for(let k=0;k<arr.length;k+=3){const dx=P.x-arr[k],dz=P.z-arr[k+1],rr=arr[k+2]+1.1,d2=dx*dx+dz*dz;if(d2<rr*rr&&d2>1e-6){const d=Math.sqrt(d2);P.x=arr[k]+dx/d*rr;P.z=arr[k+1]+dz/d*rr;}}}}

/* ---------- input ---------- */
const keys={},stick={x:0,y:0,id:null};let jumpHeld=false,runToggle=false,diveHeld=false;const AIR_MAX=8;const ptrs=new Map();let pinch=0;
const stickZone=document.getElementById('stickZone'),stickEl=document.getElementById('stick'),knobEl=document.getElementById('knob');
const btnView=document.getElementById('btnView');
// zoom: pulling all the way in snaps to first person, pushing out returns to third person
function zoomBy(f){let d=Math.max(camDist,2.4)*f;if(d<FP_AT)d=f<1?0:FP_AT+0.2;camDist=Math.min(140,d);}
let camEff=30;
function setFP(on){if(on)camDist=0;else if(camDist<FP_AT)camDist=22;}
btnView.addEventListener('click',()=>setFP(!fp));
addEventListener('keydown',e=>{keys[e.code]=true;if(e.code===KB.jump&&!e.repeat)P.jb=0.15;const a=KACT[e.code];if(e.code==='Space'||e.code.startsWith('Arrow')||a||Object.values(KB).includes(e.code))e.preventDefault();if(e.repeat&&a!=='attack')return;
  if(a==='map')toggleMap();if(a==='view')setFP(!fp);if(a==='bag')toggleBag();if(a==='shop')toggleEq();if(a==='attack')playerAttack();if(e.code==='KeyN'&&!a&&!Object.values(KB).includes('KeyN'))toggleSound();if(a==='act'&&actFn)actFn();if(a==='away'&&held>=0)putAway();if(a==='drop'&&held>=0){const nm=dropHeld();if(nm){sfx('lift');toast('Dropped '+nm);}}if(a==='lock')lockToggle();if(a&&a[0]==='s'&&a[1]==='k')skCast(+a[2]-1);if(a==='home')goHome();
  if(e.code==='Escape'){toggleMap(false);toggleBag(false);toggleEq(false);ctrlClose();}});
addEventListener('keyup',e=>{keys[e.code]=false;});
const keysClear=()=>{for(const k in keys)keys[k]=false;jumpHeld=false;zoomHeld=false;};
addEventListener('blur',keysClear);document.addEventListener('visibilitychange',keysClear);addEventListener('contextmenu',e=>{if(e.target===view||view.contains(e.target))e.preventDefault();});
addEventListener('keydown',e=>{if(e.key==='Meta'||e.key==='OS')keysClear();if(e.metaKey||(e.ctrlKey&&e.code!==KB.run&&e.code!==KB.dive)||e.altKey){for(const k in keys)if(k!==e.code&&!/^(Control|Alt|Meta|Shift)/.test(k))keys[k]=false;}},true);
addEventListener('keyup',e=>{if(e.key==='Meta'||e.key==='OS')keysClear();},true);
function touchMode(){if(!document.body.classList.contains('touch')){document.body.classList.add('touch');document.getElementById('help').textContent='Stick to move · drag to look · pinch all the way in for first person';}}
if(coarse)touchMode();
function stickMove(e){const r=stickEl.getBoundingClientRect(),m=r.width*0.42;let dx=e.clientX-(r.left+r.width/2),dy=e.clientY-(r.top+r.height/2);const l=Math.hypot(dx,dy);if(l>m){dx*=m/l;dy*=m/l;}stick.x=dx/m;stick.y=dy/m;knobEl.style.transform='translate('+dx+'px,'+dy+'px)';}
// The stick used to stay locked when a hard drag carried the finger off the screen edge: the "up" never reached this element,
// and a stuck id also refused every new touch. Now a new touch always takes over, and the stick lets go on ANY ending:
// up or cancel anywhere in the window, lost capture, no fingers left on the glass, a mouse button no longer held, tab hidden.
function stickRelease(){stick.id=null;stick.x=stick.y=0;knobEl.style.transform='';ctrlStickReset();}
stickZone.addEventListener('pointerdown',e=>{e.preventDefault();stick.id=e.pointerId;try{stickZone.setPointerCapture(e.pointerId);}catch(_){ }stickMove(e);});
stickZone.addEventListener('pointermove',e=>{if(e.pointerId!==stick.id)return;if(e.pointerType==='mouse'&&e.buttons===0){stickRelease();return;}stickMove(e);});
stickZone.addEventListener('lostpointercapture',e=>{if(e.pointerId===stick.id)stickRelease();});
for(const ev of['pointerup','pointercancel'])addEventListener(ev,e=>{if(e.pointerId===stick.id)stickRelease();if(ptrs.delete(e.pointerId))pinch=0;},true);
for(const ev of['touchend','touchcancel'])addEventListener(ev,e=>{if(e.touches.length===0){stickRelease();ptrs.clear();pinch=0;jumpHeld=false;}},{capture:true,passive:true});
function inputReset(){stickRelease();ptrs.clear();pinch=0;jumpHeld=false;for(const k in keys)keys[k]=false;}
addEventListener('blur',inputReset);document.addEventListener('visibilitychange',()=>{if(document.hidden)inputReset();});
// mouse: a left click (without dragging the view) attacks, a right click places / gathers / builds
let mClick=null;
// Mouse and finger movement is collected and fed into the camera over the next few frames instead of in one jump,
// and single spikes (a known pointer-lock glitch, or a dropped frame) are clipped, so turning stays smooth and easy to aim.
let lookPX=0,lookPY=0;
function lookBy(dx,dy,k0){const k=(k0||1)*LOOK.sens*(fp?0.0041:0.0053)/zoomK,cl=v=>Math.max(-90,Math.min(90,v));lookPX-=cl(dx)*k;lookPY+=cl(dy)*k*0.82;}
function lookTick(dt){if(!lookPX&&!lookPY)return;const f=1-Math.exp(-dt*26),ax=lookPX*f,ay=lookPY*f;camYaw+=ax;lookPX-=ax;camPitch=Math.max(fp?-1.45:-0.25,Math.min(1.45,camPitch+ay));lookPY-=ay;
  if(Math.abs(lookPX)<1e-5)lookPX=0;if(Math.abs(lookPY)<1e-5)lookPY=0;}
/* ---- mouse lock: the cursor disappears and moving the mouse turns the view, no dragging. Esc gets the cursor back; a click on the game locks it again.
   Where the browser refuses a real lock (some embedded pages do), the cursor is hidden over the game and plain mouse movement turns the view instead. */
const mLocked=()=>document.pointerLockElement===view,mFree=()=>LOOK.lock&&LOOK.free&&!uiOpen()&&view.matches(':hover');
const uiOpen=()=>mapOpen||bagOpen||eqOpen||pfBusy||rwOpen||ctrlBox.classList.contains('open');
function mLockTry(){if(!LOOK.lock||mLocked()||uiOpen()||LOOK.free)return;try{const r=view.requestPointerLock();if(r&&r.catch)r.catch(()=>{LOOK.free=true;view.classList.add('freelook');});}catch(_){LOOK.free=true;view.classList.add('freelook');}}
function lockToggle(){if(LOOK.lock&&!mLocked()&&!LOOK.free){mLockTry();sfx('ui');return;}   // after Esc, L locks again instead of switching off
  LOOK.lock=!LOOK.lock;if(LOOK.lock){LOOK.free=false;mLockTry();toast('Mouse lock on · move the mouse to look · '+keyName(KB.lock)+' or wheel click to turn off','good');}
  else{LOOK.free=false;if(mLocked())document.exitPointerLock();view.classList.remove('freelook');toast('Mouse lock off · drag to look');}sfx('ui');}
// pressing the wheel (middle button) switches mouse lock on and off, wherever the pointer is, as long as no menu is open
addEventListener('pointerdown',e=>{if(e.pointerType!=='mouse'||e.button!==1)return;e.preventDefault();e.stopImmediatePropagation();if(!uiOpen())lockToggle();},true);
addEventListener('mousedown',e=>{if(e.button===1)e.preventDefault();},true);addEventListener('auxclick',e=>{if(e.button===1)e.preventDefault();},true);
document.addEventListener('pointerlockerror',()=>{if(LOOK.lock){LOOK.free=true;view.classList.add('freelook');}});
document.addEventListener('pointerlockchange',()=>{document.body.classList.toggle('locked',mLocked());});
document.addEventListener('mousemove',e=>{if(mLocked()){lookBy(e.movementX,e.movementY);return;}if(mFree()&&(e.movementX||e.movementY)&&Math.abs(e.movementX)<200)lookBy(e.movementX,e.movementY);});
setInterval(()=>{if(mLocked()&&uiOpen())document.exitPointerLock();view.classList.toggle('freelook',!!(LOOK.lock&&LOOK.free&&!uiOpen()));},200);
view.addEventListener('pointerdown',e=>{if(e.pointerType==='mouse'){if(LOOK.lock&&!mLocked()&&!LOOK.free&&e.button===0){mLockTry();return;}
  if(e.button===2){if(actFn&&!P.dead)actFn();}else if(e.button===0){if(mLocked()||mFree())playerAttack();else mClick={x:e.clientX,y:e.clientY,t:performance.now()};}}});
view.addEventListener('pointerup',e=>{if(e.pointerType==='mouse'&&e.button===0&&mClick&&Math.hypot(e.clientX-mClick.x,e.clientY-mClick.y)<6&&performance.now()-mClick.t<450)playerAttack();mClick=null;});
view.addEventListener('pointerdown',e=>{view.focus();try{view.setPointerCapture(e.pointerId);}catch(_){ }
  if(e.pointerType!=='mouse')touchMode();
  ptrs.set(e.pointerId,{x:e.clientX,y:e.clientY});if(ptrs.size===2){const a=[...ptrs.values()];pinch=Math.hypot(a[0].x-a[1].x,a[0].y-a[1].y);}});
view.addEventListener('pointermove',e=>{const p=ptrs.get(e.pointerId);if(!p)return;const dx=e.clientX-p.x,dy=e.clientY-p.y;p.x=e.clientX;p.y=e.clientY;
  if(ptrs.size===1&&!mLocked()&&!mFree())lookBy(dx,dy);
  else if(ptrs.size===2){const a=[...ptrs.values()],d=Math.hypot(a[0].x-a[1].x,a[0].y-a[1].y);if(pinch>0&&Math.abs(d-pinch)>2){zoomBy(pinch/d);pinch=d;}}});
function pUp(e){ptrs.delete(e.pointerId);pinch=0;}
view.addEventListener('pointerup',pUp);view.addEventListener('pointercancel',pUp);
view.addEventListener('wheel',e=>{e.preventDefault();zoomBy(Math.exp(e.deltaY*0.0012));},{passive:false});
view.addEventListener('contextmenu',e=>e.preventDefault());
const btnJump=document.getElementById('btnJump'),btnRun=document.getElementById('btnRun');
btnJump.addEventListener('pointerdown',e=>{e.preventDefault();jumpHeld=true;P.jb=0.15;});
for(const ev of['pointerup','pointercancel','pointerleave'])btnJump.addEventListener(ev,()=>{jumpHeld=false;});
// pointerdown (not click) so Run works while another finger is on the joystick
btnRun.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();if(P.swim){diveHeld=true;return;}runToggle=!runToggle;btnRun.setAttribute('aria-pressed',runToggle);});for(const ev of['pointerup','pointercancel','pointerleave'])btnRun.addEventListener(ev,()=>{diveHeld=false;});
document.getElementById('btnAtk').addEventListener('pointerdown',e=>{e.preventDefault();playerAttack();});
const gatherBtn=document.getElementById('gatherBtn');let gBest=null,actKey='',actFn=null,autoT=0;gatherBtn.addEventListener('click',()=>{if(actFn)actFn();});
const setWrap=document.getElementById('setWrap'),btnSet=document.getElementById('btnSet');btnSet.addEventListener('click',e=>{e.stopPropagation();const o=!setWrap.classList.contains('open');setWrap.classList.toggle('open',o);btnSet.setAttribute('aria-expanded',o);});
addEventListener('pointerdown',e=>{if(!setWrap.contains(e.target)&&setWrap.classList.contains('open')){setWrap.classList.remove('open');btnSet.setAttribute('aria-expanded',false);}},true);
const btnShadow=document.getElementById('btnShadow');btnShadow.setAttribute('aria-pressed',sun.castShadow);
btnShadow.addEventListener('click',()=>{sun.castShadow=!sun.castShadow;renderer.shadowMap.needsUpdate=true;btnShadow.setAttribute('aria-pressed',sun.castShadow);});

/* ---------- update ---------- */
const cutV=new THREE.Vector3(),lookV=new THREE.Vector3(),RUN_SAFE=10,FALL_SAFE=22;P.runT=0;P.peak=0;
function fallHurt(drop,t){const dmg=Math.round((drop-FALL_SAFE)*1.1);if(dmg<1)return;P.hp-=dmg;P.lastHit=t;camShake=Math.max(camShake,Math.min(0.8,0.2+dmg/60));sfx('hit');toast('Fall damage · −'+dmg,'bad');if(P.hp<=0)die('You fell from too high');}
function update(dt,t){
  U.time.value=t;
  const wasFp=fp;fp=camDist<FP_AT;if(fp!==wasFp){btnView.setAttribute('aria-pressed',fp);btnView.textContent=fp?'3rd':'1st';if(!fp)camPitch=Math.max(-0.25,camPitch);}
  let ix=(keys[KB.right]||keys.ArrowRight||DP.r?1:0)-(keys[KB.left]||keys.ArrowLeft||DP.l?1:0)+stick.x,iy=(keys[KB.fwd]||keys.ArrowUp||DP.u?1:0)-(keys[KB.back]||keys.ArrowDown||DP.d?1:0)-stick.y;
  let len=Math.hypot(ix,iy);if(len>1){ix/=len;iy/=len;len=1;}if(P.dead)len=0;
  const dx=-Math.sin(camYaw)*iy+Math.cos(camYaw)*ix,dz=-Math.cos(camYaw)*iy-Math.sin(camYaw)*ix;
  // crouch: the dive key (C, or Left Ctrl) on land. Slower, lower, and animals notice you from half as far away.
  const crouchKey=keys[KB.dive]||(keys.ControlLeft&&!Object.values(KB).includes('ControlLeft'));P.cr=(P.cr||0)+(((crouchKey&&!P.swim&&!P.dead)?1:0)-(P.cr||0))*Math.min(1,dt*12);
  P.jb=Math.max(0,(P.jb||0)-dt);P.coy=P.onGround?0:(P.coy||0)+dt;
  const run=(keys[KB.run]||runToggle)&&P.cr<0.3,jump=(keys[KB.jump]||jumpHeld||P.jb>0)&&!P.dead,spdMul=(1+ST.spd/100)*(P.slowT>0?0.45:1);
  // health: knockback, poison, regeneration, death timer
  P.inv=Math.max(0,P.inv-dt);P.slowT=Math.max(0,(P.slowT||0)-dt);atkCd=Math.max(0,atkCd-dt);animTick(dt);P.swing=Math.max(0,P.swing-dt);camShake=Math.max(0,camShake-dt);foeT=Math.max(0,foeT-dt);
  if(Math.abs(P.kx)+Math.abs(P.kz)>0.5){tryMove(P.kx*dt,P.kz*dt,true);const f=Math.exp(-6*dt);P.kx*=f;P.kz*=f;}
  if(P.dead){P.deadT-=dt;if(P.deadT<=0)respawn();}
  else{if(P.poison){P.poison.t-=dt;P.hp-=P.poison.dps*dt;P.lastHit=t;if(P.hp<=0)die('The venom of '+P.poison.by+' finished you');else if(P.poison.t<=0)P.poison=null;}
    P.regen=false;if(!P.poison&&t-P.lastHit>5&&P.hp<ST.hp&&!P.under&&P.runT<=RUN_SAFE){P.hp=Math.min(ST.hp,P.hp+ST.hp*0.022*dt);P.regen=true;}}
  // stamina: sprint as long as you like, but after RUN_SAFE seconds of non-stop running it starts to cost health, a little more every second
  {const running=run&&len>0.08&&!P.swim&&!P.dead;P.runT=running?P.runT+dt:Math.max(0,P.runT-dt*1.6);
    if(P.runT>RUN_SAFE&&running){if(!P.tired){P.tired=true;toast('You are exhausted · running now costs health','bad');}P.hp-=Math.min(8,1.5+(P.runT-RUN_SAFE)*0.35)*dt;P.lastHit=t;if(P.hp<=0)die('You ran until you dropped');}
    else if(P.runT<RUN_SAFE*0.5)P.tired=false;}
  let sliding=false;
  if(P.onGround&&!P.swim&&!P.onPlat){const gx=(getHeight(P.x+1.5,P.z)-getHeight(P.x-1.5,P.z))/3,gz=(getHeight(P.x,P.z+1.5)-getHeight(P.x,P.z-1.5))/3,gm=Math.hypot(gx,gz);
    if(gm>1.55){sliding=true;tryMove(-gx/gm*24*dt,-gz/gm*24*dt,true);}}
  // Moving and jumping are separate inputs: the walk velocity carries into the air (with steering), so W + Space is one forward jump.
  {const sp=(P.swim?11:run?30:16)*(1-0.55*P.cr)*spdMul*len,tvx=dx*sp,tvz=dz*sp;P.hvx=P.hvx||0;P.hvz=P.hvz||0;
    if(P.onGround||P.swim){P.hvx=tvx;P.hvz=tvz;}else{const k=Math.min(1,dt*(len>0.08?5:1.2));P.hvx+=(tvx-P.hvx)*k;P.hvz+=(tvz-P.hvz)*k;}
    if(Math.abs(P.hvx)+Math.abs(P.hvz)>0.01)tryMove(P.hvx*dt,P.hvz*dt,!P.onGround&&!P.swim);}
  if(len>0.08){
    const want=Math.atan2(dx,dz);let d=want-P.face;while(d>Math.PI)d-=2*Math.PI;while(d<-Math.PI)d+=2*Math.PI;P.face+=d*Math.min(1,dt*13);
    P.phase+=dt*(P.swim?6:run?15:10.5)*len;P.moving=Math.min(1,P.moving+dt*8);}
  else P.moving=Math.max(0,P.moving-dt*8);
  if(fp)P.face=camYaw+Math.PI;
  pushOut();
  const g=groundAt(P.x,P.z,P.y);P.onPlat=P._plat;
  if(P.swim){P.peak=P.y;
    if(g>WATER-3.3){P.swim=false;P.y=Math.max(P.y,g);P.vy=0;P.onGround=true;}
    else if(jump&&P.y>WATER-4.6){P.swim=false;P.onGround=false;P.vy=32;}
    else{// hold C (or the Dive button) to go under; let go and you float back up
      const dive=(keys[KB.dive]||(keys.ControlLeft&&!Object.values(KB).includes('ControlLeft'))||diveHeld)&&!jump,deep=P.y<WATER-4.6,tg=dive?Math.max(g+0.3,WATER-3.45-18):WATER-3.45;P.vy+=((tg-P.y)*(dive?6:deep?12:46)-P.vy*(dive?3:deep?5:9))*dt;P.y+=P.vy*dt;}
  }else{
    if(jump&&(P.onGround||P.coy<0.12)&&!sliding&&P.vy<=0.01){P.vy=50;P.onGround=false;P.jb=0;P.coy=1;}
    const wasAir=!P.onGround;P.vy-=196*dt;P.y+=P.vy*dt;
    if(P.y<=g||(P.onGround&&P.y-g<1.4)){P.y=g;P.vy=0;P.onGround=true;}else P.onGround=false;
    // fall damage: anything above a safe drop hurts, more the further you fell
    if(P.onGround){if(wasAir&&!P.dead){const drop=P.peak-P.y;if(drop>FALL_SAFE)fallHurt(drop,t);}P.peak=P.y;}else P.peak=Math.max(P.peak,P.y);
    if(g<WATER-3.3&&P.y<=WATER-3.2){P.swim=true;P.vy*=0.2;P.onGround=false;}
  }
  // breath: with your head under water you have 8 seconds of air. After that you lose health, slowly at first, then faster and faster.
  {const under=!P.dead&&P.y+5*AV<WATER-0.05;if(under){P.air=Math.max(0,P.air-dt);if(P.air<=0){P.drown+=dt;P.hp-=(1.5+P.drown*P.drown*0.9)*dt;P.lastHit=t;if(P.hp<=0)die('You ran out of air');}}else{P.air=Math.min(AIR_MAX,P.air+dt*5);P.drown=0;}P.under=under;}
  // pose
  const pg=player.group;pg.visible=!fp;pg.position.set(P.x,P.y,P.z);pg.rotation.y=P.face;
  const sw=Math.sin(P.phase)*P.moving;
  if(P.swim){player.armL.rotation.x=-1.9+sw*0.7;player.armR.rotation.x=-1.9-sw*0.7;player.legL.rotation.x=sw*0.5;player.legR.rotation.x=-sw*0.5;pg.position.y+=Math.sin(t*2.4)*0.12;}
  else if(!P.onGround){player.armL.rotation.x=player.armR.rotation.x=-2.7;player.legL.rotation.x=0.25;player.legR.rotation.x=-0.25;}
  else{player.armL.rotation.x=sw*0.95;player.armR.rotation.x=-sw*0.95;player.legL.rotation.x=-sw*0.95;player.legR.rotation.x=sw*0.95;}
  {const u=P.swim||P.dead?0:holdU();if(u>0){player.armL.rotation.x=lerp(player.armL.rotation.x,-3.05,u);player.armR.rotation.x=lerp(player.armR.rotation.x,-3.05,u);}player.armL.rotation.z=-0.2*u;player.armR.rotation.z=0.2*u;}
  if(fishS.st){player.armR.rotation.x=-1.25+((fishS.rx===undefined?0.95:fishS.rx)-0.95)*1.27+(fishS.st===2?Math.sin(t*30)*0.12:0);player.armL.rotation.x=-0.9;}
  pg.rotation.x=0;player.armR.rotation.z=player.armR.rotation.z||0;
  if(P.anim)animPose(P.anim,pg);
  else if(P.swing>0){const k=1-P.swing/P.swingT,wv=wpnVis();if(wv==='bow')player.armL.rotation.x=-1.5;else if(wv==='staff')player.armR.rotation.x=-1.5+Math.sin(k*Math.PI)*0.4;else player.armR.rotation.x=lerp(-2.7,0.7,k);}
  if(P.cr>0.02&&!P.swim){pg.position.y-=1.05*P.cr*AV;player.legL.rotation.x+=-1.05*P.cr;player.legR.rotation.x+=-1.05*P.cr;pg.rotation.x+=0.22*P.cr;}
  if(P.dead){pg.rotation.z=Math.min(1.5,(2.8-P.deadT)*4);}else pg.rotation.z=0;
  // gathering: prompt for the nearest one, automatic pick-up if a gatherer is equipped
  gBest=P.dead?null:gUpdate(t,dt);
  // one context action at a time: build the base, place or pick up a plant on a bed, otherwise gather
  {let key='',html='',col='#ffcf5a',fn=null;if(!P.dead&&hbGel>=0&&SHOP.gel[hbGel]>0){const G=GELS[hbGel];key='gel'+hbGel;html='Eat '+G.nm+' <small>+'+G.reg+' hp/s · attack ×'+G.atk+' · '+G.dur+' s</small>';col=G.c;fn=()=>gelEat(hbGel);}
    else if(!P.dead){const a=baseAction()||wildAction(!!gBest);
      if(a){key=a.key;html=a.html;col=a.col;fn=a.fn;}
      else if(gBest){const s=SPECIES[gBest.sp],gb=gBest;key='g'+gb.seed+':'+gb.sp;html='Gather '+s.nm+' <span class="r'+s.rar+'">'+RAR[s.rar]+'</span>'+incLine(s)+'<small>'+s.sci+' · 1 in '+fmtN(oddsOf(s.rar,0))+(luckMul()>1.001?' · luck ×'+luckMul().toFixed(2):'')+'</small>';col=RARCSS[s.rar];fn=()=>gCollect(gb);}}
    if(key!==actKey){actKey=key;gatherBtn.classList.toggle('on',!!key);if(key){gatherBtn.innerHTML=(coarse?'':'['+keyName(KB.act)+'] ')+html;gatherBtn.style.setProperty('--gc',col);}}actFn=fn;}
  if(ST.auto&&!P.dead){autoT+=dt;if(autoT>0.3){autoT=0;for(const s of gNear){if(s.until>t)continue;if(Math.hypot(s.x-P.x,s.z-P.z)<ST.auto){gCollect(s);break;}}}}
  animalsUpdate(dt,t);shotsUpdate(dt);baseUpdate(dt);heldUpdate(dt);wildUpdate(dt,t);shopUpdate(dt,t);metaUpdate(dt,t);
  const bg=Math.max(getHeight(P.x,P.z),P.onPlat?g:-99,WATER);blob2.position.set(P.x,bg+0.12,P.z);blob2.visible=!fp&&!sun.castShadow&&P.y-bg<14;
  // camera
  const cp=Math.cos(camPitch),ox=Math.sin(camYaw)*cp,oy=Math.sin(camPitch),oz=Math.cos(camYaw)*cp;
  camT.x=P.x;camT.z=P.z;camT.y+=(P.y+(4.3-1.2*P.cr)*AV-camT.y)*Math.min(1,dt*10);
  if(fp){const bob=P.onGround&&!P.swim?Math.abs(Math.sin(P.phase))*0.16*P.moving:0;
    camera.position.set(P.x-ox*0.25,P.y+(4.75-1.35*P.cr)*AV+bob+(P.swim?Math.sin(t*2.4)*0.12:0),P.z-oz*0.25);lookV.set(camera.position.x-ox,camera.position.y-oy,camera.position.z-oz);camera.lookAt(lookV);cutU.uPD.value=0;}
  else{// a trunk between you and the camera pulls the camera in front of it (nothing is made see-through)
    let want=camDist;const ca=cp*cp;if(ca>0.02){const steps=Math.ceil(camDist*cp/(CG_S*0.5))+1;let lk=-1;
      for(let q=0;q<=steps;q++){const tq=camDist*q/steps,ci=Math.floor((camT.x+ox*tq)/CG_S),cj=Math.floor((camT.z+oz*tq)/CG_S);
        for(let a=-1;a<=1;a++)for(let b=-1;b<=1;b++){const arr=camGrid.get((ci+a)*4096+(cj+b));if(!arr)continue;
          for(let i=0;i<arr.length;i+=4){const rx=arr[i]-camT.x,rz=arr[i+1]-camT.z,R=arr[i+2]+0.7,c0=rx*rx+rz*rz-R*R;if(c0<=0)continue;const hb=ox*rx+oz*rz;if(hb<=0)continue;const disc=hb*hb-ca*c0;if(disc<=0)continue;
            const th=(hb-Math.sqrt(disc))/ca;if(th<want&&oy*th<arr[i+3])want=th;}}}
      want=Math.max(1.4,want-0.5);}
    camEff+=(want-camEff)*Math.min(1,dt*(want<camEff?40:5));if(camEff>camDist)camEff=camDist;
    let cx=camT.x+ox*camEff,cy=camT.y+oy*camEff,cz=camT.z+oz*camEff;
    const mh=Math.max(getHeight(cx,cz)+1.6,WATER+0.9);if(cy<mh)cy=mh;
    if(camShake>0){cx+=(Math.random()-0.5)*camShake*1.6;cy+=(Math.random()-0.5)*camShake*1.6;cz+=(Math.random()-0.5)*camShake*1.6;}
    camera.position.set(cx,cy,cz);camera.lookAt(camT);camera.updateMatrixWorld();
    cutV.set(P.x,P.y+3,P.z);cutU.uPD.value=cutV.distanceTo(camera.position);cutV.project(camera);
    cutU.uRH.value=renderer.domElement.height;cutU.uPS.value.set((cutV.x*0.5+0.5)*renderer.domElement.width,(cutV.y*0.5+0.5)*renderer.domElement.height);
    cutV.set(P.x,P.y+0.4,P.z).project(camera);cutU.uFY.value=(cutV.y*0.5+0.5)*renderer.domElement.height;}
  sky.position.copy(camera.position);

  ring.update(P.x,P.z);
  for(const a of animated)a(t,dt);
}
let farScale=1;
const frustum=new THREE.Frustum(),pm=new THREE.Matrix4(),sph=new THREE.Sphere(new THREE.Vector3(),0);
const CHR=CHS*0.7072;   // half the diagonal of a vegetation chunk
// The shadow map draws the low-detail canopy. three.js lists what the picture will draw first and renders shadows after, so a swap made here reaches only the shadow map; cull() puts the right one back next frame.
{const um=sun.shadow.updateMatrices;sun.shadow.updateMatrices=function(l){for(const c of chunks){const L=c.lod;if(!L||!c.group.visible||!c.near)continue;for(const k in L)c.m[k].geometry=L[k][k==='puff'?2:1];}um.call(this,l);};}
function cull(){camera.updateMatrixWorld();const zf=Math.pow(zoomK,0.85),far=Math.min(3400,(coarse?1050:1500)*farScale*(1+0.3*(zoomK-1))),sr=CHS/2+220;
  for(const c of chunks){const dr=Math.hypot(c.cx-camera.position.x,c.cz-camera.position.z),d=dr/zf;
    if(dr>far+CHR){c.group.visible=false;continue;}c.group.visible=true;
    const near=c.near=Math.abs(c.cx-P.x)<sr&&Math.abs(c.cz-P.z)<sr,m=c.m,L=c.lod;
    if(L){const md=d<CHR+170?0:1;if(L.puff)m.puff.geometry=L.puff[d<CHR+60?0:d<CHR+170?1:d<620?2:3];if(L.gtrunk)m.gtrunk.geometry=L.gtrunk[md];if(L.trunk)m.trunk.geometry=L.trunk[md];if(L.sph)m.sph.geometry=L.sph[md];}
    for(const k in m)m[k].castShadow=near;   // the shadow map only covers ground near the player
    if(m.stem)m.stem.visible=d<900;if(m.gstem)m.gstem.visible=d<900;if(m.rock)m.rock.visible=d<1100;if(m.sph)m.sph.visible=d<800;if(m.cone)m.cone.visible=d<900;if(m.strip)m.strip.visible=d<1200;if(m.grass)m.grass.visible=d<620*farScale;}}

/* ---------- swing poses ---------- */
const eIn=u=>u*u*u,eOut=u=>1-Math.pow(1-u,3),seg=(t,a,b)=>Math.max(0,Math.min(1,(t-a)/(b-a)));
function animPose(A,pg){const t=A.t,aR=player.armR,aL=player.armL,r0R=aR.rotation.x,r0L=aL.rotation.x;let tw=0,lean=0;
  if(A.type==='axe'){// two hands on the haft: raise it over the shoulder, twist back, then drive it down and across into the wood
    const w=eOut(seg(t,0,0.32)),s=eIn(seg(t,0.32,0.44)),back=eOut(seg(t,0.52,0.7));let xr,xl,zr,zl;
    if(t<0.32){xr=lerp(r0R,-3.0,w);xl=lerp(r0L,-2.75,w);zr=-0.3*w;zl=0.55*w;tw=0.5*w;lean=-0.12*w;}
    else if(t<0.44){xr=lerp(-3.0,-0.55,s);xl=lerp(-2.75,-0.7,s);zr=lerp(-0.3,-0.55,s);zl=lerp(0.55,0.7,s);tw=lerp(0.5,-0.35,s);lean=lerp(-0.12,0.24,s);}
    else if(t<0.52){const j=Math.sin((t-0.44)*90)*0.07*(1-seg(t,0.44,0.52));xr=-0.55+j;xl=-0.7+j;zr=-0.55;zl=0.7;tw=-0.35;lean=0.24;}
    else{xr=lerp(-0.55,r0R,back);xl=lerp(-0.7,r0L,back);zr=lerp(-0.55,0,back);zl=lerp(0.7,0,back);tw=lerp(-0.35,0,back);lean=lerp(0.24,0,back);}
    aR.rotation.x=xr;aL.rotation.x=xl;aR.rotation.z=zr;aL.rotation.z=zl;player.legL.rotation.x=0.3*Math.min(1,t*4)*(1-back);player.legR.rotation.x=-0.25*Math.min(1,t*4)*(1-back);}
  else if(A.type==='slash'){// cock the blade out to one side, then whip it flat across the body and follow through
    const sd=A.side?-1:1,w=eOut(seg(t,0,0.13)),s=eOut(seg(t,0.13,0.27)),back=eOut(seg(t,0.3,0.5));let x,z;
    if(t<0.13){x=lerp(r0R,-1.5,w);z=1.25*sd*w;tw=0.55*sd*w;lean=-0.05*w;}
    else if(t<0.3){x=-1.5;z=lerp(1.25*sd,-1.35*sd,s);tw=lerp(0.55*sd,-0.65*sd,s);lean=lerp(-0.05,0.12,s);}
    else{x=lerp(-1.5,r0R,back);z=lerp(-1.35*sd,0,back);tw=lerp(-0.65*sd,0,back);lean=lerp(0.12,0,back);}
    aR.rotation.x=x;aR.rotation.z=z;aL.rotation.x=lerp(r0L,-0.6,Math.min(1,t*6)*(1-back));player.legL.rotation.x=0.22*(1-back)*Math.min(1,t*6);player.legR.rotation.x=-0.18*(1-back)*Math.min(1,t*6);}
  else{// stab / thrust: draw back, then punch the point straight forward
    const th=A.type==='thrust',a=th?0.24:0.08,b=th?0.33:0.15,w=eOut(seg(t,0,a)),s=eOut(seg(t,a,b)),back=eOut(seg(t,b+0.04,A.dur));let x;
    if(t<a){x=lerp(r0R,-0.9,w);tw=(th?0.35:0.2)*w;lean=-0.08*w;}else if(t<b+0.04){x=lerp(-0.9,-1.62,s);tw=lerp(th?0.35:0.2,-0.2,s);lean=lerp(-0.08,th?0.2:0.12,s);}
    else{x=lerp(-1.62,r0R,back);tw=lerp(-0.2,0,back);lean=lerp(th?0.2:0.12,0,back);}
    aR.rotation.x=x;aR.rotation.z=0;if(th)aL.rotation.x=lerp(r0L,-1.3,Math.min(1,t*5)*(1-back));player.legL.rotation.x=0.3*(1-back)*Math.min(1,t*5);player.legR.rotation.x=-0.2*(1-back)*Math.min(1,t*5);}
  pg.rotation.y=P.face+tw;pg.rotation.x=lean;}

/* ---------- HUD: zone, minimap, full map ---------- */
const zoneEl=document.getElementById('zone'),zoneName=document.getElementById('zoneName'),coordsEl=document.getElementById('coords');let lastZone='';
function currentZone(){for(const L of LANDMARKS)if(L.r&&Math.hypot(P.x-L.x,P.z-L.z)<L.r)return L.name;return ZONE_NAME[B[nearIdx(P.x,P.z)]];}
const stamEl=document.getElementById('stam'),stamFill=document.getElementById('stamFill'),hpBar=document.getElementById('hpBar'),hpTxt=document.getElementById('hpTxt'),alertEl=document.getElementById('alert'),coinsEl=document.getElementById('coinsN');let lastCoins=-1;
let coinShown=0;const coinBox=document.getElementById('coins'),coinFly=document.getElementById('coinFly');
function coinBump(n){coinBox.classList.remove('bump');void coinBox.offsetWidth;coinBox.classList.add('bump');const e=document.createElement('b');e.textContent='+'+n.toLocaleString();e.style.setProperty('--dx',((Math.random()-0.5)*90|0)+'px');coinFly.appendChild(e);setTimeout(()=>e.remove(),1300);}
const goalEl=document.getElementById('goal'),rateEl=document.getElementById('rate');let goalKey='?',lastRate=-1;
const hpGhost=document.getElementById('hpGhost'),hpWrap=document.getElementById('hpWrap');
const airEl=document.getElementById('air'),underEl=document.getElementById('under');let airKey=-1,swimLbl=false;
// 7 quick taps on the coin counter open the admin box
{const box=document.getElementById('admBox'),inp=document.getElementById('admCode');let taps=[];
  document.getElementById('coins').addEventListener('pointerdown',()=>{const now=performance.now();taps=taps.filter(x=>now-x<3500);taps.push(now);if(taps.length>=7){taps=[];box.classList.add('open');inp.value='';setTimeout(()=>inp.focus(),50);}});
  document.getElementById('admForm').addEventListener('submit',e=>{e.preventDefault();if(adminTry(inp.value))box.classList.remove('open');});
  document.getElementById('admX').addEventListener('click',()=>box.classList.remove('open'));
  inp.addEventListener('keydown',e=>e.stopPropagation());}
document.getElementById('btnHB').addEventListener('click',()=>{setWrap.classList.remove('open');ctrlOpen();});
// on a phone the top bar is narrow, so big numbers are shortened: 22.2K, 1.24M
// income line under a gather prompt: what it earns once it stands in your zoo, in its rarity colour
function fmtR(n){if(n<10000)return n.toLocaleString();const u=n>=1e9?['B',1e9]:n>=1e6?['M',1e6]:['K',1e3],v=n/u[1];return(v>=100?Math.floor(v):v>=10?Math.floor(v*10)/10:Math.floor(v*100)/100)+u[0];}
function incLine(sp){return sp&&sp.val?'<em class="inc r'+sp.rar+'">+'+fmtR(sp.val)+' coins / 5s in your zoo</em>':'';}
function fmtC(n){if(innerWidth>520||n<10000)return n.toLocaleString();const u=n>=1e9?['B',1e9]:n>=1e6?['M',1e6]:['K',1e3],v=n/u[1];return(v>=100?Math.floor(v):v>=10?Math.floor(v*10)/10:Math.floor(v*100)/100)+u[0];}
const atkEl=document.getElementById('btnAtk'),xcdEl=document.getElementById('xcd');let lastCd=-1;
function hud(){hbTick();skHud();homeHud();{const c=atkCd>0?Math.round(atkCd/atkMax*40)/40:0;if(c!==lastCd){lastCd=c;atkEl.style.setProperty('--cd',c);xcdEl.style.setProperty('--cd',c);xcdEl.classList.toggle('on',c>0);}}{const k=P.air>=AIR_MAX?-1:Math.ceil(P.air);if(k!==airKey){airKey=k;airEl.classList.toggle('on',k>=0);airEl.classList.toggle('out',k===0);let h='';for(let i=0;i<AIR_MAX;i++)h+='<i'+(i<k?'':' class="gone"')+'></i>';airEl.innerHTML=h;}underEl.classList.toggle('on',P.under);if(P.swim!==swimLbl){swimLbl=P.swim;btnRun.textContent=P.swim?'Dive':'Run';}}audioTick();const z=currentZone();if(z!==lastZone){lastZone=z;zoneName.textContent=z;zoneEl.classList.remove('pop');void zoneEl.offsetWidth;zoneEl.classList.add('pop');}
  coordsEl.textContent='X '+Math.round(P.x)+' · Z '+Math.round(P.z);
  const hp=Math.max(0,Math.ceil(P.hp));{const w=Math.max(0,P.hp/ST.hp*100)+'%';hpBar.style.width=w;hpGhost.style.width=w;hpWrap.classList.toggle('low',P.hp/ST.hp<0.3);}hpBar.classList.toggle('poison',!!P.poison);hpBar.classList.toggle('gel',P.gelT>0);hpTxt.textContent=hp+' / '+ST.hp+(P.poison?' · POISON':P.regen?' · +':'');hpWrap.classList.toggle('regen',!!P.regen);
  {const r=P.runT/RUN_SAFE;stamEl.classList.toggle('on',P.runT>0.3);stamEl.classList.toggle('tired',r>1);stamFill.style.width=Math.max(0,(1-Math.min(1,r))*100)+'%';}
  if(P.poison&&!P.dead){hurtEl.classList.add('poison');hurtEl.style.opacity='0.6';}else if(hurtEl.classList.contains('poison')){hurtEl.style.opacity='0';hurtEl.classList.remove('poison');}
  if(coins!==lastCoins){const gain=coins-(lastCoins<0?coins:lastCoins);lastCoins=coins;if(gain>0){coinBump(gain);}else coinShown=coins;}
  if(coinShown!==coins){coinShown=coins;coinsEl.textContent=fmtC(Math.round(coinShown));}
  let al='';if(foe&&foeT>0&&!foe.deadT)al=SPEC[foe.t].name+' · HP '+Math.max(0,Math.ceil(foe.hp))+' / '+ASTAT[foe.t].hp;else if(threat)al=SPEC[threat.t].name+' '+Math.round(Math.hypot(threat.x-P.x,threat.z-P.z)/2.9)+'m';
  alertEl.textContent=al;alertEl.classList.toggle('on',!!al);
  const rate=incomeRate(),gk=ZP.on?'':BASE.built?(rate?'':'place'):BASE.t>=0?'':'build'+Math.round(Math.hypot(P.x-BASE.sx,P.z-BASE.sz)/2.9);
  if(gk!==goalKey){goalKey=gk;goalEl.classList.toggle('on',!!gk);if(gk)goalEl.textContent=gk==='place'?'Bring plants and animals to your zoo':'Build your zoo · '+gk.slice(5)+' m';}
  if(rate!==lastRate){lastRate=rate;rateEl.classList.toggle('on',rate>0);rateEl.innerHTML='<i>▲</i>+'+fmtC(rate)+'<small>/ 5s</small>';}}
const mini=document.getElementById('mini'),mctx=mini.getContext('2d');
function arrow(c,x,y,s,face){c.save();c.translate(x,y);c.rotate(Math.PI-face);c.beginPath();c.moveTo(0,-s);c.lineTo(s*0.72,s*0.8);c.lineTo(0,s*0.38);c.lineTo(-s*0.72,s*0.8);c.closePath();c.fillStyle='#fff';c.strokeStyle='#14231a';c.lineWidth=s*0.28;c.lineJoin='round';c.stroke();c.fill();c.restore();}
function drawMini(){const s=mini.width,range=330,ppu=MAPPX/(2*WORLD);
  mctx.fillStyle='#1a6aa6';mctx.fillRect(0,0,s,s);mctx.imageSmoothingEnabled=true;
  mctx.drawImage(mapCanvas,(P.x+WORLD-range)*ppu,(P.z+WORLD-range)*ppu,2*range*ppu,2*range*ppu,0,0,s,s);
  for(const L of LANDMARKS){if(L.name==='Your Zoo'&&BASE.built)continue;const px=(L.x-P.x)/range*s/2+s/2,py=(L.z-P.z)/range*s/2+s/2;if(px<8||py<8||px>s-8||py>s-8)continue;
    mctx.beginPath();mctx.arc(px,py,7,0,7);mctx.fillStyle=L.col;mctx.fill();mctx.lineWidth=3;mctx.strokeStyle='#14231a';mctx.stroke();}
  for(const A of ANIMALS){if(!A.on||A.deadT||(A.state!=='chase'&&A.state!=='wind'&&A.state!=='strike'))continue;const px=(A.x-P.x)/range*s/2+s/2,py=(A.z-P.z)/range*s/2+s/2;if(px<4||py<4||px>s-4||py>s-4)continue;mctx.beginPath();mctx.arc(px,py,6,0,7);mctx.fillStyle='#ff3b30';mctx.fill();mctx.lineWidth=2;mctx.strokeStyle='#fff';mctx.stroke();}
  if(BASE.built){let px=(BASE.x-P.x)/range*s/2+s/2,py=(BASE.z-P.z)/range*s/2+s/2;const out=px<9||py<9||px>s-9||py>s-9;px=Math.max(9,Math.min(s-9,px));py=Math.max(9,Math.min(s-9,py));
    mctx.beginPath();mctx.arc(px,py,out?6:9,0,7);mctx.fillStyle='#ff2a2a';mctx.fill();mctx.lineWidth=3;mctx.strokeStyle='#fff';mctx.stroke();}
  arrow(mctx,s/2,s/2,15,P.face);}
const overlay=document.getElementById('mapOverlay'),big=document.getElementById('bigmap'),bctx=big.getContext('2d');let mapOpen=false;
function drawBig(){const s=big.width;bctx.drawImage(mapCanvas,0,0,s,s);const W=v=>(v+WORLD)/(2*WORLD)*s;
  bctx.font='700 20px Rajdhani, system-ui, sans-serif';bctx.textAlign='center';bctx.textBaseline='bottom';
  for(const L of LANDMARKS){if(L.name==='Your Zoo'&&BASE.built)continue;if(L.name==='Totem'||L.name==='Bridge'){bctx.beginPath();bctx.arc(W(L.x),W(L.z),5,0,7);bctx.fillStyle=L.col;bctx.fill();continue;}
    bctx.beginPath();bctx.arc(W(L.x),W(L.z),7,0,7);bctx.fillStyle=L.col;bctx.fill();bctx.lineWidth=3;bctx.strokeStyle='#14231a';bctx.stroke();
    bctx.lineWidth=5;bctx.strokeStyle='rgba(10,22,16,.85)';bctx.strokeText(L.name,W(L.x),W(L.z)-10);bctx.fillStyle='#fff';bctx.fillText(L.name,W(L.x),W(L.z)-10);}
  if(BASE.built){const x=W(BASE.x),y=W(BASE.z);bctx.beginPath();bctx.arc(x,y,11,0,7);bctx.fillStyle='#ff2a2a';bctx.fill();bctx.lineWidth=4;bctx.strokeStyle='#fff';bctx.stroke();
    bctx.font='700 22px Rajdhani, system-ui, sans-serif';bctx.lineWidth=5;bctx.strokeStyle='rgba(10,22,16,.85)';bctx.strokeText('Your Zoo',x,y-14);bctx.fillStyle='#ff6a6a';bctx.fillText('Your Zoo',x,y-14);}
  arrow(bctx,W(P.x),W(P.z),17,P.face);}
function toggleMap(v){mapOpen=v===undefined?!mapOpen:v;overlay.classList.toggle('open',mapOpen);if(mapOpen)drawBig();else view.focus();}
document.getElementById('btnMap').addEventListener('click',()=>toggleMap(true));
document.getElementById('miniWrap').addEventListener('click',()=>toggleMap(true));
document.getElementById('btnClose').addEventListener('click',()=>toggleMap(false));
function teleport(x,z){gDirty=true;x=Math.max(-WORLD+20,Math.min(WORLD-20,x));z=Math.max(-WORLD+20,Math.min(WORLD-20,z));P.x=x;P.z=z;P.y=Math.max(getHeight(x,z),WATER-3.4)+2;P.vy=0;P.swim=false;P.onGround=false;camT.set(x,P.y+4.3,z);}

/* ---------- loop ---------- */
function resize(){const w=view.clientWidth||innerWidth,h=view.clientHeight||innerHeight;renderer.setSize(w,h,false);camera.aspect=w/h;camera.updateProjectionMatrix();}
addEventListener('resize',()=>{resize();renderer.render(scene,camera);});resize();
let last=performance.now(),time=0,frame=0;
// first-person arms: reaching up to whatever you carry (just visible at the edges of the screen), or holding the rod out in front
const HOLDP=new THREE.Vector3(),FISHH=new THREE.Vector3();
const fpArm=[0,1].map(()=>{const g=new THREE.Group();g.add(player.armR.children[0].clone());g.add(player.armR.children[1].clone());g.traverse(o=>{o.castShadow=false;});g.visible=false;scene.add(g);return g;});
const _fr=new THREE.Vector3(),_fu=new THREE.Vector3(),_ff=new THREE.Vector3(),_fs=new THREE.Vector3(),_fh=new THREE.Vector3(),_fd=new THREE.Vector3(),FDOWN=new THREE.Vector3(0,-1,0);
// first person with a weapon or tool out: a small copy floats low on the right, clear of the crosshair, and dips into each swing
const fpWG=new THREE.Group();fpWG.visible=false;scene.add(fpWG);let fpW=null,fpWKey='';
function fpWeapon(){const on=fp&&!P.dead&&wCur&&held<0&&!(fishS.st>0)&&zoomK<1.25;if(!on){fpWG.visible=false;return;}
  if(fpWKey!==wKey){fpWKey=wKey;if(fpW){fpWG.remove(fpW);wpnFree(fpW);}{const q=wCur.userData.k;fpW=wpnBuild(q[0],q[1],q[2]);}wFp=fpW;fpW.position.set(0,0,0);fpW.rotation.set(0,0,0);fpW.scale.setScalar(0.17*(fpW.userData.big||1));fpW.traverse(m=>{m.castShadow=false;if(m.isSprite)m.visible=false;});fpWG.add(fpW);}
  camera.updateMatrixWorld();camera.matrixWorld.extractBasis(_fr,_fu,_ff);_ff.negate();const side=Math.min(1.0,0.42+0.34*camera.aspect),bob=Math.sin(time*1.7)*0.035+(P.onGround?Math.abs(Math.sin(P.phase))*0.05*P.moving:0);
  // the swing you see is the same one the body makes in third person: overhead chop, side-to-side slash, stab, thrust, draw-and-loose, staff flick
  const R0=[0,0,0,-0.75,-0.3,-0.3],mix=(a,b,u)=>a.map((v,i)=>v+(b[i]-v)*u),A=P.anim;let q=R0;
  if(A){const t=A.t;
    if(A.type==='axe'){const W=[0.1,0.8,-0.25,0.75,-0.15,-0.55],S=[-0.55,-0.05,0.5,-2.0,-0.1,0.25];q=t<0.32?mix(R0,W,eOut(seg(t,0,0.32))):t<0.44?mix(W,S,eIn(seg(t,0.32,0.44))):t<0.52?S.map((v,i)=>i===1?v+Math.sin((t-0.44)*90)*0.03:v):mix(S,R0,eOut(seg(t,0.52,0.7)));}
    else if(A.type==='slash'){const sd=A.side?-1:1,C=[sd>0?0.3:-1.25,0.25,-0.1,-1.0,-0.2,-1.35*sd],E=[sd>0?-1.3:0.35,-0.05,0.1,-1.25,-0.2,1.35*sd];
      if(t<0.13)q=mix(R0,C,eOut(seg(t,0,0.13)));else if(t<0.3){const u=eOut(seg(t,0.13,0.27));q=mix(C,E,u);q[2]+=Math.sin(u*Math.PI)*0.55;}else q=mix(E,R0,eOut(seg(t,0.3,0.5)));}
    else{const th=A.type==='thrust',a=th?0.24:0.08,b=th?0.32:0.15,Bk=[-0.1,0.1,-0.4,-1.35,-0.15,-0.1],F=[-0.35,0.12,th?1.15:0.8,-1.5,-0.1,0];q=t<a?mix(R0,Bk,eOut(seg(t,0,a))):t<b?mix(Bk,F,eOut(seg(t,a,b))):mix(F,R0,eOut(seg(t,b,A.dur)));}}
  else if(P.swing>0){const k=1-P.swing/P.swingT,sn=Math.sin(k*Math.PI),wv=wpnVis();q=wv==='bow'?[-0.5*sn,0.3*sn,(k<0.3?-0.25*k/0.3:-0.25+0.45*seg(k,0.3,0.5))*sn,-0.75+0.75*sn,-0.3+1.2*sn,-0.3+0.3*sn]:wv==='staff'?[-0.2*sn,0.4*sn,0.35*sn,-0.75-1.0*sn,-0.3,-0.3+0.3*sn]:mix(R0,[-0.4,-0.2,0.5,-2,-0.1,0.2],sn);}
  fpWG.position.copy(camera.position).addScaledVector(_fr,side+q[0]).addScaledVector(_fu,-0.6+bob+q[1]).addScaledVector(_ff,1.6+q[2]);
  fpWG.quaternion.copy(camera.quaternion);fpW.rotation.set(q[3],q[4],q[5]);fpWG.visible=true;}
function fpArmsUpdate(){fpWeapon();const hold=fp&&!P.dead&&held>=0&&holdU()>0.05,rod=fp&&!P.dead&&fishS.st>0&&!hold;if(!hold&&!rod){fpArm[0].visible=fpArm[1].visible=false;return;}
  camera.updateMatrixWorld();camera.matrixWorld.extractBasis(_fr,_fu,_ff);_ff.negate();const side=Math.min(1.15,0.5+0.42*camera.aspect);
  for(let i=0;i<2;i++){const sd=i?1:-1,A=fpArm[i];_fs.copy(camera.position).addScaledVector(_fr,sd*side*(hold?1.35:1)).addScaledVector(_fu,-1.15).addScaledVector(_ff,1.05);
    if(hold){_fh.copy(HOLDP).addScaledVector(_fr,sd*0.8).addScaledVector(_ff,-0.2);}
    else if(sd>0)_fh.copy(FISHH);else _fh.copy(_fs).addScaledVector(_ff,1.1).addScaledVector(_fu,0.35).addScaledVector(_fr,0.55);
    _fd.subVectors(_fh,_fs);const len=Math.max(0.3,_fd.length());A.position.copy(_fs);A.quaternion.setFromUnitVectors(FDOWN,_fd.normalize());A.scale.set(0.16,len/2,0.16);A.visible=true;}}
let zoomHeld=false,zoomK=1,zPrev=null;const scopeEl=document.getElementById('scope'),scopeTxt=scopeEl.querySelector('b'),FOG0=scene.fog.density,TAN0=Math.tan(camera.fov*Math.PI/360);
{const zb=document.getElementById('btnZoom');zb.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();zoomHeld=true;});for(const ev of['pointerup','pointercancel','pointerleave'])zb.addEventListener(ev,()=>{zoomHeld=false;});}
function zoomTick(dt){const on=(keys[KB.zoom]||zoomHeld)&&!P.dead,want=on?SCOPE_Z[SHOP.scope|0]:1;zoomK+=(want-zoomK)*Math.min(1,dt*10);if(Math.abs(zoomK-want)<0.004)zoomK=want;
  const f=Math.atan(TAN0/zoomK)*360/Math.PI;if(Math.abs(camera.fov-f)>0.005){camera.fov=f;camera.updateProjectionMatrix();scene.fog.density=FOG0/(1+0.13*(zoomK-1));}
  if(on&&zPrev===null){zPrev=camDist;camDist=0;}else if(!on&&zPrev!==null){if(zPrev>=FP_AT)camDist=zPrev;zPrev=null;}
  const sc=zoomK>1.2&&(SHOP.scope|0)>0;if(sc!==scopeEl._on){scopeEl._on=sc;scopeEl.classList.toggle('on',sc);}if(sc){const tx='×'+zoomK.toFixed(1);if(tx!==scopeEl._t){scopeEl._t=tx;scopeTxt.textContent=tx;}}}
function step(dt){time+=dt;lookTick(dt);zoomTick(dt);gelTick(dt);update(dt,time);skTick(dt);cull();fpArmsUpdate();if(resDirty){resDirty=false;renderer.setPixelRatio(Math.max(0.6,resBase*resS));resize();}if(frame%3===0){sunFollow();renderer.shadowMap.needsUpdate=true;}renderer.render(scene,camera);baseTag();zooTags();if(frame%3===0)drawMini();if(frame%8===0)hud();frame++;}
// Frame-rate guard. Dense jungle is fill-rate heavy (layers of leaves, each pixel lit and shadowed), so the render resolution
// follows the frame time: it drops fast when frames get slow and creeps back up when there is headroom.
// Only if the lowest resolution is still too slow do shadows go, and then the draw distance.
// The sun follows the player only when the shadow map is redrawn, and in whole shadow-texel steps, so shadow edges never crawl or flicker.
const sunR=new THREE.Vector3().crossVectors(new THREE.Vector3(0,1,0),sunDir).normalize(),sunU=new THREE.Vector3().crossVectors(sunDir,sunR).normalize();
function sunFollow(){const tx=300/sun.shadow.mapSize.x,a=Math.round((P.x*sunR.x+P.y*sunR.y+P.z*sunR.z)/tx)*tx,b=Math.round((P.x*sunU.x+P.y*sunU.y+P.z*sunU.z)/tx)*tx,c=P.x*sunDir.x+P.y*sunDir.y+P.z*sunDir.z;
  const x=sunR.x*a+sunU.x*b+sunDir.x*c,y=sunR.y*a+sunU.y*b+sunDir.y*c,z=sunR.z*a+sunU.z*b+sunDir.z*c;sun.target.position.set(x,y,z);sun.position.set(x+sunDir.x*500,y+sunDir.y*500,z+sunDir.z*500);sun.target.updateMatrixWorld();sun.updateMatrixWorld();}
const resBase=renderer.getPixelRatio();let resS=Math.min(1,1.5/resBase),resCeil=1,qAcc=0,qN=0,qHold=0,qSince=99,qLevel=0;
// Resizing the canvas clears it. Doing that right after a frame was drawn left a black frame on screen every time the
// resolution changed, which is the black flicker. So a change is only flagged here and applied in step(), just before drawing.
let resDirty=false;function setRes(s){resS=s;resDirty=true;}
function adapt(raw){if(document.hidden||raw>0.5)return;qAcc+=raw;qN++;if(qN<24)return;const avg=qAcc/qN;qAcc=0;qN=0;if(qHold>0)qHold--;qSince++;
  if(avg>0.0235){
    if(resS>0.5){if(qSince<4)resCeil=Math.max(0.5,resS*0.9);setRes(Math.max(0.5,resS*(avg>0.036?0.72:0.86)));qHold=10;}
    else if(qLevel===0){qLevel=1;sun.castShadow=false;renderer.shadowMap.needsUpdate=true;btnShadow.setAttribute('aria-pressed',false);}
    else if(qLevel===1){qLevel=2;farScale=0.62;}}
  else if(avg<0.0178&&resS<resCeil&&qHold===0){setRes(Math.min(resCeil,resS*1.07));qHold=3;qSince=0;}}
let loopErr=0;
function loop(now){requestAnimationFrame(loop);   // booked first: an error in one frame can never stop the game
  const raw=(now-last)/1000,dt=Math.min(0.05,Math.max(0,raw));last=now;if(!(raw>=0))return;const run=!mapOpen&&!bagOpen&&!eqOpen;
  try{icPump(run?3:14,!run);icRefresh();if(run){step(dt*slowK(raw));adapt(raw);}baseIncome(Math.min(raw,1),run);}catch(e){if(loopErr++<5)console.error('frame error',e);}}
// Warm-up: make the zoo signs and padlocks now and compile every shader once while the scene is fully visible,
// so setting the zoo down never stalls on first-time shader compiles or texture uploads.
await texReady();
(function warm(){try{zooExtras(0,false);for(let i=0;i<PLOT_N;i++)if(!LOCKS[i])LOCKS[i]=lockMake();const hid=[];
  for(const z of ZOO_SIGNS)if(z.mesh&&!z.mesh.visible){z.mesh.visible=true;hid.push(z.mesh);}for(const g of LOCKS)if(g&&!g.visible){g.visible=true;hid.push(g);}
  const cv=[];for(const c of chunks)if(c.group&&!c.group.visible){c.group.visible=true;cv.push(c.group);}
  // the aura/skill shader and the weapon tier shader are compiled now too, so the first rare plant, the first skill and the first Platinum weapon don't hitch
  const tmp=new THREE.Mesh(new THREE.BoxGeometry(1,1,1),tierMat({mode:0}));tmp.position.set(0,-500,0);scene.add(tmp);const rl=[RELIC,SKFX].map(L=>{const v=L.mesh.visible,c=L.geo.instanceCount;L.mesh.visible=true;L.geo.instanceCount=1;return[L,v,c];});
  renderer.compile(scene,camera);scene.remove(tmp);tmp.geometry.dispose();tmp.material.dispose();for(const[L,v,c]of rl){L.mesh.visible=v;L.geo.instanceCount=c;}for(const o of hid)o.visible=false;for(const g of cv)g.visible=false;
  for(const z of ZOO_SIGNS)if(z.mesh&&z.mesh.material.map)renderer.initTexture&&renderer.initTexture(z.mesh.material.map);}catch(e){console.warn('warm',e);}})();
window.__island={LOOK,zoomBy,camD:()=>[camDist,fp],tutTick,STORE,storeGrant,storeBuy,oddsTier,oddsMut,offerTry,passMul,stSet:k=>{stView=k;rwRender();},setAdmin:v=>{SHOP.admin=v;},SHOP,homeLeft:()=>homeReady-time,goHome,rwToggle,rwRender,rebirth,rebNeed,rwSetTab:t=>{rwTab=t;rwRender();},META,EV,evStart,evEnd,MUT,invMu,plotMu,foundMu,luckMul,tierRoll,mutRoll,findShow,idxCalc,gCollectFn:gCollect,GSPget:()=>GSP,icPump,icRefresh,skCast,SKL,skReady,RELIC,relicFx,gDirtySet:()=>{gDirty=true;},plotSp,plotT,penAdd,bDirtySet:()=>{bDirty=true;},PLOT_N,LOOKS,LANDMARKS,trailAt,ZP,zooPlace,step,teleport,saveGame,keys,hbAssign,hbMapGet:()=>hbMap,KBget:()=>KB,DP,ASTAT,give,buyCap,capCost,plotOpen,axeSwing,adminTry,TSTAT,spotOK,spawnAnimal,BUILD,poseQuad,poseExtra,THREE,stats,P,adapt,hud,chunks,ring,sun,camera,scene,setCam:(y,p,d)=>{camYaw=y;camPitch=p;camDist=d;},sites:SITES,getHeight,renderer,ANIMALS,GSP,SPECIES,SPEC,gCollect,playerAttack,TREES,PEN,fishS,DROPS,FALLS,BITS,die,plotT,BASE2:BASE,SPECIES2:SPECIES,fishCast,fishReel,chopTree,nearTree,penAdd,wildAction,A_IDX,ITEM,hitAnimal,BASE,plotSp,baseBuild,baseAction,placePlant,pickPlant,holdPlant,putAway,baseIncome,incomeRate,act:()=>actFn&&actFn(),held:()=>held,stick,res:()=>resS,audioLevel,audioState:()=>AC?AC.state:'none',sfx,GICON,SICON,doOpen,pullShow,statBuy,WREND,fpWG,WF,fishS,fishCast,eqApply,wpnBuild,WT,TIERS,itemIcon,equipItem,hbPick,hbPin,hbList,hbSel:()=>hbSel,mergeItems,SHOP,shopRender,itemIcon,TIERS,WT,checkUnlocks,pfBtn,toggleEq,toggleBag,addCoins:n=>{coins+=n;eqRender();},state:()=>({coins,inv,SHOP,ST,actKey,built:BASE.built,hp:P.hp,dead:P.dead,gNear:gNear.length,qLevel,threat:threat&&threat.t}),sim:(n,dt)=>{for(let i=0;i<n;i++){time+=dt;update(dt,time);}},near:()=>gNear};
hbInit();applyCtrlMode();loadGame();metaLoad();offlineGrant();starterKit();setRes(resS);eqApply();step(0.016);hud();icQueueAll();
const ld=document.getElementById('loading');ld.style.opacity='0';setTimeout(()=>ld.remove(),600);
setTimeout(()=>{document.getElementById('help').style.opacity='0';},10000);
if(!window.__NOLOOP)requestAnimationFrame(t=>{last=t;requestAnimationFrame(loop);});
})();
</script>
</body>
</html>
