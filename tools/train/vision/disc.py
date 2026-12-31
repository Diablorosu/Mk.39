import cv2,numpy as np,glob,os,sys
def ground(x,y,W=960,H=512):  # picture place -> tiles right, ahead of the character
    f=.714*H; s,c=.390731,.920505; v=(y-H/2)/f; a=6.41*(c-v*s)/(s+v*c); far=a*c+6.41*s
    return (x-W/2)/f*far, a-12.4, far
def discs(a,why=0):
    s=cv2.resize(a,(960,512),interpolation=cv2.INTER_AREA).astype(int); b,g,r=s[...,0],s[...,1],s[...,2]
    m=((g>150)&(g-np.maximum(r,b)>.33*g)).astype(np.uint8); m[:130]=0; m[445:]=0; m[:,:155]*=(np.arange(512)>400).astype(np.uint8)[:,None] if m[60:400,10:150].mean()>.3 else 1
    m=cv2.morphologyEx(m,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8)); m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
    n,l,st,c=cv2.connectedComponentsWithStats(m); o=[]
    for i in range(1,n):
        x,y,w,h,ar=st[i]
        if ar<60 or w<12: continue
        X,Y,far=ground(x+w/2,y+h/2); wide=w/(.714*512)*far; fill=ar/(w*h)
        o.append((x,y,w,h,round(fill,2),round(wide,1),round(X,1),round(Y,1)))
    return o
if __name__=='__main__':
    for p in sorted(glob.glob('/tmp/ai/pic/*.jpg')):
        for d in discs(cv2.imread(p)):
            if .6<d[4]<.95 and d[5]>1.5 and d[2]>d[3]*1.2: print(os.path.basename(p),*map(str,d))
