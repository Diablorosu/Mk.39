/*
Diablo Macro - closing the game, coming back into a server, and claiming a hive.
What is on the screen (loading, loaded, disconnected) is told by dm_GameState in detection.ahk; the pauses after many failures too.
*/

; holds one or two keys down for a time in ms
dm_Move(time, key, second := "None") {
	local before := A_KeyDelay, both := (second = "None") ? [key] : [key, second], one
	SetKeyDelay 5
	for one in both
		Send "{" one " down}"
	DllCall("Sleep", "UInt", time) ; more exact than Sleep, and nothing else runs meanwhile
	for one in both
		Send "{" one " up}"
	SetKeyDelay before
}

; Leaves the server in the game's own menu, closes the window, and ends what is left of the program
CloseRoblox() {
	global windowHeight, KeyDelay, SC_Esc, SC_L, SC_Enter
	local hwnd, before, mine := 0, process
	if (hwnd := GetRobloxHWND()) {
		GetRobloxClientPos(hwnd)
		if (windowHeight >= 500) { ; the menu has no key for Leave in a smaller window
			ActivateRoblox()
			before := A_KeyDelay
			SetKeyDelay 250 + KeyDelay
			Send "{" SC_Esc "}{" SC_L "}{" SC_Enter "}"
			SetKeyDelay before
		}
		; this window only: a browser tab can have Roblox in its title too
		Loop 2 {
			try WinClose "ahk_id " hwnd
			Sleep (A_Index = 1) ? 500 : 4500 ; joining again too soon brings error 264
		}
	}
	; only of this Windows session: another account can be playing on the same computer
	DllCall("ProcessIdToSessionId", "UInt", ProcessExist(), "UInt*", &mine)
	try {
		for process in ComObjGet("winmgmts:").ExecQuery("SELECT ProcessId, SessionId FROM Win32_Process WHERE Name LIKE '%Roblox%' OR CommandLine LIKE '%RobloxCorporation%'")
			if (process.SessionId = mine)
				ProcessClose process.ProcessId
	} catch as e ; the list of programs isn't there on every Windows
		dm_NoteError(e)
	dm_FixRobloxSettings()
}

