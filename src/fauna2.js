/* =====================================================================
   70 more animals: 100 species over eight tiers. Every model is built from the shared rigs
   (four-legged, bird, snake, shark, dolphin) plus a two-legged dinosaur and a manta ray.
   ===================================================================== */
const QG=mulberry32(70707);
function dots(c,S,n,col,r0,r1,skip){for(let k=0;k<n;k++){const x=QG()*S,y=QG()*S;if(skip&&!offBelly(x/S))continue;const r=r0+QG()*(r1-r0);c.fillStyle=col;wrapAt(c,S,x,y,r+2,()=>{c.beginPath();c.arc(0,0,r,0,7);c.fill();});}}
function stripesTex(base,bel,col,n,w){return furTex(256,(QG()*900)|0,base,bel,0.4,(c,S)=>{c.fillStyle=col;for(let k=0;k<n;k++){const y=(k+0.5)/n*S+(QG()-0.5)*6,th=w[0]+QG()*w[1],cx=0.75*S+(QG()-0.5)*30,hw=S*(0.2+QG()*0.14),j1=(QG()-0.5)*10,j2=(QG()-0.5)*10,fork=QG()<0.5;
  wrapAt(c,S,cx,y,S*0.4,()=>{c.beginPath();c.moveTo(-hw,j1);c.quadraticCurveTo(0,-th-j2,hw,j2);c.quadraticCurveTo(0,th,-hw,j1);c.fill();if(fork){c.beginPath();c.moveTo(-hw*0.2,0);c.quadraticCurveTo(hw*0.3,th*2.2,hw*0.8,th*3);c.quadraticCurveTo(hw*0.3,th*3.4,-hw*0.2,0);c.fill();}});}});}
function plainTex(S,base,bel,noise,draw){const t=canvasTex(S,S,(u,v,c)=>{const bw=bel?belly(u,0.22,0.1):0,n=tfbm(u,v,7,7,(QG()*99)|0+600,3)-0.5;for(let k=0;k<3;k++)c[k]=Math.max(0,Math.min(255,lerp(base[k]*(1+n*noise),bel?bel[k]:0,bw)));},draw||null,false);t.encoding=THREE.sRGBEncoding;return t;}
function reskin(M,pairs){const m=new Map(pairs);M.g.traverse(o=>{if(o.isMesh&&m.has(o.material))o.material=m.get(o.material);});return M;}
function legsBelow(M,mat){for(const l of M.legs)l.knee.traverse(o=>{if(o.isMesh&&o.material!==clawMat&&o.material!==toothMat)o.material=mat;});}
const G2={};
// ---------- skins ----------
G2.squirrel=skin(furTex(128,401,[118,94,68],[214,112,46],0.6,(c,S)=>{c.fillStyle='rgba(240,232,214,.9)';c.fillRect(S*0.36,0,S*0.025,S);c.fillRect(S*0.115,0,S*0.025,S);c.fillStyle='rgba(22,16,12,.9)';c.fillRect(S*0.385,0,S*0.02,S);c.fillRect(S*0.095,0,S*0.02,S);}),0.05,10,0x1a1612);
G2.gsq=skin(furTex(128,403,[34,28,26],[232,212,168],0.8),0.06,12,0x1a1612);
G2.loris=skin(furTex(128,405,[196,160,118],[226,206,176],0.7,(c,S)=>{c.fillStyle='rgba(96,62,40,.8)';c.fillRect(S*0.73,0,S*0.04,S);}),0.05,8,0x1a1612);
G2.monitor=skin(furTex(128,407,[62,58,44],[150,140,104],0,(c,S)=>dots(c,S,520,'rgba(214,196,96,.8)',1,2.4,1)),0.12,26,0x34302a);
G2.civet=skin(furTex(128,409,[118,104,88],[176,164,146],0.7,(c,S)=>dots(c,S,90,'rgba(40,32,26,.55)',2,3.5,1)),0.06,10,0x1a1612);
G2.gecko=skin(furTex(128,411,[104,120,152],[196,200,208],0,(c,S)=>{dots(c,S,120,'rgba(240,120,60,.95)',2,3.6,1);dots(c,S,90,'rgba(236,236,240,.8)',0.8,1.4,1);}),0.1,30,0x3a3a44);
G2.muntjac=skin(furTex(128,413,[176,92,46],[232,214,190],0.6),0.05,10,0x1a1612);
G2.chital=skin(furTex(128,415,[196,112,54],[246,240,228],0.5,(c,S)=>dots(c,S,240,'rgba(250,246,236,.95)',1.6,2.6,1)),0.05,10,0x1a1612);
G2.toad=skin(furTex(128,417,[132,104,62],[210,196,150],0,(c,S)=>{dots(c,S,220,'rgba(70,52,30,.8)',1.4,3.4,1);dots(c,S,140,'rgba(206,170,110,.7)',0.8,1.6,1);}),0.2,20,0x2a2418);
G2.otter=skin(furTex(128,419,[88,64,44],[180,150,116],0.5),0.05,30,0x2a2418);
G2.leocat=skin(furTex(128,421,[200,160,100],[240,232,214],0,(c,S)=>dots(c,S,170,'rgba(20,14,10,.95)',1.6,3,1)),0.05,14,0x2a2218);
G2.dove=skin(furTex(64,423,[150,96,92],null,0.3),0.03,30,0x2a2a2a);
G2.heron=skin(furTex(64,425,[150,156,162],[224,226,228],0.3),0.03,20,0x2a2a2a);
G2.capy=skin(furTex(128,427,[136,96,62],null,1.1),0.08,8,0x1a1612);
G2.pigtail=skin(furTex(128,429,[146,116,80],[208,190,160],0.7),0.06,10,0x1a1612);
G2.banteng=skin(furTex(128,431,[132,70,36],null,0.3),0.04,24,0x2a1a10);
G2.bint=skin(furTex(256,433,[34,30,28],null,2.2),0.1,8,0x1a1612);
G2.fishcat=skin(furTex(128,435,[138,134,118],[206,202,188],0,(c,S)=>{for(let k=0;k<120;k++){const x=QG()*S,y=QG()*S;if(!offBelly(x/S))continue;c.fillStyle='rgba(26,22,18,.9)';wrapAt(c,S,x,y,8,()=>{c.beginPath();c.ellipse(0,0,2.2,4.5,0,0,7);c.fill();});}}),0.05,12,0x2a2218);
G2.krait=skin(plainTex(64,[150,176,200],null,0.15,(c,S)=>{c.fillStyle='#121418';c.fillRect(0,S*0.34,S,S*0.32);}),0.04,60,0x5a6a7a);
G2.adj=skin(furTex(64,437,[200,200,196],null,0.3),0.03,10,0x222222);
G2.argus=skin(furTex(128,439,[124,88,58],null,0.4,(c,S)=>{dots(c,S,300,'rgba(236,214,170,.7)',0.7,1.4);dots(c,S,40,'rgba(60,40,26,.8)',2,3.2);}),0.04,20,0x2a2218);
G2.gaur=skin(furTex(128,441,[50,36,30],null,0.4),0.05,26,0x2a2a2a);
G2.gcat=skin(furTex(128,443,[196,128,58],[236,220,196],0.4),0.05,14,0x2a2218);
G2.dugong=skin(plainTex(128,[104,96,90],[160,150,142],0.35),0.03,30,0x444444);
G2.ant=skin(furTex(256,445,[138,128,112],null,1.4,(c,S)=>{const band=(x0,x1,dy)=>{c.fillStyle='rgba(18,16,14,.95)';c.beginPath();c.moveTo(x0,S*(0.6+dy));c.lineTo(x1,S*0.62);c.lineTo(x1,S*0.72);c.lineTo(x0,S*(0.7+dy));c.closePath();c.fill();
    c.strokeStyle='rgba(240,236,226,.9)';c.lineWidth=5;c.beginPath();c.moveTo(x0,S*(0.6+dy)-3);c.lineTo(x1,S*0.62-3);c.stroke();c.beginPath();c.moveTo(x0,S*(0.7+dy)+3);c.lineTo(x1,S*0.72+3);c.stroke();};band(S*0.36,S,0.2);band(0,S*0.14,0.06);}),0.08,8,0x1a1612);
G2.okapi=skin(furTex(128,447,[74,40,36],null,0.4),0.04,18,0x2a1a10);
{const t=canvasTex(64,64,(u,v,c)=>{const s=Math.sin(v*44+Math.sin(u*6.28)*1.2)>0.15;c[0]=s?236:58;c[1]=s?230:36;c[2]=s?220:32;},null,false);t.encoding=THREE.sRGBEncoding;G2.okapiLeg=skin(t,0.02,10,0x222222);}
G2.eagle=skin(furTex(64,449,[120,84,54],null,0.6),0.04,16,0x2a2218);
function rosette2(c,S,n,ring,fill,dot){for(let k=0;k<n;k++){const x=QG()*S,y=QG()*S,r=7+QG()*4;if(!offBelly(x/S))continue;
  wrapAt(c,S,x,y,16,()=>{c.fillStyle=fill;c.beginPath();c.arc(0,0,r*0.7,0,7);c.fill();c.strokeStyle=ring;c.lineWidth=3;for(let i=0;i<4;i++){const a=QG()*6;c.beginPath();c.arc(0,0,r,a,a+1.1);c.stroke();}if(dot){c.fillStyle=ring;c.beginPath();c.arc(1,0,1.8,0,7);c.fill();}});}}
G2.jaguar=skin(furTex(256,451,[214,156,78],[244,236,222],0,(c,S)=>rosette2(c,S,170,'#16100c','rgba(166,104,44,.85)',1)),0.05,14,0x2a2218);
G2.gorilla=skin(furTex(128,453,[34,32,32],null,0.6,(c,S)=>{c.fillStyle='rgba(150,148,144,.75)';c.fillRect(S*0.62,S*0.1,S*0.26,S*0.42);}),0.06,10,0x1a1a1a);G2.gorL=skin(furTex(128,454,[34,32,32],null,0.6),0.06,10,0x1a1a1a);
G2.hippo=skin(plainTex(128,[118,100,104],[196,150,140],0.3),0.02,40,0x553333);
G2.wshark=skin(plainTex(256,[58,76,96],[226,230,232],0.25,(c,S)=>{for(let y=4;y<S;y+=11)for(let x=4;x<S;x+=11){if(!offBelly(x/S))continue;c.fillStyle='rgba(236,240,240,.9)';c.beginPath();c.arc(x+(QG()-0.5)*3,y+(QG()-0.5)*3,2.2,0,7);c.fill();}
  c.strokeStyle='rgba(220,226,230,.55)';c.lineWidth=2;for(const u of[0.58,0.66,0.84,0.92]){c.beginPath();c.moveTo(S*u,0);c.lineTo(S*u,S);c.stroke();}}),0.02,50,0x556677);
G2.orca=skin(canvasTex(128,128,(u,v,c)=>{const bw=belly(u,0.2,0.12),eye=(Math.hypot((u-0.44)*3.2,(v-0.82)*5)<0.5||Math.hypot((u-0.06)*3.2,(v-0.82)*5)<0.5)?1:0,sad=Math.hypot((u-0.75)*2.4,(v-0.5)*4)<0.5?0.45:0;
  const w=Math.max(bw*(v>0.25?1:0.3),eye);const g=lerp(lerp(14,120,sad),240,w);c[0]=g;c[1]=g;c[2]=g*1.02;},null,false),0.01,90,0x8a94a0);G2.orca.map.encoding=THREE.sRGBEncoding;
G2.anaconda=skin(furTex(128,455,[96,104,52],[196,184,112],0,(c,S)=>{for(let k=0;k<60;k++){const x=QG()*S,y=QG()*S;if(!offBelly(x/S))continue;c.fillStyle='rgba(14,14,8,.95)';wrapAt(c,S,x,y,12,()=>{c.beginPath();c.ellipse(0,0,7,5,QG()*3,0,7);c.fill();});}}),0.08,48,0x4a4636);
G2.harpy=skin(furTex(64,457,[62,64,68],null,0.4),0.03,16,0x222222);
G2.saola=skin(furTex(128,459,[86,60,42],[150,124,100],0.4),0.04,12,0x1a1612);
G2.babi=skin(plainTex(128,[150,138,130],[176,166,160],0.35,(c,S)=>{c.strokeStyle='rgba(70,60,56,.35)';c.lineWidth=1.5;for(let k=0;k<60;k++){const x=QG()*S,y=QG()*S;c.beginPath();c.moveTo(x,y);c.quadraticCurveTo(x+10,y+(QG()-0.5)*5,x+20,y);c.stroke();}}),0.06,20,0x333333);
G2.wtiger=skin(stripesTex([236,234,228],[250,250,248],'#26262c',22,[3,5]),0.05,14,0x2a2a2a);
G2.gtiger=skin(stripesTex([236,198,124],[250,242,224],'rgba(200,130,56,.85)',22,[3,5]),0.05,14,0x2a2218);
{const t=canvasTex(256,256,(u,v,c)=>{const bw=belly(u,0.19,0.09),n=tfbm(u,v,7,7,621,3);c[0]=lerp(226+n*20,246,bw);c[1]=lerp(206+n*20,236,bw);c[2]=lerp(196+n*18,226,bw);},
  (c,S)=>{for(let y=0;y<S;y+=16)for(let x=0;x<S;x+=16){c.strokeStyle='rgba(150,120,110,.45)';c.lineWidth=2;c.strokeRect(x+1,y+1,14,14);}},false);t.encoding=THREE.sRGBEncoding;G2.acroc=skin(t,0.16,40,0x5a4a44);}
{const t=canvasTex(256,256,(u,v,c)=>{const bw=belly(u,0.19,0.09),n=tfbm(u,v,7,7,623,3);c[0]=lerp(48+n*36,170,bw);c[1]=lerp(56+n*36,164,bw);c[2]=lerp(36+n*24,120,bw);},
  (c,S)=>{for(let y=0;y<S;y+=16)for(let x=0;x<S;x+=16){c.strokeStyle='rgba(14,18,8,.6)';c.lineWidth=2;c.strokeRect(x+1,y+1,14,14);}},false);t.encoding=THREE.sRGBEncoding;G2.sarco=skin(t,0.18,30,0x3a4030);}
{const t=canvasTex(256,256,(u,v,c)=>{const n=tfbm(u,v,6,6,625,4)-0.5,g=226*(1+n*0.12);c[0]=g;c[1]=g*0.95;c[2]=g*0.93;},null,false);t.encoding=THREE.sRGBEncoding;G2.wele=skin(t,0.03,10,0x222222);}
G2.snowleo=skin(furTex(256,461,[200,200,192],[242,242,238],0,(c,S)=>rosettes(c,S,190,'rgba(30,30,34,.9)','rgba(150,150,146,.6)')),0.05,12,0x2a2a2a);
G2.gsnub=skin(furTex(256,463,[230,150,52],[246,204,124],1.5),0.08,14,0x3a2a10);
G2.pink=skin(plainTex(128,[232,158,168],[246,200,206],0.25),0.01,80,0x8a6a70);
G2.mega=skin(plainTex(128,[66,76,88],[230,232,234],0.25),0.02,60,0x556677);
G2.spirit=skin(furTex(128,465,[236,230,216],null,1),0.06,10,0x2a2a2a);
G2.apy=skin(furTex(256,467,[244,240,226],[248,246,238],0,(c,S)=>{const cx=S*0.75;for(let y=S*0.25;y<S;y+=S*0.5){c.fillStyle='rgba(246,214,90,.95)';c.beginPath();c.moveTo(cx,y-52);c.lineTo(cx+46,y);c.lineTo(cx,y+52);c.lineTo(cx-46,y);c.closePath();c.fill();
    for(const sd of[-1,1]){c.fillStyle='rgba(240,196,70,.9)';c.beginPath();c.arc(cx+sd*60,y+S*0.25,14,0,7);c.fill();}}}),0.08,48,0x4a4636);
