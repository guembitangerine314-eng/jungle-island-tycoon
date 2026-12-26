// baked ambient occlusion: gcc -O3 -march=native -ffast-math -shared -fPIC -fopenmp ao.c -o ao.so -lm
#include <math.h>
#include <stdlib.h>
#include <string.h>
typedef struct { float lo[3], hi[3]; int left, count, start; } Node;
static Node *nodes; static int nn; static int *idx; static const float *T; // T: ntri*9
static float *cen;
static void bounds(Node *n){ for(int k=0;k<3;k++){n->lo[k]=1e30f;n->hi[k]=-1e30f;} for(int i=0;i<n->count;i++){const float*t=T+9*idx[n->start+i];for(int v=0;v<3;v++)for(int k=0;k<3;k++){float x=t[v*3+k];if(x<n->lo[k])n->lo[k]=x;if(x>n->hi[k])n->hi[k]=x;}}}
static void build(int id){ Node *n=&nodes[id]; bounds(n); if(n->count<=4){n->left=-1;return;} int ax=0;float e=0;for(int k=0;k<3;k++){float d=n->hi[k]-n->lo[k];if(d>e){e=d;ax=k;}} float mid=(n->lo[ax]+n->hi[ax])*.5f; int i=n->start,j=n->start+n->count-1; while(i<=j){ if(cen[idx[i]*3+ax]<mid)i++; else {int t=idx[i];idx[i]=idx[j];idx[j]=t;j--;} } int lc=i-n->start; if(lc==0||lc==n->count)lc=n->count/2; int l=nn;nn+=2; n->left=l; int s=n->start,c=n->count; nodes[l].start=s;nodes[l].count=lc;nodes[l+1].start=s+lc;nodes[l+1].count=c-lc; build(l);build(l+1);}
static float trace(const float*o,const float*d,float tmax){ float inv[3];for(int k=0;k<3;k++)inv[k]=1.f/(fabsf(d[k])<1e-9f?1e-9f:d[k]); int st[64],sp=0;st[sp++]=0;float best=tmax; while(sp){Node*n=&nodes[st[--sp]];float a=0,b=best;for(int k=0;k<3;k++){float t0=(n->lo[k]-o[k])*inv[k],t1=(n->hi[k]-o[k])*inv[k];if(t0>t1){float q=t0;t0=t1;t1=q;}if(t0>a)a=t0;if(t1<b)b=t1;}if(a>b)continue; if(n->left<0){for(int i=0;i<n->count;i++){const float*t=T+9*idx[n->start+i];float e1[3],e2[3],p[3],s[3],q[3];for(int k=0;k<3;k++){e1[k]=t[3+k]-t[k];e2[k]=t[6+k]-t[k];s[k]=o[k]-t[k];}p[0]=d[1]*e2[2]-d[2]*e2[1];p[1]=d[2]*e2[0]-d[0]*e2[2];p[2]=d[0]*e2[1]-d[1]*e2[0];float det=e1[0]*p[0]+e1[1]*p[1]+e1[2]*p[2];if(fabsf(det)<1e-12f)continue;float iv=1/det;float u=(s[0]*p[0]+s[1]*p[1]+s[2]*p[2])*iv;if(u<0||u>1)continue;q[0]=s[1]*e1[2]-s[2]*e1[1];q[1]=s[2]*e1[0]-s[0]*e1[2];q[2]=s[0]*e1[1]-s[1]*e1[0];float v=(d[0]*q[0]+d[1]*q[1]+d[2]*q[2])*iv;if(v<0||u+v>1)continue;float w=(e2[0]*q[0]+e2[1]*q[1]+e2[2]*q[2])*iv;if(w>1e-4f&&w<best)best=w;}}else{st[sp++]=n->left;st[sp++]=n->left+1;}} return best;}
static unsigned rs; 
static float rnd(unsigned*s){*s^=*s<<13;*s^=*s>>17;*s^=*s<<5;return (*s&0xffffff)/16777216.f;}
// out[i] = openness 0..1. ground: if >0, a floor plane at y = groundY also blocks
void ao(const float*tri,int nt,const float*P,const float*N,int np,int rays,float dist,float bias,int ground,float groundY,float*out){
 T=tri;nodes=malloc(sizeof(Node)*(2*nt+4));idx=malloc(sizeof(int)*nt);cen=malloc(sizeof(float)*3*nt);for(int i=0;i<nt;i++){idx[i]=i;for(int k=0;k<3;k++)cen[i*3+k]=(tri[i*9+k]+tri[i*9+3+k]+tri[i*9+6+k])/3;}
 nn=1;nodes[0].start=0;nodes[0].count=nt;build(0);
 #pragma omp parallel for schedule(dynamic,64)
 for(int i=0;i<np;i++){const float*n=N+3*i;unsigned s=(unsigned)(i*2654435761u)|1u;float t[3],b[3];float a[3]={0,1,0};if(fabsf(n[1])>.9f){a[0]=1;a[1]=0;}t[0]=a[1]*n[2]-a[2]*n[1];t[1]=a[2]*n[0]-a[0]*n[2];t[2]=a[0]*n[1]-a[1]*n[0];float l=1/sqrtf(t[0]*t[0]+t[1]*t[1]+t[2]*t[2]);for(int k=0;k<3;k++)t[k]*=l;b[0]=n[1]*t[2]-n[2]*t[1];b[1]=n[2]*t[0]-n[0]*t[2];b[2]=n[0]*t[1]-n[1]*t[0];float o[3];for(int k=0;k<3;k++)o[k]=P[3*i+k]+n[k]*bias;float sum=0;for(int r=0;r<rays;r++){float u=(r+rnd(&s))/rays,ph=6.2831853f*rnd(&s);float rr=sqrtf(u),z=sqrtf(1-u);float d[3];for(int k=0;k<3;k++)d[k]=t[k]*rr*cosf(ph)+b[k]*rr*sinf(ph)+n[k]*z;float h=trace(o,d,dist);if(ground&&d[1]<-1e-4f){float g=(groundY-o[1])/d[1];if(g>0&&g<h)h=g;}float q=h/dist;sum+=q>=1?1:q*q*(3-2*q)*.9f;}out[i]=sum/rays;}
 free(nodes);free(idx);free(cen);}
