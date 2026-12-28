/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; CREATE GUI
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
OnExit(GetOut)
MainGui := UiGui((AlwaysOnTop ? "+AlwaysOnTop " : "") "+Border +OwnDialogs", "Mk.39 Macro (Loading 0%)")
if GuiTransparency
	WinSetTransparent 255-floor(GuiTransparency*2.55), MainGui
SetLoadingProgress(percent) => MainGui.Title := "Mk.39 Macro (Loading " Round(percent) "%)"
MainGui.OnEvent("Close", (*) => ExitApp())

; frame: page names down the left side, a bar with Start and what the macro is doing, a thin bar at the bottom. These use real pixels
MainGui.ui.raw := 1, MainGui.ui.top := 76, MainGui.ui.side := 170, MainGui.ui.play := {y: 76, h: 66}, MainGui.ui.bottomBar := 30
MainGui.TitleBar()
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Text", "x728 y108 w310 h20 -Wrap BackgroundTrans vstate", "Startup: UI") ; first label of the window: the Timers window reads it as Static1
MainGui.SetFont("s7 cDefault Norm", "Tahoma")
MainGui.Add("Text", "x574 y88 w130 h16 cMuted BackgroundTrans", "CURRENT FIELD")
MainGui.Add("Text", "x728 y88 w200 h16 cMuted BackgroundTrans", "STATUS")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Button", "x568 y107 w20 h22 vcurrentFieldUp Disabled", "<").OnEvent("Click", dm_currentFieldUp)
MainGui.Add("Text", "x590 y108 w92 h20 Center BackgroundTrans vCurrentField", CurrentField:=FieldName%CurrentFieldNum%)
MainGui.Add("Button", "x684 y107 w20 h22 vcurrentFieldDown Disabled", ">").OnEvent("Click", dm_currentFieldDown)
MainGui.Add("Button", "x364 y92 w88 h34 -Wrap Disabled vPauseButton", "Pause (" PauseHotkey ")").OnEvent("Click", dm_PauseButton)
MainGui.Add("Button", "x460 y92 w88 h34 -Wrap Disabled vStopButton", "Stop (" StopHotkey ")").OnEvent("Click", dm_StopButton)
MainGui.SetFont("s11 cDefault w600", "Tahoma")
MainGui.Add("Button", "x192 y88 w160 h42 -Wrap Disabled vStartButton", "START (" StartHotkey ")").OnEvent("Click", dm_StartButton)
MainGui["StartButton"].UiLook := "primary"
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Text", "x22 y506 w200 h18 cTitle BackgroundTrans 0x100 vVersionText", dm_Mark(VersionID)).OnEvent("Click", dm_showAdvancedSettings)
for k,v in ["PMondoGuid","PMondoGuidComplete","PFieldBoosted","PFieldGuidExtend","PFieldGuidExtendMins","PFieldBoostExtend","PPopStarExtend"]
	%v%:=0
#include "*i %A_ScriptDir%\..\settings\personal.ahk"

; pages. The tab control only switches them; it sits outside the window and the names on the left drive it
TabArr := ["Gather","Collect/Kill","Boost","Quests","Planters","Status","Settings","Misc","Trips","Priority","Appearance","About"], (BuffDetectReset = 1) && TabArr.Push("Advanced")
TabCtrl := MainGui.Add("Tab", "x-3000 y-3000 w200 h60 -Wrap -TabStop", TabArr)
TabCtrl.DefineProp("UseTab", {Call: (ctrl, page?) => (MainGui.ui.tab := page ?? "", Gui.Tab.Prototype.UseTab.Call(ctrl, page?))}) ; the window remembers which page a control is on
TabCtrl.UseTab() ; the frame is on every page
NavButtons := [], x := 20
for item in [["Settings","Settings"], ["Trips","Trips"], ["Appearance","Appearance"], ["About","About"], ["Advanced","Advanced"]]
	NavButtons.Push(dm_AddNav(item[1], item[2], "menu", &x, UiGui.Cap, (item[2] = "Advanced") && (BuffDetectReset != 1)))
for i, item in [["GATHER","Gather"], ["COLLECT","Collect/Kill"], ["BOOST","Boost"], ["QUESTS","Quests"], ["PLANTERS","Planters"], ["STATUS","Status"], ["TOOLS","Misc"]]
	NavButtons.Push(dm_AddNav(item[1], item[2], "nav", &x := 0, 44 + (i-1)*44))
; from here on the original compact coordinates are used, given more room by UiGui
MainGui.ui.raw := 0, MainGui.ui.OX := 190, MainGui.ui.OY := 156, MainGui.ui.Y0 := 22
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
; open Timers
if (TimersOpen = 1)
	run '"' exe_path32 '" /script "' A_WorkingDir '\submacros\PlanterTimersDiablo.ahk"'

; GATHER TAB
; ------------------------
TabCtrl.UseTab("Gather") ; not needed since TabCtrl creation defaults to using first tab, but specified for readability
; one box for each field. The names of the columns stand on its title strip, so the rows below are written for a page that begins lower
MainGui.ui.OY -= 28*MainGui.ui.S
Loop 3
{
	y := 60*A_Index - 12
	MainGui.Add("GroupBox", "x1 y" y " w500 h59", "Field " A_Index)
	MainGui.Add("Text", "x129 y" y+1 " w112 h12 0x200 cHeadText +BackgroundTrans", "Pattern Shape")
	for part in [[250, 30, "Length"], [290, 30, "Width"], [325, 48, "Until Mins"], [374, 34, "Pack%"], [415, 84, "Sprinkler Start"]]
		MainGui.Add("Text", "x" part[1] " y" y+1 " w" part[2] " h12 0x200 +Center cHeadText +BackgroundTrans", part[3])
}
MainGui.SetFont("s8 cDefault Norm", "Tahoma")

(GuiCtrl := MainGui.Add("DropDownList", "x18 y57 w106 Disabled vFieldName1", fieldnamelist)), dm_Pick(GuiCtrl, FieldName1), GuiCtrl.OnEvent("Change", dm_FieldSelect1)
SetLoadingProgress(3)
(GuiCtrl := MainGui.Add("DropDownList", "xp yp+60 wp Disabled vFieldName2", ["None"])).Add(fieldnamelist), dm_Pick(GuiCtrl, FieldName2), GuiCtrl.OnEvent("Change", dm_FieldSelect2)
SetLoadingProgress(6)
(GuiCtrl := MainGui.Add("DropDownList", "xp yp+60 wp Disabled vFieldName3", ["None"])).Add(fieldnamelist), dm_Pick(GuiCtrl, FieldName3), GuiCtrl.OnEvent("Change", dm_FieldSelect3)
SetLoadingProgress(9)

Loop 3
	(GuiCtrl := MainGui.Add("Button", "x2 y" 26+60*A_Index " w18 h18 Disabled vSaveFieldDefault" A_Index, "Save")).UiLook := "save", GuiCtrl.OnEvent("Click", dm_SaveFieldDefault)

(GuiCtrl := MainGui.Add("CheckBox", "x65 y83 w50 +Center Disabled vFieldDriftCheck1 Checked" FieldDriftCheck1, "Drift`nComp")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 wp +Center Disabled vFieldDriftCheck2 Checked" FieldDriftCheck2, "Drift`nComp")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 wp +Center Disabled vFieldDriftCheck3 Checked" FieldDriftCheck3, "Drift`nComp")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)

MainGui.Add("Button", "x115 y89 w9 h14 Disabled vFDCHelp1", "?").OnEvent("Click", dm_FDCHelp)
MainGui.Add("Button", "xp yp+60 w9 h14 Disabled vFDCHelp2", "?").OnEvent("Click", dm_FDCHelp)
MainGui.Add("Button", "xp yp+60 w9 h14 Disabled vFDCHelp3", "?").OnEvent("Click", dm_FDCHelp)

MainGui.Add("Button", "x22 y82 h14 w40 Disabled vCopyGather1", "Copy").OnEvent("Click", dm_CopyGatherSettings)
MainGui.Add("Button", "xp yp+15 hp wp Disabled vPasteGather1", "Paste").OnEvent("Click", dm_PasteGatherSettings)
MainGui.Add("Button", "xp yp+45 hp wp Disabled vCopyGather2", "Copy").OnEvent("Click", dm_CopyGatherSettings)
MainGui.Add("Button", "xp yp+15 hp wp Disabled vPasteGather2", "Paste").OnEvent("Click", dm_PasteGatherSettings)
MainGui.Add("Button", "xp yp+45 hp wp Disabled vCopyGather3", "Copy").OnEvent("Click", dm_CopyGatherSettings)
MainGui.Add("Button", "xp yp+15 hp wp Disabled vPasteGather3", "Paste").OnEvent("Click", dm_PasteGatherSettings)

(GuiCtrl := MainGui.Add("DropDownList", "x129 y57 w112 Disabled vFieldPattern1", patternlist)), dm_Pick(GuiCtrl, FieldPattern1)
GuiCtrl.Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig), SetLoadingProgress(12)
(GuiCtrl := MainGui.Add("DropDownList", "xp yp+60 wp Disabled vFieldPattern2", patternlist)), dm_Pick(GuiCtrl, FieldPattern2)
GuiCtrl.Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig), SetLoadingProgress(15)
(GuiCtrl := MainGui.Add("DropDownList", "xp yp+60 wp Disabled vFieldPattern3", patternlist)), dm_Pick(GuiCtrl, FieldPattern3)
GuiCtrl.Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig), SetLoadingProgress(18)

FieldPatternSizeArr := Map("XS",1, "S",2, "M",3, "L",4, "XL",5)
MainGui.Add("Text", "x254 y60 h16 w12 0x201 +Center +BackgroundTrans vFieldPatternSize1", FieldPatternSize1)
MainGui.Add("UpDown", "xp+14 yp h16 -16 Range1-5 Disabled vFieldPatternSize1UpDown", FieldPatternSizeArr[FieldPatternSize1]).OnEvent("Change", dm_FieldPatternSize)
MainGui.Add("Text", "x254 yp+60 h16 w12 0x201 +Center +BackgroundTrans vFieldPatternSize2", FieldPatternSize2)
MainGui.Add("UpDown", "xp+14 yp h16 -16 Range1-5 Disabled vFieldPatternSize2UpDown", FieldPatternSizeArr[FieldPatternSize2]).OnEvent("Change", dm_FieldPatternSize)
MainGui.Add("Text", "x254 yp+60 h16 w12 0x201 +Center +BackgroundTrans vFieldPatternSize3", FieldPatternSize3)
MainGui.Add("UpDown", "xp+14 yp h16 -16 Range1-5 Disabled vFieldPatternSize3UpDown", FieldPatternSizeArr[FieldPatternSize3]).OnEvent("Change", dm_FieldPatternSize)

MainGui.Add("Text", "x294 y60 w28 h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-9 Disabled vFieldPatternReps1", FieldPatternReps1)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "xp yp+60 wp h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-9 Disabled vFieldPatternReps2", FieldPatternReps2)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "xp yp+60 wp h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-9 Disabled vFieldPatternReps3", FieldPatternReps3)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)

(GuiCtrl := MainGui.Add("CheckBox", "x129 y82 Disabled vFieldPatternShift1 Checked" FieldPatternShift1, "Gather w/Shift-Lock")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 Disabled vFieldPatternShift2 Checked" FieldPatternShift2, "Gather w/Shift-Lock")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 Disabled vFieldPatternShift3 Checked" FieldPatternShift3, "Gather w/Shift-Lock")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)

MainGui.Add("Text", "x132 y97", "Invert:")
MainGui.Add("Text", "xp yp+60", "Invert:")
MainGui.Add("Text", "xp yp+60", "Invert:")
(GuiCtrl := MainGui.Add("CheckBox", "x171 y97 Disabled vFieldPatternInvertFB1 Checked" FieldPatternInvertFB1, "F/B")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 Disabled vFieldPatternInvertFB2 Checked" FieldPatternInvertFB2, "F/B")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 Disabled vFieldPatternInvertFB3 Checked" FieldPatternInvertFB3, "F/B")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "x208 y97 Disabled vFieldPatternInvertLR1 Checked" FieldPatternInvertLR1, "L/R")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 Disabled vFieldPatternInvertLR2 Checked" FieldPatternInvertLR2, "L/R")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+60 Disabled vFieldPatternInvertLR3 Checked" FieldPatternInvertLR3, "L/R")).Section := "Gather", GuiCtrl.OnEvent("Click", dm_saveConfig)
SetLoadingProgress(22)

