/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; DEFAULT ROBLOX TYPE/PATH DETECTION
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
dm_GetRobloxUWPPath()
{
	try {
		loop Reg, "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\Repository\Packages", "K" {
			if InStr(StrLower(A_LoopRegName),"robloxcorporation") {
				exePath := "C:\Program Files\WindowsApps\" A_LoopRegName "\Windows10Universal.exe"
				if FileExist(exePath)
					return exePath
				exePath := "C:\XboxGames\Roblox\Content\RobloxPlayerBeta.exe"
				if FileExist(exePath)
					return exePath
			}
		}
	}
}
dm_GetRobloxWebPath() => RegRead("HKCR\roblox\shell\open\command")

RobloxTypes := {
	UWP: "UWP Version",
	Bootstrapper: "Bootstrapper (Web)",
	Web: "Web Version",
	Custom: "Custom/Unknown (Web)",
	NotFound: "Not found"
}

dm_DetectRobloxType()
{
	robloxpath := defaultapp := ""

	try robloxpath := dm_GetRobloxWebPath()
	if robloxpath {
		switch {
			case robloxpath ~= "i)[a-z]+strap":
				return RobloxTypes.Bootstrapper
			case InStr(robloxpath, "RobloxPlayerBeta"):
				return RobloxTypes.Web
			case robloxpath:
				return RobloxTypes.Custom
		}
	}

	if dm_GetRobloxUWPPath()
		return RobloxTypes.UWP

	return RobloxTypes.NotFound
}
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; DETECT INCORRECT ROBLOX SETTINGS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
JoinArray(arr, sep := "`n") {
    out := ""
    for i, val in arr
        out .= (i > 1 ? sep : "") val
    return out
}
dm_LocateRobloxSettingsXML(robloxtype)
{
	static localappdata := EnvGet("LOCALAPPDATA")
	try switch robloxtype {
		case RobloxTypes.Custom, RobloxTypes.Web, RobloxTypes.Bootstrapper:
			Loop Files, localappdata "\Roblox\GlobalBasicSettings_*.xml", "F"
				if !InStr(A_LoopFileName, "Studio")
					return A_LoopFileFullPath
		case RobloxTypes.UWP:
			Loop Files, localappdata "\Packages\ROBLOXCORPORATION.ROBLOX_" StrReplace(StrSplit(dm_GetRobloxUWPPath(),"__")[2], "\Windows10Universal.exe") "\LocalState\GlobalBasicSettings_*.xml", "F"
				return A_LoopFileFullPath
			Loop Files, localappdata "\RobloxPCGDK\GlobalBasicSettings_*.xml", "F"
				return A_LoopFileFullPath
	}
}
;//todo: add checkProblem() conditions from debug log
dm_MsgBoxIncorrectRobloxSettings()
{
	global IgnoreIncorrectRobloxSettings
	static RecommendedRobloxSettings := Map(
		"Correct", Map(
			"All", Map(
				'"GraphicsQualityLevel">3', "Set Graphics Quality to LOWEST",
				'"PreferredTextSize">1', 'Set Text Size to LOWEST'
			),
			"UWP Version", Map(),
			"Web Version", Map(
				'"ControlMode">1', 'Turn ON Shift Lock'
			)
		),
		"Incorrect", Map(
			"All", Map(
				'"CameraYInverted">true', 'Turn OFF Inverted Camera',
				'"OnScreenProfilerEnabled">true', 'Turn OFF Microprofiler',
				'"ComputerCameraMovementMode">2', 'Set Camera Mode to CLASSIC',
				'"ComputerMovementMode">2', 'Set Movement Mode to KEYBOARD',
				'"GraphicsQualityLevel">0', "Switch to MANUAL Graphics"
			),
			"UWP Version", Map(
				'"Fullscreen">true', 'Turn OFF Fullscreen',
				'"ControlMode">1', 'Turn OFF Shift Lock'
			),
			"Web Version", Map()
		)
	)

	GuiClose(*){
		if (IsSet(IncSettingsGui) && IsObject(IncSettingsGui))
			IncSettingsGui.Destroy(), IncSettingsGui := ""
	}
	GuiClose()
	if IgnoreIncorrectRobloxSettings
		return 0
	robloxtype := dm_DetectRobloxType()
	xmlpath := dm_LocateRobloxSettingsXML(robloxtype)
	if !xmlpath
		return 0
	xml := FileRead(xmlpath)
	recommendations := []
	for tier, tiermap in RecommendedRobloxSettings {
		for platform, platformmap in tiermap {
			if platform = "All" || platform = robloxtype || (platform = "Web Version" && robloxtype != RobloxTypes.UWP)
				for xmltext, recommendation in platformmap {
					if tier = "Incorrect" && InStr(xml, xmltext)
						recommendations.Push("- " recommendation)
					else if tier = "Correct" && !InStr(xml, xmltext)
						recommendations.Push("- " recommendation)
				}
		}
	}
	if recommendations.Length {
		rectext := JoinArray(recommendations, "`n")
		IncSettingsGui := UiGui("+AlwaysOnTop +Owner" MainGui.Hwnd, "Incorrect Roblox Settings Detected")
		IncSettingsGui.SetFont("s9", "Tahoma")
		IncSettingsGui.OnEvent("Close", (*) => GuiClose())
		IncSettingsGui.SetFont("Bold s10 c" (robloxtype = RobloxTypes.NotFound || robloxtype = RobloxTypes.UWP ? "Red" : "0a7e00"), "Tahoma")
		IncSettingsGui.Add("Text", "x10 y10 w400 +Center", "Default Roblox Installation: " robloxtype)
		IncSettingsGui.SetFont("s9 cDefault", "Tahoma")
		IncSettingsGui.Add("Text", "x10 y40 w400 +BackgroundTrans", "The detected Roblox installation might have incorrect settings, please do these:")
		IncSettingsGui.SetFont("s9 cRed", "Tahoma")
		IncSettingsGui.Add("Text", "x10 y70 w400 r" recommendations.Length " +BackgroundTrans", rectext)
		IncSettingsGui.SetFont("s8 cDefault", "Tahoma")
		IncSettingsGui.Add("Text", "x10 y" (80 + 14 * recommendations.Length) " w400 +BackgroundTrans", "You can safely ignore this message if you have already changed them.")
		IncSettingsGui.SetFont("s9", "Tahoma")
		IncSettingsGui.Add("CheckBox", "x10 y" (110 + 14 * recommendations.Length) " w200 vIncorrectSettingsCheckbox", "Do not show again")
		IncSettingsGui.SetFont("s9 cDefault Norm", "Tahoma")
		IncSettingsGui.Add("Button", "x320 y" (110 + 14 * recommendations.Length) " w90 h28 Default", "OK").OnEvent("Click"
		, (*) => (
			IncSettingsGui["IncorrectSettingsCheckbox"].Value
				? (MsgBox("You ticked the 'Do not show again' checkbox, which means you won't get any warning messages about incorrect Roblox settings anymore. Are you sure that you want to do this?", "Are you sure?", 0x1034) = "Yes"
					? (IniWrite((IgnoreIncorrectRobloxSettings := 1), "settings\dm_config.ini", "Settings", "IgnoreIncorrectRobloxSettings"), IncSettingsGui.Destroy())
					: "")
				: (IncSettingsGui.Destroy(), IgnoreIncorrectRobloxSettings := 1) ; disable for this session
		))
		IncSettingsGui.Show("AutoSize Center")
		hIncSettings := IncSettingsGui.Hwnd
		dm_setStatus("Warning", "Roblox settings: " Trim(JoinArray(recommendations, ", "), "- "))
		; it stays on top of the game, where it would cover what the macro has to see
		SetTimer((*) => (IsObject(IncSettingsGui) && WinExist("ahk_id " hIncSettings)) ? IncSettingsGui.Destroy() : 0, -15000)
		return 1
	}
	return 0
}