G2.giganto=skin(furTex(256,469,[110,56,30],null,2.0),0.09,10,0x2a1a10);
G2.mammoth=skin(furTex(256,471,[96,62,38],null,2.6),0.1,8,0x1a1612);
G2.smil=skin(furTex(128,473,[192,142,86],[236,222,194],0.4),0.05,14,0x2a2218);
G2.titan=skin(furTex(128,475,[100,84,60],[176,156,116],0,(c,S)=>{c.fillStyle='rgba(42,32,20,.9)';for(let y=0;y<S;y+=S/4){c.beginPath();c.ellipse(S*0.75,y,38,16,0,0,7);c.fill();}dots(c,S,200,'rgba(60,48,30,.6)',1,2);}),0.08,40,0x3a3628);
G2.megath=skin(furTex(256,477,[128,98,66],null,2.2),0.09,8,0x1a1612);
G2.glskin=skin(furTex(128,479,[110,92,70],null,0.2),0.06,10,0x1a1612);
{const cv=document.createElement('canvas');cv.width=cv.height=256;const c=cv.getContext('2d');c.fillStyle='#6a5236';c.fillRect(0,0,256,256);
  for(let j=0;j<12;j++)for(let i=0;i<12;i++){const x=i*22+(j%2)*11,y=j*22;c.fillStyle=j%3?'#a8875a':'#b8966a';c.strokeStyle='#3a2a18';c.lineWidth=2.5;c.beginPath();for(let k=0;k<6;k++){const a=k*1.047+0.52;c.lineTo(x+Math.cos(a)*10,y+Math.sin(a)*10);}c.closePath();c.fill();c.stroke();}
  const t=new THREE.CanvasTexture(cv);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.encoding=THREE.sRGBEncoding;G2.glshell=skin(t,0.2,20,0x3a3020);}
G2.woolly=skin(furTex(256,481,[112,74,44],null,2.6),0.1,8,0x1a1612);
G2.trex=skin(furTex(256,483,[96,90,62],[200,184,146],0,(c,S)=>{dots(c,S,1400,'rgba(40,36,24,.45)',0.8,1.6);c.fillStyle='rgba(54,46,30,.55)';for(let k=0;k<16;k++){const y=(k+0.5)/16*S;wrapAt(c,S,S*0.75,y,S*0.3,()=>{c.fillRect(-S*0.18,-3,S*0.36,6);});}}),0.14,26,0x3a3628);
G2.spino=skin(furTex(256,485,[124,94,70],[204,184,150],0,(c,S)=>dots(c,S,1400,'rgba(54,36,26,.45)',0.8,1.6)),0.14,26,0x3a3628);
G2.trice=skin(furTex(256,487,[116,110,78],[198,188,150],0,(c,S)=>{dots(c,S,1200,'rgba(46,44,26,.5)',0.9,1.8);dots(c,S,200,'rgba(170,160,110,.5)',2,4);}),0.16,20,0x3a3628);
G2.brachio=skin(furTex(256,489,[104,114,94],[192,192,172],0,(c,S)=>{dots(c,S,900,'rgba(44,52,40,.45)',1,2);c.fillStyle='rgba(70,80,62,.5)';for(let k=0;k<24;k++){const y=(k+0.5)/24*S;c.fillRect(S*0.62,y,S*0.26,4);}}),0.12,20,0x3a3a32);
G2.mosa=skin(plainTex(256,[52,70,86],[214,220,214],0.25,(c,S)=>dots(c,S,1500,'rgba(20,30,40,.35)',0.8,1.5)),0.08,60,0x556677);
G2.argen=skin(furTex(256,491,[132,120,100],[204,194,172],0,(c,S)=>{dots(c,S,1200,'rgba(70,60,46,.45)',1,2.2);c.fillStyle='rgba(98,86,68,.55)';for(let k=0;k<30;k++){const y=(k+0.5)/30*S;c.fillRect(S*0.6,y,S*0.3,3);}}),0.12,20,0x3a3a32);
G2.quetz=skin(furTex(128,493,[172,164,154],[232,228,222],0.3),0.04,20,0x2a2a2a);
G2.blue=skin(plainTex(256,[62,82,106],[150,162,178],0.35,(c,S)=>{dots(c,S,700,'rgba(200,210,220,.35)',1,3);c.strokeStyle='rgba(60,70,84,.5)';c.lineWidth=1.5;for(let k=0;k<14;k++){const x=S*(0.17+k*0.012);c.beginPath();c.moveTo(x,S*0.7);c.lineTo(x,S);c.stroke();}}),0.02,40,0x556677);
Object.assign(G2,{beakDk:flatM(0x1e1c1a),legBk:flatM(0x1a1a1a),legPk:flatM(0xc87a7a),beakR:flatM(0xc83a3a),headBlue:flatM(0x3a5aa8),throatY:flatM(0xf4d84a),beakOr:flatM(0xf28a1a),eyeRing:flatM(0x5ad0a0),
  pink:flatM(0xd8a08e),pale:flatM(0xc8b8a0),yellow:flatM(0xe8c84a),bluegrey:flatM(0x8aa0b4),blueface:flatM(0x7ab0e0),hornPale:flatM(0xd8ceb0),face:flatM(0x8a6a58),ossi:flatM(0x4a2a24),
  sail:new THREE.MeshLambertMaterial({color:LC(0xc8542a),side:THREE.DoubleSide}),frill:new THREE.MeshLambertMaterial({color:LC(0xb8743a),side:THREE.DoubleSide}),memb:new THREE.MeshLambertMaterial({color:LC(0x5a4a44),side:THREE.DoubleSide}),
  mantaTop:new THREE.MeshPhongMaterial({color:LC(0x22262c),shininess:50,specular:0x445566}),mantaBot:flatM(0xeeeeee),crest:flatM(0xd85a2a),ivory:flatM(0xf0e6cc),boxBody:flatM(0x3a3a30),boxShell:skin(FM.shell.map,0.14,30,0x4a4030,0xa08050)});
{const cv=document.createElement('canvas');cv.width=cv.height=256;const c=cv.getContext('2d'),cx=128,cy=128;c.fillStyle='#f4f2ea';c.beginPath();c.arc(cx,cy,108,Math.PI,0);c.fill();
  for(let i=0;i<=22;i++){const a=Math.PI+i/22*Math.PI;c.beginPath();c.arc(cx+Math.cos(a)*108,cy+Math.sin(a)*108,13,0,7);c.fill();}
  c.strokeStyle='rgba(200,196,186,.7)';c.lineWidth=1.2;for(let i=0;i<=66;i++){const a=Math.PI+i/66*Math.PI;c.beginPath();c.moveTo(cx,cy);c.lineTo(cx+Math.cos(a)*118,cy+Math.sin(a)*118);c.stroke();}
  for(const ring of[[108,23,11],[80,17,9],[52,11,7]])for(let i=0;i<ring[1];i++){const a=Math.PI+(i+0.5)/ring[1]*Math.PI,x=cx+Math.cos(a)*ring[0],y=cy+Math.sin(a)*ring[0];c.strokeStyle='rgba(210,206,196,.9)';c.lineWidth=2;c.beginPath();c.arc(x,y,ring[2]*0.7,0,7);c.stroke();}
  const t=new THREE.CanvasTexture(cv);t.encoding=THREE.sRGBEncoding;G2.fanW=new THREE.MeshLambertMaterial({map:t,side:THREE.DoubleSide,alphaTest:0.5});}
// ---------- rig helpers ----------
function biped(o){const M=buildQuad(o);for(const l of M.legs)if(l.sz>0)M.body.remove(l.hip);M.legs=M.legs.filter(l=>l.sz<0);
  for(const sd of[-1,1]){const a=new THREE.Group();a.position.set(sd*o.bw*0.8,-o.bh*0.15,o.len*0.32);M.body.add(a);mk(limbGeo,o.mat,o.armR,o.armL,o.armR,0,0,0,a).rotation.x=0.9;
    const cl=mk(coneGeo,clawMat,o.armR*0.5,o.armR*2,o.armR*0.5,0,-o.armL*0.65,o.armL*0.75,a);cl.rotation.x=2.2;}
  return M;}
function catQ(mat,k,o){const M=buildQuad(Object.assign({mat,matL:mat.userData.leg||(mat.userData.leg=spotLeg(mat)),len:4.8*k,hgt:2.35*k,bw:0.62*k,bh:0.7*k,neckUp:0.3,neckL:0.95*k,headW:0.6*k,headL:1.05*k,snoutW:0.36*k,snoutL:0.48*k,teeth:6,tooth:0.055*k,eye:0.09*k,eyeX:0.6,eyeY:0.32,ears:0.19*k,legR:0.27*k,tailN:7,tailL:4.2*k,tailR:0.15*k,tailDroop:-0.6,tailCurl:0.13,neckTilt:-0.3,headTilt:0.25},o||{}));catFace(M,FM.white,0.79*k,0);return M;}
function deer(mat,k,o){return buildQuad(Object.assign({mat,len:4.4*k,hgt:3.2*k,bw:0.6*k,bh:0.8*k,neckUp:0.45,neckL:1.5*k,neckK:0.75,headW:0.33*k,headL:0.8*k,snoutW:0.2*k,snoutL:0.7*k,teeth:0,tooth:0.03,eye:0.08*k,eyeX:0.82,eyeY:0.35,ears:0.3*k,legR:0.15*k,tailN:2,tailL:0.8*k,tailR:0.13*k,tailDroop:-1.0,tailCurl:-0.1,neckTilt:-0.95,headTilt:0.85,hoof:1},o||{}));}
function bovine(mat,k,o){return buildQuad(Object.assign({mat,len:5.4*k,hgt:2.9*k,bw:0.98*k,bh:1.1*k,neckUp:0.1,neckL:0.9*k,headW:0.5*k,headL:1.0*k,snoutW:0.36*k,snoutL:0.8*k,teeth:0,tooth:0.03,eye:0.08*k,eyeX:0.86,eyeY:0.35,ears:0.2*k,legR:0.26*k,tailN:4,tailL:2.3*k,tailR:0.09*k,tailDroop:-1.25,tailCurl:-0.04,neckTilt:0.05,headTilt:0.3,hoof:1},o||{}));}
function bear(mat,k,o){const M=buildQuad(Object.assign({mat,len:3.4*k,hgt:1.85*k,bw:0.8*k,bh:0.86*k,neckUp:0.15,neckL:0.6*k,headW:0.5*k,headL:0.7*k,snoutW:0.24*k,snoutL:0.42*k,teeth:4,tooth:0.04*k,eye:0.06*k,eyeX:0.62,eyeY:0.35,ears:0.15*k,earRound:1,legR:0.28*k,tailN:1,tailL:0.3*k,tailR:0.1*k,tailDroop:-0.5,tailCurl:0,neckTilt:0.05,headTilt:0.15},o||{}));return M;}
function monkey(mat,face,k,o){const M=buildQuad(Object.assign({mat,len:2.1*k,hgt:1.35*k,bw:0.4*k,bh:0.5*k,neckUp:0.3,neckL:0.4*k,headW:0.36*k,headL:0.5*k,snoutW:0.2*k,snoutL:0.26*k,teeth:0,tooth:0.02,eye:0.02,eyeX:0.5,eyeY:0.3,ears:0.1*k,earRound:1,legR:0.11*k,tailN:7,tailL:2.8*k,tailR:0.07*k,tailDroop:0.9,tailCurl:-0.24,neckTilt:-0.5,headTilt:0.5,noNose:1,noMuscle:1},o||{}));apeFace(M,face,0.05*k);return M;}
function ape(mat,face,k,o){const M=buildQuad(Object.assign({mat,len:3.0*k,hgt:2.35*k,tilt:-0.5,armK:1.15,bw:0.85*k,bh:0.95*k,neckUp:0.3,neckL:0.4*k,headW:0.55*k,headL:0.6*k,snoutW:0.32*k,snoutL:0.32*k,teeth:0,tooth:0.02,eye:0.02,eyeX:0.5,eyeY:0.3,ears:0,legR:0.24*k,tailN:1,tailL:0.1,tailR:0.05,tailDroop:0,tailCurl:0,neckTilt:0.25,headTilt:0.4,noNose:1},o||{}));apeFace(M,face,0.055*k);
  mk(bodyGeo,face,0.5*k,0.12*k,0.3*k,0,0.38*k,0.3*k,M.head);return M;}
