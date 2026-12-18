/* =====================================================================
   gatherable atlas (4 x 4 tiles): the flowers and fungi that need painted detail
   0 hibiscus, 1 heliconia, 2 torch ginger, 3 lotus, 4 pitcher, 5 bat flower, 6 jewel orchid,
   7 silversword, 8 jade vine, 9 titan arum, 10 rafflesia, 11 slipper orchid, 12 turkey tail, 13 bridal veil
   ===================================================================== */
const GT={HIB:0,HELI:1,TORCH:2,LOTUS:3,PITCH:4,BAT:5,JEWEL:6,SILVER:7,JADE:8,TITAN:9,RAFF:10,SLIP:11,TURKEY:12,VEIL:13};
TX.gath=(function(){const T=256,W=T*4,cv=document.createElement('canvas');cv.width=cv.height=W;const c=cv.getContext('2d');
  const tile=(i,fn)=>{c.save();c.beginPath();c.rect((i%4)*T+3,(i>>2)*T+3,T-6,T-6);c.clip();c.translate((i%4)*T,(i>>2)*T);c.lineCap='round';fn();c.restore();};
  const ell=(x,y,rx,ry,rot,fill)=>{c.fillStyle=fill;c.beginPath();c.ellipse(x,y,rx,ry,rot||0,0,7);c.fill();};
  const lg=(x0,y0,x1,y1,a,b)=>{const g=c.createLinearGradient(x0,y0,x1,y1);g.addColorStop(0,a);g.addColorStop(1,b);return g;};
  const rg=(x,y,r,a,b)=>{const g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,a);g.addColorStop(1,b);return g;};
  tile(0,()=>{c.translate(T/2,T/2);for(let k=0;k<5;k++){c.save();c.rotate(k*1.2566);ell(0,-T*0.24,T*0.17,T*0.23,0,rg(0,-T*0.05,T*0.42,'#7a0a18','#f0283a'));c.strokeStyle='rgba(120,0,20,.5)';c.lineWidth=1.5;
      for(let v=-2;v<=2;v++){c.beginPath();c.moveTo(0,-T*0.04);c.quadraticCurveTo(v*T*0.04,-T*0.25,v*T*0.065,-T*0.42);c.stroke();}c.restore();}
    ell(0,0,T*0.06,T*0.06,0,'#4a0510');c.strokeStyle='#f2a0a8';c.lineWidth=5;c.beginPath();c.moveTo(0,0);c.lineTo(T*0.2,-T*0.17);c.stroke();for(let k=0;k<9;k++)ell(T*0.2+(Q()-0.5)*T*0.09,-T*0.17+(Q()-0.5)*T*0.09,3.5,3.5,0,'#ffd84a');});
  tile(1,()=>{c.strokeStyle='#c22a2a';c.lineWidth=6;c.beginPath();c.moveTo(T/2,4);for(let k=0;k<9;k++)c.lineTo(T/2+(k%2?-1:1)*T*0.035,T*0.1+k*T*0.098);c.stroke();
    for(let k=0;k<9;k++){const y=T*0.07+k*T*0.098,sd=k%2?-1:1,L=T*(0.36-k*0.012);c.fillStyle=lg(T/2,y,T/2+sd*L,y,'#d81e2c','#f0432e');c.beginPath();c.moveTo(T/2,y);c.quadraticCurveTo(T/2+sd*L*0.6,y-T*0.05,T/2+sd*L,y-T*0.012);c.quadraticCurveTo(T/2+sd*L*0.55,y+T*0.11,T/2,y+T*0.085);c.fill();
      c.strokeStyle='#f6dd4a';c.lineWidth=3.5;c.beginPath();c.moveTo(T/2+sd*L*0.35,y-T*0.022);c.quadraticCurveTo(T/2+sd*L*0.7,y-T*0.04,T/2+sd*L,y-T*0.012);c.stroke();}});
  tile(2,()=>{c.strokeStyle='#5d8a3a';c.lineWidth=9;c.beginPath();c.moveTo(T/2,T*0.98);c.lineTo(T/2,T*0.48);c.stroke();
    for(let k=0;k<12;k++){c.save();c.translate(T/2,T*0.47);c.rotate(-1.35+k*0.245);ell(0,-T*0.1,T*0.07,T*0.2,0,lg(0,0,0,-T*0.3,'#c21f4a','#f0607c'));c.restore();}
    for(let r=0;r<6;r++){const y=T*0.42-r*T*0.055,w=T*(0.15-r*0.02);for(let k=-2;k<=2;k++)ell(T/2+k*w*0.42,y,w*0.34,T*0.05,0,lg(0,y+T*0.05,0,y-T*0.05,'#d8345c','#ffd0d8'));}});
  tile(3,()=>{const bx=T/2,by=T*0.7;c.strokeStyle='#5d8a3a';c.lineWidth=7;c.beginPath();c.moveTo(bx,by);c.lineTo(bx,T*0.98);c.stroke();
    for(let pass=0;pass<2;pass++)for(let k=0;k<9;k++){const a=-1.3+k*0.325+(pass?0.16:0),L=T*(pass?0.36:0.44);c.save();c.translate(bx,by);c.rotate(a);c.fillStyle=lg(0,0,0,-L,'#fff6f4',pass?'#f58ab0':'#e8609a');
      c.beginPath();c.moveTo(0,0);c.bezierCurveTo(T*0.1,-L*0.3,T*0.085,-L*0.8,0,-L);c.bezierCurveTo(-T*0.085,-L*0.8,-T*0.1,-L*0.3,0,0);c.fill();c.restore();}
    ell(bx,by-T*0.1,T*0.07,T*0.05,0,'#e8c83a');});
  tile(4,()=>{c.strokeStyle='#6a8a3a';c.lineWidth=4;c.beginPath();c.moveTo(T*0.3,4);c.quadraticCurveTo(T*0.2,T*0.2,T*0.42,T*0.3);c.stroke();
    c.fillStyle=lg(T*0.25,0,T*0.78,0,'#8aa63c','#b9c24a');c.beginPath();c.moveTo(T*0.36,T*0.3);c.bezierCurveTo(T*0.3,T*0.5,T*0.22,T*0.8,T*0.42,T*0.95);c.bezierCurveTo(T*0.62,T*1.0,T*0.78,T*0.8,T*0.7,T*0.55);c.bezierCurveTo(T*0.68,T*0.42,T*0.68,T*0.36,T*0.66,T*0.3);c.fill();
    c.globalCompositeOperation='source-atop';for(let k=0;k<70;k++)ell(T*(0.26+Q()*0.5),T*(0.34+Q()*0.6),2+Q()*4,2+Q()*5,Q()*3,'rgba(150,30,40,0.75)');c.globalCompositeOperation='source-over';
    ell(T*0.51,T*0.3,T*0.17,T*0.06,0,'#8a1f2c');ell(T*0.51,T*0.3,T*0.12,T*0.035,0,'#2a0a10');ell(T*0.6,T*0.17,T*0.16,T*0.08,-0.5,'#a8323a');});
  tile(5,()=>{const cx=T/2,cy=T*0.36;c.strokeStyle='#3d5a2c';c.lineWidth=6;c.beginPath();c.moveTo(cx,cy+T*0.05);c.lineTo(cx,T*0.98);c.stroke();
    c.strokeStyle='rgba(40,20,45,.95)';c.lineWidth=1.6;for(let k=0;k<22;k++){const dx=(k-10.5)/10.5;c.beginPath();c.moveTo(cx+dx*T*0.06,cy+T*0.04);c.bezierCurveTo(cx+dx*T*0.3,cy+T*0.25,cx+dx*T*0.46,cy+T*0.4,cx+dx*T*(0.34+Q()*0.12),T*(0.8+Q()*0.17));c.stroke();}
    for(const sd of[-1,1]){c.save();c.translate(cx,cy);c.rotate(sd*0.75);ell(0,-T*0.17,T*0.15,T*0.22,0,rg(0,-T*0.1,T*0.3,'#4a2a55','#1a0d20'));c.restore();c.save();c.translate(cx,cy);c.rotate(sd*1.9);ell(0,-T*0.1,T*0.07,T*0.12,0,'#2a1632');c.restore();}
    for(let k=0;k<9;k++)ell(cx+(Q()-0.5)*T*0.14,cy+(Q()-0.3)*T*0.1,T*0.03,T*0.035,0,k%2?'#3a1f45':'#150a1a');});
  tile(6,()=>{c.translate(T/2,T/2);for(let k=0;k<6;k++){c.save();c.rotate(k*1.047+0.3);const L=T*(0.36+(k%2)*0.08);c.fillStyle=lg(0,0,0,-L,'#23422c','#356a44');
      c.beginPath();c.moveTo(0,0);c.bezierCurveTo(T*0.15,-L*0.3,T*0.13,-L*0.8,0,-L);c.bezierCurveTo(-T*0.13,-L*0.8,-T*0.15,-L*0.3,0,0);c.fill();
      c.strokeStyle='rgba(235,175,80,.9)';c.lineWidth=1.3;c.beginPath();c.moveTo(0,0);c.lineTo(0,-L*0.96);c.stroke();
      for(const sd of[-1,1]){for(let v=1;v<7;v++){c.beginPath();c.moveTo(0,-L*v/7.5);c.quadraticCurveTo(sd*T*0.07,-L*v/7.5-T*0.03,sd*T*0.1*Math.sin(v/7*3.14),-L*v/7.5-T*0.07);c.stroke();}
        c.beginPath();c.moveTo(0,-L*0.05);c.bezierCurveTo(sd*T*0.09,-L*0.3,sd*T*0.08,-L*0.75,0,-L*0.95);c.stroke();}c.restore();}});
  tile(7,()=>{const cx=T/2,cy=T*0.62;for(let k=0;k<40;k++){const a=Math.PI*(0.05+0.9*Q()),L=T*(0.12+Q()*0.2),g=150+Q()*60|0;c.strokeStyle=`rgb(${g},${g+8},${g+4})`;c.lineWidth=2+Q()*2;c.beginPath();c.moveTo(cx,cy);c.lineTo(cx+Math.cos(a)*L*1.1,cy+Math.sin(a)*L*0.8);c.stroke();}
    for(let k=0;k<160;k++){const a=-Math.PI*(0.02+0.96*Q()),L=T*(0.2+Q()*0.22),g=170+Q()*70|0;c.strokeStyle=`rgb(${g},${g+8},${g+4})`;c.lineWidth=2+Q()*2.2;c.beginPath();c.moveTo(cx+(Q()-0.5)*8,cy+(Q()-0.5)*8);c.quadraticCurveTo(cx+Math.cos(a)*L*0.6,cy+Math.sin(a)*L*0.6-6,cx+Math.cos(a)*L,cy+Math.sin(a)*L*1.05);c.stroke();}});
  tile(8,()=>{c.strokeStyle='#5a3a4a';c.lineWidth=3;c.beginPath();c.moveTo(T/2,3);c.lineTo(T/2,T*0.95);c.stroke();
    for(let k=0;k<22;k++){const y=T*0.05+k*T*0.04,sd=k%2?-1:1,L=T*(0.3-k*0.007);c.save();c.translate(T/2,y);c.scale(sd,1);c.fillStyle=lg(0,0,L,L*0.5,'#2fbfa8','#7fe8d0');
      c.beginPath();c.moveTo(0,0);c.bezierCurveTo(L*0.5,-L*0.05,L*0.95,L*0.25,L*0.82,L*0.72);c.bezierCurveTo(L*0.7,L*0.4,L*0.4,L*0.22,0,L*0.2);c.fill();c.restore();}});
  tile(9,()=>{const cx=T/2;c.fillStyle=lg(0,T*0.98,0,T*0.6,'#5a7a3a','#8aa05a');c.fillRect(cx-T*0.05,T*0.72,T*0.1,T*0.27);
    c.fillStyle=lg(0,T*0.8,0,T*0.42,'#7a9a52','#5a1a34');c.beginPath();c.moveTo(cx-T*0.08,T*0.8);for(let k=0;k<=24;k++){const u=k/24;c.lineTo(cx-T*0.42+u*T*0.84,T*0.47-Math.sin(u*Math.PI)*T*0.03+((k%2)?T*0.03:0)+Math.abs(u-0.5)*T*0.06);}c.lineTo(cx+T*0.08,T*0.8);c.fill();
    c.fillStyle=rg(cx,T*0.56,T*0.36,'#8a2648','#4a1028');c.beginPath();c.moveTo(cx-T*0.36,T*0.5);c.quadraticCurveTo(cx,T*0.72,cx+T*0.36,T*0.5);c.quadraticCurveTo(cx,T*0.58,cx-T*0.36,T*0.5);c.fill();
    c.strokeStyle='rgba(40,8,20,.5)';c.lineWidth=1.5;for(let k=0;k<16;k++){const u=k/15;c.beginPath();c.moveTo(cx+(u-0.5)*T*0.14,T*0.78);c.lineTo(cx-T*0.4+u*T*0.8,T*0.5);c.stroke();}
    c.fillStyle=lg(cx-T*0.07,0,cx+T*0.07,0,'#a89a5c','#d8cc8a');c.beginPath();c.moveTo(cx-T*0.07,T*0.62);c.bezierCurveTo(cx-T*0.085,T*0.3,cx-T*0.04,T*0.08,cx,T*0.03);c.bezierCurveTo(cx+T*0.04,T*0.08,cx+T*0.085,T*0.3,cx+T*0.07,T*0.62);c.fill();});
  tile(10,()=>{c.translate(T/2,T/2);for(let k=0;k<5;k++){c.save();c.rotate(k*1.2566);ell(0,-T*0.29,T*0.2,T*0.19,0,rg(0,-T*0.26,T*0.24,'#c24a22','#8a2812'));
      for(let w=0;w<16;w++){const a=Q()*6.283,r=Math.sqrt(Q())*T*0.15;ell(Math.cos(a)*r,-T*0.29+Math.sin(a)*r*0.9,3+Q()*5,2.5+Q()*4,Q()*3,'rgba(255,214,186,0.88)');}c.restore();}
    ell(0,0,T*0.2,T*0.2,0,rg(0,0,T*0.2,'#5a160c','#8a2a14'));for(let w=0;w<26;w++){const a=Q()*6.283,r=T*(0.12+Q()*0.07);ell(Math.cos(a)*r,Math.sin(a)*r,2.5,2.5,0,'rgba(255,220,195,0.85)');}
    ell(0,0,T*0.115,T*0.115,0,'#1e0705');for(let w=0;w<14;w++){const a=w*0.449,r=T*0.05*(w%2?1:0.5);ell(Math.cos(a)*r,Math.sin(a)*r,2.6,2.6,0,'#b5622e');}});
  tile(11,()=>{const cx=T/2,cy=T*0.42;c.strokeStyle='#5a7a34';c.lineWidth=5;c.beginPath();c.moveTo(cx,cy);c.lineTo(cx,T*0.98);c.stroke();
    for(const sd of[-1,1]){c.fillStyle=lg(cx,0,cx+sd*T*0.46,0,'#d8c86a','#5a1a22');c.beginPath();c.moveTo(cx,cy-T*0.03);c.quadraticCurveTo(cx+sd*T*0.3,cy-T*0.06,cx+sd*T*0.47,cy+T*0.09);c.quadraticCurveTo(cx+sd*T*0.28,cy+T*0.04,cx,cy+T*0.04);c.fill();
      for(let k=0;k<14;k++)ell(cx+sd*T*(0.05+k*0.028),cy+T*k*0.004,2,3.4,0,'#4a1420');}
    c.fillStyle='#e8dfa0';c.beginPath();c.moveTo(cx,cy+T*0.02);c.bezierCurveTo(cx+T*0.15,cy-T*0.1,cx+T*0.1,cy-T*0.32,cx,cy-T*0.38);c.bezierCurveTo(cx-T*0.1,cy-T*0.32,cx-T*0.15,cy-T*0.1,cx,cy+T*0.02);c.fill();
    c.strokeStyle='#5a1a22';c.lineWidth=2.4;for(let k=-3;k<=3;k++){c.beginPath();c.moveTo(cx+k*T*0.012,cy);c.quadraticCurveTo(cx+k*T*0.045,cy-T*0.2,cx+k*T*0.012,cy-T*0.35);c.stroke();}
    ell(cx,cy+T*0.16,T*0.085,T*0.14,0,lg(0,cy+T*0.02,0,cy+T*0.3,'#d8a03a','#7a2a22'));ell(cx,cy+T*0.06,T*0.05,T*0.03,0,'#3a1414');});
  tile(12,()=>{const cols=['#efe6d0','#6b4a2e','#c9a878','#5f7080','#3a2e26','#b5703a','#8a6a4a','#d8c8a0','#4a3a30'];
    for(const o of[[T*0.3,T*0.95,T*0.3],[T*0.7,T*0.95,T*0.3],[T*0.5,T*0.9,T*0.42]])for(let k=0;k<cols.length;k++){const r=o[2]*(1-k/cols.length);c.fillStyle=cols[k];c.beginPath();c.moveTo(o[0]-r,o[1]);
      for(let a=0;a<=24;a++){const t=Math.PI+a/24*Math.PI,rr=r*(1+Math.sin(a*1.7+k)*0.04);c.lineTo(o[0]+Math.cos(t)*rr,o[1]+Math.sin(t)*rr*0.95);}c.fill();}});
  tile(13,()=>{const cx=T/2;c.fillStyle='#f6f2e8';c.beginPath();c.moveTo(cx-T*0.05,T*0.2);c.lineTo(cx-T*0.07,T*0.97);c.lineTo(cx+T*0.07,T*0.97);c.lineTo(cx+T*0.05,T*0.2);c.fill();for(let k=0;k<70;k++)ell(cx+(Q()-0.5)*T*0.1,T*(0.25+Q()*0.7),1.6,2.2,0,'rgba(190,185,170,.7)');
    c.strokeStyle='rgba(252,250,244,.97)';c.lineWidth=2.3;const top=T*0.24,bot=T*0.9;
    for(let k=0;k<=12;k++){const u=k/12-0.5;c.beginPath();for(let s=0;s<=10;s++){const v=s/10,y=top+(bot-top)*v,x=cx+u*T*(0.16+0.72*Math.pow(v,0.8))+((s%2)?1:-1)*T*0.012;s?c.lineTo(x,y):c.moveTo(x,y);}c.stroke();}
    for(let s=1;s<=10;s++){const v=s/10,y=top+(bot-top)*v,w=T*(0.16+0.72*Math.pow(v,0.8))/2;c.beginPath();c.moveTo(cx-w,y);for(let k=1;k<=12;k++)c.lineTo(cx-w+2*w*k/12,y+((k%2)?T*0.014:-T*0.006));c.stroke();}
    c.fillStyle=lg(0,T*0.06,0,T*0.26,'#4a4428','#2e2a18');c.beginPath();c.moveTo(cx-T*0.1,T*0.25);c.bezierCurveTo(cx-T*0.11,T*0.12,cx-T*0.05,T*0.06,cx,T*0.055);c.bezierCurveTo(cx+T*0.05,T*0.06,cx+T*0.11,T*0.12,cx+T*0.1,T*0.25);c.fill();ell(cx,T*0.06,T*0.03,T*0.014,0,'#f6f2e8');});
  const im=c.getImageData(0,0,W,W),d=im.data;for(let i=0;i<d.length;i+=4){if(d[i+3]<8){d[i]=120;d[i+1]=104;d[i+2]=92;d[i+3]=0;}}
  const t=new THREE.DataTexture(new Uint8Array(d.buffer),W,W,THREE.RGBAFormat);t.encoding=THREE.sRGBEncoding;t.generateMipmaps=true;t.minFilter=THREE.LinearMipmapLinearFilter;t.magFilter=THREE.LinearFilter;t.anisotropy=Math.min(4,ANISO);t.needsUpdate=true;return t;})();
