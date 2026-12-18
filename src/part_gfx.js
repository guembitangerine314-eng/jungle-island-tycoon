/* =====================================================================
   renderer (linear workflow + filmic tone mapping)
   ===================================================================== */
const view=document.getElementById('view');
const coarse=matchMedia('(pointer:coarse)').matches;
const renderer=new THREE.WebGLRenderer({antialias:true,powerPreference:'high-performance'});
renderer.setPixelRatio(Math.min(devicePixelRatio||1,coarse?1.5:2));
renderer.outputEncoding=THREE.sRGBEncoding;renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=0.98;
renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.PCFSoftShadowMap;renderer.shadowMap.autoUpdate=false;
view.appendChild(renderer.domElement);
const ANISO=Math.min(8,renderer.capabilities.getMaxAnisotropy());
const LC=hex=>new THREE.Color(hex).convertSRGBToLinear();
const scene=new THREE.Scene();
const HORIZON=0xd3e8ee,ZENITH=0x3d86d2;
scene.fog=new THREE.FogExp2(HORIZON,0.0008);
const camera=new THREE.PerspectiveCamera(64,1,0.45,9500);
scene.add(new THREE.HemisphereLight(LC(0xcfe2ff),LC(0x5d6e42),1.15));
const sunDir=new THREE.Vector3(0.52,0.74,0.32).normalize();
const sun=new THREE.DirectionalLight(LC(0xfff0d2),2.15);scene.add(sun);scene.add(sun.target);
sun.shadow.mapSize.set(coarse?1024:2048,coarse?1024:2048);
{const sc=sun.shadow.camera;sc.left=-150;sc.right=150;sc.top=150;sc.bottom=-150;sc.near=10;sc.far=1100;sun.shadow.bias=-0.0005;sun.shadow.normalBias=0.6;}
sun.castShadow=true;
const U={time:{value:0}};

/* =====================================================================
   procedural textures: every surface is painted in code
   ===================================================================== */
const Q=mulberry32(4242);
function tnoise(x,y,px,py,seed){const ix=Math.floor(x),iy=Math.floor(y),fx=x-ix,fy=y-iy,u=fx*fx*(3-2*fx),v=fy*fy*(3-2*fy);
  const x0=((ix%px)+px)%px,x1=(x0+1)%px,y0=((iy%py)+py)%py,y1=(y0+1)%py;
  const a=hash2(x0,y0,seed),b=hash2(x1,y0,seed),c=hash2(x0,y1,seed),d=hash2(x1,y1,seed);return a+(b-a)*u+(c-a)*v+(a-b-c+d)*u*v;}
function tfbm(u,v,px,py,seed,oct){let s=0,a=0.5,n=0;for(let i=0;i<oct;i++){s+=a*tnoise(u*px,v*py,px,py,seed+i*13);n+=a;a*=0.5;px*=2;py*=2;}return s/n;}
// paints a texture pixel by pixel. With helper threads the pixels are worked out there (vars: the values the painter closes over);
// the canvas drawing on top and the colour levelling still happen here, in the order the textures were asked for.
let texN=0;
function canvasTex(W,Hh,pix,draw,norm,vars){const ti=texN++,cv=document.createElement('canvas');cv.width=W;cv.height=Hh;const c=cv.getContext('2d'),t=new THREE.CanvasTexture(cv);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=ANISO;
  const paint=d=>{const im=c.createImageData(W,Hh);if(d)im.data.set(d);else{const e=im.data,col=[0,0,0];let o=0;for(let y=0;y<Hh;y++)for(let x=0;x<W;x++){pix(x/W,y/Hh,col,x,y);e[o]=col[0];e[o+1]=col[1];e[o+2]=col[2];e[o+3]=255;o+=4;}}
    c.putImageData(im,0,0);if(draw)draw(c,W,Hh);
    if(norm){const im2=c.getImageData(0,0,W,Hh),e=im2.data,m=[0,0,0],n=e.length/4;for(let i=0;i<e.length;i+=4){m[0]+=e[i];m[1]+=e[i+1];m[2]+=e[i+2];}
      for(let k=0;k<3;k++)m[k]=127.5/(m[k]/n);for(let i=0;i<e.length;i+=4){e[i]=Math.min(255,e[i]*m[0]);e[i+1]=Math.min(255,e[i+1]*m[1]);e[i+2]=Math.min(255,e[i+2]*m[2]);}c.putImageData(im2,0,0);}
    t.needsUpdate=true;};
  let kit=tnoise.toString()+';'+tfbm.toString()+';';try{if(typeof belly==='function')kit+='const belly='+belly.toString()+';';}catch(_){ }
  const vsig=Object.entries(vars||{}).map(([k,v])=>k+'='+(v&&v.length>8?v.length+':'+v[0]+':'+v[v.length>>1]+':'+v[v.length-1]:JSON.stringify(v))).join(';'),key='tex:'+hstr(pix.toString()+'|'+vsig+'|'+kit+'|'+(draw?draw.toString():'')+'|'+norm)+'_'+W+'x'+Hh;
  const keep=d=>{if(d)CSAVE.set(key,d);return d;},raw=()=>{const im=new Uint8ClampedArray(W*Hh*4),col=[0,0,0];let o=0;for(let y=0;y<Hh;y++)for(let x=0;x<W;x++){pix(x/W,y/Hh,col,x,y);im[o]=col[0];im[o+1]=col[1];im[o+2]=col[2];im[o+3]=255;o+=4;}return im;};
  const hit=CACHED&&CACHED.get(key);if(hit&&hit.length===W*Hh*4){CSAVE.set(key,hit);TEXJOBS.push({paint,p:Promise.resolve(hit)});return t;}
  if(!POOL){paint(keep(raw()));return t;}
  TEXJOBS.push({paint,p:POOL.run({t:'tex',w:W,h:Hh,src:pix.toString(),vars:vars||{},kit}).then(r=>keep(r.d),()=>keep(raw()))});return t;}
