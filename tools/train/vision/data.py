import json,numpy as np,cv2,glob,os
from disc import ground
L=json.load(open('labels4.json')); PIC=os.environ.get('PIC','/tmp/ai/pic/')
import re
PART=set(json.load(open('part.json')))  # only petals, green dots and blooms are marked there
BUB=set(json.load(open('bub.json')))  # every bubble is marked there
HELD=[k for k in L if re.search('-1416|133012|132958|002744|003818-78|005048|001327|005540|005125|225416|230548|152438|-00375|-003800|-011029|-01103|-011041|-011139|-01114[012]|-0408|-0409|-0359|field-1231-(093017|100153|101504|051844|101147|102238|094621|095211|094751|080627|100659|102551|104153|104927|103644|104404|102456)|petals-1231-(051328|051408)',k)]
TR=[k for k in L if k not in HELD]
FREE=[f for f in sorted(os.listdir(PIC)) if f not in L]
IM={}
def img(f):
    if f not in IM: IM[f]=cv2.resize(cv2.imread(PIC+f),(960,512),interpolation=cv2.INTER_AREA)
    return IM[f]
K={"token":0,"petal":1,"bloom":2,"mark":3,"bubble":4,"spike":5,"star":6}
CR=[(f,k,x,y,w,h) for f in TR for k,x,y,w,h in L[f] if k in('token','petal') and 8<x-w/2 and x+w/2<950 and y+h/2<500]
NEW=[f for f in TR if f in set(l.strip() for l in open('n5.txt'))]; TRW=TR+NEW
TOK=[c for c in CR if c[1]=='token']; PET=[c for c in CR if c[1]=='petal']
def hud(x,y): return y<100 or (y>415 and 340<x<620) or (x>765 and y<307) or (x<165 and y<330)
def project(X,Y):  # tiles right, ahead -> picture
    f=.714*512; s,c=.390731,.920505; a=Y+12.4; far=a*c+6.41*s; return 480+X*f/far,256+(6.41*c-a*s)/far*f
def disc(s,o,R):
    for _ in range(30):
        X,Y,D=R.uniform(-15,15),R.uniform(-8,22),R.choice([1.95,2.1,2.8,5,5.8]); x,y=project(X,Y)
        if not(30<x<930 and 110<y<470) or hud(x,y): continue
        t=np.linspace(0,2*np.pi,48); circ=lambda d:np.array([project(X+d/2*np.cos(a),Y+d/2*np.sin(a)) for a in t],np.float32)
        p=circ(D); al=R.uniform(.35,1); m=np.zeros(s.shape[:2],np.uint8); cv2.fillPoly(m,[(p*16).astype(np.int32)],255,cv2.LINE_AA,4)
        m=m.astype(np.float32)/255
        for k,a,b,w,h in o:   # things in front stay in front
            if k in('token','petal') and b+h/2>y-4:
                e=np.zeros_like(m); cv2.ellipse(e,(int(a),int(b)),(int(w/2),int(h/2)),0,0,360,1,-1); m*=1-e
        g=cv2.cvtColor(s,cv2.COLOR_BGR2GRAY)
        if R.random()<.5: m*=1-(g>235)*R.uniform(0,1)          # writing in front
        if R.random()<.35:                                        # partly hidden by some thing out of the picture
            q=R.uniform(0,2*np.pi); d=R.uniform(.0,.7)*(p[:,0].max()-x); yy,xx=np.mgrid[:512,:960]; hide=((xx-x)*np.cos(q)+(yy-y)*2.2*np.sin(q))>d+3
            if R.random()<.5: m*=1-hide
        col=np.array([R.uniform(5,115),R.uniform(225,255),R.uniform(5,115)],np.float32)*R.uniform(.75,1)
        s=s*(1-m[...,None]*al)+col*m[...,None]*al
        if R.random()<.5:
            i=circ(D*R.uniform(.1,.85)); n=np.zeros(m.shape,np.uint8); cv2.fillPoly(n,[(i*16).astype(np.int32)],255,cv2.LINE_AA,4); n=n/255.*(m>0)*R.uniform(.3,1)
            s=s*(1-n[...,None])+np.array([R.uniform(60,245),255,R.uniform(200,255)])*n[...,None]
        s=np.clip(s,0,255).astype(np.uint8); x0,y0=p.min(0); x1,y1=p.max(0)
        # those already there under it: same place = skip nothing
        o.append(('star',(x0+x1)/2,(y0+y1)/2,x1-x0,y1-y0)); return s
    return s
