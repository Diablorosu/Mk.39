"""Writes the trained AI to lib/data/crab.bin and checks that vision.c decides the same as here, on moments of pretend fights. crabexport.py <mind.pt> [out]"""
import torch, sys, os, struct, ctypes as T, numpy as np, subprocess, tempfile, crabsim as c
from crabtrain import load
here = os.path.dirname(os.path.abspath(__file__)); src = here + '/../../lib/src/vision.c'
class Args(T.Structure): _fields_ = [(k, T.c_void_p) for k in ('scan','work','model','out')] + [(k, T.c_int) for k in ('stride','w','h','max')] + [('cut', T.c_float), ('force', T.c_int)]
def write(m, out):
    layers = [l for l in m.pi if hasattr(l, 'weight')]; b = struct.pack('<i', len(layers))
    for l in layers:
        w = l.weight.detach().numpy(); k = abs(w).max()/32767; b += struct.pack('<iif', w.shape[1], w.shape[0], k) + l.bias.detach().numpy().astype('<f4').tobytes() + np.round(w/k).astype('<i2').tobytes()
    open(out, 'wb').write(b); return b
def decide(lib, net, e, i):
    """one moment of fight i, told to vision.c as lib/CrabMind.ahk does"""
    P = e.P; me = e.me + e.drift; on = (e.known & (e.left > 0))[i]; t = (e.tleft > 0)[i] & e.view(e.tok)[i]; d = e.drift[i]
    s = [*me[i].tolist(), P['X'][i].item(), P['Y'][i].item(), P['speed'][i].item(), e.last[i].item(), e.quiet[i].item(), *e.claw[i].tolist(), *e.cobs[i].tolist(), e.v[i].item(), float(e.cseen[i] < 1), int(on.sum()), int(t.sum()), e.hurt[i].item(), (e.hp[i]/P['health'][i]).item()]
    for k in range(c.K):
        if on[k]: s += [*(e.shown[i,k] + d).tolist(), e.sr[i,k].item(), e.age[i,k].item()]
    for k in range(c.T):
        if t[k]: s += (e.tok[i,k] + d).tolist()
    s = (T.c_float*len(s))(*s); o = (T.c_float*9)(); a = Args(None, T.addressof(s), T.cast(net, T.c_void_p).value, T.addressof(o), 0, 0, 0, 0, 0, 7); return lib.vision(T.byref(a)), list(o)
if __name__ == '__main__':
    m = load(sys.argv[1]); net = write(m, sys.argv[2] if len(sys.argv) > 2 else here + '/../../lib/data/crab.bin'); so = tempfile.mkdtemp() + '/v.so'
    subprocess.run(['gcc', '-O3', '-ffast-math', '-shared', '-fPIC', '-w', src, '-o', so], check=True); lib = T.CDLL(so); e = c.Fight(200, 5); same = n = 0; most = 0; buf = T.create_string_buffer(net, len(net))
    for step in range(300):
        P = e.P; me = e.me + e.drift
        f = c.features(me, e.shown + e.drift[:,None], e.sr, e.age, e.known & (e.left > 0), e.cobs, e.v, e.cseen < 1, e.tok + e.drift[:,None], (e.tleft > 0) & e.view(e.tok), P['X'], P['Y'], P['speed'], e.last, e.quiet, e.claw, e.hurt, e.hp/P['health'])
        with torch.no_grad(): q = m.pi(f)
        if step % 10 == 0:
            for i in range(200): w, o = decide(lib, buf, e, i); same += w == q[i].argmax().item(); most = max(most, (torch.tensor(o) - q[i]).abs().max().item()); n += 1
        e.step(q.argmax(1))
    print(f"{'PASS' if same > .999*n else 'FAIL'} vision.c decides the same in {same} of {n} moments, values differ by at most {most:.4f}; {len(net)} bytes")
