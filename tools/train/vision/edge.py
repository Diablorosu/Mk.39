# the small net that tells field from ground beside it, on the features vision.bin has before its last step (edge_data.py makes X.npy and Y.pt).
# python3 edge.py 1500: trains on all pictures, writes edge.pt (100 s). python3 edge.py 1000 0..4: leaves one group of fields out and tests on it
import torch,torch.nn as nn,torch.nn.functional as F,sys,time
torch.set_num_threads(4)
import numpy as np
X=torch.from_numpy(np.load('X.npy',mmap_mode='c')); Y,I=torch.load('Y.pt')
pic=torch.tensor([i for i,n in I]); first=torch.tensor([n==0 for i,n in I])
G={'pine older':list(range(10,20))+list(range(24,31))+[124],'bamboo':list(range(98,111))+[80],'pineapple,clover,cactus':list(range(31,41))+[59,74,70,71,127],'pine P':[77,78]+list(range(86,98)),'spider,sun,rose,blue,mtn':[41,42,43,44,45,61,62,63,64,66,67,68,69,72,81,82,83,84,85,125,130]}
class Br(nn.Module):  # down to 30x16 and back up
    def __init__(s,c=32):
        super().__init__(); s.a=nn.Conv2d(64,c,1); s.d1=nn.Conv2d(c,c,3,2,1,groups=c); s.p1=nn.Conv2d(c,c,1); s.d2=nn.Conv2d(c,c,3,2,1,groups=c); s.p2=nn.Conv2d(c,c,1); s.d3=nn.Conv2d(c,c,3,1,1,groups=c); s.p3=nn.Conv2d(c,c,1); s.o=nn.Conv2d(c,1,1)
    def forward(s,x):
        a=F.relu(s.a(x)); b=F.relu(s.p1(F.relu(s.d1(a)))); c=F.relu(s.p2(F.relu(s.d2(b)))); c=F.relu(s.p3(F.relu(s.d3(c))))+c
        u=F.interpolate(c,scale_factor=2)+b; u=F.interpolate(u,scale_factor=2)+a; return s.o(u)
W=torch.zeros(64,120)  # cells near the character count more
from lab import tile
for y in range(64):
    for x in range(120):
        t=tile((x+.5)*8/960*940,(y+.5)*8/512*497)
        if t: W[y,x]=1/(1+(t[0]**2+t[1]**2)/36)
NEAR=W>1/(1+64/36)
def run(net,tr,steps,lr=2e-3):
    opt=torch.optim.AdamW(net.parameters(),lr=lr,weight_decay=1e-2); idx=tr.nonzero()[:,0]
    for k in range(steps):
        for g in opt.param_groups: g['lr']=lr*min(1,(k+1)/30)*(1-k/steps)+1e-5
        b=idx[torch.randint(len(idx),(12,))]; y=Y[b]; p=net(X[b].float())[:,0]; m=(y<2)*W
        y1=(y==1).float(); l=(F.binary_cross_entropy_with_logits(p,y1*.96+.02,reduction='none')*m*(1+(y==0))).sum()/m.sum()
        opt.zero_grad(); l.backward(); opt.step()
    return net
def ev(net,te):
    idx=(te&first).nonzero()[:,0]
    with torch.no_grad(): p=torch.cat([net(X[i:i+1].float())[:,0] for i in idx])
    y=Y[idx]; n=NEAR[None]; f=(y==1)&n; o=(y==0)&n
    return f.sum().item(),((p<0)&f).sum().item(),((p<-1.4)&f).sum().item(),o.sum().item(),((p>0)&o).sum().item(),((p<-1.4)&o).sum().item(),p,idx
if __name__=='__main__':
    torch.manual_seed(3); st=int(sys.argv[1]); v=list(G.values())[int(sys.argv[2])] if len(sys.argv)>2 else []; te=torch.isin(pic,torch.tensor(v,dtype=torch.long)); net=run(Br(),~te,st)
    if v: r=ev(net,te); print('field wrong %.1f%%, surely wrong %.1f%%; outside missed %.1f%%, surely seen %.1f%%'%(100*r[1]/r[0],100*r[2]/r[0],100*r[4]/r[3],100*r[5]/r[3]))
    else: torch.save(net.state_dict(),'edge.pt')
