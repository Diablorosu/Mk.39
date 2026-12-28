/*
Diablo Macro - game detection
Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.

Decides what the Roblox window is showing, and records evidence when it can't tell.
- dm_GameState()       : "none", "minimised", "disconnected", "loading", "loaded" or "unknown"
- dm_SaveDiagnostics() : writes a screenshot and a text report to settings\diagnostics
- dm_DetectionCheck()  : the "Check Game Detection" button (looks only, sends nothing to the game)
*/

; Decide what is on screen. Expects the Roblox window to be in front.
; method (out): which test gave the answer
dm_GameState(&method := "")
{
	global bitmaps, windowX, windowY, windowWidth, windowHeight
	method := ""
	if !(hwnd := GetRobloxHWND())
		return "none"
	if (dm_IsMinimised(hwnd) || !GetRobloxClientPos(hwnd) || (windowWidth < 1) || (windowHeight < 100))
		return "minimised"

	pBM := Gdip_BitmapFromScreen(windowX "|" windowY+30 "|" windowWidth "|" windowHeight-30)
	state := "unknown"
	if (Gdip_ImageSearch(pBM, bitmaps["disconnected"], , , , , , 2) = 1)
		state := "disconnected", method := "disconnect message"
	else if (Gdip_ImageSearch(pBM, bitmaps["loading"], , , , , 150, 4) = 1)
		state := "loading", method := "loading screen colour"
	else if (Gdip_ImageSearch(pBM, bitmaps["science"], , , , , 150, 2) = 1)
		state := "loaded", method := "in-game icon colour"
	Gdip_DisposeImage(pBM)

	; second opinion that doesn't depend on those two exact colours: the pollen counter at the top of the screen
	if ((state = "unknown") && dm_FindHud())
		state := "loaded", method := "pollen counter"
	return state
}

; The pollen counter only exists while the game is running. Returns 1 if visible; y (out) is its offset
dm_FindHud(&y := 0, variation := 20)
{
	global bitmaps, windowX, windowY, windowWidth
	pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2 "|" windowY "|60|100")
	found := FindPollenCounter(pBM, &y, variation)
	Gdip_DisposeImage(pBM)
	return found
}