function snake(m,hood){return buildSnake(m,hood);}
function bird(o){return buildBird(Object.assign({tailDroop:-0.2,tailCurl:0,neckTilt:-1.0,headTilt:1.0},o));}
function shark2(m,o){o=o||{};const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();g.add(body);
  loft(o.rings||[[-4.2,0.22,0.3,0],[-3,0.55,0.66,0],[-1,1.0,1.16,0],[1.2,1.04,1.14,0],[2.9,0.84,0.82,-0.04],[4.2,0.52,0.42,-0.1],[4.95,0.1,0.08,-0.14]],m,body,22);
  for(let k=0;k<5;k++)for(const sd of[-1,1])mk(boxGeo,eyeMat,0.03,0.5*(o.gill||1),0.06,sd*(0.86-k*0.012)*(o.gx||1),-0.05,2.55-k*0.17,body);const d=mk(coneGeo,m,0.14,2*(o.dorsal||1),0.95,0,1.75,-0.3,body);d.rotation.x=-0.4;
  for(const sd of[-1,1]){const f=mk(coneGeo,m,0.75,2.3*(o.pec||1),0.12,sd*1.55*(o.gx||1),-0.75,1.1,body);f.rotation.set(-0.5,0,sd*2.2);if(!o.hammer)mk(sphGeo,eyeMat,0.1,0.1,0.1,sd*0.66*(o.gx||1),0.2,o.eyeZ||3.6,body);}
  const tail=new THREE.Group();tail.position.z=-3.5;body.add(tail);mk(bodyGeo,m,0.48,0.6,1.7,0,0,-1.1,tail);const c1=mk(coneGeo,m,0.12,2.6,0.75,0,1.05,-2.6,tail);c1.rotation.x=-0.75;const c2=mk(coneGeo,m,0.12,(o.lowLobe||1.7),0.6,0,-0.75,-2.45,tail);c2.rotation.x=Math.PI+0.75;
  const jaw=new THREE.Group();jaw.position.set(0,-0.58,2.3);body.add(jaw);
  if(o.filter){mk(bodyGeo,mouthMat,1.1,0.18,0.3,0,-0.2,4.25,body);mk(bodyGeo,m,1.05,0.15,0.6,0,0.1,0.9,jaw);}
  else{mk(bodyGeo,mouthMat,0.66,0.1,0.85,0,-0.56,3.05,body);mk(bodyGeo,m,0.64,0.2,0.85,0,-0.04,0.75,jaw);
    for(let i=0;i<9;i++){const a=(i/8-0.5)*2.2,ts=o.teeth||1;const t1=mk(coneGeo,toothMat,0.06*ts,0.2*ts,0.06*ts,Math.sin(a)*0.56,-0.62,3.2+Math.cos(a)*0.62,body);t1.rotation.x=Math.PI;mk(coneGeo,toothMat,0.06*ts,0.18*ts,0.06*ts,Math.sin(a)*0.52,0.14,0.85+Math.cos(a)*0.58,jaw);}}
  if(o.hammer){mk(bodyGeo,m,1.9,0.16,0.42,0,0.0,4.55,body);for(const sd of[-1,1]){mk(sphGeo,eyeMat,0.12,0.12,0.12,sd*1.86,0.02,4.55,body);}}
  if(o.ridges)for(const sd of[-1,0,1])mk(bodyGeo,m,0.08,0.1,3.4,sd*0.7,sd?0.75:1.05,0.5,body);
  return{g,body,tail,jaw,fish:true};}
function dolph(m,rings,o){o=o||{};const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();g.add(body);const fm=o.finMat||m,z0=rings[0][0],zN=rings[rings.length-1][0];
  loft(rings,m,body,20);const mid=rings.reduce((a,r)=>Math.max(a,r[2]),0);
  if(o.dorsal){const d=mk(coneGeo,fm,0.1*o.dW,o.dorsal,0.7*o.dW,0,mid*0.95+o.dorsal*0.35,o.dZ||-0.3,body);d.rotation.x=-0.55*(o.dLean===undefined?1:o.dLean);}
  for(const sd of[-1,1]){const f=mk(coneGeo,fm,0.4*(o.flipW||1),1.5*(o.flip||1),0.1,sd*mid*1.05,-mid*0.6,o.flipZ||zN*0.3,body);f.rotation.set(-0.6,0,sd*2.0);mk(sphGeo,eyeMat,0.07*(o.eye||1),0.07*(o.eye||1),0.07*(o.eye||1),sd*mid*0.6,o.eyeY||0.08,o.eyeZ||zN*0.66,body);}
  const tail=new THREE.Group();tail.position.z=z0+0.5;body.add(tail);mk(bodyGeo,m,rings[0][1]*1.6,rings[0][2]*1.7,1.1,0,0,-0.8,tail);
  for(const sd of[-1,1]){const fg=new THREE.Group();fg.position.set(0,0,-1.5);fg.rotation.y=-sd*0.95;tail.add(fg);const fl=mk(coneGeo,fm,0.5*(o.fluke||1),1.4*(o.fluke||1),0.08,0,0,-0.7*(o.fluke||1),fg);fl.rotation.x=-Math.PI/2;}
  const jaw=new THREE.Group();jaw.position.set(0,-0.26*(o.jawY||1),zN*0.72);body.add(jaw);mk(bodyGeo,m,0.13*(o.jawW||1),0.06,0.6*(o.jawL||1),0,0,0.55*(o.jawL||1),jaw);
  return{g,body,tail,jaw,fish:true,vert:true,noLeap:!!o.noLeap};}