MainGui.Add("Text", "x251 y79 +BackgroundTrans +Center", "Rotate Camera:")
MainGui.Add("Text", "xp yp+60 +BackgroundTrans +Center", "Rotate Camera:")
MainGui.Add("Text", "xp yp+60 +BackgroundTrans +Center", "Rotate Camera:")
MainGui.Add("Text", "x258 y96 w31 +Center +BackgroundTrans vFieldRotateDirection1", FieldRotateDirection1)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 Disabled vFRD1Left", "<").OnEvent("Click", dm_FieldRotateDirection)
MainGui.Add("Button", "xp+42 yp w12 h16 Disabled vFRD1Right", ">").OnEvent("Click", dm_FieldRotateDirection)
MainGui.Add("Text", "x258 yp+61 w31 +Center +BackgroundTrans vFieldRotateDirection2", FieldRotateDirection2)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 Disabled vFRD2Left", "<").OnEvent("Click", dm_FieldRotateDirection)
MainGui.Add("Button", "xp+42 yp w12 h16 Disabled vFRD2Right", ">").OnEvent("Click", dm_FieldRotateDirection)
MainGui.Add("Text", "x258 yp+61 w31 +Center +BackgroundTrans vFieldRotateDirection3", FieldRotateDirection3)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 Disabled vFRD3Left", "<").OnEvent("Click", dm_FieldRotateDirection)
MainGui.Add("Button", "xp+42 yp w12 h16 Disabled vFRD3Right", ">").OnEvent("Click", dm_FieldRotateDirection)

MainGui.Add("Text", "x301 y95 w28 h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-4 Disabled vFieldRotateTimes1", FieldRotateTimes1)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "xp yp+60 wp h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-4 Disabled vFieldRotateTimes2", FieldRotateTimes2)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "xp yp+60 wp h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-4 Disabled vFieldRotateTimes3", FieldRotateTimes3)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)

(GuiCtrl := MainGui.Add("Edit", "x334 y58 w36 h20 limit4 number Disabled vFieldUntilMins1", ValidateInt(&FieldUntilMins1, 10))).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
(GuiCtrl := MainGui.Add("Edit", "xp yp+60 wp h20 limit4 number Disabled vFieldUntilMins2", ValidateInt(&FieldUntilMins2, 10))).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
(GuiCtrl := MainGui.Add("Edit", "xp yp+60 wp h20 limit4 number Disabled vFieldUntilMins3", ValidateInt(&FieldUntilMins3, 10))).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)

MainGui.Add("Text", "x375 y60 h16 w16 0x201 +Center +BackgroundTrans vFieldUntilPack1", FieldUntilPack1)
MainGui.Add("UpDown", "xp+18 yp h16 -16 Range1-20 Disabled vFieldUntilPack1UpDown", FieldUntilPack1//5).OnEvent("Change", dm_FieldUntilPack)
MainGui.Add("Text", "x375 yp+60 h16 w16 0x201 +Center +BackgroundTrans vFieldUntilPack2", FieldUntilPack2)
MainGui.Add("UpDown", "xp+18 yp h16 -16 Range1-20 Disabled vFieldUntilPack2UpDown", FieldUntilPack2//5).OnEvent("Change", dm_FieldUntilPack)
MainGui.Add("Text", "x375 yp+60 h16 w16 0x201 +Center +BackgroundTrans vFieldUntilPack3", FieldUntilPack3)
MainGui.Add("UpDown", "xp+18 yp h16 -16 Range1-20 Disabled vFieldUntilPack3UpDown", FieldUntilPack3//5).OnEvent("Change", dm_FieldUntilPack)
SetLoadingProgress(24)

MainGui.Add("Text", "x327 y79 w93 +BackgroundTrans +Center", "To Hive By:")
MainGui.Add("Text", "xp yp+60 wp +BackgroundTrans +Center", "To Hive By:")
MainGui.Add("Text", "xp yp+60 wp +BackgroundTrans +Center", "To Hive By:")
MainGui.Add("Text", "x356 y96 w33 +Center +BackgroundTrans vFieldReturnType1", FieldReturnType1)
MainGui.Add("Button", "xp-16 yp-1 w12 h16 Disabled vFRT1Left", "<").OnEvent("Click", dm_FieldReturnType)
MainGui.Add("Button", "xp+52 yp w12 h16 Disabled vFRT1Right", ">").OnEvent("Click", dm_FieldReturnType)
MainGui.Add("Text", "x356 yp+61 w33 +Center +BackgroundTrans vFieldReturnType2", FieldReturnType2)
MainGui.Add("Button", "xp-16 yp-1 w12 h16 Disabled vFRT2Left", "<").OnEvent("Click", dm_FieldReturnType)
MainGui.Add("Button", "xp+52 yp w12 h16 Disabled vFRT2Right", ">").OnEvent("Click", dm_FieldReturnType)
MainGui.Add("Text", "x356 yp+61 w33 +Center +BackgroundTrans vFieldReturnType3", FieldReturnType3)
MainGui.Add("Button", "xp-16 yp-1 w12 h16 Disabled vFRT3Left", "<").OnEvent("Click", dm_FieldReturnType)
MainGui.Add("Button", "xp+52 yp w12 h16 Disabled vFRT3Right", ">").OnEvent("Click", dm_FieldReturnType)

MainGui.Add("Text", "x427 y61 w60 +Center +BackgroundTrans vFieldSprinklerLoc1", FieldSprinklerLoc1)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 Disabled vFSL1Left", "<").OnEvent("Click", dm_FieldSprinklerLoc)
MainGui.Add("Button", "xp+71 yp w12 h16 Disabled vFSL1Right", ">").OnEvent("Click", dm_FieldSprinklerLoc)
MainGui.Add("Text", "x427 yp+61 w60 +Center +BackgroundTrans vFieldSprinklerLoc2", FieldSprinklerLoc2)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 Disabled vFSL2Left", "<").OnEvent("Click", dm_FieldSprinklerLoc)
MainGui.Add("Button", "xp+71 yp w12 h16 Disabled vFSL2Right", ">").OnEvent("Click", dm_FieldSprinklerLoc)
MainGui.Add("Text", "x427 yp+61 w60 +Center +BackgroundTrans vFieldSprinklerLoc3", FieldSprinklerLoc3)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 Disabled vFSL3Left", "<").OnEvent("Click", dm_FieldSprinklerLoc)
MainGui.Add("Button", "xp+71 yp w12 h16 Disabled vFSL3Right", ">").OnEvent("Click", dm_FieldSprinklerLoc)

MainGui.Add("Text", "x415 y79 w86 +BackgroundTrans +Center", "Distance:")
MainGui.Add("Text", "xp yp+60 wp +BackgroundTrans +Center", "Distance:")
MainGui.Add("Text", "xp yp+60 wp +BackgroundTrans +Center", "Distance:")
MainGui.Add("Text", "x440 y95 w32 h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-10 Disabled vFieldSprinklerDist1", FieldSprinklerDist1)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "xp yp+60 wp h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-10 Disabled vFieldSprinklerDist2", FieldSprinklerDist2)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "xp yp+60 wp h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-10 Disabled vFieldSprinklerDist3", FieldSprinklerDist3)).Section := "Gather", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.ui.OY += 28*MainGui.ui.S
SetLoadingProgress(26)

dm_AddAboutPage()
dm_AddAppearancePage()

; MISC TAB
; ------------------------
TabCtrl.UseTab("Misc")
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x5 y24 w160 h144", "Hive Tools")
MainGui.Add("GroupBox", "x5 y168 w160 h62", "Other Tools")
MainGui.Add("GroupBox", "x170 y24 w160 h62", "Calculators")
MainGui.Add("GroupBox", "x170 y106 w160 h62", "Roblox FPS Editor")
MainGui.Add("GroupBox", "x170 y168 w160 h62 vAutoClickerButton", "AutoClicker (" AutoClickerHotkey ")")
MainGui.Add("GroupBox", "x335 y24 w160 h84", "Macro Tools")
MainGui.Add("GroupBox", "x335 y108 w160 h60", "Discord Tools")
MainGui.Add("GroupBox", "x335 y168 w160 h62", "Game Detection")
MainGui.SetFont("s9 cDefault Norm", "Tahoma")
;hive tools
MainGui.Add("Button", "x10 y40 w150 h40 vBasicEggHatcherButton Disabled", "Gifted Basic Bee`nAuto-Hatcher").OnEvent("Click", dm_BasicEggHatcher)
MainGui.Add("Button", "x10 y82 w150 h40 vBitterberryFeederButton Disabled", "Bitterberry`nAuto-Feeder").OnEvent("Click", dm_BitterberryFeeder)
MainGui.Add("Button", "x10 y124 w150 h40 vAutoMutatorButton Disabled", "Auto-Jelly").OnEvent("Click", blc_mutations)
;other tools
MainGui.Add("Button", "x10 y184 w150 h42 vGenerateBeeListButton Disabled", "Export Hive Bee List`n(for Hive Builder)").OnEvent("Click", dm_GenerateBeeList)
;calculators
MainGui.Add("Button", "x175 y40 w150 h40 vBSSCalculatorsButton Disabled", "BSS Calculators`n(Google Sheets)").OnEvent("Click", dm_BSSCalculators)
;fps editor
MainGui.Add("Button", "x175 y122 w150 h40 vRobloxFPSButton Disabled", "Edit FPS").OnEvent("Click", robloxFPSGui)
;autoclicker
MainGui.Add("Button", "x175 y184 w150 h42 vAutoClickerGUI Disabled", "AutoClicker`nSettings").OnEvent("Click", dm_AutoClickerButton)
;macro tools
MainGui.Add("Button", "x340 y40 w150 h20 vHotkeyGUI Disabled", "Change Hotkeys").OnEvent("Click", dm_HotkeyGUI)
MainGui.Add("Button", "x340 y62 w150 h20 vDebugLogGUI Disabled", "Debug Options").OnEvent("Click", dm_DebugLogGUI)
MainGui.Add("Button", "x340 y84 w150 h20 vAutoStartManagerGUI Disabled", "Auto-Start Manager").OnEvent("Click", dm_AutoStartManager)
;discord tools
MainGui.Add("Button", "x340 y124 w150 h40 vNightAnnouncementGUI Disabled", "Night Detection`nAnnouncement").OnEvent("Click", dm_NightAnnouncementGUI)
;reporting
MainGui.Add("Button", "x340 y184 w150 h20 vDetectionCheckButton Disabled", "Check Game Detection").OnEvent("Click", dm_DetectionCheck)
MainGui.Add("Button", "x340 y206 w150 h20 vDiagnosticsFolderButton Disabled", "Open Reports Folder").OnEvent("Click", dm_OpenDiagnostics)
MainGui.SetFont("s8 cDefault Norm", "Tahoma")

; STATUS TAB
; ------------------------
TabCtrl.UseTab("Status")
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x5 y23 w240 h122", "Status Log")
MainGui.Add("GroupBox", "x5 y150 w240 h83", "Queue")
MainGui.Add("GroupBox", "x250 y23 w245 h160", "Stats")
MainGui.Add("GroupBox", "x250 y185 w245 h48", "Discord Integration")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")

MainGui.Add("CheckBox", "x85 y23 Disabled vStatusLogReverse Checked" StatusLogReverse, "Reverse Order").OnEvent("Click", dm_StatusLogReverseCheck)
MainGui.Add("Text", "x10 y37 w230 r8 +BackgroundTrans -Wrap vstatuslog")
(GuiCtrl := MainGui.Add("CheckBox", "x125 y150 Disabled vQueueDiscord Checked" QueueDiscord, "Send to Discord")).Section := "Status", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Text", "x10 y165 w230 r5 +BackgroundTrans -Wrap vqueue", "Shows the next 5 tasks while the macro runs.")

MainGui.SetFont("w700")
MainGui.Add("Text", "x255 y40", "Total")
MainGui.Add("Text", "x375 y40", "Session")

MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Text", "x255 y55 w119 h120 -Wrap vTotalStats")
MainGui.Add("Text", "x375 y55 w119 h120 -Wrap vSessionStats")
MainGui.Add("Button", "x290 y39 w50 h15 vResetTotalStats Disabled", "Reset").OnEvent("Click", dm_ResetTotalStats)
(GuiCtrl := MainGui.Add("CheckBox", "x362 y185 Disabled vDiscordHideSmall Checked" DiscordHideSmall, "Hide small messages")).Section := "Status", GuiCtrl.OnEvent("Click", dm_HideSmall)
MainGui.Add("Button", "x265 y202 w215 h24 vWebhookGUI Disabled", "Change Discord Settings").OnEvent("Click", dm_WebhookGUI)
dm_setStats()
SetLoadingProgress(28)

; SETTINGS TAB
; ------------------------
TabCtrl.UseTab("Settings")
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x5 y25 w160 h65", "Gui")
MainGui.Add("GroupBox", "x5 y95 w160 h65", "Hive")
MainGui.Add("GroupBox", "x5 y165 w160 h70", "Reset")
MainGui.Add("GroupBox", "x170 y25 w160 h35", "Input")
MainGui.Add("GroupBox", "x170 y65 w160 h170", "Reconnect")
MainGui.Add("GroupBox", "x335 y25 w160 h165", "Character")
MainGui.Add("GroupBox", "x335 y190 w160 h45", "Transfer Settings")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")

;gui settings
MainGui.Add("CheckBox", "x10 y73 Disabled vAlwaysOnTop Checked" AlwaysOnTop, "Always On Top").OnEvent("Click", dm_AlwaysOnTop)
MainGui.Add("Button", "x10 y40 w150 h15", "Colours and background").OnEvent("Click", (*) => dm_ShowPage("Appearance"))
MainGui.Add("Text", "x10 y57 w100 +BackgroundTrans", "GUI Transparency:")
MainGui.Add("Text", "x104 y57 w20 +Center +BackgroundTrans vGuiTransparency", GuiTransparency)
MainGui.Add("UpDown", "xp+22 yp-1 h16 -16 Range0-14 vGuiTransparencyUpDown Disabled", GuiTransparency//5).OnEvent("Change", dm_guiTransparencySet)
SetLoadingProgress(29)

;hive settings
MainGui.Add("Text", "x10 y110 w60 +BackgroundTrans", "Hive Slot:")
MainGui.SetFont("s6")
MainGui.Add("Text", "x61 y112 w60 +BackgroundTrans", "(6-5-4-3-2-1)")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Text", "x110 y109 w34 h16 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-6 vHiveSlot Disabled", HiveSlot)).Section := "Settings", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "x10 y125 w110 +BackgroundTrans", "My Hive Has:")
MainGui.Add("Edit", "x75 y124 w18 h16 Limit2 number vHiveBees Disabled", ValidateInt(&HiveBees, 50)).OnEvent("Change", dm_HiveBees)
MainGui.Add("Text", "x98 y125 w110 +BackgroundTrans", "Bees")
MainGui.Add("Button", "x150 y124 w10 h15 vHiveBeesHelp Disabled", "?").OnEvent("Click", dm_HiveBeesHelp)
MainGui.Add("Text", "x9 y142 w110 +BackgroundTrans", "Claim Method: ")
MainGui.Add("Text", "x92 yp w48 vClaimMethod +Center +BackgroundTrans", ClaimMethod)
MainGui.Add("Button", "x80 yp w12 h15 vCMLeft Disabled", "<").OnEvent("Click", dm_ClaimMethod)
MainGui.Add("Button", "x139 yp w12 h15 vCMRight Disabled", ">").OnEvent("Click", dm_ClaimMethod)
MainGui.Add("Button", "x150 yp w10 h15 vClaimMethodHelp Disabled", "?").OnEvent("Click", dm_ClaimMethodHelp)

;reset settings
MainGui.Add("Button", "x20 y183 w130 h22 vResetFieldDefaultsButton Disabled", "Reset Field Defaults").OnEvent("Click", dm_ResetFieldDefaultGUI)
MainGui.Add("Button", "x20 y207 w130 h22 vResetAllButton Disabled", "Reset All Settings").OnEvent("Click", dm_ResetConfig)

;input settings
MainGui.Add("Text", "x178 y41 w100 +BackgroundTrans", "Add Key Delay (ms):")
MainGui.Add("Text", "x278 y39 w47 h18 0x201")
MainGui.Add("UpDown", "Range0-9999 vKeyDelay Disabled", KeyDelay).OnEvent("Change", dm_saveKeyDelay)

;reconnect settings
MainGui.Add("Button", "x248 y64 w40 h16 vTestReconnectButton Disabled", "Test").OnEvent("Click", dm_testReconnect)
MainGui.Add("Text", "x178 y82 +BackgroundTrans", "Private Server Link:")
MainGui.Add("Edit", "x176 yp+13 w148 h16 vPrivServer Disabled", PrivServer).OnEvent("Change", dm_ServerLink)
MainGui.Add("Text", "x178 yp+21 +BackgroundTrans", "Join Method:")
MainGui.Add("Text", "x254 yp w48 vReconnectMethod +Center +BackgroundTrans", ReconnectMethod)
MainGui.Add("Button", "xp-12 yp-1 w12 h15 vRMLeft Disabled", "<").OnEvent("Click", dm_ReconnectMethod)
MainGui.Add("Button", "xp+59 yp w12 h15 vRMRight Disabled", ">").OnEvent("Click", dm_ReconnectMethod)
MainGui.Add("Button", "x315 yp w10 h15 vReconnectMethodHelp Disabled", "?").OnEvent("Click", dm_ReconnectMethodHelp)
MainGui.Add("Text", "x178 yp+18 +BackgroundTrans", "Daily Reconnect (optional):")
MainGui.Add("Text", "x178 yp+17 +BackgroundTrans", "Reconnect every")
MainGui.Add("Edit", "x264 yp-2 w18 h15 Number Limit2 vReconnectInterval Disabled", ValidateInt(&ReconnectInterval, "")).OnEvent("Change", dm_setReconnectInterval)
MainGui.Add("Text", "x287 yp+1 +BackgroundTrans", "hours")
MainGui.Add("Text", "x196 yp+18 +BackgroundTrans", "starting at")
MainGui.Add("Edit", "x250 yp w18 h15 Number Limit2 vReconnectHour Disabled", IsInteger(ReconnectHour) ? SubStr("0" ReconnectHour, -2) : "").OnEvent("Change", dm_setReconnectHour)
MainGui.Add("Edit", "x275 yp w18 h15 Number Limit2 vReconnectMin Disabled", IsInteger(ReconnectMin) ? SubStr("0" ReconnectMin, -2) : "").OnEvent("Change", dm_setReconnectMin)
MainGui.SetFont("w1000 s11")
MainGui.Add("Text", "x269 yp-2 +BackgroundTrans", ":")
MainGui.SetFont("s6 w700")
MainGui.Add("Text", "x295 yp+5 +BackgroundTrans", "UTC")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Button", "x315 yp-2 w10 h15 vReconnectTimeHelp Disabled", "?").OnEvent("Click", dm_ReconnectTimeHelp)
(GuiCtrl := MainGui.Add("CheckBox", "x176 yp+17 w132 h15 vPublicFallback Disabled Checked" PublicFallback, "Fallback to Public Server")).Section := "Settings", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Button", "x315 yp w10 h15 vPublicFallbackHelp Disabled", "?").OnEvent("Click", dm_PublicFallbackHelp)
MainGui.Add("Text", "x178 yp+16 w82 h15 +BackgroundTrans", "Detected Roblox:")
MainGui.Add("Text", "x262 yp w52 h15 vDetectedApplicationText +BackgroundTrans", StrReplace(dm_DetectRobloxType(), " (Web)"))
MainGui.Add("Button", "x315 yp w10 h15 vDetectedApplicationHelp Disabled", "?").OnEvent("Click", dm_DetectedApplicationHelp)
(GuiCtrl := MainGui.Add("CheckBox", "x176 yp+16 w136 h15 vFixRobloxSettings Disabled Checked" FixRobloxSettings, "Correct its settings")).Section := "Settings", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Button", "x315 yp w10 h15 vFixRobloxHelp Disabled", "?").OnEvent("Click", dm_FixRobloxHelp)
dm_UpdateDetectedApplication()

;character settings
MainGui.Add("Text", "x345 y40 w110 +BackgroundTrans", "Movement Speed:")
MainGui.SetFont("s6")
MainGui.Add("Text", "x345 y55 w80 +right +BackgroundTrans", "(WITHOUT HASTE)")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Edit", "x438 y43 w43 r1 limit5 vMoveSpeedNum Disabled", MoveSpeedNum).OnEvent("Change", dm_moveSpeed)
(GuiCtrl := MainGui.Add("CheckBox", "x345 y68 w125 h15 vNewWalk Disabled Checked" NewWalk, "MoveSpeed Correction")).Section := "Settings", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Button", "x475 y68 w10 h15 vNewWalkHelp Disabled", "?").OnEvent("Click", dm_NewWalkHelp)
MainGui.Add("Text", "x338 y90 w85 +Center +BackgroundTrans", "Move Method:")
MainGui.Add("Text", "x434 yp w48 vMoveMethod +Center +BackgroundTrans", MoveMethod)
MainGui.Add("Button", "x422 y89 w12 h16 vMMLeft Disabled", "<").OnEvent("Click", dm_MoveMethod)
MainGui.Add("Button", "x480 y89 w12 h16 vMMRight Disabled", ">").OnEvent("Click", dm_MoveMethod)
MainGui.Add("Text", "x338 y111 w85 +Center +BackgroundTrans", "Sprinkler Type:")
MainGui.Add("Text", "x434 yp w48 vSprinklerType +Center +BackgroundTrans", SprinklerType)
MainGui.Add("Button", "x422 y110 w12 h16 vSTLeft Disabled", "<").OnEvent("Click", dm_SprinklerType)
MainGui.Add("Button", "x480 y110 w12 h16 vSTRight Disabled", ">").OnEvent("Click", dm_SprinklerType)
MainGui.Add("Text", "x338 y132 w85 +Center +BackgroundTrans", "Convert Balloon:")
MainGui.Add("Text", "x434 yp w48 vConvertBalloon +Center +BackgroundTrans", ConvertBalloon)
MainGui.Add("Button", "x422 y131 w12 h16 vCBLeft Disabled", "<").OnEvent("Click", dm_ConvertBalloon)
MainGui.Add("Button", "x480 y131 w12 h16 vCBRight Disabled", ">").OnEvent("Click", dm_ConvertBalloon)
MainGui.Add("Text", "x370 y147 w110 +BackgroundTrans cAccent", "\____\___")
(GuiCtrl := MainGui.Add("Edit", "x422 y150 w30 h18 number Limit3 vConvertMins Disabled", ValidateInt(&ConvertMins, 30))).Section := "Settings", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "x456 y152", "Mins")
(GuiCtrl := MainGui.Add("CheckBox", "x345 y171 vDisableToolUse Disabled Checked" DisableToolUse, "Disable Tool Use")).Section := "Settings", GuiCtrl.OnEvent("Click", dm_saveConfig)

;copy settings
MainGui.Add("Button", "x345 y199 w140 h16 vImportButton Disabled", "Copy Old Settings").OnEvent("Click", dm_ImportButton)
MainGui.Add("Button", "x345 y218 w140 h16 vExportButton Disabled", "Export Settings").OnEvent("Click", dm_ExportButton)
SetLoadingProgress(30)

