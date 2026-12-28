; Starting, following and ending walks. A walk is a script of its own (lib\WalkScript.ahk) that the macro writes and starts, so the macro stays
; free to look around meanwhile. currentWalk holds the one that is running: pid, and a name for those that are walked again and again.

; the names of the keys, as lines of code for a script. They are scan codes, so they work on every keyboard layout
dm_KeyVars() {
	global
	local name, code := ""
	for name in ["FwdKey", "LeftKey", "BackKey", "RightKey", "RotLeft", "RotRight", "RotUp", "RotDown", "ZoomIn", "ZoomOut", "SC_E", "SC_R", "SC_L", "SC_Esc", "SC_Enter", "SC_LShift", "SC_Space", "SC_1", "TCFBKey", "AFCFBKey", "TCLRKey", "AFCLRKey"]
		code .= name ' := "' %name% '"`n'
	return code
}

; the code for one step: a key, or two at once, for a number of tiles
dm_Walk(tiles, key, second := 0) {
	down := "{" key " down}", up := "{" key " up}"
	if second
		down .= "{" second " down}", up .= "{" second " up}"
	return 'Send "' down '"`nWalk(' tiles ')`nSend "' up '"'
}

; Starts a walk and returns 1, or 0 when it isn't there after 2 seconds. movement: the steps, as code. vars: lines of code that come before them.
; It returns at once; F14 goes down when the character sets off
dm_createWalk(movement, name := "", vars := "") {
	global currentWalk
	DetectHiddenWindows 1
	if (currentWalk.pid && WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid))
		dm_endWalk(), DetectHiddenWindows(1)
	started := ComObject("WScript.Shell").Exec('"' exe_path64 '" /script /force *')
	started.StdIn.Write(dm_WalkText(movement, vars)), started.StdIn.Close()
	currentWalk.pid := started.ProcessID, currentWalk.name := name ; known even when it is slow to start, so that it can be ended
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
#Include "Gdip_All.ahk"
#Include "Gdip_ImageSearch.ahk"
#Include "Time.ahk"
#Include "Roblox.ahk"
#Include "InputGuard.ahk"
OwnPictures.Rarely()

	)'
	if RegExMatch(movement, "i)\bGdip_(?!(ImageSearch|BitmapFromBase64|BitmapFromScreen|DisposeImage)\b)") ; seldom needed
		head .= '#Include "Gdip_Extra.ahk"`n'
	if NewWalk { ; the distance is added up from the speed that the buffs give at each moment
		own := Stride.Split(MoveSpeedNum)
		head .= '#Include "Stride.ahk"`n#Include "Walk.ahk"`nbase_movespeed := ' own.bare ', movespeed_gear := ' own.gear '`n'
	} else ; the same speed all the way
		head .= '(bitmaps := Map()).CaseSense := 0, pToken := Gdip_Startup()`nWalk(tiles, *) => HyperSleep(tiles * 4000 / ' MoveSpeedNum ')`n'
	head .= dm_KeyVars() 'offsetY := ' GetYOffset() ', HiveSlot := ' HiveSlot ', HiveBees := ' HiveBees ', KeyDelay := ' KeyDelay ', MoveMethod := "' MoveMethod '"`n'
	return head '#Include "WalkScript.ahk"`n' vars '`nWalkOnce()`n`nWay() {`n' movement '`n}`n'
}

; ends the walk at once, wherever it is
dm_endWalk() {
	global currentWalk
	if (pid := currentWalk.pid) {
		DetectHiddenWindows 1
		try closed := (WinClose("ahk_class AutoHotkey ahk_pid " pid), !ProcessWaitClose(pid, 2)) ; it lets go of its keys by itself
		catch
			closed := 0
		; no window: over already, or not begun yet, and then it must not begin any more, as nobody would end it. Or it hangs,
		; for example behind an error window that would cover the game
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
; error windows that walks of an earlier start have left over the game. A walk is called * because it has no file
dm_CloseStrayWalks() {
	for window in WinGetList("* ahk_class #32770 ahk_exe " exe_path64)
		try ProcessClose WinGetPID(window)
}

; waits until the walk is over, for so many seconds at most
dm_WalkDone(limit := 120) {
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T" limit " L"
}
; a walk from its start to its end. Returns what it left in the title of its hidden window, such as "no hive", see dm_walkFrom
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