function croc2(m,bulb){const M=reskin(BUILD.croc(),[[AMAT.croc,m],[legMat(AMAT.croc),legMat(m)]]);if(bulb)mk(sphGeo,m,0.62,0.5,0.62,0,-0.05,1.4*0.6+2.3*0.4+2.3*0.66,M.head);return M;}
// ---------- the roster: name, scientific name, tier, coins / 5 s, behaviour, habitat, model scale, hp, coins for the kill, body radius, zoo scale, carry scale, gait, fact ----------
const LJ=[JUNGLE,DEEP],ROSTER={
 squirrel:['Plantain Squirrel','Callosciurus notatus',0,25,'shy',[JUNGLE,DEEP,BAMBOO,GRASS],1,18,10,1.1,1.9,1,2.2,'A small tree squirrel with a cream and black stripe along each side and a rusty belly.'],
 loris:['Sunda Slow Loris','Nycticebus coucang',0,40,'shy',[DEEP,JUNGLE],1,20,14,1.1,1.9,1,1.6,'One of the few venomous mammals. It licks venom from a gland on its arm.'],
 monitor:['Asian Water Monitor','Varanus salvator',0,45,'def',[SWAMP,JUNGLE,BEACH],1,60,20,2.2,1.4,0.7,0.95,'The second-largest lizard in the world, and an excellent swimmer.'],
 civet:['Asian Palm Civet','Paradoxurus hermaphroditus',0,30,'shy',[JUNGLE,DEEP,BAMBOO],1,26,12,1.4,1.7,0.9,1.6,'Famous for kopi luwak: coffee made from beans it has eaten and passed.'],
 gecko:['Tokay Gecko','Gekko gecko',0,28,'shy',[JUNGLE,DEEP,BAMBOO,HIGH],1.3,14,8,1,2,1,2.2,'Named after its loud "to-kay" call. Its toe pads let it walk upside down on ceilings.'],
 muntjac:['Red Muntjac','Muntiacus muntjak',0,35,'shy',[JUNGLE,DEEP,GRASS],1,28,12,1.5,1.7,0.9,1.4,'The "barking deer": it barks like a dog when it senses danger.'],
 egret:['Little Egret','Egretta garzetta',0,30,'shy',[SWAMP,BEACH,GRASS],1,16,10,1.2,1.7,0.9,2,'A white heron with black legs and bright yellow feet that it stirs the mud with.'],
 toad:['Asian Giant Toad','Phrynoidis asper',0,25,'shy',[SWAMP,JUNGLE,DEEP],1.6,18,8,1.2,1.8,1,2,'A big warty river toad. Glands behind its eyes ooze a bitter poison.'],
 pigtail:['Southern Pig-tailed Macaque','Macaca nemestrina',0,40,'shy',[JUNGLE,DEEP],1,30,14,1.6,1.6,0.9,1.5,'Its short tail curls like a pig\'s. Some have been trained to pick coconuts.'],
 boxturtle:['Malayan Box Turtle','Cuora amboinensis',0,35,'shy',[SWAMP,JUNGLE,BEACH],1.3,50,14,1.4,1.7,0.9,1.6,'It can close its hinged shell completely, like a box.'],
 otter:['Smooth-coated Otter','Lutrogale perspicillata',0,45,'shy',[SWAMP,BEACH,JUNGLE],1,30,16,1.5,1.6,0.9,1.4,'Hunts in family groups that herd fish together.'],
 leopardcat:['Leopard Cat','Prionailurus bengalensis',0,50,'shy',[JUNGLE,DEEP,GRASS,PLATEAU],1,30,18,1.5,1.6,0.9,1.3,'A spotted wild cat about the size of a house cat.'],
 chital:['Chital','Axis axis',0,55,'shy',[GRASS,JUNGLE,PLATEAU],1,50,18,2.2,1.3,0.6,0.7,'The spotted deer: it keeps its white spots for its whole life.'],
 dove:['Common Emerald Dove','Chalcophaps indica',0,22,'shy',[JUNGLE,DEEP,BAMBOO],1.8,10,6,0.9,2.2,1.2,2.6,'A dove with glossy green wings that feeds on the forest floor.'],
 heron:['Grey Heron','Ardea cinerea',0,30,'shy',[SWAMP,BEACH,GRASS],1,20,10,1.3,1.6,0.8,1.6,'Stands perfectly still in shallow water, then spears fish with its bill.'],
 capybara:['Capybara','Hydrochoerus hydrochaeris',0,45,'shy',[SWAMP,GRASS],1,55,16,1.9,1.4,0.7,1,'The largest rodent in the world. Other animals often sit on it.'],
 banteng:['Banteng','Bos javanicus',1,160,'charge',[GRASS,JUNGLE,PLATEAU],1,150,50,3.3,1.1,0.5,0.6,'A wild cattle with white stockings and a white rump patch.'],
 gsquirrel:['Black Giant Squirrel','Ratufa bicolor',1,130,'shy',[DEEP,HIGH],1,40,40,1.4,1.7,0.9,1.6,'One of the largest squirrels in the world, black above and cream below.'],
 binturong:['Binturong','Arctictis binturong',1,170,'def',[DEEP,JUNGLE],1,80,45,1.9,1.4,0.8,1.2,'The "bearcat". It smells like buttered popcorn.'],
 siamang:['Siamang','Symphalangus syndactylus',1,180,'shy',[DEEP,HIGH],1,60,45,1.8,1.5,0.85,1.2,'The largest gibbon. Its throat sac swells up like a balloon when it calls.'],
 fishingcat:['Fishing Cat','Prionailurus viverrinus',1,160,'def',[SWAMP,JUNGLE],1,70,45,1.8,1.5,0.8,1.1,'A wild cat that dives into water to catch fish.'],
 seakrait:['Banded Sea Krait','Laticauda colubrina',1,150,'snake',[BEACH,ISLET,BLACK],1,50,45,1.4,1.8,0.9,1,'Hunts eels at sea but comes ashore to rest and lay eggs. Very venomous.'],
 adjutant:['Lesser Adjutant','Leptoptilos javanicus',1,150,'shy',[SWAMP,GRASS],1,40,40,1.8,1.4,0.7,1.2,'A big bald-headed stork that walks with a stiff, soldierly gait.'],
 argus:['Great Argus','Argusianus argus',1,200,'shy',[DEEP,HIGH],1,40,50,1.8,1.4,0.7,1.4,'The male\'s wing feathers carry rows of eyespots, fanned out in a dance.'],
 toucan:['Keel-billed Toucan','Ramphastos sulfuratus',1,190,'shy',[DEEP,JUNGLE],1.4,30,45,1.2,1.7,1,1.8,'Its huge bill is light and hollow, and helps it shed heat.'],
 gaur:['Gaur','Bos gaurus',2,720,'charge',[JUNGLE,GRASS,HIGH],1,320,110,4,0.95,0.42,0.5,'The largest wild cattle in the world.'],
 goldencat:['Asian Golden Cat','Catopuma temminckii',2,620,'hunt',[DEEP,HIGH],1,110,110,2.3,1.35,0.65,0.9,'A medium-sized wild cat whose coat can be gold, grey or black.'],
 moonbear:['Asian Black Bear','Ursus thibetanus',2,780,'hunt',[DEEP,HIGH,BAMBOO],1,240,120,2.9,1.2,0.6,0.75,'The "moon bear", named for the cream crescent on its chest.'],
 dugong:['Dugong','Dugong dugon',2,650,'seashy',null,1.3,220,110,3.3,0.9,0.36,0.22,'A gentle sea cow that grazes on seagrass meadows.'],
 manta:['Reef Manta Ray','Mobula alfredi',2,820,'seashy',null,1.4,200,120,4,0.8,0.34,0.25,'Its brain is the largest of any fish for its size.'],
 anteater:['Giant Anteater','Myrmecophaga tridactyla',2,560,'def',[GRASS,JUNGLE],1,170,100,2.6,1.25,0.6,0.85,'Has no teeth. Its sticky tongue flicks in and out up to 150 times a minute.'],
 okapi:['Okapi','Okapia johnstoni',2,880,'shy',[DEEP,JUNGLE],1,170,120,2.7,1.15,0.5,0.6,'The closest living relative of the giraffe, with zebra-striped legs.'],
 pheagle:['Philippine Eagle','Pithecophaga jefferyi',2,950,'def',[DEEP,HIGH],1.4,120,130,2.3,1.25,0.7,1,'One of the largest eagles in the world, with a shaggy crown of feathers.'],
 jaguar:['Jaguar','Panthera onca',3,2600,'hunt',[DEEP,SWAMP,JUNGLE],1,300,260,3.3,1.2,0.5,0.55,'Has the strongest bite of any big cat for its size and kills with a bite to the skull.'],
 gorilla:['Western Lowland Gorilla','Gorilla gorilla',3,2900,'calm',[DEEP,JUNGLE],1.15,420,280,2.8,1.2,0.6,0.85,'The largest living primate. Adult males have a silver saddle of fur.'],
 hippo:['Hippopotamus','Hippopotamus amphibius',3,2700,'charge',[SWAMP,GRASS],1,520,280,3.9,1,0.42,0.5,'Spends the day in water and can bite with a force of a tonne.'],
 whaleshark:['Whale Shark','Rhincodon typus',3,3200,'seashy',null,2.4,700,300,7,0.42,0.16,0.14,'The largest fish in the world, yet it eats tiny plankton.'],
 orca:['Orca','Orcinus orca',3,3100,'seahunt',null,1.4,600,300,4.6,0.7,0.26,0.2,'The largest dolphin. Pods hunt together and even take on whales.'],
 anaconda:['Green Anaconda','Eunectes murinus',3,2500,'snake',[SWAMP,DEEP],2.2,380,260,3,1.5,0.6,1,'The heaviest snake in the world. It lives mostly in water.'],
 harpy:['Harpy Eagle','Harpia harpyja',3,2700,'def',[DEEP,HIGH],1.5,220,260,2.6,1.15,0.6,1,'Its back talons are as long as a bear\'s claws. It snatches monkeys from the canopy.'],
 hammerhead:['Great Hammerhead','Sphyrna mokarran',3,2800,'seahunt',null,1.2,480,270,4.6,0.85,0.3,0.24,'Its wide head spreads out its senses like a metal detector.'],
 saola:['Saola','Pseudoryx nghetinhensis',3,3000,'shy',[DEEP,HIGH],1,200,280,2.4,1.25,0.6,0.7,'The "Asian unicorn": discovered only in 1992 and almost never seen.'],
 babirusa:['North Sulawesi Babirusa','Babyrousa celebensis',3,2400,'charge',[SWAMP,DEEP],1,300,250,2.6,1.3,0.6,0.75,'The male\'s upper tusks grow up through the top of its snout.'],
 wtiger:['White Tiger','Panthera tigris (white morph)',4,8000,'hunt',[DEEP,JUNGLE,HIGH],1.05,700,620,3.8,1.3,0.5,0.5,'A tiger with a rare gene that turns its orange fur white. Its eyes are blue.'],
 acroc:['Albino Crocodile','Crocodylus porosus (albino)',4,7500,'croc',null,1.1,750,600,4.6,0.95,0.3,0.85,'Albino crocodiles have almost no pigment, so they burn in strong sun.'],
 wele:['White Elephant','Elephas maximus (pale)',4,9500,'charge',[JUNGLE,GRASS],1.05,1300,700,5.4,0.8,0.32,0.35,'A pale-skinned Asian elephant. In Thailand and Myanmar they were royal treasures.'],
 snowleo:['Snow Leopard','Panthera uncia',4,8800,'hunt',[HIGH,VOLCANO,PLATEAU],1,620,660,3.2,1.3,0.55,0.55,'Wraps its long thick tail around itself like a scarf.'],
 gsnub:['Golden Snub-nosed Monkey','Rhinopithecus roxellana',4,7000,'shy',[HIGH,DEEP],1.1,300,560,1.9,1.5,0.85,1.2,'Golden fur and a sky-blue face, with a nose so flat it barely shows.'],
 pinkdol:['Amazon River Dolphin','Inia geoffrensis',4,8200,'river',null,1.1,600,620,3.2,0.9,0.36,0.22,'The pink river dolphin. It gets pinker as it ages.'],
 wpea:['White Peafowl','Pavo cristatus (leucistic)',4,7200,'shy',[GRASS,BAMBOO,JUNGLE],1,260,560,1.7,1.5,0.8,1.5,'A peacock with no colour pigment: even its eyespots are white.'],
 gtiger:['Golden Tiger','Panthera tigris (golden morph)',4,9000,'hunt',[DEEP,JUNGLE,GRASS],1.05,720,680,3.8,1.3,0.5,0.5,'A rare tiger with pale gold fur and soft cinnamon stripes.'],
 megalodon:['Megalodon','Otodus megalodon',4,9400,'seahunt',null,2.6,1500,750,9,0.42,0.14,0.14,'An extinct shark, up to about three times longer than a great white.'],
 spiritbear:['Spirit Bear','Ursus americanus kermodei',4,7800,'def',[HIGH,DEEP],1,800,620,3.1,1.15,0.55,0.7,'A black bear born with white fur because of a rare gene.'],
 apython:['Albino Python','Python bivittatus (albino)',4,7300,'snake',[SWAMP,DEEP,JUNGLE],1.8,600,600,2.8,1.6,0.7,1,'Yellow and white with red eyes, because it has no dark pigment.'],
 giganto:['Gigantopithecus','Gigantopithecus blacki',5,24000,'charge',[DEEP,HIGH],1.75,2200,1500,4.6,0.75,0.36,0.5,'The largest ape that ever lived, about three metres tall. Extinct.'],
 mammoth:['Woolly Mammoth','Mammuthus primigenius',5,28000,'charge',[HIGH,PLATEAU,GRASS],1.1,2600,1600,5.8,0.75,0.28,0.32,'An elephant built for the Ice Age, with long curled tusks and shaggy fur.'],
 smilodon:['Smilodon','Smilodon populator',5,26000,'hunt',[GRASS,PLATEAU,JUNGLE],1.1,1700,1550,4,1.1,0.45,0.48,'The sabre-toothed cat. Its upper canines were nearly 30 centimetres long.'],
 titanoboa:['Titanoboa','Titanoboa cerrejonensis',5,22000,'snake',[SWAMP,DEEP],3.6,2000,1450,4.6,1,0.4,0.9,'The largest snake ever found: about 13 metres long. Extinct.'],
 sarco:['Sarcosuchus','Sarcosuchus imperator',5,25000,'croc',null,1.75,2300,1500,6.5,0.65,0.22,0.85,'The "flesh crocodile emperor", twice the length of a saltwater crocodile.'],
 megath:['Megatherium','Megatherium americanum',5,23000,'def',[GRASS,JUNGLE,PLATEAU],1,2100,1450,4.6,0.9,0.36,0.45,'A ground sloth as big as an elephant. It could stand on its hind legs.'],
 glypto:['Glyptodon','Glyptodon clavipes',5,21000,'def',[GRASS,PLATEAU],1,2400,1400,4,1,0.42,0.55,'A giant armadillo the size of a car, under a dome of bony plates.'],
 woolly:['Woolly Rhinoceros','Coelodonta antiquitatis',5,27000,'charge',[HIGH,PLATEAU,GRASS],1.1,2500,1600,4.6,0.95,0.38,0.42,'Its front horn could be over a metre long. Extinct since the Ice Age.'],
 trex:['Tyrannosaurus rex','Tyrannosaurus rex',6,90000,'hunt',[JUNGLE,GRASS,DEEP],1.6,6000,4000,6.5,0.55,0.18,0.3,'One of the largest meat-eating dinosaurs, with a bite strong enough to crush bone.'],
 spino:['Spinosaurus','Spinosaurus aegyptiacus',6,85000,'hunt',[SWAMP,BEACH],1.6,5600,3900,6.5,0.55,0.18,0.3,'A dinosaur with a huge sail on its back that hunted fish in rivers.'],
 trice:['Triceratops','Triceratops horridus',6,78000,'charge',[GRASS,PLATEAU,JUNGLE],1.3,6400,3800,6,0.6,0.2,0.32,'Three horns and a bony frill. It weighed as much as an elephant.'],
 brachio:['Brachiosaurus','Brachiosaurus altithorax',6,82000,'calm',[GRASS,JUNGLE,PLATEAU],1.3,7200,3900,7,0.4,0.12,0.22,'Its front legs were longer than its back legs, so it stood like a giraffe.'],
 mosa:['Mosasaurus','Mosasaurus hoffmannii',6,88000,'seahunt',null,2.4,6200,4000,9,0.38,0.12,0.14,'A giant sea reptile with a double-hinged jaw. Not a dinosaur, but a relative of monitor lizards.'],
 argen:['Argentinosaurus','Argentinosaurus huinculensis',7,380000,'calm',[GRASS,PLATEAU,JUNGLE],1.6,16000,12000,12,0.28,0.08,0.15,'One of the largest land animals ever: around 35 metres long and 70 tonnes.'],
 quetz:['Quetzalcoatlus','Quetzalcoatlus northropi',7,300000,'def',[PLATEAU,HIGH,GRASS],1.7,11000,10000,5,0.55,0.18,0.35,'A flying reptile as tall as a giraffe when it stood, with a wingspan of about 11 metres.'],
 bluewhale:['Blue Whale','Balaenoptera musculus',7,420000,'seashy',null,3.4,18000,12000,14,0.22,0.06,0.1,'The largest animal that has ever lived. Its heart is the size of a small car.']
};
const NEWA=Object.keys(ROSTER);
// ---------- models ----------
const sqB=(m,k)=>{const M=buildQuad({tailRk:1,mat:m,len:1.3*k,hgt:0.75*k,bw:0.28*k,bh:0.3*k,neckUp:0.4,neckL:0.3*k,headW:0.22*k,headL:0.36*k,snoutW:0.12*k,snoutL:0.14*k,teeth:2,tooth:0.02*k,eye:0.05*k,eyeX:0.7,eyeY:0.35,ears:0.08*k,legR:0.06*k,tailN:6,tailL:1.6*k,tailR:0.24*k,tailDroop:1.25,tailCurl:0.12,neckTilt:-0.4,headTilt:0.3,noMuscle:1,tilt:-0.15});return M;};
const peaW=()=>{const M=BUILD.peafowl();reskin(M,[[FM.peaBody,FM.white],[FM.peaWing,FM.white],[FM.train,FM.white],[FM.fan,G2.fanW],[FM.beakG,G2.pink],[FM.legG,G2.pink]]);return M;};
Object.assign(BUILD,{
 squirrel:()=>sqB(G2.squirrel,1),
 gsquirrel:()=>sqB(G2.gsq,1.7),
 loris(){const M=buildQuad({mat:G2.loris,len:1.1,hgt:0.7,bw:0.26,bh:0.28,neckUp:0.3,neckL:0.25,headW:0.24,headL:0.3,snoutW:0.1,snoutL:0.08,teeth:0,tooth:0.02,eye:0.01,eyeX:0.5,eyeY:0.3,ears:0.05,earRound:1,legR:0.065,tailN:1,tailL:0.05,tailR:0.03,tailDroop:0,tailCurl:0,neckTilt:-0.2,headTilt:0.2,noMuscle:1,noNose:1});
   const H=M.head;for(const sd of[-1,1]){mk(sphGeo,G2.beakDk,0.12,0.13,0.06,sd*0.11,0.07,0.26,H);mk(sphGeo,eyeMat,0.085,0.085,0.085,sd*0.11,0.07,0.3,H);mk(sphGeo,glintMat,0.025,0.025,0.025,sd*0.11+0.03,0.1,0.38,H);}mk(boxGeo,FM.white,0.04,0.2,0.02,0,0.1,0.33,H);mk(sphGeo,noseMat,0.03,0.025,0.02,0,-0.04,0.36,H);return M;},
 monitor(){const M=buildQuad({mat:G2.monitor,len:4,hgt:0.72,bw:0.5,bh:0.36,neckUp:0.2,neckL:0.9,headW:0.3,headL:0.85,snoutW:0.24,snoutL:0.65,teeth:6,tooth:0.025,eye:0.05,eyeX:0.8,eyeY:0.5,ears:0,legR:0.15,legU:0.55,sprawl:1.05,tailN:7,tailL:4.6,tailR:0.26,tailDroop:0.1,tailCurl:0.02,neckTilt:-0.18,headTilt:0.12});
   M.tongue=mk(boxGeo,flatM(0xd07a9a),0.04,0.02,0.7,0,-0.1,1.3,M.head);M.tongue.userData.keep=1;return M;},
 civet(){const M=buildQuad({mat:G2.civet,matL:FM.black,matT:FM.black,len:2.6,hgt:1.05,bw:0.34,bh:0.42,neckUp:0.3,neckL:0.55,headW:0.28,headL:0.55,snoutW:0.14,snoutL:0.42,teeth:4,tooth:0.025,eye:0.045,eyeX:0.7,eyeY:0.35,ears:0.12,legR:0.09,tailN:8,tailL:2.6,tailR:0.12,tailDroop:-0.3,tailCurl:0.02,neckTilt:-0.3,headTilt:0.3});
   const H=M.head;mk(bodyGeo,FM.black,0.2,0.16,0.4,0,0.05,0.35,H);for(const sd of[-1,1])mk(bodyGeo,FM.white,0.06,0.05,0.08,sd*0.13,0.2,0.32,H);mk(bodyGeo,FM.white,0.05,0.04,0.2,0,0.17,0.45,H);return M;},
 gecko(){const M=buildQuad({mat:G2.gecko,len:1.2,hgt:0.32,bw:0.24,bh:0.14,neckUp:0.1,neckL:0.25,headW:0.22,headL:0.36,snoutW:0.16,snoutL:0.14,teeth:0,tooth:0.02,eye:0.075,eyeX:0.85,eyeY:0.5,ears:0,legR:0.05,legU:0.3,sprawl:1.15,tailN:6,tailL:1.1,tailR:0.12,tailDroop:0.05,tailCurl:0,neckTilt:-0.1,headTilt:0.05,pad:1,noNose:1,noMuscle:1});
   for(const sd of[-1,1])mk(sphGeo,FM.eyeY,0.07,0.07,0.07,sd*0.2,0.12,0.18,M.head);return M;},
 muntjac(){const M=deer(G2.muntjac,0.5,{ears:0.16,neckL:0.75});for(const sd of[-1,1]){hornPath(M.head,FM.antler,[[sd*0.08,0.15,-0.03],[sd*0.1,0.38,-0.08],[sd*0.09,0.58,-0.2],[sd*0.06,0.68,-0.12]],0.035,0.02);}return M;},
 chital(){const M=deer(G2.chital,0.82);for(const sd of[-1,1]){hornPath(M.head,FM.antler,[[sd*0.13,0.2,-0.04],[sd*0.34,0.8,-0.32],[sd*0.5,1.45,-0.3],[sd*0.38,1.95,-0.05]],0.06,0.035);hornPath(M.head,FM.antler,[[sd*0.17,0.32,-0.06],[sd*0.28,0.62,0.32]],0.045,0.03);hornPath(M.head,FM.antler,[[sd*0.5,1.42,-0.3],[sd*0.72,1.8,-0.6]],0.04,0.03);}return M;},
 egret(){const M=bird({mat:FM.white,len:1.2,hgt:1.75,bw:0.3,bh:0.34,neckL:1.1,neckR:0.08,headR:0.12,beakL:0.55,beakW:0.045,beakH:0.045,beakMat:G2.beakDk,eye:0.025,legR:0.03,legMat:G2.legBk,toe:0.3,neckTilt:-1.2,headTilt:1.15});
   for(const l of M.legs)mk(sphGeo,G2.yellow,0.12,0.03,0.12,0,-l.knee.children[0].scale.y,0.08,l.knee);for(let k=0;k<2;k++)rod3(M.head,FM.white,0,0.05,-0.05,0,-0.1-k*0.05,-0.55,0.012);return M;},
 heron(){const M=bird({mat:G2.heron,matH:FM.white,len:1.6,hgt:2.3,bw:0.38,bh:0.42,neckL:1.3,neckR:0.1,headR:0.14,beakL:0.7,beakW:0.06,beakH:0.07,beakMat:G2.yellow,eye:0.03,legR:0.04,legMat:G2.yellow,toe:0.38,neckTilt:-1.15,headTilt:1.1});
   rod3(M.head,G2.beakDk,0.06,0.05,0.05,0.04,0.0,-0.6,0.02);rod3(M.head,G2.beakDk,-0.06,0.05,0.05,-0.04,0.0,-0.6,0.02);mk(bodyGeo,G2.heron,0.24,0.3,0.2,0,-0.1,0.5,M.body);return M;},
 toad(){const M=buildQuad({mat:G2.toad,len:1.1,hgt:0.4,bw:0.52,bh:0.3,neckUp:0.1,neckL:0.15,neckK:1.2,headW:0.4,headL:0.4,snoutW:0.34,snoutL:0.1,teeth:0,tooth:0.02,eye:0.02,eyeX:0.6,eyeY:0.7,ears:0,legR:0.1,legU:0.36,sprawl:1.3,tailN:1,tailL:0.05,tailR:0.02,tailDroop:0,tailCurl:0,neckTilt:-0.1,headTilt:0.05,noNose:1,noMuscle:1});
   const H=M.head;for(const sd of[-1,1]){mk(sphGeo,FM.eyeY,0.09,0.09,0.09,sd*0.24,0.24,0.18,H);mk(sphGeo,eyeMat,0.08,0.03,0.06,sd*0.25,0.24,0.24,H);mk(bodyGeo,G2.toad,0.12,0.1,0.22,sd*0.28,0.18,-0.12,H);}return M;},
 pigtail(){return monkey(G2.pigtail,FM.facePink,1.1,{tailN:3,tailL:0.7,tailR:0.06,tailDroop:1.3,tailCurl:0.9});},
 boxturtle(){const M=buildQuad({mat:G2.boxBody,len:1.7,hgt:0.42,bw:0.6,bh:0.3,neckUp:0,neckL:0.4,neckK:0.5,headW:0.2,headL:0.35,snoutW:0.15,snoutL:0.16,teeth:0,tooth:0.02,eye:0.04,eyeX:0.8,eyeY:0.3,ears:0,legR:0.1,legU:0.5,sprawl:1.1,tailN:1,tailL:0.2,tailR:0.05,tailDroop:-0.1,tailCurl:0,neckTilt:-0.2,headTilt:0.1,noNose:1,noMuscle:1});
   mk(bodyGeo,G2.boxShell,0.86,0.72,1.05,0,0.22,0,M.body);mk(bodyGeo,G2.yellow,0.7,0.12,0.95,0,-0.15,0,M.body);for(const sd of[-1,1])mk(boxGeo,G2.yellow,0.02,0.04,0.3,sd*0.15,0.08,0.18,M.head);return M;},
 otter(){const M=buildQuad({mat:G2.otter,len:2.6,hgt:0.75,bw:0.36,bh:0.36,neckUp:0.2,neckL:0.5,neckK:0.9,headW:0.3,headL:0.45,snoutW:0.22,snoutL:0.22,teeth:4,tooth:0.025,eye:0.045,eyeX:0.75,eyeY:0.45,ears:0.06,earRound:1,legR:0.1,tailN:6,tailL:1.8,tailR:0.2,tailDroop:-0.15,tailCurl:-0.02,neckTilt:-0.25,headTilt:0.2,noMuscle:1});
   for(const sd of[-1,1])for(let k=0;k<3;k++){const w=mk(boxGeo,FM.white,0.42,0.01,0.01,sd*0.28,-0.06-k*0.03,0.55,M.head);w.rotation.set(0,sd*0.2,sd*(0.1-k*0.12));}return M;},
 leopardcat:()=>catQ(G2.leocat,0.5),
 dove(){const M=bird({mat:G2.dove,matW:flatM(0x2a9a5a),len:0.6,hgt:0.45,bw:0.18,bh:0.2,neckL:0.15,neckR:0.07,headR:0.09,beakL:0.08,beakW:0.025,beakH:0.025,beakMat:G2.beakR,eye:0.022,legR:0.015,legMat:G2.legPk,toe:0.1,neckTilt:-0.6,headTilt:0.6});feathers(M.tail[0],FM.dark,4,0.4,0.05,0.02,0.1,0.15,0.12);return M;},
 capybara(){return buildQuad({mat:G2.capy,len:2.6,hgt:1.25,bw:0.6,bh:0.58,neckUp:0.25,neckL:0.4,neckK:1,headW:0.36,headL:0.75,snoutW:0.32,snoutL:0.42,teeth:2,tooth:0.03,eye:0.05,eyeX:0.88,eyeY:0.55,ears:0.08,earRound:1,legR:0.12,tailN:1,tailL:0.05,tailR:0.03,tailDroop:0,tailCurl:0,neckTilt:-0.1,headTilt:0.35,noMuscle:1});},
 banteng(){const M=bovine(G2.banteng,0.9,{ears:0.22});legsBelow(M,FM.white);mk(bodyGeo,FM.white,0.62,0.6,0.3,0,0.05,-2.35,M.body);for(const sd of[-1,1])hornPath(M.head,FM.horn,[[sd*0.24,0.36,-0.14],[sd*0.55,0.5,-0.22],[sd*0.66,0.82,-0.18],[sd*0.56,1.05,-0.05]],0.09,0.04);return M;},
 binturong(){const M=buildQuad({mat:G2.bint,len:2.6,hgt:1.0,bw:0.44,bh:0.46,neckUp:0.2,neckL:0.45,headW:0.3,headL:0.45,snoutW:0.16,snoutL:0.3,teeth:4,tooth:0.025,eye:0.04,eyeX:0.72,eyeY:0.35,ears:0.12,legR:0.11,tailN:8,tailL:2.8,tailR:0.24,tailDroop:-0.4,tailCurl:0.05,neckTilt:-0.2,headTilt:0.25});
   for(const sd of[-1,1]){mk(coneGeo,G2.pale,0.05,0.2,0.05,sd*0.2,0.44,0.02,M.head);for(let k=0;k<3;k++){const w=mk(boxGeo,FM.white,0.6,0.01,0.01,sd*0.32,-0.06-k*0.03,0.6,M.head);w.rotation.set(0,sd*0.25,sd*(0.1-k*0.12));}}return M;},
 siamang(){const M=reskin(BUILD.gibbon(),[[FM.white,FM.black]]);mk(sphGeo,flatM(0x8a7a78),0.2,0.2,0.18,0,-0.34,0.12,M.head);return M;},
 fishingcat:()=>catQ(G2.fishcat,0.62,{bw:0.7*0.62,tailL:2.6*0.62}),
 seakrait:()=>snake(G2.krait,0),
 adjutant(){const M=bird({mat:G2.adj,matH:G2.pink,matW:FM.dark,len:1.6,hgt:2.4,bw:0.45,bh:0.5,neckL:0.6,neckR:0.14,headR:0.18,beakL:0.9,beakW:0.14,beakH:0.14,beakMat:G2.pale,eye:0.03,legR:0.05,legMat:G2.legBk,toe:0.4,neckTilt:-0.75,headTilt:1.1});return M;},
 argus(){const M=bird({mat:G2.argus,matH:G2.headBlue,matW:G2.argus,len:1.8,hgt:1.3,bw:0.42,bh:0.46,neckL:0.5,neckR:0.1,headR:0.13,beakL:0.16,beakW:0.04,beakH:0.04,beakMat:G2.pale,eye:0.03,legR:0.035,legMat:flatM(0xc84a3a),toe:0.26});
   feathers(M.tail[0],G2.argus,2,5,0.16,0.04,-0.05,0.0,0.18);M.wings[0].scale.set(1.2,1.4,1.7);M.wings[1].scale.set(1.2,1.4,1.7);return M;},
 toucan(){const M=bird({mat:FM.black,len:1.0,hgt:0.9,bw:0.3,bh:0.34,neckL:0.25,neckR:0.12,headR:0.15,beakL:0.75,beakW:0.12,beakH:0.2,beakMat:G2.beakOr,eye:0.03,legR:0.025,legMat:G2.bluegrey,toe:0.18,neckTilt:-0.6,headTilt:0.6});
   mk(sphGeo,G2.throatY,0.14,0.17,0.12,0,-0.02,0.12,M.neck);for(const sd of[-1,1])mk(sphGeo,G2.eyeRing,0.05,0.05,0.03,sd*0.13,0.04,0.1,M.head);mk(coneGeo,G2.beakDk,0.06,0.12,0.09,0,0.0,0.15+0.72,M.head).rotation.x=Math.PI/2;
   feathers(M.tail[0],FM.black,4,0.9,0.08,0.03,-0.2,-0.1,0.18);return M;},
 gaur(){const M=bovine(G2.gaur,1.08);legsBelow(M,FM.white);mk(bodyGeo,G2.gaur,0.55,0.7,1.6,0,1.05,1.0,M.body);mk(bodyGeo,G2.pale,0.3,0.18,0.3,0,0.4,0.15,M.head);
   for(const sd of[-1,1])hornPath(M.head,G2.hornPale,[[sd*0.3,0.45,-0.2],[sd*0.78,0.58,-0.32],[sd*0.9,1.0,-0.26],[sd*0.62,1.3,-0.1]],0.13,0.05);return M;},
 goldencat(){const M=catQ(G2.gcat,0.72);for(const sd of[-1,1])mk(boxGeo,FM.white,0.03,0.12,0.25,sd*0.17,0.18,0.62*0.72,M.head);return M;},
 moonbear(){const M=reskin(BUILD.sunbear(),[[FM.chest,FM.white]]);M.g.scale.setScalar(1.12);return M;},
 dugong:()=>dolph(G2.dugong,[[-2.8,0.2,0.18,0],[-1.8,0.6,0.55,0],[-0.2,1.0,0.9,0],[1.2,0.9,0.85,0],[2.1,0.62,0.6,-0.05],[2.6,0.48,0.48,-0.15],[2.85,0.35,0.32,-0.22]],{noLeap:1,fluke:1.4,flip:0.6,eye:0.7,jawY:1.6,jawW:2.2,jawL:0.5}),
 manta(){const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();g.add(body);mk(bodyGeo,G2.mantaTop,1.7,0.45,2.0,0,0.05,0,body);mk(bodyGeo,G2.mantaBot,1.6,0.38,1.9,0,-0.06,0,body);
   const wings=[];for(const sd of[-1,1]){const w=new THREE.Group();w.position.set(sd*1.3,0,0.2);body.add(w);const a=mk(coneGeo,G2.mantaTop,0.22,4.2,2.1,sd*2.1,0.02,-0.35,w);a.rotation.set(0,sd*0.35,-sd*Math.PI/2);const b=mk(coneGeo,G2.mantaBot,0.16,4.0,2.0,sd*2.0,-0.05,-0.35,w);b.rotation.set(0,sd*0.35,-sd*Math.PI/2);wings.push(w);
     const cf=mk(bodyGeo,G2.mantaTop,0.18,0.12,0.7,sd*0.95,0,2.2,body);cf.rotation.x=0.4;mk(sphGeo,eyeMat,0.1,0.1,0.1,sd*1.05,0.15,1.6,body);}
   const tail=new THREE.Group();tail.position.z=-2;body.add(tail);mk(cylGeo,G2.mantaTop,0.06,3,0.06,0,0,-1.5,tail).rotation.x=Math.PI/2;const jaw=new THREE.Group();jaw.position.set(0,-0.1,2.1);body.add(jaw);mk(bodyGeo,mouthMat,0.8,0.1,0.15,0,0,0,jaw);
   return{g,body,tail,jaw,fish:true,manta:wings};},
 anteater(){const M=buildQuad({mat:G2.ant,len:3.6,hgt:1.7,bw:0.6,bh:0.75,neckUp:0.15,neckL:0.8,neckK:0.75,headW:0.24,headL:0.5,snoutW:0.11,snoutL:1.8,teeth:0,tooth:0.02,eye:0.035,eyeX:0.8,eyeY:0.4,ears:0.08,earRound:1,legR:0.17,tailN:6,tailL:3,tailR:0.5,tailDroop:0.05,tailCurl:-0.02,neckTilt:0.15,headTilt:0.25,noNose:1});
   for(const t of M.tail)for(const c of t.children)if(c.isMesh)c.scale.x*=0.35;return M;},
 okapi(){const M=deer(G2.okapi,0.92,{matL:G2.okapiLeg,neckL:1.8,ears:0.36,tilt:-0.08,headW:0.34,snoutW:0.22});mk(bodyGeo,G2.face,0.22,0.18,0.36,0,-0.04,0.62,M.head);for(const sd of[-1,1]){rod3(M.head,G2.ossi,sd*0.12,0.25,0.0,sd*0.16,0.55,-0.08,0.05);mk(sphGeo,FM.dark,0.05,0.05,0.05,sd*0.16,0.56,-0.08,M.head);}return M;},
 pheagle(){const M=bird({mat:G2.eagle,matH:G2.eagle,len:1.6,hgt:1.6,bw:0.5,bh:0.55,neckL:0.35,neckR:0.17,headR:0.22,beakL:0.35,beakW:0.12,beakH:0.22,beakMat:G2.bluegrey,eye:0.045,legR:0.05,legMat:G2.yellow,toe:0.32,neckTilt:-0.55,headTilt:0.55});
   mk(sphGeo,FM.white,0.4,0.46,0.3,0,-0.1,0.52,M.body);const tip=mk(coneGeo,G2.beakDk,0.06,0.16,0.08,0,-0.08,0.22+0.36,M.head);tip.rotation.x=Math.PI*0.9;for(let k=0;k<12;k++){const a=(k/11-0.5)*2.4,c=mk(coneGeo,G2.pale,0.04,0.36,0.04,Math.sin(a)*0.12,0.16,-0.05,M.head);c.rotation.set(-1.15,0,a*0.6);}
   feathers(M.tail[0],G2.eagle,5,0.9,0.12,0.04,-0.25,-0.1,0.4);return M;},
 jaguar:()=>catQ(G2.jaguar,1.12,{bw:0.74*1.12,bh:0.76*1.12,headW:0.68*1.12,legR:0.31*1.12,tailL:3.2*1.12}),
 gorilla(){const M=ape(G2.gorilla,FM.faceDark,1.15,{matL:G2.gorL,matH:G2.gorL});mk(bodyGeo,G2.gorilla,0.25,0.22,0.35,0,0.5,0.1,M.head);mk(bodyGeo,FM.faceDark,0.4,0.12,0.12,0,0.22,0.5,M.head);return M;},
 hippo(){const M=buildQuad({mat:G2.hippo,len:5.2,hgt:2.0,bw:1.25,bh:1.15,neckUp:0,neckL:0.6,neckK:1.1,headW:0.8,headL:1.0,snoutW:0.78,snoutL:1.1,teeth:6,tooth:0.1,eye:0.07,eyeX:0.7,eyeY:0.85,ears:0.12,earRound:1,legR:0.32,tailN:2,tailL:0.7,tailR:0.1,tailDroop:-0.8,tailCurl:0,neckTilt:0.05,headTilt:0.1,pad:1,noNose:1});
   const H=M.head,s0=1.0*0.6+1.1*0.4;for(const sd of[-1,1]){mk(sphGeo,G2.hippo,0.15,0.13,0.15,sd*0.52,0.72,0.42,H);mk(sphGeo,noseMat,0.07,0.04,0.09,sd*0.25,0.4,s0+0.55,H);}mk(bodyGeo,G2.hippo,0.82,0.48,0.62,0,-0.05,s0+0.32,H);return M;},
 whaleshark:()=>shark2(G2.wshark,{rings:[[-4.2,0.24,0.32,0],[-3,0.7,0.8,0],[-1,1.3,1.2,0],[1.2,1.45,1.1,0],[2.9,1.4,0.85,-0.04],[4.0,1.25,0.55,-0.06],[4.4,1.0,0.35,-0.06]],filter:1,gx:1.35,gill:1.3,ridges:1,eyeZ:3.7,pec:1.2}),
 orca:()=>dolph(G2.orca,[[-4.2,0.22,0.28,0],[-3,0.6,0.75,0],[-1,1.2,1.35,0],[1,1.3,1.4,0.02],[2.6,1.0,1.05,0.05],[3.4,0.6,0.62,0],[3.75,0.2,0.2,-0.05]],{dorsal:2.8,dW:1.4,dLean:0.15,flip:1.4,flipW:1.8,fluke:1.4,eye:1.2,jawY:2,jawW:3.5,jawL:1.1}),
 anaconda:()=>reskin(BUILD.python(),[[FM.python,G2.anaconda]]),
 harpy(){const M=bird({mat:G2.harpy,matH:G2.bluegrey,len:1.6,hgt:1.6,bw:0.5,bh:0.55,neckL:0.35,neckR:0.17,headR:0.22,beakL:0.3,beakW:0.11,beakH:0.2,beakMat:G2.beakDk,eye:0.045,legR:0.07,legMat:G2.yellow,toe:0.42,neckTilt:-0.55,headTilt:0.55});
   mk(sphGeo,FM.white,0.42,0.4,0.28,0,-0.2,0.52,M.body);mk(sphGeo,FM.dark,0.44,0.12,0.3,0,0.18,0.5,M.body);for(const sd of[-1,1]){const c=mk(coneGeo,FM.dark,0.05,0.4,0.05,sd*0.1,0.2,-0.12,M.head);c.rotation.set(-1.1,0,sd*0.3);}
   feathers(M.tail[0],G2.harpy,5,0.9,0.12,0.04,-0.25,-0.1,0.4);return M;},
 saola(){const M=deer(G2.saola,0.72,{ears:0.22});for(const sd of[-1,1]){rod3(M.head,FM.horn,sd*0.1,0.25,-0.05,sd*0.2,0.85,-1.45,0.06,coneGeo);mk(bodyGeo,FM.white,0.07,0.06,0.16,sd*0.16,0.05,0.62,M.head);}mk(bodyGeo,FM.white,0.07,0.06,0.1,0,-0.06,0.9,M.head);return M;},
 babirusa(){const M=buildQuad({mat:G2.babi,len:3.6,hgt:1.9,bw:0.7,bh:0.82,neckUp:0.05,neckL:0.5,headW:0.52,headL:1.1,snoutW:0.3,snoutL:0.85,teeth:4,tooth:0.04,eye:0.06,eyeX:0.68,eyeY:0.4,ears:0.2,legR:0.17,tailN:3,tailL:1,tailR:0.06,tailDroop:-0.9,tailCurl:0.1,neckTilt:0.15,headTilt:0.2,hoof:1});
   mk(cylGeo,flatM(0x8a6a62),0.23,0.1,0.23,0,-0.06,1.1*0.6+0.85*0.4+0.6,M.head).rotation.x=Math.PI/2;
   for(const sd of[-1,1]){hornPath(M.head,G2.ivory,[[sd*0.16,0.15,1.35],[sd*0.2,0.6,1.25],[sd*0.18,0.88,0.8],[sd*0.14,0.7,0.4]],0.035,0.025);hornPath(M.head,G2.ivory,[[sd*0.22,-0.3,1.5],[sd*0.3,0.15,1.55],[sd*0.28,0.4,1.35]],0.035,0.022);}return M;},
 wtiger(){const M=reskin(BUILD.tiger(),[[AMAT.tiger,G2.wtiger],[legMat(AMAT.tiger),legMat(G2.wtiger)]]);for(const sd of[-1,1])mk(sphGeo,flatM(0x4aa8e8),0.12,0.12,0.06,sd*0.74*0.6,0.74*0.32,1.3*0.45+0.05,M.head);return M;},
 gtiger:()=>reskin(BUILD.tiger(),[[AMAT.tiger,G2.gtiger],[legMat(AMAT.tiger),legMat(G2.gtiger)]]),
 acroc:()=>croc2(G2.acroc,0),
 wele:()=>reskin(BUILD.elephant(),[[FM.elephant,G2.wele],[legMat(FM.elephant),legMat(G2.wele)],[FM.dark,G2.pale]]),
 snowleo:()=>catQ(G2.snowleo,0.98,{tailR:0.26,tailL:4.8,tailDroop:-0.3,bw:0.68,legR:0.29}),
 gsnub(){const M=monkey(G2.gsnub,G2.blueface,1.2,{tailL:2.6});for(const sd of[-1,1])mk(sphGeo,G2.gsnub,0.12,0.2,0.18,sd*0.22,0.08,0.18,M.head);return M;},
 pinkdol:()=>dolph(G2.pink,[[-3.2,0.15,0.2,0],[-2.2,0.4,0.48,0],[-0.6,0.78,0.86,0],[0.9,0.8,0.86,0.02],[1.9,0.66,0.78,0.14],[2.5,0.52,0.62,0.12],[2.8,0.16,0.18,-0.1],[4.0,0.1,0.1,-0.12],[4.3,0.05,0.05,-0.12]],{dorsal:0.5,dW:2,noLeap:1,flip:1.2,flipW:1.3,eye:0.6}),
 wpea:peaW,
 megalodon:()=>shark2(G2.mega,{teeth:1.8,dorsal:1.15}),
 spiritbear(){const M=reskin(BUILD.sunbear(),[[FM.black,G2.spirit],[legMat(FM.black),legMat(G2.spirit)],[FM.chest,G2.spirit],[FM.muzzle,G2.pale]]);M.g.scale.setScalar(1.2);return M;},
 apython:()=>reskin(BUILD.python(),[[FM.python,G2.apy]]),
 giganto(){const M=reskin(BUILD.orangutan(),[[FM.orangutan,G2.giganto],[legMat(FM.orangutan),legMat(G2.giganto)]]);return M;},
 mammoth(){const M=reskin(BUILD.elephant(),[[FM.elephant,G2.mammoth],[legMat(FM.elephant),legMat(G2.mammoth)]]);const H=M.head;mk(bodyGeo,G2.mammoth,0.85,0.75,0.85,0,0.95,0.1,H);mk(bodyGeo,G2.mammoth,1.1,1.0,1.6,0,1.2,1.6,M.body);
   for(const f of M.flap)f.scale.setScalar(0.45);for(const sd of[-1,1])hornPath(H,FM.ivory,[[sd*0.38,-0.45,1.05],[sd*0.75,-1.3,1.8],[sd*0.95,-1.5,2.8],[sd*0.6,-0.9,3.4],[sd*0.2,-0.4,3.1]],0.16,0.08);
   for(let k=0;k<26;k++){const a=(k/25)*Math.PI*2,c=mk(coneGeo,G2.mammoth,0.28,1.4,0.2,Math.cos(a)*1.45,-1.35,Math.sin(a)*2.6,M.body);c.rotation.x=Math.PI;}return M;},
 smilodon(){const M=catQ(G2.smil,1.18,{tailN:2,tailL:0.9,tailR:0.16,armK:1.3,bw:0.8*1.18,bh:0.82*1.18,legR:0.32*1.18});const H=M.head,k=1.18;for(const sd of[-1,1]){const t=mk(coneGeo,toothMat,0.06,0.9,0.05,sd*0.16*k,-0.62*k,0.95*k,H);t.rotation.set(Math.PI-0.25,0,0);}return M;},
 titanoboa:()=>reskin(BUILD.python(),[[FM.python,G2.titan]]),
 sarco:()=>croc2(G2.sarco,1),
 megath(){const M=buildQuad({mat:G2.megath,len:5,hgt:3.6,tilt:-0.4,armK:1.2,bw:1.3,bh:1.4,neckUp:0.3,neckL:0.8,headW:0.55,headL:0.8,snoutW:0.32,snoutL:0.5,teeth:0,tooth:0.03,eye:0.06,eyeX:0.7,eyeY:0.4,ears:0.1,earRound:1,legR:0.45,tailN:5,tailL:3,tailR:0.55,tailDroop:-0.35,tailCurl:0,neckTilt:0.2,headTilt:0.4,noNose:1});
   for(const l of M.legs)if(l.sz>0){const lo=l.knee.children[0].scale.y;for(let j=-1;j<=1;j++){const c=mk(coneGeo,G2.hornPale,0.1,1.0,0.1,j*0.3,-lo+0.2,0.5,l.knee);c.rotation.x=2.2;}}return M;},
 glypto(){const M=buildQuad({mat:G2.glskin,len:4,hgt:1.6,bw:1.1,bh:0.9,neckUp:0,neckL:0.3,headW:0.45,headL:0.6,snoutW:0.35,snoutL:0.3,teeth:0,tooth:0.03,eye:0.05,eyeX:0.7,eyeY:0.4,ears:0.08,earRound:1,legR:0.3,tailN:5,tailL:2.6,tailR:0.4,tailDroop:-0.1,tailCurl:0.02,neckTilt:0.2,headTilt:0.15,pad:1,noNose:1,noMuscle:1});
   mk(bodyGeo,G2.glshell,1.75,1.45,2.4,0,0.35,0,M.body);mk(bodyGeo,G2.glshell,0.4,0.15,0.4,0,0.4,0.15,M.head);for(const t of M.tail)for(const c of t.children)if(c.isMesh)c.material=G2.glshell;
   const end=M.tail[M.tail.length-1];mk(sphGeo,G2.glshell,0.4,0.4,0.5,0,0,-0.6,end);for(let k=0;k<6;k++){const a=k*1.047,c=mk(coneGeo,G2.hornPale,0.08,0.35,0.08,Math.cos(a)*0.35,Math.sin(a)*0.35,-0.6,end);c.rotation.set(0,0,a-Math.PI/2);}return M;},
 woolly(){const M=reskin(BUILD.rhino(),[[FM.rhino,G2.woolly],[legMat(FM.rhino),legMat(G2.woolly)]]);const s0=1.25*0.6+0.8*0.4;hornPath(M.head,FM.horn,[[0,0.15,s0+0.3],[0,0.9,s0+0.9],[0,1.5,s0+1.1],[0,1.9,s0+0.9]],0.22,0.06);mk(bodyGeo,G2.woolly,1.0,0.8,1.2,0,1.0,1.4,M.body);
   for(let k=0;k<22;k++){const a=(k/21)*Math.PI*2,c=mk(coneGeo,G2.woolly,0.25,1.1,0.18,Math.cos(a)*1.15,-1.1,Math.sin(a)*2.2,M.body);c.rotation.x=Math.PI;}return M;},
 trex(){const M=biped({mat:G2.trex,len:5.2,hgt:5.0,bw:1.15,bh:1.45,neckUp:0.35,neckL:1.3,neckK:1.0,headW:1.15,headL:2.6,snoutW:0.88,snoutL:1.5,teeth:18,tooth:0.11,eye:0.1,eyeX:0.75,eyeY:0.55,ears:0,legR:0.6,tailN:9,tailL:9,tailR:0.85,tailDroop:0.05,tailCurl:-0.01,neckTilt:-0.3,headTilt:0.25,noNose:1,armR:0.14,armL:0.9});
   for(const sd of[-1,1])mk(bodyGeo,G2.trex,0.16,0.1,0.3,sd*0.55,0.62,0.95,M.head);return M;},
 spino(){const M=biped({mat:G2.spino,len:7,hgt:4.0,bw:1.0,bh:1.2,neckUp:0.25,neckL:1.8,neckK:0.75,headW:0.55,headL:1.4,snoutW:0.36,snoutL:2.6,teeth:20,tooth:0.08,eye:0.08,eyeX:0.85,eyeY:0.5,ears:0,legR:0.5,tailN:9,tailL:9,tailR:0.7,tailDroop:0.0,tailCurl:0,neckTilt:-0.4,headTilt:0.35,noNose:1,armR:0.18,armL:1.4});
   const s=new THREE.Mesh(fanGeo,G2.sail);s.rotation.y=Math.PI/2;s.position.set(0,1.0,-0.6);s.scale.set(3.9,3.2,1);s.castShadow=true;M.body.add(s);return M;},
 trice(){const M=buildQuad({mat:G2.trice,len:6,hgt:2.6,bw:1.2,bh:1.2,neckUp:0,neckL:0.7,neckK:1,headW:0.8,headL:1.8,snoutW:0.5,snoutL:1.0,teeth:0,tooth:0.03,eye:0.08,eyeX:0.8,eyeY:0.45,ears:0,legR:0.42,tailN:6,tailL:4,tailR:0.5,tailDroop:-0.1,tailCurl:0.01,neckTilt:0.12,headTilt:0.2,pad:1,noNose:1});
   const H=M.head;const f=mk(sphGeo,G2.frill,1.75,1.55,0.14,0,0.95,-0.45,H);f.rotation.x=-0.55;for(let k=0;k<9;k++){const a=-0.6+k*0.15*Math.PI/1.4,c=mk(coneGeo,G2.hornPale,0.1,0.35,0.06,Math.cos(a+1.57)*1.6,0.95+Math.sin(a+1.57)*1.45,-0.62,H);c.rotation.set(-0.55,0,a);}
   for(const sd of[-1,1])rod3(H,G2.hornPale,sd*0.38,0.55,0.55,sd*0.6,1.7,2.0,0.16,coneGeo);rod3(H,G2.hornPale,0,0.25,1.8*0.6+1.0*0.4+0.25,0,0.85,1.8*0.6+1.0*0.4+0.45,0.13,coneGeo);
   const bk=mk(coneGeo,G2.beakDk,0.28,0.5,0.22,0,-0.15,1.8*0.6+1.0*0.4+0.72,H);bk.rotation.x=Math.PI/2+0.3;return M;},
 brachio(){const M=buildQuad({mat:G2.brachio,len:7,hgt:5.2,tilt:-0.25,bw:1.4,bh:1.5,neckUp:0.5,neckL:9,neckK:0.5,headW:0.5,headL:0.9,snoutW:0.32,snoutL:0.5,teeth:0,tooth:0.03,eye:0.07,eyeX:0.8,eyeY:0.5,ears:0,legR:0.6,tailN:8,tailL:8,tailR:0.6,tailDroop:-0.15,tailCurl:0.01,neckTilt:-1.0,headTilt:0.95,pad:1,noNose:1,noMuscle:1});
   mk(bodyGeo,G2.brachio,0.3,0.3,0.4,0,0.5,0.2,M.head);return M;},
 mosa(){const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();g.add(body);const m=G2.mosa;
   loft([[-4.5,0.25,0.3,0],[-3,0.6,0.7,0],[-1,1.0,1.1,0],[1.2,1.05,1.12,0],[2.6,0.8,0.8,0.04],[3.4,0.56,0.48,0.02],[4.6,0.4,0.3,-0.02],[5.3,0.2,0.16,-0.05]],m,body,20);
   for(const p of[[1,1.6],[1,-1.4]])for(const sd of[-1,1]){const f=mk(bodyGeo,m,1.1,0.1,0.42,sd*1.5,-0.5,p[1],body);f.rotation.set(0,sd*0.5,sd*0.35);}
   for(const sd of[-1,1])mk(sphGeo,eyeMat,0.1,0.1,0.1,sd*0.5,0.25,3.6,body);
   const tail=new THREE.Group();tail.position.z=-4;body.add(tail);mk(bodyGeo,m,0.3,0.45,1.6,0,0,-1.2,tail);const c1=mk(coneGeo,m,0.1,1.3,0.7,0,0.4,-2.5,tail);c1.rotation.x=-1.2;const c2=mk(coneGeo,m,0.12,2.2,0.8,0,-0.9,-2.6,tail);c2.rotation.x=Math.PI+0.9;
   const jaw=new THREE.Group();jaw.position.set(0,-0.3,3.2);body.add(jaw);mk(bodyGeo,m,0.4,0.14,1.1,0,0,1.0,jaw);for(let i=0;i<10;i++){const z=3.4+i*0.2,sd=i%2?1:-1;const t1=mk(coneGeo,toothMat,0.05,0.2,0.05,sd*0.3*(1-i/14),-0.2,z,body);t1.rotation.x=Math.PI;mk(coneGeo,toothMat,0.05,0.18,0.05,sd*0.28*(1-i/14),0.12,z-3.2+0.2,jaw);}
   return{g,body,tail,jaw,fish:true};},
 argen(){return buildQuad({mat:G2.argen,len:11,hgt:6,bw:2.1,bh:2.2,neckUp:0.3,neckL:12,neckK:0.5,headW:0.6,headL:1.1,snoutW:0.4,snoutL:0.6,teeth:0,tooth:0.03,eye:0.08,eyeX:0.8,eyeY:0.5,ears:0,legR:0.95,tailN:10,tailL:15,tailR:0.9,tailDroop:-0.05,tailCurl:0.005,neckTilt:-0.45,headTilt:0.4,pad:1,noNose:1,noMuscle:1});},
 quetz(){const M=buildQuad({mat:G2.quetz,len:2.6,hgt:3.6,tilt:-0.55,armK:0.95,bw:0.55,bh:0.6,neckUp:0.4,neckL:3.2,neckK:0.4,headW:0.35,headL:1.0,snoutW:0.14,snoutL:2.6,teeth:0,tooth:0.02,eye:0.07,eyeX:0.8,eyeY:0.5,ears:0,legR:0.14,tailN:2,tailL:0.5,tailR:0.08,tailDroop:0,tailCurl:0,neckTilt:-0.75,headTilt:1.05,noNose:1,noMuscle:1});
   const c=mk(coneGeo,G2.crest,0.08,1.4,0.5,0,0.5,-0.4,M.head);c.rotation.x=-1.0;for(const l of M.legs)if(l.sz>0){const lo=l.knee.children[0].scale.y;mk(bodyGeo,G2.memb,0.05,lo*0.5,0.32,0,-lo*0.5,-0.25,l.knee);}return M;},
 bluewhale:()=>dolph(G2.blue,[[-7,0.2,0.25,0],[-5,0.6,0.7,0],[-2,1.3,1.35,0],[2,1.45,1.45,0],[4.5,1.3,1.15,-0.05],[6,0.95,0.6,-0.1],[6.7,0.45,0.25,-0.12]],{dorsal:0.45,dW:1.2,dZ:-4.2,noLeap:1,flip:1.6,flipW:0.7,flipZ:3,fluke:2.1,eye:1.3,eyeZ:4.6,jawY:2.6,jawW:4,jawL:2.6})
});
BUILD.hammerhead=()=>shark2(AMAT.shark,{hammer:1,dorsal:1.35});
// ---------- behaviour, stats and tiers ----------
const DMG=[12,18,26,36,48,60,72,85];
const BEH={shy:{shy:1,sense:26,walk:3,run:15},calm:{sense:0,walk:3,run:13,range:7,wind:0.6,strike:0.4,lunge:18,hitR:4.4,leash:200},
  def:{sense:13,walk:3,run:13,range:6,wind:0.5,strike:0.35,lunge:20,hitR:3.8,leash:120},hunt:{sense:62,walk:4.5,run:22,range:12,wind:0.55,strike:0.4,lunge:36,hitR:4.2,leash:300},
  charge:{charge:1,sense:24,walk:3.5,run:19,range:22,wind:0.9,strike:1,lunge:34,hitR:4.6,rec:1.5,leash:220},snake:{sense:24,walk:2,run:6,range:9,wind:0.5,strike:0.25,lunge:0,hitR:9.5,rec:1.4,leash:80},
  croc:{croc:1,sense:58,walk:3,run:9,swim:21,range:9,wind:0.35,strike:0.32,lunge:36,hitR:4.6,rec:1.5,leash:170},seashy:{shy:1,sea:1,aq:1,sense:0,walk:9,run:22},
  seahunt:{sea:1,aq:1,sense:90,walk:8,run:23,range:13,wind:0.45,strike:0.5,lunge:40,hitR:4.8,rec:1.8,leash:420},river:{shy:1,river:1,aq:1,sense:0,walk:6,run:14}};
