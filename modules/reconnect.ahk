/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_Move(MoveTime, MoveKey1, MoveKey2:="None"){
	PrevKeyDelay:=A_KeyDelay
	SetKeyDelay 5
	Send "{" MoveKey1 " down}"
	if(MoveKey2!="None")
		Send "{" MoveKey2 " down}"
	DllCall("Sleep","UInt",MoveTime)
	Send "{" MoveKey1 " up}"
	if(MoveKey2!="None")
		Send "{" MoveKey2 " up}"
	SetKeyDelay PrevKeyDelay
}
CloseRoblox()
{
	; if roblox exists, activate it and send Esc+L+Enter
	if (hwnd := GetRobloxHWND())
	{
		GetRobloxClientPos(hwnd)
		if (windowHeight >= 500) ; requirement for L to activate "Leave"
		{
			ActivateRoblox()
			PrevKeyDelay := A_KeyDelay
			SetKeyDelay 250+KeyDelay
			send "{" SC_Esc "}{" SC_L "}{" SC_Enter "}"
			SetKeyDelay PrevKeyDelay
		}
		; close the game window only, never another window with Roblox in its title (e.g. a browser tab)
		try WinClose "ahk_id " hwnd
		Sleep 500
		try WinClose "ahk_id " hwnd
		Sleep 4500 ;Delay to prevent Roblox Error Code 264
	}
	; kill any remnant processes
	DllCall("ProcessIdToSessionId", "UInt", DllCall("GetCurrentProcessId"), "UInt*", &session := 0)
	try
	{
		for p in ComObjGet("winmgmts:").ExecQuery("SELECT * FROM Win32_Process WHERE Name LIKE '%Roblox%' OR CommandLine LIKE '%ROBLOXCORPORATION%'")
			if (p.SessionId = session) ; not the Roblox of another Windows account that is logged in at the same time
				ProcessClose p.ProcessID
	}
	catch as e ; the list of programs isn't there on every Windows, for example when its service is off
		dm_NoteError(e)
	dm_FixRobloxSettings()
}
DisconnectCheck(testCheck := 0)
{
	global LastClock, LastGingerbread, HiveSlot, PrivServer, TotalDisconnects, SessionDisconnects, ReconnectMethod, PublicFallback, resetTime
		, PlanterName1, PlanterName2, PlanterName3, PlanterHarvestTime1, PlanterHarvestTime2, PlanterHarvestTime3
		, MacroState, ReconnectDelay
		, FallbackServer1, FallbackServer2, FallbackServer3, beesmasActive
	static ServerLabels := Map(0,"Public Server", 1,"Private Server", 2,"Fallback Server 1", 3,"Fallback Server 2", 4,"Fallback Server 3")

	; return if not disconnected or crashed
	if ((hwnd := GetRobloxHWND()) && dm_IsMinimised(hwnd))
		try WinRestore "ahk_id " hwnd
	ActivateRoblox(1)
	GetRobloxClientPos()
	if ((windowWidth > 0) && !WinExist("Roblox Crash")) {
		pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2 "|" windowY+windowHeight//2 "|200|80")
		if (Gdip_ImageSearch(pBMScreen, bitmaps["disconnected"], , , , , , 2) != 1) {
			Gdip_DisposeImage(pBMScreen)
			return 0
		}
		Gdip_DisposeImage(pBMScreen)
	}

	; end any residual movement and set reconnect start time
	Click "Up"
	dm_endWalk()
	ReconnectStart := nowUnix()
	dm_updateAction("Reconnect")

	; wait for any requested delay time (e.g. from remote control or daily reconnect)
	if (ReconnectDelay) {
		dm_setStatus("Waiting", ReconnectDelay " seconds before Reconnect")
		Sleep 1000*ReconnectDelay
		ReconnectDelay := 0
	}
	else if (MacroState = 2) {
		TotalDisconnects:=TotalDisconnects+1
		SessionDisconnects:=SessionDisconnects+1
		PostSubmacroMessage("StatMonitor", 0x5555, 6, 1)
		IniWrite TotalDisconnects, "settings\dm_config.ini", "Status", "TotalDisconnects"
		IniWrite SessionDisconnects, "settings\dm_config.ini", "Status", "SessionDisconnects"
		dm_setStatus("Disconnected", "Reconnecting")
	}

	; obtain link codes from Private Server and Fallback Server links
	PossibleServers := Map()
	for index,server in ["PrivServer", "FallbackServer1", "FallbackServer2", "FallbackServer3"] {
		if (%server% && (StrLen(%server%) > 0)) {
			(PossibleServers[index] := Map()).CaseSense := 0, PossibleServers[index]["link"] := %server% ;httplink used for browser reconnect
			if RegexMatch(%server%, "i)(?<=privateServerLinkCode=)(.{32})", &linkCode)
				PossibleServers[index]["code"] := linkCode[0], PossibleServers[index]["type"] := "LinkCode"
			else if RegexMatch(%server%, "i)(?<=share\?code=)(.{32})(?=&type=Server)", &ShareCode)
				PossibleServers[index]["code"] :=  ShareCode[0], PossibleServers[index]["type"] := "ShareCode"
			else
				dm_setStatus("Error", ServerLabels[index] " Invalid")
		}
	}
	; public server
	PossibleServers[0] := Map("type", "None", "code", "")

	; main reconnect loop
	usingBrowser := false
	Loop {
		;Decide Server
		server := ((A_Index <= 20) && PossibleServers.Has(n := (A_Index-1)//5 + 1)) ? n : ((PublicFallback = 0) && (n := ObjMinIndex(PossibleServers))) ? n : 0
		;tooltip(reconnect_debug := "server: " server "(" ServerLabels[server] " : " PossibleServers[server]["type"] "): [" A_Index "]`n" PossibleServers[server]["code"])
		;Wait For Success
		i := A_Index, success := 0
		Loop 5 {
			;Close browser tabs if browser was used
			if usingBrowser
				CloseBrowserTabs()
			usingBrowser := false
			;START
			switch (ReconnectMethod = "Browser") ? 0 : Mod(i, 5) {
				case 1,2:
				;Close Roblox
				CloseRoblox()
				;Run Server Deeplink
				dm_setStatus("Attempting", ServerLabels[server])
				RunDeeplink(PossibleServers[server]["type"], PossibleServers[server]["code"])

				case 3,4:
				;Run Server Deeplink (without closing)
				dm_setStatus("Attempting", ServerLabels[server])
				RunDeeplink(PossibleServers[server]["type"], PossibleServers[server]["code"])

				default:
				if server {
					;Close Roblox
					CloseRoblox()
					;Run Server Link (legacy method w/ browser)
					dm_setStatus("Attempting", ServerLabels[server] " (Browser)")
					RunBrowser(PossibleServers[server]["link"])
					usingBrowser := true
				} else {
					;Close Roblox
					(i = 1) && CloseRoblox()
					;Run Server Link (spam deeplink method)
					RunDeeplink()
				}
			}
			;STAGE 1 - wait for Roblox window
			Loop 240 {
				if GetRobloxHWND() {
					ActivateRoblox()
					dm_setStatus("Detected", "Roblox Open")
					break
				}
				if (A_Index = 240) {
					dm_setStatus("Error", "No Roblox Found`nRetry: " i)
					break 2
				}
				Sleep 1000 ; timeout 4 mins, wait for any Roblox update to finish
			}
			;STAGE 2 - wait for loading screen (or loaded game)
			opened := 0
			Loop 180 {
				ActivateRoblox()
				switch dm_GameState(&method) {
					case "none":
					dm_setStatus("Warning", "Roblox closed during Reconnect")
					continue 2

					case "minimised":
					try WinRestore "ahk_id " GetRobloxHWND()

					case "loading":
					dm_setStatus("Detected", "Game Open")
					opened := 1
					break

					case "loaded":
					dm_setStatus("Detected", "Game Loaded`nSeen by: " method)
					success := 1
					break 2

					case "disconnected":
					dm_setStatus("Warning", "Disconnected during Reconnect")
					continue 2
				}
				Sleep 1000 ; timeout 3 mins, slow loading
			}
			if !opened {
				(Mod(i, 25) = 1) && dm_SaveDiagnostics("game-not-recognised")
				dm_setStatus("Error", "No BSS Found`nRetry: " i)
				break
			}
			;STAGE 3 - wait for loaded game (the loading screen going away counts, as long as Roblox is still there)
			gone := 0
			Loop 180 {
				ActivateRoblox()
				switch dm_GameState(&method) {
					case "none":
					dm_setStatus("Warning", "Roblox closed during Reconnect")
					continue 2

					case "minimised":
					try WinRestore "ahk_id " GetRobloxHWND()

					case "disconnected":
					dm_setStatus("Warning", "Disconnected during Reconnect")
					continue 2

					case "loading":
					gone := 0

					case "loaded":
					dm_setStatus("Detected", "Game Loaded`nSeen by: " method)
					success := 1
					break 2

					case "unknown":
					if (++gone >= 3) {
						dm_setStatus("Detected", "Game Loaded`nSeen by: loading screen ended")
						success := 1
						break 2
					}
				}
				Sleep 1000 ; timeout 3 mins, slow loading
			}
			dm_SaveDiagnostics("load-timeout")
			dm_setStatus("Error", "BSS Load Timeout`nRetry: " i)
			break
		}

		;Repeated failures: wait longer between attempts
		if (!success && (wait := dm_ReconnectWait(i))) {
			dm_setStatus("Waiting", wait " seconds before next Reconnect attempt")
			Sleep 1000*wait
		}

		;Successful Reconnect
		if (success = 1)
		{
			if usingBrowser
				CloseBrowserTabs(), Sleep(1000) ;addition sleep, prevent not tabbing back to roblox
			ActivateRoblox()
			GetRobloxClientPos()
			MouseMove windowX + windowWidth//2, windowY + windowHeight//2
			duration := DurationFromSeconds(ReconnectDuration := (nowUnix() - ReconnectStart), "mm:ss")
			dm_setStatus("Completed", "Reconnect`nTime: " duration " - Attempts: " i)
			Sleep 500

			dm_ClaimWaitSet("Clock", nowUnix()+3600) ; the Wealth Clock can be used after an hour in the server
			if (beesmasActive)
			{
				LastGingerbread += ReconnectDuration ? ReconnectDuration : 300
				IniWrite LastGingerbread, "settings\dm_config.ini", "Collect", "LastGingerbread"
			}
			Loop 3 {
				PlanterHarvestTime%A_Index% += PlanterName%A_Index% ? (ReconnectDuration ? ReconnectDuration : 300) : 0
				IniWrite PlanterHarvestTime%A_Index%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" A_Index
			}

			if (server > 1) ; swap PrivServer and FallbackServer - original PrivServer probably has an issue
			{
				n := server - 1
				temp := PrivServer, PrivServer := FallbackServer%n%, FallbackServer%n% := temp
				MainGui["PrivServer"].Value := PrivServer
				MainGui["FallbackServer" n].Value := FallbackServer%n%
				IniWrite PrivServer, "settings\dm_config.ini", "Settings", "PrivServer"
				IniWrite FallbackServer%n%, "settings\dm_config.ini", "Settings", "FallbackServer" n
				PostSubmacroMessage("Status", 0x5553, 10, 6)
			}
			PostSubmacroMessage("Status", 0x5552, 221, (server = 0))

			if (testCheck || (dm_claimHiveSlot() = 1))
				return 1
		}

		RunDeeplink(type:="", code:=""){
			switch type {
				case "LinkCode":
					try Run '"roblox://placeID=1537690962&linkcode=' code '"'
				case "ShareCode":
					try Run '"roblox://navigation/share_links?code=' code '&type=Server"'
				default:
					try Run '"roblox://placeID=1537690962"'
			}
		}

		RunBrowser(url){
			static cmd := Buffer(512), init := (DllCall("shlwapi\AssocQueryString", "Int",0, "Int",1, "Str","http", "Str","open", "Ptr",cmd.Ptr, "IntP",512),
			DllCall("Shell32\SHEvaluateSystemCommandTemplate", "Ptr",cmd.Ptr, "PtrP",&pEXE:=0,"Ptr",0,"PtrP",&pPARAMS:=0))
			, exe := (pEXE > 0) ? StrGet(pEXE) : ""
			, params := (pPARAMS > 0) ? StrGet(pPARAMS) : ""

			;seems like ShellRun is less consistent
			if ((StrLen(exe) > 0) && (StrLen(params) > 0)) {
				ShellRun(exe, StrReplace(params, "%1", url))
				;tooltip(reconnect_debug . "`nShellRun")
			}
			else {
				Run('"' url '"')
				;tooltip(reconnect_debug . "`nRun")
			}
		}

		CloseBrowserTabs(){
			for hwnd in WinGetList(,, "Program Manager")
			{
				p := WinGetProcessName("ahk_id " hwnd)
				if !(p ~= "i)^(chrome|msedge|firefox|zen|brave|opera|vivaldi|librewolf|waterfox|arc)\.exe$")
					continue ; only browsers
				title := WinGetTitle("ahk_id " hwnd)
				if (title = "")
					continue ; skip empty title windows
				s := WinGetStyle("ahk_id " hwnd)
				if ((s & 0x8000000) || !(s & 0x10000000))
					continue ; skip NoActivate and invisible windows
				s := WinGetExStyle("ahk_id " hwnd)
				if ((s & 0x80) || (s & 0x40000) || (s & 0x8))
					continue ; skip ToolWindow and AlwaysOnTop windows
				try
				{
					WinActivate "ahk_id " hwnd
					Sleep 500
					if WinActive("ahk_id " hwnd)
						SendEvent "^{w}"
				}
				break
			}
		}
	}
}
/*
ShellRun by Lexikos
	requires: AutoHotkey v1.1
	license: http://creativecommons.org/publicdomain/zero/1.0/
Credit for explaining this method goes to BrandonLive:
http://brandonlive.com/2008/04/27/getting-the-shell-to-run-an-application-for-you-part-2-how/

Shell.ShellExecute(File [, Arguments, Directory, Operation, Show])
http://msdn.microsoft.com/en-us/library/windows/desktop/gg537745
*/
;Note might have to use for deeplinking if we have roblox admin issues
ShellRun(prms*)
{
	shellWindows := ComObject("Shell.Application").Windows
	desktop := shellWindows.FindWindowSW(0, 0, 8, 0, 1) ; SWC_DESKTOP, SWFO_NEEDDISPATCH

	; Retrieve top-level browser object.
	tlb := ComObjQuery(desktop,
		"{4C96BE40-915C-11CF-99D3-00AA004AE837}", ; SID_STopLevelBrowser
		"{000214E2-0000-0000-C000-000000000046}") ; IID_IShellBrowser

	; IShellBrowser.QueryActiveShellView -> IShellView
	ComCall(15, tlb, "ptr*", sv := ComValue(13, 0)) ; VT_UNKNOWN

	; Define IID_IDispatch.
	NumPut("int64", 0x20400, "int64", 0x46000000000000C0, IID_IDispatch := Buffer(16))

	; IShellView.GetItemObject -> IDispatch (object which implements IShellFolderViewDual)
	ComCall(15, sv, "uint", 0, "ptr", IID_IDispatch, "ptr*", sfvd := ComValue(9, 0)) ; VT_DISPATCH

	; Get Shell object.
	shell := sfvd.Application

	; IShellDispatch2.ShellExecute
	shell.ShellExecute(prms*)
}
dm_claimHiveSlot(){
	global KeyDelay, FwdKey, RightKey, LeftKey, BackKey, ZoomOut, HiveSlot, HiveConfirmed, SC_E, SC_Esc, SC_R, SC_Enter, bitmaps
	GetBitmap() {
		pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
		loop 20 {
			for , bitmap in bitmaps["FriendJoin"] {
				if (Gdip_ImageSearch(pBMScreen, bitmap, , , , , , 6) = 1) {
					Gdip_DisposeImage(pBMScreen)
					MouseMove windowX+windowWidth//2-3, windowY+24
					Click
					MouseMove windowX+350, windowY+offsetY+100
					Sleep 500
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
				}
			}
		}
		return pBMScreen
	}

	DetectHiveslots := 1
	Loop 5
	{
		ActivateRoblox()
		hwnd := GetRobloxHWND()
		offsetY := GetYOffset(hwnd)
		GetRobloxClientPos(hwnd)
		MouseMove windowX+350, windowY+offsetY+100

		;reset
		if (A_Index > 1)
		{
			resetTime:=nowUnix()
			PostSubmacroMessage("background", 0x5554, 1, resetTime)
			ActivateRoblox()
			PrevKeyDelay := A_KeyDelay
			SetKeyDelay 250+KeyDelay
			dm_PressReset()
			SetKeyDelay PrevKeyDelay
			n := 0
			while ((n < 2) && (A_Index <= (n ? 80 : 25)))
			{
				Sleep 100
				GetRobloxClientPos(hwnd)
				pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|50")
				n += (Gdip_ImageSearch(pBMScreen, bitmaps["emptyhealth"], , , , , , 10) = (n = 0))
				Gdip_DisposeImage(pBMScreen)
			}
			Sleep 1000
		}

		; detect unclaimed hive slots.
		if DetectHiveslots {
			preferred := (ClaimMethod = "Detect") ? 0 : HiveSlot
			if ClaimMethod = "Detect" {
				slots := dm_detectHiveSlots()
				for i, slot in slots {
					if (HiveSlot = slot.HiveSlot && slot.Claimed = "Empty") {
						preferred := HiveSlot
						break
					}
				}

				if (!preferred) {
					for i, slot in slots {
						if (slot.Claimed = "Empty") {
							preferred := slot.HiveSlot
							break
						}
					}
				}
			}
			if (preferred) {
				movement := dm_spawnMoveTo(slotMove[preferred])
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T20 L"
				dm_endWalk()
				sleep 500
				pBMScreen := GetBitmap()
				if (Gdip_ImageSearch(pBMScreen, bitmaps["claimhive"], , , , , , 2, , 6) = 1) {
					Gdip_DisposeImage(pBMScreen)
					Send "{" SC_E " down}"
					sleep 100
					Send "{" SC_E " up}"
					HiveConfirmed := 1
					HiveSlot := preferred
					MainGui["HiveSlot"].Text := HiveSlot
					IniWrite HiveSlot, "settings\dm_config.ini", "Settings", "HiveSlot"
					dm_setStatus("Claimed", "Hive Slot " HiveSlot)
					MouseMove windowX+350, windowY+offsetY+100
					return 1
				}
				Gdip_DisposeImage(pBMScreen)
			}
			DetectHiveslots := 0
			continue
		}

		; old system
		
		;go to slot 1
		Sleep 500
		GetRobloxClientPos(hwnd)
		MouseMove windowX+350, windowY+offsetY+100
		send "{" ZoomOut " 8}"

		movement :=
		(
		'Send "{' RightKey ' down}"
		Walk(4)
		Send "{' FwdKey ' down}"
		Walk(20)
		Send "{' RightKey ' up}{' FwdKey ' up}"'
		)
		dm_createWalk(movement)
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T20 L"
		dm_endWalk()

		;check slots 1 to old HiveSlot
		slots := Map()
		movement := dm_Walk(9.2, LeftKey)
		Loop HiveSlot
		{
			if (A_Index > 1)
			{
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T20 L"
				dm_endWalk()
			}

			Sleep 500
			pBMScreen := GetBitmap()
			if (Gdip_ImageSearch(pBMScreen, bitmaps["claimhive"], , , , , , 2, , 6) = 1)
				slots[A_Index] := 1
			Gdip_DisposeImage(pBMScreen)
		}

		if (slots.Has(HiveSlot) && (slots[HiveSlot] = 1))
			break
		else
		{
			if ((slot := ObjMinIndex(slots)) > 0)
			{
				movement := dm_Walk((HiveSlot - slot) * 9.2, RightKey)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T20 L"
				dm_endWalk()

				Sleep 500
				pBMScreen := GetBitmap()
				if (Gdip_ImageSearch(pBMScreen, bitmaps["claimhive"], , , , , , 2, , 6) = 1) {
					Gdip_DisposeImage(pBMScreen)
					HiveSlot := slot
					break
				}
				Gdip_DisposeImage(pBMScreen)
			}
			else {
				Loop (6 - HiveSlot)
				{
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T20 L"
					dm_endWalk()

					Sleep 500
					pBMScreen := GetBitmap()
					if (Gdip_ImageSearch(pBMScreen, bitmaps["claimhive"], , , , , , 2, , 6) = 1) {
						Gdip_DisposeImage(pBMScreen)
						HiveSlot += A_Index
						break 2
					}
					Gdip_DisposeImage(pBMScreen)
				}
			}
		}

		dm_setStatus("Failed", "Claim Hive Slot" ((A_Index > 1) ? (" (Attempt " A_Index ")") : ""))
		if (A_Index = 5)
			return 0
	}

	dm_SendInput "{" SC_E " down}"
	Sleep 100
	dm_SendInput "{" SC_E " up}"
	HiveConfirmed := 1
	;update hive slot
	MainGui["HiveSlot"].Text := HiveSlot
	IniWrite HiveSlot, "settings\dm_config.ini", "Settings", "HiveSlot"
	dm_setStatus("Claimed", "Hive Slot " HiveSlot)
	MouseMove windowX+350, windowY+offsetY+100

	return 1
}
dm_activeHoney(){
	global HiveBees, GameFrozenCounter
	if (hwnd := GetRobloxHWND()) {
		GetRobloxClientPos(hwnd)
		offsetY := GetYOffset(hwnd)
		x1 := windowX + windowWidth//2 - 90
		y1 := windowY + offsetY
		try
			result := PixelSearch(&bx2, &by2, x1, y1, x1+70, y1+34, 0xFFE280, 20)
		catch
			result := 0
		if (result = 1){
			GameFrozenCounter:=0
			return 1
		} else {
			if(HiveBees<25){
				x1 := windowX + windowWidth//2 + 210
				y1 := windowY + offsetY
				try
					result := PixelSearch(&bx2, &by2, x1, y1, x1+70, y1+34, 0xFFFFFF, 20)
				catch
					result := 0
				return result
			} else {
				return 0
			}
		}
	} else {
		return 0
	}
}
