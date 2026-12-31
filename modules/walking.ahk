dm_KeyVars() {
	global
	local name, code := ""
	for name in ["FwdKey", "LeftKey", "BackKey", "RightKey", "RotLeft", "RotRight", "RotUp", "RotDown", "ZoomIn", "ZoomOut", "SC_E", "SC_R", "SC_L", "SC_Esc", "SC_Enter", "SC_LShift", "SC_Space", "SC_1", "TCFBKey", "AFCFBKey", "TCLRKey", "AFCLRKey"]
		code .= name ' := "' %name% '"`n'
	return code
}
dm_Walk(tiles, key, second := 0) {
	down := "{" key " down}", up := "{" key " up}"
	if second
		down .= "{" second " down}", up .= "{" second " up}"
	return 'Send "' down '"`nWalk(' tiles ')`nSend "' up '"'
}
dm_createWalk(movement, name := "", vars := "") {
	global currentWalk
	DetectHiddenWindows 1
	if (currentWalk.pid && WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid))
		dm_endWalk(), DetectHiddenWindows(1)
	started := ComObject("WScript.Shell").Exec('"' exe_path64 '" /script /force *')
	started.StdIn.Write(dm_WalkText(movement, vars)), started.StdIn.Close()
	currentWalk.pid := started.ProcessID, currentWalk.name := name
	there := WinWait("ahk_class AutoHotkey ahk_pid " currentWalk.pid, , 2)
	DetectHiddenWindows 0
	return there ? 1 : 0
}
dm_WalkText(movement, vars) {
	head := '
	(
#SingleInstance Off
#NoTrayIcon
ProcessSetPriority "AboveNormal"
KeyHistory 0
ListLines 0
#Include "%A_ScriptDir%\lib"
#Include "Drawing.ahk"
#Include "SeePicture.ahk"
#Include "Time.ahk"
#Include "GamePlace.ahk"
#Include "InputGuard.ahk"
OwnPictures.Rarely()

	)'
	head .= '(bitmaps := Map()).CaseSense := 0, pToken := Gdip_Startup()`n'
	if NewWalk {
		own := Stride.Split(MoveSpeedNum)
		head .= '#Include "Stride.ahk"`n#Include "Walk.ahk"`nbase_movespeed := ' own.bare ', movespeed_gear := ' own.gear '`n'
	} else
		head .= 'Walk(tiles, *) => HyperSleep(tiles * 4000 / ' MoveSpeedNum ')`nCalm(*) => 0`n'
	head .= dm_KeyVars() 'offsetY := ' dm_GameTop() ', HiveSlot := ' HiveSlot ', HiveBees := ' HiveBees ', KeyDelay := ' KeyDelay ', MoveMethod := "' MoveMethod '", MoveSpeedNum := ' MoveSpeedNum '`n'
	return head '#Include "WalkScript.ahk"`n' vars '`nWalkOnce()`n`nWay() {`n' movement '`n}`n'
}
dm_endWalk() {
	global currentWalk
	if (pid := currentWalk.pid) {
		DetectHiddenWindows 1
		try closed := (WinClose("ahk_class AutoHotkey ahk_pid " pid), !ProcessWaitClose(pid, 2))
		catch
			closed := 0
		if !closed
			try if (ProcessGetName(pid) ~= "i)^AutoHotkey") {
				ProcessClose pid
				for key in [FwdKey, BackKey, LeftKey, RightKey, SC_Space, "F14"]
					dm_SendInput "{" key " up}"
			}
		DetectHiddenWindows 0
	}
	currentWalk.pid := currentWalk.name := ""
}
dm_CloseStrayWalks() {
	for window in WinGetList("* ahk_class #32770 ahk_exe " exe_path64)
		try ProcessClose WinGetPID(window)
}
dm_WalkDone(limit := 120) {
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T" limit " L"
}
dm_WalkAll(movement, limit := 120, vars := "") {
	dm_createWalk(movement, , vars), dm_WalkDone(limit)
	note := dm_WalkTitle(), dm_endWalk()
	return note
}
dm_WalkTitle() {
	DetectHiddenWindows 1
	try title := WinGetTitle("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
	catch
		title := ""
	DetectHiddenWindows 0
	return title
}
