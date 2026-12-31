import sys,time,torch,copy,numpy as np,os
import torch.nn.functional as F
from torch.utils.data import IterableDataset,DataLoader
from model import *; import data as D, ev
OLD='/home/user/Mk.39/lib/data/vision.bin'
class S(IterableDataset):
    def __iter__(s):
        import cv2; cv2.setNumThreads(1); i=torch.utils.data.get_worker_info(); R=np.random.default_rng(int(time.time()*1000)%10**9+i.id)
        while 1:
            a,o,l,u=D.sample(R); h,b,m,g,nb=D.target(o,l)
            yield torch.tensor(a.transpose(2,0,1)),h,b,m,g,float(l),nb,float(u)
def loss(p,old,hm,box,bm,ig,lab,nb,bub):
    z,q=p[:,:7],torch.sigmoid(old[:,:7]); s=torch.sigmoid(z).clamp(1e-5,1-1e-5); pos=(hm>.999).float(); L=(lab>.75).float()[:,None,None]; M=(lab>.25).float()[:,None,None]
    f=-(pos*(1-s)**2*torch.log(s)+(1-pos)*(1-hm)**4*s**2*torch.log(1-s))
    keep=torch.zeros_like(f); near=(F.max_pool2d(hm,7,1,3)>.05).float()
    ok=(1-ig)
    for c in (0,1,2,3): keep[:,c]=torch.maximum(ok*(M if c in(1,2) else L),near[:,c]*(hm[:,c]>.3).float())
    keep[:,1]=torch.maximum(keep[:,1],near[:,1]*ok); keep[:,6]=torch.maximum(ok,pos[:,6])
    keep[:,4]=torch.maximum((1-nb)*bub[:,None,None],torch.maximum(pos[:,4],(1-nb)*near[:,4]))
    w=torch.tensor([1.,1.,.3,.5,1.,0,1.])[None,:,None,None]; a=(f*keep*w).sum()/max(1,pos.sum().item())
    # not forgotten: what the old one says where nothing is marked
    kd=F.binary_cross_entropy_with_logits(z,q,reduction='none')-F.binary_cross_entropy_with_logits(torch.logit(q.clamp(1e-5,1-1e-5)),q,reduction='none')
    k=torch.zeros_like(kd); k[:,5]=1; k[:,2:4]=.3; k[:,0]=(1-L)*.5*(1-near[:,0]); k[:,3]=torch.maximum(k[:,3],(1-L)*1.)
    d=(kd*k).sum()/len(p)/8
    b=(F.smooth_l1_loss(p[:,7:],box,reduction='none',beta=.1).sum(1)*bm).sum()/max(1,bm.sum().item())
    kb=((p[:,7:]-old[:,7:]).abs().sum(1)*q[:,[3,5]].amax(1)*(bm==0)).sum()/len(p)/20
    return a+d+b*.5+kb*.3,(a.item(),d.item(),b.item())
if len(sys.argv)>5: OLD=sys.argv[5]
if __name__=='__main__':
    src,dst,mins,lr=sys.argv[1],sys.argv[2],float(sys.argv[3]),float(sys.argv[4]); torch.set_num_threads(3)
    n=Net(src); old=Net(OLD).eval(); e=copy.deepcopy(n); opt=torch.optim.AdamW(n.parameters(),lr,weight_decay=1e-4)
    it=iter(DataLoader(S(),batch_size=6,num_workers=int(os.environ.get('W','2')),prefetch_factor=3)); t0=time.time(); i=0; acc=[]
    while (u:=(time.time()-t0)/60/mins)<1:
        for g in opt.param_groups: g['lr']=lr*min(1,i/50)*(.5+.5*np.cos(np.pi*u))+1e-6
        x,h,b,m,g,l,nb,ub=next(it); x=x.float()/127.5-1
        with torch.no_grad(): q=old(x)
        L,parts=loss(n(x),q,h,b,m,g,l.float(),nb,ub.float()); opt.zero_grad(); L.backward(); torch.nn.utils.clip_grad_norm_(n.parameters(),5); opt.step(); i+=1; acc.append(parts)
        k=min(.998,i/(i+20))
        with torch.no_grad():
            for a_,b_ in zip(e.parameters(),n.parameters()): a_.mul_(k).add_(b_,alpha=1-k)
        if i%100==0: print(i,round(time.time()-t0),np.round(np.mean(acc,0),3),flush=True); acc=[]
        if i%400==0: e.save(dst); print(ev.run(e,D.HELD),flush=True)
    e.save(dst); print('held',ev.run(e,D.HELD))
