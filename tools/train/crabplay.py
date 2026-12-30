"""What the AI is measured against, and the measuring. crabplay.py [mind.pt]"""
import torch, sys, crabsim as c
from crabsim import Fight, WAYS, AHEAD
def still(f, e): return torch.zeros(len(f), dtype=torch.long)
def chance(f, e): return torch.randint(0, 9, (len(f),))
def rules(f, e):
    """written rules like dm_Ai.Dodge: out of spots by the shortest way, else to the nearest token"""
    deep = f[:,:36].view(-1,9,4); edge = f[:,72:108].view(-1,9,4)
    bad = (deep.clamp(min=0)*torch.tensor([.3,1,1,.6])).sum(-1)*4 + (-edge).clamp(min=0).sum(-1)*3 + (edge < .1).float().sum(-1)*.3
    crab = f[:,120:122]*8; lane = (crab[:,None,0] - (WAYS*2.5)[None,:,0]).abs(); bad = bad + ((2.5 - lane).clamp(min=0)*.25) + ((crab[:,1,None] - (WAYS*2.5)[None,:,1]) < 4).float()*2
    return (f[:,108:117] - bad).argmax(1)
def measure(act, n=2048, seed=99, real=None, steps=c.STEPS):
    e = Fight(n, seed, real); tot = {}
    with torch.no_grad():
        for _ in range(steps):
            _, _, i = e.step(act(e.see(), e))
            for k, v in i.items(): tot[k] = tot.get(k, 0) + v.float().sum().item()
    m = n*steps*c.DT/60; r = {k: v/m for k, v in tot.items()}; ends = tot['dead'] + tot['out'] + tot['late']
    return f"a minute: {r['claw']:.2f} claws, {r['nut']:.2f} coconuts, {r['body']:.2f} times into the crab, {r['tok']:.1f} tokens, {r['dead']:.3f} deaths, {r['out']:.3f} times out of the field | fights of 1 minute survived {100*tot['late']/max(1,ends):.1f}%"
if __name__ == '__main__':
    torch.manual_seed(1); who = dict(still=still, chance=chance, rules=rules)
    for p in sys.argv[1:]:
        import crabtrain; m = crabtrain.load(p); who[p] = lambda f, e, m=m: m.pi(f).argmax(1)
    for k, v in who.items(): print(f'{k:12}', measure(v), flush=True)