// waits for every texture still being painted, then finishes them in order
async function texReady(){const L=TEXJOBS.splice(0);const ds=await Promise.all(L.map(j=>j.p));for(let i=0;i<L.length;i++)L[i].paint(ds[i]);if(POOL)POOL.done();cacheSave();}
function wrapAt(c,S,x,y,m,fn){for(let ox=-1;ox<=1;ox++)for(let oy=-1;oy<=1;oy++){const X=x+ox*S,Y=y+oy*S;if(X<-m||X>S+m||Y<-m||Y>S+m)continue;c.save();c.translate(X,Y);fn();c.restore();}}
function blob(c,S,x,y,r,rgba0){wrapAt(c,S,x,y,r,()=>{const g=c.createRadialGradient(0,0,0,0,0,r);g.addColorStop(0,rgba0);g.addColorStop(1,rgba0.replace(/[\d.]+\)$/,'0)'));c.fillStyle=g;c.beginPath();c.arc(0,0,r,0,7);c.fill();});}
const TX={};
// forest-floor grass: mottled base + thousands of blades + a few fallen leaves
TX.grass=canvasTex(512,512,(u,v,c)=>{const k=tfbm(u,v,6,6,11,4)*0.7+tfbm(u,v,28,28,12,2)*0.3;c[0]=40+k*52;c[1]=70+k*60;c[2]=22+k*28;},
  (c,S)=>{for(let i=0;i<9500;i++){const x=Q()*S,y=Q()*S,a=Q()*6.283,l=5+Q()*11,dry=Q()<0.1;
      c.strokeStyle=dry?`hsl(${42+Q()*18},${35+Q()*20}%,${38+Q()*18}%)`:`hsl(${72+Q()*50},${38+Q()*28}%,${15+Q()*31}%)`;c.lineWidth=0.8+Q()*1.1;
      const ex=Math.cos(a)*l,ey=Math.sin(a)*l;wrapAt(c,S,x,y,18,()=>{c.beginPath();c.moveTo(0,0);c.quadraticCurveTo(ex*0.5-ey*0.18,ey*0.5+ex*0.18,ex,ey);c.stroke();});}
    for(let i=0;i<260;i++){const x=Q()*S,y=Q()*S,a=Q()*6.283,rx=3+Q()*4;c.fillStyle=`hsl(${22+Q()*28},${35+Q()*25}%,${20+Q()*22}%)`;wrapAt(c,S,x,y,10,()=>{c.rotate(a);c.beginPath();c.ellipse(0,0,rx,rx*0.45,0,0,7);c.fill();});}},true);
// leaf litter: brown soil under layers of dead leaves and twigs
TX.litter=canvasTex(512,512,(u,v,c)=>{const k=tfbm(u,v,7,7,21,4)*0.75+tfbm(u,v,36,36,22,2)*0.25;c[0]=50+k*52;c[1]=38+k*42;c[2]=24+k*28;},
  (c,S)=>{for(let i=0;i<3000;i++){const x=Q()*S,y=Q()*S,a=Q()*6.283,rx=5+Q()*8,hh=16+Q()*36,ll=14+Q()*30;
      wrapAt(c,S,x,y,16,()=>{c.rotate(a);c.fillStyle=`hsl(${hh},${28+Q()*34}%,${ll}%)`;c.beginPath();c.moveTo(-rx,0);c.quadraticCurveTo(0,-rx*0.62,rx,0);c.quadraticCurveTo(0,rx*0.62,-rx,0);c.fill();
        c.strokeStyle=`hsla(${hh},30%,${ll*0.55}%,0.8)`;c.lineWidth=0.8;c.beginPath();c.moveTo(-rx,0);c.lineTo(rx,0);c.stroke();});}
    for(let i=0;i<320;i++){const x=Q()*S,y=Q()*S,a=Q()*6.283,l=8+Q()*26;c.strokeStyle=`hsl(${20+Q()*15},25%,${12+Q()*16}%)`;c.lineWidth=1+Q()*1.6;wrapAt(c,S,x,y,36,()=>{c.rotate(a);c.beginPath();c.moveTo(0,0);c.lineTo(l,0);c.stroke();});}
    for(let i=0;i<420;i++){const x=Q()*S,y=Q()*S;c.fillStyle=`hsl(${85+Q()*35},${35+Q()*25}%,${18+Q()*18}%)`;wrapAt(c,S,x,y,6,()=>{c.beginPath();c.arc(0,0,1.2+Q()*2.4,0,7);c.fill();});}},true);
// beach sand: grain + wind ripples
TX.sand=canvasTex(512,512,(u,v,c,x,y)=>{const n=tfbm(u,v,8,8,51,3),g=hash2(x,y,52),rip=Math.sin((v*22+tfbm(u,v,4,4,53,2)*5)*6.283)*0.5+0.5,k=n*0.5+g*0.3+rip*0.2;c[0]=190+k*52;c[1]=170+k*52;c[2]=122+k*54;},
  (c,S)=>{for(let i=0;i<900;i++){const x=Q()*S,y=Q()*S;c.fillStyle=Q()<0.75?`rgba(${70+Q()*50|0},${55+Q()*40|0},${40+Q()*30|0},0.5)`:'rgba(255,250,235,0.8)';c.fillRect(x,y,1+Q()*1.6,1+Q()*1.6);}},true);
