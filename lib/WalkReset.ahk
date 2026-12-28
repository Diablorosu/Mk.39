/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; for walks only, see CannonWay.ahk

CannonSign() {
	sign := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABsAAAAMAQMAAACpyVQ1AAAABlBMVEUAAAD3//lCqWtQAAAAAXRSTlMAQObYZgAAAEdJREFUeAEBPADD/wDAAGBgAMAAYGAA/gBgYAD+AGBgAMAAYGAAwABgYADAAGBgAMAAYGAAwABgYADAAGBgAMAAYGAAwABgYDdgEn1l8cC/AAAAAElFTkSuQmCC")
	dm_Text.Needles[sign] := 180 ; it is a word, see TextSearch.ahk
	return sign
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