dm_IsMinimised(hwnd)
{
	try
		return (WinGetMinMax("ahk_id " DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")) = -1)
	return 0
}

; Extra seconds to wait before the next reconnect attempt, so a problem that won't fix itself isn't retried thousands of times.
; Stays under 10 minutes because the Heartbeat script restarts the macro after 10 minutes without a Roblox window
dm_ReconnectWait(failures) => (failures < 10) ? 0 : (failures < 20) ? 60 : (failures < 30) ? 240 : 480

; Text report of everything the macro can recognise right now
dm_DescribeScreen()
{
	global bitmaps, windowX, windowY, windowWidth, windowHeight, VersionID
	static levels := [2, 4, 10, 20, 40, 60]

	out := "Mk.39 Macro " VersionID " detection report`r`n"
		. "Time: " FormatTime(, "yyyy-MM-dd HH:mm:ss") "`r`n"
		. "Screen: " A_ScreenWidth "x" A_ScreenHeight ", scale " Round(A_ScreenDPI/96*100) "%, monitors " MonitorGetCount() "`r`n"

	; other windows with Roblox in the title can sit in front of the game (process names only, titles are private)
	others := "", game := 0
	for id in WinGetList("Roblox")
	{
		try p := WinGetProcessName("ahk_id " id)
		catch
			continue
		(p = "RobloxPlayerBeta.exe") ? game++ : (others .= (others ? ", " : "") p)
	}
	out .= "Game windows: " game "`r`n"
		. "Other windows with Roblox in the title: " (others ? others : "none") "`r`n"

	if !(hwnd := GetRobloxHWND())
		return out "Result: no Roblox window found`r`n"
	if (dm_IsMinimised(hwnd) || !GetRobloxClientPos(hwnd))
		return out "Result: the Roblox window is minimised or can't be read`r`n"

	out .= "Window: " windowWidth "x" windowHeight " at " windowX "," windowY ", in front: " (WinActive("ahk_id " hwnd) ? "yes" : "NO") "`r`n"
		. "State: " dm_GameState(&method) (method ? " (" method ")" : "") "`r`n`r`n"
		. "What was looked for (the number is the colour difference needed to match; the macro accepts up to the limit):`r`n"

	h := windowHeight, w := windowWidth
	pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" w "|" h)
	; name, image, x1, y1, x2, y2, limit
	tests := [["Loading screen colour", "loading", 0, 30, w, Min(180, h), 4]
		, ["In-game icon colour", "science", 0, 30, w, Min(180, h), 2]
		, ["Disconnect message", "disconnected", 0, 30, w, h, 2]
		, ["Pollen counter", "toppollen2", w//2, 0, Min(w//2+60, w), Min(100, h), 20]
		, ["Empty health bar", "emptyhealth", 0, 0, w, Min(50, h), 10]
		, ["Claim Hive prompt", "claimhive", Max(0, w//2-200), 0, Min(w, w//2+200), Min(161, h), 2]
		, ["Make Honey prompt", "makehoney", Max(0, w//2-200), 0, Min(w, w//2+200), Min(161, h), 2]]
	for t in tests
	{
		hit := "not found"
		for v in levels
			if (Gdip_ImageSearch(pBM, bitmaps[t[2]], , t[3], t[4], t[5], t[6], v) = 1)
			{
				hit := "matches at " v
				break
			}
		out .= "- " t[1] ": " hit " (limit " t[7] ")`r`n"
	}
	; the "is it the hive" test used after every reset
	for name in ["hive", "spawn"]
	{
		best := 0
		for , k in bitmaps[name]
			best := Max(best, Gdip_ImageSearch(pBM, k, , , (name = "hive") ? 3*h//4 : 0, w, (name = "hive") ? h : h//4, (name = "hive") ? 4 : 5, , , w**2//3200))
		out .= "- " (name = "hive" ? "Hive floor (bottom of screen)" : "Spawn (top of screen)") ": " best " spots, needs " w**2//3200 "`r`n"
	}
	Gdip_DisposeImage(pBM)

	hud := dm_FindHud(&y)
	out .= "- Interface offset: " (hud ? y - 14 " px" : "can't be measured, clicks may land in the wrong place") "`r`n"
	return out
}

; Save screenshot + report. Returns the path without extension, or "" on failure. Keeps the newest 20 reports
dm_SaveDiagnostics(reason)
{
	static folder := "settings\diagnostics"
	try
	{
		DirCreate folder
		files := ""
		Loop Files folder "\*.txt"
			files .= A_LoopFileName "`n"
		files := StrSplit(Sort(RTrim(files, "`n")), "`n")
		while (files.Length > 19)
		{
			old := folder "\" SubStr(files.RemoveAt(1), 1, -4)
			for ext in [".txt", ".png"]
				try FileDelete old ext
		}

		base := folder "\" FormatTime(, "yyyy-MM-dd_HH-mm-ss") "_" reason
		report := "Reason: " reason "`r`n" dm_DescribeScreen()
		if ((hwnd := GetRobloxHWND()) && GetRobloxClientPos(hwnd) && (windowWidth > 0) && !dm_IsMinimised(hwnd))
		{
			pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
			Gdip_SaveBitmapToFile(pBM, base ".png")
			Gdip_DisposeImage(pBM)
		}
		file := FileOpen(base ".txt", "w", "UTF-8"), file.Write(report), file.Close()
		return base
	}
	return ""
}

; "Check Game Detection" button
dm_DetectionCheck(*)
{
	global MacroState
	if (MacroState = 2)
		return
	if !GetRobloxHWND()
	{
		MsgBox "Roblox isn't open.`n`nJoin Bee Swarm Simulator, wait until you are standing at your hive, then press this button again.", "Check Game Detection", 0x40030 " T60"
		return
	}
	MainGui.Minimize()
	ActivateRoblox()
	Sleep 1000
	base := dm_SaveDiagnostics("manual-check")
	state := dm_GameState(&method), hud := dm_FindHud()
	MainGui.Restore()

	verdict := (state = "loaded") ? (hud ? "The macro can see the game." : "The macro sees the game, but not the pollen counter, so its clicks may miss.")
		: (state = "loading") ? "The game is still loading. Try again once you are in."
		: (state = "disconnected") ? "Roblox is showing a disconnect message."
		: (state = "minimised") ? "The Roblox window is minimised or can't be read."
		: "The macro can't recognise the game. This is what causes 'No BSS Found'."
	MsgBox verdict "`n`n" (method ? "Recognised by: " method "`n`n" : "")
		. (base ? "Screenshot and report saved in settings\diagnostics." : "The report could not be saved."), "Check Game Detection", 0x40040 " T120"
}
dm_OpenDiagnostics(*)
{
	DirCreate "settings\diagnostics"
	Run 'explorer.exe "' A_WorkingDir '\settings\diagnostics"'
}