// rock: strata, cracks, lichen and moss
TX.rock=canvasTex(512,512,(u,v,c)=>{const n=tfbm(u,v,5,5,41,5),f=tfbm(u,v,7,7,42,4),crack=smooth(0.93,0.995,1-Math.abs(f-0.5)*2),k=n*0.6+tfbm(u,v,2,22,43,3)*0.4,d=1-crack*0.45;c[0]=(86+k*84)*d;c[1]=(82+k*80)*d;c[2]=(74+k*74)*d;},
  (c,S)=>{for(let i=0;i<90;i++)blob(c,S,Q()*S,Q()*S,8+Q()*26,Q()<0.6?'rgba(205,205,170,0.34)':'rgba(190,150,90,0.24)');for(let i=0;i<55;i++)blob(c,S,Q()*S,Q()*S,10+Q()*30,'rgba(70,100,45,0.4)');},true);
// bark: vertical fissures, lichen, moss
TX.bark=canvasTex(256,512,(u,v,c)=>{const f=tfbm(u,v,14,3,31,4),crack=smooth(0.84,0.98,1-Math.abs(f-0.5)*2),k=tfbm(u,v,5,8,32,4)*0.72+tfbm(u,v,40,10,33,2)*0.28,d=1-crack*0.5;c[0]=(92+k*76)*d;c[1]=(74+k*62)*d;c[2]=(54+k*50)*d;},
  (c,W,Hh)=>{for(let i=0;i<46;i++)blob(c,Math.max(W,Hh),Q()*W,Q()*Hh,5+Q()*16,'rgba(196,204,178,0.42)');for(let i=0;i<34;i++)blob(c,Math.max(W,Hh),Q()*W,Q()*Hh,8+Q()*24,'rgba(64,98,40,0.46)');},false);
TX.bark.encoding=THREE.sRGBEncoding;
// neutral fbm: macro variation, grunge, caustics, clouds
TX.noise=canvasTex(256,256,(u,v,c)=>{let n=tfbm(u,v,4,4,61,5);n=Math.max(0,Math.min(1,(n-0.22)/0.56));c[0]=c[1]=c[2]=n*255;},null,false);
// water normals (r,g) + height (b)
{const S=256,hf=new Float32Array(S*S);for(let y=0;y<S;y++)for(let x=0;x<S;x++)hf[y*S+x]=tfbm(x/S,y/S,6,6,71,4);
  TX.wnorm=canvasTex(S,S,(u,v,c,x,y)=>{const xl=hf[y*S+((x+S-1)%S)],xr=hf[y*S+((x+1)%S)],yu=hf[((y+S-1)%S)*S+x],yd=hf[((y+1)%S)*S+x];
    c[0]=Math.max(0,Math.min(255,128+(xr-xl)*1500));c[1]=Math.max(0,Math.min(255,128+(yd-yu)*1500));c[2]=hf[y*S+x]*255;},null,false,{hf,S});}

/* leaf atlas: 4 x 2 tiles. 0 broadleaf cluster, 1 palm frond, 2 fern frond, 3 grass tuft,
   4 small-leaf bush, 5 flowers, 6 reeds, 7 big tropical leaf */
