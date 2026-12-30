"""wine_walk.py <walking.ahk of a test copy>: Wine can't hand a program its text through a pipe, so there a walk goes by a file"""
import sys
p = sys.argv[1]; s = open(p, encoding='utf-8-sig', newline='').read()
old = ['started := ComObject("WScript.Shell").Exec(\'"\' exe_path64 \'" /script /force *\')', 'started.StdIn.Write(dm_WalkText(movement, vars)), started.StdIn.Close()']
new = ['(walk := FileOpen("test_walk.ahk", "w", "UTF-8")).Write(dm_WalkText(movement, vars)), walk.Close()', 'Run(\'"\' exe_path64 \'" /script /force test_walk.ahk\', , , &walker), started := {ProcessID: walker}']
if any(s.count(o) != 1 for o in old): sys.exit('dm_createWalk has changed: adapt wine_walk.py')
for o, n in zip(old, new): s = s.replace(o, n)
open(p, 'w', encoding='utf-8-sig', newline='').write(s)