def bubble(s,o,R):
    for _ in range(20):
        X,Y,r=R.uniform(-15,15),R.uniform(-7,20),R.uniform(1.3,3.4); u=r*R.uniform(.1,.8); x,y=project(X,Y); f=.714*512; a=Y+12.4; far=a*.920505+(6.41-u)*.390731; cx=480+X*f/far; cy=256+((6.41-u)*.920505-a*.390731)/far*f; q=r*f/far
        if not(20<cx<940 and 100<cy<480) or hud(cx,cy): continue
        g=(r*r-u*u)**.5; t=np.linspace(0,2*np.pi,48); P=np.array([project(X+g*np.cos(b),max(-11,Y+g*np.sin(b))) for b in t],np.float32); m=np.zeros(s.shape[:2],np.uint8); cv2.circle(m,(int(cx*16),int(cy*16)),int(q*16),255,-1,cv2.LINE_AA,4); m[max(0,int(y)):]=0; cv2.fillPoly(m,[(P*16).astype(np.int32)],255,cv2.LINE_AA,4); m=m/255.
        c=[(200,170,70),(200,170,70),(215,200,90),(170,120,50),(40,180,235),(30,170,240)][R.integers(6)]; al=R.uniform(.25,.6) if R.random()<.8 else R.uniform(.6,.85); yy,xx=np.mgrid[:512,:960]; d=np.clip(((xx-cx)**2+(yy-cy)**2)**.5/q,0,1)
        al=(m*al*(1+R.uniform(-.2,.5)*(d**4-.3)))[...,None].clip(0,.95); s=s*(1-al)+np.clip(np.array(c)*R.uniform(.6,1.25)+R.uniform(-15,15,3),0,255)*al
        for _ in range(R.integers(0,8)):
            b,e=R.uniform(-.8,.8,2)*q; cv2.circle(s,(int(cx+b),int(cy+e*.8)),1,(230,245,250),-1)
        ys,xs=np.nonzero(m>.5)
        if len(xs)<60: continue
        x0,x1,y0,y1=xs.min(),xs.max(),ys.min(),ys.max(); o.append(('bubble',(x0+x1)/2,(y0+y1)/2,float(x1-x0),float(y1-y0))); return np.clip(s,0,255).astype(np.uint8)
    return s