TX.leaf=(function(){const T=512,W=T*4,Hh=T*2,cv=document.createElement('canvas');cv.width=W;cv.height=Hh;const c=cv.getContext('2d');
  function leaf(len,wid,h,s,l){const g=c.createLinearGradient(0,0,0,-len);g.addColorStop(0,`hsl(${h},${s}%,${l*0.72}%)`);g.addColorStop(1,`hsl(${h+7},${s}%,${Math.min(70,l*1.14)}%)`);
    c.fillStyle=g;c.beginPath();c.moveTo(0,0);c.bezierCurveTo(wid,-len*0.25,wid*0.85,-len*0.75,0,-len);c.bezierCurveTo(-wid*0.85,-len*0.75,-wid,-len*0.25,0,0);c.fill();
    c.fillStyle='rgba(0,24,0,0.2)';c.beginPath();c.moveTo(0,0);c.bezierCurveTo(wid,-len*0.25,wid*0.85,-len*0.75,0,-len);c.closePath();c.fill();
    c.strokeStyle=`hsla(${h+12},${s}%,${Math.min(78,l*1.5)}%,0.6)`;c.lineWidth=Math.max(0.8,len*0.028);c.beginPath();c.moveTo(0,-len*0.04);c.lineTo(0,-len*0.94);c.stroke();}
  function tile(i,j,fn){c.save();c.beginPath();c.rect(i*T+6,j*T+6,T-12,T-12);c.clip();c.translate(i*T,j*T);fn();c.restore();}
  tile(0,0,()=>{for(let k=0;k<190;k++){const t=k/190,a=Q()*6.283,rr=Math.sqrt(Q())*T*0.31,x=T/2+Math.cos(a)*rr,y=T/2+Math.sin(a)*rr,len=T*(0.1+Q()*0.07);
      c.save();c.translate(x,y);c.rotate(a+Math.PI/2+(Q()-0.5)*1.7);leaf(len,len*0.37,90+Q()*36,40+Q()*24,13+t*20+Q()*8-Math.sin(a)*4);c.restore();}});
  tile(1,0,()=>{c.strokeStyle='#75802f';c.lineWidth=T*0.016;c.lineCap='round';c.beginPath();c.moveTo(T/2,T*0.985);c.lineTo(T/2,T*0.03);c.stroke();
    for(let k=0;k<54;k++){const t=k/53,y=T*(0.95-0.9*t),L=T*(0.06+0.39*Math.pow(Math.sin(Math.PI*Math.pow(t,0.75)),0.6));
      for(const sd of[-1,1]){c.save();c.translate(T/2,y);c.rotate(sd*(1.12-0.42*t+(Q()-0.5)*0.1));leaf(L,L*0.06+2.2,84+Q()*24,44+Q()*18,22+Q()*14);c.restore();}}});
  tile(2,0,()=>{c.strokeStyle='#5d6b2a';c.lineWidth=T*0.01;c.beginPath();c.moveTo(T/2,T*0.985);c.lineTo(T/2,T*0.04);c.stroke();
    for(let k=0;k<40;k++){const t=k/39,y=T*(0.93-0.88*t),L=T*(0.03+0.38*Math.pow(1-t,0.85)*Math.min(1,t*9+0.35));
      for(const sd of[-1,1]){c.save();c.translate(T/2,y);c.rotate(sd*(1.28-0.3*t));leaf(L,L*0.16+1.5,96+Q()*26,46+Q()*18,24+Q()*13);
        for(let q=1;q<5;q++){c.save();c.translate(0,-L*q/5.2);c.rotate(0.9);leaf(L*0.2,L*0.06+1,100+Q()*20,48,30+Q()*8);c.rotate(-1.8);leaf(L*0.2,L*0.06+1,100+Q()*20,48,22+Q()*8);c.restore();}c.restore();}}});
  tile(3,0,()=>{for(let k=0;k<64;k++){const bx=T/2+(Q()-0.5)*T*0.24,lean=(Q()-0.5)*1.15,h=T*(0.42+Q()*0.52),w=T*(0.011+Q()*0.013),by=T*0.985;
      const tx=bx+Math.sin(lean)*h*0.55,ty=by-h*Math.cos(lean*0.6),cx=bx+Math.sin(lean)*h*0.1,cy=by-h*0.6,hu=68+Q()*46,l=18+Q()*24+k*0.12;
      const g=c.createLinearGradient(0,by,0,ty);g.addColorStop(0,`hsl(${hu},45%,${l*0.5}%)`);g.addColorStop(1,`hsl(${hu-8},${42+Q()*20}%,${l*1.25}%)`);c.fillStyle=g;
      c.beginPath();c.moveTo(bx-w,by);c.quadraticCurveTo(cx-w*0.5,cy,tx,ty);c.quadraticCurveTo(cx+w*0.6,cy,bx+w,by);c.fill();}});
  tile(0,1,()=>{for(let k=0;k<330;k++){const t=k/330,a=Math.PI+Q()*Math.PI,rr=Math.sqrt(Q())*T*0.4,x=T/2+Math.cos(a)*rr,y=T*0.95+Math.sin(a)*rr*1.95,len=T*(0.045+Q()*0.04);
      c.save();c.translate(x,y);c.rotate((Q()-0.5)*2.6);leaf(len,len*0.42,88+Q()*36,40+Q()*22,12+t*22+Q()*8);c.restore();}});
  tile(1,1,()=>{for(let k=0;k<8;k++){const bx=T/2+(Q()-0.5)*T*0.3,h=T*(0.42+Q()*0.48),tx=bx+(Q()-0.5)*T*0.42,ty=T*0.98-h,cx=(bx+tx)/2+(Q()-0.5)*40,cy=T*0.98-h*0.5;
      c.strokeStyle='#3f7a2c';c.lineWidth=3.5;c.beginPath();c.moveTo(bx,T*0.985);c.quadraticCurveTo(cx,cy,tx,ty);c.stroke();
      for(let q=0;q<4;q++){const u=0.2+q*0.18,px=(1-u)*(1-u)*bx+2*u*(1-u)*cx+u*u*tx,py=(1-u)*(1-u)*T*0.985+2*u*(1-u)*cy+u*u*ty;c.save();c.translate(px,py);c.rotate((q%2?1:-1)*(0.9+Q()*0.5));leaf(T*0.075,T*0.022,100+Q()*20,48,26+Q()*10);c.restore();}
      const hu=pick([330,48,0,24,278,345]),wh=hu===0,pr=T*(0.034+Q()*0.016);for(let p=0;p<6;p++){c.save();c.translate(tx,ty);c.rotate(p*1.047);c.fillStyle=wh?`hsl(50,30%,${90+Q()*8}%)`:`hsl(${hu+Q()*10},${70+Q()*20}%,${52+Q()*14}%)`;c.beginPath();c.ellipse(0,-pr,pr*0.55,pr,0,0,7);c.fill();c.restore();}
      c.fillStyle='#ffc21f';c.beginPath();c.arc(tx,ty,pr*0.42,0,7);c.fill();}});
  tile(2,1,()=>{for(let k=0;k<22;k++){const bx=T/2+(Q()-0.5)*T*0.5,lean=(Q()-0.5)*0.5,h=T*(0.6+Q()*0.37),w=T*(0.008+Q()*0.009),by=T*0.985,tx=bx+Math.sin(lean)*h*0.5,ty=by-h,hu=62+Q()*40,l=20+Q()*20;
      const g=c.createLinearGradient(0,by,0,ty);g.addColorStop(0,`hsl(${hu},42%,${l*0.55}%)`);g.addColorStop(1,`hsl(${hu-10},45%,${l*1.3}%)`);c.fillStyle=g;c.beginPath();c.moveTo(bx-w,by);c.quadraticCurveTo(bx-w*0.4,by-h*0.5,tx,ty);c.quadraticCurveTo(bx+w*0.6,by-h*0.5,bx+w,by);c.fill();
      if(k%5===0){c.fillStyle='#5a3a1e';const cy=ty+T*0.02;c.beginPath();c.ellipse(tx,cy+T*0.05,T*0.016,T*0.065,lean*0.5,0,7);c.fill();}}});
  tile(3,1,()=>{const pts=[],M=34,prof=t=>T*0.43*Math.pow(Math.sin(Math.PI*Math.pow(t,0.8)),0.72);
    for(let k=0;k<=M;k++){const t=k/M;pts.push([T/2+prof(t)*(1+(Q()-0.5)*0.05),T*(0.9-0.87*t)]);}for(let k=M;k>=0;k--){const t=k/M;pts.push([T/2-prof(t)*(1+(Q()-0.5)*0.05),T*(0.9-0.87*t)]);}
    const g=c.createLinearGradient(T*0.1,0,T*0.9,0);g.addColorStop(0,'hsl(108,52%,21%)');g.addColorStop(0.5,'hsl(100,55%,34%)');g.addColorStop(1,'hsl(110,50%,24%)');c.fillStyle=g;c.beginPath();pts.forEach((p,i)=>i?c.lineTo(p[0],p[1]):c.moveTo(p[0],p[1]));c.fill();
    c.strokeStyle='rgba(190,225,120,0.32)';c.lineWidth=1.6;for(let k=1;k<40;k++){const t=k/40,y=T*(0.9-0.87*t),w=prof(t);for(const sd of[-1,1]){c.beginPath();c.moveTo(T/2,y);c.quadraticCurveTo(T/2+sd*w*0.5,y-T*0.018,T/2+sd*w*0.98,y-T*0.05);c.stroke();}}
    c.strokeStyle='#b9cf72';c.lineWidth=T*0.02;c.lineCap='round';c.beginPath();c.moveTo(T/2,T*0.985);c.lineTo(T/2,T*0.05);c.stroke();
    c.globalCompositeOperation='destination-out';for(let k=0;k<9;k++){const t=0.15+Q()*0.7,y=T*(0.9-0.87*t),sd=Q()<0.5?-1:1,w=prof(t);c.beginPath();c.moveTo(T/2+sd*w*1.05,y-T*0.055);c.lineTo(T/2+sd*w*(0.25+Q()*0.4),y-T*0.012);c.lineTo(T/2+sd*w*1.05,y-T*0.04+T*0.012);c.fill();}c.globalCompositeOperation='source-over';});
  // bleed leaf colour into transparent texels so mip edges do not go black
  const im=c.getImageData(0,0,W,Hh),d=im.data;for(let i=0;i<d.length;i+=4){if(d[i+3]<8){d[i]=46;d[i+1]=84;d[i+2]=34;d[i+3]=0;}}
  const t=new THREE.DataTexture(new Uint8Array(d.buffer),W,Hh,THREE.RGBAFormat);t.encoding=THREE.sRGBEncoding;t.generateMipmaps=true;t.minFilter=THREE.LinearMipmapLinearFilter;t.magFilter=THREE.LinearFilter;t.anisotropy=Math.min(4,ANISO);t.needsUpdate=true;return t;})();

