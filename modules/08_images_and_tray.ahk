/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; GDIP BITMAPS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
bitmaps := Map(), bitmaps.CaseSense := 0
shrine := Map(), shrine.CaseSense := 0
hBitmapsSBT := Map(), hBitmapsSBT.CaseSense := 0
#Include "%A_ScriptDir%\..\dm_image_assets"
#Include "general\bitmaps.ahk"
#Include "gui\bitmaps.ahk"
#Include "beemenu\bitmaps.ahk"
#Include "buffs\bitmaps.ahk"
#Include "convert\bitmaps.ahk"
#Include "collect\bitmaps.ahk"
#Include "kill\bitmaps.ahk"
#Include "boost\bitmaps.ahk"
#Include "inventory\bitmaps.ahk"
#Include "reconnect\bitmaps.ahk"
#Include "fdc\bitmaps.ahk"
#Include "offset\bitmaps.ahk"
#Include "perfstats\bitmaps.ahk"
#Include "gui\blendershrine_bitmaps.ahk"
#Include "quests\bitmaps.ahk"
#Include "sprinkler\bitmaps.ahk"
#Include "stickerstack\bitmaps.ahk"
#Include "stickerprinter\bitmaps.ahk"
#Include "memorymatch\bitmaps.ahk"
#include "reset\bitmaps.ahk"
#include "night\bitmaps.ahk"
dm_Text.Register(bitmaps)

(hBitmapsSB := Map()).CaseSense := 0
for x,y in hBitmapsSBT
	hBitmapsSB[x] := Gdip_CreateHBITMAPFromBitmap(y), Gdip_DisposeImage(y)
hBitmapsSB["None"] := 0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; SYSTEM TRAY
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
TraySetIcon "dm_image_assets\diablo.ico"
A_IconTip := "Mk.39 Macro"
A_TrayMenu.Delete()
A_TrayMenu.Add()
A_TrayMenu.Add("Open Logs", (*) => ListLines())
A_TrayMenu.Add("Copy Logs", dm_copyDebugLog)
A_TrayMenu.Add()
A_TrayMenu.Add("Edit Roblox FPS", robloxFPSGui)
A_TrayMenu.Add()
A_TrayMenu.Add("Edit This Script", (*) => Edit())
A_TrayMenu.Add("Suspend Hotkeys", (*) => (A_TrayMenu.ToggleCheck("Suspend Hotkeys"), Suspend()))
A_TrayMenu.Add()
A_TrayMenu.Add("Start Macro", start)
A_TrayMenu.Add("Pause Macro", dm_pause)
A_TrayMenu.Add("Stop Macro", stop)
A_TrayMenu.Add()
A_TrayMenu.Add("Show Timers", timers)
A_TrayMenu.Add()
A_TrayMenu.Add("Close", (*) => ExitApp())
A_TrayMenu.Add()
A_TrayMenu.Default := "Start Macro"

; colours and background image
dm_LoadTheme()
