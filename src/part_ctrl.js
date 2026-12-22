
/* =====================================================================
   CONTROLS (Settings > Controls)
   1. Movement: rebindable keys, plus a choice of mobile controls (fixed stick, floating stick, D-pad)
   2. Actions: rebindable keys for attack, gather, zoom, view, map, backpack, shop
   3. Hotbar: which weapon or tool sits in each of slots 1-9, and the pet in 0
   ===================================================================== */
const KDEF={fwd:'KeyW',back:'KeyS',left:'KeyA',right:'KeyD',jump:'Space',run:'ShiftLeft',dive:'KeyZ',
  attack:'KeyJ',sk1:'KeyB',home:'KeyY',sk2:'KeyT',sk3:'KeyF',sk4:'KeyP',act:'KeyR',drop:'KeyQ',away:'KeyX',zoom:'KeyC',lock:'KeyL',view:'KeyV',map:'KeyM',bag:'KeyE',shop:'KeyG'};
const KMOUSE={attack:'Left click',act:'Right click',lock:'Wheel click'};
const KNAME={fwd:'Move forward',back:'Move back',left:'Move left',right:'Move right',jump:'Jump',run:'Run',dive:'Crouch · dive in water',
  attack:'Attack / use tool',act:'Place · gather · build',drop:'Drop what you hold',away:'Put away what you hold',zoom:'Zoom in (hold) · telescope',home:'Return to your zoo (6 min cooldown)',sk1:'Skill 1 · Platinum and up',sk2:'Skill 2 · Emerald and up',sk3:'Skill 3 · Obsidian to Void',sk4:'Ultimate · Primal only',lock:'Mouse lock (on / off)',view:'First / third person',map:'Map',bag:'Backpack',shop:'Shop'};
const KMOVE=['fwd','back','left','right','jump','run','dive'],KACTS=['attack','home','sk1','sk2','sk3','sk4','act','drop','away','zoom','lock','view','map','bag','shop'];
let KB=Object.assign({},KDEF),KACT={},kbCapture=null,ctrlMode='fixed';const DP={u:0,d:0,l:0,r:0};
function kbIndex(){{const k=document.getElementById('shopKey');if(k&&typeof KB!=='undefined')k.textContent=keyName(KB.shop);}KACT={};for(const a of KACTS)KACT[KB[a]]=a;}
try{const s=JSON.parse(localStorage.getItem('jungle-island-keys')||'null');if(s){if(s.v===6)for(const k in KDEF)if(typeof s.kb?.[k]==='string')KB[k]=s.kb[k];if(['fixed','float','dpad'].includes(s.mode))ctrlMode=s.mode;}}catch(_){ }
kbIndex();
const LOOK={sens:1,lock:false,free:false};try{const s=JSON.parse(localStorage.getItem('jungle-island-look')||'null');if(s){LOOK.sens=Math.max(0.2,Math.min(3,+s.sens||1));}}catch(_){ }
function lookSave(){try{localStorage.setItem('jungle-island-look',JSON.stringify({sens:LOOK.sens,lock:LOOK.lock}));}catch(_){ }}
function ctrlSave(){try{localStorage.setItem('jungle-island-keys',JSON.stringify({v:6,kb:KB,mode:ctrlMode}));}catch(_){ }}
function keyName(c){if(!c)return'—';const m=/^Key([A-Z])$/.exec(c)||/^Digit(\d)$/.exec(c);if(m)return m[1];
  return({Space:'Space',ShiftLeft:'Left Shift',ShiftRight:'Right Shift',ControlLeft:'Left Ctrl',ControlRight:'Right Ctrl',AltLeft:'Left Alt',AltRight:'Right Alt',MetaLeft:'Left ⌘',MetaRight:'Right ⌘',
    ArrowUp:'↑',ArrowDown:'↓',ArrowLeft:'←',ArrowRight:'→',Equal:'=',Minus:'-',Enter:'Enter',Tab:'Tab',CapsLock:'Caps Lock',Backspace:'Backspace',Comma:',',Period:'.',Slash:'/',Semicolon:';',Quote:"'",
    BracketLeft:'[',BracketRight:']',Backslash:'\\',Backquote:'`'})[c]||c.replace(/^Numpad/,'Num ');}
// press-a-key capture: the next key becomes the binding; a key already used elsewhere swaps places with it
addEventListener('keydown',e=>{if(!kbCapture)return;e.preventDefault();e.stopImmediatePropagation();const a=kbCapture;
  if(e.code==='Escape'){kbCapture=null;ctrlRender();return;}
  if(/^Digit\d$/.test(e.code)){toast('Number keys are kept for the hotbar','bad');return;}
  const other=Object.keys(KB).find(k=>k!==a&&KB[k]===e.code);if(other)KB[other]=KB[a];KB[a]=e.code;kbCapture=null;kbIndex();ctrlSave();sfx('equip');
  toast(KNAME[a]+' → '+keyName(e.code)+(other?' · '+KNAME[other]+' now uses '+keyName(KB[other]):''),'good');ctrlRender();},true);