/* =====================================================================
   materials
   ===================================================================== */
const cutU={uPS:{value:new THREE.Vector2()},uPD:{value:0},uRH:{value:1},uFY:{value:0}};
// see-through hole so nothing between the camera and the character hides them (third person only)
function addCut(sh){sh.uniforms.uPS=cutU.uPS;sh.uniforms.uPD=cutU.uPD;sh.uniforms.uRH=cutU.uRH;sh.uniforms.uFY=cutU.uFY;
  sh.fragmentShader='uniform vec2 uPS;uniform float uPD;uniform float uRH;uniform float uFY;\n'+sh.fragmentShader.replace('void main() {','void main() {\n float vdC=1.0/gl_FragCoord.w;if(vdC<uPD-2.5&&gl_FragCoord.y>uFY){vec2 ddC=(gl_FragCoord.xy-uPS)/uRH;ddC.y*=0.8;float rrC=0.15+0.012*step(0.5,fract((gl_FragCoord.x+gl_FragCoord.y)*0.25));if(dot(ddC,ddC)<rrC*rrC)discard;}');}

// terrain: four ground textures blended per vertex, rock mapped triplanar, caustics under water
const terrMat=new THREE.MeshLambertMaterial({vertexColors:true});
terrMat.onBeforeCompile=sh=>{Object.assign(sh.uniforms,{tGrass:{value:TX.grass},tLitter:{value:TX.litter},tSand:{value:TX.sand},tRock:{value:TX.rock},tMacro:{value:TX.noise},uTime:U.time});
  sh.vertexShader='attribute vec4 splat;varying vec4 vSplat;varying vec3 vWP;varying vec3 vWN;\n'+sh.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvSplat=splat;vWP=position;vWN=normal;');
  sh.fragmentShader='uniform sampler2D tGrass;uniform sampler2D tLitter;uniform sampler2D tSand;uniform sampler2D tRock;uniform sampler2D tMacro;uniform float uTime;varying vec4 vSplat;varying vec3 vWP;varying vec3 vWN;\n'+sh.fragmentShader.replace('#include <map_fragment>',`
    vec2 tp=vWP.xz;
    float macro=texture2D(tMacro,tp*0.0037).r*0.6+texture2D(tMacro,tp*0.021).r*0.4;
    vec3 cg=texture2D(tGrass,tp/17.0).rgb;vec3 cl=texture2D(tLitter,tp/13.0).rgb;vec3 cs=texture2D(tSand,tp/9.0).rgb;
    vec3 an=abs(normalize(vWN));an=an*an;an/=(an.x+an.y+an.z);
    vec3 cr=texture2D(tRock,vWP.zy/23.0).rgb*an.x+texture2D(tRock,tp/23.0).rgb*an.y+texture2D(tRock,vWP.xy/23.0).rgb*an.z;
    vec4 sw=vSplat+vec4(0.0001);
    vec3 det=(cg*sw.x+cl*sw.y+cs*sw.z+cr*sw.w)/(sw.x+sw.y+sw.z+sw.w);
    diffuseColor.rgb*=pow(det*2.0,vec3(2.2))*mix(0.62,1.3,macro);
    if(vWP.y<0.0){float ca=texture2D(tMacro,tp*0.045+uTime*0.021).r*texture2D(tMacro,tp*0.061-uTime*0.017).r;diffuseColor.rgb*=1.0+smoothstep(0.2,0.42,ca)*1.1*smoothstep(-14.0,-0.4,vWP.y);}`);};

