#!/usr/bin/env python3
"""exe.py <source folder> <out.exe> [build id]: makes Diablo Macro.exe. Needs only Python.
The exe is submacros/AutoHotkey32.exe with other resources: the launcher script, every file of the macro, the icon and the version."""
import sys, os, struct, hashlib, re, subprocess
HERE = os.path.dirname(os.path.abspath(__file__))
SKIP = ('tools/', '.git', 'settings/', 'app/', 'Mk.39 Settings')
def files(src):
    if os.path.exists(os.path.join(src, '.git')):
        # only what git knows: never settings, logs or leftovers. A new file has to be added with git add first
        ask = lambda *a: [n for n in subprocess.check_output(['git', '-C', src, 'ls-files', '-z', *a]).decode().split('\0') if n]
        strange = [n for n in ask('-o', '--exclude-standard') if not n.startswith(SKIP)]
        if strange: sys.exit('Not known to git (git add or delete them first): ' + ', '.join(strange))
        names = [n for n in ask() if os.path.exists(os.path.join(src, n))]
    else:
        names = [os.path.relpath(os.path.join(d, f), src) for d, _, fs in os.walk(src) for f in fs]
    return sorted(n for n in names if not n.startswith(SKIP))
def version(src):
    return re.search(r'VersionID := "([\d.]+)"', open(src + '/modules/begin.ahk', encoding='utf-8-sig').read())[1]
