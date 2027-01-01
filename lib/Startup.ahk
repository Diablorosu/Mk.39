class Startup {
	static Prepare(folder) {
		SetWorkingDir(folder)
		CoordMode("Mouse", "Screen"), CoordMode("Pixel", "Screen"), SendMode("Event")
		if !this.CanWrite(folder)
			this.AskForRights()
		for name in ["settings", "settings\imported", "settings\diagnostics"]
			try DirCreate(name)
			catch
				this.Stop("The folder " name " can't be made. Move the macro to another folder, for example Downloads or the Desktop.")
		this.WarnAboutScale()
	}
	static CanWrite(folder) {
		probe := folder "\write-test-" A_TickCount ".tmp"
		try {
			FileAppend("x", probe), FileDelete(probe)
			return true
		}
		return false
	}
	static AskForRights() {
		if !A_IsAdmin {
			try {
				Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
				ExitApp()
			}
			this.Stop("The macro isn't allowed to write in its own folder. Start it as administrator, or move it to another folder, for example Downloads or the Desktop.")
		}
		this.Stop("Nothing can be written in this folder, not even as administrator. Move the macro to another folder, for example Downloads or the Desktop.")
	}
	static WarnAboutScale() {
		if (A_ScreenDPI = 96)
			return
		MsgBox("Windows shows everything at " Round(A_ScreenDPI / 0.96) "%. The macro only recognises the game at 100%.`n`n"
			"Right click the Desktop, choose Display settings, and set Scale to 100%. Then restart Roblox.", "Mk.39 Macro", "Icon! T60")
	}
	static Stop(why) {
		MsgBox(why, "Mk.39 Macro", "Iconx")
		ExitApp()
	}
	static CloseElsewhere() { ; this folder's macro, left running in another Windows session (an earlier remote desktop window), joins the game again and again and throws the account out here
		SplitPath(A_AhkPath, , &folder), closed := 0, mine := Session(ProcessExist())
		try {
			for process in ComObjGet("winmgmts:").ExecQuery("SELECT ProcessId, ExecutablePath FROM Win32_Process WHERE Name LIKE 'AutoHotkey%'")
				if ((there := Session(process.ProcessId)) != mine && there >= 0 && InStr(process.ExecutablePath "", folder "\") = 1)
					ProcessClose(process.ProcessId), closed++
		} catch as e
			dm_NoteError(e)
		return closed
		Session(process) => DllCall("ProcessIdToSessionId", "UInt", process, "UInt*", &id := 0) ? id : -1
	}
	static CloseLeftovers(spare*) {
		hidden := A_DetectHiddenWindows
		DetectHiddenWindows(true)
		SplitPath(A_AhkPath, , &folder)
		for program in ["AutoHotkey32.exe", "AutoHotkey64.exe"]
			for window in WinGetList("ahk_class AutoHotkey ahk_exe " folder "\" program) {
				keep := (window = A_ScriptHwnd)
				for other in spare
					keep := keep || (window = other)
				if !keep
					try WinClose("ahk_id " window)
			}
		DetectHiddenWindows(hidden)
	}
}
