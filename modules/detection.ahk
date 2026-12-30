dm_GameState(&method := "")
{
	global bitmaps, windowX, windowY, windowWidth, windowHeight
	method := ""
	if !(hwnd := dm_Game())
		return "none"
	if (dm_IsMinimised(hwnd) || !dm_GamePlace(hwnd) || (windowWidth < 1) || (windowHeight < 100))
		return "minimised"
	if dm_GameSaysGone()
		return (method := "Roblox' own message", "disconnected")
	if dm_FindHud()
		return (method := "pollen counter", "loaded")
	if dm_OneColour(windowX, windowY + 30, windowWidth, 150, 90)
		return (method := "nothing but one colour", "loading")
	return "unknown"
}
dm_GameSaysGone()
{
	x := windowX + windowWidth // 2, y := windowY + windowHeight // 2
	if !(color := dm_OneColour(x - 180, y - 90, 360, 180, 60))
		return 0
	r := color >> 16 & 255, g := color >> 8 & 255, b := color & 255
	if (Max(r, g, b) - Min(r, g, b) > 14 || Max(r, g, b) > 90 || Max(r, g, b) < 12)
		return 0
	return !dm_Ocr.Ready() || dm_WordsAt("i)connect|leave|error|kicked|rejoin|shut ?down", x - 220, y - 140, 440, 280)
}
dm_OneColour(x, y, w, h, percent)
{
	static tile := 0, size := ""
	if (size != w "x" h)
		tile := Shot(w, h), size := w "x" h
	tile.Take(x, y), counts := Map(), most := 0, all := 0
	Loop 12 {
		row := (A_Index - 1) * h // 12 + 2
		Loop 24 {
			color := tile.Color((A_Index - 1) * w // 24 + 2, row) & 0xF8F8F8, all++
			if ((counts[color] := counts.Get(color, 0) + 1) > most)
				most := counts[color], best := color
		}
	}
	return (most * 100 >= all * percent) ? best | 0x1000000 : 0
}
dm_FindHud(&y := 0) {
	static strip := 0
	strip := strip || Shot(60, 100), row := PollenLabel.Find(strip.Take(windowX + windowWidth // 2, windowY)), y := row + 14 - PollenLabel.usualRow
	return row >= 0
}
dm_IsMinimised(hwnd)
{
	try
		return (WinGetMinMax("ahk_id " DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")) = -1)
	return 0
}
dm_ReconnectWait(failures) => (failures < 10) ? 0 : (failures < 20) ? 60 : (failures < 30) ? 240 : 480
dm_DescribeScreen()
{
	global bitmaps, windowX, windowY, windowWidth, windowHeight, VersionID
	static levels := [2, 4, 10, 20, 40, 60]
	out := "Mk.39 Macro " VersionID " detection report`r`n"
		. "Time: " FormatTime(, "yyyy-MM-dd HH:mm:ss") "`r`n"
		. "Screen: " A_ScreenWidth "x" A_ScreenHeight ", scale " Round(A_ScreenDPI/96*100) "%, monitors " MonitorGetCount() "`r`n"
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
	if !(hwnd := dm_Game())
		return out "Result: no Roblox window found`r`n"
	if (dm_IsMinimised(hwnd) || !dm_GamePlace(hwnd))
		return out "Result: the Roblox window is minimised or can't be read`r`n"
	out .= "Window: " windowWidth "x" windowHeight " at " windowX "," windowY ", in front: " (WinActive("ahk_id " hwnd) ? "yes" : "NO") "`r`n"
		. "State: " dm_GameState(&method) (method ? " (" method ")" : "") "`r`n`r`n"
		. "What was looked for (the number is the colour difference needed to match; the macro accepts up to the limit):`r`n"
	h := windowHeight, w := windowWidth
	pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" w "|" h)
	tests := [["Claim Hive prompt", "claimhive", Max(0, w//2-200), 0, Min(w, w//2+200), Min(161, h), 2]
		, ["Make Honey prompt", "makehoney", Max(0, w//2-200), 0, Min(w, w//2+200), Min(161, h), 2]
		, ["Sign with an E", "e_button", Max(0, w//2-200), 0, Min(w, w//2+200), Min(161, h), 2]]
	for t in tests
	{
		hit := "not found"
		for v in levels
			if (dm_Seen(pBM, bitmaps[t[2]], , t[3], t[4], t[5], t[6], v) = 1)
			{
				hit := "matches at " v
				break
			}
		out .= "- " t[1] ": " hit " (limit " t[7] ")`r`n"
	}
	Gdip_DisposeImage(pBM)
	hud := dm_FindHud(&y)
	out .= "- Interface offset: " (hud ? y - 14 " px" : "can't be measured, clicks may land in the wrong place") "`r`n"
	return out
}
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
		if ((hwnd := dm_Game()) && dm_GamePlace(hwnd) && (windowWidth > 0) && !dm_IsMinimised(hwnd))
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
dm_DetectionCheck(*)
{
	global MacroState
	if (MacroState = 2)
		return
	if !dm_Game()
	{
		MsgBox "Roblox isn't open.`n`nJoin Bee Swarm Simulator, wait until you are standing at your hive, then press this button again.", "Check Game Detection", 0x40030 " T60"
		return
	}
	Desk.main.window.Minimize()
	dm_GameFront()
	Sleep 1000
	base := dm_SaveDiagnostics("manual-check")
	state := dm_GameState(&method), hud := dm_FindHud()
	Desk.main.window.Restore()
	verdict := (state = "loaded") ? (hud ? "The macro can see the game." : "The macro sees the game, but not the pollen counter, so its clicks may miss.")
		: (state = "loading") ? "The game is still loading. Try again once you are in."
		: (state = "disconnected") ? "Roblox is showing a disconnect message."
		: (state = "minimised") ? "The Roblox window is minimised or can't be read."
		: "The macro can't recognise the game. This is what causes 'No BSS Found'."
	MsgBox verdict "`n`n" (method ? "Recognised by: " method "`n`n" : "")
		. (base ? "Screenshot and report saved in settings\diagnostics." : "The report could not be saved."), "Check Game Detection", 0x40040 " T120"
}
