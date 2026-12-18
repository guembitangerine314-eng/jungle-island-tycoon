/* =====================================================================
   more animals: 24 extra species built from the same rigs (quadruped, bird, snake, fish)
   ===================================================================== */
const QF=mulberry32(60606);
function furTex(S,seed,back,bel,strand,draw){const t=canvasTex(S,S,(u,v,c)=>{const bw=bel?belly(u,0.2,0.08):0,n=tfbm(u,v,8,8,seed,3)-0.5;for(let k=0;k<3;k++)c[k]=Math.min(255,lerp(back[k]*(1+n*0.5),bel?bel[k]:0,bw));},
  (c,S2)=>{if(strand)for(let k=0;k<S2*S2/26;k++){const x=QF()*S2,y=QF()*S2,l=(5+QF()*9)*strand,g=QF()<0.3?1.5:0.55;if(bel&&Math.abs(x/S2-0.25)<0.15)continue;
      c.strokeStyle='rgba('+Math.min(255,back[0]*g|0)+','+Math.min(255,back[1]*g|0)+','+Math.min(255,back[2]*g|0)+',0.55)';c.lineWidth=0.8+QF()*0.8;c.beginPath();c.moveTo(x,y);c.lineTo(x+(QF()-0.5)*3,y+l);c.stroke();}
    if(draw)draw(c,S2);},false,{bel,back,seed});t.encoding=THREE.sRGBEncoding;return t;}
function skin(tex,bump,shin,spec,tint){return new THREE.MeshPhongMaterial({map:tex,bumpMap:tex,bumpScale:bump,shininess:shin,specular:spec||0x222222,color:tint===undefined?0xffffff:LC(tint)});}
const flatM=hex=>new THREE.MeshLambertMaterial({color:LC(hex)});
const offBelly=x=>Math.abs(x-0.25)>0.13;
function rosettes(c,S,n,ring,fill){for(let k=0;k<n;k++){const x=QF()*S,y=QF()*S,r=6+QF()*3.5,a=[QF()*6,QF()*6,QF()*6,QF()*6];if(!offBelly(x/S))continue;
    wrapAt(c,S,x,y,20,()=>{c.fillStyle=fill;c.beginPath();c.arc(0,0,r*0.6,0,7);c.fill();c.strokeStyle=ring;c.lineWidth=3;for(let i=0;i<3;i++){c.beginPath();c.arc(0,0,r,a[i]+i*2.1,a[i]+i*2.1+1.3);c.stroke();}});}}
const FM={};
FM.black=skin(furTex(128,301,[30,27,26],null,1),0.07,10,0x1a1a1a);
FM.leopard=skin(furTex(256,311,[216,160,84],[244,238,226],0,(c,S)=>rosettes(c,S,210,'#17110d','rgba(150,94,38,.85)')),0.05,14,0x2a2218);
FM.panther=skin(furTex(256,313,[36,34,40],null,0,(c,S)=>rosettes(c,S,210,'rgba(6,6,8,.9)','rgba(58,50,48,.6)')),0.05,30,0x3a3a44);
FM.clouded=skin(furTex(256,317,[196,166,116],[240,232,214],0,(c,S)=>{for(let k=0;k<30;k++){const x=QF()*S,y=QF()*S,rx=17+QF()*12,ry=13+QF()*9,ro=QF()*3;if(!offBelly(x/S))continue;
    wrapAt(c,S,x,y,36,()=>{c.fillStyle='rgba(124,96,60,.9)';c.beginPath();c.ellipse(0,0,rx,ry,ro,0,7);c.fill();c.strokeStyle='#15100c';c.lineWidth=4.5;c.beginPath();c.ellipse(0,0,rx,ry,ro,0.4,4.4);c.stroke();});}
  c.fillStyle='#15100c';for(let k=0;k<70;k++){c.beginPath();c.arc(QF()*S,QF()*S,2+QF()*2.5,0,7);c.fill();}}),0.05,14,0x2a2218);
{const t=canvasTex(128,128,(u,v,c)=>{const n=tfbm(u,v,8,8,331,3)-0.5,w=smooth(0.36,0.43,v)*(1-smooth(0.9,0.97,v)),g=lerp(30,232,w)*(1+n*0.25);c[0]=g;c[1]=g*0.98;c[2]=g*0.95;},null,false);t.encoding=THREE.sRGBEncoding;FM.tapir=skin(t,0.05,12,0x222222);}
FM.pangolin=skin(furTex(256,337,[150,118,74],null,0,(c,S)=>{for(let y=-10,r=0;y<S+10;y+=13,r++)for(let x=(r%2)*9;x<S+18;x+=18){c.fillStyle=r%2?'rgba(190,154,98,.95)':'rgba(168,134,84,.95)';c.strokeStyle='rgba(58,40,20,.9)';c.lineWidth=2;
    c.beginPath();c.moveTo(x-9,y);c.quadraticCurveTo(x,y+24,x+9,y);c.closePath();c.fill();c.stroke();}}),0.16,30,0x4a4030);
