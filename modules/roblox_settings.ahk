class GameSettings {
	static Wanted := [["GraphicsQualityLevel", "3 1 2", "the graphics quality"], ["SavedQualityLevel", "1", "the graphics quality"], ["PreferredTextSize", "1", "the text size"]
		, ["ComputerCameraMovementMode", "1 0", "the camera mode"], ["ComputerMovementMode", "1 0", "the movement mode"], ["ControlMode", "1", "the Shift Lock switch"]
		, ["CameraYInverted", "false", "the inverted camera"], ["PerformanceStatsVisible", "false", "the performance stats"], ["OnScreenProfilerEnabled", "false", "the MicroProfiler"]]
	static own := "settings\roblox_settings_before.xml"
	static Correct(&text) {
		wrong := []
		for row in this.Wanted {
			if !RegExMatch(text, 'name="' row[1] '">\s*([^<]*?)\s*<', &now) || InStr(" " row[2] " ", " " now[1] " ")
				continue
			wrong.Push(row[1])
			text := SubStr(text, 1, now.Pos[1] - 1) StrSplit(row[2], " ")[1] SubStr(text, now.Pos[1] + now.Len[1])
		}
		return wrong
	}
	static Words(names) {
		said := ""
		for row in this.Wanted
			for name in names
				if (name = row[1] && !InStr(said, row[3]))
					said .= (said ? ", " : "") row[3]
		return said
	}
	static Read(&path) => (path := RobloxInstall.SettingsFile()) ? FileRead(path, "UTF-8-RAW") : ""
	static Wrong() {
		try return (text := this.Read(&path), this.Correct(&text))
		return []
	}
	static Fix() {
		path := ""
		try {
			text := this.Read(&path), wrong := this.Correct(&text)
			if !wrong.Length
				return wrong
			if !FileExist(this.own)
				FileCopy(path, this.own)
			fixed := InStr(FileGetAttrib(path), "R")
			(file := FileOpen(path ".new", "w", "UTF-8-RAW")).Write(text), file.Close()
			if fixed
				FileSetAttrib("-R", path)
			FileMove(path ".new", path, 1)
			if fixed
				FileSetAttrib("+R", path)
		} catch as e {
			try FileDelete(path ".new")
			dm_setStatus("Error", "The settings of Roblox can't be changed: " e.Message)
			return []
		}
		dm_setStatus("Changed", "Settings of Roblox: " this.Words(wrong))
		return wrong
	}
}
dm_FixRobloxSettings() => (FixRobloxSettings && !dm_Game()) ? GameSettings.Fix() : []
dm_CheckRobloxSettings(ask) {
	if !FixRobloxSettings
		return
	if !dm_Game()
		return dm_FixRobloxSettings()
	file := "settings\dm_config.ini", tried := "," IniRead(file, "Settings", "RobloxSettingsFixed", "") ",", fresh := [], stubborn := [], names := ""
	for name in GameSettings.Wrong()
		(InStr(tried, "," name ",") ? stubborn : fresh).Push(name), names .= (names ? "," : "") name
	if (!fresh.Length || !ask || MsgBox("The macro can't work with these settings of Roblox, and will put them right: " GameSettings.Words(fresh) ".`n`nThe game has to close for that, and is joined again by itself. This begins in 15 seconds."
		, "Mk.39 Macro", "OKCancel Icon! 0x40000 T15") != "Cancel") {
		if ("," names "," != tried)
			IniWrite(names, file, "Settings", "RobloxSettingsFixed")
		if stubborn.Length
			dm_setStatus("Warning", "Roblox keeps changing these back. Please set them in the menu of the game: " GameSettings.Words(stubborn))
		if fresh.Length
			dm_setStatus("Closing", "Roblox, to put its settings right"), CloseRoblox()
	} else
		dm_setStatus("Warning", "These settings of Roblox stay wrong: " GameSettings.Words(fresh))
}
