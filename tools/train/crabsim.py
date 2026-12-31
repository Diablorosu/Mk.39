"""A pretend Coconut Crab fight, many at once. Units: tiles and seconds; the crab's wall is ahead (y up), x to the right.
Known from the wiki: 3 times 7 claw hits of 40, then 8 coconuts of 150, the first on the player; touching the crab 180; leaving the field heals it.
Measured in pictures of a real fight (23 December, camera straight ahead): field 30 x 21 tiles; the crab goes along its wall to the player, stands still, and
strikes 7 times in 1.7 s, in turn straight ahead and slanting away from the player, to the front edge of the field; 1.6 to 2 s between bursts; then a red spot each
1.06 s, 5 tiles from middle to rim, landing 2.15 s later. Measured in the AI's own fights (30 December): health is 250, a claw takes 40, a coconut 150, and coming near the crab 180: its legs reach
about 9.5 tiles from its wall and 8 to each side; standing on in there cost nothing more for some seconds. What differs or was not to be seen is drawn anew for every fight (see draw).
Measured on 31 December over 436 red spots: the game judges a coconut by where the player was 0.3 s before the health bar drops, that is about 1.6 s after its spot appears, and within the drawn spot. Two deaths of
5 and 6 claw hits in a row, 4 to 5.5 tiles beside the middle of the crab: the claws come from its arms, and the slanting ones are often aimed at the player. Closer than 8 tiles sideways to the crab there were 10 claw hits
a minute, further away 0.65: that far they do not reach (reach). They do reach the front edge."""
import torch, math
DT = 0.1; STEPS = 600; K = 5; T = 12; ROCKS = ((-14., -3.5, 3.1), (13., .4, 3.4))           # a decision each 0.1 s, a minute a fight, at most 5 spots and 12 tokens at once
s = math.sqrt(0.5)
WAYS = torch.tensor([[0,0],[0,1],[s,s],[1,0],[s,-s],[0,-1],[-s,-s],[-1,0],[-s,s]])   # stay, then clockwise from ahead
AHEAD = torch.tensor([0.2, 0.45, 0.8, 1.3])    # how many seconds of walking the AI looks ahead
FLIP = [0, 1, 8, 7, 6, 5, 4, 3, 2]
SIZE = 9*4*3 + 9 + 3 + 2 + 4 + 9 + 1 + 1 + 2 + 2
def features(me, spot, r, age, on, crab, crabv, seen, tok, ton, X, Y, speed, last, quiet, claw, hurt, health):
    """what the AI is told; lib/CrabMind.ahk has to work out exactly the same"""
    n = len(me); p = me[:,None,None] + WAYS[None,:,None]*AHEAD[None,None,:,None]*speed[:,None,None,None]     # n,9,4,2
    d = (p[:,:,:,None] - spot[:,None,None]).norm(dim=-1)                                                    # n,9,4,K
    deep = torch.where(on[:,None,None], ((r[:,None,None] + 0.45 - d)/2).clamp(-1, 1), torch.tensor(-1.))
    top, i = deep.max(-1)
    old = (age[:,None,None].expand_as(deep).gather(-1, i[...,None])[...,0]/2).clamp(0, 1)*(top > -1)
    edge = (torch.minimum(X[:,None,None] - p[...,0].abs(), Y[:,None,None] - p[...,1].abs())/2).clamp(-1, 1)
    to = tok - me[:,None]; far = to.norm(dim=-1); pull = torch.where(ton, torch.exp(-far/3), torch.tensor(0.))
    unit = to/(far[...,None] + 1e-6)
    smell = (pull[:,None]*(torch.einsum('nkc,wc->nwk', unit, WAYS)).clamp(min=0)).sum(-1).clamp(max=3)      # n,9
    f2 = torch.where(ton, far, torch.tensor(99.)); near, j = f2.min(1); has = near < 98
    nt = torch.where(has[:,None], (to[torch.arange(n), j]/6).clamp(-1, 1), torch.tensor(0.))
    c = torch.cat([((crab - me)/8).clamp(-2, 2), (crabv[:,None]/8).clamp(-1, 1), seen[:,None].float()], 1)
    return torch.cat([top.flatten(1), old.flatten(1), edge.flatten(1), smell, nt, has[:,None].float(),
        torch.stack([me[:,0]/X, me[:,1]/Y], 1), c, torch.nn.functional.one_hot(last, 9).float(), speed[:,None]/8, (quiet[:,None]/3).clamp(max=1), (claw/3).clamp(max=1), (hurt[:,None]/1.5).clamp(max=1), health[:,None]], 1)