;COLLECT/Kill TAB
;------------------------
TabCtrl.UseTab("Collect/Kill")
;sub-tabs
MainGui.Add("Button", "x4 y21 w246 h18 vCollectSubTab Disabled", "Collect").OnEvent("Click", dm_CollectKillButton)
MainGui.Add("Button", "x250 y21 w246 h18 vKillSubTab", "Kill").OnEvent("Click", dm_CollectKillButton)
MainGui["CollectSubTab"].UiLook := MainGui["KillSubTab"].UiLook := "segment"
;collect
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x5 y42 w125 h124 vCollectGroupBox", "Collect")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
(GuiCtrl := MainGui.Add("CheckBox", "x10 y57 vClockCheck Disabled Checked" ClockCheck, "Clock (tickets)")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "x10 yp+18 w50 vMondoBuffCheck Disabled Checked" MondoBuffCheck, "Mondo")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
MondoActionList := ["Buff", "Kill"], PMondoGuid && MondoActionList.Push("Tag", "Guid"), MondoActionList.Default := "", MondoActionList.Length := 4
MainGui.Add("Text", "x75 yp w40 vMondoAction +Center +BackgroundTrans", MondoAction)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vMALeft Disabled", "<").OnEvent("Click", dm_MondoAction)
MainGui.Add("Button", "xp+51 yp w12 h16 vMARight Disabled", ">").OnEvent("Click", dm_MondoAction)
MainGui.Add("Text", "x14 yp+15 w110 vMondoPointText +BackgroundTrans cAccent Section Hidden" (MondoAction != "Buff" && MondoAction != "Kill"), "\__")
(GuiCtrl := MainGui.Add("Edit", "xs+20 ys+3 w30 h18 number Limit3 vMondoSecs Disabled Hidden" (MondoAction != "Buff"), ValidateInt(&MondoSecs, 120))).Section := "Collect", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "x+4 yp+2 vMondoSecsText Hidden" (MondoAction != "Buff"), "Secs")
MainGui.Add("Text", "xs+18 ys+4 vMondoLootText Hidden" (MondoAction != "Kill"), "Loot:")
MainGui.Add("Text", "x+13 yp w45 vMondoLootDirection +Center +BackgroundTrans Hidden" (MondoAction != "Kill"), MondoLootDirection)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vMLDLeft Disabled Hidden" (MondoAction != "Kill"), "<").OnEvent("Click", dm_MondoLootDirection)
MainGui.Add("Button", "xp+56 yp w12 h16 vMLDRight Disabled Hidden" (MondoAction != "Kill"), ">").OnEvent("Click", dm_MondoLootDirection)
(GuiCtrl := MainGui.Add("CheckBox", "x10 y112 w35 vAntPassCheck Disabled Checked" AntPassCheck, "Ant")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Text", "x60 yp w55 vAntPassAction +Center +BackgroundTrans", AntPassAction)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vAPALeft Disabled", "<").OnEvent("Click", dm_AntPassAction)
MainGui.Add("Button", "xp+66 yp w12 h16 vAPARight Disabled", ">").OnEvent("Click", dm_AntPassAction)
MainGui.Add("Text", "x14 yp+15 vAntPassPointText +BackgroundTrans cAccent", "\__")
MainGui.Add("CheckBox", "x+4 yp+5 vAntPassBuyCheck Disabled Checked" AntPassBuyCheck, "Use Tickets").OnEvent("Click", dm_AntPassBuyCheck)
(GuiCtrl := MainGui.Add("CheckBox", "x10 yp+17 vHoneystormCheck Disabled Checked" HoneystormCheck, "Honeystorm")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
;memory match
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x5 y168 w125 h68 vMemoryMatchGroupBox", "Memory Match")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
(GuiCtrl := MainGui.Add("CheckBox", "x10 yp+15 w58 vNormalMemoryMatchCheck Disabled Checked" NormalMemoryMatchCheck, "Normal")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("CheckBox", "xp yp+18 wp vNightMemoryMatchCheck Disabled Checked" NightMemoryMatchCheck, "Night").OnEvent("Click", dm_NightMemoryMatchCheck)
(GuiCtrl := MainGui.Add("CheckBox", "xp+58 yp-18 wp vMegaMemoryMatchCheck Disabled Checked" MegaMemoryMatchCheck, "Mega")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 wp vExtremeMemoryMatchCheck Disabled Checked" ExtremeMemoryMatchCheck, "Extreme")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Button", "x43 yp+16 w49 h16 vMemoryMatchOptions Disabled", "Options").OnEvent("Click", dm_MemoryMatchOptions)
;dispensers
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x135 y42 w165 h105 vDispensersGroupBox", "Dispensers")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
(GuiCtrl := MainGui.Add("CheckBox", "x140 y57 vHoneyDisCheck Disabled Checked" HoneyDisCheck, "Honey")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vTreatDisCheck Disabled Checked" TreatDisCheck, "Treat")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vBlueberryDisCheck Disabled Checked" BlueberryDisCheck, "Blueberry")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vStrawberryDisCheck Disabled Checked" StrawberryDisCheck, "Strawberry")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vCoconutDisCheck Disabled Checked" CoconutDisCheck, "Coconut")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp+85 y57 vRoyalJellyDisCheck Disabled Checked" RoyalJellyDisCheck, "Royal Jelly")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vGlueDisCheck Disabled Checked" GlueDisCheck, "Glue")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vRoboPassCheck Disabled Checked" RoboPassCheck, "Robo Pass")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
;beesmas
beesmasActive := 0
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x135 y149 w360 h87 vBeesmasGroupBox", "Beesmas (Inactive)")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
hBM := Gdip_CreateHBITMAPFromBitmap(bitmaps["warninggui"])
MainGui.Add("Picture", "+BackgroundTrans x261 yp w14 h14 vBeesmasFailImage", "HBITMAP:*" hBM).OnEvent("Click", BeesmasActiveFail)
DllCall("DeleteObject", "ptr", hBM)
(GuiCtrl := MainGui.Add("CheckBox", "x350 yp+1 vBeesmasGatherInterruptCheck Disabled", "Allow Gather Interrupt")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "x140 yp+14 Section vStockingsCheck Disabled", "Stockings")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vWreathCheck Disabled", "Honey Wreath")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vFeastCheck Disabled", "Feast")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vRBPDelevelCheck Disabled", "Robo Party De-level")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp+120 ys vGingerbreadCheck Disabled", "Gingerbread")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vSnowMachineCheck Disabled", "Snow Machine")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vCandlesCheck Disabled", "Candles")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vWinterMemoryMatchCheck Disabled", "Winter Memory Match")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp+130 ys+6 vSamovarCheck Disabled", "Samovar")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vLidArtCheck Disabled", "Lid Art")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vGummyBeaconCheck Disabled", "Gummy Beacon")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
dm_BeesmasAsk()
SetTimer dm_BeesmasAsk, 21600000 ; Beesmas can begin or end while the macro runs
;Blender
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x305 y42 w190 h105 vBlenderGroupBox", "Blender")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
loop 3 {
	xCoords := 256 + (62 * A_index)
	MainGui.Add("Button", "x" xCoords " y124 w40 h15 vBlenderAdd" A_index " Disabled", (BlenderItem%A_index% = "None") ? "Add" : "Clear").OnEvent("Click", dm_setBlenderData)
	MainGui.Add("Picture", "x" xCoords " y78 h40 w40 vBlenderItem" A_index "Picture +BackgroundTrans +0xE"
		, (BlenderItem%A_index% = "None") ? "" : hBitmapsSB[BlenderItem%A_index%] ? ("HBITMAP:*" hBitmapsSB[BlenderItem%A_index%]) : "")
	MainGui.Add("Text", "x" (247 + (62 * A_index)) " y58 w60 +Center vBlenderData" A_index, "(" BlenderAmount%A_Index% ") [" ((BlenderIndex%A_index% = "Infinite") ? "∞" : BlenderIndex%A_index%) "]")
}
BlenderAdd := 0 ;setup BlenderAdd for later use in the GUI

MainGui.Add("Text", "x431 y125 w41 h16 +Center +0x200 vBlenderAmountNum Hidden")
MainGui.Add("UpDown", "vBlenderAmount Range1-999 Hidden", 1)
MainGui.Add("Text", "x435 y106 vBlenderAmountText Hidden", "Amount")
MainGui.Add("Text", "x435 y50 h13 vBlenderRepeatText Hidden", "Repeat")
MainGui.SetFont("w700 underline")
MainGui.Add("Text", "x332 y58 w80 vblendertitle1 Hidden", "Add Item")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Text", "x307 y74 w103 h1 vblenderline1 Hidden 0x7")
MainGui.Add("Text", "x409 y49 w1 h97 vblenderline2 Hidden 0x7")
MainGui.Add("Text", "x410 y64 w83 h1 vblenderline3 Hidden 0x7")
MainGui.Add("Text", "x410 y121 w83 h1 vblenderline4 Hidden 0x7")
MainGui.Add("Text", "x431 y86 w41 h16 +Center +0x200 vBlenderIndexNum Hidden")
MainGui.Add("UpDown", "vBlenderIndex Range1-999 Hidden", 1)
MainGui.Add("CheckBox", "x427 y69 w60 vBlenderIndexOption Hidden", "Infinite").OnEvent("Click", dm_BlenderIndexOption)
MainGui.Add("Picture", "x336 y80 w40 h40 vBlenderItem Hidden +0xE")
MainGui.SetFont("s8 cDefault Bold", "Tahoma")
MainGui.Add("Button", "x312 y95 w18 h18 vBlenderLeft Hidden", "<").OnEvent("Click", ba_AddBlenderItemButton)
MainGui.Add("Button", "x385 y95 w18 h18 vBlenderRight Hidden", ">").OnEvent("Click", ba_AddBlenderItemButton)
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Button", "x318 y125 w80 h16 +Center vBlenderAddSlot Hidden").OnEvent("Click", ba_AddBlenderItem)

;KILL
;bugrun
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x10 y42 w134 h188 vBugRunGroupBox Hidden", "Bug Run")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("CheckBox", "x76 y43 vBugRunCheck Disabled Hidden", "Select All").OnEvent("Click", dm_BugRunCheck)
MainGui.Add("Text", "x16 y62 +BackgroundTrans Hidden vTextMonsterRespawnPercent", "–       %")
MainGui.Add("Text", "x52 y55 w80 +BackgroundTrans +Center vTextMonsterRespawn Hidden", "Monster Respawn Time")
MainGui.Add("Edit", "x22 y61 w15 h16 Limit2 number vMonsterRespawnTime Disabled Hidden", ValidateNumber(&MonsterRespawnTime)).OnEvent("Change", dm_MonsterRespawnTime)
MainGui.Add("Button", "x128 y63 w12 h14 vMonsterRespawnTimeHelp Disabled Hidden", "?").OnEvent("Click", dm_MonsterRespawnTimeHelp)
GuiCtrl := MainGui.Add("CheckBox", "x16 y82 w125 h15 vBugrunInterruptCheck Disabled Hidden Checked" BugrunInterruptCheck, "Allow Gather Interrupt")
GuiCtrl.Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)

MainGui.Add("Text", "x16 y100 +BackgroundTrans Hidden vTextLoot", "Loot")
MainGui.Add("Text", "x49 y100 +BackgroundTrans Hidden vTextKill", "Kill")
MainGui.Add("Text", "x15 y114 w114 h1 0x7 Hidden vTextLineBugRun1")
MainGui.Add("Text", "x40 y100 w1 h124 0x7 Hidden vTextLineBugRun2")
(GuiCtrl := MainGui.Add("CheckBox", "x20 y120 w13 h13 vBugrunLadybugsLoot Disabled Hidden Checked" BugrunLadybugsLoot)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 w13 h13 vBugrunRhinoBeetlesLoot Disabled Hidden Checked" BugrunRhinoBeetlesLoot)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 w13 h13 vBugrunSpiderLoot Disabled Hidden Checked" BugrunSpiderLoot)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 w13 h13 vBugrunMantisLoot Disabled Hidden Checked" BugrunMantisLoot)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 w13 h13 vBugrunScorpionsLoot Disabled Hidden Checked" BugrunScorpionsLoot)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 w13 h13 vBugrunWerewolfLoot Disabled Hidden Checked" BugrunWerewolfLoot)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "x48 y120 vBugrunLadybugsCheck Disabled Hidden Checked" BugrunLadybugsCheck, "Ladybugs")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vBugrunRhinoBeetlesCheck Disabled Hidden Checked" BugrunRhinoBeetlesCheck, "Rhino Beetles")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vBugrunSpiderCheck Disabled Hidden Checked" BugrunSpiderCheck, "Spider")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vBugrunMantisCheck Disabled Hidden Checked" BugrunMantisCheck, "Mantis")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vBugrunScorpionsCheck Disabled Hidden Checked" BugrunScorpionsCheck, "Scorpions")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+18 vBugrunWerewolfCheck Disabled Hidden Checked" BugrunWerewolfCheck, "Werewolf")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)