// ---------- mobile controls ----------
function applyCtrlMode(){for(const m of['fixed','float','dpad'])document.body.classList.toggle('cm-'+m,ctrlMode===m);ctrlStickReset();}
function ctrlStickReset(){const st=document.getElementById('stick');if(st){st.style.left='';st.style.top='';st.style.bottom='';}}
document.getElementById('stickZone').addEventListener('pointerdown',e=>{if(ctrlMode!=='float')return;const z=e.currentTarget.getBoundingClientRect(),st=document.getElementById('stick'),w=st.offsetWidth||116;
  st.style.left=(e.clientX-z.left-w/2)+'px';st.style.top=(e.clientY-z.top-w/2)+'px';st.style.bottom='auto';});
for(const b of document.querySelectorAll('#dpad button')){const d=b.dataset.d;
  b.addEventListener('pointerdown',e=>{e.preventDefault();DP[d]=1;try{b.setPointerCapture(e.pointerId);}catch(_){ }b.classList.add('down');});
  for(const ev of['pointerup','pointercancel','lostpointercapture'])b.addEventListener(ev,()=>{DP[d]=0;b.classList.remove('down');});}
// ---------- the panel ----------
const ctrlBox=document.getElementById('ctrlSet'),ctrlBody=document.getElementById('ctrlBody');let hbOpenRow=-1;
const MODES=[['fixed','Joystick','A fixed stick in the bottom-left corner'],['float','Floating joystick','Touch anywhere on the left side; the stick appears under your thumb'],['dpad','D-pad buttons','Four arrow buttons: up, down, left, right']];
const MPREV={fixed:'<div class="pv pv-stick"><i class="ring"></i><i class="knob"></i></div>',float:'<div class="pv pv-float"><i class="zone"></i><i class="ring"></i><i class="knob"></i><i class="finger"></i></div>',dpad:'<div class="pv pv-dpad"><i>▲</i><i>◀</i><i>▶</i><i>▼</i></div>'};
function keyRow(a){return'<div class="krow"><span>'+KNAME[a]+(KMOUSE[a]?'<kbd class="mouse">'+KMOUSE[a]+'</kbd>':'')+(a==='dive'?'<kbd class="mouse">or Left Ctrl</kbd>':'')+'</span><kbd class="'+(kbCapture===a?'wait':'')+'">'+(kbCapture===a?'Press a key…':keyName(KB[a]))+'</kbd><button data-k="'+a+'">'+(kbCapture===a?'Cancel':'Change')+'</button></div>';}
function slotLabel(n){const r=hbMap[n];return r==='item'?'Plants & fish':WT[r].nm+(bestOf(r)?'':' (none yet)');}
function kindOpts(cur){return WKINDS.map(t=>{const it=bestOf(t),T=it&&!it.basic?TIERS[it.tier].u:'#a99a84';return'<button class="opt'+(cur===t?' on':'')+(it?'':' no')+'" data-kind="'+t+'" style="--rc:'+T+'" aria-label="'+WT[t].nm+'"><img src="'+itemIcon(t,it?it.tier:0,!it||it.basic)+'" alt=""><span>'+WT[t].nm+'</span></button>';}).join('');}
function gearOpts(types,cur){const own=SHOP.items.filter(it=>types.includes(WT[it.t].slot)).sort((a,b)=>(b.basic?-1:b.tier)-(a.basic?-1:a.tier)||a.t.localeCompare(b.t));
  return own.map(it=>'<button class="opt'+(cur===it.id?' on':'')+'" data-g="'+it.id+'" style="--rc:'+(it.basic?'#a99a84':TIERS[it.tier].u)+'" aria-label="'+itemName(it)+'"><img src="'+itemImg(it)+'" alt=""><span>'+(it.basic?'Basic':TIERS[it.tier].nm)+' '+WT[it.t].nm+'</span></button>').join('');}
