; Modified for Diablo Macro on 2026-12-27: errors are written down, and an error window can't stop a macro that plays on its own
; With "Hide Errors" on (the default):
;	- an error the program can go on after is skipped, as before
;	- any other error ends what was running. While the macro plays nobody is there to close a window about it, so none is shown then:
;	  the scripts go on by themselves, and the main loop is started again (modules\keep_running.ahk)
; Every error is in settings\diagnostics\errors.txt
HideErrors := IniRead(A_ScriptDir "\..\settings\dm_config.ini", "Settings", "HideErrors", 1)
OnError dm_OnError
dm_OnError(e, mode)
{
	dm_NoteError(e, mode)
	if !HideErrors
		return 0
	if (mode = "Return")
		return -1
	return dm_Unattended() ? 1 : 0
}
; is nobody there to answer a window? In the macro itself that is while it plays, its helper scripts never have somebody
dm_Unattended()
{
	global MacroState, ForceStart, RemoteStart
	if (A_ScriptName = "diablo_macro.ahk")
		return (IsSet(MacroState) && MacroState) || (IsSet(ForceStart) && ForceStart) || (IsSet(RemoteStart) && RemoteStart)
	return !!(A_ScriptName ~= "i)^(background|Status|Heartbeat|StatMonitor)Diablo\.ahk$")
}
; one line for an error, with where it happened. The same error is only written the 1st, 10th, 100th ... time
dm_NoteError(e, mode := "caught")
{
	static seen := Map(), last := ""
	try
	{
		SplitPath e.File, &file
		text := e.Message (e.Extra = "" ? "" : " (" e.Extra ")") ", " file " line " e.Line (e.What = "" ? "" : ", " e.What)
		text := RegExReplace(RegExReplace(StrReplace(StrReplace(text, "`r"), "`n", " "), "i)https?://\S+", "(link)"), "[\w-]{50,}|[\w-]{20,}\.[\w-]{5,}\.[\w-]{20,}", "(hidden)") ; no webhook, no token
		count := seen[text] := seen.Get(text, 0) + 1
		last := SubStr(text, 1, 300)
		if (seen.Count > 500)
			seen.Clear()
		if ((count = 1 || RegExMatch(count, "^10+$")) && DirExist(folder := A_ScriptDir "\..\settings"))
		{
			stack := ""
			Loop Parse RegExReplace(e.Stack, "\R+", "`n"), "`n"
				if (A_Index <= 6 && RegExMatch(A_LoopField, "([^\\]+)\.ahk \((\d+)\) : \[([^\]]*)\]", &m))
					stack .= (stack = "" ? "" : " < ") m[3] " " m[2]
			DirCreate folder "\diagnostics"
			dm_AppendFile(folder "\diagnostics\errors.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") " " A_ScriptName " " mode (count > 1 ? " (" count " times)" : "") ": " last (stack = "" ? "" : " | " stack) "`n")
		}
	}
	return last
}
; adds to a text file that must not grow for ever: when it is larger than max, the older half goes
dm_AppendFile(path, text, max := 500000)
{
	try
	{
		if (FileExist(path) && FileGetSize(path) > max)
		{
			old := FileRead(path, "UTF-8"), old := SubStr(old, StrLen(old)//2), old := SubStr(old, InStr(old, "`n") + 1)
			file := FileOpen(path, "w", "UTF-8"), file.Write(old), file.Close()
		}
		FileAppend text, path, "UTF-8"
	}
}
; keeps only the newest files of a folder
dm_KeepNewest(pattern, keep)
{
	try
	{
		files := "", count := 0
		Loop Files pattern
			files .= A_LoopFileTimeModified "|" A_LoopFileFullPath "`n", count++
		if (count > keep)
			Loop Parse Sort(RTrim(files, "`n"), "R"), "`n"
				if (A_Index > keep)
					try FileDelete StrSplit(A_LoopField, "|")[2]
	}
}