;stingers
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x149 y42 w341 h60 vStingersGroupBox Hidden", "Stingers")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("CheckBox", "x217 y43 vStingerCheck Disabled Hidden Checked" StingerCheck, "Kill Vicious Bee").OnEvent("Click", dm_saveStingers)
(GuiCtrl := MainGui.Add("CheckBox", "x315 y43 vStingerDailyBonusCheck Disabled Hidden Checked" StingerDailyBonusCheck, "Only Daily Bonus")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Text", "x168 y69 +BackgroundTrans Hidden vTextFields", "Fields:")
(GuiCtrl := MainGui.Add("CheckBox", "x220 y62 vStingerCloverCheck Disabled Hidden Checked" StingerCloverCheck, "Clover")).Section := "Collect", GuiCtrl.OnEvent("Click", (ctrl, info) => lowBees("Clover", ctrl, info))
(GuiCtrl := MainGui.Add("CheckBox", "x220 y80 vStingerSpiderCheck Disabled Hidden Checked" StingerSpiderCheck, "Spider")).Section := "Collect", GuiCtrl.OnEvent("Click", (ctrl, info) => lowBees("Spider", ctrl, info))
(GuiCtrl := MainGui.Add("CheckBox", "x305 y62 vStingerCactusCheck Disabled Hidden Checked" StingerCactusCheck, "Cactus")).Section := "Collect", GuiCtrl.OnEvent("Click", (ctrl, info) => lowBees("Cactus", ctrl, info))
(GuiCtrl := MainGui.Add("CheckBox", "x305 y80 vStingerRoseCheck Disabled Hidden Checked" StingerRoseCheck, "Rose")).Section := "Collect", GuiCtrl.OnEvent("Click", (ctrl, info) => lowBees("Rose", ctrl, info))
(GuiCtrl := MainGui.Add("CheckBox", "x390 y62 vStingerMountainTopCheck Disabled Hidden Checked" StingerMountainTopCheck, "Mountain Top")).Section := "Collect", GuiCtrl.OnEvent("Click", (ctrl, info) => lowBees("Mountain Top", ctrl, info))
(GuiCtrl := MainGui.Add("CheckBox", "x390 y80 vStingerPepperCheck Disabled Hidden Checked" StingerPepperCheck, "Pepper")).Section := "Collect", GuiCtrl.OnEvent("Click", (ctrl, info) => lowBees("Pepper", ctrl, info))
lowBees(fieldName, ctrl, info) {
	static beeAmount := Map("Clover", 0, "Spider", 5, "Cactus", 15, "Rose", 15, "Mountain Top", 25, "Pepper", 35)
	if (HiveBees >= beeAmount[fieldName] || !ctrl.Value) {
		dm_saveConfig(ctrl, info)
		return
	}

    result := MsgBox("Are you sure you want to enable " fieldName "?`nYou currently have " HiveBees " bees, but this field requires at least " beeAmount[fieldName] " bees.`n`nPress 'Yes' to enable anyway, or 'No' to keep it disabled.", "Low Bee Warning", 0x40044)
    if (result != "Yes") {
        ctrl.Value := 0  ; Revert change if user cancels
        return
    }

    dm_saveConfig(ctrl, info)
}

;bosses
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x149 y104 w341 h126 vBossesGroupBox Hidden", "Bosses")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Button", "x209 y104 w12 h14 vBossConfigHelp Disabled Hidden", "?").OnEvent("Click", dm_BossConfigHelp)
(GuiCtrl := MainGui.Add("CheckBox", "x152 y123 vKingBeetleCheck Disabled Hidden Checked" KingBeetleCheck, "King Beetle")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+21 vTunnelBearCheck Disabled Hidden Checked" TunnelBearCheck, "Tunnel Bear")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y186 vStumpSnailCheck Disabled Hidden Checked" StumpSnailCheck, "Stump Snail")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+21 vCommandoCheck Disabled Hidden Checked" CommandoCheck, "Commando")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "x270 y123 w13 h13 vKingBeetleBabyCheck Disabled Hidden Checked" KingBeetleBabyCheck)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+21 w13 h13 vTunnelBearBabyCheck Disabled Hidden Checked" TunnelBearBabyCheck)).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
hBM := Gdip_CreateHBITMAPFromBitmap(bitmaps["babylovegui"])
MainGui.Add("Picture", "+BackgroundTrans vBabyLovePicture1 x286 y120 w18 h18 Hidden", "HBITMAP:*" hBM)
MainGui.Add("Picture", "+BackgroundTrans vBabyLovePicture2 xp yp+21 w18 h18 Hidden", "HBITMAP:*" hBM)
DllCall("DeleteObject", "ptr", hBM)
Gdip_DisposeImage(bitmaps["babylovegui"])
MainGui.Add("CheckBox", "x370 y123 w13 h13 vKingBeetleAmuletMode Disabled Hidden Checked" KingBeetleAmuletMode).OnEvent("Click", dm_saveAmulet)
MainGui.Add("CheckBox", "x229 y186 w13 h13 vShellAmuletMode Disabled Hidden Checked" ShellAmuletMode).OnEvent("Click", dm_saveAmulet)
hBM := Gdip_CreateHBITMAPFromBitmap(bitmaps["kingbeetleamu"])
MainGui.Add("Picture", "+BackgroundTrans vKingBeetleAmuPicture x386 y119 w20 h20 Hidden", "HBITMAP:*" hBM)
DllCall("DeleteObject", "ptr", hBM)
Gdip_DisposeImage(bitmaps["kingbeetleamu"])
MainGui.Add("Text", "x226 y180 w261 h1 0x7 Hidden vTextLineBosses1")
MainGui.Add("Text", "x322 yp-10 w1 h57 0x7 Hidden vTextLineBosses2")
MainGui.Add("Text", "x446 yp w1 h57 0x7 Hidden vTextLineBosses3")
MainGui.Add("Text", "x255.5 yp-3 w37 h13 Hidden vTextBosses1", "Options")
MainGui.Add("Text", "x369 yp w30 h13 Hidden vTextBosses2", "Health")
MainGui.Add("Text", "x456 yp w22 h13 Hidden vTextBosses3", "Time")
hBM := Gdip_CreateHBITMAPFromBitmap(bitmaps["supremeshellamu"])
MainGui.Add("Picture", "+BackgroundTrans vShellAmuPicture x245 y182 w20 h20 Hidden", "HBITMAP:*" hBM)
DllCall("DeleteObject", "ptr", hBM)
Gdip_DisposeImage(bitmaps["supremeshellamu"])
MainGui.Add("Text", "x410 y123 w56 vKingBeetleAmuletModeText Hidden", (KingBeetleAmuletMode = 1) ? " Keep Old" : "Do Nothing")
MainGui.Add("Text", "x269 y186 w53 vShellAmuletModeText Hidden", (ShellAmuletMode = 1) ? " Keep Old" : "Do Nothing")
MainGui.Add("Text", "x242 y207 h16 vChickLevelTextLabel Hidden", "Level:")
MainGui.Add("Text", "x272 yp-1 w34 h16 0x200 vChickLevelText +Center Hidden", "?")
MainGui.Add("UpDown", "w10 h16 vChickLevel Range3-25 Disabled Hidden", ChickLevel).OnEvent("Change", dm_setChickHealth)
MainGui.Add("Text", "x325 y186 vSnailHPText Hidden", "HP:")
MainGui.Add("Text", "xp yp+21 vChickHPText Hidden", "HP:")
MainGui.Add("Edit", "x343 y184 w60 h18 Number Limit8 vSnailHealthEdit Disabled Hidden", Round(30000000*ValidateNumber(&InputSnailHealth)/100)).OnEvent("Change", dm_setSnailHealth)
MainGui.Add("Edit", "xp yp+21 w60 h18 Number Limit8 vChickHealthEdit Disabled Hidden", Round(CommandoChickHealth[ValidateInt(&ChickLevel, 7)]*ValidateNumber(&InputChickHealth)/100)).OnEvent("Change", dm_setChickHealth)
MainGui.SetFont("s7")
MainGui.Add("Text", "x405 y188 w40 vSnailHealthText Hidden c" Format("0x{1:02x}{2:02x}{3:02x}", Round(Min(3*(100-InputSnailHealth), 150)), Round(Min(3*InputSnailHealth, 150)), 0), InputSnailHealth "%")
MainGui.Add("Text", "xp yp+21 w40 vChickHealthText Hidden c" Format("0x{1:02x}{2:02x}{3:02x}", Round(Min(3*(100-InputChickHealth), 150)), Round(Min(3*InputChickHealth, 150)), 0), InputChickHealth "%")
MainGui.SetFont("s8")
MainGui.Add("Text", "x448 y186 w22 vSnailTimeText +Center Hidden", (SnailTime = "Kill") ? SnailTime : SnailTime "m")
MainGui.Add("UpDown", "xp+22 yp-1 w10 h16 -16 Range1-4 vSnailTimeUpDown Disabled Hidden", (SnailTime = "Kill") ? 4 : SnailTime//5).OnEvent("Change", dm_SnailTime)
MainGui.Add("Text", "x448 y207 w22 vChickTimeText +Center Hidden", (ChickTime = "Kill") ? ChickTime : ChickTime "m")
MainGui.Add("UpDown", "xp+22 yp-1 w10 h16 -16 Range1-4 vChickTimeUpDown Disabled Hidden", (ChickTime = "Kill") ? 4 : ChickTime//5).OnEvent("Change", dm_ChickTime)
SetLoadingProgress(31)

;BOOST TAB
;------------------------
TabCtrl.UseTab("Boost")

;boosters
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x10 y25 w285 h72", "Field Boost")
MainGui.Add("GroupBox", "x10 y97 w285 h138", "Hotbar Slots")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")

;field booster
MainGui.Add("Text", "x15 y40 +BackgroundTrans Section", "1:")
MainGui.Add("Text", "x+14 yp w50 vFieldBooster1 +Center +BackgroundTrans", FieldBooster1)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vFB1Left Disabled", "<").OnEvent("Click", dm_FieldBooster)
MainGui.Add("Button", "xp+61 yp w12 h16 vFB1Right Disabled", ">").OnEvent("Click", dm_FieldBooster)
MainGui.Add("Text", "xs ys+18 +BackgroundTrans", "2:")
MainGui.Add("Text", "x+14 yp w50 vFieldBooster2 +Center +BackgroundTrans", FieldBooster2)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vFB2Left Disabled", "<").OnEvent("Click", dm_FieldBooster)
MainGui.Add("Button", "xp+61 yp w12 h16 vFB2Right Disabled", ">").OnEvent("Click", dm_FieldBooster)
MainGui.Add("Text", "xs ys+36 +BackgroundTrans", "3:")
MainGui.Add("Text", "x+14 yp w50 vFieldBooster3 +Center +BackgroundTrans", FieldBooster3)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vFB3Left Disabled", "<").OnEvent("Click", dm_FieldBooster)
MainGui.Add("Button", "xp+61 yp w12 h16 vFB3Right Disabled", ">").OnEvent("Click", dm_FieldBooster)
MainGui.Add("Text", "x120 y35 left +BackgroundTrans", "Separate By:")
MainGui.Add("Text", "xp+3 y+1 w12 vFieldBoosterMins +Center", FieldBoosterMins)
MainGui.Add("UpDown", "xp+14 yp-1 h16 -16 Range0-12 vFieldBoosterMinsUpDown Disabled", FieldBoosterMins//5).OnEvent("Change", dm_FieldBoosterMins)
MainGui.Add("Text", "xp+20 yp+1 w100 left +BackgroundTrans", "Mins")
MainGui.Add("CheckBox", "x109 y67 +center vBoostChaserCheck Disabled Checked" BoostChaserCheck, "Gather in`nBoosted Field").OnEvent("Click", dm_BoostChaserCheck)
MainGui.Add("Button", "x200 y65 w90 h30 vBoostedFieldSelectButton Disabled", "Select Boosted Gather Fields").OnEvent("Click", dm_BoostedFieldSelectButton)
MainGui.SetFont("w700")

;shrine
MainGui.Add("GroupBox", "x300 y25 w192 h105", "Wind Shrine")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
loop 2 {
	xCoords := 246 + (86 * A_Index)
	MainGui.Add("Button", "x" xCoords " y107 w40 h13 vShrineAdd" A_Index " Disabled", (ShrineItem%A_Index% = "None") ? "Add" : "Clear").OnEvent("Click", ba_setShrineData)
	MainGui.Add("Picture", "x" xCoords " y61 h40 w40 vShrineItem" A_Index "Picture +BackgroundTrans +0xE"
		, (ShrineItem%A_Index% = "None") ? "" : hBitmapsSB[ShrineItem%A_index%] ? ("HBITMAP:*" hBitmapsSB[ShrineItem%A_index%]) : "")
	MainGui.Add("Text", "x" (237 + (86 * A_index)) " y41 w60 +Center vShrineData" A_index, "(" ShrineAmount%A_Index% ") [" ((ShrineIndex%A_index% = "Infinite") ? "∞" : ShrineIndex%A_index%) "]")
}
ShrineAdd := 0
MainGui.Add("Text", "x426 y108 w41 h16 +Center +0x200 vShrineAmountNum Hidden")
MainGui.Add("UpDown", "vShrineAmount Range1-999 Hidden", 1)
MainGui.Add("Text", "x430 y89 vShrineAmountText Hidden", "Amount")
MainGui.Add("Text", "x430 y33 vShrineRepeatText Hidden", "Repeat")
MainGui.SetFont("w700 underline")
MainGui.Add("Text", "x327 y41 w80 vshrinetitle1 Hidden", "Add Item")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("Text", "x302 y57 w103 h1 vShrineline1 Hidden 0x7")
MainGui.Add("Text", "x404 y32 w1 h97 vShrineline2 Hidden 0x7")
MainGui.Add("Text", "x405 y47 w83 h1 vShrineline3 Hidden 0x7")
MainGui.Add("Text", "x405 y104 w83 h1 vShrineline4 Hidden 0x7")
MainGui.Add("Text", "x426 y69 w41 h16 +Center +0x200 vShrineIndexNum Hidden")
MainGui.Add("UpDown", "vShrineIndex Range1-999 Hidden", 1)
MainGui.Add("CheckBox", "x422 y52 w60 vShrineIndexOption Hidden", "Infinite").OnEvent("Click", dm_ShrineIndexOption)
MainGui.Add("Picture", "x331 y63 w40 h40 vShrineItem Hidden +0xE")
MainGui.Add("Button", "x307 y78 w18 h18 vShrineLeft Hidden", "<").OnEvent("Click", ba_AddShrineItemButton)
MainGui.Add("Button", "x380 y78 w18 h18 vShrineRight Hidden", ">").OnEvent("Click", ba_AddShrineItemButton)
MainGui.Add("Button", "x313 y108 w80 h16 +Center vShrineAddSlot Hidden").OnEvent("Click", ba_AddShrineItem)

;hotbar
Loop 6
{
	i := A_Index + 1
	MainGui.Add("Text", "x15 y" (95 + 20 * A_Index) " w10 +BackgroundTrans", i ":")
	(GuiCtrl := MainGui.Add("DropDownList", "x25 y" (92 + 20 * A_Index) " w80 vHotbarWhile" i " Disabled", hotbarwhilelist)), dm_Pick(GuiCtrl, HotbarWhile%i%), GuiCtrl.OnEvent("Change", dm_HotbarWhile)
	MainGui.Add("Text", "x113 y" (95 + 20 * A_Index) " cRed vHBOffText" i, "<-- OFF")
	MainGui.Add("Text", "x106 y" (95 + 20 * A_Index) " w120 vHBText" i " Hidden")
	MainGui.Add("Text", "x108 y" (95 + 20 * A_Index) " w62 vHBTimeText" i " +Center Hidden").OnEvent("Click", dm_HotbarEditTime)
	MainGui.Add("UpDown", "x170 y" (94 + 20 * A_Index) " w10 h16 -16 Range1-99999 vHotbarTime" i " Hidden Disabled", HotbarTime%i%).OnEvent("Change", dm_HotbarTimeUpDown)
	MainGui.Add("Text", "x188 y" (94 + 20 * A_Index) " w62 vHBConditionText" i " +Center Hidden")
	(GuiCtrl := MainGui.Add("UpDown", "x250 y" (94 + 20 * A_Index) " w10 h16 -16 Range1-100 vHotbarMax" i " Hidden Disabled", HotbarMax%i%)).Section := "Boost", GuiCtrl.OnEvent("Change", dm_hotbarMaxUpDown)
	SetLoadingProgress(31+A_Index)
}
dm_HotbarWhile()
MainGui.Add("Button", "x200 y34 w90 h30 vAutoFieldBoostButton Disabled", (AutoFieldBoostActive ? "Auto Field Boost`n[ON]" : "Auto Field Boost`n[OFF]")).OnEvent("Click", dm_autoFieldBoostGui)
MainGui.SetFont("w700")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")

;stickers
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x300 y130 w192 h105", "Stickers")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")
MainGui.Add("CheckBox", "x305 yp+16 vStickerStackCheck Disabled Checked" StickerStackCheck, "Sticker Stack").OnEvent("Click", dm_StickerStackCheck)
MainGui.Add("Text", "xp+6 yp+13 +BackgroundTrans cAccent", "\__")
MainGui.Add("Text", "x+0 yp+4 w36 +Center +BackgroundTrans Section", "Timer:")
MainGui.Add("Text", "x+12 yp w" ((StickerStackMode = 0) ? 85 : 68) " vStickerStackModeText +Center +BackgroundTrans", (StickerStackMode = 0) ? "Detect" : hmsFromSeconds(StickerStackTimer)).OnEvent("Click", dm_StickerStackModeText)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vSSMLeft Disabled", "<").OnEvent("Click", dm_StickerStackMode)
MainGui.Add("Button", "xp+96 yp w12 h16 vSSMRight Disabled", ">").OnEvent("Click", dm_StickerStackMode)
MainGui.Add("UpDown", "xp-18 yp h16 -16 Range900-86400 vStickerStackTimer Disabled Hidden" (StickerStackMode = 0), StickerStackTimer).OnEvent("Change", dm_StickerStackTimer)
MainGui.Add("Button", "xp+36 yp+1 w12 h14 vStickerStackModeHelp Disabled", "?").OnEvent("Click", dm_StickerStackModeHelp)
MainGui.Add("Text", "xs yp+17 w36 +Center +BackgroundTrans", "Item:")
MainGui.Add("Text", "x+12 yp w85 vStickerStackItem +Center +BackgroundTrans", StickerStackItem)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vSSILeft Disabled", "<").OnEvent("Click", dm_StickerStackItem)
MainGui.Add("Button", "xp+96 yp w12 h16 vSSIRight Disabled", ">").OnEvent("Click", dm_StickerStackItem)
MainGui.Add("Button", "xp+18 yp+1 w12 h14 vStickerStackItemHelp Disabled", "?").OnEvent("Click", dm_StickerStackItemHelp)
MainGui.Add("Text", "x305 yp+17 w27 +BackgroundTrans", "Skins:")
MainGui.Add("CheckBox", "x332 yp vStickerStackHive Disabled Checked" StickerStackHive, "Hive").OnEvent("Click", dm_StickerStackSkins)
MainGui.Add("CheckBox", "x375 yp vStickerStackCub Disabled Checked" StickerStackCub, "Cub").OnEvent("Click", dm_StickerStackSkins)
MainGui.Add("CheckBox", "x416 yp w50 vStickerStackVoucher Disabled Checked" StickerStackVoucher, "Voucher").OnEvent("Click", dm_StickerStackSkins)
MainGui.Add("Button", "xs+150 yp w12 h14 vStickerStackSkinsHelp Disabled", "?").OnEvent("Click", dm_StickerStackSkinsHelp)
MainGui.Add("CheckBox", "x305 yp+19 w86 h13 vStickerPrinterCheck Disabled Checked" StickerPrinterCheck, "Sticker Printer").OnEvent("Click", dm_StickerPrinterCheck)
MainGui.Add("Text", "x+0 yp w24 +Center +BackgroundTrans", "Egg:")
MainGui.Add("Text", "x+12 yp w48 vStickerPrinterEgg +Center +BackgroundTrans", StickerPrinterEgg)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vSPELeft Disabled", "<").OnEvent("Click", dm_StickerPrinterEgg)
MainGui.Add("Button", "xp+59 yp w12 h16 vSPERight Disabled", ">").OnEvent("Click", dm_StickerPrinterEgg)
;TRIPS TAB
;------------------------
dm_AddTripsPage()
dm_AddPriorityPage()

;QUESTS TAB
;------------------------
TabCtrl.UseTab("Quests")
dm_QuestSegments("Quests")
MainGui.SetFont("w700")
MainGui.Add("GroupBox", "x5 y43 w150 h108", "Polar Bear")
MainGui.Add("GroupBox", "x5 y151 w150 h38", "Honey Bee")
MainGui.Add("GroupBox", "x5 y190 w150 h68", "Settings")
MainGui.Add("GroupBox", "x160 y43 w165 h108", "Black Bear")
MainGui.Add("GroupBox", "x160 y151 w165 h108", "Brown Bear")
MainGui.Add("GroupBox", "x330 y43 w165 h108", "Bucko Bee")
MainGui.Add("GroupBox", "x330 y151 w165 h108", "Riley Bee")

petalQuestDisclaimer := Msgbox.Bind(
	"As of version 1.1.0, petal quests have been added to detection, but the macro will simply gather in the corresponding field, or the field with the highest concenctration of a specific petal color."
	. "`n`nIT IS EXPECTED THAT PETAL QUESTS TAKE A LONG TIME, especially high-tier quests like Riley/Bucko at 250+ quests completed"
	, "Petal Quest Warning", "Owner" MainGui.Hwnd)

MainGui.SetFont("s8 cDefault Norm", "Tahoma")
(GuiCtrl := MainGui.Add("CheckBox", "x80 y43 vPolarQuestCheck Disabled Checked" PolarQuestCheck, "Enable")).Section := "Quests", GuiCtrl.OnEvent("Click", dm_PolarQuestCheck)
(GuiCtrl := MainGui.Add("CheckBox", "x15 y57 vPolarQuestGatherInterruptCheck Disabled Checked" PolarQuestGatherInterruptCheck, "Allow Gather Interrupt")).Section := "Quests", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Text", "x8 y71 w145 h78 vPolarQuestProgress", StrReplace(PolarQuestProgress, "|", "`n"))

(GuiCtrl := MainGui.Add("CheckBox", "x80 y151 vHoneyQuestCheck Disabled Checked" HoneyQuestCheck, "Enable")).Section := "Quests", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Text", "x8 y165 w143 h20 vHoneyQuestProgress", StrReplace(HoneyQuestProgress, "|", "`n"))

MainGui.Add("Text", "x8 y202 +BackgroundTrans", "Gather Limit:")
MainGui.Add("Text", "x+4 y201 w36 h15 0x201 +Center")
(GuiCtrl := MainGui.Add("UpDown", "Range1-999 vQuestGatherMins Disabled", QuestGatherMins)).Section := "Quests", GuiCtrl.OnEvent("Change", dm_saveConfig)
MainGui.Add("Text", "x+4 y202 +BackgroundTrans", "Mins")
MainGui.Add("Text", "x8 y217 +BackgroundTrans", "To Hive By:")
MainGui.Add("Text", "x+18 yp w34 vQuestGatherReturnBy +Center +BackgroundTrans", QuestGatherReturnBy)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vQGRBLeft Disabled", "<").OnEvent("Click", dm_QuestGatherReturnBy)
MainGui.Add("Button", "xp+45 yp w12 h16 vQGRBRight Disabled", ">").OnEvent("Click", dm_QuestGatherReturnBy)
(GuiCtrl := MainGui.Add("CheckBox", "x8 y230 vQuestBoostCheck Disabled Checked" QuestBoostCheck, "Use Boost Tab for Quests")).Section := "Quests", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "x8 y243 vBeesmasQuestCheck Disabled Checked" BeesmasQuestCheck, "Beesmas Quests")).Section := "Quests", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Button", "x112 y242 w38 h14 vBeesmasQuestList", "List").OnEvent("Click", dm_BeesmasList)

