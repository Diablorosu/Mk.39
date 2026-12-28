/*
Diablo Macro - copy settings from an older macro
Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.

Natro Macro and BSS Macro use the same kind of settings files, only their main one has another name. Their folders are only read.
*/

; Look for an older macro's folder near this one
dm_FindOldMacro()
{
	dir := A_WorkingDir
	Loop 2
	{
		SplitPath dir, , &dir
		for main in ["bss_macro", "natro_macro"]
			Loop Files dir "\*", "D"
				if (FileExist(A_LoopFileFullPath "\submacros\" main ".ahk") && FileExist(A_LoopFileFullPath "\settings\nm_config.ini"))
					return A_LoopFileFullPath
	}
	return ""
}

dm_CopySettings(from)
{
	; these belong to the character, not to the way of playing: the values already set here stay
	static ini := "settings\dm_config.ini", keep := ["MoveSpeedNum", "HiveBees", "HiveSlot", "SprinklerType"]
	kept := Map()
	for key in keep
		if ((v := IniRead(ini, "Settings", key, "")) != "")
			kept[key] := v
	look := IniRead(ini, "Appearance", , ""), theme := IniRead(ini, "Settings", "GuiTheme", "Steam") ; and the look of this window
	copied := 0
	for name in ["nm_config.ini", "field_config.ini", "manual_planters.ini"]
	{
		if !FileExist(from "\settings\" name)
			continue
		own := (name = "nm_config.ini") ? "dm_config.ini" : name
		if FileExist("settings\" own)
		{
			DirCreate "settings\backup"
			FileCopy "settings\" own, "settings\backup\" own, 1
		}
		FileCopy from "\settings\" name, "settings\" own, 1
		copied++
	}
	for key, v in kept
		IniWrite v, ini, "Settings", key
	IniWrite theme, ini, "Settings", "GuiTheme"
	if (look != "")
		IniWrite look, ini, "Appearance"
	return copied
}

; "Copy Old Settings" button
dm_ImportButton(*)
{
	if !((from := dm_FindOldMacro()) && MsgBox("Copy settings from this folder?`n`n" from "`n`nYour movespeed, bees, hive slot and sprinkler stay as they are. The other current settings are kept in settings\backup.", "Copy Settings", 0x40024 " Owner" MainGui.Hwnd) = "Yes")
		if !(from := DirSelect("*" A_WorkingDir, 0, "Select the folder of your old macro (Natro Macro or BSS Macro)"))
			return
	if !FileExist(from "\settings\nm_config.ini")
	{
		MsgBox "There are no macro settings in that folder.", "Copy Settings", 0x40030 " Owner" MainGui.Hwnd
		return
	}
	dm_CopySettings(from)
	Reload
	Sleep 10000
}

; Two macros would fight over the mouse and keyboard. Returns the name of the other one
dm_OtherMacroRunning()
{
	prev := A_DetectHiddenWindows, found := ""
	DetectHiddenWindows 1
	for file, name in Map("natro_macro", "Natro Macro", "bss_macro", "BSS Macro")
		if WinExist("\" file ".ahk ahk_class AutoHotkey")
			found := name
	DetectHiddenWindows prev
	return found
}
