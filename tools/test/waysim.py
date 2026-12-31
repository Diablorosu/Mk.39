# Tries the ways home on a flat map with walls, from many starting spots, with steps that come out too long or short.
# python3 tools/test/waysim.py [field ["way"]]   Map pixels of D's top-down map: 2.2 a tile, camera right = map left, forward = map down.
import re,sys,random,math,os
P=2.2;R=1.0
W=[(166,310,166,347),(163,115,163,187),(437,226,337,226),(291,187,250,187),(437,187,310,187),(288,187,288,242),(312,187,312,242),   # fence above the ground, sides of the ramp behind gate 5
 (163,187,163,284),(142,245,142,290),(60,245,142,245),                          # red slab beside Sunflower
 (187,286,209,286),(209,250,209,286),                                           # Sunflower's fence: open for 6 tiles by the 3
 (330,294.6,268.4,294.6),(261,294.6,246.4,294.6),                               # Dandelion's fence and its small gap
 (215.2,281.5,215.2,294),(215.2,294,220,294),                                   # corner right of the bee shop
 (218,303.5,227,297.5),(256,297.5,265,306),                                     # wooden boards
 (337,242,337,335),(163,346.6,335,346.6)]
def box(a,b,c,d):W.extend([(a,b,c,b),(c,b,c,d),(c,d,a,d),(a,d,a,b)])
box(163,284,174,291);box(289,180,291.5,187);box(216,265.6,232.6,271);box(200,302,212,318);box(144,290,168,328);box(337,222,362,242);box(273,300,285,311);box(296,296,304,303)
C=[(253,287.4,.5),(309.4,287.4,.5),(320,290,.5),(324,283,.5),(278,260,.5),(324,257.5,.5),(223.2,279.4,2.6),(231,221,14)]
F=dict([("Pine Tree",(100,22,140,72)),("Mushroom",(236,192,284,234)),("Dandelion",(250,256,322,290)),("Blue Flower",(342,191,430,220)),("Sunflower",(167,214,205,282)),
 ("Rose",(90,204,152,240)),("Slab",(144,230,148,240)),("Bamboo",(337,122,415,152)),("Spider",(252,120,308,168)),("Strawberry",(183,120,225,170))])
W+=[(150,112,163,112),(163,107,163,112),(178,112,232,112),(178,107,178,112),(163,112,163,177),                      # gate 15, the grey building
 (162,178,168,178),(168,178,168,192),(168,192,163,192),       # dark rock on the way down
 (93,10,93,112),(93,15,236,15),(93,112,150,112)]                                  # Pine Tree's corner
SUNK=[(181,118,228,171),(175,171,228,186.4)]                                                        # Strawberry lies lower: no way out over its rim
def sunk(x,y):return any(a<x<c and b<y<d for a,b,c,d in SUNK)
def hit(x,y):
 for a,b,c,d in W:
  dx,dy=c-a,d-b;t=((x-a)*dx+(y-b)*dy)/(dx*dx+dy*dy);t=0 if t<0 else 1 if t>1 else t;u=x-a-t*dx;v=y-b-t*dy
  if u*u+v*v<R*R:return u,v
 for a,b,r in C:
  if (x-a)**2+(y-b)**2<(R+r)**2:return x-a,y-b
D=dict(f=(0,1),b=(0,-1),l=(1,0),r=(-1,0))
def walk(way,x,y,rnd,scale,trace=0):
 up=0
 for s in way.split():
  if s=='hop':up=1;continue
  m=re.match(r'([fblr]+)([\d.]+)$',s)
  if not m:continue
  vx=sum(D[k][0] for k in m[1]);vy=sum(D[k][1] for k in m[1]);n=math.hypot(vx,vy)*2;vx/=n;vy/=n
  t=float(m[2])*(scale*rnd.gauss(1,.03) if not trace else 1)+(0 if trace else rnd.gauss(0,.3))
  for _ in range(int(max(0,t)*P*2)):
   h=hit(x+vx,y+vy)
   if h and vx>0 and 160<x<166 and 230<y<280:h=0                                  # off the red slab, not onto it
   nx,ny=x+vx,y+vy
   if h:
    l=math.hypot(*h) or 1;ux,uy=h[0]/l,h[1]/l;k=min(0,vx*ux+vy*uy);nx,ny=x+vx-k*ux,y+vy-k*uy
    h=hit(nx,ny)                                                                  # round a corner instead of sticking to it
    if h:l=math.hypot(*h) or 1;nx+=h[0]/l*(R*1.02-l);ny+=h[1]/l*(R*1.02-l)
    if math.hypot(nx-x,ny-y)<.05 or hit(nx,ny):continue
   if ny<187<=y and 163<x<250:continue                                           # drops are one way
   if not up and sunk(x,y) and nx<228 and not sunk(nx,ny):continue
   x,y=nx,ny
  up=0
  if trace:print(' ',s,round(x),round(y))
 return x,y
def home(x,y):return y>313 and 160<x<335   # beside the hives: the search does the rest
def rate(way,f,n=300):
 rnd=random.Random(1);ok=0;bad={}
 for i in range(n):
  a,b,c,d=F[f];s=rnd.uniform(a,c),rnd.uniform(b,d);e=walk(way,*s,rnd,rnd.choice([.95,1,1,1.05,1.12,1.3]))
  if home(*e):ok+=1
  else:
   k=(round(e[0]/8)*8,round(e[1]/8)*8);bad.setdefault(k,[0,tuple(map(round,s))])[0]+=1
 return ok/n,sorted(bad.items(),key=lambda z:-z[1][0])[:3]
if __name__=='__main__':
 src=open(os.environ.get('FLIGHT','lib/Flight.ahk'),encoding='utf-8-sig').read()
 H=dict(re.findall(r'"([^"]+)", "([^"]+)"',re.search(r'Homes := Map\((.*?)\)\r?\n',src,re.S)[1]))
 a=sys.argv[1:]
 if a and len(a)>2:walk(a[1],*map(float,a[2].split(',')),random.Random(1),1,1)
 for f in [a[0]] if a else [k for k in F if k in H]:
  r,b=rate(a[1] if len(a)>1 else H[f],f);print(f'{f:12} {r:4.0%}',b)
