dm_SettingsIn(folder) {
	for place in ["", "\settings", "\app\settings"]
		if FileExist(folder place "\dm_config.ini")
			return folder place
	return ""
}
dm_CopySettings(from) {
	static mine := [["Settings", "MoveSpeedNum"], ["Settings", "HiveBees"], ["Settings", "HiveSlot"], ["Settings", "SprinklerType"], ["Settings", "GuiTheme"], ["Settings", "GuiX"], ["Settings", "GuiY"]]
	kept := [], file := "settings\dm_config.ini", count := 0
	for row in mine
		if ((value := IniRead(file, row[1], row[2], "")) != "")
			kept.Push([row*]), kept[kept.Length].Push(value)
	look := IniRead(file, "Appearance", , "")
	DirCreate "settings\backup"
	for name in ["dm_config.ini", "field_config.ini", "manual_planters.ini"]
		if FileExist(from "\" name) {
			if FileExist("settings\" name)
				FileCopy("settings\" name, "settings\backup\before import " name, 1)
			FileCopy(from "\" name, "settings\" name, 1), count++
		}
	for row in kept
		IniWrite(row[3], file, row[1], row[2])
	if (look != "")
		IniWrite(look, file, "Appearance")
	return count
}
dm_ImportButton(*) {
	Desk.main.window.Opt("+OwnDialogs")
	if !(chosen := DirSelect("*" A_WorkingDir, 0, "The folder of another copy of the macro, or one with exported settings"))
		return
	from := dm_SettingsIn(chosen)
	if (from = "" || from = A_WorkingDir "\settings")
		return MsgBox(from = "" ? "There are no settings of the macro in that folder." : "Those are the settings of now.", "Import", 0x40030)
	if (MsgBox("Take the settings from here?`n`n" from "`n`nYour speed, bees, hive slot, sprinkler and the look of the window stay. The settings of now are kept in settings\backup.", "Import", 0x40034) != "Yes")
		return
	if dm_CopySettings(from)
		Reload(), Sleep(10000)
}
dm_OtherMacroRunning() {
	before := A_DetectHiddenWindows, found := ""
	DetectHiddenWindows 1
	for window in WinGetList("ahk_class AutoHotkey") {
		try title := WinGetTitle(window)
		catch
			continue
		if (window != A_ScriptHwnd && RegExMatch(title, "i)\\submacros\\(\w*macro)\.ahk\b", &name) && !InStr(title, A_ScriptFullPath))
			found := name[1]
	}
	DetectHiddenWindows before
	return found
}