// built parts (planks, stone blocks, posts): flat colour + world-space weathering
const partMat=new THREE.MeshLambertMaterial({color:0xffffff});
partMat.onBeforeCompile=sh=>{sh.uniforms.tG={value:TX.noise};
  sh.vertexShader='varying vec3 vPW;varying vec3 vPN;\n'+sh.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvec4 pw4=vec4(transformed,1.0);vec3 pn3=objectNormal;\n#ifdef USE_INSTANCING\npw4=instanceMatrix*pw4;pn3=mat3(instanceMatrix)*pn3;\n#endif\nvPW=(modelMatrix*pw4).xyz;vPN=pn3;');
  sh.fragmentShader='uniform sampler2D tG;varying vec3 vPW;varying vec3 vPN;\n'+sh.fragmentShader.replace('#include <map_fragment>',`
    vec3 anP=abs(normalize(vPN));anP/=(anP.x+anP.y+anP.z);
    float grP=dot(anP,vec3(texture2D(tG,vPW.zy*0.09).r,texture2D(tG,vPW.xz*0.09).r,texture2D(tG,vPW.xy*0.09).r));
    float fineP=texture2D(tG,(vPW.xz+vPW.yy)*0.61).r;
    diffuseColor.rgb*=mix(0.45,1.3,grP)*mix(0.78,1.14,fineP);`);};

const barkMat=new THREE.MeshPhongMaterial({map:TX.bark,bumpMap:TX.bark,bumpScale:1.1,shininess:5,specular:0x0e0e0c});
TX.bark.repeat.set(2,6);
const rockTexMap=TX.rock.clone();rockTexMap.encoding=THREE.sRGBEncoding;rockTexMap.repeat.set(2,2);rockTexMap.needsUpdate=true;
const rockMat=new THREE.MeshPhongMaterial({map:rockTexMap,bumpMap:rockTexMap,bumpScale:0.4,shininess:6,specular:0x111111,color:new THREE.Color(2.5,2.5,2.5)});
// base-building materials: sawn timber (grain runs along u), straw thatch (strands run down the slope), dressed stone
TX.wood=canvasTex(256,256,(u,v,c)=>{const g=tfbm(u,v,3,34,71,4),k=tfbm(u,v,6,6,72,3)*0.3+g*0.7,ln=smooth(0.9,1,1-Math.abs(tfbm(u,v,2,22,73,2)-0.5)*2),d=1-ln*0.38;c[0]=(146+k*92)*d;c[1]=(102+k*72)*d;c[2]=(60+k*50)*d;},null,false);TX.wood.encoding=THREE.sRGBEncoding;
TX.thatch=canvasTex(256,256,(u,v,c)=>{const g=tfbm(u,v,46,3,81,3),k=tfbm(u,v,5,5,82,3)*0.35+g*0.65,band=0.82+0.18*Math.abs(Math.sin(v*Math.PI*5));c[0]=(150+k*84)*band;c[1]=(122+k*72)*band;c[2]=(58+k*46)*band;},null,false);TX.thatch.encoding=THREE.sRGBEncoding;
const woodMat=new THREE.MeshPhongMaterial({map:TX.wood,bumpMap:TX.wood,bumpScale:0.22,shininess:9,specular:0x15120e});
const thatchMat=new THREE.MeshPhongMaterial({map:TX.thatch,bumpMap:TX.thatch,bumpScale:0.7,shininess:2,specular:0x050505});TX.thatch.repeat.set(4,1);
const slabMat=new THREE.MeshPhongMaterial({map:rockTexMap,bumpMap:rockTexMap,bumpScale:0.3,shininess:6,specular:0x111111,color:new THREE.Color(2.3,2.3,2.3)});
const pyrGeo=(function(){let g=new THREE.CylinderGeometry(0,1,1,4,1,true);g.rotateY(Math.PI/4);g.translate(0,0.5,0);g=g.toNonIndexed();g.computeVertexNormals();return g;})();
// rocks and built parts are never see-through: only trunks and foliage open up around the character

// foliage: alpha-tested cards from the leaf atlas, lit as if facing the sky, swaying in the wind
const leafUV=(sx,sy)=>'#include <uv_vertex>\nvUv=vec2((uv.x+aTile.x)*'+sx+',(1.0-uv.y+aTile.y)*'+sy+');';
const LEAF_V_UV=leafUV('0.25','0.5');
const LEAF_V_WIND='#include <begin_vertex>\nfloat wvL=sin(uTime*1.4+instanceMatrix[3][0]*0.13+instanceMatrix[3][2]*0.11)+sin(uTime*2.3+instanceMatrix[3][1]*0.2)*0.5;transformed.x+=wvL*0.03*uv.y;transformed.z+=wvL*0.018*uv.y;';
const leafMat=new THREE.MeshLambertMaterial({map:TX.leaf,alphaTest:0.36,side:THREE.DoubleSide});
leafMat.onBeforeCompile=sh=>{sh.uniforms.uTime=U.time;
  sh.vertexShader='attribute vec2 aTile;uniform float uTime;\n'+sh.vertexShader.replace('#include <uv_vertex>',LEAF_V_UV).replace('#include <begin_vertex>',LEAF_V_WIND)
    .replace('#include <defaultnormal_vertex>','#include <defaultnormal_vertex>\ntransformedNormal=normalMatrix*vec3(0.0,1.0,0.0);')
    .replace('#include <lights_lambert_vertex>','#include <lights_lambert_vertex>\n#ifdef DOUBLE_SIDED\nvLightBack=vLightFront;vIndirectBack=vIndirectFront;\n#endif');};