FM.python=skin(furTex(256,341,[184,150,88],[238,228,190],0,(c,S)=>{const cx=S*0.75;for(let y=S*0.25;y<S;y+=S*0.5){c.fillStyle='rgba(112,80,40,.95)';c.strokeStyle='#14100a';c.lineWidth=7;c.beginPath();c.moveTo(cx,y-52);c.lineTo(cx+46,y);c.lineTo(cx,y+52);c.lineTo(cx-46,y);c.closePath();c.fill();c.stroke();
      c.strokeStyle='rgba(238,206,90,.9)';c.lineWidth=3;c.beginPath();c.moveTo(cx,y-30);c.lineTo(cx+26,y);c.lineTo(cx,y+30);c.lineTo(cx-26,y);c.closePath();c.stroke();
      for(const sd of[-1,1]){c.fillStyle='#14100a';c.beginPath();c.moveTo(cx+sd*50,y+S*0.25-26);c.lineTo(cx+sd*76,y+S*0.25);c.lineTo(cx+sd*50,y+S*0.25+26);c.closePath();c.fill();c.fillStyle='rgba(240,232,200,.9)';c.beginPath();c.arc(cx+sd*58,y+S*0.25,6,0,7);c.fill();}}}),0.08,48,0x4a4636);
{const t=canvasTex(128,128,(u,v,c)=>{const n=tfbm(u,v,8,8,345,3)-0.5;c[0]=96*(1+n*0.5);c[1]=84*(1+n*0.5);c[2]=46*(1+n*0.5);},(c,S)=>{c.strokeStyle='rgba(28,24,10,.9)';c.lineWidth=3;for(let j=0;j<5;j++)for(let i=0;i<6;i++){const x=i*S/6+(j%2)*S/12,y=j*S/5;c.strokeRect(x,y,S/6,S/5);c.fillStyle='rgba(176,154,84,.4)';c.fillRect(x+6,y+7,S/6-12,S/5-14);}},false);t.encoding=THREE.sRGBEncoding;FM.shell=skin(t,0.14,40,0x4a4a3a);}
{const t=canvasTex(128,128,(u,v,c)=>{const bw=belly(u,0.2,0.08);c[0]=lerp(196,226,bw);c[1]=lerp(190,216,bw);c[2]=lerp(140,160,bw);},(c,S)=>{c.fillStyle='rgba(52,70,48,.92)';for(let y=0;y<S;y+=11)for(let x=0;x<S;x+=11){if(Math.abs((x+5)/S-0.25)<0.1)continue;c.beginPath();c.ellipse(x+5.5+(QF()-0.5)*2,y+5.5+(QF()-0.5)*2,4.3,4.3,0,0,7);c.fill();}},false);t.encoding=THREE.sRGBEncoding;FM.turtle=skin(t,0.1,30,0x3a4030);}
{const t=canvasTex(256,256,(u,v,c)=>{const n=tfbm(u,v,6,6,351,4)-0.5,g=132*(1+n*0.26);c[0]=g;c[1]=g*0.96;c[2]=g*0.93;},(c,S)=>{for(let k=0;k<70;k++){const x=QF()*S,y=QF()*S,l=14+QF()*40;c.strokeStyle='rgba(60,54,50,'+(0.1+QF()*0.12)+')';c.lineWidth=1+QF()*1.5;c.beginPath();c.moveTo(x,y);c.quadraticCurveTo(x+l*0.5,y+(QF()-0.5)*10,x+l,y+(QF()-0.5)*8);c.stroke();}},false);t.encoding=THREE.sRGBEncoding;
  FM.elephant=skin(t,0.035,10,0x222222,0xb4aca6);FM.rhino=skin(t,0.04,10,0x222222,0xc2a08c);FM.buffalo=skin(t,0.03,22,0x333333,0x5e6068);}
{const t=canvasTex(128,128,(u,v,c)=>{const bw=belly(u,0.27,0.14),n=tfbm(u,v,6,6,355,3);c[0]=lerp(84+n*16,238,bw);c[1]=lerp(100+n*16,234,bw);c[2]=lerp(122+n*16,236,bw);},null,false);t.encoding=THREE.sRGBEncoding;FM.dolphin=skin(t,0.01,90,0x8a94a0);}
FM.sambar=skin(furTex(128,361,[112,82,54],[152,120,88],0.8),0.06,10,0x1a1612);
FM.mousedeer=skin(furTex(128,363,[160,100,54],[246,240,228],0.5),0.05,12,0x1a1612);
FM.dhole=skin(furTex(128,367,[200,98,42],[240,228,208],0.7),0.06,12,0x1a1612);
FM.macaque=skin(furTex(128,371,[134,118,92],[210,200,180],0.7),0.06,10,0x1a1612);
FM.proboscis=skin(furTex(128,373,[194,112,56],[232,220,200],0.7),0.06,10,0x1a1612);
FM.orangutan=skin(furTex(256,377,[204,94,32],null,1.9),0.09,12,0x2a1a10);
FM.porcupine=skin(furTex(128,381,[60,52,48],null,1),0.08,8,0x1a1612);
FM.hornbill=skin(furTex(128,383,[26,26,30],[242,238,228],0.4),0.04,24,0x2a2a30);
FM.fowl=skin(furTex(128,385,[44,32,30],null,0.5),0.04,30,0x1a3a2a);
FM.fowlNeck=skin(furTex(64,387,[232,142,36],null,0.9),0.05,20,0x3a2a10);
FM.peaBody=skin(furTex(128,389,[18,112,104],null,0.5),0.04,60,0x2a8a7a);
{const cv=document.createElement('canvas');cv.width=cv.height=256;const c=cv.getContext('2d'),cx=128,cy=128;c.fillStyle='#1c6a44';c.beginPath();c.arc(cx,cy,108,Math.PI,0);c.fill();
  for(let i=0;i<=22;i++){const a=Math.PI+i/22*Math.PI;c.beginPath();c.arc(cx+Math.cos(a)*108,cy+Math.sin(a)*108,13,0,7);c.fill();}
  c.strokeStyle='rgba(120,220,120,.55)';c.lineWidth=1.2;for(let i=0;i<=66;i++){const a=Math.PI+i/66*Math.PI;c.beginPath();c.moveTo(cx,cy);c.lineTo(cx+Math.cos(a)*118,cy+Math.sin(a)*118);c.stroke();}
  for(const ring of[[108,23,11],[80,17,9],[52,11,7]])for(let i=0;i<ring[1];i++){const a=Math.PI+(i+0.5)/ring[1]*Math.PI,x=cx+Math.cos(a)*ring[0],y=cy+Math.sin(a)*ring[0],r=ring[2];
    c.fillStyle='#d8b23a';c.beginPath();c.arc(x,y,r,0,7);c.fill();c.fillStyle='#22b8a0';c.beginPath();c.arc(x,y,r*0.72,0,7);c.fill();c.fillStyle='#1a2a9a';c.beginPath();c.arc(x,y+r*0.12,r*0.42,0,7);c.fill();}
  const t=new THREE.CanvasTexture(cv);t.encoding=THREE.sRGBEncoding;FM.fan=new THREE.MeshLambertMaterial({map:t,side:THREE.DoubleSide,alphaTest:0.5});}
Object.assign(FM,{white:flatM(0xf0ece0),dark:flatM(0x1c1a1a),antler:flatM(0x9a7a50),horn:flatM(0x3e3a34),ivory:flatM(0xf4ecd4),muzzle:flatM(0xc8a474),chest:flatM(0xf0a83a),eyeY:new THREE.MeshBasicMaterial({color:LC(0xd8e04a)}),
  facePink:flatM(0xd09a84),faceTan:flatM(0xd8946a),faceDark:flatM(0x4a403c),greyfur:flatM(0xb8b4aa),quillW:flatM(0xece6d6),quillB:flatM(0x221e1c),plastron:flatM(0xd8cc8a),
  red:flatM(0xd8261c),fowlWing:flatM(0x8a3a20),fowlTail:new THREE.MeshPhongMaterial({color:LC(0x143a30),shininess:60,specular:0x2a8a6a}),beakY:flatM(0xd8b85a),legY:flatM(0xa89a6a),
  peaWing:flatM(0x9a7448),train:new THREE.MeshPhongMaterial({color:LC(0x1c7a4c),shininess:50,specular:0x2a8a5a}),beakG:flatM(0x8a8478),legG:flatM(0x6a6a62),
  ivory2:flatM(0xf2d87a),casque:flatM(0xe86a22),casque2:flatM(0x7a6a52),blue:flatM(0x2a5ed0),fin:new THREE.MeshPhongMaterial({color:LC(0x5c6c80),shininess:80,specular:0x8a94a0})});
