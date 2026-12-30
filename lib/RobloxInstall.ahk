class RobloxInstall {
	static Kind() {
		opens := this.Opens()
		if (opens != "")
			return (opens ~= "i)strap") ? "launcher" : InStr(opens, "RobloxPlayerBeta") ? "web" : "other"
		return this.Store() ? "store" : ""
	}
	static Words(kind := this.Kind()) => Map("web", "website", "launcher", "own launcher", "other", "unknown", "store", "Microsoft Store", "", "not found")[kind]
	static Works(kind := this.Kind()) => kind != "" && kind != "store"
	static Opens() {
		try return RegRead("HKCR\roblox\shell\open\command")
		return ""
	}
	static Store() {
		Loop Files, EnvGet("LOCALAPPDATA") "\Packages\ROBLOXCORPORATION.ROBLOX_*", "D"
			return A_LoopFileFullPath
		return ""
	}
	static SettingsFile(store := false) {
		data := EnvGet("LOCALAPPDATA")
		places := store ? [(this.Store() || "?") "\LocalState", data "\RobloxPCGDK"] : [data "\Roblox"]
		newest := "", time := 0
		for place in places
			Loop Files, place "\GlobalBasicSettings_*.xml", "F"
				if (!InStr(A_LoopFileName, "Studio") && A_LoopFileTimeModified > time)
					newest := A_LoopFileFullPath, time := A_LoopFileTimeModified
		return newest
	}
	static Fps(path) => RegExMatch(FileRead(path, "UTF-8"), '<int name="FramerateCap">(-?\d+)</int>', &cap) ? ((cap[1] < 0) ? 60 : Integer(cap[1])) : 0
	static SetFps(path, fps) {
		text := RegExReplace(FileRead(path, "UTF-8"), '(<int name="FramerateCap">)-?\d+(</int>)', "${1}" (fps = 60 ? -1 : fps) "$2", &found)
		if !found
			return false
		FileCopy(path, path ".new", true)
		try {
			(file := FileOpen(path ".new", "w", "UTF-8-RAW")).Write(text), file.Close(), FileMove(path ".new", path, true)
			return true
		}
		return false
	}
}