const GATH_UV=leafUV('0.25','0.25');
const gathMat=new THREE.MeshLambertMaterial({map:TX.gath,alphaTest:0.4,side:THREE.DoubleSide});
gathMat.onBeforeCompile=sh=>{sh.vertexShader='attribute vec2 aTile;\n'+sh.vertexShader.replace('#include <uv_vertex>',GATH_UV)
    .replace('#include <defaultnormal_vertex>','#include <defaultnormal_vertex>\ntransformedNormal=normalMatrix*vec3(0.0,1.0,0.0);')
    .replace('#include <lights_lambert_vertex>','#include <lights_lambert_vertex>\n#ifdef DOUBLE_SIDED\nvLightBack=vLightFront;vIndirectBack=vIndirectFront;\n#endif');};
const gathDepth=new THREE.MeshDepthMaterial({depthPacking:THREE.RGBADepthPacking,map:TX.gath,alphaTest:0.4,side:THREE.DoubleSide});
gathDepth.onBeforeCompile=sh=>{sh.vertexShader='attribute vec2 aTile;\n'+sh.vertexShader.replace('#include <uv_vertex>',GATH_UV);};
const glowMat=new THREE.MeshBasicMaterial({color:0xffffff,toneMapped:false,transparent:true,opacity:0.85,depthWrite:false});
/* ---------- relic auras: the light show around Epic-and-better gatherables ----------
   One draw call of instanced quads; every motion (orbits, rising sparks, spinning runes, lightning, the black hole) runs in the shader.
   aS = width, height, mode, seed · aQ = four numbers whose meaning depends on the mode · aCol/aCol2 = the two colours it plays between.
   modes  0 halo · 1 spinning rays · 2 rising spark · 3 orbiting spark · 4 spark spiralling inward · 5 falling spark · 6 black hole · 7 star flare · 8 wings of light
          10 pillar of light · 11 helix strands · 12 lightning · 13 flame   (upright, turning to face the camera) · 14 beam along any direction
          20 rune circle · 21 vortex · 22 shockwave · 23 accretion disc · 24 halo ring · 25 plain shock ring   (flat discs; 23 and 24 can tilt)
   aF fades one instance out (weapon skills use it).
   Blending adds the colour and darkens by alpha, so alpha 1 with no colour draws true black: that is the hole. */