const fanGeo=new THREE.CircleGeometry(1,28,0,Math.PI),torusGeo=new THREE.TorusGeometry(1,0.26,6,14,Math.PI);
const _up=new THREE.Vector3(0,1,0),_dv=new THREE.Vector3();
function rod3(par,mat,x0,y0,z0,x1,y1,z1,r,geo){_dv.set(x1-x0,y1-y0,z1-z0);const l=_dv.length(),m=mk(geo||cylGeo,mat,r,l,r,(x0+x1)/2,(y0+y1)/2,(z0+z1)/2,par);m.quaternion.setFromUnitVectors(_up,_dv.normalize());return m;}
function hornPath(par,mat,pts,r0,r1){const n=pts.length-1;for(let i=0;i<n;i++){const a=pts[i],b=pts[i+1],r=lerp(r0,r1,i/n);rod3(par,mat,a[0],a[1],a[2],b[0],b[1],b[2],r,i===n-1?coneGeo:cylGeo);if(i)mk(sphGeo,mat,r,r,r,a[0],a[1],a[2],par);}}
function feathers(par,mat,n,len,w,th,a0,a1,spread){for(let k=0;k<n;k++){const u=n>1?k/(n-1):0.5,a=lerp(a0,a1,u),f=mk(bodyGeo,mat,w,th,len*0.5,(u-0.5)*spread,Math.sin(a)*len*0.5,-Math.cos(a)*len*0.5,par);f.rotation.x=a;}}
function catFace(M,wh,s,ruff){const H=M.head;for(const sd of[-1,1]){mk(bodyGeo,wh,0.26*s,0.2*s,0.3*s,sd*0.2*s,-0.2*s,1.5*s,H);if(ruff)mk(bodyGeo,wh,0.2*s,0.34*s,0.26*s,sd*0.62*s,-0.12*s,0.72*s,H);
    for(let k=0;k<3;k++){const w=mk(boxGeo,wh,0.62*s,0.012,0.012,sd*0.5*s,(-0.16-k*0.05)*s,1.56*s,H);w.rotation.set(0,sd*0.25,sd*(0.12-k*0.14));}}}
function apeFace(M,fm,ew){const H=M.head,o=M.o,hw=o.headW,hl=o.headL,sw=o.snoutW,sl=o.snoutL,s0=hl*0.6+sl*0.4;
  mk(bodyGeo,fm,hw*0.74,hw*0.66,hl*0.34,0,hw*0.06,hl*0.42,H);mk(bodyGeo,fm,sw*1.12,sw*0.86,sl*0.8,0,-hw*0.12,s0+sl*0.2,H);mk(bodyGeo,noseMat,sw*0.5,sw*0.05,sw*0.1,0,-hw*0.2,s0+sl*0.93,H);
  for(const sd of[-1,1]){mk(sphGeo,eyeMat,ew,ew,ew,sd*hw*0.3,hw*0.24,hl*0.73,H);mk(sphGeo,glintMat,ew*0.3,ew*0.3,ew*0.3,sd*hw*0.3+ew*0.3,hw*0.24+ew*0.35,hl*0.73+ew*0.8,H);mk(sphGeo,noseMat,sw*0.1,sw*0.08,sw*0.06,sd*sw*0.2,-hw*0.02,s0+sl*0.98,H);}}
function spotLeg(m){const c=m.clone(),t=m.map.clone();t.repeat.set(0.45,0.45);t.offset.set(0.5,0.2);t.needsUpdate=true;c.map=t;c.bumpMap=t;return c;}
function bigCat(mat,k,dark){const M=buildQuad({mat,matL:mat.userData.leg||(mat.userData.leg=spotLeg(mat)),len:4.8*k,hgt:2.35*k,bw:0.62*k,bh:0.7*k,neckUp:0.3,neckL:0.95*k,headW:0.6*k,headL:1.05*k,snoutW:0.36*k,snoutL:0.48*k,teeth:6,tooth:0.055,eye:0.09*k,eyeX:0.6,eyeY:0.32,ears:0.19*k,legR:0.27*k,tailN:7,tailL:4.2*k,tailR:0.15*k,tailDroop:-0.6,tailCurl:0.13,neckTilt:-0.3,headTilt:0.25});
  if(dark){const o=M.o;for(const sd of[-1,1]){mk(sphGeo,FM.eyeY,o.eye*1.1,o.eye*1.1,o.eye*1.1,sd*o.headW*o.eyeX*1.03,o.headW*o.eyeY,o.headL*0.45+o.eye*0.15,M.head);mk(sphGeo,eyeMat,o.eye*0.3,o.eye*0.95,o.eye*0.3,sd*o.headW*o.eyeX*1.03+sd*o.eye*0.6,o.headW*o.eyeY,o.headL*0.45+o.eye*0.9,M.head);}}
  else catFace(M,FM.white,0.79*k,0);return M;}
function buildBird(o){const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();body.position.y=o.hgt;g.add(body);const L=o.len,m=o.mat,mh=o.matH||m,bw=o.bw,bh=o.bh;
  loft([[-L*0.55,bw*0.22,bh*0.25,bh*0.3],[-L*0.32,bw*0.78,bh*0.74,bh*0.12],[-L*0.02,bw,bh,0],[L*0.28,bw*0.9,bh*0.92,bh*0.06],[L*0.47,bw*0.5,bh*0.55,bh*0.22],[L*0.55,bw*0.2,bh*0.22,bh*0.3]],m,body,16);
  const neck=new THREE.Group();neck.position.set(0,bh*0.4,L*0.36);body.add(neck);
  loft([[-o.neckR*0.8,o.neckR*1.6,o.neckR*1.6,0],[o.neckL*0.3,o.neckR*1.05,o.neckR*1.05,0],[o.neckL*0.75,o.neckR*0.85,o.neckR*0.85,0],[o.neckL*1.0,o.headR*0.8,o.headR*0.8,0]],mh,neck,12);
  const head=new THREE.Group();head.position.set(0,0,o.neckL);neck.add(head);mk(bodyGeo,mh,o.headR,o.headR*0.95,o.headR*1.15,0,0,o.headR*0.3,head);
  const bz=o.headR*1.1,ub=mk(coneGeo,o.beakMat,o.beakW,o.beakL,o.beakH,0,o.headR*0.05,bz+o.beakL*0.5,head);ub.rotation.x=Math.PI/2;
  const jaw=new THREE.Group();jaw.position.set(0,-o.headR*0.12,bz);head.add(jaw);const lb=mk(coneGeo,o.beakMat,o.beakW*0.85,o.beakL*0.8,o.beakH*0.5,0,-o.beakH*0.3,o.beakL*0.4,jaw);lb.rotation.x=Math.PI/2;
  for(const sd of[-1,1]){mk(sphGeo,eyeMat,o.eye,o.eye,o.eye,sd*o.headR*0.84,o.headR*0.2,o.headR*0.6,head);mk(sphGeo,glintMat,o.eye*0.3,o.eye*0.3,o.eye*0.3,sd*o.headR*0.84+sd*o.eye*0.6,o.headR*0.2+o.eye*0.4,o.headR*0.6+o.eye*0.5,head);}
  const legs=[],hipY=-bh*0.5,tot=o.hgt+hipY,up=tot*0.42,lo=tot*0.58;
  for(const sd of[1,-1]){const hip=new THREE.Group();hip.position.set(sd*bw*0.5,hipY,-L*0.03);body.add(hip);mk(limbGeo,m,o.legR*2.6,up,o.legR*3,0,0,0,hip);
    const knee=new THREE.Group();knee.position.y=-up*0.96;hip.add(knee);mk(limbGeo,o.legMat,o.legR,lo,o.legR,0,0,0,knee);
    for(let j=-1;j<=1;j++){const t=mk(coneGeo,o.legMat,o.legR*0.75,o.toe,o.legR*0.6,j*o.toe*0.22,-lo+o.legR*0.4,o.toe*0.42,knee);t.rotation.set(Math.PI/2,0,-j*0.5);}
    legs.push({hip,knee,sx:sd,sz:1,r:o.legR});}
  const wings=[];for(const sd of[-1,1]){const w=new THREE.Group();w.position.set(sd*bw*0.92,bh*0.38,L*0.2);body.add(w);mk(bodyGeo,o.matW||m,bw*0.17,bh*0.72,L*0.42,sd*bw*0.03,-bh*0.4,-L*0.26,w);wings.push(w);}
  const tg=new THREE.Group();tg.position.set(0,bh*0.3,-L*0.5);body.add(tg);
  return{g,body,neck,head,jaw,legs,tail:[tg],wings,o,bird:true};}