const ATIER={boar:0,mousedeer:0,junglefowl:0,macaque:0,sambar:0,porcupine:0,cobra:1,komodo:1,buffalo:1,pangolin:1,proboscis:1,gibbon:1,dhole:1,peafowl:1,python:1,turtle:1,hornbill:1,
  croc:2,tiger:2,tapir:2,sunbear:2,orangutan:2,leopard:2,clouded:2,cassowary:2,dolphin:2,shark:3,elephant:3,rhino:3,panther:3};
for(const k in SPEC)SPEC[k].tier=ATIER[k];SPEC.croc.croc=1;SPEC.komodo.lizard=1;
for(const k of NEWA){const r=ROSTER[k],b=BEH[r[4]],sc=r[6],nm=r[0],vow=/^[AEIOU]/.test(nm)?'An ':'A ';
  const o=Object.assign({name:nm,a:vow+nm.toLowerCase(),verb:'attacked you',gap:150,sense:30,walk:3,run:12,range:8,wind:0.6,strike:0.35,lunge:20,hitR:3.5,dmg:DMG[r[2]],rec:1.2,leash:200,phk:r[12]},b);
  o.tier=r[2];o.sc=sc;o.hitR=(o.hitR||3.5)*Math.max(1,Math.sqrt(sc))*(r[9]>5?1.5:1);o.range=o.range*Math.max(1,Math.sqrt(sc));o.bio=Array.isArray(r[5])?r[5]:[];if(r[9]>4)o.lunge*=1.2;
  if(k==='monitor')o.lizard=1;if(k==='spino')o.water=1;if(k==='pinkdol')o.depth=1.4;if(o.sea)o.depth=Math.max(1.7,sc*1.1);
  if(r[4]==='shy'&&r[2]>=2)o.run*=1.15;SPEC[k]=o;FAUNA[k]=[r[7],r[8],r[9],r[10],r[11]];}