const leafDepth=new THREE.MeshDepthMaterial({depthPacking:THREE.RGBADepthPacking,map:TX.leaf,alphaTest:0.36,side:THREE.DoubleSide});
leafDepth.onBeforeCompile=sh=>{sh.uniforms.uTime=U.time;sh.vertexShader='attribute vec2 aTile;uniform float uTime;\n'+sh.vertexShader.replace('#include <uv_vertex>',LEAF_V_UV).replace('#include <begin_vertex>',LEAF_V_WIND);};
// Grow a Garden style foliage: soft lumpy balls of leaves, tinted per instance, swaying a little in the wind
function mkPuff(ws,hs){const g=new THREE.SphereGeometry(1,ws,hs),p=g.attributes.position,v=new THREE.Vector3();
  for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i);const n=v.clone().normalize(),k=1+0.085*Math.sin(n.x*5.1+n.y*2.3)*Math.cos(n.z*4.7-n.y*1.9)+0.06*Math.sin(n.x*9.3-n.z*8.1+n.y*6.7);v.multiplyScalar(k);if(v.y<-0.35)v.y=-0.35+(v.y+0.35)*0.6;p.setXYZ(i,v.x,v.y,v.z);}
  g.computeVertexNormals();return g;}
const puffGeo=mkPuff(14,10),puffMid=mkPuff(11,8),puffLo=mkPuff(8,6),puffFar=mkPuff(6,5);   // the same lumpy ball at four levels of detail
// smooth cartoon bark: soft vertical grain, no deep cracks
TX.gbark=canvasTex(128,256,(u,v,c)=>{const n=tfbm(u,v,10,2,941,3),m=tfbm(u,v,3,6,942,2),g=206+n*34+m*16;c[0]=g;c[1]=g*0.97;c[2]=g*0.93;},null,false);TX.gbark.encoding=THREE.sRGBEncoding;
const gbarkMat=new THREE.MeshLambertMaterial({map:TX.gbark});
TX.puff=(function(){const S=256,cv=document.createElement('canvas');cv.width=cv.height=S;const c=cv.getContext('2d'),q=mulberry32(5150);c.fillStyle='#d8d8d8';c.fillRect(0,0,S,S);
  for(let i=0;i<900;i++){const x=q()*S,y=q()*S,r=5+q()*9,l=150+q()*105|0;for(const ox of[-S,0,S])for(const oy of[-S,0,S]){const g=c.createRadialGradient(x+ox-r*0.3,y+oy-r*0.4,1,x+ox,y+oy,r);g.addColorStop(0,'rgb('+(l+30>255?255:l+30)+','+(l+30>255?255:l+30)+','+(l+30>255?255:l+30)+')');g.addColorStop(0.75,'rgb('+l+','+l+','+l+')');g.addColorStop(1,'rgba('+(l-60)+','+(l-60)+','+(l-60)+',0)');c.fillStyle=g;c.beginPath();c.arc(x+ox,y+oy,r,0,7);c.fill();}}
  const t=new THREE.CanvasTexture(cv);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.repeat.set(3,2);t.anisotropy=ANISO;t.encoding=THREE.sRGBEncoding;return t;})();
const puffMat=new THREE.MeshLambertMaterial({map:TX.puff,emissive:new THREE.Color(0x0e1a08)});
puffMat.onBeforeCompile=sh=>{sh.uniforms.uTime=U.time;sh.vertexShader='uniform float uTime;\n'+sh.vertexShader.replace('#include <begin_vertex>',
  '#include <begin_vertex>\n#ifdef USE_INSTANCING\nfloat ph=instanceMatrix[3].x*0.06+instanceMatrix[3].z*0.045;transformed.xz+=vec2(sin(uTime*1.15+ph),cos(uTime*0.9+ph*1.3))*0.035*(position.y+1.0);\n#endif');};
const basicMat=(hex,o)=>new THREE.MeshBasicMaterial(Object.assign({color:LC(hex),toneMapped:false},o||{}));

/* ---------- sky: gradient, sun with halo, drifting noise clouds (display-space shader) ---------- */
const sky=new THREE.Mesh(new THREE.SphereGeometry(7000,32,16),new THREE.ShaderMaterial({side:THREE.BackSide,depthWrite:false,fog:false,
  uniforms:{uSun:{value:sunDir},uZen:{value:new THREE.Color(ZENITH)},uHor:{value:new THREE.Color(HORIZON)},uNoise:{value:TX.noise},uTime:U.time},
  vertexShader:'varying vec3 vDir;void main(){vDir=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}',
  fragmentShader:`uniform vec3 uSun;uniform vec3 uZen;uniform vec3 uHor;uniform sampler2D uNoise;uniform float uTime;varying vec3 vDir;
    void main(){vec3 d=normalize(vDir);float h=max(d.y,0.0);vec3 col=mix(uHor,uZen,pow(h,0.48));
      float sd=max(dot(d,uSun),0.0);col+=vec3(1.0,0.9,0.7)*(pow(sd,7.0)*0.2+pow(sd,90.0)*0.4);
      if(d.y>0.015){vec2 uv=d.xz/(d.y+0.16)*0.3+uTime*vec2(0.0035,0.0018);
        float n=texture2D(uNoise,uv).r*0.55+texture2D(uNoise,uv*2.3+0.31).r*0.3+texture2D(uNoise,uv*5.1+0.7).r*0.15;
        float c=smoothstep(0.5,0.8,n)*smoothstep(0.015,0.2,d.y);
        vec3 cc=mix(vec3(0.72,0.77,0.84),vec3(1.0),smoothstep(0.52,0.86,n)+pow(sd,3.0)*0.35);col=mix(col,cc,c*0.93);}
      col=mix(col,vec3(1.0,0.98,0.92),smoothstep(0.99955,0.9998,sd));
      gl_FragColor=vec4(col,1.0);}`}));
