; Writes what a way does (keys, tiles, waits) instead of doing it. inside.ahk puts the ways behind it
#Warn All, StdOut
#NoTrayIcon
OnError((e, *) => (FileAppend("ERROR " e.Message " " e.Extra " line " e.Line "`n", "*", "UTF-8"), ExitApp(1)))
Trace(name, way) {
	global line := ""
	way()
	FileAppend name ":" line "`n", "*", "UTF-8"
}
Note(text) {
	global line .= " " text
}
Keys(text) {
	for name in ["FwdKey", "BackKey", "LeftKey", "RightKey", "RotLeft", "RotRight", "RotUp", "RotDown", "ZoomIn", "ZoomOut", "SC_E", "SC_Space", "SC_LShift"]
		text := StrReplace(text, %name%, StrReplace(StrReplace(name, "Key"), "SC_"))
	return StrReplace(text, " ", "_")
}
Send(pressed) => Note(Keys(pressed))
Sleep(ms) => Note("wait" ms)
HyperSleep(ms) => Note("wait" ms)
Walk(tiles, *) => Note(Round(tiles, 2))
dm_Walk(tiles, key, second := "", *) => Note(Keys(key second) Round(tiles, 2))
Calm(*) => Note("calm")
Climb() => Note("climb")
ToSign() => (Note("sign"), 1)
Hop() => Note("hop")
Spin(key, eighths) => Note(Keys("{" key " " eighths "}") " wait100")
dm_overStep(tiles) => Note("over" tiles)
dm_gotoRamp() => Note("ramp")
dm_gotoCannon() => Note("cannon")
dm_Reset(*) => Note("reset")