const relicMat=new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.CustomBlending,blendSrc:THREE.OneFactor,blendDst:THREE.OneMinusSrcAlphaFactor,fog:false,side:THREE.DoubleSide,uniforms:{uTime:U.time},
  vertexShader:`attribute vec3 aC;attribute vec4 aS;attribute vec4 aQ;attribute vec3 aCol;attribute vec3 aCol2;attribute float aF;varying float vF;uniform float uTime;
    varying vec2 vUv;varying vec3 vCol;varying vec3 vCol2;varying float vMode;varying float vSeed;varying float vFade;varying vec4 vQ;
    void main(){vUv=uv;vCol=aCol;vCol2=aCol2;vMode=aS.z;vSeed=aS.w;vFade=1.0;vF=aF;vQ=aQ;vec3 c=aC;vec2 wh=aS.xy;float m=aS.z;
      if(m>19.5){vec3 p=vec3(position.x*wh.x,0.0,position.y*wh.x);
        if(m>22.5){float ca=cos(aQ.x),sa=sin(aQ.x);p=vec3(p.x,-p.z*sa,p.z*ca);float cb=cos(aQ.y),sb=sin(aQ.y);p=vec3(p.x*cb-p.y*sb,p.x*sb+p.y*cb,p.z);}   // only the disc and the halo rings tilt; runes, vortex and shockwaves lie flat
        gl_Position=projectionMatrix*viewMatrix*vec4(c+p,1.0);return;}
      if(m>13.5){vec3 ax=vec3(sin(aQ.x)*cos(aQ.y),sin(aQ.y),cos(aQ.x)*cos(aQ.y)),sd=normalize(cross(ax,cameraPosition-c)+vec3(0.0,0.0001,0.0));
        gl_Position=projectionMatrix*viewMatrix*vec4(c+ax*(position.y+0.5)*wh.y+sd*position.x*wh.x,1.0);return;}   // 14: a beam from c along any direction (yaw aQ.x, pitch aQ.y)
      if(m>9.5){vec2 tc=cameraPosition.xz-c.xz;vec2 r=normalize(vec2(tc.y,-tc.x)+vec2(0.0001,0.0));
        if(m<10.5)wh.x=max(wh.x,length(tc)*0.00012*wh.y);   // tall pillars keep a visible width from far away: the taller, the further they carry
        gl_Position=projectionMatrix*viewMatrix*vec4(c+vec3(r.x*position.x*wh.x,(position.y+0.5)*wh.y,r.y*position.x*wh.x),1.0);return;}
      if(m>1.5&&m<5.5){float h=fract(sin(vSeed*91.7)*43758.5),h2=fract(h*7.31),t=fract(uTime*aQ.z*(0.7+0.6*h)+h*7.0);
        if(m<2.5){float a=h*6.283+t*9.4;float rr=aQ.x*(0.35+0.65*h2)*(1.0-0.45*t);c.x+=cos(a)*rr;c.z+=sin(a)*rr;c.y+=t*aQ.y;vFade=sin(t*3.14159);}
        else if(m<3.5){float a=h*6.283+uTime*aQ.z*(0.6+h);vec3 o=vec3(cos(a),0.0,sin(a))*aQ.x*(0.75+0.5*h2);float ti=aQ.w*(0.5+h2);o=vec3(o.x,-o.z*sin(ti),o.z*cos(ti));float ry=h*12.0;o=vec3(o.x*cos(ry)-o.z*sin(ry),o.y,o.x*sin(ry)+o.z*cos(ry));c+=o;c.y+=aQ.y;}
        else if(m<4.5){float rr=aQ.x*pow(1.0-t,1.5),a=h*6.283+t*14.0;c.x+=cos(a)*rr;c.z+=sin(a)*rr;c.y+=aQ.y+(h2-0.5)*aQ.x*0.9*(1.0-t);vFade=min(1.0,t*6.0)*(0.3+0.7*(1.0-t));wh*=0.4+1.3*(1.0-t);}
        else{float a=h*6.283+t*3.0;c.x+=cos(a)*aQ.x*(0.25+0.75*h2);c.z+=sin(a)*aQ.x*(0.25+0.75*h2);c.y+=aQ.y*(1.0-t);vFade=sin(t*3.14159);}
        wh*=0.6+0.4*sin(uTime*9.0+h*50.0);}
      else if(m<0.5)wh*=1.0+0.07*sin(uTime*2.6+vSeed);
      vec4 mv=viewMatrix*vec4(c,1.0);mv.xy+=position.xy*wh;gl_Position=projectionMatrix*mv;}`,
  fragmentShader:`uniform float uTime;varying vec2 vUv;varying vec3 vCol;varying vec3 vCol2;varying float vMode;varying float vSeed;varying float vFade;varying float vF;varying vec4 vQ;
    float h11(float n){return fract(sin(n*127.1)*43758.5453);}
    float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);float a=h11(i.x+i.y*57.0),b=h11(i.x+1.0+i.y*57.0),c=h11(i.x+(i.y+1.0)*57.0),d=h11(i.x+1.0+(i.y+1.0)*57.0);return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);}
    float fbm(vec2 p){return n2(p)*0.5+n2(p*2.03+7.0)*0.25+n2(p*4.01+3.0)*0.125+n2(p*8.0+1.0)*0.0625;}
    float gs(float x){return exp(-x*x);}
    void O(vec3 c,float a){gl_FragColor=vec4(c,clamp(a,0.0,1.0))*vF;}
    vec3 G(vec3 c,float k){return c*min(k,1.0)+vec3(1.0)*max(0.0,k-1.25)*0.22;}   // keep the tier colour: only the very hottest part goes white
    void main(){vec2 q=vUv-0.5;float d=length(q)*2.0,ang=atan(q.y,q.x),m=vMode,T=uTime;vec3 A=mix(vCol,vCol2,0.5+0.5*sin(T*1.3+vSeed)),W=vec3(1.0);
      if(m>19.5){if(d>1.0)discard;
        if(m<20.5){float N=vQ.z,rot=T*vQ.x,sg=6.2832/N,R=0.84*cos(sg*0.5);
          float r1=smoothstep(0.022,0.0,abs(d-0.95))*(0.4+0.6*step(0.0,sin(ang*24.0+T*1.2))),r2=smoothstep(0.012,0.0,abs(d-0.84));
          float tick=step(0.86,d)*step(d,0.93)*step(0.55,sin(ang*48.0-T*0.8))*0.6;
          float a1=mod(ang+rot,sg)-sg*0.5,a2=mod(ang+rot+sg*0.5,sg)-sg*0.5;
          float p1=smoothstep(0.014,0.0,abs(d*cos(a1)-R)),p2=smoothstep(0.014,0.0,abs(d*cos(a2)-R));
          float r3=smoothstep(0.014,0.0,abs(d-R))*(0.5+0.5*step(0.0,sin(ang*12.0-T*2.0))),r4=smoothstep(0.01,0.0,abs(d-R*0.5));
          float pr=fract(T*0.4+vSeed),pulse=smoothstep(0.07,0.0,abs(d-pr))*(1.0-pr);
          float k=r1+r2+tick+(p1+p2)*0.9+r3+r4*0.7+pulse+max(0.0,1.0-d)*0.14;O(G(A,k)*vQ.w,min(k,1.0)*0.8);return;}
        if(m<21.5){float a=ang*vQ.x+log(d+0.03)*vQ.y-T*vQ.z,arm=pow(0.5+0.5*cos(a),2.5);
          float dust=fbm(vec2(cos(ang),sin(ang))*2.5+vec2(d*5.0-T*0.4,vSeed)),fall=pow(1.0-d,1.4),core=pow(max(0.0,1.0-d*3.0),2.0);
          float k=(arm*(0.5+dust)+dust*0.25)*fall*1.5+core*1.5;O((G(mix(vCol,vCol2,clamp(d+0.3*sin(T+ang),0.0,1.0)),k*1.1)+W*core*0.35)*vQ.w,min(k,1.0)*0.8);return;}
        if(m<22.5){float r=fract(T*vQ.x+vSeed),r2=fract(r+0.5);
          float k=gs((d-r)/0.035)*(1.0-r)*smoothstep(0.0,0.1,r)+gs((d-r2)/0.035)*(1.0-r2)*smoothstep(0.0,0.1,r2);O(G(A,k*1.2)*vQ.w,min(k,1.0)*0.8);return;}
        if(m<23.5){float rin=0.40,band=smoothstep(rin-0.03,rin+0.02,d)*pow(1.0-smoothstep(rin,1.0,d),1.2);
          float a=ang-T*vQ.z+log(d)*5.0,n=fbm(vec2(cos(a),sin(a))*2.2+d*7.0),streak=pow(0.5+0.5*cos(a*3.0+n*4.0),2.0);
          float hot=pow(1.0-smoothstep(rin,rin+0.25,d),2.0),dop=0.55+0.45*cos(ang-1.1);
          float k=band*(0.35+n*1.1+streak*0.6)*dop*1.7;O((G(mix(vCol2,vCol,n),k)+W*hot*band*0.9*dop)*vQ.w,min(k,1.0)*0.8);return;}
        if(m>24.5){float k=gs((d-0.86)/0.07)*1.3+pow(d,3.0)*0.3*step(d,0.86);O(G(A,k)*vQ.w,min(k,1.0)*0.7);return;}
        float sp=T*vQ.z;float k=gs((d-0.9)/0.022)*1.6+smoothstep(0.012,0.0,abs(d-0.78))*(0.3+0.7*step(0.0,sin(ang*16.0+sp*4.0)))+smoothstep(0.01,0.0,abs(d-0.97))*step(0.3,sin(ang*40.0-sp*6.0))*0.6;
        k*=0.8+0.2*sin(T*3.0+vSeed);O(G(A,k)*vQ.w,min(k,1.0)*0.8);return;}
      if(m>9.5){float y=vUv.y,bx=abs(vUv.x-0.5)*2.0;
        if(m<10.5){float fade=smoothstep(0.0,0.02,y)*pow(1.0-y,vQ.x),core=pow(max(0.0,1.0-bx),4.5),soft=pow(max(0.0,1.0-bx),1.35);
          float n=n2(vec2(vUv.x*7.0+vSeed,y*vQ.y-T*vQ.z)),n3=n2(vec2(vUv.x*19.0+vSeed*3.0,y*vQ.y*2.7-T*vQ.z*1.9));
          float k=(core*1.5+soft*(0.3+n*0.8+n3*n3*0.9))*fade;
          O((mix(vCol,vCol2,clamp(y*0.8+0.2*sin(T*2.0-y*9.0),0.0,1.0))*soft*(0.45+n*0.75)+W*core*0.6)*fade*vQ.w,min(k,1.0)*0.75);return;}
        if(m<11.5){float fade=smoothstep(0.0,0.04,y)*pow(1.0-y,1.1),k=0.0;
          for(int i=0;i<3;i++){if(float(i)>=vQ.z)break;float ph=y*vQ.x-T*vQ.y+float(i)*6.2832/vQ.z+vSeed,xs=0.5+0.42*sin(ph),dep=0.5+0.5*cos(ph);k+=gs((vUv.x-xs)/(0.035+0.03*dep))*(0.3+0.7*dep);}
          k*=fade;O(G(A,k*1.15)*vQ.w,min(k,1.0)*0.8);return;}
        if(m<12.5){float tt=T*vQ.y+vSeed*13.0,ts=floor(tt),fr=fract(tt),on=step(0.4,h11(ts+vSeed*3.0));
          float x=0.5+(n2(vec2(y*vQ.x,ts*7.31+vSeed))-0.5)*0.75*sin(y*3.1416)+(n2(vec2(y*vQ.x*3.3,ts*3.17))-0.5)*0.2;
          float k=pow(0.018/(abs(vUv.x-x)+0.018),1.6)*on*(1.0-fr*fr)*smoothstep(0.0,0.05,y)*smoothstep(1.0,0.9,y)*smoothstep(1.0,0.7,bx);O(G(A*0.75+0.3,k)*vQ.w,min(k,1.0)*0.8);return;}
        if(m>13.5){float fade=smoothstep(0.0,0.04,y)*smoothstep(1.0,0.85,y),core=pow(max(0.0,1.0-bx),5.0),soft=pow(max(0.0,1.0-bx),1.6),n=n2(vec2(vUv.x*6.0+vSeed,y*14.0-T*vQ.z));
          float k=(core*1.5+soft*(0.35+n*0.9))*fade;O((vCol*soft*(0.4+n*0.8)*(1.0-core)+vCol2*core)*fade,min(k,1.0)*0.85);return;}   // vCol = the glow, vCol2 = the core (black gives a dark beam)
        float n=fbm(vec2(vUv.x*3.0+vSeed,y*2.6-T*1.9)),shape=(1.0-bx*bx)*pow(1.0-y,1.15),f=smoothstep(0.32,0.95,(n*1.35+0.4)*shape*1.25);
        O((mix(vCol,vCol2,f*f*f)*f+W*pow(f,7.0)*0.2)*vQ.w,f*0.85);return;}
      if(m>5.5&&m<6.5){float rh=0.30,core=smoothstep(rh,rh*0.93,d),ring=gs((d-rh*1.07)/0.016),gl=pow(max(0.0,1.0-(d-rh)/(1.0-rh)),3.2)*step(rh*0.9,d);
        float a=ang+2.2/(d+0.15)-T*0.9,n=fbm(vec2(cos(a),sin(a))*2.0+d*4.0),k=gl*(0.35+n*1.3);
        O((G(mix(vCol,vCol2,n),k*1.1)+W*ring*1.6*(0.7+0.3*sin(ang*2.0+T*3.0)))*(1.0-core),max(core,min(k,1.0)*0.6+ring*0.3));return;}
      if(m>7.5){vec2 p=vec2(abs(q.x),q.y+0.3)*2.0;float r=length(p),a=atan(p.y,p.x)-0.09*sin(T*1.7+vSeed),u=clamp((a+0.35)/1.55,0.0,1.0);
        float env=smoothstep(0.0,0.1,u)*smoothstep(1.0,0.9,u),len=(0.42+0.58*smoothstep(0.0,0.8,u))*(1.0-0.3*smoothstep(0.8,1.0,u)),fe=0.3+0.7*pow(abs(sin(u*30.0)),0.45);
        float body=smoothstep(len,len*0.3,r)*smoothstep(0.04,0.16,r),tip=gs((r-len*0.92)/0.05)*0.7,k=env*(body*fe*1.15+tip*fe)*(0.85+0.15*sin(T*2.4+r*9.0));
        O(mix(vCol2,vCol,smoothstep(0.15,0.85,r/len))*min(k,1.0)*vQ.w,min(k,1.0)*0.8);return;}
      if(m>6.5){float e=max(0.0,1.0-d),core=pow(e,2.5),star=0.006/(abs(q.x)*abs(q.y)+0.006)*e;vec2 r=vec2(q.x+q.y,q.x-q.y)*0.7071;
        float star2=0.004/(abs(r.x)*abs(r.y)+0.004)*max(0.0,1.0-d*1.4)*0.5,streak=exp(-abs(q.y)*70.0)*pow(max(0.0,1.0-abs(q.x)*2.0),1.5);
        float k=(core*1.4+star*0.8+star2+streak*1.2)*(0.75+0.25*sin(T*5.0+vSeed));O((A*0.8+W*0.25)*min(k,1.2)*vQ.w,min(k,1.0)*0.75);return;}
      if(m>1.5){float core=max(0.0,1.0-d),star=0.012/(abs(q.x)*abs(q.y)+0.012),k=(star*core*1.2+pow(core,3.0)*1.6)*vFade;O((A*0.9+0.25)*min(k,1.2),min(k,1.0)*0.7);return;}
      if(m>0.5){float n=vQ.x,r1=pow(abs(sin(ang*n*0.5+T*vQ.y)),10.0),r2=pow(abs(sin(ang*n*0.25-T*vQ.y*0.6+1.0)),22.0)*1.4;
        float shim=0.6+0.4*sin(ang*5.0-T*vQ.y*2.3+d*6.0),fall=pow(max(0.0,1.0-d),1.6),core=pow(max(0.0,1.0-d*2.2),2.0);
        float k=(r1*0.7+r2)*shim*fall+core*0.8;O(G(A,k)*vQ.w,min(k,1.0)*0.55*min(vQ.w,1.0));return;}
      float k=pow(max(0.0,1.0-d),1.5)*(0.8+0.2*sin(T*2.6+vSeed))*vQ.w;O(A*min(k,1.2),min(k,1.0)*0.8);}`});