class Fight:
    def __init__(self, n, seed=0, real=None):
        self.n = n; self.g = torch.Generator().manual_seed(seed); self.i = torch.arange(n); self.real = real or {}
        z = lambda *a: torch.zeros(n, *a)
        for name, size in dict(me=(2,), true=(K,2), shown=(K,2), r=(K,), sr=(K,), left=(K,), age=(K,), tok=(T,2), tleft=(T,), hist=(3,), hp=(), cx=(), wait=(), v=(),
                quiet=(), claw=(2,), arm=(), aim=(), hurt=(), soon=(), haze=(), dir=(), t=(), safe=(), cobs=(2,), cseen=(), drift=(2,)).items(): setattr(self, name, z(*size))
        self.known = torch.zeros(n, K, dtype=torch.bool); self.phase = torch.zeros(n, dtype=torch.long); self.count = torch.zeros(n, dtype=torch.long); self.last = torch.zeros(n, dtype=torch.long)
        self.old = torch.zeros(n, 3, dtype=torch.long); self.P = {}
        self.draw(torch.ones(n, dtype=torch.bool))
    def u(self, a, b, *size): return a + (b - a)*torch.rand(self.n, *size, generator=self.g)
    def draw(self, m):
        new = dict(X=self.u(14.5, 15.5), Y=self.u(10, 11), gap=self.u(-.5, 1.5), body=self.u(6.5, 9), line=self.u(-.3, 1.2), spare=self.u(3, 8), cspeed=self.u(7, 12), pause=self.u(1.5, 2.2), every=self.u(.21, .28), half=self.u(1.8, 2.8), slant=self.u(.5, 1.2),
            other=(self.u(0, 1) < .35).float(), chase=(self.u(0, 1) < .25)*self.u(0, 5), jump=self.u(1, 1.12), fall=self.u(1.4, 1.85), arm=self.u(0, 4.5), aims=self.u(0, .8), deepen=self.u(1, 1.25), linger=self.u(0, .5), fog=self.u(0, .15), sees=self.u(.3, .9), reach=self.u(4.5, 6), big=self.u(5, 6.1), first=self.u(1.9, 2.9), rest=self.u(1.5, 2.6), speed=self.u(5.5, 12),
            late=self.u(1, 3).long().clamp(max=2).float(), notice=self.u(.25, .6), miss=self.u(0, .3), blur=self.u(0, 1), rate=self.u(.4, 1.6), stay=self.u(4, 10), soak=self.u(.95, 1.05), health=self.u(235, 260), wall=self.u(0, 1.))
        for k, (a, b) in self.real.items(): new[k] = self.u(a, b)
        for k, v in new.items(): self.P[k] = torch.where(m, v, self.P[k]) if k in self.P else v
        P = self.P; mm = m[:,None]
        self.me = torch.where(mm, torch.stack([self.u(-.7,.7)*P['X'], self.u(-.8,-.1)*P['Y']], 1), self.me)
        first = self.u(0,1) < .5; arrive = torch.stack([self.u(3.5, 7), self.u(0, 2.5)], 1); self.me = torch.where(mm & first[:,None], arrive, self.me)   # where the way to the field ends
        for name in ('left','age','tleft'): setattr(self, name, torch.where(mm, torch.tensor(0.), getattr(self, name)))
        for name, v in dict(hp=P['health'], cx=torch.where(first, self.u(-14, -9), self.u(-1,1)*P['X']*.7), wait=self.u(0,1.5), v=torch.zeros(self.n), quiet=torch.full((self.n,), 3.), hurt=torch.full((self.n,), 3.), soon=torch.full((self.n,), -9.), haze=torch.full((self.n,), -1.), dir=torch.ones(self.n), t=torch.zeros(self.n), safe=torch.zeros(self.n)).items(): setattr(self, name, torch.where(m, v, getattr(self, name)))
        self.phase = torch.where(m, torch.where(first, 0, (self.u(0, 4)).long().clamp(max=3)*2), self.phase); self.count = torch.where(m, torch.tensor(0), self.count)
        self.claw = torch.where(mm, torch.tensor(3.), self.claw); self.known &= ~mm; self.last = torch.where(m, 0, self.last); self.old = torch.where(mm, 0, self.old); self.drift = torch.where(mm, torch.tensor(0.), self.drift)
        self.cobs = torch.where(mm, torch.stack([self.cx, P['Y']], 1), self.cobs)
    def see(self):
        P = self.P; me = self.me + self.drift
        jitter = P['blur'][:,None,None]*.4*torch.randn(self.n, K, 2, generator=self.g)
        far = self.shown - self.me[:,None]; far = torch.stack([far[...,0], torch.where(far[...,1] > 0, far[...,1]*P['deepen'][:,None], far[...,1])], -1)   # what lies behind the character seems farther than it is
        return features(me, me[:,None] + far + jitter, self.sr, self.age, self.known & (self.left > -P['linger'][:,None]), self.cobs, self.v, self.cseen < 1, self.tok + self.drift[:,None], (self.tleft > 0) & self.view(self.tok),
            P['X'], P['Y'], P['speed'], self.last, self.quiet, self.claw, self.hurt, self.hp/P['health'])
    def view(self, at):
        """whether the camera shows a place: not what is more than 6 tiles behind the character or far to a side"""
        x, y = (at - self.me[:,None]).unbind(-1); return (y > -6) & (x.abs() < 1.32*(.92*(y + 12.4) + 2.5) - 1)
    def step(self, a):
        """phases: 0, 2, 4 = goes to the player, 1, 3, 5 = seven claw hits, 6 = goes to the middle, 7 = eight coconuts"""
        P, n, i = self.P, self.n, self.i; cost = torch.zeros(n); self.t += DT
        self.old = torch.cat([a[:,None], self.old[:,:2]], 1); self.last = a
        do = self.old[i, P['late'].long()]; go = WAYS[do]*(P['speed']*DT)[:,None]
        near = (self.me[:,1] + self.drift[:,1] + 3*go[:,1] > 0) & ((self.me[:,0] + self.drift[:,0] - self.cobs[:,0]).abs() < 10) & (go[:,1] > 0)   # the macro takes no step nearer to the crab
        self.me = self.me + torch.stack([go[:,0], torch.where(near, torch.tensor(0.), go[:,1])], 1)
        for x, y, r in ROCKS:                       # the two big coconuts stand in the way, on the left in front and on the right in the middle
            off = self.me - torch.tensor([x, y]); far = off.norm(dim=1, keepdim=True); self.me = torch.where(far < r, torch.tensor([x, y]) + off/(far + 1e-6)*r, self.me)
        x, y = self.me.unbind(1); corner = (x > 7) & (y < -4); up = (y + 4).abs() < (x - 7).abs()   # the macro keeps out of the front right corner: a block hides the field there
        self.me = torch.stack([torch.where(corner & ~up, torch.tensor(7.), x), torch.where(corner & up, torch.tensor(-4.), y)], 1)
        wallY = P['Y'] + P['gap']; out = (self.me[:,0].abs() > P['X'] + 1) | (self.me[:,1].abs() > P['Y'] + 1)
        # the crab
        ph = self.phase; go = ph % 2 == 0; goal = torch.maximum(torch.minimum(self.me[:,0], P['X'] - 1), 1 - P['X']); goal = torch.where(ph == 6, self.cx, goal)
        lim = torch.where(go, P['cspeed'], P['chase']*(ph < 6))*DT; move = torch.maximum(torch.minimum(goal - self.cx, lim), -lim)
        self.cx = self.cx + move; self.wait = self.wait - DT; there = go & (self.wait <= 0)
        self.phase = torch.where(there, ph + 1, ph); self.count = torch.where(there, 0, self.count); self.wait = torch.where(there, torch.tensor(0.), self.wait)
        side = torch.where(self.me[:,0] > self.cx, -1., 1.)*(1 - 2*P['other']); self.dir = torch.where(there, side, self.dir)
        self.arm = torch.where(there, P['arm']*self.u(-1, 1).sign(), self.arm)   # the claws come from the left or the right arm, not from the middle of the crab
        self.aim = torch.where(there, torch.where(self.u(0, 1) < P['aims'], (self.me[:,0] - self.cx - self.arm)/(wallY - self.me[:,1]).clamp(min=3), self.dir*P['slant']), self.aim)   # often the slanting ones go to where the player stood
        # claws: straight ahead and slanting, in turn
        claw = (self.phase % 2 == 1) & (self.phase < 7); strike = claw & (self.wait <= 0) & (self.count < 7)
        deep = wallY - self.me[:,1]; lane = self.cx + torch.maximum(torch.minimum(self.arm + torch.where(self.count % 2 == 1, self.aim*deep, torch.tensor(0.)), P['reach']), -P['reach'])
        clawed = strike & ((self.me[:,0] - lane).abs() < P['half'] + .4); self.count = self.count + strike; self.wait = torch.where(strike, P['every'], self.wait)
        done = claw & (self.count >= 7) & (self.wait <= 0); self.phase = torch.where(done, self.phase + 1, self.phase)
        self.wait = torch.where(done, torch.where(self.phase == 6, P['first'], P['pause']*self.u(.9, 1.1)), self.wait)
        self.haze = torch.where((self.haze < 0) & (self.u(0,1) < P['fog']*DT), self.u(1, 7), self.haze - DT)   # picked flowers look like claws at times
        shows = torch.where(claw, self.u(0,1) < P['sees'], self.u(0,1) < .03) | ((self.haze > 0) & (self.u(0,1) < .6)); fresh = shows & (self.claw[:,0] > .8)
        self.claw = torch.stack([torch.where(shows, 0., self.claw[:,0] + DT), torch.where(fresh, 0., self.claw[:,1] + DT)], 1)
        # coconuts
        nuts = (self.phase == 7) & ~there; throw = nuts & (self.wait <= 0) & (self.count < 8)
        first = (self.count == 0)[:,None]; at = torch.where(first, self.me, torch.stack([self.u(-1,1)*P['X'], self.u(-1,1)*P['Y']], 1)); slot = self.count % K
        put = torch.zeros(n, K, dtype=torch.bool); put[i, slot] = throw; pp = put[...,None]
        self.true = torch.where(pp, at[:,None], self.true); self.r = torch.where(put, (P['big']*self.u(.95,1.05))[:,None], self.r); self.left = torch.where(put, P['fall'][:,None], self.left)
        self.shown = torch.where(pp, at[:,None] + (P['blur']*1.)[:,None,None]*(self.u(0,1,K,2) - .5), self.shown); self.sr = torch.where(put, torch.tensor(5.1), self.sr); self.age = torch.where(put, torch.tensor(0.), self.age); self.known &= ~put
        self.count = self.count + throw; self.wait = torch.where(throw, P['jump'], self.wait)
        live = self.left > 0; self.left = self.left - DT*live; land = live & (self.left <= 0)
        nut = (land & ((self.true - self.me[:,None]).norm(dim=-1) < self.r + .3)).any(1)
        self.age = self.age + DT; self.known |= (self.left > 0) & (self.age > P['notice'][:,None]) & self.view(self.true) & (self.u(0,1,K) > P['miss'][:,None])
        end = nuts & (self.count >= 8) & (self.wait <= P['jump'] - P['rest']); self.phase = torch.where(end, 1, self.phase); self.count = torch.where(end, 0, self.count); self.wait = torch.where(end, 0., self.wait); self.dir = torch.where(end, side, self.dir); self.aim = torch.where(end, self.dir*P['slant'], self.aim); self.quiet = torch.where((self.known & (self.left > 0)).any(1), torch.tensor(0.), self.quiet + DT)
        self.safe = self.safe - DT; body = ((self.me[:,0] - self.cx).abs() < P['body']) & (self.me[:,1] > P['line']) & (self.safe <= 0); self.safe = torch.where(body, P['spare'], self.safe)
        # tokens fall round the player and all over the field, some of them false
        free = self.tleft <= 0; k = free.float().argmax(1); drop = free.any(1) & (self.u(0,1) < P['rate']*DT); near = self.u(0,1) < .6
        where = torch.where(near[:,None], self.me + 3*torch.randn(n, 2, generator=self.g), torch.stack([self.u(-1,1)*P['X'], self.u(-1,1)*P['Y']], 1))
        where = torch.stack([torch.maximum(torch.minimum(where[:,0], P['X']), -P['X']), torch.maximum(torch.minimum(where[:,1], P['Y']), -P['Y'])], 1)
        self.tleft = (self.tleft - DT); put = torch.zeros(n, T, dtype=torch.bool); put[i, k] = drop; self.tok = torch.where(put[...,None], where[:,None], self.tok); self.tleft = torch.where(put, P['stay'][:,None], self.tleft)
        got = (self.tleft > 0) & ((self.tok - self.me[:,None]).norm(dim=-1) < 1); self.tleft = torch.where(got, torch.tensor(0.), self.tleft); got = got.sum(1).float()
        # what the macro sees of the crab: its health bar, blurred and not always; where the character is, is known less and less exactly
        see = self.u(0,1) > P['miss']; self.cseen = torch.where(see, torch.tensor(0.), self.cseen + DT)
        last = self.cobs[:,0]; self.cobs = torch.where(see[:,None], torch.stack([self.cx, P['Y'] + P['wall']], 1) + self.drift + P['blur'][:,None]*torch.randn(n, 2, generator=self.g), self.cobs)
        self.v = torch.where(see, .7*self.v + .3*(self.cobs[:,0] - last)/DT, self.v)
        self.drift = self.drift*.995 + .04*P['blur'][:,None]*2*torch.randn(n, 2, generator=self.g)
        harm = (40*clawed + 150*nut + 180*body)*P['soak']; self.hp = torch.minimum(self.hp - harm + 2.4*DT, P['health']); dead = self.hp <= 0; late = self.t >= STEPS*DT - .05
        was = self.soon > 0; self.soon = self.soon - DT; self.hurt = torch.where(was & (self.soon <= 0), torch.tensor(0.), self.hurt + DT); self.soon = torch.where((harm > 0) & (self.soon <= 0), torch.tensor(.28), self.soon)   # the health bar tells it a moment later
        reward = .08*got - harm/40 - 8*dead - 5*out - .05*(((self.me[:,0].abs() > P['X']) | (self.me[:,1].abs() > P['Y'])).float())
        info = dict(claw=clawed, nut=nut, body=body, tok=got, dead=dead, out=out, late=late & ~dead & ~out)
        over = dead | out | late
        if over.any(): self.draw(over)
        return reward, over, info
def mirror(f):
    """the same moment seen in a mirror. Not used in training since the big coconuts are known, which differ left and right"""
    g = f.clone(); a = 0
    for k in range(3): g[:,a:a+36] = f[:,a:a+36].view(-1,9,4)[:,FLIP].flatten(1); a += 36
    g[:,a:a+9] = f[:,a:a+9][:,FLIP]; a += 9
    g[:,a] = -f[:,a]; g[:,a+3] = -f[:,a+3]; g[:,a+5] = -f[:,a+5]; g[:,a+7] = -f[:,a+7]; a += 9
    g[:,a:a+9] = f[:,a:a+9][:,FLIP]
    return g