MainGui.Add("CheckBox", "x240 y43 vBlackQuestCheck Disabled Checked" BlackQuestCheck, "Enable").OnEvent("Click", dm_BlackQuestCheck)
MainGui.Add("Text", "x163 y58 w158 h92 vBlackQuestProgress", StrReplace(BlackQuestProgress, "|", "`n"))

(GuiCtrl := MainGui.Add("CheckBox", "x240 y151 vBrownQuestCheck Disabled Checked" BrownQuestCheck, "Enable")).Section := "Quests", GuiCtrl.OnEvent("Click", dm_saveConfig)
MainGui.Add("Text", "x163 y166 w158 h92 vBrownQuestProgress", StrReplace(BrownQuestProgress, "|", "`n"))

MainGui.Add("CheckBox", "x410 y43 vBuckoQuestCheck Disabled Checked" BuckoQuestCheck, "Enable").OnEvent("Click", dm_BuckoQuestCheck)
MainGui.Add("CheckBox", "x340 y57 vBuckoQuestGatherInterruptCheck Disabled Checked" BuckoQuestGatherInterruptCheck, "Allow Gather Interrupt").OnEvent("Click", dm_BuckoQuestCheck)
MainGui.Add("Text", "x333 y71 w158 h78 vBuckoQuestProgress", StrReplace(BuckoQuestProgress, "|", "`n"))

