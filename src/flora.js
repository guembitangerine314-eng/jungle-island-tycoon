/* ---------- 80-species roster: helpers ---------- */
const fTop=(x,y,z,h,l,ry)=>[x+Math.sin(l)*Math.sin(ry)*h,y+Math.cos(l)*h,z+Math.sin(l)*Math.cos(ry)*h];
function fStk(p,x,y,z,h,r,col,l,ry){p('stem',x,y,z,r,h,r,col,ry||0,l||0,0,0.95);return fTop(x,y,z,h,l||0,ry||0);}
// n petals radiating from a centre: tilt>0 cups them upward, tilt<0 lets them droop
function fPet(p,x,y,z,n,len,wid,col,tilt,ry0,th){const h=len*0.5,ct=Math.cos(tilt);for(let k=0;k<n;k++){const a=(ry0||0)+k*6.2832/n;
  p('sph',x+Math.cos(a)*h*ct,y+Math.sin(tilt)*h,z+Math.sin(a)*h*ct,h,th||0.07,wid*0.5,col,-a,0,tilt);}}
function fBush(p,x,y,z,n,rad,h,col,q,sz){for(let i=0;i<n;i++){const a=q()*6.283,d=q()*rad,s=(sz||2)*(0.8+q()*0.4);
  p('card',x+Math.cos(a)*d,y+h*(0.25+q()*0.55),z+Math.sin(a)*d,s*1.1,s,1,col,q()*6.283,(q()-0.5)*0.9,0,0.85+q()*0.3,4);}}
