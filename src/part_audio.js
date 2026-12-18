/* =====================================================================
   audio: everything is synthesised (no files). Starts on the first tap or key press.
   music = one 4-bar loop at 66 BPM (A minor, F, D minor, E sus) that never resolves;
   birds = random procedural calls that fall silent while a predator hunts you.
   ===================================================================== */
let aMusOn=true;try{aMusOn=localStorage.getItem('jungle-island-music')!=='off';}catch(_){ }
let AC=null,aMaster=null,aMusic=null,aBirds=null,aTense=null,aSfx=null,aEcho=null,aNoise=null,aAna=null,aOn=true,aNext=0,aStep=0,aBirdT=0,aTenseWant=-1;
try{aOn=localStorage.getItem('jungle-island-sound')!=='off';}catch(_){ }
const btnSound=document.getElementById('btnSound');btnSound.setAttribute('aria-pressed',aOn);
const A_BEAT=60/66,A_8=A_BEAT/2,mf=n=>440*Math.pow(2,(n-69)/12);
const A_CH=[{b:33,n:[45,52,57,60,64]},{b:29,n:[41,48,57,60,65]},{b:38,n:[45,50,57,62,65]},{b:40,n:[47,52,57,59,64]}],A_PAT=[0,2,3,2,4,2,3,1];
const A_MEL={2:76,6:74,8:72,14:69,18:74,22:77,24:76,30:71};

function aEnv(g,t,a,peak,dur){g.gain.setValueAtTime(0.0001,t);g.gain.linearRampToValueAtTime(peak,t+a);g.gain.exponentialRampToValueAtTime(0.0001,t+dur);}
function aTone(t,type,f0,f1,dur,vol,dest,att,pan){const o=AC.createOscillator(),g=AC.createGain();o.type=type;o.frequency.setValueAtTime(f0,t);if(f1&&f1!==f0)o.frequency.exponentialRampToValueAtTime(f1,t+dur);
  aEnv(g,t,att||0.006,vol,dur);o.connect(g);let out=g;if(pan&&AC.createStereoPanner){const p=AC.createStereoPanner();p.pan.value=pan;g.connect(p);out=p;}out.connect(dest||aSfx);o.start(t);o.stop(t+dur+0.03);return out;}
function aHiss(t,type,f0,f1,q,dur,vol,dest){const s=AC.createBufferSource(),f=AC.createBiquadFilter(),g=AC.createGain();s.buffer=aNoise;s.loop=true;f.type=type;f.Q.value=q;f.frequency.setValueAtTime(f0,t);
  if(f1&&f1!==f0)f.frequency.exponentialRampToValueAtTime(f1,t+dur);aEnv(g,t,0.008,vol,dur);s.connect(f);f.connect(g);g.connect(dest||aSfx);s.start(t,Math.random());s.stop(t+dur+0.03);}

function audioStart(){if(AC){if(aOn&&AC.state==='suspended'&&!document.hidden)AC.resume();return;}if(!aOn)return;const C=window.AudioContext||window.webkitAudioContext;if(!C)return;try{AC=new C();}catch(_){AC=null;return;}
  const comp=AC.createDynamicsCompressor();comp.threshold.value=-18;comp.ratio.value=4;comp.connect(AC.destination);
  aMaster=AC.createGain();aMaster.gain.value=0.0001;aMaster.connect(comp);aMaster.gain.setTargetAtTime(0.9,AC.currentTime,0.9);
  aAna=AC.createAnalyser();aAna.fftSize=1024;aMaster.connect(aAna);
  const bus=v=>{const g=AC.createGain();g.gain.value=v;g.connect(aMaster);return g;};aMusic=bus(0.55);aBirds=bus(0.3);aTense=bus(0.0001);aSfx=bus(0.75);
  // one echo line shared by music and birds: it is what makes the forest sound deep
  const dl=AC.createDelay(1.5),fb=AC.createGain(),lp=AC.createBiquadFilter();dl.delayTime.value=A_BEAT*0.75;fb.gain.value=0.36;lp.type='lowpass';lp.frequency.value=2400;
  aEcho=AC.createGain();aEcho.connect(dl);dl.connect(lp);lp.connect(fb);fb.connect(dl);lp.connect(aMaster);
  const nb=AC.createBuffer(1,AC.sampleRate*2,AC.sampleRate),d=nb.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;aNoise=nb;
  // bed 1: wind moving through leaves (a soft band of noise that breathes)
  {const s=AC.createBufferSource(),f=AC.createBiquadFilter(),g=AC.createGain(),l=AC.createOscillator(),lg=AC.createGain();s.buffer=nb;s.loop=true;f.type='bandpass';f.frequency.value=850;f.Q.value=0.5;
    g.gain.value=0.02;l.frequency.value=0.07;lg.gain.value=0.012;l.connect(lg);lg.connect(g.gain);s.connect(f);f.connect(g);g.connect(aBirds);s.start();l.start();}
  // bed 2: insects (a thin, fast-pulsing shimmer high up)
  {const s=AC.createBufferSource(),f=AC.createBiquadFilter(),g=AC.createGain(),am=AC.createGain(),l=AC.createOscillator(),lg=AC.createGain();s.buffer=nb;s.loop=true;f.type='bandpass';f.frequency.value=6300;f.Q.value=16;
    g.gain.value=0.02;am.gain.value=0.5;l.frequency.value=19;lg.gain.value=0.5;l.connect(lg);lg.connect(am.gain);s.connect(f);f.connect(am);am.connect(g);g.connect(aBirds);s.start();l.start();}
  // tension: two low notes a semitone apart, pulsing. Fades in only while something hunts you.
  {const f=AC.createBiquadFilter(),tr=AC.createGain(),l=AC.createOscillator(),lg=AC.createGain();f.type='lowpass';f.frequency.value=170;tr.gain.value=0.6;l.frequency.value=2.2;lg.gain.value=0.4;l.connect(lg);lg.connect(tr.gain);
    for(const n of[33,34]){const o=AC.createOscillator();o.type='sawtooth';o.frequency.value=mf(n);o.connect(f);o.start();}f.connect(tr);tr.connect(aTense);l.start();}
  aNext=AC.currentTime+0.2;aBirdT=AC.currentTime+0.8;setInterval(audioSched,90);}

