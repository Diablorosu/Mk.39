# puts the trained edge net (edge.py, edge.pt) into vision.bin, before the last step: python3 edge_export.py edge.pt vision.bin
# The steps that find tokens stay as they are. Number 7 of the header says where in the workspace the map of the field lies (16 floats a cell, the first counts: >0 field, <0 outside)
import sys,struct,numpy as np,torch
P=lambda c:(c+15)&~15
sd={k:v.float().numpy() for k,v in torch.load(sys.argv[1]).items()}; b=open(sys.argv[2],'rb').read(); h=list(struct.unpack('8i',b[:32])); n=h[1]
S=[list(struct.unpack('12i',b[32+48*i:80+48*i])) for i in range(n)]; num=np.frombuffer(b[32+48*n:],np.float32)
if h[6]:   # take the old one out
    k=next(i for i in range(n) if S[i][3]==h[6]); first=k-9; num=num[:S[first][10]]; h[2]=S[first][3]; S=S[:first]+S[k+1:]
last=S[-1]; free=h[2]; data=[num]; at=len(num); new=[]
def room(w,hh,c):
    global free; o=free; free+=(w+2)*(hh+2)*P(c); return o
def put(op,a,bb,w,hh,ci,co,st,relu,res,name):
    global at
    o=room(w,hh,co); d=at
    if name:
        W,B=sd[name+'.weight'],sd[name+'.bias']; C=P(co); t=np.zeros(C,np.float32); t[:co]=B
        if op==1: q=np.zeros((3,3,C),np.float32); q[:,:,:ci]=W[:,0].transpose(1,2,0)
        else: q=np.zeros((C,ci),np.float32); q[:co]=W[:,:,0,0]; q=q.reshape(C//16,16,ci).transpose(0,2,1)
        q=np.concatenate([t,q.ravel()]); data.append(q); at+=len(q)
    else: d=0
    new.append([op,a,bb,o,w,hh,ci,co,st,relu,d,res]); return o
c=sd['a.weight'].shape[0]; W,H=last[4],last[5]
a=put(2,last[1],0,W,H,last[6],c,1,1,0,'a'); t=put(1,a,0,W//2,H//2,c,c,2,1,0,'d1'); b2=put(2,t,0,W//2,H//2,c,c,1,1,0,'p1')
t=put(1,b2,0,W//4,H//4,c,c,2,1,0,'d2'); q=put(2,t,0,W//4,H//4,c,c,1,1,0,'p2'); t=put(1,q,0,W//4,H//4,c,c,1,1,0,'d3'); q=put(2,t,q,W//4,H//4,c,c,1,1,1,'p3')
u=put(3,q,b2,W//2,H//2,c,c,1,0,0,0); u=put(3,u,a,W,H,c,c,1,0,0,0); h[6]=put(2,u,0,W,H,c,1,1,0,0,'o')
S=S[:-1]+new+[last]; h[1]=len(S); h[2]=free
open(sys.argv[2],'wb').write(struct.pack('8i',*h)+b''.join(struct.pack('12i',*s) for s in S)+np.concatenate(data).astype(np.float32).tobytes()); print(h,len(S))
