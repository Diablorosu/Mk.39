import sys,torch,numpy as np
from model import *; import data as D
CUT={'token':.45,'petal':.25,'star':.45,'mark':.45,'bloom':.45}
def run(net,files,cut=None,why=None):
    cut=cut or CUT; r={k:[0,0,0] for k in CUT}
    with torch.no_grad():
        for f in files:
            x=torch.tensor(D.img(f).transpose(2,0,1).astype(np.float32)/127.5-1)[None]; F_=finds(net(x),.05)[0]; lab=D.L.get(f)
            ig=[o for o in (lab or []) if o[0]=='ignore']
            for k in CUT:
                if f in D.PART and k not in('petal','star'): continue
                want=[o[1:] for o in (lab or []) if o[0]==k and D.rule(k,*o[1:])]; r[k][0]+=len(want); used=set()
                for t in sorted((t for t in F_ if t[0]==k and t[1]>=cut[k] and D.rule(*((t[0],)+t[2:]))),key=lambda t:-t[1]):
                    hit=[i for i,o in enumerate(want) if abs(o[0]-t[2])<max(8,o[2]*.5) and abs(o[1]-t[3])<max(8,o[3]*.5)]
                    n=[i for i in hit if i not in used]
                    if n: used.add(n[0]); r[k][1]+=1
                    elif hit: pass
                    elif k!='token' and k!='star' and any(abs(o[1]-t[2])<o[3]/2 and abs(o[2]-t[3])<o[4]/2 for o in ig): pass
                    else:
                        i=k=='token' and any(abs(o[1]-t[2])<6 and abs(o[2]-t[3])<6 for o in ig)
                        r[k][2]+=1
                        if why is not None: why.append((f,k,round(t[1],2),*map(int,t[2:]),'ign' if i else ''))
    return r
if __name__=='__main__':
    pass
    for p in sys.argv[1:]:
        n=Net(p).eval(); print(p,'held (there, found, wrong)',run(n,D.HELD)); print('   seen',run(n,D.TR)); r=run(n,D.FREE); print('   unlabelled star finds',r['star'][2])
