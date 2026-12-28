/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; CREDITS TAB
; ------------------------
dm_showAdvancedSettings(*){
	global BuffDetectReset
	static i := 0, t1, init := DllCall("GetSystemTimeAsFileTime", "int64p", &t1:=0)
	if (BuffDetectReset = 1)
		return
	DllCall("GetSystemTimeAsFileTime", "int64p", &t2:=0)
	if (t2 - t1 < 50000000)
	{
		if (++i >= 7)
		{
			TabCtrl.Add(["Advanced"])
			dm_AdvancedGUI(1), i := 0
		}
	}
	else
		i := 1, t1 := t2
}
dm_AdvancedGUI(init:=0){
	global
	local hBM, GuiCtrl
	TabCtrl.UseTab("Advanced")
	MainGui.SetFont("s8 cDefault Norm", "Tahoma")
	MainGui.SetFont("w700")
	MainGui.Add("GroupBox", "x5 y24 w240 h90", "Fallback Private Servers")
	MainGui.Add("GroupBox", "x5 y114 w240 h76", "Danger Zone")
	MainGui.Add("GroupBox", "x255 y24 w240 h38", "Debugging")
	MainGui.Add("GroupBox", "x255 y62 w240 h168", "Test Paths/Patterns")
	MainGui.SetFont("s8 cDefault Norm", "Tahoma")
	;reconnect
	MainGui.Add("Text", "x15 y44", "Backup 1:")
	MainGui.Add("Edit", "x65 y42 w170 h18 vFallbackServer1", FallbackServer1).OnEvent("Change", dm_ServerLink)
	MainGui.Add("Text", "x15 y66", "Backup 2:")
	MainGui.Add("Edit", "x65 y64 w170 h18 vFallbackServer2", FallbackServer2).OnEvent("Change", dm_ServerLink)
	MainGui.Add("Text", "x15 y88", "Backup 3:")
	MainGui.Add("Edit", "x65 y86 w170 h18 vFallbackServer3", FallbackServer3).OnEvent("Change", dm_ServerLink)
	;danger
	MainGui.Add("Button", "x228 y116 w12 h14","?").OnEvent("Click", DangerInfo)
	MainGui.Add("CheckBox", "x15 y134 vAnnounceGuidingStar Checked" AnnounceGuidingStar, "Announce Guiding Star").OnEvent("Click", dm_AnnounceGuidWarn)
	MainGui.Add("CheckBox", "xp y148 vHideErrors Checked" HideErrors, "Hide Errors").OnEvent("Click", dm_HideErrorsWarn)
	;debugging
	(GuiCtrl := MainGui.Add("CheckBox", "x265 y42 vssDebugging Checked" ssDebugging, "Enable Discord Debugging Screenshots")).Section := "Status", GuiCtrl.OnEvent("Click", dm_saveConfig)
	;test
	MainGui.Add("CheckBox", "x265 y89 w14 h14 Checked vTest1Check")
	MainGui.Add("CheckBox", "x265 y121 w14 h14 vTest2Check")
	MainGui.Add("Text", "x285 y88 w174 vTest1Text -Wrap", "<none>")
	MainGui.Add("Text", "x285 y120 w174 vTest2Text -Wrap", "<none>")
	hBM := LoadPicture("shell32.dll", "w20 h-1 Icon046")
	MainGui.Add("Picture", "x465 y86 w20 h20 vBrowse1", "HBITMAP:*" hBM).OnEvent("Click", dm_selectTestPath)
	MainGui.Add("Picture", "x465 y118 w20 h20 vBrowse2", "HBITMAP:*" hBM).OnEvent("Click", dm_selectTestPath)
	DllCall("DeleteObject", "ptr", hBM)
	MainGui.Add("Text", "x298 y149", "Repeat:")
	MainGui.Add("Text", "x342 y147 w54 h18 0x201")
	MainGui.Add("UpDown", "vTestCount Range1-99999", 1)
	MainGui.Add("CheckBox", "x404 y149 vTestInfinite", "Infinite").OnEvent("Click", dm_TestInfinite)
	MainGui.Add("Text", "x283 y174", "On Cycle Start:")
	MainGui.Add("CheckBox", "x362 y174 vTestReset Checked", "Reset")
	MainGui.Add("CheckBox", "x413 y174 vTestMsgBox", "MsgBox")
	MainGui.Add("Button", "x325 y197 w100 h24", "Start Test").OnEvent("Click", dm_testButton)
	MainGui.Add("Button", "x15 y165 w220 h22 vMainLoopPriorityButton", "Main Loop Priority List").OnEvent("Click", dm_priorityListGui)
	if (init = 1)
	{
		dm_ShowPage("Advanced")
		IniWrite (BuffDetectReset := 1), "settings\dm_config.ini", "Settings", "BuffDetectReset"
		MsgBox "
		(
		You have enabled Advanced Settings!
		Here you can find options that are not recommended to change.
		Remember that most of these settings are experimental and mainly intended for debugging and testing purposes!
		)", "Advanced Settings", 0x40040 " T20"
	}
}
DangerInfo(*) => MsgBox("
	(
	These settings could cause the macro to not function correctly, or for your roblox account to be at risk.

	Read each warning CAREFULLY. If you are unsure about any of these settings, it is recommended to leave them off.
	)")
dm_TestInfinite(*){
	global
	MainGui["TestCount"].Enabled := !(TestInfinite := MainGui["TestInfinite"].Value)
}
dm_selectTestPath(GuiCtrl, *){
	global Test1Path, Test2Path
	i := SubStr(GuiCtrl.Name, -1), nl := 0
	path := FileSelect(, A_WorkingDir "\paths", "Select Path/Pattern", "AHK Files (*.ahk)")
	if (SubStr(path, -4) = ".ahk")
	{
		Test%i%Path := path
		Loop Parse (str := StrReplace(path, A_WorkingDir "\")), "\"
		{
			if (TextExtent(line := ((p := InStr(str, "\", , , A_Index)-1) > 0) ? SubStr(str, 1, p) : str, MainGui["Test" i "Text"]) > 174*UiGui.S)
			{
				str := SubStr(str, 1, InStr(str, "\", , , A_Index-1)-1) "`n" SubStr(str, InStr(str, "\", , , A_Index-1)), nl := 1
				break
			}
		}
		MainGui["Test" i "Text"].Text := str
		MainGui["Test" i "Text"].Move(, 66 + UiGui.S*(((nl = 1) ? 50 : 56) + 32*i - 22), , UiGui.S*((nl = 1) ? 28 : 14))
	}
	else if path
		MsgBox "You must select an .ahk file!", "Select Path/Pattern", 0x40030 " T20 Owner" MainGui.Hwnd
}
dm_testButton(*){
	global
	local Test1:="", Test2:="", file
	Test1Check := MainGui["Test1Check"].Value
	Test2Check := MainGui["Test2Check"].Value
	TestCount := MainGui["TestCount"].Value
	TestInfinite := MainGui["TestInfinite"].Value
	TestReset := MainGui["TestReset"].Value
	TestMsgBox := MainGui["TestMsgBox"].Value

	if !GetRobloxHWND()
	{
		MsgBox "You must have Bee Swarm Simulator open to use this!", "Test Paths/Patterns", 0x40030 " T20 Owner" MainGui.Hwnd
		return 0
	}

	if ((Test1Check = 0) && (Test2Check = 0))
	{
		MsgBox "No paths were selected for testing!", "Test Paths/Patterns", 0x40030 " T20 Owner" MainGui.Hwnd
		return 0
	}

	Loop 2
	{
		if (Test%A_Index%Check = 1)
		{
			if (IsSet(Test%A_Index%Path) && (SubStr(Test%A_Index%Path, -4) = ".ahk"))
				file := FileOpen(Test%A_Index%Path, "r"), Test%A_Index% := file.Read(), file.Close()
			else
			{
				MsgBox "Test Path " A_Index " is enabled but not valid!", "Test Paths/Patterns", 0x40030 " T20 Owner" MainGui.Hwnd
				return 0
			}
		}
	}

	movement :=
	(
	'
	Loop' ((TestInfinite = 0) ? (" " TestCount) : "") '
	{
		ActivateRoblox()
		GetRobloxClientPos()
		dm_SendEvent "{Click " windowX+350 " " windowY+offsetY+100 " 0}"
		' ((TestMsgBox = 1) ? 'if (MsgBox("Start Cycle: " A_Index "``r``nContinue?", "Test Paths/Patterns", 0x40044) != "Yes")`r`nExitApp' : 'tooltip "Testing``nCycle: " A_Index') '
		' ((TestReset = 1) ? "dm_reset()" : "") '
		' Test1 '
		' Test2 '
	}
	MsgBox "Test Complete!", "Test Paths/Patterns", 0x40040
	ExitApp
	'
	)

	dm_createWalk(movement, "test",
		(
		'
		size:=1, reps:=1, facingcorner:=0
		FieldName:=FieldPattern:=FieldPatternSize:=FieldReturnType:=FieldSprinklerLoc:=FieldRotateDirection:=""
		FieldUntilPack:=FieldPatternReps:=FieldPatternShift:=FieldSprinklerDist:=FieldRotateTimes:=FieldDriftCheck:=FieldPatternInvertFB:=FieldPatternInvertLR:=FieldUntilMins:=0

		dm_CameraRotation(Dir, count) {
			Static LR := 0, UD := 0, init := OnExit((*) => send("{" Rot%(LR > 0 ? "Left" : "Right")% " " Mod(Abs(LR), 8) "}{" Rot%(UD > 0 ? "Up" : "Down")% " " Abs(UD) "}"), -1)
			send "{" Rot%Dir% " " count "}"
			Switch Dir,0 {
				Case "Left": LR -= count
				Case "Right": LR += count
				Case "Up": UD -= count
				Case "Down": UD += count
			}
		}
		' dm_PathVars()
		)
	)
}
dm_priorityListGui(*) {
	global
	local script, exec

	if (MacroState = 2) { ; it stays on top of the game, where the macro looks for buttons
		MsgBox "Pause or stop the macro first. This window would cover the game.", "Priority list", "Iconi T10"
		return
	}
	dm_closePriorityList()

	script := 
	(
	'
	#NoTrayIcon
	#SingleInstance Force
	#MaxThreads 255
	#Include lib
	#Include Gdip_All.ahk
	pToken := Gdip_Startup()
	DetectHiddenWindows 1

	(bitmaps := Map()).CaseSense := 0
	#Include "%A_ScriptDir%\dm_image_assets\webhook_gui\bitmaps.ahk"

	;;config
	defaultList := ["Night", "Mondo", "Planter", "Bugrun", "Collect", "QuestRotate", "Boost", "GoGather"]
	priorityList := []
	for i in StrSplit(' priorityListNumeric ')
		priorityList.push(defaultList[i])

	priorityGui := Gui("-Caption +E0x80000 +E0x8000000 +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs -DPIScale")
	priorityGui.OnEvent("Close", (*) => ExitApp()), priorityGui.OnEvent("Escape", (*) => ExitApp())
	priorityGui.Show("NA")

	for i in ["moveRegion", "close", "p1", "p2", "p3", "p4", "p5", "p6", "p7", "p8", "p9", "Reset", "ToolTip"]
		priorityGui.AddText("v" i)
	priorityGui["Reset"].enabled := false
	w:=250, h:=priorityList.Length * 34 + 87
	hbm := CreateDIBSection(w, h)
	hdc := CreateCompatibleDC()
	obm := SelectObject(hdc, hbm)
	G := Gdip_GraphicsFromHDC(hdc)
	Gdip_SetSmoothingMode(G, 2)
	Gdip_SetInterpolationMode(G, 2)
	UpdateLayeredWindow(priorityGui.hwnd, hdc, A_ScreenWidth//2-w//2,A_ScreenHeight//2-h//2, w, h)

	;colors:
	backgroundColor := "0xff131416"
	textColor := "0xffffffff"
	itemsColor := "0xff323942"
	accentColors := [
		"0xFFF24646", "0xFFF34F4F", "0xFFF45858", "0xFFF56161", 
		"0xFFF66A6A", "0xFFF77373", "0xFFF87C7C", "0xFFF98585", 
		"0xFFFA8E8E", "0xFFFB9797", "0xFFF9B5B5"
	]

	dm_priorityGui()
	Msgbox("Warning:``n``nThis option will change the ORDER in which the macro attempts each task, but not necessarily the AMOUNT OF TIME spent on each task.``n``nIf you have enabled any Gather Interrupts, or options requiring interrupts, those will also override the order you specify here. For example:``n- if you enable Vicious Bee or Night Memory Match, it will interrupt gather to attempt these every night time even if you place these lower on the priority list.``n- if you enable Gather Interrupt for Quests or Bug Kills, it will interrupt gather to do these tasks every time they come off cool-down, even if you place them lower on the priority list.``n``nGenerally, the DEFAULT ORDER is recommended in most cases.","Priority list",0x40040)

	priorityGui["moveRegion"].move(0, 0, w-42, 30)
	priorityGui["close"].move(w-42, 4, 28, 28)
	for i,v in priorityList
		priorityGui["p" i].move(15, i*34+3, w-30, 30)
	priorityGui["Reset"].move(15, h-50, w-62, 30)
	priorityGui["ToolTip"].move(w-45, h-50, 30, 30)
	dm_priorityGui(movingItem?, mouseY?, drop?) {
		global priorityList
		local v,i
		;;Title Bar
		Gdip_GraphicsClear(G)
		Gdip_FillRoundedRectanglePath(G, pBrush := Gdip_CreateLineBrushFromRect(0, 0, w, h, 0x00000000, 0x78000000), 14, 6, w-16, h-16, 12), Gdip_DeleteBrush(pBrush)
		pBrush := Gdip_BrushCreateSolid(accentColors[1]), Gdip_FillRoundedRectanglePath(G, pBrush, 8, 0, w-16, 30, 12), Gdip_FillRectangle(G, pBrush, 8, 13, w-16, 20), Gdip_DeleteBrush(pBrush)
		Gdip_DrawImage(G, bitmaps["close"], w-42, 4)
		Gdip_TextToGraphics(G, "Priority List", "x23 y8 s17 cffffffff Bold","Arial", w-16, 30)

		;;Background
		Gdip_FillRectangle(G, pBrush := Gdip_BrushCreateSolid(backgroundColor), 8, 32, w-16, h-80), Gdip_FillRoundedRectanglePath(G, pBrush, 8, h-100, w-16, 84, 12),Gdip_DeleteBrush(pBrush)

		;;Check for update in priority list
		if IsSet(movingItem) && !IsSet(drop) {
			index := ((mouseY > priorityList.Length * 34+3) ? priorityList.Length*34+3 : mouseY < 44 ? 44 : mouseY) // 34
			Gdip_DrawLine(G , pPen:=Gdip_CreatePen(accentColors[1], 2), 15, (index*34+3), w-15,  (index*34+3)), Gdip_DeletePen(pPen)
		}
		if IsSet(drop) {
			index := ((mouseY > priorityList.Length * 34 + 3) ? priorityList.Length*34+3 : mouseY < 44 ? 44 : mouseY) // 34
			priorityList.InsertAt(index, priorityList.RemoveAt(ObjHasValue(priorityList, movingItem)))
		}
		lower := 0
		;;Priority List
		for i, v in priorityList {
			if IsSet(movingItem) && movingItem = v && !IsSet(drop) {
				lower := 1
				continue
			}
			groupx := 15, groupy := ((i-=lower)*34)+3, groupw := w-30, grouph := 30
			Gdip_FillRoundedRectangle(G, pBrush := Gdip_BrushCreateSolid(itemsColor), groupx, groupy, groupw, grouph, 8), Gdip_DeleteBrush(pBrush)
			Gdip_TextToGraphics(G, v, "x" groupx+8 " y" groupY + 7 " s15 cffffffff Bolder","Arial")
			Gdip_DrawLine(G, pPen := Gdip_CreatePen(accentColors[i+1], 3), groupw-20, groupy + 10, groupw-5, groupy + 10)
			Gdip_DrawLine(G, pPen, groupw-20, groupy + 15, groupw-5, groupy + 15)
			Gdip_DrawLine(G, pPen, groupw-20, groupy + 20, groupw-5, groupy + 20), Gdip_DeletePen(pPen)
		}
		if IsSet(movingItem) && !IsSet(drop) {
			groupy := (mouseY > priorityList.Length * 34+3) ? priorityList.Length * 34+3 : mouseY < 44 ? 44 : mouseY 
			Gdip_FillRoundedRectangle(G, pBrush := Gdip_BrushCreateSolid("0x99323942"), groupx, groupy, groupw, grouph, 8), Gdip_DeleteBrush(pBrush)
			Gdip_TextToGraphics(G, movingItem, "x" groupx+8 " y" groupY + 7 " s15 c99ffffff Bolder","Arial")
			Gdip_DrawLine(G, pPen := Gdip_CreatePen(accentColors[10], 3), groupw-20, groupy + 10, groupw-5, groupy + 10)
			Gdip_DrawLine(G, pPen, groupw-20, groupy + 15, groupw-5, groupy + 15)
			Gdip_DrawLine(G, pPen, groupw-20, groupy + 20, groupw-5, groupy + 20), Gdip_DeletePen(pPen)
		}
		Gdip_FillRoundedRectangle(G, pBrush := Gdip_BrushCreateSolid(accentColors[5]), 15, h-50, w-62, 30, 8)
		Gdip_FillRoundedRectangle(G, pBrush, w-45, h-50, 30, 30, 8), Gdip_DeleteBrush(pBrush)
		if (default := (priorityList[1] == defaultList[1] && priorityList[2] == defaultList[2] && priorityList[3] == defaultList[3] && priorityList[4] == defaultList[4] && priorityList[5] == defaultList[5] && priorityList[6] == defaultList[6] && priorityList[7] == defaultList[7] && priorityList[8] == defaultList[8]))
			Gdip_FillRoundedRectangle(G, pBrush := Gdip_BrushCreateSolid("0x50000000"), 17, h-48, w-66, 26, 8), Gdip_DeleteBrush(pBrush), priorityGui["Reset"].enabled := false
		else
			priorityGui["Reset"].enabled := true
		Gdip_TextToGraphics(G, "Reset", "x15 y" h-43 " s15 c" (default ? "FFCCCCCC" : "FFFFFFFF") " Bold Center","Arial", w-62)
		Gdip_TextToGraphics(G, "?", "x" w-45 " y" h-43 " s15 cFFFFFFFF Bold Center","Arial", 30)
		UpdateLayeredWindow(priorityGui.hwnd, hdc)
		OnMessage(0x201, WM_LBUTTONDOWN)
		OnExit(ExitFunc)
	}
	ObjHasValue(obj,value) {
		for q,o in obj
			if o = value
				return q
		return false
	}

	WM_LBUTTONDOWN(*) {
		global priorityList
		MouseGetPos ,,,&hCtrl,2
		if !hCtrl
			return
		switch priorityGui[hCtrl].name, 0 {
			case "moveRegion":
				PostMessage(0xA1, 2)
			case "close":
				ExitApp()
			case "Reset":
				priorityList := ["Night", "Mondo", "Planter", "Bugrun", "Collect", "QuestRotate", "Boost", "GoGather"]
				updateInt("priorityListNumeric", 12345678)
				dm_priorityGui()
			case "ToolTip":
				Msgbox("Priority List``r``n``r``nDrag and drop to reorder the priority list.``r``nPress Reset to reset the priority list back to default.``n``nNote:``n - The priority list will not override interrupts, e.g., for bug kills or vicious bee.``n - In one loop each task will be completed.``n - The DEFAULT priority is usually optimal for most players.","Priority List",0x40040)
			default:
				MouseGetPos(,&y)
				priorityGui.GetPos(,&wy)
				index := SubStr(priorityGui[hCtrl].name,2)
				offset := y - wy-(index*34+3)
				ReplaceSystemCursors("IDC_HAND")
				While GetKeyState("LButton", "P") {
					MouseGetPos(,&y)
					y-=offset + wy
					dm_priorityGui(priorityList[index], y)
				}
				ReplaceSystemCursors()
				dm_priorityGui(priorityList[index], y, 1)
				for k,v in priorityList
					out .= ObjHasValue(defaultList, v)
				updateInt("priorityListNumeric", out)
		}
	}
	ReplaceSystemCursors(IDC := "")
	{
		static IMAGE_CURSOR := 2, SPI_SETCURSORS := 0x57
			, SysCursors := Map(  "IDC_APPSTARTING", 32650
								, "IDC_ARROW"      , 32512
								, "IDC_CROSS"      , 32515
								, "IDC_HAND"       , 32649
								, "IDC_HELP"       , 32651
								, "IDC_IBEAM"      , 32513
								, "IDC_NO"         , 32648
								, "IDC_SIZEALL"    , 32646
								, "IDC_SIZENESW"   , 32643
								, "IDC_SIZENWSE"   , 32642
								, "IDC_SIZEWE"     , 32644
								, "IDC_SIZENS"     , 32645
								, "IDC_UPARROW"    , 32516
								, "IDC_WAIT"       , 32514 )
		if !IDC
			DllCall("SystemParametersInfo", "UInt", SPI_SETCURSORS, "UInt", 0, "UInt", 0, "UInt", 0)
		else
		{
			hCursor := DllCall("LoadCursor", "Ptr", 0, "UInt", SysCursors[IDC], "Ptr")
			for k, v in SysCursors
			{
				hCopy := DllCall("CopyImage", "Ptr", hCursor, "UInt", IMAGE_CURSOR, "Int", 0, "Int", 0, "UInt", 0, "Ptr")
				DllCall("SetSystemCursor", "Ptr", hCopy, "UInt", v)
			}
		}
	}
	UpdateInt(name, value)
	{
		IniWrite value, "settings\dm_config.ini", "settings", name
		if WinExist("diablo_macro.ahk ahk_class AutoHotkey")
			PostMessage 0x5552, 366, value
		if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
			PostMessage 0x5552, 366, value
	}

	ExitFunc(*)
	{
		PriorityGui.Destroy()
		try Gdip_Shutdown(pToken)
		ReplaceSystemCursors()
	}
	'
	)
	exec := ComObject("WScript.Shell")
			.exec('"' exe_path64 '" /script /force *')
	exec.StdIn.Write(dm_ThemeScript(script)), exec.StdIn.Close()

	return (PGUIPID := exec.ProcessID)
}
; closes the priority list window, if it is open
dm_closePriorityList() {
	global PGUIPID
	if (IsSet(PGUIPID) && PGUIPID && ProcessExist(PGUIPID) && InStr(ProcessGetName(PGUIPID), "AutoHotkey"))
		try ProcessClose(PGUIPID)
	PGUIPID := 0
}
dm_copyDebugLog(param:="", *) {
	static os_version := "", processorName := "", RAMAmount := 0
	, robloxtype:="", robloxpath:=""

	fromRC := (param is number && param = 1)

	SetCursor("IDC_APPSTARTING")

	debugReport :=
	(
	'``````md
	<Mk.39 Macro Debug>'
	header("PC Info", "`n")
	PcInfo()

	header("Macro Info")
	MacroInfo()

	header("Roblox Info")
	RobloxInfo()
	
	header("Detected Problems")
	DetectedProblems()

	header("Recent Issues")
	RecentIssues()
	'``````'
	)
	A_Clipboard := debugReport
	SetCursor("") ;reset back
	if !fromRC
		MsgBox("Copied Debug report to your clipboard.", "Copy Debug Logs", "T10 Iconi")

	return 1

	;formatters
	header(text, newlines:="`n`n") => newlines "# " text
	point(label, text) => "`n- " label ": " text
	path(text) => "``" text "``"
 
	PcInfo(){
		static DisplayScale := Map(
		96, 100,
		120, 125,
		144, 150,
		192, 200
		)
		if fromRC {
			return 
			(
			'%OS%'
			point("Resolution", A_ScreenWidth 'x' A_ScreenHeight ' (' DisplayScale[A_ScreenDPI] '%)')
			'%CPU% %RAM%'
			)
		}
		winmgmts := ComObjGet("winmgmts:")
		if (!os_version) {
			for objItem in winmgmts.ExecQuery("SELECT * FROM Win32_OperatingSystem")
				os_version := Trim(StrReplace(StrReplace(StrReplace(StrReplace(objItem.Caption, "Microsoft"), "Майкрософт"), "مايكروسوفت"), "微软"))
		}
		if (!processorName){
			for objItem in winmgmts.ExecQuery("SELECT * FROM Win32_Processor")
				processorName := Trim(objItem.Name)
		}
		if (!RAMAmount) {
			MEMORYSTATUSEX := Buffer(64,0)
			NumPut("uint", 64, MEMORYSTATUSEX)
			DllCall("kernel32\GlobalMemoryStatusEx", "ptr", MEMORYSTATUSEX)
			RAMAmount := Round(NumGet(MEMORYSTATUSEX, 8, "int64") / 1073741824, 1)
		}

		return
		(
		point("OS", os_version ' (' (A_Is64bitOS ? '64-bit' : '32-bit') ')')
		point("Resolution", A_ScreenWidth 'x' A_ScreenHeight ' (' DisplayScale[A_ScreenDPI] '%)')
		. (processorName ? point("CPU", processorName) : '')
		. (RAMAmount ? point("RAM", RAMAmount ' GB') : '')
		)
	}
	MacroInfo(){
		return 
		(
			point("AHK Version", A_AhkVersion (A_AhkPath = A_WorkingDir '\submacros\AutoHotkey32.exe' ? ' (built-in)' : ' (installed)'))
			point("Mk.39 Macro Version", VersionID ' (based on Natro Macro v1.1.2)')	
			point("Installation Path", path(StrReplace(A_WorkingDir, EnvGet("USERPROFILE"), '%USERPROFILE%')))
		)
	}
	RobloxInfo(){
		robloxtype := dm_DetectRobloxType()
		robloxpath := ""
		if robloxtype = RobloxTypes.UWP
			robloxpath := dm_GetRobloxUWPPath()
		else
			robloxpath := dm_GetRobloxWebPath()
		if robloxpath 
			robloxpath := Trim(StrReplace(StrReplace(StrReplace(robloxpath, EnvGet("USERPROFILE"), '%USERPROFILE%'), '%1', ''), '"', ''))
		return 
		(
			(robloxpath ? point("Path", path(robloxpath)) : '')
			point("Default app", robloxtype)
		)
	}
	DetectedProblems(){
		try static remoteDesktopMinimize := RegRead("HKLM\Software\Microsoft\Terminal Server Client", "RemoteDesktop_SuppressWhenMinimized")
		problems := 0
		return (
			checkProblem((A_ScreenDPI != 96), 'Display scale is not set to 100%')
			checkProblem((robloxtype = RobloxTypes.NotFound || robloxtype = RobloxTypes.Custom), 'Roblox not found or using a custom install')
			checkProblem((robloxtype = RobloxTypes.Bootstrapper), 'Using custom bootstrapper (e.g. Bloxstrap), check config')
			checkProblem((A_ScreenHeight <= 600) || (A_ScreenWidth <= 1300), 'Low screen resolution')
			checkProblem((offsetfail ?? 0), 'Recent y-offset fail')
			checkProblem((InStr(EnvGet("SESSIONNAME"), "RDP") && remoteDesktopMinimize != 2), 'Minimizing remote desktop connection will cause Mk.39 Macro to break')
			checkProblem(((DllCall("GetSystemMetrics", "int", 94)) & 0x40 && DllCall("GetSystemMetrics", "int", 95) >= 2), 'Touchscreen is enabled')
			checkProblem((robloxtype = RobloxTypes.UWP), 'Using UWP Roblox, it is currently unsupported for this Mk.39 Macro version')
			checkProblem((HideErrors = 0), 'Error hiding is disabled')

			(problems = 0 ? '`n<None>' : '`n`n> Total: ' problems)
		)
		checkProblem(condition, text) => ((condition) ? ('`r`n' (++problems) '. ' text) : '')
	}
	RecentIssues(){
		if (DebugLogEnabled = 0)
			return '`n<Debugging disabled>'
		latestDebuglog := FileRead('.\settings\debug_log.txt')
		latestLogs := SubStr(latestDebugLog, ((pos := InStr(latestDebuglog, '`n', 0, -1, -250)) ? pos : 1))
		issues := '', totalissues := 0

		loop parse latestLogs, '`r`n' {
			if InStr(A_LoopField, 'Error') || InStr(A_LoopField, 'Warning') || InStr(A_LoopField, 'Failed'){
				issues .= A_LoopField '`n'
				if ++totalissues > 10	
					break
			}
		}
		if !issues
			return '`n<None>'

		return '`n' issues '`n> Total: ' totalissues
	}
}

robloxFPSGui(*) {
	global fpsUnlockerGui
	if isSet(fpsUnlockerGui) && fpsUnlockerGui is Gui
		fpsUnlockerGui.destroy()
	fpsUnlockerGui := UiGui("+AlwaysOnTop -MinimizeBox +Owner" MainGui.Hwnd, "FPS Unlocker")
	fpsUnlockerGui.SetFont("s8 cDefault Norm", "Tahoma")
	fpsUnlockerGui.AddText("vWebFPSCountLabel w100 x5 Disabled", "Web Roblox FPS")
	fpsUnlockerGui.AddText("vWebFPSCountEdit yp xp+100 w50 Right Disabled")
	fpsUnlockerGui.AddUpDown("vWebFPSCount Range15-1000 Disabled", 60)
	fpsUnlockerGui.AddText("vUWPFPSCountLabel w100 x5 Disabled", "UWP Roblox FPS")
	fpsUnlockerGui.AddText("vUWPFPSCountEdit yp xp+100 w50 Right Disabled")
	fpsUnlockerGui.AddUpDown("vUWPFPSCount Range15-1000 Disabled", 60)
	fpsUnlockerGui.AddButton("vApply x5 yp+20 w140 Disabled","Apply").OnEvent("Click", (*) => WriteFPSCounts())
	fpsUnlockerGui.Add("Button", "xp+140 yp w12", "?").OnEvent("Click", dm_FPSUnlockerHelp)
	fpsUnlockerGui.Show("w150 h60")
	uwpxml := webxml := ""
	uwpfps := webfps := 60
	for robloxtype in [RobloxTypes.Web, RobloxTypes.UWP] {
		xmlpath := dm_LocateRobloxSettingsXML(robloxtype)
		if (!xmlpath || !RegExMatch(FileRead(xmlpath), "<int name=`"FramerateCap`">(-?\d+)</int>", &match))
			continue
		fps := match[1] = "-1" ? 60 : Integer(match[1])
		isweb := (robloxtype = RobloxTypes.Web)
		prefix := isweb ? "Web" : "UWP"
		fpsUnlockerGui[prefix "FPSCount"].Value := fps
		fpsUnlockerGui[prefix "FPSCountLabel"].Enabled := 1
		fpsUnlockerGui[prefix "FPSCountEdit"].Enabled := 1
		fpsUnlockerGui[prefix "FPSCount"].Enabled := 1
		fpsUnlockerGui["Apply"].Enabled := 1
		%prefix%xml := xmlpath, %prefix%fps := fps
	}
	WriteFPSCounts() {
		if fpsUnlockerGui["WebFPSCount"].Value < 25 && fpsUnlockerGui["WebFPSCount"].Value != webfps
			|| fpsUnlockerGui["UWPFPSCount"].Value < 25 && fpsUnlockerGui["UWPFPSCount"].Value != uwpfps
			if MsgBox('An FPS count of less than 25 is not recommended`nAre you sure you want to proceed?', , 0x40134) != "Yes"
				return
		for robloxtype, xmlpath in Map(RobloxTypes.Web, webxml, RobloxTypes.UWP, uwpxml) {
			if !xmlpath
				continue
			prefix := (robloxtype = RobloxTypes.Web) ? "Web" : "FPS"
			newfps := fpsUnlockerGui[prefix "FPSCount"].Value
			newfpsxml := (newfps = 60) ? "-1" : newfps
			oldfps := (robloxtype = RobloxTypes.Web) ? webfps : uwpfps
			if newfps = oldfps
				continue
			if robloxtype = RobloxTypes.Web {
				while WinExist("ahk_exe RobloxPlayerBeta.exe") || WinExist("ahk_exe ApplicationFrameHost.exe")
					if MsgBox("Please close Web Roblox before applying FPS changes.", , 0x40135) != "Retry"
						continue 2 
			} else {
				while WinExist("ahk_exe ApplicationFrameHost.exe")
					if MsgBox("Please close UWP Roblox before applying FPS changes.", , 0x40135) != "Retry"
						continue 2 
			}
			try {
				xml := FileRead(xmlpath)
				xml := RegExReplace(
					xml,
					"<int name=`"FramerateCap`">-?\d+</int>",
					"<int name=`"FramerateCap`">" newfpsxml "</int>"
				)
				FileDelete(xmlpath)
				FileAppend(xml, xmlpath)
			}
			catch {
				MsgBox(
					"Failed to write FPS settings to " robloxtype " Roblox settings file.`nSupposed path: "
					StrReplace(xmlpath, EnvGet("USERPROFILE"), "%USERPROFILE%")
					, , 0x40030
				)
				continue
			}
			MsgBox(robloxtype " Roblox FPS limit has been set to " ((newfps = "-1") ? "60" : newfps) "", , 0x40040)
			%prefix%fps = newfps
		}
	}
}
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
