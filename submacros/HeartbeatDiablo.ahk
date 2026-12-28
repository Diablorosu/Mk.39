/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

#NoTrayIcon
#SingleInstance Force
#MaxThreads 255

#Include "%A_ScriptDir%\..\lib\nowUnix.ahk"
#Include "%A_ScriptDir%\..\lib\ErrorHandling.ahk"

SetWorkingDir A_ScriptDir
OnMessage(0x5552, dm_SetGlobalInt)
OnMessage(0x5556, dm_SetHeartbeat)

LastLook := LastRobloxWindow := LastStatusHeartbeat := LastMainHeartbeat := LastBackgroundHeartbeat := nowUnix()
MacroState := 0
path := '"' A_AhkPath '" "' A_ScriptDir '\diablo_macro.ahk"'

Loop
{
	time := nowUnix()
	if (Abs(time - LastLook) > 60) ; the computer was asleep or its clock was set: nobody could answer in that time
		LastRobloxWindow := LastStatusHeartbeat := LastMainHeartbeat := LastBackgroundHeartbeat := time
	LastLook := time
	DetectHiddenWindows 0
	if (WinExist("Roblox ahk_exe RobloxPlayerBeta.exe") || WinExist("Roblox ahk_exe ApplicationFrameHost.exe"))
		LastRobloxWindow := time
	DetectHiddenWindows 1
	; request heartbeat
	for script in ["diablo_macro", "StatusDiablo.ahk", "backgroundDiablo.ahk"]
		if WinExist(script " ahk_class AutoHotkey")
			try PostMessage 0x5556 ; it can be gone since
	; check for timeouts
	if (((MacroState = 2) && (((time - LastMainHeartbeat > 120) && (reason := "Macro Unresponsive Timeout!"))
		|| ((time - LastBackgroundHeartbeat > 120) && (reason := "Background Script Timeout!"))
		|| ((time - LastStatusHeartbeat > 120) && (reason := "Status Script Timeout!"))
		|| ((time - LastRobloxWindow > 600) && (reason := "No Roblox Window Timeout!"))))

		|| ((MacroState = 1) && (((time - LastMainHeartbeat > 120) && (reason := "Macro Unresponsive Timeout!"))
		|| ((time - LastStatusHeartbeat > 120) && (reason := "Status Script Timeout!"))))) {
		Prev_MacroState := MacroState, MacroState := 0
		Loop
		{
			while (WinExist("diablo_macro ahk_class AutoHotkey") && A_Index <= 50)
			{
				try ProcessClose WinGetPID()
				Sleep 100
			}
			try
			{
				DllCall("ProcessIdToSessionId", "UInt", DllCall("GetCurrentProcessId"), "UInt*", &session := 0)
				for p in ComObjGet("winmgmts:").ExecQuery("SELECT * FROM Win32_Process WHERE Name LIKE '%Roblox%' OR CommandLine LIKE '%ROBLOXCORPORATION%'")
					if (p.SessionId = session) ; not the Roblox of another Windows account that is logged in at the same time
						ProcessClose p.ProcessID
			}
			catch as e
				dm_NoteError(e)

			ForceStart := (Prev_MacroState = 2)

			try run path ' "' ForceStart '" "' A_ScriptHwnd '"'
			catch as e
				dm_NoteError(e)

			if (WinWait("Mk.39 Macro ahk_class AutoHotkeyGUI", , 300) != 0)
			{
				Sleep 2000
				Send_WM_COPYDATA("Error: " reason "`nSuccessfully restarted macro!", "diablo_macro ahk_class AutoHotkey")
				Sleep 1000
				LastRobloxWindow := LastStatusHeartbeat := LastMainHeartbeat := LastBackgroundHeartbeat := nowUnix()
				break
			}
		}
	}
	else
	{
		if MacroState != 2 {
			LastBackgroundHeartbeat += 5
			LastRobloxWindow += 5
		}
	}
	Sleep 5000
}

Send_WM_COPYDATA(StringToSend, TargetScriptTitle, wParam:=0)
{
    CopyDataStruct := Buffer(3*A_PtrSize)
    SizeInBytes := (StrLen(StringToSend) + 1) * 2
    NumPut("Ptr", SizeInBytes
		, "Ptr", StrPtr(StringToSend)
		, CopyDataStruct, A_PtrSize)

	try
		s := SendMessage(0x004A, wParam, CopyDataStruct,, TargetScriptTitle)
	catch
		return -1
	else
		return s
}

dm_SetHeartbeat(wParam, *)
{
	global
	Critical
	static arr := ["Main", "Background", "Status"]
	script := arr[wParam], Last%script%Heartbeat := nowUnix()
}

dm_SetGlobalInt(wParam, lParam, *)
{
	global
	Critical
	local var
	; enumeration
	static arr := Map(23, "MacroState")

	var := arr[wParam], %var% := lParam
	return 0
}
