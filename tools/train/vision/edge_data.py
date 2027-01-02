import sys,random,time,numpy as np,torch,colorsys
from PIL import Image
from model import *; from lab import target,A,MENU
L=open('sel.txt').read().split('\n')
torch.set_num_threads(1)
net=Net('vision.bin').eval(); ks=sorted(A); part,parts,N=map(int,sys.argv[1:4])
def feats(x):
    m={0:x}
    for i,(op,a,bb,o,w,h,ci,co,st,relu,d,res) in enumerate(net.steps[:36]):
        v=x if i==0 else m[a]
        if op==3: r=F.interpolate(v,scale_factor=2,mode='nearest')+m[bb]
        else:
            k=net.at[i]; r=F.conv2d(v,net.W[k],net.B[k],stride=st if op<2 else 1,padding=1 if op<2 else 0,groups=ci if op==1 else 1)
            if relu: r=F.relu(r)
            if res: r=r+m[bb]
        m[o]=r
    return r
GROUND=[(120,80,40),(70,140,35),(85,85,90),(150,30,25),(190,170,120),(60,110,40),(40,70,160),(215,215,220),(95,160,60),(130,60,30)]
def aug(a,T,rng):
    a=a.copy(); T=T.copy()
    if rng.random()<.5:   # other plain ground than snow
        big=np.array(Image.fromarray((T==0).astype(np.uint8)).resize((960,512),0))
        # the unlabelled band beside the edge too: bright and colourless
        mx=a.max(2); mn=a.min(2); white=(mx>165)&(mx-mn<45)
        near=np.array(Image.fromarray((T!=1).astype(np.uint8)).resize((960,512),0))
        m=(white&(near>0))[...,None]*np.ones(3); g=np.array(rng.choice(GROUND),np.float32)*rng.uniform(.75,1.2); a=np.where(m>0,g*(a.mean(2,keepdims=True)/245),a)
    if rng.random()<.5: a=a[:,::-1]; T=T[:,::-1]
    if rng.random()<.35:  # other colours
        p=rng.sample([0,1,2],3); k=rng.uniform(.3,1); a=a*(1-k*.6)+a[:,:,p]*k*.6
    c=np.array([rng.uniform(.85,1.15) for _ in range(3)]); a=a*c
    if rng.random()<.3: a=a*rng.uniform(.3,.8)
    m=a.mean(); a=(a-m)*rng.uniform(.8,1.2)+m+rng.uniform(-15,15)
    return np.clip(a,0,255).astype(np.float32),T.copy()
# swarms of bees cut out of pictures where they fly over snow
SPR=[]
for i,(x0,y0,x1,y1) in ((17,(180,222,400,350)),(18,(470,222,750,355)),(19,(400,230,560,375)),(19,(400,230,690,330)),(129,(415,225,560,430))):
    b=np.asarray(Image.open('tar/'+L[i]).convert('RGB').resize((940,497),Image.BOX),np.float32)[y0:y1,x0:x1]; mx=b.max(2); mn=b.min(2); SPR.append((b,~((mx>185)&(mx-mn<28))))
GX,GY=np.meshgrid(np.arange(960)+.5,np.arange(512)+.5); f_=.714*512; d_=np.maximum(.03,.401426+np.arctan((GY-256)/f_)); AH=6.41/np.tan(d_)-12.4; RI=(GX-480)/f_*6.41/np.sin(d_)*np.cos(d_-.401426)
def busy(a,T,rng):
    a=a.copy()
    if rng.random()<.5:   # emptied or coloured flowers: whole tiles on the field
        r0=rng.uniform(-9,9); a0=rng.uniform(-7,7); w=rng.uniform(1,5); col=np.array(rng.choice([(225,225,225),(200,200,205),(205,120,225),(60,225,190),(240,240,240)]),np.float32); ok=np.array(Image.fromarray((T==1).astype(np.uint8)).resize((960,512),0))>0
        ix=np.floor(RI).astype(int); iy=np.floor(AH).astype(int); H=((ix*73856093)^(iy*19349663)^rng.randrange(1<<30))%100
        m=ok&(abs(ix-r0)<w)&(abs(iy-a0)<w)&(H<rng.choice([40,70,100])); k=rng.uniform(.55,.95); edge=(np.minimum(RI-ix,AH-iy)<.05)
        a[m]=a[m]*(1-k)+col*k; a[m&edge]*=.8
    for _ in range(rng.choice([0,0,1,1,2,3])):
        b,m=SPR[rng.randrange(len(SPR))]; z=rng.uniform(.5,1.3); h=int(b.shape[0]*z); w=int(b.shape[1]*z); b=np.asarray(Image.fromarray(b.astype(np.uint8)).resize((w,h)),np.float32); m=np.asarray(Image.fromarray(m.astype(np.uint8)*255).resize((w,h)))>127
        if rng.random()<.5: b=b[:,::-1]; m=m[:,::-1]
        x=rng.randrange(0,960-w); y=rng.randrange(150,max(151,500-h)); h=min(h,512-y); a[y:y+h,x:x+w][m[:h]]=b[:h][m[:h]]
    return a
rng=random.Random(part+5); X=[];Y=[];I=[]
for i in ks[part::parts]:
    im=np.asarray(Image.open('tar/'+L[i]).convert('RGB').resize((960,512),Image.BOX),np.float32); T=target(i)
    for n in range(N):
        a,t=(im,T) if n==0 else aug(busy(im,T,rng),T,rng)
        x=torch.tensor((a[:,:,::-1].transpose(2,0,1)/127.5-1).copy())[None].float()
        with torch.no_grad(): X.append(feats(x)[0].half()); Y.append(torch.tensor(t.copy())); I.append((i,n))
torch.save((torch.stack(X),torch.stack(Y),I),f'feat{part}.pt'); print(part,len(I))