function ctrlRender(){let h='<section><h3><b>1.</b> Movement</h3><div class="cols"><div class="keys">'+KMOVE.map(keyRow).join('')+'</div>'
    +'<div class="mob"><h4>Mobile controls</h4>'+MODES.map((m,i)=>'<button class="mode'+(ctrlMode===m[0]?' on':'')+'" data-m="'+m[0]+'"><b>'+(i+1)+'. '+m[1]+'</b><small>'+m[2]+'</small>'+MPREV[m[0]]+'</button>').join('')+'</div></div></section>'
    +'<section><h3><b>2.</b> Actions</h3><div class="keys">'+KACTS.map(keyRow).join('')+'</div><label class="sensL">Look sensitivity <b id="sensV">'+LOOK.sens.toFixed(2)+'×</b><input id="sensR" type="range" min="0.3" max="2.5" step="0.05" value="'+LOOK.sens+'"></label><button class="reset" data-reset="1">Reset all keys</button></section>'
    +'<section><h3><b>3.</b> Hotbar</h3><p>Tap ▼ and pick a kind of weapon or tool. The slot keeps that kind from now on and always uses the best one you own; whatever was in that kind\'s old slot moves here.</p><div class="hbt">';
  for(let n=0;n<10;n++){const pet=n===9,num=pet?0:n+1,open=hbOpenRow===n,lab=pet?(eqItem('pet')?itemName(eqItem('pet')):'Pet (none)'):slotLabel(n);
    h+='<div class="hrow'+(open?' open':'')+'"><button class="hhead" data-row="'+n+'"><i>'+num+'.</i><span>'+lab+'</span><em>▼</em></button>';
    if(open){h+='<div class="opts">';
      if(pet)h+=gearOpts(['pet'],SHOP.load.pet)||'<p>No pet yet · pull a Beast Whistle in the Shop</p>';
      else{const r=hbMap[n];h+=kindOpts(r)+'<button class="opt items'+(r==='item'?' on':'')+'" data-item="1"><img src="'+(SICON[0]||'')+'" alt=""><span>Plants & fish</span></button>';}
      h+='</div>';}
    h+='</div>';}
  ctrlBody.innerHTML=h+'</div></section>';}
// put gear g into hotbar slot n: it becomes that slot's job, and the slot that had the job takes over n's old one
function hbAssign(n,g){const it=itemById(g);if(!it)return;const role=WT[it.t].slot;equipTo(g);
  if(role==='pet'){sfx('equip');return;}const j=slotOf(role);if(j!==n){const old=hbMap[n];hbMap[n]=role;if(j>=0)hbMap[j]=old;}
  if(held<0)hbSel=HB_TOOLS.indexOf(role);hbKey='';saveGame();toast(itemName(it)+' · hotbar slot '+(n+1),'good');}
function hbAssignItems(n){const r=hbMap[n];if(r==='item')return;hbMap[n]='item';if(slotOn(n))hbSel=-1;hbKey='';saveGame();toast('Slot '+(n+1)+' now holds plants and fish · the '+WT[r].nm.toLowerCase()+' has no slot until you give it one');}
ctrlBody.addEventListener('click',e=>{const t=e.target.closest('button');if(!t)return;
  if(t.dataset.k){kbCapture=kbCapture===t.dataset.k?null:t.dataset.k;sfx('ui');ctrlRender();return;}
  if(t.dataset.m){ctrlMode=t.dataset.m;applyCtrlMode();ctrlSave();sfx('equip');ctrlRender();return;}
  if(t.dataset.reset){KB=Object.assign({},KDEF);kbIndex();ctrlSave();toast('Keys reset');ctrlRender();return;}
  if(t.dataset.row!==undefined){const n=+t.dataset.row;hbOpenRow=hbOpenRow===n?-1:n;sfx('ui');ctrlRender();return;}
  if(t.dataset.g!==undefined){equipTo(+t.dataset.g);hbOpenRow=-1;ctrlRender();if(bagOpen)bagRender();return;}
  if(t.dataset.kind!==undefined){const k=t.dataset.kind;if(!bestOf(k)){sfx('no');toast('You have no '+WT[k].nm.toLowerCase()+' yet · pull one in the Shop');return;}hbPutKind(hbOpenRow,k);hbOpenRow=-1;ctrlRender();if(bagOpen)bagRender();return;}
  if(t.dataset.item!==undefined){hbAssignItems(hbOpenRow);hbOpenRow=-1;ctrlRender();return;}});
function ctrlOpen(){META.sawKeys=true;kbCapture=null;hbOpenRow=-1;ctrlRender();ctrlBox.classList.add('open');sfx('ui');}
function ctrlClose(){kbCapture=null;ctrlBox.classList.remove('open');}
document.getElementById('ctrlX').addEventListener('click',ctrlClose);ctrlBox.addEventListener('click',e=>{if(e.target===ctrlBox)ctrlClose();});
ctrlBody.addEventListener('input',e=>{if(e.target.id!=='sensR')return;LOOK.sens=+e.target.value;document.getElementById('sensV').textContent=LOOK.sens.toFixed(2)+'×';lookSave();});