Object.assign(BUILD,{
  mousedeer(){const M=buildQuad({mat:FM.mousedeer,len:1.9,hgt:1.2,bw:0.34,bh:0.42,neckUp:0.4,neckL:0.5,neckK:0.7,headW:0.2,headL:0.42,snoutW:0.1,snoutL:0.3,teeth:0,tooth:0.02,eye:0.055,eyeX:0.78,eyeY:0.3,ears:0.1,legR:0.055,tailN:1,tailL:0.25,tailR:0.07,tailDroop:-0.6,tailCurl:0,neckTilt:-0.6,headTilt:0.55,hoof:1,noMuscle:1});
    for(const sd of[-1,1])mk(bodyGeo,FM.white,0.05,0.16,0.22,sd*0.07,-0.2,0.1,M.neck);return M;},
  sambar(){const M=buildQuad({mat:FM.sambar,len:4.4,hgt:3.2,bw:0.6,bh:0.8,neckUp:0.45,neckL:1.5,neckK:0.75,headW:0.33,headL:0.8,snoutW:0.2,snoutL:0.7,teeth:0,tooth:0.03,eye:0.08,eyeX:0.82,eyeY:0.35,ears:0.3,legR:0.15,tailN:2,tailL:0.8,tailR:0.13,tailDroop:-1.0,tailCurl:-0.1,neckTilt:-0.95,headTilt:0.85,hoof:1});
    for(const sd of[-1,1]){hornPath(M.head,FM.antler,[[sd*0.16,0.25,-0.05],[sd*0.42,0.95,-0.4],[sd*0.62,1.7,-0.45],[sd*0.5,2.4,-0.1]],0.075,0.04);
      hornPath(M.head,FM.antler,[[sd*0.2,0.38,-0.08],[sd*0.34,0.9,0.4]],0.055,0.04);hornPath(M.head,FM.antler,[[sd*0.6,1.6,-0.45],[sd*0.95,2.15,-0.85]],0.05,0.04);}return M;},
  buffalo(){const M=buildQuad({mat:FM.buffalo,len:5.4,hgt:2.9,bw:0.98,bh:1.1,neckUp:0.1,neckL:0.9,headW:0.5,headL:1.0,snoutW:0.36,snoutL:0.8,teeth:0,tooth:0.03,eye:0.08,eyeX:0.86,eyeY:0.35,ears:0.2,legR:0.26,tailN:4,tailL:2.3,tailR:0.09,tailDroop:-1.25,tailCurl:-0.04,neckTilt:0.05,headTilt:0.3,hoof:1});
    for(const sd of[-1,1])hornPath(M.head,FM.horn,[[sd*0.3,0.44,-0.2],[sd*1.05,0.52,-0.5],[sd*1.65,0.87,-0.85],[sd*1.9,1.37,-1.0],[sd*1.75,1.87,-0.9]],0.19,0.07);
    mk(sphGeo,FM.dark,0.16,0.16,0.32,0,0,-0.6,M.tail[3]);return M;},
  tapir(){const M=buildQuad({mat:FM.tapir,matH:FM.black,matL:FM.black,matT:FM.white,len:4.8,hgt:2.3,bw:0.9,bh:1.02,neckUp:0.12,neckL:0.85,headW:0.46,headL:1.0,snoutW:0.27,snoutL:0.9,teeth:0,tooth:0.03,eye:0.06,eyeX:0.86,eyeY:0.35,ears:0.2,earRound:1,legR:0.24,tailN:1,tailL:0.35,tailR:0.1,tailDroop:-0.8,tailCurl:0,neckTilt:0.1,headTilt:0.22,hoof:1,noNose:1,noMuscle:1});
    const tip=1.0*0.6+0.9*0.4+0.9*0.66;mk(bodyGeo,FM.black,0.2,0.2,0.3,0,-0.14,tip+0.02,M.head);mk(bodyGeo,FM.black,0.15,0.2,0.16,0,-0.34,tip+0.2,M.head);
    for(const sd of[-1,1])mk(sphGeo,FM.white,0.08,0.06,0.05,sd*0.42,0.52,0.05,M.head);return M;},
  elephant(){const M=buildQuad({mat:FM.elephant,len:7.0,hgt:5.0,bw:1.55,bh:1.85,neckUp:0.25,neckL:0.9,headW:1.05,headL:1.5,snoutW:0.5,snoutL:0.5,teeth:0,tooth:0.03,eye:0.1,eyeX:0.84,eyeY:0.12,ears:0,legR:0.5,tailN:4,tailL:2.8,tailR:0.1,tailDroop:-1.35,tailCurl:-0.03,neckTilt:-0.15,headTilt:0.5,pad:1,noNose:1,noMuscle:1});
    const H=M.head,m=FM.elephant;M.trunk=[];M.trunkR=[];M.flap=[];let par=H,py=-0.25,pz=1.5;
    for(let i=0;i<8;i++){const tg=new THREE.Group();tg.position.set(0,py,pz);par.add(tg);const r=lerp(0.44,0.15,i/7);mk(limbGeo,m,r,0.68,r,0,0.06,0,tg);const rx=i===0?-0.55:i<5?0.07:-0.3;tg.rotation.x=rx;M.trunk.push(tg);M.trunkR.push(rx);par=tg;py=-0.58;pz=0;}
    for(const sd of[-1,1]){hornPath(H,FM.ivory,[[sd*0.36,-0.45,1.05],[sd*0.48,-1.15,1.6],[sd*0.5,-1.5,2.3]],0.13,0.09);
      const eg=new THREE.Group();eg.position.set(sd*1.0,0.3,0.1);H.add(eg);mk(sphGeo,m,0.09,1.15,0.85,sd*0.08,-0.4,-0.8,eg);eg.rotation.y=-sd*0.8;M.flap.push(eg);mk(bodyGeo,m,0.5,0.46,0.5,sd*0.36,0.72,0.2,H);}
    mk(sphGeo,FM.dark,0.14,0.14,0.3,0,0,-0.7,M.tail[3]);return M;},
  rhino(){const M=buildQuad({mat:FM.rhino,len:5.6,hgt:2.55,bw:1.05,bh:1.15,neckUp:0.05,neckL:0.9,headW:0.52,headL:1.25,snoutW:0.4,snoutL:0.8,teeth:0,tooth:0.03,eye:0.06,eyeX:0.9,eyeY:0.3,ears:0.22,legR:0.36,tailN:3,tailL:1.5,tailR:0.1,tailDroop:-1.2,tailCurl:-0.05,neckTilt:0.2,headTilt:0.3,pad:1,noNose:1});
    const s0=1.25*0.6+0.8*0.4;rod3(M.head,FM.horn,0,0.1,s0+0.3,0,1.0,s0+0.5,0.2,coneGeo);rod3(M.head,FM.horn,0,0.25,s0-0.25,0,0.68,s0-0.2,0.16,coneGeo);
    mk(bodyGeo,FM.rhino,1.13,1.3,0.18,0,-0.05,1.12,M.body);mk(bodyGeo,FM.rhino,1.12,1.2,0.18,0,0,-1.4,M.body);return M;},
  sunbear(){const M=buildQuad({mat:FM.black,len:3.4,hgt:1.85,bw:0.8,bh:0.86,neckUp:0.15,neckL:0.6,headW:0.5,headL:0.7,snoutW:0.24,snoutL:0.42,teeth:4,tooth:0.04,eye:0.06,eyeX:0.62,eyeY:0.35,ears:0.15,earRound:1,legR:0.28,tailN:1,tailL:0.3,tailR:0.1,tailDroop:-0.5,tailCurl:0,neckTilt:0.05,headTilt:0.15});
    const s0=0.7*0.6+0.42*0.4;mk(bodyGeo,FM.muzzle,0.27,0.2,0.2,0,-0.05,s0+0.02,M.head);
    const c=mk(torusGeo,FM.chest,0.4,0.4,0.5,0,-0.02,0.1,M.neck);c.rotation.set(-0.5,0,Math.PI);return M;},
  leopard(){return bigCat(FM.leopard,1,0);},
  panther(){return bigCat(FM.panther,1.08,1);},
  clouded(){const M=buildQuad({mat:FM.clouded,matL:FM.clouded.userData.leg||(FM.clouded.userData.leg=spotLeg(FM.clouded)),len:3.9,hgt:1.8,bw:0.56,bh:0.64,neckUp:0.3,neckL:0.8,headW:0.5,headL:0.9,snoutW:0.3,snoutL:0.42,teeth:6,tooth:0.06,eye:0.08,eyeX:0.6,eyeY:0.32,ears:0.17,legR:0.24,tailN:8,tailL:4.4,tailR:0.21,tailDroop:-0.55,tailCurl:0.1,neckTilt:-0.3,headTilt:0.25});catFace(M,FM.white,0.68,0);return M;},
  dhole(){const M=buildQuad({mat:FM.dhole,matT:FM.black,len:3.3,hgt:2.0,bw:0.48,bh:0.6,neckUp:0.35,neckL:0.8,neckK:0.85,headW:0.4,headL:0.75,snoutW:0.2,snoutL:0.6,teeth:6,tooth:0.035,eye:0.06,eyeX:0.66,eyeY:0.35,ears:0.22,legR:0.15,tailN:5,tailL:2.1,tailR:0.26,tailDroop:-0.95,tailCurl:0.06,neckTilt:-0.5,headTilt:0.45});
    for(const sd of[-1,1])mk(bodyGeo,FM.white,0.12,0.1,0.2,sd*0.08,-0.12,0.75*0.6+0.6*0.4+0.3,M.head);return M;},
  macaque(){const M=buildQuad({mat:FM.macaque,len:2.1,hgt:1.35,bw:0.4,bh:0.5,neckUp:0.3,neckL:0.4,headW:0.36,headL:0.5,snoutW:0.2,snoutL:0.26,teeth:0,tooth:0.02,eye:0.02,eyeX:0.5,eyeY:0.3,ears:0.1,earRound:1,legR:0.11,tailN:7,tailL:2.8,tailR:0.07,tailDroop:0.9,tailCurl:-0.24,neckTilt:-0.5,headTilt:0.5,noNose:1,noMuscle:1});apeFace(M,FM.facePink,0.05);return M;},
  proboscis(){const M=buildQuad({mat:FM.proboscis,matL:FM.greyfur,matT:FM.white,len:2.8,hgt:1.75,bw:0.62,bh:0.76,neckUp:0.35,neckL:0.45,headW:0.4,headL:0.52,snoutW:0.2,snoutL:0.22,teeth:0,tooth:0.02,eye:0.02,eyeX:0.5,eyeY:0.3,ears:0.08,earRound:1,legR:0.14,tailN:6,tailL:2.8,tailR:0.1,tailDroop:-1.0,tailCurl:0.03,neckTilt:-0.55,headTilt:0.55,noNose:1,noMuscle:1});apeFace(M,FM.faceTan,0.05);
    const n=mk(bodyGeo,FM.faceTan,0.13,0.3,0.15,0,-0.2,0.52*0.6+0.22*0.4+0.26,M.head);n.rotation.x=0.25;return M;},
  orangutan(){const M=buildQuad({mat:FM.orangutan,len:3.0,hgt:2.35,tilt:-0.5,armK:1.15,bw:0.85,bh:0.95,neckUp:0.3,neckL:0.4,headW:0.55,headL:0.6,snoutW:0.32,snoutL:0.32,teeth:0,tooth:0.02,eye:0.02,eyeX:0.5,eyeY:0.3,ears:0,legR:0.24,tailN:1,tailL:0.1,tailR:0.05,tailDroop:0,tailCurl:0,neckTilt:0.25,headTilt:0.4,noNose:1});apeFace(M,FM.faceDark,0.055);
    const H=M.head;for(const sd of[-1,1])mk(sphGeo,FM.faceDark,0.1,0.46,0.3,sd*0.55,0.02,0.2,H);mk(bodyGeo,FM.orangutan,0.34,0.3,0.2,0,-0.5,0.32,H);
    for(const l of M.legs)if(l.sz>0)for(let k=0;k<3;k++){const hc=mk(coneGeo,FM.orangutan,l.r*0.9,0.8,l.r*0.45,0,-0.5-k*0.4,-l.r*1.3,l.hip);hc.rotation.x=Math.PI;}
    for(const sd of[-1,1])for(let k=0;k<5;k++){const hc=mk(coneGeo,FM.orangutan,0.2,0.7,0.1,sd*0.82,-0.55,-1.1+k*0.5,M.body);hc.rotation.x=Math.PI;}return M;},
  gibbon(){const M=buildQuad({mat:FM.black,pawMat:FM.white,len:1.9,hgt:1.9,tilt:-0.75,bw:0.38,bh:0.46,neckUp:0.3,neckL:0.3,headW:0.3,headL:0.36,snoutW:0.16,snoutL:0.16,teeth:0,tooth:0.02,eye:0.02,eyeX:0.5,eyeY:0.3,ears:0,legR:0.09,tailN:1,tailL:0.05,tailR:0.03,tailDroop:0,tailCurl:0,neckTilt:0.45,headTilt:0.5,noNose:1,noMuscle:1});
    mk(bodyGeo,FM.white,0.3*1.02,0.3*0.98,0.36*0.18,0,0.02,0.36*0.5,M.head);apeFace(M,FM.faceDark,0.045);return M;},
  pangolin(){const L=2.6,M=buildQuad({mat:FM.pangolin,len:L,hgt:0.85,bw:0.5,bh:0.52,neckUp:0,neckL:0.5,headW:0.2,headL:0.45,snoutW:0.1,snoutL:0.5,teeth:0,tooth:0.02,eye:0.035,eyeX:0.8,eyeY:0.3,ears:0,legR:0.13,tailN:7,tailL:3.0,tailR:0.36,tailDroop:-0.22,tailCurl:-0.03,neckTilt:0.25,headTilt:0.05,noNose:1,noMuscle:1});
    for(let i=0;i<9;i++){const z=-L*0.46+i*L*0.11;for(let j=-3;j<=3;j++){const a=j*0.42+(i%2)*0.21,x=Math.sin(a)*0.5,y=Math.cos(a)*0.5;rod3(M.body,FM.pangolin,x,y,z+0.12,x*1.12,y*1.12+0.03,z-0.26,0.15,coneGeo);}}
    for(let i=0;i<M.tail.length;i++){const k=1-i/7*0.82,r=0.36*k;for(const j of[-1,0,1])rod3(M.tail[i],FM.pangolin,j*r*0.8,r*(j?0.5:0.95),-0.05,j*r*0.9,r*(j?0.55:1.05),-0.42,0.11*k+0.03,coneGeo);}return M;},
  porcupine(){const L=2.4,M=buildQuad({mat:FM.porcupine,len:L,hgt:1.0,bw:0.58,bh:0.6,neckUp:0,neckL:0.45,headW:0.34,headL:0.5,snoutW:0.24,snoutL:0.3,teeth:2,tooth:0.035,eye:0.04,eyeX:0.76,eyeY:0.35,ears:0.07,earRound:1,legR:0.13,tailN:1,tailL:0.3,tailR:0.1,tailDroop:-0.3,tailCurl:0,neckTilt:0.15,headTilt:0.1,noMuscle:1});
    const q=mulberry32(4711);for(let i=0;i<70;i++){const z=-L*0.5+q()*L*0.72,a=(q()-0.5)*2.5,x=Math.sin(a)*0.52,y=Math.cos(a)*0.5,k=1-(z+L*0.5)/(L*0.72),len=0.7+k*1.1+q()*0.3;
      rod3(M.body,i%3?FM.quillW:FM.quillB,x,y,z,x*(1+len*0.45),y*(1+len*0.45)+0.1,z-len*0.95,0.035,coneGeo);}return M;},
  turtle(){const M=buildQuad({mat:FM.turtle,len:2.6,hgt:0.55,bw:0.8,bh:0.34,neckUp:0,neckL:0.6,neckK:0.5,headW:0.24,headL:0.45,snoutW:0.18,snoutL:0.22,teeth:0,tooth:0.02,eye:0.045,eyeX:0.82,eyeY:0.3,ears:0,legR:0.12,legU:0.8,sprawl:1.25,tailN:1,tailL:0.35,tailR:0.08,tailDroop:-0.1,tailCurl:0,neckTilt:-0.12,headTilt:0.05,noNose:1,noMuscle:1});
    mk(bodyGeo,FM.shell,1.12,0.6,1.5,0,0.2,-0.05,M.body);mk(bodyGeo,FM.plastron,0.98,0.2,1.36,0,-0.14,-0.05,M.body);
    for(const l of M.legs){const lo=l.knee.children[0].scale.y;mk(bodyGeo,FM.turtle,l.r*1.7,lo*0.75,l.r*(l.sz>0?4.2:3),0,-lo*0.6,0,l.knee);}return M;},
  python(){return buildSnake(FM.python,0);},
  dolphin(){const g=new THREE.Group();g.rotation.order='YXZ';const body=new THREE.Group();g.add(body);const m=FM.dolphin;
    loft([[-3.4,0.16,0.2,0],[-2.4,0.42,0.5,0],[-0.8,0.8,0.9,0],[0.9,0.86,0.94,0.02],[2.0,0.7,0.8,0.08],[2.65,0.5,0.6,0.06],[3.0,0.24,0.25,-0.12],[3.8,0.13,0.12,-0.18],[4.05,0.05,0.05,-0.18]],m,body,20);
    const fm=FM.fin,d=mk(coneGeo,fm,0.1,1.3,0.7,0,1.3,-0.3,body);d.rotation.x=-0.6;
    for(const sd of[-1,1]){const f=mk(coneGeo,fm,0.4,1.5,0.1,sd*1.0,-0.6,1.1,body);f.rotation.set(-0.6,0,sd*2.0);mk(sphGeo,eyeMat,0.07,0.07,0.07,sd*0.52,0.08,2.7,body);}
    const tail=new THREE.Group();tail.position.z=-2.9;body.add(tail);mk(bodyGeo,m,0.28,0.36,1.1,0,0,-0.8,tail);
    for(const sd of[-1,1]){const fg=new THREE.Group();fg.position.set(0,0,-1.5);fg.rotation.y=-sd*0.95;tail.add(fg);const fl=mk(coneGeo,fm,0.5,1.4,0.08,0,0,-0.7,fg);fl.rotation.x=-Math.PI/2;}
    const jaw=new THREE.Group();jaw.position.set(0,-0.26,2.9);body.add(jaw);mk(bodyGeo,m,0.13,0.06,0.6,0,0,0.55,jaw);
    return{g,body,tail,jaw,fish:true,vert:true};},
  junglefowl(){const M=buildBird({mat:FM.fowl,matH:FM.fowlNeck,matW:FM.fowlWing,len:1.3,hgt:1.25,bw:0.36,bh:0.4,neckL:0.55,neckR:0.12,headR:0.15,beakL:0.2,beakW:0.07,beakH:0.07,beakMat:FM.beakY,eye:0.035,legR:0.035,legMat:FM.legY,toe:0.26,tailDroop:0.75,tailCurl:0,neckTilt:-1.15,headTilt:1.1});
    const H=M.head;for(let k=0;k<4;k++)mk(coneGeo,FM.red,0.035,0.17-Math.abs(k-1.5)*0.03,0.07,0,0.2,-0.06+k*0.08,H);for(const sd of[-1,1])mk(bodyGeo,FM.red,0.035,0.09,0.035,sd*0.04,-0.16,0.16,H);
    feathers(M.tail[0],FM.fowlTail,7,1.25,0.05,0.13,-0.35,0.75,0.24);return M;},
  peafowl(){const M=buildBird({mat:FM.peaBody,matW:FM.peaWing,len:2.0,hgt:1.9,bw:0.5,bh:0.55,neckL:1.3,neckR:0.13,headR:0.17,beakL:0.22,beakW:0.07,beakH:0.07,beakMat:FM.beakG,eye:0.04,legR:0.05,legMat:FM.legG,toe:0.36,tailDroop:-0.12,tailCurl:0,neckTilt:-1.2,headTilt:1.15});
    for(let k=-2;k<=2;k++){rod3(M.head,FM.peaBody,0,0.14,0,k*0.07,0.5,-0.06,0.012);mk(sphGeo,FM.peaBody,0.045,0.045,0.02,k*0.07,0.52,-0.06,M.head);}
    M.train=new THREE.Group();M.tail[0].add(M.train);mk(bodyGeo,FM.train,0.3,0.12,2.3,0,-0.05,-2.2,M.train);
    M.fan=new THREE.Mesh(fanGeo,FM.fan);M.fan.position.set(0,0.2,-0.84);M.fan.castShadow=true;M.fan.userData.keep=1;M.body.add(M.fan);M.fanS=3.6;M.fanK=1;M.fan.scale.set(3.6,3.6,1);M.train.scale.set(1,1,0.12);return M;},
  hornbill(){const M=buildBird({mat:FM.hornbill,matH:FM.black,matW:FM.black,len:1.9,hgt:1.5,bw:0.42,bh:0.48,neckL:0.7,neckR:0.14,headR:0.2,beakL:1.0,beakW:0.13,beakH:0.2,beakMat:FM.ivory2,eye:0.04,legR:0.05,legMat:FM.legG,toe:0.3,tailDroop:-0.2,tailCurl:0,neckTilt:-0.95,headTilt:1.0});
    rod3(M.head,FM.casque,0,0.12,0.2,0,0.52,1.0,0.13,coneGeo);mk(bodyGeo,FM.casque,0.14,0.2,0.12,0,0.02,0.26,M.head);
    feathers(M.tail[0],FM.white,3,1.5,0.14,0.035,-0.05,0.05,0.3);mk(boxGeo,FM.dark,0.62,0.09,0.3,0,0,-0.9,M.tail[0]);return M;},
  cassowary(){const M=buildBird({mat:FM.black,matH:FM.blue,len:2.5,hgt:3.0,bw:0.75,bh:0.85,neckL:1.5,neckR:0.16,headR:0.2,beakL:0.4,beakW:0.1,beakH:0.1,beakMat:FM.dark,eye:0.045,legR:0.11,legMat:FM.legG,toe:0.55,tailDroop:-0.5,tailCurl:0,neckTilt:-1.25,headTilt:1.2});
    mk(bodyGeo,FM.casque2,0.06,0.3,0.26,0,0.3,0.08,M.head);for(const sd of[-1,1])mk(bodyGeo,FM.red,0.05,0.05,0.2,sd*0.06,-0.2,0.9,M.neck);
    mk(bodyGeo,FM.black,0.62,0.7,0.8,0,-0.15,-1.15,M.body);M.wings[0].scale.setScalar(0.5);M.wings[1].scale.setScalar(0.5);return M;}
});
// extra moving parts shared by wild, zoo and pet animals
function poseExtra(M,ph,amp,t,fast,dt){
  if(M.trunk)for(let i=0;i<M.trunk.length;i++){M.trunk[i].rotation.x=M.trunkR[i]+Math.sin(t*1.1+i*0.7)*0.05;M.trunk[i].rotation.z=Math.sin(t*0.8+i*0.5)*0.05;}
  if(M.flap){const f=0.8+Math.sin(t*1.5)*0.25;M.flap[0].rotation.y=f;M.flap[1].rotation.y=-f;}
  if(M.bird){M.neck.rotation.x+=Math.sin(ph*2)*0.13*amp;const f=fast&&amp>0.3?Math.abs(Math.sin(t*19))*1.15:0.03;M.wings[0].rotation.z=-f;M.wings[1].rotation.z=f;}
  if(M.fan){const want=amp<0.05&&!fast?1:0;M.fanK+=Math.max(-dt*1.5,Math.min(dt*1.5,want-M.fanK));const k=M.fanK,s=k*M.fanS+0.001;M.fan.scale.set(s,s,1);M.fan.rotation.x=-(1-k)*1.2;M.train.scale.set(1,1,1-k*0.88);}}