// rarity aura: camera-facing additive halo, coloured per instance, gently pulsing
const quadGeo=new THREE.PlaneGeometry(1,1);
const auraMat=new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.CustomBlending,blendSrc:THREE.OneFactor,blendDst:THREE.OneMinusSrcAlphaFactor,fog:false,side:THREE.DoubleSide,uniforms:{uTime:U.time},
  vertexShader:`uniform float uTime;varying vec2 vUv;varying vec3 vCol;varying float vPh;varying float vMode;varying float vFade;
    void main(){vUv=uv;vCol=vec3(1.0);vMode=length(instanceMatrix[2].xyz);vFade=1.0;
    #ifdef USE_INSTANCING_COLOR
    vCol=instanceColor;
    #endif
    vec4 c=instanceMatrix*vec4(0.0,0.0,0.0,1.0);float sx=length(instanceMatrix[0].xyz),sy=length(instanceMatrix[1].xyz);vPh=c.x*0.37+c.z*0.21+c.y*0.13;
    if(vMode>3.5){vec4 w=modelMatrix*vec4(c.xyz+vec3(position.x*sx,0.0,position.y*sx),1.0);gl_Position=projectionMatrix*viewMatrix*w;return;}
    vec2 sz=vec2(sx,sy);
    if(vMode>2.5){float h=fract(sin(vPh*91.7)*43758.5),t=fract(uTime*(0.2+h*0.24)+h*9.0);c.y+=t*sy;c.x+=sin(t*6.283+h*40.0)*0.5;c.z+=cos(t*5.1+h*23.0)*0.5;
      vFade=sin(t*3.14159);sz=vec2(sx)*(0.55+0.45*sin(uTime*9.0+h*50.0));}
    else if(vMode<1.5)sz*=1.0+0.07*sin(uTime*2.6+vPh);
    vec4 mv=viewMatrix*modelMatrix*c;mv.xy+=position.xy*sz;gl_Position=projectionMatrix*mv;}`,
  fragmentShader:`uniform float uTime;varying vec2 vUv;varying vec3 vCol;varying float vPh;varying float vMode;varying float vFade;
    void main(){vec2 q=vUv-0.5;float d=length(q)*2.0;
      // 4 = rune ring lying on the ground: two counter-rotating dashed circles and a pulse that keeps expanding
      if(vMode>3.5){if(d>1.0)discard;float ang=atan(q.y,q.x);float outer=smoothstep(0.07,0.0,abs(d-0.88))*(0.5+0.5*step(0.0,sin(ang*10.0+uTime*1.4)));
        float inner=smoothstep(0.05,0.0,abs(d-0.62))*(0.45+0.55*step(0.0,sin(ang*6.0-uTime*2.0)));float r=fract(uTime*0.45+vPh);float pulse=smoothstep(0.09,0.0,abs(d-r*0.95))*(1.0-r);
        float k=outer+inner*0.7+pulse+max(0.0,1.0-d)*0.16;gl_FragColor=vec4((vCol*2.2+vec3(0.1))*k,min(1.0,k)*0.5);return;}
      // 3 = sparkle: a four-point star that twinkles while it rises
      if(vMode>2.5){float core=max(0.0,1.0-d);float star=0.012/(abs(q.x)*abs(q.y)+0.012);float k=(star*core*1.2+pow(core,3.0)*1.6)*vFade;gl_FragColor=vec4((vCol*1.5+vec3(0.75))*k,min(1.0,k)*0.3);return;}
      // 2 = loot beam: a soft column of light that fades upward and shimmers
      if(vMode>1.5){float bx=abs(vUv.x-0.5)*2.0;float b=pow(max(0.0,1.0-bx),2.4)*smoothstep(0.0,0.06,vUv.y)*pow(1.0-vUv.y,1.3)*(0.72+0.28*sin(vUv.y*20.0-uTime*4.0+vPh));gl_FragColor=vec4((vCol*2.2+vec3(0.2))*b*0.85,min(1.0,b)*0.45);return;}
      // 1 = halo
      float a=pow(max(0.0,1.0-d),1.35);float ring=smoothstep(0.14,0.0,abs(d-0.74))*0.3;float p=0.78+0.22*sin(uTime*2.6+vPh);
      float k=(a*1.2+ring*1.4)*p;gl_FragColor=vec4((vCol*2.3+vec3(0.1))*k,min(1.0,k)*0.62);}`});

