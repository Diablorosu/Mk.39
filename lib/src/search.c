/* Diablo Macro image search. Copyright (C) 2026 D. GNU GPL v3 or later.
   Finds a small picture (needle) in a big one (haystack), both 32 bits per pixel, blue first.
   A needle pixel with alpha 0 matches anything; the others match when each colour differs by at most v.
   Returns 0 and the position, or -4001. dir 1-8 is the search order, see lib\Gdip_ImageSearch.ahk.
   Position independent: no constants, no library calls. build: see build.sh */
#include <emmintrin.h>
typedef unsigned char u8; typedef unsigned int u32;
/* keeps the compiler from storing the number as data, which position independent code can't reach */
static inline __attribute__((always_inline)) u32 hide(u32 a){__asm__("":"+r"(a));return a;}
static inline __attribute__((always_inline)) u32 pix(const u8*p){return *(const u32*)p;}
static inline __attribute__((always_inline)) int near1(u32 a,u32 b,int v){
  int d=(int)(a&255)-(int)(b&255); if(d>v||-d>v) return 0;
  d=(int)((a>>8)&255)-(int)((b>>8)&255); if(d>v||-d>v) return 0;
  d=(int)((a>>16)&255)-(int)((b>>16)&255); return !(d>v||-d>v);
}
static inline __attribute__((always_inline)) int dist(u32 a,u32 b){
  int s=0,i; for(i=0;i<24;i+=8){int d=(int)((a>>i)&255)-(int)((b>>i)&255); s+=d<0?-d:d;} return s;
}
static inline __attribute__((always_inline)) int verify(const u8*h,const u8*n,int nw,int nh,int hs,int ns,int v){
  int x,y;
  __m128i vv=_mm_set1_epi32(v*0x010101), z=_mm_setzero_si128(), rgb=_mm_set1_epi32(hide(0xFFFFFF));
  for(y=0;y<nh;y++){
    const u8*a=h+y*hs,*b=n+y*ns;
    for(x=0;x+4<=nw;x+=4){
      __m128i p=_mm_loadu_si128((const __m128i*)(a+x*4)),q=_mm_loadu_si128((const __m128i*)(b+x*4));
      __m128i d=_mm_or_si128(_mm_subs_epu8(p,q),_mm_subs_epu8(q,p));
      __m128i bad=_mm_and_si128(_mm_subs_epu8(d,vv),rgb);
      __m128i ok=_mm_or_si128(_mm_cmpeq_epi32(bad,z),_mm_cmpeq_epi32(_mm_srli_epi32(q,24),z));
      if(_mm_movemask_epi8(ok)!=0xFFFF) return 0;
    }
    for(;x<nw;x++){u32 q=pix(b+x*4); if((q>>24)&&!near1(pix(a+x*4),q,v)) return 0;}
  }
  return 1;
}
__attribute__((cdecl)) int search(int*fx,int*fy,const u8*hay,const u8*nd,int nw,int nh,int hs,int ns,
  int x1,int y1,int x2,int y2,int v,int dir){
  /* two anchor pixels: the first solid one, and the solid one that differs most from it */
  int ax=-1,ay=0,bx=0,by=0,x,y,best=-1; u32 A=0,B=0;
  *fx=-1; *fy=-1;
  for(y=0;y<nh&&ax<0;y++) for(x=0;x<nw;x++){u32 q=pix(nd+y*ns+x*4); if(q>>24){ax=x;ay=y;A=q;break;}}
  if(ax>=0){ for(y=0;y<nh;y++) for(x=0;x<nw;x++){u32 q=pix(nd+y*ns+x*4); if(q>>24){int d=dist(q,A); if(d>best){best=d;bx=x;by=y;B=q;}}} }
  else ax=0;
  int solid=best>=0;
  int m=dir&3, up=(m==2||m==3), left=(m==3||m==0), byCol=dir>4;
  __m128i a4=_mm_set1_epi32(A),b4=_mm_set1_epi32(B),vv=_mm_set1_epi32(v*0x010101),z=_mm_setzero_si128(),rgb=_mm_set1_epi32(hide(0xFFFFFF));
  const u8*pa=hay+ay*hs+ax*4,*pb=hay+by*hs+bx*4;
  int W=x2-x1,H=y2-y1; if(W<=0||H<=0) return -4001;
  int blocks=(W+3)/4,i,j,k;
#define MASK(X,Y,CNT,M) { \
    if(!solid) M=(1<<(CNT))-1; \
    else if((CNT)==4){ \
      __m128i p=_mm_loadu_si128((const __m128i*)(pa+(Y)*hs+(X)*4)); \
      __m128i d=_mm_or_si128(_mm_subs_epu8(p,a4),_mm_subs_epu8(a4,p)); \
      d=_mm_and_si128(_mm_subs_epu8(d,vv),rgb); \
      M=_mm_movemask_ps(_mm_castsi128_ps(_mm_cmpeq_epi32(d,z))); \
      if(M){ p=_mm_loadu_si128((const __m128i*)(pb+(Y)*hs+(X)*4)); \
        d=_mm_or_si128(_mm_subs_epu8(p,b4),_mm_subs_epu8(b4,p)); \
        d=_mm_and_si128(_mm_subs_epu8(d,vv),rgb); \
        M&=_mm_movemask_ps(_mm_castsi128_ps(_mm_cmpeq_epi32(d,z))); } \
    } else { int q; M=0; for(q=0;q<(CNT);q++) if(near1(pix(pa+(Y)*hs+((X)+q)*4),A,v)&&near1(pix(pb+(Y)*hs+((X)+q)*4),B,v)) M|=1<<q; } }
  if(!byCol){
    for(j=0;j<H;j++){
      y=up?y2-1-j:y1+j;
      for(i=0;i<blocks;i++){
        int X=x1+(left?blocks-1-i:i)*4,c=x2-X<4?x2-X:4,M; MASK(X,y,c,M)
        if(M) for(k=0;k<c;k++){int q=left?c-1-k:k; if((M>>q&1)&&verify(hay+y*hs+(X+q)*4,nd,nw,nh,hs,ns,v)){*fx=X+q;*fy=y;return 0;}}
      }
    }
  } else {
    for(i=0;i<blocks;i++){
      int X=x1+(left?blocks-1-i:i)*4,c=x2-X<4?x2-X:4,bq=-1,byy=0;
      for(j=0;j<H;j++){
        int M; y=up?y2-1-j:y1+j; MASK(X,y,c,M)
        /* only columns that come before the one already found can still improve the answer */
        if(M) for(k=0;k<c;k++){int q=left?c-1-k:k; if(q==bq) break; if((M>>q&1)&&verify(hay+y*hs+(X+q)*4,nd,nw,nh,hs,ns,v)){bq=q;byy=y;break;}}
        if(bq==(left?c-1:0)) break;
      }
      if(bq>=0){*fx=X+bq;*fy=byy;return 0;}
    }
  }
  return -4001;
}