function aPluck(t,n,vol){const o=AC.createOscillator(),o2=AC.createOscillator(),g=AC.createGain(),g2=AC.createGain(),f=AC.createBiquadFilter(),s=AC.createGain();
  o.type='triangle';o.frequency.value=mf(n);o2.type='sine';o2.frequency.value=mf(n)*2.005;g2.gain.value=0.3;f.type='lowpass';f.frequency.setValueAtTime(2600,t);f.frequency.exponentialRampToValueAtTime(600,t+0.6);
  aEnv(g,t,0.005,vol,1.1);o.connect(g);o2.connect(g2);g2.connect(g);g.connect(f);f.connect(aMusic);s.gain.value=0.4;f.connect(s);s.connect(aEcho);o.start(t);o2.start(t);o.stop(t+1.15);o2.stop(t+1.15);}
function aPad(t,n,dur){for(const dt of[-7,7]){const o=AC.createOscillator(),g=AC.createGain(),f=AC.createBiquadFilter();o.type='sawtooth';o.frequency.value=mf(n);o.detune.value=dt;f.type='lowpass';f.frequency.value=520;
    g.gain.setValueAtTime(0.0001,t);g.gain.linearRampToValueAtTime(0.03,t+dur*0.45);g.gain.linearRampToValueAtTime(0.0001,t+dur+1.2);o.connect(f);f.connect(g);g.connect(aMusic);o.start(t);o.stop(t+dur+1.3);}}
function aBell(t,n){const g=aTone(t,'sine',mf(n),0,1.6,0.085,aMusic,0.004);aTone(t,'sine',mf(n)*3.01,0,0.25,0.02,aMusic,0.003);const s=AC.createGain();s.gain.value=0.6;g.connect(s);s.connect(aEcho);}

function aBird(t){const v=0.012+Math.random()*Math.random()*0.05,pan=Math.random()*1.7-0.85,k=Math.random(),ch=(tt,f0,f1,d,vv)=>{const o=aTone(tt,'sine',f0,f1,d,vv,aBirds,d*0.25,pan);const s=AC.createGain();s.gain.value=0.45;o.connect(s);s.connect(aEcho);};
  if(k<0.26){const f=3000+Math.random()*1900,n=4+(Math.random()*6|0);for(let i=0;i<n;i++)ch(t+i*0.078,f,f*0.72,0.055,v);}                       // trill
  else if(k<0.5){const f=2100+Math.random()*900;ch(t,f,f*1.03,0.2,v);ch(t+0.27,f*0.8,f*0.76,0.32,v);}                                         // two-note whistle
  else if(k<0.72){const f=2500+Math.random()*1400;for(let i=0;i<3;i++)ch(t+i*0.13,f*(1+i*0.09),f*(1.32+i*0.09),0.085,v);}                      // rising triple
  else if(k<0.88){const f=2500+Math.random()*1000,n=7+(Math.random()*5|0);for(let i=0;i<n;i++)ch(t+i*0.062,f*(i%2?1.14:1),f*(i%2?1:1.14),0.058,v*0.9);} // warble
  else{const f=520+Math.random()*190;ch(t,f,f*0.94,0.26,v*1.6);ch(t+0.42,f,f*0.9,0.34,v*1.6);}}                                               // distant coo