MainGui.Add("CheckBox", "x410 y151 vRileyQuestCheck Disabled Checked" RileyQuestCheck, "Enable").OnEvent("Click", dm_RileyQuestCheck)
MainGui.Add("CheckBox", "x340 y165 vRileyQuestGatherInterruptCheck Disabled Checked" RileyQuestGatherInterruptCheck, "Allow Gather Interrupt").OnEvent("Click", dm_RileyQuestCheck)
MainGui.Add("Text", "x333 y179 w158 h78 vRileyQuestProgress", StrReplace(RileyQuestProgress, "|", "`n"))

MainGui.SetFont("w700")
MainGui.SetFont("s8 cDefault Norm", "Tahoma")

;PLANTERS TAB
;------------------------
TabCtrl.UseTab("Planters")
; a strip with the switch for the kind of planter page, and one set of boxes for each kind below it
MainGui.Add("GroupBox", "x1 y20 w500 h36")
MainGui.Add("Slider", "x364 y24 w130 h19 vPlanterMode Range0-2 AltSubmit Thick16 TickInterval1 Page1 Disabled", PlanterMode).OnEvent("Change", ba_PlanterSwitch)
MainGui.Add("Text", "x366 y43 h11 cRed +Center +BackgroundTrans", "OFF")
MainGui.Add("Text", "x410 y43 h11 c0xFF9200 +Center +BackgroundTrans", "MANUAL")
MainGui.Add("Text", "x478 y43 h11 cGreen +Center +BackgroundTrans", "+")

;Planters+
hidden := ((PlanterMode = 2) ? "" : " Hidden")

MainGui.Add("Text", "x23 y31 w40 h12 +BackgroundTrans vTextPresets" hidden, "Presets:")
MainGui.Add("Text", "x+14 yp w40 vNPreset +Center +BackgroundTrans" hidden, NPreset)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vNPLeft Disabled" hidden, "<").OnEvent("Click", dm_NectarPreset)
MainGui.Add("Button", "xp+51 yp w12 h16 vNPRight Disabled" hidden, ">").OnEvent("Click", dm_NectarPreset)

MainGui.Add("Button", "x261 y29 w96 h18 -Wrap vTimersButton Disabled" hidden, " Show Timers (" TimersHotkey ")").OnEvent("Click", ba_showPlanterTimers)
MainGui.ui.part := "plus", MainGui.ui.OY += 6
MainGui.Add("GroupBox", "x1 y60 w148 h106 vTextNP" hidden, "Nectar Priority")
MainGui.Add("Text", "x106 y61 w38 h12 0x200 +Center cHeadText +BackgroundTrans vTextMin" hidden, "Min %")
MainGui.Add("Text", "x10 y70 +BackgroundTrans vText1" hidden, 1)
MainGui.Add("Text", "x10 yp+20 +BackgroundTrans vText2" hidden, 2)
MainGui.Add("Text", "x10 yp+20 +BackgroundTrans vText3" hidden, 3)
MainGui.Add("Text", "x10 yp+20 +BackgroundTrans vText4" hidden, 4)
MainGui.Add("Text", "x10 yp+20 +BackgroundTrans vText5" hidden, 5)

MainGui.Add("Text", "x32 y70 w64 vN1priority +Center +BackgroundTrans Section" hidden, N1priority)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vNP1Left Disabled" hidden, "<").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Button", "xp+75 yp w12 h16 vNP1Right Disabled" hidden, ">").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Text", "xs ys+20 w64 vN2priority +Center +BackgroundTrans" hidden, N2priority)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vNP2Left Disabled" hidden, "<").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Button", "xp+75 yp w12 h16 vNP2Right Disabled" hidden, ">").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Text", "xs ys+40 w64 vN3priority +Center +BackgroundTrans" hidden, N3priority)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vNP3Left Disabled" hidden, "<").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Button", "xp+75 yp w12 h16 vNP3Right Disabled" hidden, ">").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Text", "xs ys+60 w64 vN4priority +Center +BackgroundTrans" hidden, N4priority)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vNP4Left Disabled" hidden, "<").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Button", "xp+75 yp w12 h16 vNP4Right Disabled" hidden, ">").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Text", "xs ys+80 w64 vN5priority +Center +BackgroundTrans" hidden, N5priority)
MainGui.Add("Button", "xp-12 yp-1 w12 h16 vNP5Left Disabled" hidden, "<").OnEvent("Click", dm_NectarPriority)
MainGui.Add("Button", "xp+75 yp w12 h16 vNP5Right Disabled" hidden, ">").OnEvent("Click", dm_NectarPriority)

