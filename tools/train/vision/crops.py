import json,cv2,torch,numpy as np,sys,data as D
from model import *
net=Net(sys.argv[3] if len(sys.argv)>3 else 'd.bin').eval(); F=[l.strip() for l in open(sys.argv[1])]; tag=sys.argv[2]; T=[]; out=[]
for fi,f in enumerate(F):
    a=cv2.imread(D.PIC+f); H,W=a.shape[:2]
    x=torch.tensor(D.img(f).transpose(2,0,1).astype(np.float32)/127.5-1)[None]
    with torch.no_grad(): L=[l for l in finds(net(x),.13)[0] if l[0] in('token','petal','mark')]
    keep=[]
    for l in sorted(L,key=lambda l:-l[1]):
        k,v,cx,cy,w,h=l
        if not D.rule('petal' if k=='petal' else 'mark',cx,cy,w,h) or any(abs(cx-o[2])<.4*max(w,o[4]) and abs(cy-o[3])<.4*max(h,o[5]) for o in keep): continue
        keep.append(l)
    for l in keep:
        k,v,cx,cy,w,h=l; r=max(w,h)*.9+5; X,Y,R=cx*W/960,cy*H/512,r*W/960
        c=cv2.copyMakeBorder(a,300,300,300,300,cv2.BORDER_CONSTANT)[int(Y-R*H*960/W/512)+300:int(Y+R*H*960/W/512)+300,int(X-R)+300:int(X+R)+300]
        if c.size==0: c=np.zeros((9,9,3),np.uint8)
        c=cv2.resize(c,(94,94),interpolation=cv2.INTER_AREA); s=np.zeros((108,96,3),np.uint8); s[14:]=30; s[14:108,1:95]=c
        cv2.putText(s,f'{len(out)}{k[0]}{int(v*100)}',(2,11),0,.4,{'token':(0,255,255),'petal':(255,0,255),'mark':(255,255,255)}[k],1); T.append(s); out.append([f,k,round(v,2),*[round(float(t),1) for t in (cx,cy,w,h)]])
json.dump(out,open(f'crops-{tag}.json','w')); print(len(out),len(F)); N=20
for i in range(0,len(T),N*14):
    t=T[i:i+N*14]; 
    while len(t)%N: t.append(T[0]*0)
    cv2.imwrite(f'/tmp/ai/crops-{tag}-{i//(N*14)}.png',np.vstack([np.hstack(t[j:j+N]) for j in range(0,len(t),N)]))
