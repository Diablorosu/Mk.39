"""Trains the AI for the Coconut Crab in the pretend fight (PPO). crabtrain.py <minutes> <out.pt> [start.pt]"""
import torch, sys, time, crabsim as c
from torch import nn
class Mind(nn.Module):
    def __init__(self, h=64):
        super().__init__(); net = lambda o, h: nn.Sequential(nn.Linear(c.SIZE, h), nn.ReLU(), nn.Linear(h, h), nn.ReLU(), nn.Linear(h, o))
        self.pi = net(9, h); self.v = net(1, 128); self.pi[-1].weight.data *= .01; self.pi[-1].bias.data *= 0
def load(p): m = Mind(); m.load_state_dict(torch.load(p)); return m
def train(minutes, out, start=None, N=1024, L=64, gamma=.985, lam=.95):
    from crabplay import measure
    torch.manual_seed(0); m = load(start) if start else Mind(); opt = torch.optim.Adam(m.parameters(), 3e-4 if start else 7e-4, eps=1e-5); e = c.Fight(N, 1); f = e.see(); t0 = time.time(); it = 0; flip = torch.tensor(c.FLIP); lr0 = opt.param_groups[0]['lr']
    while (gone := (time.time() - t0)/60/minutes) < 1:
        opt.param_groups[0]['lr'] = lr0*(1 - .9*gone); F, A, LP, V, R, D = [], [], [], [], [], []
        with torch.no_grad():
            for _ in range(L):
                d = torch.distributions.Categorical(logits=m.pi(f)); a = d.sample(); F.append(f); A.append(a); LP.append(d.log_prob(a)); V.append(m.v(f)[:,0]); r, o, _ = e.step(a); f = e.see(); R.append(r); D.append(o.float())
            nxt = m.v(f)[:,0]; adv = []; g = torch.zeros(N)
            for t in reversed(range(L)): delta = R[t] + gamma*(1-D[t])*nxt - V[t]; g = delta + gamma*lam*(1-D[t])*g; adv.append(g); nxt = V[t]
        F, A, LP, V = map(torch.cat, (F, A, LP, V)); adv = torch.cat(adv[::-1]); ret = adv + V; ent = .01*(1 - gone)
        for _ in range(3):
            for ix in torch.randperm(len(F)).split(8192):
                x, a = F[ix], A[ix]
                if torch.rand(()) < .5: x, a = c.mirror(x), flip[a]
                d = torch.distributions.Categorical(logits=m.pi(x)); q = (d.log_prob(a) - LP[ix]).exp(); ad = adv[ix]; ad = (ad - ad.mean())/(ad.std() + 1e-8)
                loss = -torch.min(q*ad, q.clamp(.8, 1.2)*ad).mean() + .5*(m.v(x)[:,0] - ret[ix]).pow(2).mean()*.5 - ent*d.entropy().mean()
                opt.zero_grad(); loss.backward(); nn.utils.clip_grad_norm_(m.parameters(), .5); opt.step()
        it += 1
        if it % 25 == 0: print(f'{(time.time()-t0)/60:.1f} min, {it*N*L/1e6:.1f} M steps, reward {torch.stack(R).mean()/c.DT*60:.1f} a minute', flush=True); torch.save(m.state_dict(), out)
    torch.save(m.state_dict(), out); print(measure(lambda f, e: m.pi(f).argmax(1)))
if __name__ == '__main__': train(float(sys.argv[1]), sys.argv[2], *sys.argv[3:])
