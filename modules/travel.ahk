/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; PATH FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
dm_createPath(path) => (dm_CloseWindow(), dm_createWalk(path, , dm_PathVars()))
dm_PathVars(){
	return
	(
	'
	HiveSlot:=' HiveSlot '
	MoveMethod:="' MoveMethod '"
	HiveBees:=' HiveBees '
	KeyDelay:=' KeyDelay '

	CoordMode "Mouse", "Screen"
	CoordMode "Pixel", "Screen"

	dm_gotoRamp() {
		dm_Walk(5, FwdKey)
		if (HiveSlot > 1) ; along the middle of the hive pads: some hive skins stick out, and the character climbs up on their edges
			dm_Walk(4, BackKey)
		dm_Walk(9.2*HiveSlot-4, RightKey)
		if (HiveSlot > 1)
			dm_Walk(4, FwdKey)
	}

	dm_gotoCannon() {
		static pBMCannon := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABsAAAAMAQMAAACpyVQ1AAAABlBMVEUAAAD3//lCqWtQAAAAAXRSTlMAQObYZgAAAEdJREFUeAEBPADD/wDAAGBgAMAAYGAA/gBgYAD+AGBgAMAAYGAAwABgYADAAGBgAMAAYGAAwABgYADAAGBgAMAAYGAAwABgYDdgEn1l8cC/AAAAAElFTkSuQmCC")
		dm_Text.Needles[pBMCannon] := 180 ; it is a word, see TextSearch.ahk

		hwnd := GetRobloxHWND()
		GetRobloxClientPos(hwnd)
		dm_SendEvent "{Click " windowX+350 " " windowY+offsetY+100 " 0}"

		success := 0
		Loop 10
		{
			Send "{" SC_Space " down}{" RightKey " down}"
			Sleep 100
			Send "{" SC_Space " up}"
			dm_Walk(2, RightKey)
			dm_Walk(1.5, FwdKey, RightKey)
			Send "{" RightKey " down}"

			DllCall("GetSystemTimeAsFileTime","int64p",&s:=0)
			n := s, f := s+100000000
			while (n < f)
			{
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
				if (Gdip_ImageSearch(pBMScreen, pBMCannon, , , , , , 2, , 2) = 1)
				{
					success := 1, Gdip_DisposeImage(pBMScreen)
					break
				}
				Gdip_DisposeImage(pBMScreen)
				DllCall("GetSystemTimeAsFileTime","int64p",&n)
			}
			Send "{" RightKey " up}"

			if (success = 1) ; check that cannon was not overrun, at the expense of a small delay
			{
				Loop 10
				{
					if (A_Index = 10)
					{
						success := 0
						break
					}
					Sleep 500
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
					if (Gdip_ImageSearch(pBMScreen, pBMCannon, , , , , , 2, , 2) = 1)
					{
						Gdip_DisposeImage(pBMScreen)
						break 2
					}
					else
						dm_Walk(1.5, LeftKey)
					Gdip_DisposeImage(pBMScreen)
				}
			}

			if (success = 0)
			{
				dm_Reset()
				dm_gotoRamp()
			}
		}
		if (success = 0)
			ExitApp
	}

	dm_Reset()
	{
		static hivedown := 0
		static pBMR := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAACgAAAAGCAAAAACUM4P3AAAAAnRSTlMAAHaTzTgAAAAXdEVYdFNvZnR3YXJlAFBob3RvRGVtb24gOS4wzRzYMQAAAyZpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0n77u/JyBpZD0nVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkJz8+Cjx4OnhtcG1ldGEgeG1sbnM6eD0nYWRvYmU6bnM6bWV0YS8nIHg6eG1wdGs9J0ltYWdlOjpFeGlmVG9vbCAxMi40NCc+CjxyZGY6UkRGIHhtbG5zOnJkZj0naHR0cDovL3d3dy53My5vcmcvMTk5OS8wMi8yMi1yZGYtc3ludGF4LW5zIyc+CgogPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9JycKICB4bWxuczpleGlmPSdodHRwOi8vbnMuYWRvYmUuY29tL2V4aWYvMS4wLyc+CiAgPGV4aWY6UGl4ZWxYRGltZW5zaW9uPjQwPC9leGlmOlBpeGVsWERpbWVuc2lvbj4KICA8ZXhpZjpQaXhlbFlEaW1lbnNpb24+NjwvZXhpZjpQaXhlbFlEaW1lbnNpb24+CiA8L3JkZjpEZXNjcmlwdGlvbj4KCiA8cmRmOkRlc2NyaXB0aW9uIHJkZjphYm91dD0nJwogIHhtbG5zOnRpZmY9J2h0dHA6Ly9ucy5hZG9iZS5jb20vdGlmZi8xLjAvJz4KICA8dGlmZjpJbWFnZUxlbmd0aD42PC90aWZmOkltYWdlTGVuZ3RoPgogIDx0aWZmOkltYWdlV2lkdGg+NDA8L3RpZmY6SW1hZ2VXaWR0aD4KICA8dGlmZjpPcmllbnRhdGlvbj4xPC90aWZmOk9yaWVudGF0aW9uPgogIDx0aWZmOlJlc29sdXRpb25Vbml0PjI8L3RpZmY6UmVzb2x1dGlvblVuaXQ+CiAgPHRpZmY6WFJlc29sdXRpb24+OTYvMTwvdGlmZjpYUmVzb2x1dGlvbj4KICA8dGlmZjpZUmVzb2x1dGlvbj45Ni8xPC90aWZmOllSZXNvbHV0aW9uPgogPC9yZGY6RGVzY3JpcHRpb24+CjwvcmRmOlJERj4KPC94OnhtcG1ldGE+Cjw/eHBhY2tldCBlbmQ9J3InPz77yGiWAAAAI0lEQVR42mNUYyAOMDJggOUMDAyRmAqXMxAHmBiobjWxngEAj7gC+wwAe1AAAAAASUVORK5CYII=")

		(bitmaps:=Map()).CaseSense := 0
		#include "%A_ScriptDir%\dm_image_assets\reset\bitmaps.ahk"

		success := 0
		hwnd := GetRobloxHWND()
		GetRobloxClientPos(hwnd)
		dm_SendEvent "{Click " windowX+350 " " windowY+offsetY+100 " 0}"

		Loop 3
		{
			DetectHiddenWindows 1
			if WinExist("backgroundDiablo.ahk ahk_class AutoHotkey") {
				PostMessage 0x5554, 1, DateDiff(A_NowUTC, "19700101000000", "Seconds")
			}
			DetectHiddenWindows 0
			ActivateRoblox()
			GetRobloxClientPos(hwnd)
			SetKeyDelay 250+KeyDelay
			dm_PressReset()
			SetKeyDelay 100+KeyDelay

			n := 0
			while ((n < 2) && (A_Index <= (n ? 80 : 25)))
			{
				Sleep 100
				pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|50")
				n += (Gdip_ImageSearch(pBMScreen, pBMR, , , , , , 10) = (n = 0))
				Gdip_DisposeImage(pBMScreen)
			}
			Sleep 1000

			if hivedown
				Send "{" RotDown "}"
			region := windowX "|" windowY+3*windowHeight//4 "|" windowWidth "|" windowHeight//4
			sconf := windowWidth**2//3200
			Loop 4 {
				sleep 250
				pBMScreen := Gdip_BitmapFromScreen(region), s := 0
				for i, k in bitmaps["hive"] {
					s := Max(s, Gdip_ImageSearch(pBMScreen, k, , , , , , 4, , , sconf))
					if (s >= sconf) {						
						Gdip_DisposeImage(pBMScreen)
						success := 1
						Send "{" RotRight " 4}"
						if hivedown
							Send "{" RotUp "}"
						dm_SendEvent "{" ZoomOut " 5}"
						break 3
					}
				}
				Gdip_DisposeImage(pBMScreen)
				Send "{" RotRight " 4}"
				if (A_Index = 2)
				{
					if hivedown := !hivedown
						Send "{" RotDown "}"
					else
						Send "{" RotUp "}"
				}
			}
		}
		for k,v in bitmaps["hive"]
			Gdip_DisposeImage(v)
		if (success = 0) ; most likely the game moved everyone to a new server and no hive is ours: only the macro can claim one, see dm_gotoField
		{
			WinSetTitle "no hive", A_ScriptHwnd
			Send "{F14 up}"
			Exit
		}
	}
	'
	)
}
dm_gotoField(location){
	dm_WaitForBees(location)
	global HiveConfirmed:=0
	path := paths["gtf"][StrReplace(location, " ")]

	Loop 2
	{
		dm_setShiftLock(0)

		dm_createPath(path)
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T120 L"
		title := dm_WalkTitle()
		dm_endWalk()
		if (title != "no hive" || A_Index = 2)
			break
		dm_setStatus("Detected", "The hive is gone, such as after a move to a new server")
		dm_Reset(0, 2000, 0, 1) ; claims a free hive
		dm_WaitForBees(location)
		HiveConfirmed := 0
		dm_setStatus("Traveling", location)
	}
}
; what a walk script left in the title of its hidden window, for the macro to read before dm_endWalk
dm_WalkTitle(){
	title := ""
	DetectHiddenWindows 1
	try title := WinGetTitle("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
	DetectHiddenWindows 0
	return title
}
; walks from the field to the hives. Returns 0 if something was in the way and a reset is quicker
dm_walkFrom(field, path := ""){
	global HiveConfirmed
	path := path || paths["wf"][StrReplace(field, " ")]
	if (field = "Pine Tree") ; first firmly into the corner that the paths start from: from further out they miss the cannon
		path := dm_Walk(10, LeftKey, FwdKey) "`n" path

	dm_setShiftLock(0)

	bag := dm_BagPercent() ; see lib\WalkWatch.ahk
	dm_createWalk(path, , dm_PathVars() '`r`n#Include "WalkWatch.ahk"`r`nBlockedCheck := ' BlockedCheck ', BagLow := ' (bag <= AutoResetPack) '`r`n')
	KeyWait "F14", "D T5 L"
	dm_setStatus("Traveling", "Hive")
	KeyWait "F14", "T120 L"
	title := dm_WalkTitle()
	dm_endWalk()
	switch title
	{
		case "blocked aside": dm_setStatus("Detected", "Walk was blocked - stepped aside")
		case "blocked stuck": dm_setStatus("Detected", "Walk is blocked - no way around found")
		case "blocked reset":
			dm_setStatus("Detected", "Walk is blocked - Return: Reset, bag " Round(bag) "%")
			HiveConfirmed := 0
			return 0
	}
	return 1
}
dm_gotoPlanter(location, waitEnd := 1){
	dm_WaitForBees(location)
	global HiveConfirmed:=0
	path := paths["gtp"][StrReplace(location, " ")]

	dm_setShiftLock(0)

	dm_createPath(path)
	KeyWait "F14", "D T5 L"
	if WaitEnd
	{
		KeyWait "F14", "T120 L"
		dm_endWalk()
	}
}
dm_gotoCollect(location, waitEnd := 1){
	global HiveConfirmed:=0
	path := paths["gtc"][StrReplace(location, " ")]

	dm_setShiftLock(0)

	dm_createPath(path)
	KeyWait "F14", "D T5 L"
	if waitEnd
	{
		KeyWait "F14", "T120 L"
		dm_endWalk()
	}
}
; the character may stop just beside a machine, where neither its sign to press E nor the red one shows. Takes the given small steps, such as
; [[4, FwdKey], [3, RightKey]], until one of them does. Returns what dm_imgSearch found for the E
dm_StepCloser(steps){
	local step, ret := dm_imgSearch("e_button.png",30,"high")
	for step in steps
	{
		if (ret[1] = 0 || dm_SignRed())
			break
		dm_createWalk(dm_Walk(step*))
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T20 L"
		dm_endWalk()
		Sleep 300
		ret := dm_imgSearch("e_button.png",30,"high")
	}
	return ret
}
dm_gotoBooster(booster){
	global HiveConfirmed:=0
	path := paths["gtb"][booster]

	dm_setShiftLock(0)

	dm_createPath(path)
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T120 L"
	dm_endWalk()
}
; into Gummy Bear's Lair: the door opens for a gumdrop dropped on it, the same way as for the Glue Dispenser. Costs one gumdrop
dm_GummyLair(){
	dm_OpenMenu("itemmenu")
	dm_gotoCollect("gluedis", 0) ; the item is looked for on the way
	if (pos := dm_InventorySearch("gumdrops"))
	{
		GetRobloxClientPos()
		MouseMove windowX+pos[1], windowY+pos[2]
	}
	KeyWait "F14", "T120 L"
	dm_endWalk()
	if pos
		dm_Drag(windowX+pos[1], windowY+pos[2], windowX+(windowWidth//2), windowY+(windowHeight//2), 5)
	dm_OpenMenu()
	Sleep 1000
	return pos ? 1 : 0
}
; the walk can end a step beside the disc of a quest giver: a few small steps around until the game offers to talk
dm_FindGiver(giver)
{
	for move in (giver = "Stick") ; on top of the mushroom: only to the left and right
		? [dm_Walk(1.5, LeftKey), dm_Walk(1.5, LeftKey), dm_Walk(1.5, LeftKey), dm_Walk(6.5, RightKey)]
		: [dm_Walk(3, BackKey), dm_Walk(3, RightKey), dm_Walk(6, FwdKey), dm_Walk(6, LeftKey), dm_Walk(6, BackKey)]
	{
		looked := A_TickCount
		Loop
		{
			Sleep 100
			if (youDied || dm_imgSearch("e_button.png",30,"high")[1] = 0)
				return
		} until (A_TickCount - looked >= 700)
		dm_createWalk(move)
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T20 L"
		dm_endWalk()
	}
}
; where the button of a talk with a quest giver is, as "x,y" from the left and top of the part looked at, or "" when no talk is open
dm_TalkAt(hwnd)
{
	GetRobloxClientPos(hwnd)
	pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-50 "|" windowY+2*windowHeight//3 "|100|" windowHeight//3)
	found := Gdip_ImageSearch(pBMScreen, bitmaps["dialog"], &pos, , , , , 10, , 3)
	Gdip_DisposeImage(pBMScreen)
	return (found = 1) ? pos : ""
}
dm_gotoQuestgiver(giver){
	global QuestLogRead := 0 ; the quests change
	path := paths["gtq"][giver]
	dm_setShiftLock(0)
	success:=0
	Loop 2
	{
		dm_Reset()

		global HiveConfirmed := 0

		dm_setStatus("Traveling", "Questgiver: " giver)

		if (giver = "Gummy" && !dm_GummyLair())
			continue
		dm_createPath(path)
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T120 L"
		dm_endWalk()

		dm_FindGiver(giver)

		Loop 2
		{
			Sleep 500
			searchRet := dm_imgSearch("e_button.png",30,"high")
			If (searchRet[1] = 0) {
				success:=1
				dm_SendInput "{" SC_E " down}"
				Sleep 100
				dm_SendInput "{" SC_E " up}"
				hwnd := GetRobloxHWND()
				offsetY := GetYOffset(hwnd)
				pressed := A_TickCount, last := ""
				while (A_TickCount - pressed < 2000) ; until the talk is open and stands still
				{
					Sleep 150
					if ((pos := dm_TalkAt(hwnd)) != "" && pos = last)
						break
					last := pos
				}
				Loop 500
				{
					if ((pos := dm_TalkAt(hwnd)) = "")
						break
					MouseMove windowX+windowWidth//2, windowY+2*windowHeight//3+SubStr(pos, InStr(pos, ",")+1)-15
					Click
					Sleep 150
				}
				MouseMove windowX+350, windowY+offsetY+100
			}
		}

		global QuestGatherField:="None"
		if(success)
		{
			; Whatever comes next starts at the hive. Going there now lets the quest log be read while the bees sleep, instead of
			; here first and the wait for the bees after it. Night waits for the next reset, as it did before
			dm_Reset(0)
			return 1
		}
	}
	return 0
}
