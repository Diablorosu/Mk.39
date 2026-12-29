/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

#Include "%A_ScriptDir%\..\lib"
#Include "Gdip_All.ahk"
#Include "Gdip_ImageSearch.ahk"
#Include "StackTime.ahk"
#Include "JSON.ahk"
#Include "Trails.ahk"
#Include "GameFacts.ahk"
#Include "PlanterPlan.ahk"
#Include "FieldCheck.ahk"
#Include "Flight.ahk"
#Include "Machines.ahk"
#Include "Legs.ahk"
#Include "Stride.ahk"
#Include "Roblox.ahk"
#Include "InputGuard.ahk"
#Include "FeedBox.ahk"
#Include "AmuletBox.ahk"
#Include "Time.ahk"
#Include "ErrorHandling.ahk"
#Include "FileCheck.ahk"
#Include "ImageCache.ahk"
#Include "BloomSearch.ahk"
#Include "ui_theme.ahk"

#Warn VarUnset, Off

SetWorkingDir A_ScriptDir "\.."
CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
SendMode "Event"

; check for the correct AHK version before starting
RunWith32() {
	if (A_PtrSize != 4) {
		SplitPath A_AhkPath, , &ahkDirectory

		if !FileExist(ahkPath := ahkDirectory "\AutoHotkey32.exe")
			MsgBox "Couldn't find the 32-bit version of Autohotkey in:`n" ahkPath, "Error", 0x10
		else
			ReloadScript(ahkpath)

		ExitApp
	}
}
RunWith32()

ReloadScript(ahkpath) {
	static cmd := DllCall("GetCommandLine", "Str"), params := DllCall("shlwapi\PathGetArgs","Str",cmd,"Str")
	Run '"' ahkpath '" /restart ' params
}

; elevate script if required (check write permissions in ScriptDir using HeartbeatDiablo.ahk)
ElevateScript() {
	try
		file := FileOpen("submacros\HeartbeatDiablo.ahk", "a")
	catch {
		if (!A_IsAdmin || !(DllCall("GetCommandLine","Str") ~= " /restart(?!\S)"))
			Try RunWait '*RunAs "' A_AhkPath '" /script /restart "' A_ScriptFullPath '"'
		if !A_IsAdmin {
			MsgBox "You must run Mk.39 Macro as administrator in this folder!`nIf you don't want to do this, move the macro to a different folder (e.g. Downloads, Desktop)", "Error", 0x40010
			ExitApp
		}
		; elevated but still can't write, read-only directory?
		MsgBox "You cannot run Mk.39 Macro in this folder!`nTry moving the macro to a different folder (e.g. Downloads, Desktop)", "Error", 0x40010
	}
	else
		file.Close()
}
ElevateScript()

; declare executable paths
exe_path32 := A_AhkPath
exe_path64 := (A_Is64bitOS && FileExist("submacros\AutoHotkey64.exe")) ? (A_WorkingDir "\submacros\AutoHotkey64.exe") : A_AhkPath

; close any remnant running scripts and start heartbeat
CloseScripts(hb:=0) {
	list := WinGetList("ahk_class AutoHotkey ahk_exe " exe_path32)
	if (exe_path32 != exe_path64)
		list.Push(WinGetList("ahk_class AutoHotkey ahk_exe " exe_path64)*)
	for hwnd in list
		if !((hwnd = A_ScriptHwnd) || ((hb = 1) && A_Args.Has(2) && (hwnd = A_Args[2])))
			try WinClose "ahk_id " hwnd
}
DetectHiddenWindows 1
CloseScripts(1), dm_CloseStrayWalks()
if !WinExist("HeartbeatDiablo.ahk ahk_class AutoHotkey")
	dm_RunHeartbeat()
DetectHiddenWindows 0

; OnMessages
OnMessage(0x004A, dm_WM_COPYDATA)
OnMessage(0x5550, dm_ForceLabel, 255)
OnMessage(0x5551, dm_setShiftLock, 255)
OnMessage(0x5552, dm_setGlobalInt, 255)
OnMessage(0x5553, dm_setGlobalStr, 255)
OnMessage(0x5555, dm_backgroundEvent, 255)
OnMessage(0x5556, dm_sendHeartbeat)
OnMessage(0x5557, dm_ForceReconnect)
AmuletOpen := "" ; an amulet window that is still open, see dm_AmuletPrompt
OnMessage(0x5558, dm_AmuletPrompt)
OnMessage(0x5559, dm_FindItem)
OnMessage(0x5560, dm_copyDebugLog)
OnMessage(0x5561, dm_BotAsk)
OnMessage(0x0020, dm_WM_SETCURSOR)

; set version identifier
VersionID := "1.27.25"
global OwnHive := 0, AntPassNum := 2, RoboPassNum := 1, BalloonTried := 0, StayEnded := "", BloomTrips := 0, FieldAt := "" ; how many the character has, as far as known (collect.ahk, trips.ahk)
LatestVer := VersionID ; no automatic updates

;initial load warnings
if (A_ScreenDPI != 96)
	MsgBox "
	(
	Your Display Scale seems to be a value other than 100%. This means the macro will NOT work correctly!

	To fix this:
	Right click on your Desktop -> Click 'Display Settings' -> Under 'Scale & Layout', set Scale to 100% -> Close and Restart Roblox before starting the macro.
	)", "WARNING!!", 0x1030 " T60"

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; CREATE SETTINGS FOLDERS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
dm_CreateFolder(folder) {
	if !FileExist(folder)
	{
		try
			DirCreate folder
		catch
			MsgBox
			(
			'Could not create the ' folder ' directory!
			This means the macro will NOT work correctly!
			Try moving the macro to a different folder (e.g. Downloads, Desktop)'
			), "Error", 0x40010 " T60"
	}
}
dm_CreateFolder("settings")
dm_CreateFolder("settings\imported")