MainGui.Add("Text", "x113 y70 w12 vN1minPercent +Center Section" hidden, N1minPercent)
MainGui.Add("UpDown", "xp+14 yp-1 h16 -16 Range1-9 vN1minPercentUpDown Disabled" hidden, N1minPercent//10).OnEvent("Change", dm_NectarMinPercent)
MainGui.Add("Text", "xs ys+20 w12 vN2minPercent +Center" hidden, N2minPercent)
MainGui.Add("UpDown", "xp+14 yp-1 h16 -16 Range1-9 vN2minPercentUpDown Disabled" hidden, N2minPercent//10).OnEvent("Change", dm_NectarMinPercent)
MainGui.Add("Text", "xs ys+40 w12 vN3minPercent +Center" hidden, N3minPercent)
MainGui.Add("UpDown", "xp+14 yp-1 h16 -16 Range1-9 vN3minPercentUpDown Disabled" hidden, N3minPercent//10).OnEvent("Change", dm_NectarMinPercent)
MainGui.Add("Text", "xs ys+60 w12 vN4minPercent +Center" hidden, N4minPercent)
MainGui.Add("UpDown", "xp+14 yp-1 h16 -16 Range1-9 vN4minPercentUpDown Disabled" hidden, N4minPercent//10).OnEvent("Change", dm_NectarMinPercent)
MainGui.Add("Text", "xs ys+80 w12 vN5minPercent +Center" hidden, N5minPercent)
MainGui.Add("UpDown", "xp+14 yp-1 h16 -16 Range1-9 vN5minPercentUpDown Disabled" hidden, N5minPercent//10).OnEvent("Change", dm_NectarMinPercent)

MainGui.Add("GroupBox", "x1 y168 w148 h78 vTextLine2" hidden, "Harvest")
MainGui.Add("Text", "x5 y178 w70 h20 +right +BackgroundTrans vTextHarvest" hidden, "Harvest Every")
MainGui.Add("CheckBox", "x98 y194 w38 vAutomaticHarvestInterval Disabled Checked" AutomaticHarvestInterval hidden, "Auto").OnEvent("Click", ba_AutoHarvestSwitch_)
MainGui.Add("Button", "x135 y194 w11 h14 vNectarAutoHelp Disabled" hidden, "?").OnEvent("Click", dm_NectarAutoHelp)
MainGui.Add("CheckBox", "x28 y194 vHarvestFullGrown Disabled Checked" HarvestFullGrown hidden, "Full Grown").OnEvent("Click", ba_HarvestFullGrownSwitch_)
MainGui.Add("CheckBox", "x5 y212 w138 h13 vgotoPlanterField Disabled Checked" gotoPlanterField hidden, "Only Gather in Planter Field").OnEvent("Click", ba_gotoPlanterFieldSwitch_)
MainGui.Add("CheckBox", "x5 y227 w138 h13 vgatherFieldSipping Disabled Checked" gatherFieldSipping hidden, "Gather Field Nectar Sipping").OnEvent("Click", ba_gatherFieldSippingSwitch_)
MainGui.Add("Text", "x80 y178 w32 h20 cRed vAutoText +BackgroundTrans" (((PlanterMode = 2) && AutomaticHarvestInterval) ? "" : " Hidden"), "[Auto]")
MainGui.Add("Text", "x80 y178 w32 h20 cRed vFullText +BackgroundTrans" (((PlanterMode = 2) && HarvestFullGrown) ? "" : " Hidden"), "[Full]")
GuiCtrl := MainGui.Add("Edit", "x80 y174 w32 h20 limit2 Number vHarvestInterval Disabled" (((PlanterMode = 2) && !HarvestFullGrown && !AutomaticHarvestInterval) ? "" : " Hidden"), ValidateNumber(&HarvestInterval, 2))
GuiCtrl.OnEvent("Change", ba_harvestInterval)
MainGui.Add("Text", "x115 y178 w70 h20 +BackgroundTrans vTextHours" hidden, "Hours")
MainGui.Add("GroupBox", "x152 y60 w101 h186 vTextAllowedPlanters" hidden, "Allowed Planters")
MainGui.ui.OY += 25*MainGui.ui.S ; the rows are written for a page without title strips
(GuiCtrl := MainGui.Add("CheckBox", "x157 y45 vPlasticPlanterCheck Disabled Checked" PlasticPlanterCheck hidden, "Plastic")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vCandyPlanterCheck Disabled Checked" CandyPlanterCheck hidden, "Candy")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vBlueClayPlanterCheck Disabled Checked" BlueClayPlanterCheck hidden, "Blue Clay")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vRedClayPlanterCheck Disabled Checked" RedClayPlanterCheck hidden, "Red Clay")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vTackyPlanterCheck Disabled Checked" TackyPlanterCheck hidden, "Tacky")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vPesticidePlanterCheck Disabled Checked" PesticidePlanterCheck hidden, "Pesticide")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vHeatTreatedPlanterCheck Disabled Checked" HeatTreatedPlanterCheck hidden, "Heat-Treated")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vHydroponicPlanterCheck Disabled Checked" HydroponicPlanterCheck hidden, "Hydroponic")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vPetalPlanterCheck Disabled Checked" PetalPlanterCheck hidden, "Petal")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 w94 h13 vPlanterOfPlentyCheck Disabled Checked" PlanterOfPlentyCheck hidden, "Planter of Plenty")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vPaperPlanterCheck Disabled Checked" PaperPlanterCheck hidden, "Paper")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp yp+14 vTicketPlanterCheck Disabled Checked" TicketPlanterCheck hidden, "Ticket")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)

MainGui.Add("Text", "x157 y213 w60 h12 +BackgroundTrans vTextMax" hidden, "Max Planters")
MainGui.Add("Text", "x222 y213 w24 vMaxAllowedPlantersText" hidden)
MainGui.Add("UpDown", "vMaxAllowedPlanters Range0-3 Disabled" hidden, MaxAllowedPlanters).OnEvent("Change", ba_maxAllowedPlantersSwitch)
MainGui.ui.OY -= 25*MainGui.ui.S
MainGui.Add("GroupBox", "x256 y60 w245 h186 vTextAllowedFields" hidden, "Allowed Fields")
MainGui.ui.OY += 9*MainGui.ui.S

MainGui.SetFont("s7")
MainGui.Add("Text", "x256 y61 w100 h20 +Center +BackgroundTrans vTextZone1" hidden, "-- starting zone --")
MainGui.Add("Text", "x256 y142 w100 h20 +Center +BackgroundTrans vTextZone2" hidden, "-- 5 bee zone --")
MainGui.Add("Text", "x256 y195 w100 h20 +Center +BackgroundTrans vTextZone3" hidden, "-- 10 bee zone --")
MainGui.Add("Text", "x375 y61 w100 h20 +Center +BackgroundTrans vTextZone4" hidden, "-- 15 bee zone --")
MainGui.Add("Text", "x375 y128 w100 h20 +Center +BackgroundTrans vTextZone5" hidden, "-- 25 bee zone --")
MainGui.Add("Text", "x375 y153 w100 h20 +Center +BackgroundTrans vTextZone6" hidden, "-- 35 bee zone --")

MainGui.SetFont("s8 cDefault Norm", "Tahoma")
(GuiCtrl := MainGui.Add("CheckBox", "x260 y72 vDandelionFieldCheck Disabled Checked" DandelionFieldCheck hidden, "Dandelion (COM)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y86 vSunflowerFieldCheck Disabled Checked" SunflowerFieldCheck hidden, "Sunflower (SAT)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y100 vMushroomFieldCheck Disabled Checked" MushroomFieldCheck hidden, "Mushroom (MOT)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y114 vBlueFlowerFieldCheck Disabled Checked" BlueFlowerFieldCheck hidden, "Blue Flower (REF)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y128 vCloverFieldCheck Disabled Checked" CloverFieldCheck hidden, "Clover (INV)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y153 vSpiderFieldCheck Disabled Checked" SpiderFieldCheck hidden, "Spider (MOT)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y167 vStrawberryFieldCheck Disabled Checked" StrawberryFieldCheck hidden, "Strawberry (REF)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y181 vBambooFieldCheck Disabled Checked" BambooFieldCheck hidden, "Bamboo (COM)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y206 w93 h13 vPineappleFieldCheck Disabled Checked" PineappleFieldCheck hidden, "Pineapple (SAT)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y220 vStumpFieldCheck Disabled Checked" StumpFieldCheck hidden, "Stump (MOT)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp+122 y72 vCactusFieldCheck Disabled Checked" CactusFieldCheck hidden, "Cactus (INV)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y86 vPumpkinFieldCheck Disabled Checked" PumpkinFieldCheck hidden, "Pumpkin (SAT)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y100 vPineTreeFieldCheck Disabled Checked" PineTreeFieldCheck hidden, "Pine Tree (COM)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y114 vRoseFieldCheck Disabled Checked" RoseFieldCheck hidden, "Rose (MOT)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y139 vMountainTopFieldCheck Disabled Checked" MountainTopFieldCheck hidden, "Mountain Top (INV)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y164 vCoconutFieldCheck Disabled Checked" CoconutFieldCheck hidden, "Coconut (REF)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "xp y178 vPepperFieldCheck Disabled Checked" PepperFieldCheck hidden, "Pepper (INV)")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)

(GuiCtrl := MainGui.Add("CheckBox", "x380 y202 w116 h13 vConvertFullBagHarvest Disabled Checked" ConvertFullBagHarvest hidden, "Convert Full Bag Harvest")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
(GuiCtrl := MainGui.Add("CheckBox", "x380 y216 w116 h13 vGatherPlanterLoot Disabled Checked" GatherPlanterLoot hidden, "Gather Planter Loot")).Section := "Planters", GuiCtrl.OnEvent("Click", dm_saveConfig)
SetLoadingProgress(38)

MainGui.ui.OY -= 9*MainGui.ui.S, MainGui.ui.part := "manual"

;Manual Planters
MPlanterList := ["", "Plastic", "Candy", "Blue Clay", "Red Clay", "Tacky", "Pesticide", "Heat Treated", "Hydroponic", "Petal", "Planter of Plenty", "Paper", "Ticket"]
(MFieldList := [""]).Push(fieldnamelist*)
hidden := ((PlanterMode = 1) ? "" : " Hidden")

; Headers
MainGui.Add("GroupBox", "x1 y60 w351 h200 vMSectionSeparatorLine" hidden, "Slots")
MainGui.Add("Text", "x67 y61 w92 h12 0x200 cHeadText +BackgroundTrans +Center vMHeader1Text" hidden, "Cycle #1")
MainGui.Add("Text", "xp+96 yp wp h12 0x200 cHeadText +BackgroundTrans +Center vMHeader2Text" hidden, "Cycle #2")
MainGui.Add("Text", "xp+96 yp wp h12 0x200 cHeadText +BackgroundTrans +Center vMHeader3Text" hidden, "Cycle #3")
MainGui.ui.OY += 34*MainGui.ui.S ; the rows are written for a page without title strips

Loop 3 {
	i := A_Index
	MainGui.Add("Text", ((i = 1) ? "x5 y40" : "xs ys+29") " +Center Section vMSlot" i "PlanterText" hidden, "S" i " Planters:")
	Loop 9 {
		hiddenPlanter := (((PlanterMode == 1) && (A_Index < 4)) ? "" : " Hidden")
		(GuiCtrl := MainGui.Add("DropDownList", "x" (x := (Mod(A_Index, 3) = 1) ? "s+62" : "p+50") " ys-3 w92 vMSlot" i "Cycle" A_Index "Planter Disabled" hiddenPlanter, MPlanterList)).OnEvent("Change", mp_SaveConfig)
		if MSlot%i%Cycle%A_Index%Planter
			dm_Pick(GuiCtrl, MSlot%i%Cycle%A_Index%Planter)
		x := (x = "p+50") ? "p" : x
		(GuiCtrl := MainGui.Add("DropDownList", "x" x " ys+17 w92 vMSlot" i "Cycle" A_Index "Field Disabled" hiddenPlanter, MFieldList)).OnEvent("Change", mp_SaveConfig)
		if MSlot%i%Cycle%A_Index%Field
			dm_Pick(GuiCtrl, MSlot%i%Cycle%A_Index%Field)
		MainGui.Add("CheckBox", "x" x " ys+41 w46 vMSlot" i "Cycle" A_Index "Glitter Disabled" hiddenPlanter " Checked" MSlot%i%Cycle%A_Index%Glitter, "Glitter").OnEvent("Click", mp_SaveConfig)
		x := (Mod(A_Index, 3) = 1) ? "s+108" : "p+46"
		(GuiCtrl := MainGui.Add("DropDownList", "x" x " ys+38 w46 vMSlot" i "Cycle" A_Index "AutoFull Disabled" hiddenPlanter, ["Full", "Timed"])).OnEvent("Change", mp_SaveConfig)
		dm_Pick(GuiCtrl, MSlot%i%Cycle%A_Index%AutoFull)
		SetLoadingProgress(17.25+i*20.25+A_Index*2.25)
	}
	MainGui.Add("Text", "xs ys+20 +Center Section vMSlot" i "FieldText" hidden, "S" i " Fields:")
	MainGui.Add("Text", "xs ys+20 +Center Section vMSlot" i "SettingsText" hidden, "S" i " Settings:")
	if (i < 3)
		MainGui.Add("Text", "xs ys+22 w340 h1 0x7 vMSlot" i "SeparatorLine" hidden)
}

; page movement
MainGui.ui.OY -= 34*MainGui.ui.S
MainGui.Add("GroupBox", "x355 y60 w146 h57 vMCurrentCycle" hidden, "Current Cycle")
MainGui.Add("Text", "x360 y71 vMPageNumberText" hidden, "Page " (MPageIndex := 1))
MainGui.Add("Button", "x396 y71 w11 h14 vMPageLeft Disabled" hidden, "<").OnEvent("Click", mp_UpdatePage)
MainGui.Add("Button", "x409 y71 w11 h14 vMPageRight Disabled" hidden, ">").OnEvent("Click", mp_UpdatePage)
Loop 3 {
	y := 55 + 16*A_Index
	MainGui.Add("Text", "x428 y" y " w36 +BackgroundTrans vMSlot" A_Index "CycleText" hidden, "Slot " A_Index ": ")
	MainGui.Add("Text", "x476 y" y " w10 +BackgroundTrans vMSlot" A_Index "CycleNo" hidden, PlanterManualCycle%A_Index%)
	MainGui.Add("Button", "x462 y" y " w11 h14 +Center vMSlot" A_Index "Left Disabled" hidden, "<").OnEvent("Click", mp_Slot%A_Index%ChangeLeft)
	MainGui.Add("Button", "x484 y" y " w11 h14 +Center vMSlot" A_Index "Right Disabled" hidden, ">").OnEvent("Click", mp_Slot%A_Index%ChangeRight)
}

; gather in planter field and slots
MainGui.Add("GroupBox", "x355 y119 w146 h30 vMGatherSeparatorLine" hidden, "Planter Fields")
MainGui.Add("CheckBox", "x432 y120 w50 h12 vMPlanterGatherA Disabled Checked" MPlanterGatherA hidden, "Gather").OnEvent("Click", mp_MPlanterGatherSwitch_)
MainGui.Add("Button", "x484 y120 w11 h12 vMPlanterGatherHelp Disabled" hidden, "?").OnEvent("Click", dm_MPlanterGatherHelp)
MainGui.Add("Text", "x360 y131 vMPlanterGatherText " hidden, "Slots:")
Loop 3
	MainGui.Add("CheckBox", "x" 366+27*A_Index " y130 w24 h16 vMPlanterGather" A_Index " Disabled Checked" MPlanterGather%A_Index% hidden, A_Index).OnEvent("Click", mp_SaveConfig)

; disable automatic harvest, harvest every interval
MainGui.Add("GroupBox", "x355 y151 w146 h103 vMHarvestSeparatorLine" hidden, "Harvest")
MainGui.Add("CheckBox", "x360 y162 w122 h13 vMPuffModeA Disabled Checked" MPuffModeA hidden, "Disable Auto-Harvest").OnEvent("Click", mp_MPuffMode)
MainGui.Add("Button", "x484 y162 w11 h14 vMPuffModeHelp Disabled" hidden, "?").OnEvent("Click", dm_MPuffModeHelp)
MainGui.Add("Text", "x360 y176 vMPuffModeText " hidden, "Slots:")
Loop 3
	MainGui.Add("CheckBox", "x" 366+27*A_Index " y175 w24 h16 vMPuffMode" A_Index " Disabled Checked" MPuffMode%A_Index% hidden, A_Index).OnEvent("Click", mp_SaveConfig)
MainGui.Add("CheckBox", "x360 y191 w134 h13 vMConvertFullBagHarvest Disabled Checked" MConvertFullBagHarvest hidden, "Convert Full Bag Harvest").OnEvent("Click", mp_SaveConfig)
MainGui.Add("CheckBox", "x360 y205 w134 h13 vMGatherPlanterLoot Disabled Checked" MGatherPlanterLoot hidden, "Gather Planter Loot").OnEvent("Click", mp_SaveConfig)
MainGui.Add("Text", "x360 y220 vMHarvestText" hidden, "Harvest every")
MainGui.Add("Text", "x421 y220 w48 vMHarvestInterval +Center +BackgroundTrans " hidden, MHarvestInterval)
MainGui.Add("Button", "x471 y220 w11 h14 vMHILeft Disabled" hidden, "<").OnEvent("Click", dm_MHarvestInterval)
MainGui.Add("Button", "x484 y220 w11 h14 vMHIRight Disabled" hidden, ">").OnEvent("Click", dm_MHarvestInterval)
MainGui.ui.part := "", MainGui.ui.OY -= 6

SetLoadingProgress(99)

if (BuffDetectReset = 1)
	dm_AdvancedGUI()
SetCursor(0)
SetLoadingProgress(100)

;unlock tabs
dm_LockTabs(0)
dm_setStatus("Startup", "UI")
MainGui.Title := "Mk.39 Macro"
dm_ShowPage("Gather")
MainGui.ui.raw := 1, height := dm_FitWindow()
MainGui.Show(((GuiX || GuiY) ? "x" GuiX " y" GuiY : "Center") " w1062 h" height), MainGui.ui.raw := 0
if ((UiTheme.ImagePath != "") && !UiTheme.pImage)
	dm_setStatus("Warning", "Background image not found")
MainGui["StartButton"].Enabled := 1
MainGui["PauseButton"].Enabled := 1
MainGui["StopButton"].Enabled := 1

;enable hotkeys
try {
	Hotkey StartHotkey, start, "On"
	Hotkey PauseHotkey, dm_pause, "On"
	Hotkey AutoClickerHotkey, autoclicker, "On T2"
	Hotkey TimersHotkey, timers, "On"
	Hotkey DebugHotkey, dm_copyDebugLog, "On"
}

SetTimer Background, 2000
if (IsNumber(RecordScreens) && (RecordScreens > 0))
	Run '"' exe_path32 '" /script "' A_WorkingDir '\submacros\RecorderDiablo.ahk" "' A_ScriptHwnd '" "' RecordScreens '"'
if (A_Args.Has(1) && (A_Args[1] = 1)){
	ForceStart := 1
	SetTimer start, -1000
}

return