// ---------- tiers follow strength: weakest animals are Common, the strongest are Singularity ----------
const POWER=[
 ['dove','gecko','squirrel','junglefowl','loris','toucan','mousedeer','toad','egret','boxturtle','gsquirrel','civet','macaque','pigtail','argus','peafowl','wpea','hornbill','heron','leopardcat','otter','muntjac'],
 ['adjutant','gibbon','siamang','proboscis','gsnub','turtle','pangolin','porcupine','capybara','binturong','chital','fishingcat','seakrait','monitor','cobra','sambar','saola','dugong','okapi','pheagle'],
 ['manta','pinkdol','tapir','dolphin','boar','babirusa','goldencat','harpy','python','apython','dhole','clouded','cassowary','sunbear','anteater','komodo','banteng'],
 ['leopard','spiritbear','moonbear','orangutan','snowleo','buffalo','gaur','panther','jaguar','anaconda','croc','acroc','hammerhead','shark'],
 ['tiger','wtiger','gtiger','gorilla','hippo','rhino','orca','elephant','wele','whaleshark','smilodon'],
 ['quetz','glypto','megath','woolly','mammoth','giganto','titanoboa','sarco'],
 ['megalodon','trice','spino','trex','mosa'],
 ['brachio','argen','bluewhale']];
