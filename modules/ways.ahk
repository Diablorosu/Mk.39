FwdKey := "sc011", LeftKey := "sc01e", BackKey := "sc01f", RightKey := "sc020"
RotLeft := "sc033", RotRight := "sc034", RotUp := "sc149", RotDown := "sc151"
ZoomIn := "sc017", ZoomOut := "sc018"
SC_E := "sc012", SC_R := "sc013", SC_L := "sc026", SC_Esc := "sc001", SC_Enter := "sc01c", SC_LShift := "sc02a", SC_Space := "sc039", SC_1 := "sc002", SC_Slash := "sc035"
TCFBKey := FwdKey, AFCFBKey := BackKey, TCLRKey := LeftKey, AFCLRKey := RightKey
class GatherPatterns {
	static known := Map(), trusted := "settings\imported\trusted.txt"
	static Load() {
		global patterns, patternlist
		this.known.CaseSense := false
		for name in Trails.Names()
			this.known[name] := Trails.Code(name)
		first := !FileExist(this.trusted) && !FileExist("settings\imported\patternHashes.ahk")
		sure := FileExist(this.trusted) ? FileRead(this.trusted) : FileExist("settings\imported\patternHashes.ahk") ? FileRead("settings\imported\patternHashes.ahk") : ""
		Loop Files "patterns\*.ahk" {
			name := SubStr(A_LoopFileName, 1, -4)
			if this.known.Has(name)
				continue
			print := FileFingerprint(A_LoopFilePath)
			if !(first || InStr(sure, print)) && !this.Trust(name)
				continue
			sure .= InStr(sure, print) ? "" : print "`n"
			code := FileRead(A_LoopFilePath, "UTF-8")
			if (wrong := this.Wrong(code))
				MsgBox("The pattern " name " can't be used:`n`n" wrong "`n`nThe macro goes on without it.", "Patterns", 0x40030 " T60")
			else
				this.known[name] := dm_OwnNames(code)
		}
		if FileExist("patterns")
			try (file := FileOpen(this.trusted, "w")).Write(sure), file.Close()
		patterns := this.known, patternlist := [], list := ""
		for name in patterns
			list .= name "`n"
		patternlist := StrSplit(Sort(RTrim(list, "`n")), "`n")
	}
	static Trust(name) => MsgBox("There is a new pattern: " name "`n`nA pattern is a program: it can do anything on this computer. Only use it when you made it yourself or trust the one who did.`n`nUse it?"
		, "Patterns", 0x40134 " T60") = "Yes"
	static Wrong(code) {
		test := A_WorkingDir "\settings\imported\pattern-test.ahk"
		text := "#NoTrayIcon`n#SingleInstance Off`n#Warn All, Off`n" dm_KeyVars() "`nsize := reps := 1, facingcorner := 0`n"
			. "Walk(tiles, haste?) => 0`nHyperSleep(ms) => 0`ndm_Walk(tiles, key, second?, more?) => 0`ndm_CameraRotation(way, times) => 0`ndm_Seen(*) => 0`nGdip_BitmapFromBase64(*) => 0`n" dm_OwnNames(code)
		(file := FileOpen(test, "w", "UTF-8")).Write(text), file.Close()
		said := "", report := A_WorkingDir "\settings\imported\pattern-test.txt"
		if RunWait(A_ComSpec ' /c ""' exe_path64 '" /script /ErrorStdOut=UTF-8 /Validate "' test '" > "' report '" 2>&1"', , "Hide")
			said := Trim(FileRead(report, "UTF-8"), "`r`n ") || "AutoHotkey doesn't understand it."
		try FileDelete(test), FileDelete(report)
		return StrReplace(said, test, "line")
	}
}
dm_OwnNames(code) {
	static names := Map("Gdip_ImageSearch", "dm_Seen", "GetRobloxClientPos", "dm_GamePlace", "GetRobloxHWND", "dm_Game", "GetYOffset", "dm_GameTop", "ActivateRoblox", "dm_GameFront")
	code := RegExReplace(code, "i)\bnm_(?=(Walk|CameraRotation|gotoRamp|gotoCannon|Reset)\()", "dm_")
	for theirs, ours in names
		code := RegExReplace(code, "i)\b" theirs "\b", ours)
	return code
}
dm_LoadWays() {
	global paths := Map()
	paths.CaseSense := false
	for kind in ["gtf", "wf", "gtp", "gtc", "gtb", "gtq"]
		(paths[kind] := Map()).CaseSense := false
	Loop Files "paths\*.ahk" {
		if RegExMatch(A_LoopFileName, "i)^(gtf|wf|gtp|gtc|gtb|gtq)-(.+)\.ahk$", &way)
			paths[way[1]][way[2]] := dm_OwnNames(FileRead(A_LoopFilePath, "UTF-8"))
	}
}