def pad(b, n=4): return b + b'\0' * (-len(b) % n)
def node(key, value=b'', kids=(), text=0):
    b = pad(b'\0' * 6 + (key + '\0').encode('utf-16le')) + value
    for k in kids: b = pad(b) + k
    return struct.pack('<HHH', len(b), len(value) // 2 if text else len(value), text) + b[6:]
def versioninfo(v):
    n = [int(x) for x in v.split('.')] + [0]; hi, lo = n[0] << 16 | n[1], n[2] << 16 | n[3]
    rows = [('FileDescription', 'Mk.39 Macro'), ('FileVersion', v), ('ProductName', 'Mk.39 Macro'), ('ProductVersion', v), ('InternalName', 'Mk.39 Macro')]
    table = node('040904b0', kids=[node(k, (x + '\0').encode('utf-16le'), text=1) for k, x in rows], text=1)
    fixed = struct.pack('<13I', 0xFEEF04BD, 0x10000, hi, lo, hi, lo, 0x17, 0, 4, 1, 0, 0, 0)
    return node('VS_VERSION_INFO', fixed, [node('StringFileInfo', kids=[table], text=1),
        node('VarFileInfo', kids=[node('Translation', struct.pack('<HH', 0x409, 0x4B0))], text=1)])
def u(b, o, f): return struct.unpack_from('<' + f, b, o)
def resources(sec, va):
    """{type: {name: (language, data)}} of a resource section"""
    def name(i): 
        if not i >> 31: return i
        i &= 0x7FFFFFFF; return sec[i + 2:i + 2 + 2 * u(sec, i, 'H')[0]].decode('utf-16le')
    def rows(o):
        a, b = u(sec, o + 12, 'HH'); return [u(sec, o + 16 + 8 * i, 'II') for i in range(a + b)]
    out = {}
    for t, to in rows(0):
        for n, no in rows(to & 0x7FFFFFFF):
            lang, lo = rows(no & 0x7FFFFFFF)[0]; rva, size = u(sec, lo, 'II')
            out.setdefault(name(t), {})[name(n)] = (lang, sec[rva - va:rva - va + size])
    return out
def order(d): return sorted(d, key=lambda k: (isinstance(k, int), k if isinstance(k, int) else k.encode('utf-16be')))
def section(res, va):
    types = order(res); dirs = 16 + 8 * len(types); level2 = {}
    for t in types: level2[t] = dirs; dirs += 16 + 8 * len(res[t])
    level3 = {}
    for t in types:
        for n in order(res[t]): level3[t, n] = dirs; dirs += 24
    entries = {}
    for k in level3: entries[k] = dirs; dirs += 16
    strings, blob = {}, b''
    for s in [t for t in types if isinstance(t, str)] + [n for _, n in level3 if isinstance(n, str)]:
        if s not in strings: strings[s] = dirs + len(blob); blob += struct.pack('<H', len(s)) + s.encode('utf-16le')
    data = (dirs + len(blob) + 7) & ~7; ref = lambda k: strings[k] | 1 << 31 if isinstance(k, str) else k
    head = lambda d: struct.pack('<IIHHHH', 0, 0, 0, 0, sum(isinstance(k, str) for k in d), sum(isinstance(k, int) for k in d))
    out = bytearray(head(res)); body = bytearray()
    for t in types: out += struct.pack('<II', ref(t), level2[t] | 1 << 31)
    for t in types:
        out += head(res[t])
        for n in order(res[t]): out += struct.pack('<II', ref(n), level3[t, n] | 1 << 31)
    for t, n in level3: out += struct.pack('<IIHHHH', 0, 0, 0, 0, 0, 1) + struct.pack('<II', res[t][n][0], entries[t, n])
    for t, n in level3:
        d = res[t][n][1]; body += b'\0' * (-len(body) % 8); out += struct.pack('<IIII', va + data + len(body), len(d), 0, 0); body += d
    return pad(pad(bytes(out) + blob, 8) + bytes(body), 8)
def launcher(src, names, build):
    lines = open(HERE + '/launcher.ahk', encoding='utf-8').read().replace('@BUILD@', build)
    q = lambda n: n.replace('/', '\\').replace('`', '``')
    puts = ''.join('Put("%s", %d, () => FileInstall("app\\%s", dir "\\%s", 1))\n' % (q(n), os.path.getsize(f'{src}/{n}'), q(n), q(n)) for n in names)
    return ('; <COMPILER: v1.1.37.02a2>\n' + lines + 'Unpack() {\n' + puts + '}').encode('utf-8')
def make(src, out, build=None):
    names, data = files(src), {}
    for n in names:
        if '"' in n or not n.isascii(): sys.exit('File name not possible: ' + n)
        data[n] = open(f'{src}/{n}', 'rb').read()
    build = build or hashlib.sha256(b''.join(n.encode() + b'\0' + hashlib.sha256(data[n]).digest() for n in names)).hexdigest()[:16]
    exe = bytearray(data['submacros/AutoHotkey32.exe']); pe = u(exe, 60, 'I')[0]; opt = pe + 24
    count = u(exe, pe + 6, 'H')[0]; sec = opt + u(exe, pe + 20, 'H')[0] + 40 * (count - 1)
    assert exe[sec:sec + 5] == b'.rsrc' and u(exe, opt, 'H')[0] == 0x10B
    vsize, va, raw, at = u(exe, sec + 8, 'IIII'); res = resources(bytes(exe[at:at + raw]), va)
    lang = 1033; ico = data['dm_image_assets/diablo.ico']; n = u(ico, 4, 'H')[0]; group = ico[:6]
    old = u(res[14][159][1], 4, 'H')[0]; ids = [u(res[14][159][1], 6 + 14 * i + 12, 'H')[0] for i in range(old)]
    free = max(res[3]) + 1
    for i in ids[n:]: del res[3][i]
    for i in range(n):
        row = ico[6 + 16 * i:22 + 16 * i]; size, off = u(row, 8, 'II'); i = ids[i] if i < old else free + i - old
        group += row[:12] + struct.pack('<H', i); res[3][i] = (lang, ico[off:off + size])
    res[14][159] = (lang, group); res[16] = {1: (lang, versioninfo(version(src)))}
    res[10] = {('app/' + n).replace('/', '\\').upper(): (lang, data[n]) for n in names}
    res[10][1] = (lang, launcher(src, names, build))
    new = section(res, va); full = new + b'\0' * (-len(new) % 512); up = lambda x: (x + 4095) & ~4095
    struct.pack_into('<II', exe, sec + 8, len(new), va); struct.pack_into('<I', exe, sec + 16, len(full))
    struct.pack_into('<I', exe, opt + 56, va + up(len(new))); struct.pack_into('<I', exe, opt + 96 + 8 * 2 + 4, len(new))
    struct.pack_into('<I', exe, opt + 8, u(exe, opt + 8, 'I')[0] - raw + len(full)); struct.pack_into('<I', exe, opt + 64, 0)
    exe = exe[:at] + full
    total = sum(struct.unpack('<%dH' % (len(exe) // 2), exe))
    while total >> 16: total = (total & 0xFFFF) + (total >> 16)
    struct.pack_into('<I', exe, opt + 64, total + len(exe))
    open(out, 'wb').write(exe); return build, version(src), len(names)
if __name__ == '__main__':
    if len(sys.argv) < 3: sys.exit(__doc__)
    print('build %s, version %s, %d files' % make(*sys.argv[1:4]))