/* =====================================================================
   animal skins. u wraps the body (0.25 = belly, 0.75 = spine), v runs nose to tail
   ===================================================================== */
const belly=(u,a,b)=>{const d=Math.abs(u-0.25);return smooth(a,b,Math.min(d,1-d));};   // 1 on the belly, 0 on the back
const ATX={};
ATX.tiger=canvasTex(256,256,(u,v,c)=>{const bw=belly(u,0.2,0.08),n=tfbm(u,v,8,8,201,3);c[0]=lerp(206+n*30,244,bw);c[1]=lerp(118+n*30,238,bw);c[2]=lerp(34+n*16,226,bw);},
  (c,S)=>{c.fillStyle='#17110d';for(let k=0;k<22;k++){const y=(k+0.5)/22*S+(Q()-0.5)*6,th=3+Q()*5,cx=0.75*S+(Q()-0.5)*30,hw=S*(0.2+Q()*0.14),j1=(Q()-0.5)*10,j2=(Q()-0.5)*10,fork=Q()<0.5;
      wrapAt(c,S,cx,y,S*0.4,()=>{c.beginPath();c.moveTo(-hw,j1);c.quadraticCurveTo(0,-th-j2,hw,j2);c.quadraticCurveTo(0,th,-hw,j1);c.fill();
        if(fork){c.beginPath();c.moveTo(-hw*0.2,0);c.quadraticCurveTo(hw*0.3,th*2.2,hw*0.8,th*3);c.quadraticCurveTo(hw*0.3,th*3.4,-hw*0.2,0);c.fill();}});}},false);