sky.renderOrder=1000;sky.frustumCulled=false;scene.add(sky);   // drawn after the land so hidden sky pixels are never shaded

/* ---------- water: depth-tinted, fresnel sky reflection, sun glitter, shoreline foam ---------- */
const depthTex=(function(){const d=new Uint8Array(NV*NV*2);for(let i=0;i<NV*NV;i++){d[i*2]=Math.max(0,Math.min(255,-H[i]/40*255));d[i*2+1]=(B[i]===OCEAN||B[i]===BEACH||B[i]===ISLET||B[i]===BLACK||B[i]===LAGOON)?255:0;}
  const t=new THREE.DataTexture(d,NV,NV,THREE.LuminanceAlphaFormat);t.unpackAlignment=1;t.magFilter=t.minFilter=THREE.LinearFilter;t.needsUpdate=true;return t;})();
const water=new THREE.Mesh(new THREE.PlaneGeometry(24000,24000),new THREE.ShaderMaterial({transparent:true,depthWrite:false,fog:true,
  uniforms:THREE.UniformsUtils.merge([THREE.UniformsLib.fog,{uDepth:{value:null},uNorm:{value:null},uTime:{value:0},uWorld:{value:WORLD},uSun:{value:sunDir.clone()},
    uZen:{value:new THREE.Color(ZENITH)},uHor:{value:new THREE.Color(HORIZON)},uShallow:{value:new THREE.Color(0x49c8bd)},uDeep:{value:new THREE.Color(0x0c4a7c)}}]),
  vertexShader:`varying vec3 vW;
    #include <fog_pars_vertex>
    void main(){vec4 w=modelMatrix*vec4(position,1.0);vW=w.xyz;vec4 mvPosition=viewMatrix*w;gl_Position=projectionMatrix*mvPosition;
    #include <fog_vertex>
    }`,
  fragmentShader:`uniform sampler2D uDepth;uniform sampler2D uNorm;uniform float uTime;uniform float uWorld;uniform vec3 uSun;uniform vec3 uZen;uniform vec3 uHor;uniform vec3 uShallow;uniform vec3 uDeep;varying vec3 vW;
    #include <fog_pars_fragment>
    void main(){vec2 duv=(vW.xz+uWorld)/(2.0*uWorld);float depth=40.0;float sea=1.0;
      if(duv.x>0.0&&duv.x<1.0&&duv.y>0.0&&duv.y<1.0){vec4 dt=texture2D(uDepth,duv);depth=dt.r*40.0;sea=dt.a;}
      vec2 p=vW.xz;
      vec3 n1=texture2D(uNorm,p*0.021+uTime*vec2(0.012,0.008)).xyz;vec3 n2=texture2D(uNorm,p*0.057+uTime*vec2(-0.017,0.011)).xyz;vec3 n3=texture2D(uNorm,p*0.0061-uTime*vec2(0.004,0.006)).xyz;
      vec2 sl=(n1.xy-0.5)+(n2.xy-0.5)*0.7+(n3.xy-0.5)*0.8;
      float dist=length(cameraPosition-vW);sl*=mix(1.0,0.3,smoothstep(250.0,1600.0,dist));
      vec3 Nw=normalize(vec3(sl.x,0.42,sl.y));
      vec3 V=normalize(cameraPosition-vW);
      float fres=0.03+0.97*pow(1.0-max(dot(V,Nw),0.0),5.0);
      vec3 Rf=reflect(-V,Nw);Rf.y=abs(Rf.y);
      vec3 skyc=mix(uHor,uZen,pow(Rf.y,0.48));
      float sdr=max(dot(Rf,uSun),0.0);float spec=pow(sdr,380.0)*2.2+pow(sdr,36.0)*0.1;
      vec3 body=mix(uShallow,uDeep,smoothstep(0.0,15.0,depth));body=mix(mix(vec3(0.33,0.4,0.27),vec3(0.07,0.2,0.2),smoothstep(0.0,9.0,depth)),body,sea);
      float alpha=mix(0.4,0.97,smoothstep(0.0,7.5,depth));
      vec3 col=mix(body,skyc,fres*0.85)+vec3(1.0,0.95,0.82)*spec;alpha=max(alpha,fres);
      float fn=n2.z*0.6+n1.z*0.4;
      float foam=smoothstep(1.5,0.25,depth+(fn-0.5)*2.4+sin(uTime*1.1+p.x*0.07+p.y*0.09)*0.3)*step(0.03,depth)*smoothstep(0.35,0.6,fn+0.25)*sea;
      col=mix(col,vec3(0.96),foam*0.75);alpha=max(alpha,foam*0.8);
      gl_FragColor=vec4(col,alpha);
      #include <fog_fragment>
    }`}));
water.material.uniforms.uDepth.value=depthTex;water.material.uniforms.uNorm.value=TX.wnorm;water.material.uniforms.uTime=U.time;water.material.toneMapped=false;
water.rotation.x=-Math.PI/2;water.position.y=WATER;water.renderOrder=2;scene.add(water);
{const fl=new THREE.Mesh(new THREE.PlaneGeometry(24000,24000),basicMat(0x1a3a4c,{toneMapped:true}));fl.rotation.x=-Math.PI/2;fl.position.y=-42.2;scene.add(fl);}