function audioSched(){if(!AC||AC.state!=='running')return;const now=AC.currentTime;if(aNext<now-0.5)aNext=now+0.1;if(aBirdT<now-0.5)aBirdT=now+0.3;
  while(aNext<now+0.35){const s=aStep%32,bar=s>>3,i=s&7,loop=(aStep/32)|0,C=A_CH[bar],t=aNext;
    if(aMusOn){aPluck(t,C.n[A_PAT[i]],i===0?0.2:i%2?0.1:0.14);
    if(i===0){aTone(t,'sine',mf(C.b),0,A_BEAT*3.4,0.2,aMusic,0.04);for(const k of[1,2,3])aPad(t,C.n[k],A_BEAT*4);}
    if(i%4===2)aHiss(t,'bandpass',5200,0,3,0.05,0.02,aMusic);
    if(loop%2===1&&A_MEL[s])aBell(t,A_MEL[s]);
    // the "something is out there" bar: a tritone swelling underneath, and now and then one far-off drum
    if(s===24){const o=AC.createOscillator(),g=AC.createGain();o.type='sine';o.frequency.value=mf(34);g.gain.setValueAtTime(0.0001,t);g.gain.linearRampToValueAtTime(0.075,t+A_BEAT*2.6);g.gain.linearRampToValueAtTime(0.0001,t+A_BEAT*4.2);o.connect(g);g.connect(aMusic);o.start(t);o.stop(t+A_BEAT*4.3);}
    if(s===28&&loop%2===0){const g=aTone(t,'sine',78,40,0.5,0.3,aMusic,0.004);const e=AC.createGain();e.gain.value=0.7;g.connect(e);e.connect(aEcho);}
    }aNext+=A_8;aStep++;}
  while(aBirdT<now+0.35){if(aTenseWant!==1)aBird(aBirdT);aBirdT+=0.45+Math.random()*3.1;}}

/* called every frame from the HUD: fades the tension layer with the animal that is hunting you */
function audioTick(){if(!AC)return;const want=threat&&!P.dead?1:0;if(want===aTenseWant)return;aTenseWant=want;const t=AC.currentTime;
  aTense.gain.setTargetAtTime(want?0.5:0.0001,t,want?0.35:1.6);aMusic.gain.setTargetAtTime(want?0.3:0.55,t,0.8);}