; Is the game gone, or does it say that it was disconnected? Then this comes back only when the character is in a server again and has a
; hive. Returns 0 when nothing was wrong, 1 after a reconnect. `testing`: without claiming a hive
DisconnectCheck(testing := 0) {
	global
	local began, servers, nr, try_, result, seconds
	if !dm_GameGone()
		return 0
	Click "Up"
	dm_endWalk()
	began := nowUnix()
	dm_updateAction("Reconnect")
	if ReconnectDelay { ; asked for, for example from Discord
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
	local hwnd := GetRobloxHWND(), view, said
	if (hwnd && dm_IsMinimised(hwnd))
		try WinRestore "ahk_id " hwnd
	ActivateRoblox(1)
	GetRobloxClientPos()
	if (windowWidth <= 0 || WinExist("Roblox Crash"))
		return 1
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 "|" windowY + windowHeight // 2 "|200|80")
	said := Gdip_ImageSearch(view, bitmaps["disconnected"], , , , , , 2) = 1
	Gdip_DisposeImage(view)
	return said
}

; the servers from the settings: 1 = the private one, 2 to 4 = the fallback ones, 0 = any public one.
; A link carries either the code of the server itself or a code for sharing it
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
; five tries for each of the four, then public ones. With "public fallback" off it stays with the first private one that there is
dm_ServerFor(try_, servers) {
	global PublicFallback
	local nr := (try_ - 1) // 5 + 1
	if servers.Has(nr) ; 5 and higher don't exist
		return nr
	if !PublicFallback
		Loop 4
			if servers.Has(A_Index)
				return A_Index
	return 0
}

; one try at a server, started again up to five times when the game closes or disconnects on the way. Returns 1 when the game is loaded
dm_JoinServer(try_, server) {
	global ReconnectMethod
	local browser := 0, result, how := (ReconnectMethod = "Browser") ? 0 : Mod(try_, 5)
	Loop 5 {
		if browser
			dm_CloseRobloxTab()
		; of five tries: two that close the game first, two on top of the open one, and one through the browser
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

; "in": the game is loaded, "again": it closed or disconnected meanwhile, "no": it didn't come
dm_WaitForGame(try_) {
	local open := 0, seen := "", away := 0, started := 0, limit
	Loop 240 { ; four minutes: Roblox may update itself first
		if (open := GetRobloxHWND())
			break
		Sleep 1000
	}
	if !open {
		dm_setStatus("Error", "No Roblox Found`nRetry: " try_)
		return "no"
	}
	ActivateRoblox()
	dm_setStatus("Detected", "Roblox Open")
	limit := nowUnix() + 180 ; three minutes until the loading screen, three more until it is gone
	while (nowUnix() < limit) {
		ActivateRoblox()
		switch dm_GameState(&seen) {
			case "none":
				dm_setStatus("Warning", "Roblox closed during Reconnect")
				return "again"
			case "disconnected":
				dm_setStatus("Warning", "Disconnected during Reconnect")
				return "again"
			case "minimised":
				try WinRestore "ahk_id " GetRobloxHWND()
			case "loaded":
				dm_setStatus("Detected", "Game Loaded`nSeen by: " seen)
				return "in"
			case "loading":
				if !started
					dm_setStatus("Detected", "Game Open"), started := 1, limit := nowUnix() + 180
				away := 0
			default: ; nothing known: after the loading screen that means that the game is there, when it stays so for three looks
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

; opens a link in the browser the way a click on the desktop would, so without the macro's own rights
dm_OpenLink(url) {
	try
		Run 'explorer.exe "' url '"'
	catch
		try Run url
}
; the topmost browser window shows the page that started the game
dm_CloseRobloxTab() {
	local hwnd, style, extra
	for hwnd in WinGetList() {
		try {
			if !(WinGetProcessName(hwnd) ~= "i)^(chrome|msedge|firefox|zen|brave|opera|vivaldi|librewolf|waterfox|arc)\.exe$") || WinGetTitle(hwnd) = ""
				continue
			style := WinGetStyle(hwnd), extra := WinGetExStyle(hwnd)
			; visible, can be activated, and neither a tool window nor one that always lies on top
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

; what waiting in the game means for the times: the hive and its planters stood still while nobody was in the server
dm_AfterReconnect(nr, seconds, tries) {
	global
	local lost := seconds ? seconds : 300, old
	ActivateRoblox()
	GetRobloxClientPos()
	MouseMove windowX + windowWidth // 2, windowY + windowHeight // 2
	dm_setStatus("Completed", "Reconnect`nTime: " DurationFromSeconds(seconds, "mm:ss") " - Attempts: " tries)
	Sleep 500
	dm_ClaimWaitSet("Clock", nowUnix() + 3600) ; the Wealth Clock works after an hour in the server
	if beesmasActive {
		LastGingerbread += lost
		IniWrite LastGingerbread, "settings\dm_config.ini", "Collect", "LastGingerbread"
	}
	Loop 3
		if (PlanterName%A_Index% != "None") {
			PlanterHarvestTime%A_Index% += lost
			IniWrite PlanterHarvestTime%A_Index%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" A_Index
		}
	if (nr > 1) { ; a fallback server worked and the private one didn't: they change places
		nr--, old := PrivServer, PrivServer := FallbackServer%nr%, FallbackServer%nr% := old
		MainGui["PrivServer"].Value := PrivServer, MainGui["FallbackServer" nr].Value := old
		IniWrite PrivServer, "settings\dm_config.ini", "Settings", "PrivServer"
		IniWrite old, "settings\dm_config.ini", "Settings", "FallbackServer" nr
		PostSubmacroMessage("Status", 0x5553, 10, 6), nr++
	}
	PostSubmacroMessage("Status", 0x5552, 221, nr = 0) ; whether it is a public server
}

;;;;;;;; the hive

; The hives stand in a row, number 1 at the right, 9.2 tiles from one to the next. First the way straight to one of them; when that finds
; no free one, along the row. Returns 1 when one is claimed
dm_claimHiveSlot() {
	global
	local want, free, step := 9.2, i, at
	; straight to one
	dm_HiveView()
	if (want := dm_HiveToClaim()) {
		dm_WalkCode(dm_spawnMoveTo(slotMove[want]))
		if dm_ClaimSign()
			return dm_HiveTake(want)
	}
	; along the row, each time from the start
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
				if (i >= HiveSlot) ; the set one, or the first free one behind it
					return dm_HiveTake(i)
				if !free
					free := i
			}
			if (i = HiveSlot && free) { ; the set one is taken: back to one on the way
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
	ActivateRoblox()
	hwnd := GetRobloxHWND()
	GetRobloxClientPos(hwnd)
	MouseMove windowX + 350, windowY + GetYOffset(hwnd) + 100
}
; the hive to go to: the set one, or with "Detect" one that looks free, the set one if it does. 0: none seen
dm_HiveToClaim() {
	global ClaimMethod, HiveSlot
	local first := 0, one
	if (ClaimMethod != "Detect")
		return HiveSlot
	for one in dm_detectHiveSlots()
		if (one.Claimed = "Empty") {
			if (one.HiveSlot = HiveSlot)
				return HiveSlot
			if !first
				first := one.HiveSlot
		}
	return first
}
dm_WalkCode(code) {
	dm_createWalk(code)
	KeyWait "F14", "D T5 L" ; F14 is down for as long as the character walks
	KeyWait "F14", "T20 L"
	dm_endWalk()
}
; resets the character and waits until its health is gone and back
dm_StartOver() {
	global
	local before := A_KeyDelay, gone := 0, view, empty, hwnd := GetRobloxHWND()
	resetTime := nowUnix()
	PostSubmacroMessage("background", 0x5554, 1, resetTime)
	ActivateRoblox()
	SetKeyDelay 250 + KeyDelay
	dm_PressReset()
	SetKeyDelay before
	Loop 105 {
		Sleep 100
		GetRobloxClientPos(hwnd)
		view := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|50")
		empty := Gdip_ImageSearch(view, bitmaps["emptyhealth"], , , , , , 10) = 1
		Gdip_DisposeImage(view)
		if (empty)
			gone := 1
		else if (gone || A_Index >= 25) ; back again, or it was never seen
			break
	}
	Sleep 1000
}
; is there "Claim Hive" at the top? A note that a friend has joined can cover it: it is clicked away
dm_ClaimSign() {
	global windowX, windowY, windowWidth, bitmaps
	local hwnd := GetRobloxHWND(), below := GetYOffset(hwnd), view, note, covered, there
	Sleep 500
	Loop 20 {
		GetRobloxClientPos(hwnd)
		view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + below "|400|125"), covered := 0
		for , note in bitmaps["FriendJoin"]
			covered := covered || Gdip_ImageSearch(view, note, , , , , , 6) = 1
		there := Gdip_ImageSearch(view, bitmaps["claimhive"], , , , , , 2, , 6) = 1
		Gdip_DisposeImage(view)
		if (there || !covered)
			return there
		MouseMove windowX + windowWidth // 2 - 3, windowY + 24
		Click
		MouseMove windowX + 350, windowY + below + 100
		Sleep 500
	}
	return 0
}
dm_HiveTake(nr) {
	global
	dm_SendInput "{" SC_E " down}"
	Sleep 100
	dm_SendInput "{" SC_E " up}"
	HiveConfirmed := 1, HiveSlot := nr
	MainGui["HiveSlot"].Text := nr
	IniWrite nr, "settings\dm_config.ini", "Settings", "HiveSlot"
	dm_setStatus("Claimed", "Hive Slot " nr)
	dm_HiveView()
	return 1
}

; Is honey being made? Its counter at the top is yellow then. With under 25 bees that is rare, and the white of the pollen counter counts too
dm_activeHoney() {
	global windowX, windowY, windowWidth, HiveBees, GameFrozenCounter
	local hwnd := GetRobloxHWND(), top, x, y
	if !hwnd
		return 0
	GetRobloxClientPos(hwnd), top := windowY + GetYOffset(hwnd)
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