// ---------- 58 more species: close relatives of the animals above, on the same rigs with their own size and colouring ----------
// [key, built on, name, scientific name, tier, tint, size, fact]
const VARS=[
 ['emdove','dove','Zebra Dove','Geopelia striata',0,0xd8c8b0,0.85,'A small, gentle dove with fine barring. Its soft cooing is a favourite in song contests.'],
 ['flygecko','gecko',"Kuhl's Flying Gecko",'Gekko kuhli',0,0xb09a78,0.9,'Flaps of skin along its body let it glide from tree to tree.'],
 ['redsq','gsquirrel','Red Giant Flying Squirrel','Petaurista petaurista',0,0xd0683a,1.05,'Glides up to 75 metres between trees at night on a furry membrane.'],
 ['hornfrog','toad','Malayan Horned Frog','Pelobatrachus nasutus',0,0xb88a5a,1.1,'Horn-like points over its eyes make it look exactly like a dead leaf.'],
 ['cattleegret','egret','Cattle Egret','Bubulcus ibis',0,0xffe2b0,0.85,'Follows buffalo around to snap up the insects they disturb.'],
 ['palmcivet','civet','Masked Palm Civet','Paguma larvata',0,0xb8a890,1.05,'A fruit-loving climber with a white stripe down its face.'],
 ['langur','macaque','Dusky Langur','Trachypithecus obscurus',0,0x7a7a86,1.1,'White rings round its eyes make it look as if it wears glasses. Its babies are bright orange.'],
 ['silverph','argus','Silver Pheasant','Lophura nycthemera',0,0xe8ecf0,0.9,'The male is silver-white with a long tail and a bright red face.'],
 ['greenpea','peafowl','Green Peafowl','Pavo muticus',0,0x8ad06a,1.05,'Rarer than the blue peafowl, and both sexes are coloured green.'],
 ['rhinohorn','hornbill','Rhinoceros Hornbill','Buceros rhinoceros',0,0xffb060,1.1,'A huge hornbill with an upturned orange casque on its bill.'],
 ['purpleheron','heron','Purple Heron','Ardea purpurea',0,0xa87a9a,0.95,'A shy heron that hides in tall reeds with its neck stretched up.'],
 ['smallotter','otter','Asian Small-clawed Otter','Aonyx cinereus',0,0xc8a888,0.8,'The smallest otter in the world. It feels for crabs with nimble fingers.'],
 ['hogdeer','muntjac','Hog Deer','Axis porcinus',0,0xb89a70,1.12,'Runs through grass with its head held low, like a pig.'],
 ['stork','adjutant','Painted Stork','Mycteria leucocephala',1,0xffd0d8,0.9,'Pink tertial feathers look like a splash of paint on its back.'],
 ['whitegibbon','gibbon','White-handed Gibbon','Hylobates lar',1,0xe8d8b8,1,'Swings through the canopy at up to 55 km/h and sings duets at dawn.'],
 ['douc','proboscis','Red-shanked Douc','Pygathrix nemaeus',1,0xc86a4a,0.95,'Often called the most colourful monkey, with maroon legs like stockings.'],
 ['hawksbill','turtle','Hawksbill Turtle','Eretmochelys imbricata',1,0xd0a060,0.9,'A sea turtle with a beak like a hawk. It eats sponges that are toxic to other animals.'],
 ['crestporc','porcupine','Crested Porcupine','Hystrix cristata',1,0xd8d0c0,1.15,'Rattles hollow tail quills as a warning before it charges backwards.'],
 ['junglecat','fishingcat','Jungle Cat','Felis chaus',1,0xd8b080,0.95,'A long-legged wild cat of reedbeds and swamps.'],
 ['marbled','clouded','Marbled Cat','Pardofelis marmorata',1,0xd8b890,0.55,'A small tree cat with a very long, thick tail for balance.'],
 ['jackal','dhole','Golden Jackal','Canis aureus',1,0xd8c088,0.85,'Hunts in pairs and howls together at dusk.'],
 ['watermon','monitor','Asian Water Monitor','Varanus salvator',1,0x6a7a8a,1.25,'The second-heaviest lizard on Earth, and a strong swimmer.'],
 ['rusa','sambar','Javan Rusa','Rusa timorensis',1,0xc8a078,0.9,'A deer of open grassland with a rough grey-brown coat.'],
 ['manatee','dugong','West Indian Manatee','Trichechus manatus',1,0x9a9a90,1.1,'A slow grazer of sea grass. Its closest land relative is the elephant.'],
 ['serpeagle','pheagle','Crested Serpent Eagle','Spilornis cheela',1,0x8a6a4a,0.8,'Sits and waits above the forest, then drops onto snakes.'],
 ['reefmanta','manta','Reef Manta Ray','Mobula alfredi',2,0x6a8ab0,0.8,'Each one has its own pattern of spots on its belly, like a fingerprint.'],
 ['spinner','dolphin','Spinner Dolphin','Stenella longirostris',2,0x8aa0b8,0.85,'Leaps and spins up to seven times in one jump.'],
 ['bearded','boar','Bornean Bearded Pig','Sus barbatus',2,0xc8b8a0,1.1,'Wears a bushy beard of bristles and migrates in herds to follow falling fruit.'],
 ['kingcobra','cobra','King Cobra','Ophiophagus hannah',2,0x9a8a4a,1.5,"The world's longest venomous snake. It eats other snakes."],
 ['emu','cassowary','Emu','Dromaius novaehollandiae',2,[2.6,2.1,1.6],0.95,'The second-tallest bird. It can sprint at 50 km/h.'],
 ['bloodpy','python','Blood Python','Python brongersmai',2,0xc85a3a,0.9,'A short, very thick python the colour of rust.'],
 ['slothbear','sunbear','Sloth Bear','Melursus ursinus',2,0x4a4040,1.25,'Sucks termites up through a gap in its front teeth, loudly.'],
 ['kouprey','banteng','Kouprey','Bos sauveli',2,0x6a6260,1.05,'A wild forest ox with frayed horn tips. Not seen for certain since 1969.'],
 ['amurleo','leopard','Amur Leopard','Panthera pardus orientalis',3,0xf0e0c0,1.1,'The rarest big cat. Only around a hundred remain in the wild.'],
 ['cougar','goldencat','Cougar','Puma concolor',3,0xd8b088,1.55,'Can leap five metres straight up. It purrs but cannot roar.'],
 ['bison','gaur','American Bison','Bison bison',3,0x7a5a40,1.08,'The heaviest land animal in the Americas. It can run at 55 km/h.'],
 ['gharial','croc','Gharial','Gavialis gangeticus',3,0x8a9a6a,1.05,'A fish-eating crocodilian with a very long, thin snout.'],
 ['bullshark','shark','Bull Shark','Carcharhinus leucas',3,0xb0b0a8,0.85,'Swims far up rivers into fresh water.'],
 ['grizzly','moonbear','Grizzly Bear','Ursus arctos horribilis',4,[4.2,2.4,1.2],1.35,'A shoulder hump of muscle powers its digging and its blows.'],
 ['polar','spiritbear','Polar Bear','Ursus maritimus',4,0xffffff,1.4,'The largest land carnivore. Its skin is black under transparent fur.'],
 ['lioness','goldencat','Lion','Panthera leo',4,0xe0b870,2.1,'The only cat that lives in prides. A roar carries for eight kilometres.'],
 ['blackrhino','rhino','Black Rhino','Diceros bicornis',4,0x6a6a6a,1,'Its hooked lip grips twigs. It charges at 55 km/h.'],
 ['forestele','elephant','African Forest Elephant','Loxodonta cyclotis',4,0x9a8a78,0.92,'Smaller than its savanna cousin, with straight tusks that point down.'],
 ['tigershark','shark','Tiger Shark','Galeocerdo cuvier',4,0x8a9aa0,1.2,'Eats almost anything, including turtles, shell and all.'],
 ['greatwhite','shark','Great White Shark','Carcharodon carcharias',4,0xe0e4e8,1.5,'Senses a single drop of blood in a hundred litres of water.'],
 ['cavebear','moonbear','Cave Bear','Ursus spelaeus',5,[3,2.3,1.7],1.85,'An Ice Age bear that weighed up to a tonne and slept in caves.'],
 ['direwolf','dhole','Dire Wolf','Aenocyon dirus',5,0x9a9aa0,1.9,'A heavy Ice Age wolf with a bite built for crushing bone.'],
 ['cavelion','goldencat','Cave Lion','Panthera spelaea',5,0xd8c8a8,2.6,'Larger than any lion today. Ice Age people painted it on cave walls.'],
 ['terrorbird','cassowary','Terror Bird','Titanis walleri',5,[3.4,2,1.1],1.8,'A flightless hunter 2.5 metres tall that struck with a hooked beak.'],
 ['megalania','komodo','Megalania','Varanus priscus',5,0x7a8a5a,2.2,'A giant monitor lizard of Ice Age Australia, perhaps five metres long.'],
 ['steppe','mammoth','Steppe Mammoth','Mammuthus trogontherii',5,0xb08a60,1.15,'Taller than the woolly mammoth: four metres at the shoulder.'],
 ['allo','trex','Allosaurus','Allosaurus fragilis',6,0x8aa06a,0.8,'The top hunter of the Jurassic, swinging its skull like a hatchet.'],
 ['styraco','trice','Styracosaurus','Styracosaurus albertensis',6,0xc8905a,0.9,'A horned dinosaur with a crown of long spikes round its frill.'],
 ['deino','sarco','Deinosuchus','Deinosuchus riograndensis',6,0x6a7a5a,1.25,'A giant alligator relative that ambushed dinosaurs at the water.'],
 ['lioplo','mosa','Liopleurodon','Liopleurodon ferox',6,0x5a7a9a,1,'A Jurassic sea reptile with four flippers and jaws 1.5 metres long.'],
 ['giga','trex','Giganotosaurus','Giganotosaurus carolinii',6,0xb07a5a,1.1,'Slightly longer than T. rex, with blade-like teeth for slicing.'],
 ['diplo','argen','Diplodocus','Diplodocus carnegii',7,0xa8b890,0.85,'Its whip of a tail may have cracked faster than sound.'],
 ['finwhale','bluewhale','Fin Whale','Balaenoptera physalus',7,0x9aa8b8,0.85,'The second-largest animal ever. It cruises at 37 km/h.'],
 ['patago','argen','Patagotitan','Patagotitan mayorum',7,0xc8a888,1.1,'One of the largest land animals known: about 37 metres long.']];
{const F0={tiger:[160,120,3.6,1.4,0.5],boar:[80,40,2.7,1.4,0.6],cobra:[40,35,1.8,1.4,0.7],komodo:[120,80,3.3,1.2,0.42],croc:[200,110,4.2,1,0.32],shark:[240,160,4.5,0.95,0.34]};
  for(const v of VARS){const[k,b,nm,sci,tier,tint,m]=v,S0=SPEC[b],q=Math.sqrt(m),F=(FAUNA[b]||F0[b]).slice();
    SPEC[k]=Object.assign({},S0,{name:nm,a:(/^[AEIOU]/.test(nm)?'An ':'A ')+nm.toLowerCase(),sc:(S0.sc||1)*m,hitR:S0.hitR*Math.max(1,q),range:S0.range*Math.max(1,q)});if(SPEC[k].sea)SPEC[k].depth=Math.max(1.7,SPEC[k].sc*1.1);
    F[2]*=m;F[3]*=m>1?q:m;F[4]*=m>1?1/q:1;FAUNA[k]=F;
    const raw=BUILD[b],col=Array.isArray(tint)?new THREE.Color(tint[0],tint[1],tint[2]):new THREE.Color(tint).convertSRGBToLinear(),mm=new Map();
    BUILD[k]=()=>{const M=raw();M.g.traverse(o=>{if(!o.isMesh||!o.material||!o.material.map||!o.material.color)return;let c=mm.get(o.material);if(!c){c=o.material.clone();c.color.multiply(col);mm.set(o.material,c);}o.material=c;});return M;};
    const L=POWER[tier],at=L.indexOf(b);L.splice(at>=0?at+1:(L.length>>1),0,k);}}
// the gap between tiers is huge: a Common dies in a few hits, a Singularity shrugs off hundreds and kills in one blow
const TSTAT={},HPT=[40,110,300,800,2000,5000,12000,30000],KCT=[15,45,120,350,1000,3000,9000,30000],VALT=[30,150,600,2600,8000,24000,85000,350000],DMGT=[6,12,22,38,62,100,160,250];
const nice=v=>{const m=Math.pow(10,Math.max(0,Math.floor(Math.log10(v))-1));return Math.round(v/m)*m;};
POWER.forEach((L,t)=>L.forEach((k,i)=>{const f=L.length>1?i/(L.length-1):0.5;TSTAT[k]={tier:t,hp:Math.round(HPT[t]*(0.75+0.5*f)),coin:nice(KCT[t]*(0.8+0.4*f)),val:nice(VALT[t]*(0.8+0.4*f))};
  const S=SPEC[k];S.tier=t;S.dmg=Math.round(DMGT[t]*(0.85+0.3*f));}));
for(const k in BUILD){if(k[0]==='_')continue;const f=BUILD[k];BUILD[k]=()=>bake(f());}
