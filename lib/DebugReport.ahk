; A text about this computer and the macro, to send to someone who helps.
#Include "%A_LineFile%\..\RobloxInstall.ahk"

class DebugReport {
	; mark: the name of this version; pc: false leaves the computer out; more: [[true when it is wrong, what is wrong], ...] from other parts
	static Make(mark, pc := true, more := []) {
		text := "Mk.39 Macro report`n"
		if pc
			text .= "`n# Computer" this.Line("Windows", this.Windows()) this.Line("Processor", this.Registry("HKLM\HARDWARE\DESCRIPTION\System\CentralProcessor\0", "ProcessorNameString"))
				. this.Line("Memory", this.Memory() " GB")
		text .= (pc ? "" : "`n# Screen") this.Line("Screen", A_ScreenWidth " x " A_ScreenHeight ", " Round(A_ScreenDPI / 0.96) "%")
		text .= "`n`n# Macro" this.Line("Version", mark) this.Line("AutoHotkey", A_AhkVersion ", " A_PtrSize * 8 " bits") this.Line("Folder", this.Private(A_WorkingDir))
		kind := RobloxInstall.Kind()
		text .= "`n`n# Roblox" this.Line("From", RobloxInstall.Words(kind)) this.Line("Opens with", this.Private(RobloxInstall.Opens()))
		text .= "`n`n# What looks wrong" this.Wrong(kind, more) "`n`n# Last failures in the log" this.Failures(A_WorkingDir "\settings\debug_log.txt")
		return "``````md`n" text "`n``````"
	}
	static Line(name, value) => (value = "") ? "" : "`n- " name ": " value
	; without the name of the user in it
	static Private(path) => Trim(StrReplace(StrReplace(StrReplace(path, EnvGet("USERPROFILE"), "%USERPROFILE%"), '"'), "%1"))
	static Registry(key, name) {
		try return Trim(RegRead(key, name))
		return ""
	}
	static Windows() {
		name := this.Registry("HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion", "ProductName"), build := StrSplit(A_OSVersion, ".")
		if (build.Length > 2 && build[3] >= 22000) ; Windows 11 still calls itself 10 there
			name := StrReplace(name, "Windows 10", "Windows 11")
		return name " (" A_OSVersion ", " (A_Is64bitOS ? 64 : 32) " bits)"
	}
	static Memory() {
		status := Buffer(64, 0), NumPut("UInt", 64, status), DllCall("GlobalMemoryStatusEx", "Ptr", status)
		return Round(NumGet(status, 8, "Int64") / 1024 ** 3, 1)
	}
	static Wrong(kind, more) {
		text := "", metric := (number) => DllCall("GetSystemMetrics", "Int", number)
		checks := [[A_ScreenDPI != 96, "The scale of the screen isn't 100%"], [A_ScreenWidth <= 1300 || A_ScreenHeight <= 600, "The screen is small"]
			, [kind = "", "Roblox isn't found"], [kind = "store", "Roblox is the one from the Microsoft Store, which doesn't work"], [kind = "other", "Something unknown opens Roblox"]
			, [kind = "launcher", "Roblox has a launcher of its own: look at its settings"], [(metric(94) & 0x40) && metric(95) > 1, "The screen can be touched"]
			, [InStr(EnvGet("SESSIONNAME"), "RDP") && this.Registry("HKLM\Software\Microsoft\Terminal Server Client", "RemoteDesktop_SuppressWhenMinimized") != 2, "This is a remote desktop: when its window is minimised, the macro can't see the game"]]
		checks.Push(more*)
		for check in checks
			if check[1]
				text .= "`n- " check[2]
		return text || "`n- nothing"
	}
	; the last ten lines about something that went wrong
	static Failures(path) {
		if !FileExist(path)
			return "`n- there is no log"
		file := FileOpen(path, "r"), file.Seek(Max(0, file.Length - 24000)), found := []
		while !file.AtEOF
			if ((line := file.ReadLine()) ~= "Error|Warning|Failed")
				found.Push(line)
		file.Close(), text := ""
		for at, line in found
			if (at > found.Length - 10)
				text .= "`n" line
		return text || "`n- none"
	}
}
