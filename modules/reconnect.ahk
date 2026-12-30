dm_Move(time, key, second := "None") {
	local before := A_KeyDelay, both := (second = "None") ? [key] : [key, second], one
	SetKeyDelay 5
	for one in both
		Send "{" one " down}"
	DllCall("Sleep", "UInt", time)
	for one in both
		Send "{" one " up}"
	SetKeyDelay before
}
CloseRoblox() {
	global windowHeight, KeyDelay, SC_Esc, SC_L, SC_Enter
	local hwnd, before, mine := 0, process
	if (hwnd := dm_Game()) {
		dm_GamePlace(hwnd)
		if (windowHeight >= 500) {
			dm_GameFront()
			before := A_KeyDelay
			SetKeyDelay 250 + KeyDelay
			Send "{" SC_Esc "}{" SC_L "}{" SC_Enter "}"
			SetKeyDelay before
		}
		Loop 2 {
			try WinClose "ahk_id " hwnd
			Sleep (A_Index = 1) ? 500 : 4500
		}
	}
	DllCall("ProcessIdToSessionId", "UInt", ProcessExist(), "UInt*", &mine)
	try {
		for process in ComObjGet("winmgmts:").ExecQuery("SELECT ProcessId, SessionId FROM Win32_Process WHERE Name LIKE '%Roblox%' OR CommandLine LIKE '%RobloxCorporation%'")
			if (process.SessionId = mine)
				ProcessClose process.ProcessId
	} catch as e
		dm_NoteError(e)
	dm_FixRobloxSettings()
}
DisconnectCheck(testing := 0) {
	global
	local began, servers, nr, try_, result, seconds
	if !dm_GameGone()
		return 0
	Click "Up"
	dm_endWalk()
	began := nowUnix()
	dm_updateAction("Reconnect")
	if ReconnectDelay {
		dm_setStatus("Waiting", ReconnectDelay " seconds before Reconnect")
		seconds := ReconnectDelay, ReconnectDelay := 0
		Sleep 1000 * seconds
	} else if (MacroState = 2) {
		TotalDisconnects++, SessionDisconnects++
		PostSubmacroMessage("StatMonitor", 0x5555, 6, 1)
		IniWrite TotalDisconnects, "settings\dm_config.ini", "Status", "TotalDisconnects"
		IniWrite SessionDisconnects, "settings\dm_config.ini", "Status", "SessionDisconnects"
		dm_setStatus("Disconnected", "Reconnecting")
	}
	servers := dm_Servers()
	Loop {
		try_ := A_Index, nr := dm_ServerFor(try_, servers)
		result := dm_JoinServer(try_, servers[nr])
		if !result {
			if (seconds := dm_ReconnectWait(try_)) {
				dm_setStatus("Waiting", seconds " seconds before next Reconnect attempt")
				Sleep 1000 * seconds
			}
			continue
		}
		dm_AfterReconnect(nr, nowUnix() - began, try_)
		if (testing || dm_claimHiveSlot())
			return 1
	}
}
dm_GameGone() {
	global windowX, windowY, windowWidth, windowHeight, bitmaps
	local hwnd := dm_Game(), view, said
	if (hwnd && dm_IsMinimised(hwnd))
		try WinRestore "ahk_id " hwnd
	dm_GameFront(1)
	dm_GamePlace()
	if (windowWidth <= 0 || WinExist("Roblox Crash"))
		return 1
	return dm_GameSaysGone()
}
dm_Servers() {
	global PrivServer, FallbackServer1, FallbackServer2, FallbackServer3
	local servers := Map(0, {name: "Public Server", link: "", address: "roblox://placeID=1537690962"}), nr, link, code, name
	for nr, link in [PrivServer, FallbackServer1, FallbackServer2, FallbackServer3] {
		if (link = "")
			continue
		name := (nr = 1) ? "Private Server" : "Fallback Server " (nr - 1)
		if RegExMatch(link, "i)privateServerLinkCode=([\w-]{32})", &code)
			servers[nr] := {name: name, link: link, address: "roblox://placeID=1537690962&linkcode=" code[1]}
		else if RegExMatch(link, "i)share\?code=([\w-]{32})&type=Server", &code)
			servers[nr] := {name: name, link: link, address: "roblox://navigation/share_links?code=" code[1] "&type=Server"}
		else
			dm_setStatus("Error", name " Invalid")
	}
	return servers
}
dm_ServerFor(try_, servers) {
	global PublicFallback
	local nr := (try_ - 1) // 5 + 1
	if servers.Has(nr)
		return nr
	if !PublicFallback
		Loop 4
			if servers.Has(A_Index)
				return A_Index
	return 0
}
dm_JoinServer(try_, server) {
	global ReconnectMethod
	local browser := 0, result, how := (ReconnectMethod = "Browser") ? 0 : Mod(try_, 5)
	Loop 5 {
		if browser
			dm_CloseRobloxTab()
		browser := how = 0 && server.link != ""
		if (how = 1 || how = 2 || browser || (how = 0 && try_ = 1))
			CloseRoblox()
		if (how || browser)
			dm_setStatus("Attempting", server.name (browser ? " (Browser)" : ""))
		if browser
			dm_OpenLink(server.link)
		else
			try Run '"' server.address '"'
		result := dm_WaitForGame(try_)
		if (result != "again")
			break
	}
	if (browser && result = "in") {
		dm_CloseRobloxTab()
		Sleep 1000
	}
	return result = "in"
}
dm_WaitForGame(try_) {
	local open := 0, seen := "", away := 0, started := 0, limit
	Loop 240 {
		if (open := dm_Game())
			break
		Sleep 1000
	}
	if !open {
		dm_setStatus("Error", "No Roblox Found`nRetry: " try_)
		return "no"
	}
	dm_GameFront()
	dm_setStatus("Detected", "Roblox Open")
	limit := nowUnix() + 180
	while (nowUnix() < limit) {
		dm_GameFront()
		switch dm_GameState(&seen) {
			case "none":
				dm_setStatus("Warning", "Roblox closed during Reconnect")
				return "again"
			case "disconnected":
				dm_setStatus("Warning", "Disconnected during Reconnect")
				return "again"
			case "minimised":
				try WinRestore "ahk_id " dm_Game()
			case "loaded":
				dm_setStatus("Detected", "Game Loaded`nSeen by: " seen)
				return "in"
			case "loading":
				if !started
					dm_setStatus("Detected", "Game Open"), started := 1, limit := nowUnix() + 180
				away := 0
			default:
				if (started && ++away >= 3) {
					dm_setStatus("Detected", "Game Loaded`nSeen by: loading screen ended")
					return "in"
				}
		}
		Sleep 1000
	}
	if started
		dm_SaveDiagnostics("load-timeout")
	else if (Mod(try_, 25) = 1)
		dm_SaveDiagnostics("game-not-recognised")
	dm_setStatus("Error", (started ? "BSS Load Timeout" : "No BSS Found") "`nRetry: " try_)
	return "no"
}
dm_OpenLink(url) {
	try
		Run 'explorer.exe "' url '"'
	catch
		try Run url
}
dm_CloseRobloxTab() {
	local hwnd, style, extra
	for hwnd in WinGetList() {
		try {
			if !(WinGetProcessName(hwnd) ~= "i)^(chrome|msedge|firefox|zen|brave|opera|vivaldi|librewolf|waterfox|arc)\.exe$") || WinGetTitle(hwnd) = ""
				continue
			style := WinGetStyle(hwnd), extra := WinGetExStyle(hwnd)
			if (!(style & 0x10000000) || style & 0x8000000 || extra & 0x40088)
				continue
			WinActivate hwnd
			Sleep 500
			if WinActive(hwnd)
				SendEvent "^w"
			return
		}
	}
}
dm_AfterReconnect(nr, seconds, tries) {
	global
	local lost := seconds ? seconds : 300, old
	dm_GameFront()
	dm_GamePlace()
	MouseMove windowX + windowWidth // 2, windowY + windowHeight // 2
	dm_setStatus("Completed", "Reconnect`nTime: " DurationFromSeconds(seconds, "mm:ss") " - Attempts: " tries)
	Sleep 500
	dm_ClaimWaitSet("Clock", nowUnix() + 3600)
	if beesmasActive {
		LastGingerbread += lost
		IniWrite LastGingerbread, "settings\dm_config.ini", "Collect", "LastGingerbread"
	}
	Loop 3
		if (PlanterName%A_Index% != "None") {
			PlanterHarvestTime%A_Index% += lost
			IniWrite PlanterHarvestTime%A_Index%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" A_Index
		}
	if (nr > 1) {
		nr--, old := PrivServer, PrivServer := FallbackServer%nr%, FallbackServer%nr% := old
		dm_KeepSetting("PrivServer", PrivServer), dm_KeepSetting("FallbackServer" nr, old)
		PostSubmacroMessage("Status", 0x5553, 10, 6), nr++
	}
	PostSubmacroMessage("Status", 0x5552, 221, nr = 0)
}
dm_claimHiveSlot() {
	global
	local want, free, step := 9.2, i, at
	dm_HiveView()
	want := HiveSlot
	if want {
		dm_WalkCode(dm_SpawnToHive(want))
		if dm_ClaimSign()
			return dm_HiveTake(want)
	}
	Loop 4 {
		dm_HiveView()
		dm_StartOver()
		Sleep 500
		Send "{" ZoomOut " 8}"
		dm_WalkCode('Send "{' RightKey ' down}"`nWalk(4)`nSend "{' FwdKey ' down}"`nWalk(20)`nSend "{' RightKey ' up}{' FwdKey ' up}"')
		free := 0, at := 1
		Loop 6 {
			i := A_Index
			if (i > 1)
				dm_WalkCode(dm_Walk(step, LeftKey))
			at := i
			if dm_ClaimSign() {
				if (i >= HiveSlot)
					return dm_HiveTake(i)
				if !free
					free := i
			}
			if (i = HiveSlot && free) {
				dm_WalkCode(dm_Walk((at - free) * step, RightKey))
				if dm_ClaimSign()
					return dm_HiveTake(free)
				break
			}
		}
		dm_setStatus("Failed", "Claim Hive Slot" (A_Index > 1 ? " (Attempt " A_Index ")" : ""))
	}
	return 0
}
dm_HiveView() {
	global windowX, windowY
	local hwnd
	dm_GameFront()
	hwnd := dm_Game()
	dm_GamePlace(hwnd)
	MouseMove windowX + 350, windowY + dm_GameTop(hwnd) + 100
}
dm_WalkCode(code) {
	dm_createWalk(code)
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T20 L"
	dm_endWalk()
}
dm_StartOver() {
	global
	local before := A_KeyDelay
	resetTime := nowUnix()
	PostSubmacroMessage("background", 0x5554, 1, resetTime)
	dm_GameFront()
	SetKeyDelay 250 + KeyDelay
	dm_PressReset()
	SetKeyDelay before
	Sleep 2500
	Sleep 1000
}
dm_ClaimSign() {
	global windowX, windowY, windowWidth, bitmaps
	local hwnd := dm_Game(), below := dm_GameTop(hwnd), view, note, covered, there
	Sleep 500
	Loop 20 {
		dm_GamePlace(hwnd)
		view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + below "|400|125"), covered := dm_NoteOver(windowX + windowWidth // 2 - 200, windowY, 400, below + 125)
		there := dm_Seen(view, bitmaps["claimhive"], , , , , , 2, , 6) = 1
		Gdip_DisposeImage(view), there := there || dm_HiveWords("Claim Hive")
		if (there || !covered)
			return there
		MouseMove windowX + windowWidth // 2 - 3, windowY + 24
		Click
		MouseMove windowX + 350, windowY + below + 100
		Sleep 500
	}
	return 0
}
dm_NoteOver(x, y, w, h) {
	static area := 0
	if (!area || area.width != w || area.height != h)
		area := Shot(w, h)
	area.Take(x, y), row := 0
	while (row < h - 4) {
		run := 0, before := -1, at := 0
		while (at < w) {
			color := area.Color(at, row), r := color >> 16, g := color >> 8 & 255, b := color & 255
			run := (color = before && Max(r, g, b) < 75 && Min(r, g, b) > 20 && Max(r, g, b) - Min(r, g, b) < 14) ? run + 4 : 0, before := color
			if (run >= 100 && area.Color(at, row + 3) = color && area.Color(at - 96, row + 3) = color)
				return 1
			at += 4
		}
		row += 4
	}
	return 0
}
dm_HiveTake(nr) {
	global
	dm_SendInput "{" SC_E " down}"
	Sleep 100
	dm_SendInput "{" SC_E " up}"
	HiveConfirmed := 1, dm_KeepSetting("HiveSlot", nr)
	dm_setStatus("Claimed", "Hive Slot " nr)
	dm_HiveView()
	return 1
}
dm_activeHoney() {
	global windowX, windowY, windowWidth, HiveBees, GameFrozenCounter
	local hwnd := dm_Game(), top, x, y
	if !hwnd
		return 0
	dm_GamePlace(hwnd), top := windowY + dm_GameTop(hwnd)
	Seen(left, colour) {
		local x, y
		left += windowX + windowWidth // 2
		try
			return PixelSearch(&x, &y, left, top, left + 70, top + 34, colour, 20)
		return 0
	}
	if Seen(-90, 0xFFE280)
		return (GameFrozenCounter := 0, 1)
	return HiveBees < 25 && Seen(210, 0xFFFFFF)
}