ATX.boar=canvasTex(256,256,(u,v,c)=>{const n=tfbm(u,v,10,10,211,3);c[0]=52+n*40;c[1]=40+n*30;c[2]=30+n*24;},
  (c,S)=>{for(let k=0;k<2600;k++){const x=Q()*S,y=Q()*S,l=7+Q()*12,g=Q()<0.25?90+Q()*50:14+Q()*26;c.strokeStyle=`rgba(${g|0},${g*0.8|0},${g*0.62|0},0.8)`;c.lineWidth=0.9+Q();c.beginPath();c.moveTo(x,y);c.lineTo(x+(Q()-0.5)*3,y+l);c.stroke();}},false);
ATX.croc=canvasTex(256,256,(u,v,c)=>{const bw=belly(u,0.19,0.09),n=tfbm(u,v,7,7,221,3);c[0]=lerp(58+n*44,214,bw);c[1]=lerp(72+n*42,204,bw);c[2]=lerp(40+n*26,150,bw);},
  (c,S)=>{for(let y=0;y<S;y+=16)for(let x=0;x<S;x+=16){c.strokeStyle='rgba(18,26,12,.55)';c.lineWidth=2;c.strokeRect(x+1,y+1,14,14);c.fillStyle='rgba(190,200,140,.16)';c.fillRect(x+4,y+4,7,7);}
    for(let k=0;k<26;k++){const y=Q()*S;c.fillStyle='rgba(16,22,10,.42)';c.fillRect(S*0.5,y,S*0.5,10+Q()*16);}},false);