function sfx(name,arg){if(!AC||!aOn||AC.state!=='running')return;const t=AC.currentTime+0.01;
  switch(name){
    case'pick':{const n=[0,4,7,12,16,19].slice(0,2+(arg|0)*1.4|0||2);n.forEach((d,i)=>aTone(t+i*0.065,'sine',mf(79+d),0,0.3,0.13,aSfx,0.004));if(arg>=2)aHiss(t+0.1,'highpass',6000,0,1,0.5,0.05);break;}
    case'swing':aHiss(t,'bandpass',500,2600,2,0.2,0.3);break;
    case'bow':aTone(t,'sawtooth',300,110,0.16,0.14);aHiss(t,'highpass',3000,0,1,0.08,0.14);break;
    case'staff':aTone(t,'sine',320,980,0.34,0.16);aTone(t,'sine',640,1960,0.34,0.07);aHiss(t,'highpass',5000,0,1,0.4,0.05);break;
    case'hit':aHiss(t,'lowpass',1100,0,1,0.1,0.42);aTone(t,'sine',150,58,0.14,0.36);break;
    case'hurt':aTone(t,'sine',190,48,0.3,0.5);aHiss(t,'lowpass',700,0,1,0.16,0.4);break;
    case'block':aTone(t,'square',1210,0,0.2,0.08);aTone(t,'square',1830,0,0.16,0.06);aHiss(t,'highpass',4000,0,1,0.06,0.16);break;
    case'buy':for(const f of[523,1318,1975,2794])aTone(t,'sine',f,0,0.9,0.085);aHiss(t,'highpass',2500,0,1,0.07,0.22);[72,76,79,84].forEach((n,i)=>aTone(t+0.12+i*0.07,'triangle',mf(n),0,0.4,0.1));break;
    case'tap':aTone(t,'square',160+Math.random()*60,90,0.07,0.16);aHiss(t,'bandpass',1800+Math.random()*900,0,2,0.05,0.22);break;
    case'place':aTone(t,'sine',140,70,0.16,0.3);aHiss(t,'lowpass',900,0,1,0.1,0.2);[76,83].forEach((n,i)=>aTone(t+0.08+i*0.08,'sine',mf(n),0,0.35,0.1));break;
    case'coin':aTone(t,'sine',mf(88),0,0.18,0.05);aTone(t+0.07,'sine',mf(93),0,0.3,0.05);break;
    case'lift':aTone(t,'sine',300,620,0.2,0.1);aTone(t+0.05,'sine',450,930,0.2,0.05);break;
    case'chop':aTone(t,'square',190,70,0.09,0.2);aHiss(t,'bandpass',1400,500,1.5,0.09,0.4);break;
    case'fell':aHiss(t,'lowpass',1600,200,1,0.9,0.4);aTone(t+0.5,'sine',90,38,0.5,0.5);break;
    case'bite':aTone(t,'sine',1400,900,0.1,0.2);aTone(t+0.12,'sine',1400,900,0.1,0.2);aHiss(t,'highpass',3000,0,1,0.25,0.15);break;
    case'creak':aTone(t,'sawtooth',70,48,0.9,0.12);aHiss(t,'bandpass',700,300,4,0.9,0.12);aTone(t+0.4,'square',120,60,0.25,0.08);break;
    case'rumble':{for(let i=0;i<9;i++)aTone(t+i*0.11,'sine',55+i*6+(arg|0)*4,50,0.2,0.22);aHiss(t,'lowpass',300,1400,1,1.1,0.25);break;}
    case'crack':aHiss(t,'highpass',2000,0,1,0.35,0.5);aTone(t,'sine',220,880,0.4,0.25);aTone(t,'triangle',440,1760,0.5,0.12);break;
    case'reveal':{const tr=arg|0,base=mf(72+tr*2);aTone(t,'triangle',base,0,0.4,0.12);aTone(t+0.06,'sine',base*1.5,0,0.5,0.08);if(tr>=4)[0,4,7,12].forEach((d,i)=>aTone(t+0.1+i*0.07,'sine',base*Math.pow(2,d/12)*2,0,0.6,0.07));if(tr>=6)aHiss(t,'highpass',5000,0,1,0.8,0.12);break;}
    case'voidhit':aTone(t,'sawtooth',60,30,1.8,0.3);aTone(t+0.6,'sine',1400,90,1.2,0.12);aHiss(t,'lowpass',500,120,1,1.6,0.3);break;
    case'roar':aTone(t,'sawtooth',90,55,1.6,0.35);aTone(t,'square',140,70,1.4,0.12);aHiss(t,'bandpass',600,250,1.5,1.6,0.45);break;
    case'equip':aTone(t,'triangle',700,0,0.07,0.14);aTone(t+0.06,'triangle',1050,0,0.09,0.14);break;
    case'no':aTone(t,'square',150,120,0.18,0.09);break;
    case'kill':[69,72,76,81].forEach((n,i)=>aTone(t+i*0.09,'triangle',mf(n),0,0.45,0.12));break;
    case'die':aTone(t,'sine',330,52,1.3,0.4);aTone(t,'sawtooth',110,40,1.3,0.08);break;
    default:aTone(t,'sine',880,0,0.06,0.07);}}

function toggleSound(){aOn=!aOn;btnSound.setAttribute('aria-pressed',aOn);try{localStorage.setItem('jungle-island-sound',aOn?'on':'off');}catch(_){ }
  if(aOn){if(!AC)audioStart();else{AC.resume();aMaster.gain.setTargetAtTime(0.9,AC.currentTime,0.3);}}else if(AC)aMaster.gain.setTargetAtTime(0.0001,AC.currentTime,0.08);}
btnSound.addEventListener('click',e=>{e.stopPropagation();toggleSound();});
const btnMusic=document.getElementById('btnMusic');btnMusic.setAttribute('aria-pressed',aMusOn);
btnMusic.addEventListener('click',e=>{e.stopPropagation();aMusOn=!aMusOn;btnMusic.setAttribute('aria-pressed',aMusOn);try{localStorage.setItem('jungle-island-music',aMusOn?'on':'off');}catch(_){ }});
for(const ev of['pointerup','touchend','click','keydown'])addEventListener(ev,audioStart,true);
document.addEventListener('visibilitychange',()=>{if(!AC)return;if(document.hidden)AC.suspend();else if(aOn)AC.resume();});
function audioLevel(){if(!aAna)return-1;const b=new Uint8Array(aAna.fftSize);aAna.getByteTimeDomainData(b);let m=0;for(const v of b)m=Math.max(m,Math.abs(v-128));return m;}

