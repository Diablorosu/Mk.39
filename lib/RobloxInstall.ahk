; Which Roblox is on this computer, and the file with its settings.
class RobloxInstall {
	; "web": the one from the website, "launcher": Bloxstrap and the like, "other": something else opens the links, "store": from the Microsoft Store, "": none
	static Kind() {
		opens := this.Opens()
		if (opens != "")
			return (opens ~= "i)strap") ? "launcher" : InStr(opens, "RobloxPlayerBeta") ? "web" : "other"
		return this.Store() ? "store" : ""
	}
	static Words(kind := this.Kind()) => Map("web", "website", "launcher", "own launcher", "other", "unknown", "store", "Microsoft Store", "", "not found")[kind]
	static Works(kind := this.Kind()) => kind != "" && kind != "store"

	; the command Windows runs for a link to a game
	static Opens() {
		try return RegRead("HKCR\roblox\shell\open\command")
		return ""
	}

	; the folder of data that the one from the Microsoft Store has, or ""
	static Store() {
		Loop Files, EnvGet("LOCALAPPDATA") "\Packages\ROBLOXCORPORATION.ROBLOX_*", "D"
			return A_LoopFileFullPath
		return ""
	}

	; the file with the settings of the one from the website (every launcher uses it too) or from the store, or ""
	static SettingsFile(store := false) {
		data := EnvGet("LOCALAPPDATA")
		places := store ? [(this.Store() || "?") "\LocalState", data "\RobloxPCGDK"] : [data "\Roblox"]
		for place in places
			Loop Files, place "\GlobalBasicSettings_*.xml", "F"
				if !InStr(A_LoopFileName, "Studio")
					return A_LoopFileFullPath
		return ""
	}

	; the most frames a second, or 0 when it isn't in the file. Without a choice Roblox stops at 60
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