/* one draw call per material per body part: every static mesh under a group is welded into one */
const _nm=new THREE.Matrix3(),_bv=new THREE.Vector3();
function weld(list,mat){let nv=0,ni=0;for(const m of list){const g=m.geometry;nv+=g.attributes.position.count;ni+=g.index?g.index.count:g.attributes.position.count;}
  const Pp=new Float32Array(nv*3),Nn=new Float32Array(nv*3),Uu=new Float32Array(nv*2),Ii=new(nv>65535?Uint32Array:Uint16Array)(ni);let vo=0,io=0;
  for(const m of list){m.updateMatrix();const g=m.geometry,p=g.attributes.position,n=g.attributes.normal,u=g.attributes.uv,flip=m.matrix.determinant()<0;_nm.getNormalMatrix(m.matrix);
    for(let i=0;i<p.count;i++){_bv.fromBufferAttribute(p,i).applyMatrix4(m.matrix);Pp[(vo+i)*3]=_bv.x;Pp[(vo+i)*3+1]=_bv.y;Pp[(vo+i)*3+2]=_bv.z;
      _bv.fromBufferAttribute(n,i).applyMatrix3(_nm).normalize();Nn[(vo+i)*3]=_bv.x;Nn[(vo+i)*3+1]=_bv.y;Nn[(vo+i)*3+2]=_bv.z;if(u){Uu[(vo+i)*2]=u.getX(i);Uu[(vo+i)*2+1]=u.getY(i);}}
    const cnt=g.index?g.index.count:p.count;for(let i=0;i<cnt;i+=3){const a=g.index?g.index.getX(i):i,b=g.index?g.index.getX(i+1):i+1,c=g.index?g.index.getX(i+2):i+2;Ii[io++]=a+vo;Ii[io++]=(flip?c:b)+vo;Ii[io++]=(flip?b:c)+vo;}
    vo+=p.count;if(g.userData.own)g.dispose();}
  const G=new THREE.BufferGeometry();G.setAttribute('position',new THREE.BufferAttribute(Pp,3));G.setAttribute('normal',new THREE.BufferAttribute(Nn,3));G.setAttribute('uv',new THREE.BufferAttribute(Uu,2));G.setIndex(new THREE.BufferAttribute(Ii,1));G.userData.own=1;
  const r=new THREE.Mesh(G,mat);r.castShadow=true;return r;}