ATX.komodo=canvasTex(256,256,(u,v,c)=>{const bw=belly(u,0.2,0.1),n=tfbm(u,v,9,9,231,4);c[0]=lerp(84+n*46,150,bw);c[1]=lerp(76+n*42,138,bw);c[2]=lerp(64+n*36,112,bw);},
  (c,S)=>{for(let k=0;k<4200;k++){c.fillStyle=Q()<0.3?'rgba(200,190,160,.35)':'rgba(20,18,14,.45)';c.beginPath();c.arc(Q()*S,Q()*S,0.8+Q()*1.3,0,7);c.fill();}},false);
ATX.cobra=canvasTex(256,256,(u,v,c)=>{const bw=belly(u,0.16,0.08),n=tfbm(u,v,8,8,241,3);c[0]=lerp(104+n*40,226,bw);c[1]=lerp(92+n*36,214,bw);c[2]=lerp(52+n*24,160,bw);},
  (c,S)=>{c.strokeStyle='rgba(24,20,10,.38)';c.lineWidth=1.2;for(let k=-S;k<S*2;k+=9){c.beginPath();c.moveTo(k,0);c.lineTo(k+S,S);c.stroke();c.beginPath();c.moveTo(k+S,0);c.lineTo(k,S);c.stroke();}
    c.strokeStyle='rgba(236,226,176,.55)';c.lineWidth=5;for(let y=14;y<S;y+=36){c.beginPath();c.moveTo(S*0.42,y+10);c.lineTo(S*0.75,y);c.lineTo(S*1.08,y+10);c.stroke();}},false);