function fMush(p,x,y,z,h,sr,cr,ch,sc,cc){gC(p,x,y+h/2,z,sr,h,sc);gS(p,x,y+h,z,cr,ch,cr,cc);}
function fRos(p,x,y,z,n,w,len,tile,col,tilt,q){for(let k=0;k<n;k++)gL(p,x,y,z,w,len,tile,col,k*6.283/n+q()*0.4,-(tilt+q()*0.25));}
function fRing(p,x,y,z,n,r,s,col){for(let k=0;k<n;k++){const a=k*6.2832/n;gS(p,x+Math.cos(a)*r,y,z+Math.sin(a)*r,s,s,s,col);}}
const LEG='Island legend',G_OLD=SPECIES.length;
SPECIES.push(
 // ---- common
 {nm:"Moss Clump",sci:'Leucobryum glaucum',top:1.6,bio:[DEEP,HIGH,SWAMP,JUNGLE],fact:"Pincushion moss grows in soft domes on wet rocks and logs. It holds water like a sponge.",
  draw(p,x,y,z,q){p('rock',x,y+0.35,z,1.8,0.9,1.5,0x8a8a80,q()*6);for(let k=0;k<7;k++){const a=q()*6.283,d=q()*1.2;gS(p,x+Math.cos(a)*d,y+0.85+q()*0.25,z+Math.sin(a)*d,0.55+q()*0.3,0.38,0.55+q()*0.3,gP(q,[0x6f9a3a,0x8aae4a,0x5f8a32]));}}},
 {nm:"Wild Chili",sci:'Capsicum frutescens',top:2.8,bio:[GRASS,JUNGLE,PLATEAU],fact:"Small, fiery bird's-eye chillies. Birds spread the seeds because they cannot feel the heat.",
  draw(p,x,y,z,q){fStk(p,x,y,z,1.4,0.12,0x6a8a3a);fBush(p,x,y+0.6,z,7,1.1,1.8,0xb6e08a,q,1.4);
   for(let k=0;k<11;k++){const a=q()*6.283,d=0.3+q()*0.9;gK(p,x+Math.cos(a)*d,y+1.1+q()*1.1,z+Math.sin(a)*d,0.11,0.6,k%4?0xe8281a:0xff8a1a,q()*6,3.0);}}},
 {nm:"Morning Glory",sci:'Ipomoea indica',top:1.9,bio:[BEACH,GRASS,ISLET,JUNGLE],fact:"Blue trumpet flowers that open at dawn and wilt by the afternoon.",
  draw(p,x,y,z,q){fRos(p,x,y,z,7,1.5,2.6,7,0xd6ecb8,1.05,q);for(let k=0;k<6;k++){const a=q()*6.283,d=0.4+q()*1.1,px=x+Math.cos(a)*d,pz=z+Math.sin(a)*d,py=y+0.7+q()*0.8;
   gK(p,px,py,pz,0.5,0.6,0x5a6cff,0,Math.PI);gS(p,px,py+0.3,pz,0.47,0.04,0.47,0x8a7aff);gS(p,px,py+0.32,pz,0.12,0.05,0.12,0xffffff);}}},
 // ---- rare
 {nm:"Bird's-nest Fern",sci:'Asplenium nidus',top:4.6,bio:[DEEP,JUNGLE,HIGH],fact:"Grows high in trees as a giant green basket that catches falling leaves for food.",
  draw(p,x,y,z,q){p('stem',x,y-0.2,z,0.75,1.5,0.75,0x7a5a3a,0,0,0,0.8);fRos(p,x,y+1.2,z,13,1.3,4.2,7,0xc8ec8a,0.3,q);}},
 {nm:"Passion Flower",sci:'Passiflora edulis',top:3.8,bio:[JUNGLE,GRASS,PLATEAU],fact:"The flower looks like a clock face. The fruit is the purple passion fruit.",
  draw(p,x,y,z,q){p('stem',x,y,z,0.16,3,0.16,0x8a6a4a);fBush(p,x,y+0.4,z,8,1.2,2.6,0xa8d878,q,1.4);
   for(let k=0;k<3;k++){const a=k*2.1+q(),fx=x+Math.cos(a)*1.1,fz=z+Math.sin(a)*1.1,fy=y+2.1+k*0.4;fPet(p,fx,fy,fz,10,1.3,0.32,0xffffff,0.25,q());
    for(let j=0;j<16;j++){const b=j*0.3927;gC(p,fx+Math.cos(b)*0.38,fy+0.07,fz+Math.sin(b)*0.38,0.025,0.06,0x5a2a8a,-b,0,1.45);}gS(p,fx,fy+0.12,fz,0.18,0.14,0.18,0xd8e85a);}
   for(let k=0;k<3;k++)gS(p,x+(q()-0.5)*1.6,y+1.2+q()*0.8,z+(q()-0.5)*1.6,0.32,0.36,0.32,0x5a2a4a);}},
 {nm:"Rambutan",sci:'Nephelium lappaceum',top:3.8,bio:[JUNGLE,DEEP],fact:"Its name means hairy in Malay. Inside the spiky red skin is sweet white flesh.",
  draw(p,x,y,z,q){fStk(p,x,y,z,1.8,0.22,0x7a5a3a);fBush(p,x,y+1,z,10,1.4,2.6,0x8ac860,q,1.8);
   for(let c=0;c<3;c++){const a=c*2.1+q(),cx=x+Math.cos(a)*1.2,cz=z+Math.sin(a)*1.2;for(let k=0;k<5;k++){const fx=cx+(q()-0.5)*0.6,fy=y+1.6+q()*0.7,fz=cz+(q()-0.5)*0.6;
    gS(p,fx,fy,fz,0.24,0.28,0.24,0xe82a2a);for(let j=0;j<4;j++)gK(p,fx+(q()-0.5)*0.3,fy+(q()-0.5)*0.3,fz+(q()-0.5)*0.3,0.04,0.2,0x9ae04a,q()*6,q()*6);}}}},
 {nm:"Mangosteen",sci:'Garcinia mangostana',top:3.8,bio:[DEEP,JUNGLE],fact:"Called the queen of fruits. A thick purple rind hides snow-white segments.",
  draw(p,x,y,z,q){fStk(p,x,y,z,1.8,0.24,0x5a3e28);fBush(p,x,y+1,z,10,1.4,2.6,0x3f7a3a,q,1.8);
   for(let k=0;k<7;k++){const a=q()*6.283,d=0.6+q()*0.9,fx=x+Math.cos(a)*d,fy=y+1.5+q()*1.1,fz=z+Math.sin(a)*d;gS(p,fx,fy,fz,0.3,0.27,0.3,0x4a1a3a);fPet(p,fx,fy+0.27,fz,4,0.36,0.2,0x5a8a3a,0.3,q(),0.05);}}},
 // ---- epic
 {nm:"Sundew",sci:'Drosera burmannii',top:1.3,bio:[SWAMP,PLATEAU,HIGH],fact:"A carnivorous plant. Sticky drops on red hairs trap insects, then the leaf curls round them.",
  draw(p,x,y,z,q){for(let r=0;r<2;r++){const cx=x+(r?1.1:-0.5),cz=z+(r?0.5:-0.4);for(let k=0;k<9;k++){const a=k*0.698+q()*0.3,lx=cx+Math.cos(a)*0.55,lz=cz+Math.sin(a)*0.55;
    gS(p,lx,y+0.18,lz,0.34,0.08,0.34,0x9ad04a);for(let j=0;j<6;j++){const b=j*1.047;gC(p,lx+Math.cos(b)*0.24,y+0.32,lz+Math.sin(b)*0.24,0.025,0.24,0xd8283a);gS(p,lx+Math.cos(b)*0.24,y+0.46,lz+Math.sin(b)*0.24,0.06,0.06,0.06,0xf4fbff);}}
    p('stem',cx,y,cz,0.04,1.1,0.04,0x9a3a2a);gS(p,cx,y+1.15,cz,0.16,0.12,0.16,0xffffff);}}},
 {nm:"Dragon Fruit",sci:'Selenicereus undatus',top:4.4,bio:[GRASS,PLATEAU,BEACH],fact:"A climbing cactus that flowers only at night. The bright pink fruit has scales like a dragon.",
  draw(p,x,y,z,q){for(let k=0;k<5;k++){const a=k*1.257+q()*0.4,l=0.35+q()*0.35,t=fStk(p,x+Math.cos(a)*0.3,y,z+Math.sin(a)*0.3,2.6+q()*1.4,0.24,0x5aa84a,l,a+1.57);
    if(k%2===0){gS(p,t[0],t[1],t[2],0.5,0.62,0.5,0xff2e8a);for(let j=0;j<6;j++){const b=j*1.047;gK(p,t[0]+Math.cos(b)*0.42,t[1]+0.15,t[2]+Math.sin(b)*0.42,0.13,0.38,0x9ae04a,-b,0,1.0);}}}}},
 {nm:"Bleeding Tooth Fungus",sci:'Hydnellum peckii',top:1.6,fungus:1,bio:[HIGH,DEEP],fact:"Young caps ooze bright red drops, like strawberries and cream. Under the cap are tiny teeth.",
  draw(p,x,y,z,q){for(let k=0;k<3;k++){const cx=x+(k-1)*0.9+(q()-0.5)*0.4,cz=z+(q()-0.5)*0.8;fMush(p,cx,y,cz,0.5,0.25,0.75,0.32,0xa8826a,0xf2ece2);
    for(let j=0;j<6;j++){const a=q()*6.283,d=q()*0.5;gS(p,cx+Math.cos(a)*d,y+0.78,cz+Math.sin(a)*d,0.1,0.1,0.1,0xd8102a);}}}},
 {nm:"Vanilla Orchid",sci:'Vanilla planifolia',top:5,bio:[DEEP,JUNGLE],fact:"The only orchid grown for food. Each flower opens for one day and must be pollinated by hand on farms.",
  draw(p,x,y,z,q){p('stem',x,y-0.2,z,0.5,5,0.5,0x7a6a5a,0,0,0,0.85);for(let k=0;k<9;k++){const a=k*0.9,hy=y+0.4+k*0.5;gL(p,x+Math.cos(a)*0.5,hy,z+Math.sin(a)*0.5,0.7,1.5,7,0x9ad86a,a,-1.1);}
   for(let k=0;k<3;k++){const a=k*2.2+1,fx=x+Math.cos(a)*0.95,fy=y+2.2+k*0.8,fz=z+Math.sin(a)*0.95;fPet(p,fx,fy,fz,5,0.9,0.28,0xf0eca0,0.35,q());gK(p,fx,fy+0.15,fz,0.14,0.4,0xf4f0c0);}
   for(let k=0;k<5;k++)gC(p,x+0.75+k*0.12,y+1.6,z+0.3,0.05,1.3,0x4a7a2a);}},
 // ---- legendary
 {nm:"Lion's Mane",sci:'Hericium erinaceus',top:2.8,fungus:1,bio:[HIGH,DEEP],fact:"A white pom-pom of dangling spines on old trees. Studied for its effects on nerve growth.",
  draw(p,x,y,z,q){p('stem',x-0.6,y-0.2,z,0.85,3,0.85,0x7a6a58,0,0,0,0.8);const cx=x+0.5,cy=y+1.6;gS(p,cx,cy,z,0.9,0.75,0.9,0xf6f2e6);
   for(let k=0;k<34;k++){const a=q()*6.283,d=q()*0.85;gK(p,cx+Math.cos(a)*d,cy-0.45-q()*0.3,z+Math.sin(a)*d,0.08,0.75,0xfbf8ee,0,Math.PI);}}},
 {nm:"Blue Vanda",sci:'Vanda coerulea',top:4.4,bio:[HIGH,PLATEAU],fact:"One of the very few truly blue orchids. Wild plants are protected because so many were collected.",
  draw(p,x,y,z,q){p('stem',x-1.4,y+2.6,z,0.35,3,0.35,0x7a6a5a,0,0,1.57,0.8);for(let k=0;k<6;k++)gL(p,x,y+2.6,z,0.6,1.8,7,0x7ab858,k*1.05,-1.3);
   for(let k=0;k<7;k++)gC(p,x+(q()-0.5)*0.8,y+1.8,z+(q()-0.5)*0.8,0.05,1.5,0xb8c8b0);
   for(let k=0;k<5;k++){const fx=x+0.9+k*0.18,fy=y+3.6-k*0.35,fz=z+(q()-0.5)*0.6;fPet(p,fx,fy,fz,5,1,0.6,0x7a8ae8,0.15,q(),0.05);gS(p,fx,fy+0.05,fz,0.12,0.1,0.12,0x3a3aa8);}}},
 {nm:"Giant Water Lily",sci:'Victoria amazonica',top:1.4,water:1,bio:[],fact:"Pads up to three metres wide with an upturned rim. A pad can hold up a small child.",
  draw(p,x,y,z,q){for(let k=0;k<3;k++){const a=k*2.1+q(),r=1.8-k*0.3,px=x+Math.cos(a)*(k?2.4:0),pz=z+Math.sin(a)*(k?2.4:0);gC(p,px,y+0.05,pz,r,0.08,0x5a9a3a);gC(p,px,y+0.18,pz,r+0.05,0.22,0x8a3a2a);gC(p,px,y+0.11,pz,r-0.1,0.06,0x6aaa48);}
   fPet(p,x,y+0.4,z,10,1.4,0.5,0xfff0f4,0.5,0);fPet(p,x,y+0.5,z,8,1,0.4,0xffa8c8,0.8,0.3);gS(p,x,y+0.6,z,0.25,0.2,0.25,0xffe08a);}},
 {nm:"Tiger Orchid",sci:'Grammatophyllum speciosum',top:6,bio:[DEEP,JUNGLE],fact:"The largest orchid on Earth. One clump can weigh a tonne and bloom with thousands of flowers.",
  draw(p,x,y,z,q){for(let k=0;k<8;k++){const a=k*0.785,l=0.15+q()*0.2;const t=fStk(p,x+Math.cos(a)*0.4,y,z+Math.sin(a)*0.4,3+q()*1.5,0.16,0x9a9a3a,l,a+1.57);gL(p,t[0],t[1]-0.3,t[2],0.5,1.6,7,0x9ac85a,a,-1.2);}
   for(let s=0;s<2;s++){const a=s*3.1+q();for(let k=0;k<6;k++){const fx=x+Math.cos(a)*(1.2+k*0.25),fy=y+4.3-k*0.5,fz=z+Math.sin(a)*(1.2+k*0.25);fPet(p,fx,fy,fz,5,0.9,0.4,0xf0c83a,0.1,q(),0.05);
    for(let j=0;j<3;j++)gS(p,fx+(q()-0.5)*0.5,fy+0.07,fz+(q()-0.5)*0.5,0.07,0.03,0.07,0x6a2a10);}}}},
 {nm:"Chocolate Cosmos",sci:'Cosmos atrosanguineus',top:3,bio:[PLATEAU,GRASS],fact:"Dark red-brown flowers that smell of chocolate. It no longer grows in the wild in Mexico.",
  draw(p,x,y,z,q){fRos(p,x,y,z,6,0.8,1.4,2,0x8ab85a,0.9,q);for(let k=0;k<5;k++){const a=k*1.257+q()*0.5,t=fStk(p,x+Math.cos(a)*0.3,y,z+Math.sin(a)*0.3,1.6+q()*1.2,0.04,0x5a7a3a,0.2,a+1.57);
   fPet(p,t[0],t[1],t[2],8,0.9,0.36,0x4a0a10,0.25,q(),0.06);gS(p,t[0],t[1]+0.05,t[2],0.15,0.1,0.15,0x2a0a08);}}},
 {nm:"Kadupul Flower",sci:'Epiphyllum oxypetalum',top:3.8,bio:[DEEP,HIGH],fact:"Opens after midnight and dies before dawn, so it can never be picked or sold.",
  draw(p,x,y,z,q){for(let k=0;k<5;k++)gL(p,x,y,z,1,3.6,7,0x7aa84a,k*1.257+q()*0.4,-(0.45+q()*0.3));const t=fStk(p,x,y,z,2.4,0.08,0x8aa85a,0.35,q()*6);
   fPet(p,t[0],t[1],t[2],14,1.9,0.38,0xfffcf4,0.4,0);fPet(p,t[0],t[1]+0.05,t[2],10,1.2,0.32,0xfff6e0,0.8,0.3);fPet(p,t[0],t[1]-0.05,t[2],8,1.6,0.14,0xd8a070,-0.2,0.2);gS(p,t[0],t[1]+0.2,t[2],0.16,0.2,0.16,0xf0e8a0);}},
 {nm:"Ghost Orchid",sci:'Dendrophylax lindenii',top:4.4,bio:[SWAMP],fact:"Has no leaves at all, just roots clinging to swamp trees. The white flower seems to float.",
  draw(p,x,y,z,q){p('stem',x-1,y-0.2,z,0.8,4.6,0.8,0x8a8a78,0,0,0,0.8);for(let k=0;k<10;k++){const a=q()*1.2-0.6,h=0.8+q()*2.6;gC(p,x-0.2,y+h,z+a,0.04,1.2,0xa8b8a0,0,0,1.3+q()*0.4);}
   const fx=x+0.4,fy=y+3.2,fz=z;fPet(p,fx,fy,fz,4,0.9,0.18,0xffffff,0.3,0.5);gS(p,fx+0.35,fy-0.25,fz,0.4,0.35,0.5,0xfcfcf6);
   for(const s of[-1,1])gC(p,fx+0.55,fy-1,fz+s*0.25,0.04,1.6,0xffffff,0,s*0.3,0.25);}},
 // ---- mythic
 {nm:"Hydnora",sci:'Hydnora africana',top:1.6,bio:[GRASS,BEACH],fact:"A parasite that lives underground on euphorbia roots. Only its fleshy, foul-smelling flower breaks the surface.",
  draw(p,x,y,z,q){for(let k=0;k<2;k++){const cx=x+(k?1:-0.3),cz=z+(k?0.6:-0.2);gS(p,cx,y+0.3,cz,0.7,0.6,0.7,0x8a5a42);for(let j=0;j<3;j++){const a=j*2.094;gS(p,cx+Math.cos(a)*0.35,y+0.85,cz+Math.sin(a)*0.35,0.3,0.55,0.3,0x9a6a4a,-a,0,0.5);gS(p,cx+Math.cos(a)*0.32,y+0.9,cz+Math.sin(a)*0.32,0.18,0.45,0.18,0xff7a3a,-a,0,0.5);}}}},
 {nm:"Bamboo Bloom",sci:'Phyllostachys (flowering)',top:7,bio:[BAMBOO],fact:"Some bamboo flowers only once every 60 to 120 years, every plant of the species at the same time, and then dies.",
  draw(p,x,y,z,q){for(let k=0;k<4;k++){const a=k*1.57+q(),px=x+Math.cos(a)*0.7,pz=z+Math.sin(a)*0.7,h=5+q()*2;gC(p,px,y+h/2,pz,0.18,h,0xa8b86a);
   for(let j=0;j<5;j++){const sy=y+h*0.45+j*0.55,b=q()*6.283;gK(p,px+Math.cos(b)*0.45,sy,pz+Math.sin(b)*0.45,0.12,0.8,0xe8d478,-b,0,2.2);gK(p,px-Math.cos(b)*0.4,sy+0.2,pz-Math.sin(b)*0.4,0.11,0.7,0xd8c060,b,0,2.2);}gL(p,px,y+h,pz,0.5,1.4,1,0xd8e0a0,q()*6,-0.7);}}},
 {nm:"Udumbara",sci:'Ficus racemosa',top:5,bio:[JUNGLE,DEEP,SWAMP],fact:"A sacred fig whose figs grow straight out of the trunk. Legend says its flower blooms once in 3,000 years.",
  draw(p,x,y,z,q){p('stem',x,y-0.2,z,0.9,5,0.9,0x9a8a78,0,0,0,0.85);fBush(p,x,y+3.6,z,10,1.8,1.6,0x6aa848,q,1.9);
   for(let k=0;k<22;k++){const a=q()*6.283,h=0.5+q()*3;gS(p,x+Math.cos(a)*0.95,y+h,z+Math.sin(a)*0.95,0.2,0.22,0.2,k%3?0xd8402a:0xe88a3a);}}},
 {nm:"Blue Puya",sci:'Puya alpestris',top:6,bio:[HIGH,PLATEAU],fact:"Turquoise flowers on a tall spike. The bare tips of the spike give birds a perch while they feed.",
  draw(p,x,y,z,q){fRos(p,x,y,z,16,0.35,2.6,1,0x8aa89a,0.75,q);gC(p,x,y+3,z,0.14,6,0x6a8a6a);
   for(let k=0;k<12;k++){const a=k*1.2,h=y+1.6+k*0.33,fx=x+Math.cos(a)*0.4,fz=z+Math.sin(a)*0.4;fPet(p,fx,h,fz,3,0.6,0.38,0x2ac8b8,0.5,q(),0.08);gS(p,fx,h+0.12,fz,0.09,0.09,0.09,0xff8a1a);
    gC(p,x+Math.cos(a)*0.75,h+0.1,z+Math.sin(a)*0.75,0.03,0.8,0x7a9a7a,-a,0,1.4);}}},
 {nm:"Dragon's Blood Tree",sci:'Dracaena cinnabari',top:6.4,bio:[PLATEAU,VOLCANO],fact:"An umbrella-shaped tree from Socotra. Cut the bark and it bleeds deep red resin.",
  draw(p,x,y,z,q){gC(p,x,y+1.5,z,0.42,3,0xa89a88);for(let k=0;k<7;k++){const a=k*0.898+q()*0.3,t=fStk(p,x,y+2.8,z,1.8,0.16,0xa89a88,0.75,a);gS(p,t[0],t[1]+0.3,t[2],1.2,0.45,1.2,0x4a7a3a,a);}
   gS(p,x,y+4.5,z,2.6,0.8,2.6,0x5a8a42);for(let k=0;k<7;k++){const a=q()*6.283,h=0.6+q()*2.2;gS(p,x+Math.cos(a)*0.42,y+h,z+Math.sin(a)*0.42,0.1,0.16,0.1,0xa8081a);}}},
 {nm:"Parrot's Beak",sci:'Lotus berthelotii',top:2,bio:[VOLCANO,HIGH],fact:"Claw-shaped flame-red flowers from the Canary Islands. The birds that pollinated it are gone, so it barely survives in the wild.",
  draw(p,x,y,z,q){p('rock',x,y+0.4,z,1.6,1,1.4,0x6a6460,q()*6);for(let k=0;k<12;k++){const a=k*0.524,d=0.9+q()*0.7;gL(p,x,y+0.8,z,0.4,1.4+q(),2,0xb8c8b0,a,-(1.5+q()*0.4));
   if(k%2===0){const fx=x+Math.cos(a)*d,fz=z+Math.sin(a)*d,fy=y+0.6+q()*0.5;gK(p,fx,fy,fz,0.16,0.8,0xff3a12,-a,0,1.9);gK(p,fx+Math.cos(a)*0.2,fy-0.25,fz+Math.sin(a)*0.2,0.12,0.5,0xff8a1a,-a,0,2.6);}}}},
 // ---- celestial
 {nm:"Welwitschia",sci:'Welwitschia mirabilis',top:1.4,bio:[BLACK,VOLCANO,BEACH],fact:"Grows only two leaves in its whole life, which may be over 1,500 years. They split into ragged ribbons.",
  draw(p,x,y,z,q){gC(p,x,y+0.3,z,0.9,0.6,0x6a5040);for(const s of[-1,1])for(let k=0;k<4;k++)p('card',x+s*0.5,y+0.05,z+(k-1.5)*0.35,0.6,2.8+q()*0.9,1,0x9aa858,s>0?1.57:-1.57,1.5,0,0.9,4);
   for(let k=0;k<5;k++)gS(p,x+(q()-0.5)*0.8,y+0.75,z+(q()-0.5)*0.8,0.16,0.22,0.16,0xc8402a);}},
 {nm:"Jellyfish Tree",sci:'Medusagyne oppositifolia',top:6,bio:[ISLET,HIGH],fact:"Once thought extinct. Its dry fruit splits open to look like a little jellyfish. Only a few wild trees remain in the Seychelles.",
  draw(p,x,y,z,q){fStk(p,x,y,z,3.4,0.3,0x6a4a34);fBush(p,x,y+2.6,z,14,1.8,2.4,0x4a8a3a,q,1.8);
   for(let k=0;k<7;k++){const a=q()*6.283,d=1+q()*0.8,fx=x+Math.cos(a)*d,fy=y+2.8+q()*1.4,fz=z+Math.sin(a)*d;gS(p,fx,fy,fz,0.3,0.22,0.3,0xd88a5a);for(let j=0;j<8;j++){const b=j*0.785;gC(p,fx+Math.cos(b)*0.2,fy-0.3,fz+Math.sin(b)*0.2,0.025,0.5,0xc8704a);}}}},
 {nm:"Franklin Tree",sci:'Franklinia alatamaha',top:6,bio:[PLATEAU,JUNGLE],fact:"Not seen in the wild since 1803. Every Franklin tree alive grew from seeds collected by one botanist.",
  draw(p,x,y,z,q){fStk(p,x,y,z,3,0.28,0x7a6a5a);fBush(p,x,y+2.4,z,14,1.8,2.6,0x4a7a3a,q,1.9);
   for(let k=0;k<8;k++){const a=q()*6.283,d=0.8+q()*1.1,fx=x+Math.cos(a)*d,fy=y+3+q()*1.6,fz=z+Math.sin(a)*d;fPet(p,fx,fy,fz,5,0.9,0.7,0xfffcf8,0.25,q(),0.06);gS(p,fx,fy+0.06,fz,0.22,0.1,0.22,0xffd22a);}}},
 {nm:"Queen of the Andes",sci:'Puya raimondii',top:12,bio:[HIGH],fact:"The biggest bromeliad. It grows for up to 100 years, raises one huge spike of thousands of flowers, then dies.",
  draw(p,x,y,z,q){gS(p,x,y+1.2,z,1.6,1.3,1.6,0x7a8a62);fRos(p,x,y+1,z,22,0.3,2.8,1,0x8aa070,0.5,q);gC(p,x,y+7,z,0.75,9,0x9aa878);gK(p,x,y+12,z,0.75,1.4,0x9aa878);
   for(let k=0;k<44;k++){const a=k*2.4,h=y+3+k*0.19,r=0.8;gS(p,x+Math.cos(a)*r,h,z+Math.sin(a)*r,0.22,0.18,0.22,k%3?0xe8f0d8:0x8ab8a0);}}},
 {nm:"Talipot Bloom",sci:'Corypha umbraculifera',top:14,bio:[JUNGLE,GRASS],fact:"This palm flowers once, after 30 to 80 years, with the largest flower cluster of any plant. Then it dies.",
  draw(p,x,y,z,q){gC(p,x,y+4.5,z,0.6,9,0x9a8a74);for(let k=0;k<7;k++){const a=k*0.898,t=fStk(p,x,y+8.6,z,2.2,0.12,0x7a8a4a,1.1,a);gS(p,t[0],t[1],t[2],1.6,0.08,1.6,0x5a8a3a,a,0.3);}
   gK(p,x,y+11.6,z,1.6,5,0xe8dcb0);for(let k=0;k<16;k++){const a=k*0.785+q()*0.3,h=y+9.6+(k%8)*0.55,t=fStk(p,x,h,z,1.3+q()*0.6,0.05,0xd8c890,1.1,a);gS(p,t[0],t[1],t[2],0.35,0.25,0.35,0xf4ecd0);}}},
 {nm:"Kokia Flower",sci:'Kokia cookei',top:5,bio:[ISLET,VOLCANO],fact:"Once down to a single tree. Every Kokia cookei today was grafted from it onto relatives.",
  draw(p,x,y,z,q){fStk(p,x,y,z,2.8,0.24,0x6a5444);fBush(p,x,y+2.2,z,12,1.6,2.2,0x5a8a3a,q,2);
   for(let k=0;k<7;k++){const a=q()*6.283,d=0.7+q()*1,fx=x+Math.cos(a)*d,fy=y+2.6+q()*1.4,fz=z+Math.sin(a)*d;fPet(p,fx,fy,fz,5,1,0.5,0xc8102a,-0.6,q(),0.06);gC(p,fx,fy-0.3,fz,0.05,0.9,0xf0d0a0);}}},
 {nm:"Coco de Mer",sci:'Lodoicea maldivica',top:10,bio:[ISLET,BEACH],fact:"Makes the largest seed in the plant kingdom, a double nut that can weigh 25 kg. It grows wild on just two islands.",
  draw(p,x,y,z,q){gC(p,x,y+3.8,z,0.45,7.6,0x7a6a58);for(let k=0;k<6;k++){const a=k*1.047+q()*0.3,t=fStk(p,x,y+7.4,z,1.8,0.1,0x6a7a3a,0.9,a);gS(p,t[0],t[1]+0.2,t[2],1.9,0.08,1.5,0x4a7a32,a,0.35);}
   for(let k=0;k<2;k++){const a=k*3.1+0.6,nx=x+Math.cos(a)*1.4,nz=z+Math.sin(a)*1.4,ny=y+0.55;for(const s of[-1,1])gS(p,nx+Math.cos(a+1.57)*0.36*s,ny,nz+Math.sin(a+1.57)*0.36*s,0.45,0.55,0.45,0x3a2a1a);}}},
 {nm:"Middlemist Red",sci:"Camellia japonica 'Middlemist's Red'",top:3.6,bio:[PLATEAU,HIGH],fact:"Thought to be the rarest flower in the world. Only two known plants remain, one in New Zealand and one in Britain.",
  draw(p,x,y,z,q){fBush(p,x,y,z,16,1.5,3,0x2a5a2a,q,1.9);for(let k=0;k<7;k++){const a=q()*6.283,d=0.6+q()*0.9,fx=x+Math.cos(a)*d,fy=y+1.4+q()*1.6,fz=z+Math.sin(a)*d;
   fPet(p,fx,fy,fz,8,0.95,0.55,0xe8305a,0.1,q(),0.07);fPet(p,fx,fy+0.08,fz,6,0.65,0.45,0xf04a72,0.5,q(),0.07);gS(p,fx,fy+0.16,fz,0.16,0.14,0.16,0xf86a8a);}}},
 // ---- god
 {nm:"Golden Bamboo",sci:'Phyllostachys aurea',top:8,bio:[BAMBOO],fact:"Golden canes with squashed, zig-zag joints near the base. Here it is a single ancient grove the colour of gold.",
  draw(p,x,y,z,q){for(let k=0;k<6;k++){const a=k*1.047+q()*0.4,px=x+Math.cos(a)*0.8,pz=z+Math.sin(a)*0.8,h=5.5+q()*2.5;gC(p,px,y+h/2,pz,0.2,h,0xf2c83a);
   for(let j=1;j<6;j++)gC(p,px,y+j*h/6,pz,0.23,0.1,0xb8862a);for(let j=0;j<3;j++)gL(p,px,y+h*(0.7+j*0.1),pz,0.5,1.8,1,0xf4e07a,q()*6,-0.9);}}},
 {nm:"Ancient Cycad",sci:'Encephalartos woodii',top:5,bio:[PLATEAU,GRASS],fact:"Extinct in the wild. Every plant alive is a clone of one male found in 1895, still waiting for a female.",
  draw(p,x,y,z,q){gC(p,x,y+1.2,z,0.8,2.4,0x6a5a44);for(let k=0;k<7;k++)gC(p,x,y+0.3+k*0.32,z,0.84,0.08,0x5a4a38);
   for(let k=0;k<14;k++){const a=k*0.449,t=fStk(p,x,y+2.3,z,3.2,0.05,0x5a7a3a,1.0,a);for(let j=1;j<6;j++){const f=j/6;gL(p,x+(t[0]-x)*f,y+2.3+(t[1]-y-2.3)*f,z+(t[2]-z)*f,0.45,1.3,2,0x4a8a3a,a+1.4,-0.6);}}
   gC(p,x,y+3,z,0.5,1.3,0xe88a1a);gK(p,x,y+3.9,z,0.5,0.6,0xe88a1a);}},
 {nm:"Methuselah Seed",sci:'Phoenix dactylifera',top:2.4,bio:[GRASS,PLATEAU],fact:"A 2,000-year-old date palm seed found at Masada sprouted in 2005. Here a seed like it waits in an ancient jar.",
  draw(p,x,y,z,q){gS(p,x,y+0.7,z,0.9,0.75,0.9,0xa8582a);gC(p,x,y+1.45,z,0.45,0.4,0xa8582a);gC(p,x,y+1.65,z,0.55,0.1,0x8a4422);gC(p,x,y+0.7,z,0.92,0.08,0x6a3a1a);
   for(let k=0;k<3;k++)gL(p,x,y+1.6,z,0.4,1.6,1,0x8ac84a,k*2.1+q(),-0.35);gS(p,x+1.2,y+0.2,z+0.3,0.18,0.12,0.12,0x7a4a20);}},
 {nm:"Moonflower Cactus",sci:'Selenicereus wittii',top:4.2,bio:[SWAMP,DEEP],fact:"Flat stems press against flooded Amazon trees. The huge white flower opens for a single night.",
  draw(p,x,y,z,q){p('stem',x,y-0.2,z,0.8,4.4,0.8,0x7a6a5a,0,0,0,0.85);for(let k=0;k<5;k++){const a=k*1.257;p('card',x+Math.cos(a)*0.82,y+0.4+k*0.6,z+Math.sin(a)*0.82,1.1,1.6,1,0x7a3a4a,-a+1.57,0,0,0.9,4);}
   const fx=x+1.1,fy=y+3.4,fz=z;gC(p,fx-0.2,fy-1,fz,0.08,2,0xd8c8a0,0,0,0.3);fPet(p,fx,fy,fz,12,1.7,0.42,0xffffff,0.35,0);fPet(p,fx,fy+0.06,fz,8,1,0.36,0xfff8ec,0.8,0.4);gS(p,fx,fy+0.2,fz,0.14,0.2,0.14,0xf8e8a0);}},
 {nm:"Wollemi Pine",sci:'Wollemia nobilis',top:7,bio:[HIGH,DEEP],fact:"Known only from fossils until 1994, when fewer than 100 trees were found hiding in one Australian canyon.",
  draw(p,x,y,z,q){gC(p,x,y+3.4,z,0.3,6.8,0x5a3a2a);for(let k=0;k<14;k++){const a=k*1.4,h=y+1.6+k*0.38,l=2.2-k*0.1;const t=fStk(p,x,h,z,l,0.05,0x5a6a3a,1.35,a);
   for(let j=1;j<5;j++){const f=j/5;gL(p,x+(t[0]-x)*f,h+(t[1]-h)*f,z+(t[2]-z)*f,0.75,1.5,2,0x3a6a3a,a,-1.3);}if(k>9)gS(p,t[0],t[1]+0.2,t[2],0.3,0.34,0.3,0x6a8a4a);}}},
 {nm:"Underground Orchid",sci:'Rhizanthella gardneri',top:1.2,bio:[GRASS,PLATEAU],fact:"Lives and blooms entirely underground. Its flowers were first found by a farmer ploughing his field.",
  draw(p,x,y,z,q){for(let k=0;k<8;k++){const a=k*0.785;p('rock',x+Math.cos(a)*1.3,y+0.1,z+Math.sin(a)*1.3,0.7,0.35,0.5,0x7a5a3a,a);}gC(p,x,y+0.02,z,1.05,0.06,0x2a1a10);
   fPet(p,x,y+0.25,z,8,1.4,0.6,0xe8dcc8,0.45,0);for(let k=0;k<22;k++){const a=q()*6.283,d=q()*0.45;gS(p,x+Math.cos(a)*d,y+0.42+q()*0.2,z+Math.sin(a)*d,0.1,0.1,0.1,k%2?0x6a1a2a:0x8a2a3a);}}},
 {nm:"Cafe Marron",sci:'Ramosmania rodriguesii',top:4,bio:[ISLET],fact:"Down to one wild bush on Rodrigues Island, which was fenced off to protect it. Gardeners at Kew coaxed it into setting seed.",
  draw(p,x,y,z,q){fStk(p,x,y,z,1.6,0.16,0x6a5a44);fBush(p,x,y+0.8,z,14,1.3,2.6,0x3a6a2a,q,1.6);
   for(let k=0;k<8;k++){const a=q()*6.283,d=0.6+q()*0.8,fx=x+Math.cos(a)*d,fy=y+1.6+q()*1.6,fz=z+Math.sin(a)*d;fPet(p,fx,fy,fz,5,0.7,0.24,0xfffcf4,0.15,q(),0.05);gK(p,fx,fy-0.3,fz,0.1,0.6,0xf0f0e4,0,Math.PI);}}},
 {nm:"Volcano Lotus",sci:LEG,top:2.6,bio:[VOLCANO],fact:"Islanders say it grows only where lava has just cooled. Its petals stay warm to the touch.",
  draw(p,x,y,z,q){for(let k=0;k<7;k++){const a=k*0.898;p('rock',x+Math.cos(a)*1.6,y+0.2,z+Math.sin(a)*1.6,0.8,0.5,0.6,0x2a2624,a);}gC(p,x,y+0.08,z,1.4,0.12,0xff6a1a);gC(p,x,y+0.1,z,0.9,0.12,0xffb02a);
   fPet(p,x,y+0.5,z,10,1.6,0.6,0xff3a1a,0.45,0,0.09);fPet(p,x,y+0.6,z,8,1.1,0.5,0xff8a2a,0.85,0.4,0.09);fPet(p,x,y+0.7,z,6,0.6,0.4,0xffd23a,1.1,0.2,0.08);gC(p,x,y+0.9,z,0.26,0.2,0xf0e04a);}},
 {nm:"Shenzhen Nongke Orchid",sci:'Shenzhen Nongke (hybrid)',top:3.2,bio:[HIGH,DEEP],fact:"A lab-bred orchid that took eight years to develop. One plant sold at auction in 2005 for 1.68 million yuan.",
  draw(p,x,y,z,q){fRos(p,x,y,z,8,0.6,2.2,7,0x6aa84a,0.55,q);for(let s=0;s<2;s++){const a=s*3+q(),t=fStk(p,x,y,z,2.4,0.04,0x6a8a4a,0.3,a);
   for(let k=0;k<3;k++){const fx=t[0]+Math.sin(a)*k*0.35,fy=t[1]-k*0.3,fz=t[2]+Math.cos(a)*k*0.35;fPet(p,fx,fy,fz,5,0.8,0.36,0xd8e86a,0.1,q(),0.05);gS(p,fx,fy+0.05,fz,0.16,0.12,0.16,0xc83a6a);}}}},
 // ---- singularity: the island's own legends
 {nm:"Quasar Fern",sci:LEG,top:5.6,bio:[HIGH],fact:"A fern curled round a white-hot core. Two thin jets shoot from it, straight up and straight down into the soil.",
  draw(p,x,y,z,q){fRos(p,x,y,z,10,1,2.6,2,0x3a4ad8,0.7,q);gS(p,x,y+1.6,z,0.55,0.55,0.55,0xffffff);gS(p,x,y+1.6,z,0.85,0.15,0.85,0x6af0ff);
   gC(p,x,y+3.9,z,0.06,4.4,0xb8f4ff);for(let k=0;k<3;k++){const a=k*2.094+q();gS(p,x+Math.cos(a)*1.3,y+1.6,z+Math.sin(a)*1.3,0.18,0.18,0.18,0x9ab8ff);}}},
 {nm:"Nebula Fungus",sci:LEG,top:3.4,fungus:1,bio:[DEEP],fact:"Each cap is a little cloud of colour. Its spores drift upward instead of falling.",
  draw(p,x,y,z,q){const C=[0x9a3aff,0xff4ab8,0x3ae0d8];for(let k=0;k<4;k++){const a=k*1.57+q(),d=k?0.9:0,cx=x+Math.cos(a)*d,cz=z+Math.sin(a)*d,h=1+q()*1.4+(k?0:0.8);
   gC(p,cx,y+h/2,cz,0.12,h,0xe8e0ff);gS(p,cx,y+h,cz,0.75,0.32,0.75,C[k%3]);gS(p,cx,y+h+0.18,cz,0.5,0.22,0.5,C[(k+1)%3]);gS(p,cx,y+h+0.32,cz,0.25,0.12,0.25,C[(k+2)%3]);}
   for(let k=0;k<10;k++){const a=q()*6.283,d=q()*1.6;gS(p,x+Math.cos(a)*d,y+2.6+q()*1.6,z+Math.sin(a)*d,0.08,0.08,0.08,C[k%3]);}}},
 {nm:"Chrono Vine",sci:LEG,top:4.2,bio:[PLATEAU],fact:"Winds round an old stone dial. Islanders swear its hands tick, and that the vine grows backwards at night.",
  draw(p,x,y,z,q){const cy=y+2.2;gC(p,x,cy,z,1.8,0.3,0xc8bca0,0,1.5708);gC(p,x,cy,z+0.12,1.5,0.1,0xf0e8d0,0,1.5708);for(let k=0;k<12;k++){const a=k*0.5236;p('box',x+Math.cos(a)*1.25,cy+Math.sin(a)*1.25,z+0.2,0.12,0.3,0.06,0x2a2a3a,0,0,a+1.57);}
   p('box',x+0.3,cy+0.35,z+0.24,0.1,1,0.05,0x2a2a3a,0,0,-0.7);p('box',x-0.5,cy,z+0.26,0.1,1.2,0.05,0xd8a82a,0,0,1.57);gC(p,x,y+0.5,z,0.3,1.4,0x9a8a70);
   for(let k=0;k<22;k++){const a=k*0.36,r=1.85;gS(p,x+Math.cos(a)*r,cy+Math.sin(a)*r,z+0.1,0.16,0.16,0.16,0x3ac86a);if(k%3===0)gL(p,x+Math.cos(a)*r,cy+Math.sin(a)*r,z+0.1,0.5,0.9,7,0x9ae86a,a,-0.8);}}},
 {nm:"Gravity Lily",sci:LEG,top:4.4,bio:[VOLCANO],fact:"Floats a metre above the ground with no stem at all. Small stones circle it like moons.",
  draw(p,x,y,z,q){gC(p,x,y+0.05,z,1.2,0.1,0x3a2a5a);const fy=y+2.6;fPet(p,x,fy,z,6,1.8,0.6,0xf4f0ff,0.6,0);fPet(p,x,fy+0.1,z,6,1.2,0.5,0xb89aff,0.9,0.52);gC(p,x,fy+0.5,z,0.06,0.8,0xffe08a);
   for(let k=0;k<7;k++){const a=k*0.898,r=1.7+(k%2)*0.4;p('rock',x+Math.cos(a)*r,fy-0.4+Math.sin(a*3)*0.5,z+Math.sin(a)*r,0.22,0.2,0.2,0x5a5068,a);}}},
 {nm:"Starfall Lotus",sci:LEG,top:2.8,water:1,bio:[],fact:"Said to grow where a falling star hit the water. Its petals are pointed like a star and shine gold.",
  draw(p,x,y,z,q){for(let k=0;k<3;k++){const a=k*2.1+q();gC(p,x+Math.cos(a)*1.7,y+0.04,z+Math.sin(a)*1.7,1,0.06,0x3a7a6a);}
   fPet(p,x,y+0.5,z,5,2,0.4,0xffd23a,0.4,0,0.1);fPet(p,x,y+0.6,z,5,1.5,0.36,0xfff4c0,0.8,0.63,0.1);gS(p,x,y+0.95,z,0.3,0.3,0.3,0xffffff);
   for(let k=0;k<6;k++){const a=q()*6.283,d=0.6+q()*1.6;gK(p,x+Math.cos(a)*d,y+1.3+q()*1.2,z+Math.sin(a)*d,0.12,0.32,0xfff08a,q()*6,q()*6);}}},
 {nm:"Void Orchid",sci:LEG,top:4.4,bio:[SWAMP],fact:"Petals so dark they swallow light, edged in violet. Anything you drop near it seems to fall a little slower.",
  draw(p,x,y,z,q){fRos(p,x,y,z,6,0.7,2,7,0x2a3a4a,0.6,q);for(let s=0;s<3;s++){const a=s*2.094+q(),t=fStk(p,x,y,z,2.6+s*0.4,0.05,0x1a1a2a,0.25,a);
   fPet(p,t[0],t[1],t[2],5,1.4,0.6,0x8a3aff,0.2,q(),0.05);fPet(p,t[0],t[1]+0.04,t[2],5,1.2,0.52,0x0a0612,0.22,q(),0.07);gS(p,t[0],t[1]+0.1,t[2],0.18,0.18,0.18,0xd8b8ff);}}},
 {nm:"Eclipse Bloom",sci:LEG,top:4.6,bio:[GRASS],fact:"A black disc ringed by golden rays, like the sun in a total eclipse. It is said to open only once per eclipse.",
  draw(p,x,y,z,q){fRos(p,x,y,z,8,0.9,2,7,0x5a8a3a,0.8,q);const t=fStk(p,x,y,z,3.2,0.1,0x4a6a2a,0.05,0);
   fPet(p,t[0],t[1],t[2],18,2.4,0.32,0xffc81a,0.05,0,0.05);fPet(p,t[0],t[1]+0.02,t[2],12,1.6,0.3,0xfff0a0,0.1,0.26,0.05);gC(p,t[0],t[1]+0.08,t[2],0.62,0.12,0x080808);
   gS(p,x+1.6,y+4.4,z,0.32,0.32,0.32,0xd8d8e8);}},
 {nm:"Event Horizon Rose",sci:LEG,top:4.2,bio:[BLACK,VOLCANO],fact:"A black rose inside a burning orange ring. Seeds that fall into the ring are never seen again.",
  draw(p,x,y,z,q){fBush(p,x,y,z,6,0.6,1.4,0x2a3a2a,q,1.2);const t=fStk(p,x,y,z,2.6,0.06,0x1a2a1a,0,0);
   for(let r=0;r<4;r++)fPet(p,t[0],t[1]+r*0.12,t[2],6-r,1.3-r*0.25,0.7-r*0.1,r%2?0x1a0a12:0x0a0408,0.5+r*0.3,r*0.5,0.09);
   gC(p,t[0],t[1]+0.2,t[2],1.6,0.06,0xff8a1a,0,0.25);gC(p,t[0],t[1]+0.2,t[2],1.25,0.07,0x0a0a0a,0,0.25);gC(p,t[0],t[1]+0.21,t[2],1.9,0.03,0xffd24a,0,0.25);}},
 {nm:"Big Bang Seed",sci:LEG,top:4.2,bio:[DEEP],fact:"A tiny seed caught in the moment it bursts. Every colour on the island is said to have come from it.",
  draw(p,x,y,z,q){const cy=y+2.2;gS(p,x,cy,z,0.4,0.5,0.4,0x3a2a1a);const C=[0xff3a3a,0xffa81a,0xfff03a,0x3ae86a,0x3ab8ff,0x8a3aff,0xff3ad8,0xffffff];
   for(let k=0;k<26;k++){const a=q()*6.283,e=Math.acos(2*q()-1)-1.5708,d=0.9+q()*1.4,dx=Math.cos(e)*Math.cos(a),dy=Math.sin(e),dz=Math.cos(e)*Math.sin(a);
    gK(p,x+dx*d,cy+dy*d,z+dz*d,0.1,0.7,C[k%8],Math.atan2(dx,dz),Math.acos(Math.max(-1,Math.min(1,dy))),0);}
   gC(p,x,y+1,z,0.08,2,0x5a4a3a);for(let k=0;k<3;k++)gL(p,x,y+0.2,z,0.5,1.2,7,0x7ab84a,k*2.1,-0.8);}},
);
const G_ADD=SPECIES.length-G_OLD;
// ---- the eight tiers, ten each: listed commonest first, so the first in a tier spawns most and earns least
const TIERS_G=[
 ["Lemongrass","Fiddlehead Fern","Taro","Bamboo Shoot","Coconut","Oyster Mushroom","Wild Banana","Moss Clump","Wild Chili","Morning Glory"],
 ["Pandan","Cup Fungus","Bird's-nest Fern","Lobster-claw Heliconia","Torch Ginger","Termite Mushroom","Passion Flower","Cacao","Rambutan","Mangosteen"],
 ["Indigo Milk Cap","Sundew","Reishi","Dragon Fruit","Bleeding Tooth Fungus","Pitcher Plant","Durian","Bridal Veil Stinkhorn","Vanilla Orchid","Black Bat Flower"],
 ["Lion's Mane","Blue Vanda","Sacred Lotus","Giant Water Lily","Tiger Orchid","Jewel Orchid","Chocolate Cosmos","Agarwood","Kadupul Flower","Ghost Orchid"],
 ["Hydnora","Night-light Mushroom","Zombie-ant Fungus","Bamboo Bloom","Silversword","Udumbara","Blue Puya","Dragon's Blood Tree","Parrot's Beak","Jade Vine"],
 ["Welwitschia","Titan Termite Mushroom","Jellyfish Tree","Franklin Tree","Queen of the Andes","Talipot Bloom","Kokia Flower","Coco de Mer","Middlemist Red","Corpse Flower"],
 ["Golden Bamboo","Ancient Cycad","Methuselah Seed","Moonflower Cactus","Wollemi Pine","Underground Orchid","Cafe Marron","Volcano Lotus","Shenzhen Nongke Orchid","Rafflesia"],
 ["Quasar Fern","Nebula Fungus","Chrono Vine","Rothschild's Slipper Orchid","Gravity Lily","Starfall Lotus","Void Orchid","Eclipse Bloom","Event Horizon Rose","Big Bang Seed"]];
const TVAL=[[4,10],[20,35],[280,420],[1300,2000],[4200,6000],[12000,18000],[40000,60000],[140000,250000]];
{const pos={};TIERS_G.forEach((L,t)=>L.forEach((nm,r)=>pos[nm]=[t,r]));
  for(let i=0;i<SPECIES.length;i++){const s=SPECIES[i],k=pos[s.nm];
    if(k){const lo=TVAL[k[0]][0],hi=TVAL[k[0]][1],v=lo+(hi-lo)*k[1]/9;s.rar=k[0];s.rank=k[1];s.val=v<100?Math.round(v):v<10000?Math.round(v/10)*10:Math.round(v/100)*100;}
    else if(!s.fish&&!s.animal&&!s.misc){s.retired=true;s.bio=[];}}}   // old species that left the roster stay valid in saves and zoos
