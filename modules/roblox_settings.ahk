/*
Diablo Macro
Checks the settings Roblox saves on this computer and corrects the ones the macro can't work with.
The list of settings comes from Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; Roblox reads its settings file when it opens and writes it when it closes. A change only lasts when it is made in between,
; so the file is corrected each time the macro has closed Roblox, and Start closes Roblox once if a setting is wrong.
;   name: entry in the file, good: the values that work (the first one is written), text: what the user reads
dm_RobloxRules()
{
	static rules := [
		{name: "SavedQualityLevel", good: ["1"], text: "graphics quality to lowest"},
		{name: "GraphicsQualityLevel", good: ["3", "1", "2"], text: "graphics quality to lowest"},
		{name: "PreferredTextSize", good: ["1"], text: "text size to lowest"},
		{name: "ControlMode", good: ["1"], text: "Shift Lock switch on"},
		{name: "ComputerCameraMovementMode", good: ["1", "0"], text: "camera mode to Classic"},
		{name: "ComputerMovementMode", good: ["1", "0"], text: "movement mode to Keyboard"},
		{name: "CameraYInverted", good: ["false"], text: "inverted camera off"},
		{name: "OnScreenProfilerEnabled", good: ["false"], text: "MicroProfiler off"},
		{name: "PerformanceStatsVisible", good: ["false"], text: "performance stats off"}
	]
	return rules
}
; the settings file Roblox used last, or "" if Roblox has never run in this Windows account
dm_RobloxSettingsFile()
{
	newest := "", time := 0
	Loop Files, EnvGet("LOCALAPPDATA") "\Roblox\GlobalBasicSettings_*.xml", "F"
		if (!InStr(A_LoopFileName, "Studio") && A_LoopFileTimeModified > time)
			newest := A_LoopFileFullPath, time := A_LoopFileTimeModified
	return newest
}
; corrects the text of a settings file. Returns the names of the wrong entries. An entry that isn't in the file is left alone
dm_CorrectRobloxXml(&xml)
{
	wrong := []
	for rule in dm_RobloxRules()
	{
		if !RegExMatch(xml, '<(\w+) name="' rule.name '">([^<]*)</\1>', &entry)
			continue
		for value in rule.good
			if (Trim(entry[2]) = value)
				continue 2
		wrong.Push(rule.name)
		xml := SubStr(xml, 1, entry.Pos[2] - 1) rule.good[1] SubStr(xml, entry.Pos[2] + entry.Len[2])
	}
	return wrong
}
; "graphics quality to lowest, camera mode to Classic"
dm_RobloxRuleText(names)
{
	text := "", seen := Map()
	for rule in dm_RobloxRules()
		for name in names
			if (name = rule.name && !seen.Has(rule.text))
				seen[rule.text] := 1, text .= (text ? ", " : "") rule.text
	return text
}
dm_RobloxSettingsWrong()
{
	try
	{
		if (path := dm_RobloxSettingsFile())
		{
			xml := FileRead(path, "UTF-8-RAW")
			return dm_CorrectRobloxXml(&xml)
		}
	}
	return []
}
; Only while Roblox is closed. Returns the names of the entries that were corrected
dm_FixRobloxSettings()
{
	global FixRobloxSettings
	if (!FixRobloxSettings || GetRobloxHWND() || !(path := dm_RobloxSettingsFile()))
		return []
	try
	{
		xml := FileRead(path, "UTF-8-RAW")
		if !(wrong := dm_CorrectRobloxXml(&xml)).Length
			return wrong
		; how the file was before the macro changed it for the first time
		backup := A_WorkingDir "\settings\roblox_settings_before.xml"
		if !FileExist(backup)
			FileCopy path, backup
		; written beside it first, so that Roblox never finds half a file
		file := FileOpen(path ".new", "w", "UTF-8-RAW"), file.Write(xml), file.Close()
		if (locked := InStr(FileGetAttrib(path), "R"))
			FileSetAttrib "-R", path
		FileMove path ".new", path, 1
		if locked
			FileSetAttrib "+R", path
	}
	catch as e
	{
		try FileDelete path ".new"
		dm_setStatus("Error", "The Roblox settings could not be changed`n" e.Message)
		return []
	}
	dm_setStatus("Changed", "Roblox settings: " dm_RobloxRuleText(wrong))
	return wrong
}
; At Start. Closes Roblox when it is open with a wrong setting; the macro then joins the game again by itself.
; A setting that is wrong again although it was corrected before doesn't close the game a second time
dm_CheckRobloxSettings(ask)
{
	global FixRobloxSettings
	static ini := "settings\dm_config.ini"
	if !FixRobloxSettings
		return
	if !GetRobloxHWND()
	{
		dm_FixRobloxSettings()
		return
	}
	wrong := dm_RobloxSettingsWrong(), before := "," IniRead(ini, "Settings", "RobloxSettingsFixed", "") ",", again := "", new := []
	for name in wrong
		if InStr(before, "," name ",")
			again .= (again ? "," : "") name
		else
			new.Push(name)
	if !new.Length
	{
		(again != Trim(before, ",")) && IniWrite(again, ini, "Settings", "RobloxSettingsFixed")
		if again
			dm_setStatus("Warning", "Roblox keeps changing these settings back. Set them in the game's menu: " dm_RobloxRuleText(wrong))
		return
	}
	if (ask && MsgBox("Some Roblox settings don't work with the macro. It will change:`n" dm_RobloxRuleText(new)
		".`n`nRoblox has to close for this. The macro then joins the game again by itself. This starts in 15 seconds.", "Mk.39 Macro", "OKCancel Icon! 0x40000 T15") = "Cancel")
	{
		dm_setStatus("Warning", "Roblox settings not changed: " dm_RobloxRuleText(new))
		return
	}
	for name in wrong
		text := (A_Index = 1 ? "" : text ",") name
	IniWrite text, ini, "Settings", "RobloxSettingsFixed"
	dm_setStatus("Closing", "Roblox, to correct its settings")
	CloseRoblox()
}
dm_FixRobloxHelp(*)
{
	MsgBox "
	(
	DESCRIPTION:
	The macro checks the settings of Roblox and changes the ones it can't work with:
	- Graphics quality: manual, lowest
	- Text size: lowest
	- Shift Lock switch: on
	- Camera mode: Classic
	- Movement mode: Keyboard
	- Inverted camera, MicroProfiler and performance stats: off

	Roblox only takes these over while it is closed. If a setting is wrong when you press Start, Roblox closes and the macro joins the game again by itself.

	Your settings from before the first change are kept in settings\roblox_settings_before.xml.

	Turn this off to change them yourself. You then get a message with what to change.
	)", "Correct Roblox Settings", 0x40000
}