function bake(M){const groups=[];M.g.traverse(o=>{if(o.isGroup)groups.push(o);});
  for(const G of groups){const by=new Map();for(const c of G.children){if(!c.isMesh||c.userData.keep||c.children.length)continue;let a=by.get(c.material);if(!a){a=[];by.set(c.material,a);}a.push(c);}
    by.forEach((list,mat)=>{if(list.length<2)return;const r=weld(list,mat);for(const c of list)G.remove(c);G.add(r);});}
  return M;}
function freeModel(M){if(!M)return;M.g.traverse(o=>{if(o.isMesh&&o.geometry.userData.own)o.geometry.dispose();});}
function fa(name,a,verb,o){return Object.assign({name,a,verb,gap:150,sense:30,walk:3,run:12,range:8,wind:0.6,strike:0.35,lunge:20,hitR:3.5,dmg:15,rec:1.2,leash:200,phk:0.9},o);}
Object.assign(SPEC,{
  mousedeer:fa('Lesser Mouse-deer','A mouse-deer','kicked you',{shy:1,n:12,gap:100,sense:28,run:17,phk:1.7,bio:[JUNGLE,DEEP,BAMBOO]}),
  junglefowl:fa('Red Junglefowl','A junglefowl','pecked you',{shy:1,n:14,gap:90,sense:22,walk:2.5,run:13,phk:2.2,bio:[JUNGLE,GRASS,BAMBOO,BEACH]}),
  macaque:fa('Long-tailed Macaque','A macaque','bit you',{shy:1,n:12,gap:100,sense:24,walk:3.5,run:15,phk:1.5,bio:[JUNGLE,BEACH,SWAMP,BAMBOO]}),
  sambar:fa('Sambar Deer','A sambar deer','kicked you',{shy:1,n:9,gap:160,sense:45,walk:4,run:23,phk:0.55,bio:[GRASS,JUNGLE,PLATEAU,HIGH]}),
  porcupine:fa('Malayan Porcupine','A porcupine','quilled you',{n:8,gap:140,sense:11,walk:2,run:6,range:4.5,wind:0.4,strike:0.3,lunge:14,hitR:3.2,dmg:16,leash:60,phk:1.7,bio:[JUNGLE,DEEP,PLATEAU]}),
  buffalo:fa('Water Buffalo','A water buffalo','gored you',{charge:1,n:8,gap:170,sense:26,walk:3.5,run:19,range:22,wind:0.9,strike:1.0,lunge:34,hitR:4.2,dmg:30,rec:1.5,phk:0.55,bio:[SWAMP,GRASS]}),
  pangolin:fa('Sunda Pangolin','A pangolin','scratched you',{shy:1,n:7,gap:160,sense:16,walk:2,run:7,phk:1.7,bio:[JUNGLE,DEEP,BAMBOO]}),
  proboscis:fa('Proboscis Monkey','A proboscis monkey','bit you',{shy:1,n:7,gap:150,sense:30,run:14,phk:1.2,bio:[SWAMP,BEACH]}),
  gibbon:fa('White-handed Gibbon','A gibbon','bit you',{shy:1,n:7,gap:160,sense:32,walk:3.5,run:16,phk:1.2,bio:[DEEP,HIGH,JUNGLE]}),
  dhole:fa('Dhole','A dhole','bit you',{n:9,gap:150,sense:60,walk:4.5,run:21,range:7,wind:0.35,strike:0.3,lunge:26,hitR:3.4,dmg:14,rec:0.8,leash:320,phk:0.9,bio:[GRASS,PLATEAU,JUNGLE]}),
  peafowl:fa('Green Peafowl','A peafowl','pecked you',{shy:1,n:7,gap:160,sense:26,walk:2.5,run:14,phk:1.5,bio:[GRASS,BAMBOO,JUNGLE]}),
  python:fa('Reticulated Python','A python','crushed you',{sc:1.6,n:7,gap:170,sense:24,walk:2,run:6,range:9,wind:0.5,strike:0.25,lunge:0,hitR:9.5,dmg:24,rec:1.4,leash:80,phk:1,bio:[SWAMP,DEEP,JUNGLE]}),
  turtle:fa('Green Sea Turtle','A sea turtle','bit you',{shy:1,n:8,gap:120,sense:12,walk:1.4,run:3.2,phk:1.5,bio:[BEACH,BLACK,ISLET]}),
  hornbill:fa('Rhinoceros Hornbill','A hornbill','pecked you',{shy:1,n:7,gap:170,sense:28,walk:2.5,run:13,phk:1.8,bio:[DEEP,HIGH,JUNGLE]}),
  tapir:fa('Malayan Tapir','A tapir','bit you',{shy:1,n:6,gap:200,sense:34,walk:3.5,run:18,phk:0.65,bio:[DEEP,JUNGLE,SWAMP]}),
  sunbear:fa('Sun Bear','A sun bear','mauled you',{n:6,gap:200,sense:22,walk:3.5,run:17,range:7,wind:0.5,strike:0.35,lunge:24,hitR:3.8,dmg:26,rec:1.1,leash:220,phk:0.8,bio:[DEEP,JUNGLE,HIGH]}),
  orangutan:fa('Bornean Orangutan','An orangutan','pummelled you',{n:5,gap:220,sense:0,walk:2.5,run:13,range:6,wind:0.6,strike:0.4,lunge:18,hitR:4,dmg:28,phk:0.9,bio:[DEEP,JUNGLE]}),
  leopard:fa('Leopard','A leopard','mauled you',{cat:1,n:6,gap:240,sense:70,walk:4.5,run:23,range:14,wind:0.6,strike:0.42,lunge:38,hitR:4.2,dmg:30,rec:1,leash:300,phk:0.55,bio:[GRASS,PLATEAU,JUNGLE,HIGH]}),
  clouded:fa('Clouded Leopard','A clouded leopard','mauled you',{cat:1,n:6,gap:220,sense:50,walk:4,run:20,range:12,wind:0.55,strike:0.4,lunge:34,hitR:3.8,dmg:22,rec:1,leash:260,phk:0.7,bio:[DEEP,HIGH,BAMBOO]}),
  cassowary:fa('Southern Cassowary','A cassowary','kicked you',{n:5,gap:220,sense:26,walk:3.5,run:21,range:7,wind:0.4,strike:0.3,lunge:26,hitR:4,dmg:32,rec:1.2,phk:0.8,bio:[DEEP,JUNGLE,SWAMP]}),
  dolphin:fa('Indo-Pacific Bottlenose Dolphin','A dolphin','rammed you',{shy:1,sea:1,aq:1,n:8,gap:240,sense:0,walk:9,run:22,phk:0.22}),
  elephant:fa('Asian Elephant','An elephant','trampled you',{charge:1,n:4,gap:320,sense:26,walk:3.5,run:17,range:20,wind:1.0,strike:0.9,lunge:30,hitR:6.5,dmg:55,rec:1.8,leash:220,phk:0.35,bio:[JUNGLE,GRASS,SWAMP]}),
  rhino:fa('Sumatran Rhinoceros','A rhinoceros','gored you',{charge:1,n:4,gap:320,sense:36,walk:3,run:20,range:24,wind:0.9,strike:1.1,lunge:38,hitR:4.8,dmg:48,rec:1.6,leash:240,phk:0.5,bio:[DEEP,SWAMP,HIGH]}),
  panther:fa('Black Panther','A black panther','mauled you',{cat:1,n:4,gap:340,sense:80,walk:5,run:25,range:15,wind:0.55,strike:0.42,lunge:42,hitR:4.4,dmg:42,rec:0.9,leash:340,phk:0.55,bio:[DEEP,HIGH]})
});
// [hp, coins, body radius, zoo scale, carry scale]
const FAUNA={mousedeer:[22,12,1.4,1.6,0.9],junglefowl:[14,8,1.2,1.6,0.9],macaque:[28,14,1.5,1.6,0.9],sambar:[70,35,3,1.25,0.6],porcupine:[50,30,1.8,1.6,0.85],buffalo:[170,85,3.6,1.1,0.5],pangolin:[60,60,2,1.5,0.8],
  proboscis:[45,45,1.9,1.5,0.8],gibbon:[35,45,1.6,1.6,0.9],dhole:[65,50,2.2,1.5,0.75],peafowl:[26,40,1.7,1.5,0.8],python:[110,75,2.6,1.9,0.9],turtle:[90,45,1.9,1.6,0.8],hornbill:[24,42,1.5,1.6,0.9],
  tapir:[130,90,3.2,1.2,0.55],sunbear:[150,110,2.5,1.4,0.7],orangutan:[170,120,2.3,1.4,0.7],leopard:[140,115,3.1,1.3,0.55],clouded:[110,100,2.6,1.4,0.65],cassowary:[120,105,2.2,1.3,0.6],dolphin:[130,110,3.4,0.95,0.36],
  elephant:[520,260,5.2,0.85,0.34],rhino:[400,230,3.9,1.05,0.45],panther:[230,210,3.2,1.3,0.52]};
