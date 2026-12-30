#!/usr/bin/env python3
"""release.py [out folder]: checks the source, then makes "Diablo Macro.exe" and "Mk.39 Macro.zip" there (usual: /tmp/mk39-release).
Stops when something secret is in the source, or when the version, the Mark and CHANGES.md don't agree."""
import sys, os, re, zipfile, hashlib, time
HERE = os.path.dirname(os.path.abspath(__file__)); SRC = os.path.dirname(os.path.dirname(HERE)); sys.path.insert(0, HERE)
import exe
SECRET = {'Discord webhook': rb'discord(?:app)?\.com/api/webhooks/\d{10,}/[\w-]{20,}', 'Discord bot token': rb'(?<![\w/+-])[A-Za-z0-9_-]{23,30}\.[A-Za-z0-9_-]{6,7}\.[A-Za-z0-9_-]{27,45}(?![\w/+-])',
    'private server link': rb'(?i)privateServerLinkCode=[\w-]{8,}|roblox\.com/share\?code=[0-9a-f]{16,}', 'key': rb'\bgh[pousr]_\w{30,}|github_pat_\w{30,}|sk-ant-[\w-]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY'}
def secrets(name, data):
    # the text as it is and as Windows' UTF-16; says what kind and where, never the thing itself
    return [f'{name}: {kind}' for kind, p in SECRET.items() if re.search(p, data) or re.search(p, data.replace(b'\0', b''))]
def mark(v):
    def roman(n):
        t = ''
        for value, s in zip((100, 90, 50, 40, 10, 9, 5, 4, 1), 'C XC L XL X IX V IV I'.split()):
            while n >= value: t += s; n -= value
        return t or 'O'
    a, b, c = map(int, v.split('.')); return 'Mark ' + ('' if a == 1 else roman(a) + '.') + roman(b) + '.' + roman(c)
def check(src):
    wrong = []
    for n in exe.files(src):
        if re.search(r'(?i)\.(ini|log|zip)$|(^|/)settings/|debug_log', n): wrong.append(n + ': does not belong in the macro')
        wrong += secrets(n, open(f'{src}/{n}', 'rb').read())
    v = exe.version(src); top = re.search(r'(?m)^- \*\*(Mark \S+) \(([\d.]+)\)', open(src + '/CHANGES.md', encoding='utf-8-sig').read())
    if not top or top.groups() != (mark(v), v): wrong.append(f'CHANGES.md starts with {top and top.groups()}, the version is {v}, {mark(v)}')
    return wrong
def package(src, out):
    os.makedirs(out, exist_ok=True); macro = out + '/Diablo Macro.exe'; build, v, n = exe.make(src, macro)
    text = lambda s: s.replace('\r\n', '\n').replace('\n', '\r\n').encode('utf-8-sig')
    read = lambda f: open(f, encoding='utf-8-sig', newline='').read()
    inside = {'Diablo Macro.exe': open(macro, 'rb').read(), 'READ ME FIRST.txt': text(read(HERE + '/readme.txt').replace('@MARK@', mark(v))), 'NOTICES.txt': open(src + '/NOTICES.md', 'rb').read()}
    for f in sorted(os.listdir(src + '/licences')): inside['licences/' + f] = open(f'{src}/licences/{f}', 'rb').read()
    path = out + '/Mk.39 Macro.zip'
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for name, data in inside.items():
            i = zipfile.ZipInfo('Mk.39 Macro/' + name, time.localtime()[:6]); i.compress_type = zipfile.ZIP_DEFLATED; i.external_attr = 0o100644 << 16; z.writestr(i, data)
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        wrong = [w for i in z.namelist() for w in secrets(i, z.read(i))]
    if wrong: os.remove(path); os.remove(macro); sys.exit('NOT RELEASED\n' + '\n'.join(wrong))
    print(f'{mark(v)} ({v}), build {build}, {n} files'); [print(hashlib.sha256(open(p, 'rb').read()).hexdigest(), os.path.getsize(p), p) for p in (macro, path)]
if __name__ == '__main__':
    wrong = check(SRC)
    if wrong: sys.exit('NOT RELEASED\n' + '\n'.join(wrong))
    package(SRC, sys.argv[1] if len(sys.argv) > 1 else '/tmp/mk39-release')