def paste(s,o,R,src):
    f,k,x,y,w,h=src[R.integers(len(src))]; a=img(f); x0,y0,x1,y1=int(x-w/2)-2,int(y-h/2)-2,int(x+w/2)+3,int(y+h/2)+3
    x0,y0=max(0,x0),max(0,y0); c=a[y0:y1,x0:x1].copy()
    if R.random()<.5: c=c[:,::-1]
    if k=='petal':
        q=cv2.cvtColor(c,cv2.COLOR_BGR2HSV); q[...,0]=(q[...,0].astype(int)+R.integers(180))%180; q[...,1]=np.clip(q[...,1]*R.uniform(.5,1.6),0,255); c=cv2.cvtColor(q,cv2.COLOR_HSV2BGR)
        ny=R.uniform(90,440); z=R.uniform(.7,1.4)*1.0
    else:
        ny=float(np.clip(y+R.uniform(-60,60),130,460)); z=float(np.clip((.143*ny-8.5)/(.143*y-8.5),.5,2))*R.uniform(.9,1.1)
    c=cv2.resize(c,None,fx=z,fy=z,interpolation=cv2.INTER_AREA if z<1 else cv2.INTER_LINEAR); H,W=c.shape[:2]
    nx=R.uniform(20,940)
    if hud(nx,ny) or not(1<nx-W/2 and nx+W/2<958 and ny+H/2<510 and ny-H/2>1): return s
    if any(k2 not in('star','bubble','nobub') and abs(nx-a)<(W+w2)/2 and abs(ny-b)<(H+h2)/2 for k2,a,b,w2,h2 in o): return s
    m=np.zeros((H,W),np.float32); cv2.ellipse(m,(W//2,H//2),(max(1,int(W/2-1)),max(1,int(H/2-1))),0,0,360,1,-1); m=cv2.GaussianBlur(m,(3,3),0)[...,None]
    X,Y=int(nx-W/2),int(ny-H/2); s=s.copy(); s[Y:Y+H,X:X+W]=(s[Y:Y+H,X:X+W]*(1-m)+c*m).astype(np.uint8); o.append((k,nx,ny,w*z,h*z)); return s
def leaf(s,o,R):
    d=R.uniform(16,42) if R.random()<.75 else R.uniform(42,95); t=np.linspace(0,1,24); fat=R.uniform(.3,.5); p=R.uniform(.5,.8); q=R.uniform(.7,1.3)
    b=t**p*(1-t)**q; b=b/b.max()*fat; bend=R.uniform(-.25,.25)*(t*(1-t))*4
    P=np.concatenate([np.stack([t-.5,b+bend],1),np.stack([t-.5,-b*R.uniform(.5,1)+bend],1)[::-1]]); P[:,1]*=R.uniform(.35,1); a=R.uniform(0,2*np.pi)
    P=P@np.array([[np.cos(a),-np.sin(a)],[np.sin(a),np.cos(a)]])*d
    nx,ny=R.uniform(20,940),(R.uniform(70,250) if R.random()<.65 else R.uniform(250,430))
    if hud(nx,max(ny,101)): return s
    P=(P-(P.max(0)+P.min(0))/2+[nx,ny]).astype(np.float32); x0,y0=P.min(0); x1,y1=P.max(0); w,h=x1-x0,y1-y0
    if w<7 or h<7 or any(k not in('star','bubble','nobub') and abs(nx-a_)<(w+w2)/2 and abs(ny-b_)<(h+h2)/2 for k,a_,b_,w2,h2 in o): return s
    X0,Y0=max(0,int(x0)-3),max(0,int(y0)-3); X1,Y1=min(960,int(x1)+4),min(512,int(y1)+4); m=np.zeros((Y1-Y0,X1-X0),np.uint8); cv2.fillPoly(m,[((P-[X0,Y0])*16).astype(np.int32)],255,cv2.LINE_AA,4)
    c=[(235,235,238),(235,235,238),(225,60,25),(225,60,25),(40,40,225),(60,215,250),(235,220,60),(40,130,20),(35,32,32),(150,90,225),(150,40,90),(30,140,250)][R.integers(12)]
    c=np.clip(np.array(c)*R.uniform(.7,1.1)+R.uniform(-15,15,3),0,255); g=R.uniform(0,2*np.pi); yy,xx=np.mgrid[:m.shape[0],:m.shape[1]]; r=(xx*np.cos(g)+yy*np.sin(g)); r=(r-r.min())/max(1,np.ptp(r)); sh=(R.uniform(.45,1)+(1.1-.45)*R.uniform(0,.8)*r)[...,None]
    e=(m/255.)[...,None]*(1 if R.random()<.8 else R.uniform(.6,1)); s=s.copy(); s[Y0:Y1,X0:X1]=np.clip(s[Y0:Y1,X0:X1]*(1-e)+c*sh*e,0,255).astype(np.uint8); o.append(('petal',nx,ny,w,h)); return s
def sample(R,f=None):
    if f is None: f=(TRW if R.random()<.75 or not FREE else FREE); f=f[R.integers(len(f))]
    lab=f in L; s=img(f); o=[tuple(t) for t in L.get(f,[])]
    for _ in range(R.integers(1,4) if R.random()<.35 else 0): s=bubble(s,o,R)
    if lab:
        for _ in range(0 if f in PART else R.integers(0,4)): s=paste(s,o,R,TOK)
    for _ in range(R.integers(1,5) if R.random()<.55 else 0): s=paste(s,o,R,PET) if R.random()<.35 else leaf(s,o,R)
    if lab or 1:
        for _ in range(R.integers(1,4) if R.random()<.45 else 0): s=disc(s,o,R)
    # move, scale, mirror
    z=R.uniform(.85,1.2); fl=R.random()<.5; M=np.array([[z,0,480-480*z+R.uniform(-60,60)],[0,z,256-256*z+R.uniform(-25,25)]],np.float32)
    if fl: M=np.array([[-M[0,0],0,959-M[0,2]],M[1]],np.float32)
    s=cv2.warpAffine(s,M,(960,512),flags=cv2.INTER_LINEAR,borderValue=(110,110,110))
    o=[(k,M[0,0]*x+M[0,2],M[1,1]*y+M[1,2],w*z,h*z) for k,x,y,w,h in o]
    a=s.astype(np.float32)
    if R.random()<.8: a=(a-128)*R.uniform(.8,1.2)+128+R.uniform(-22,22); a*=R.uniform(.93,1.07,3)
    if R.random()<.2: a*=R.uniform(.45,.8)
    if R.random()<.3: a+=R.normal(0,R.uniform(1,6),a.shape)
    a=np.clip(a,0,255).astype(np.uint8)
    if R.random()<.3: a=cv2.imdecode(cv2.imencode('.jpg',a,[1,int(R.integers(45,90))])[1],1)
    return a,o,(.5 if f in PART else 1)*lab,f in BUB
def target(o,lab):
    hm=np.zeros((7,64,120),np.float32); box=np.zeros((4,64,120),np.float32); bm=np.zeros((64,120),np.float32); ig=np.zeros((64,120),np.float32); nb=ig.copy(); yy,xx=np.mgrid[:64,:120]
    for k,x,y,w,h in o:
        if k=='ignore': ig[max(0,int((y-h/2)/8)):int((y+h/2)/8)+1,max(0,int((x-w/2)/8)):int((x+w/2)/8)+1]=1
    for k,x,y,w,h in o:
        if k=='nobub': nb[max(0,int((y-h/2)/8)):int((y+h/2)/8)+1,max(0,int((x-w/2)/8)):int((x+w/2)/8)+1]=1
        if k in('ignore','nobub'): continue
        gx,gy=int(x/8),int(y/8)
        if not(0<=gx<120 and 0<=gy<64 and x>=0 and y>=0): continue
        sx,sy=max(.6,w/8*.17),max(.6,h/8*.17)
        g=np.exp(-((xx-gx)**2/(2*sx*sx)+(yy-gy)**2/(2*sy*sy))); hm[K[k]]=np.maximum(hm[K[k]],g)
        for j in range(max(0,gy-1),min(64,gy+2)):
            for i in range(max(0,gx-1),min(120,gx+2)):
                if g[j,i]>.35 or (i==gx and j==gy):
                    if bm[j,i]<g[j,i]: box[:,j,i]=np.log(max(w,3)/16),np.log(max(h,3)/16),x/8-i,y/8-j; bm[j,i]=g[j,i]
        ig[gy,gx]=0
    return hm,box,bm,ig,nb
def rule(k,x,y,w,h):   # what dm_Ai keeps, roughly
    if x>768 and y<307 or (y>430 and 336<x<624) or (x<165 and y<330): return False
    if y<(61 if k=='petal' else 102): return False
    if k=='bubble': return True
    if k=='token':
        q=max(w,h)/max(5,.143*y-8.5); return .72<q<3.5
    return True
