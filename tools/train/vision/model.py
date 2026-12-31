# reads and writes lib/data/vision.bin as a torch model, step by step as in vision.c
import struct,numpy as np,torch,torch.nn as nn,torch.nn.functional as F
P=lambda c:(c+15)&~15
class Net(nn.Module):
    def __init__(s,path):
        super().__init__(); b=open(path,'rb').read(); s.head=struct.unpack('8i',b[:32]); n=s.head[1]
        s.steps=[struct.unpack('12i',b[32+48*i:80+48*i]) for i in range(n)]; num=np.frombuffer(b[32+48*n:],np.float32); s.total=len(num)
        s.W=nn.ParameterList(); s.B=nn.ParameterList(); s.at={}
        for i,(op,a,bb,o,w,h,ci,co,st,relu,d,res) in enumerate(s.steps):
            if op==3: continue
            if op==0: B=num[d:d+16]; W=num[d+16:d+16+27*16].reshape(3,3,3,16).transpose(3,2,0,1)
            if op==1: C=P(ci); B=num[d:d+C][:ci]; W=num[d+C:d+10*C].reshape(3,3,C)[:,:,:ci].transpose(2,0,1)[:,None]
            if op==2: C=P(co); B=num[d:d+C][:co]; W=num[d+C:d+C+ci*C].reshape(C//16,ci,16).transpose(0,2,1).reshape(C,ci)[:co][:,:,None,None]
            s.at[i]=len(s.W); s.W.append(nn.Parameter(torch.tensor(W.copy()))); s.B.append(nn.Parameter(torch.tensor(B.copy())))
    def forward(s,x):   # x: n,3,512,960, blue green red, -1..1
        m={0:x}; 
        for i,(op,a,bb,o,w,h,ci,co,st,relu,d,res) in enumerate(s.steps):
            v=x if i==0 else m[a]
            if op==3: r=F.interpolate(v,scale_factor=2,mode='nearest')+m[bb]
            else:
                k=s.at[i]; r=F.conv2d(v,s.W[k],s.B[k],stride=st if op<2 else 1,padding=1 if op<2 else 0,groups=ci if op==1 else 1)
                if relu: r=F.relu(r)
                if res: r=r+m[bb]
            m[o]=r
        return r
    def save(s,path):
        num=np.zeros(s.total,np.float32)
        for i,(op,a,bb,o,w,h,ci,co,st,relu,d,res) in enumerate(s.steps):
            if op==3: continue
            W=s.W[s.at[i]].detach().numpy(); B=s.B[s.at[i]].detach().numpy(); C=P(ci) if op==1 else P(co); num[d:d+len(B)]=B
            if op==0: num[d+16:d+16+432]=W.transpose(2,3,1,0).ravel()
            if op==1: t=np.zeros((3,3,C),np.float32); t[:,:,:ci]=W[:,0].transpose(1,2,0); num[d+C:d+10*C]=t.ravel()
            if op==2: t=np.zeros((C,ci),np.float32); t[:co]=W[:,:,0,0]; num[d+C:d+C+ci*C]=t.reshape(C//16,16,ci).transpose(0,2,1).ravel()
        open(path,'wb').write(struct.pack('8i',*s.head)+b''.join(struct.pack('12i',*t) for t in s.steps)+num.tobytes())
KIND=["token","petal","bloom","mark","bubble","spike","star"]
def load(p):
    from PIL import Image
    im=Image.open(p).convert('RGB'); size=im.size
    a=np.asarray(im.resize((960,512),Image.BOX),np.float32)[:,:,::-1].transpose(2,0,1)/127.5-1
    return torch.tensor(a.copy()),size
def finds(out,cut=.3):
    r=[]
    for p in out:
        hm=p[:7]; top=(hm==F.max_pool2d(hm[None],3,1,1)[0])&(hm>=float(np.log(cut/(1-cut)))); L=[]
        for c,y,x in top.nonzero().tolist():
            v=torch.sigmoid(p[c,y,x]).item(); w,h,ox,oy=p[7:,y,x].tolist()
            L.append((KIND[c],v,(x+ox)*8,(y+oy)*8,16*np.exp(min(4,w)),16*np.exp(min(4,h))))
        r.append(L)
    return r