ATX.shark=canvasTex(128,128,(u,v,c)=>{const bw=belly(u,0.24,0.15),n=tfbm(u,v,6,6,251,3);c[0]=lerp(78+n*18,238,bw);c[1]=lerp(94+n*18,240,bw);c[2]=lerp(110+n*18,238,bw);},null,false);
// fur and scales: the skin texture doubles as a bump map; reptiles and the shark get a wet sheen
const AMAT={},ASHINE={tiger:[0.05,14,0x2a2218],boar:[0.09,8,0x1a1612],croc:[0.16,34,0x3a4030],komodo:[0.14,26,0x34302a],cobra:[0.08,48,0x4a4636],shark:[0.02,70,0x6a7480]};
for(const k in ATX){ATX[k].encoding=THREE.sRGBEncoding;const a=ASHINE[k];AMAT[k]=new THREE.MeshPhongMaterial({map:ATX[k],bumpMap:ATX[k],bumpScale:a[0],shininess:a[1],specular:a[2]});}
const bodyGeo=new THREE.SphereGeometry(1,26,18);bodyGeo.rotateX(Math.PI/2);                 // ellipsoid whose poles point along z (nose/tail)
const limbGeo=new THREE.CylinderGeometry(1,0.78,1,14);limbGeo.translate(0,-0.5,0);          // hangs from its pivot
const coneGeo=new THREE.CylinderGeometry(0,1,1,8);
const noseMat=new THREE.MeshPhongMaterial({color:LC(0x1a1412),shininess:60,specular:0x555555}),glintMat=new THREE.MeshBasicMaterial({color:0xffffff}),clawMat=new THREE.MeshPhongMaterial({color:LC(0x2a2420),shininess:30});
const eyeMat=new THREE.MeshBasicMaterial({color:LC(0x0c0a08)}),toothMat=new THREE.MeshLambertMaterial({color:LC(0xf2ecd8)}),mouthMat=new THREE.MeshLambertMaterial({color:LC(0x9a3a44)});

