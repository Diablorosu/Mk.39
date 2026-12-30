dm_setShiftLock(on, *) {
	global ShiftLockEnabled
	if !(game := WinExist(GameWindow.desktop))
		return
	dm_GameFront(), dm_GamePlace(game)
	static corner := Shot(60, 60)
	corner.Take(windowX, windowY + windowHeight - 60), blue := 0
	Loop 24 {
		turn := A_Index * 0.2618, color := corner.Color(Round(27 + 12.5 * Cos(turn)), Round(30.5 + 12.5 * Sin(turn)))
		blue += (Abs((color >> 16) - 38) < 60 && Abs((color >> 8 & 255) - 151) < 60 && Abs((color & 255) - 213) < 60)
	}
	shown := blue > 12
	if (shown != !!on)
		Send "{" SC_LShift "}"
	return ShiftLockEnabled := on ? 1 : 0
}
dm_AmuletPrompt(what := 0, name := "", *) {
	global AmuletOpen
	locked := ShiftLockEnabled, dm_setShiftLock(0), dm_GamePlace()
	if !windowWidth
		return 2
	dm_GameFront()
	if !dm_AmuletAt(&keepX, &y, &replaceX) {
		AmuletOpen := "", dm_setShiftLock(locked)
		return 0
	}
	switch what {
		case 1, "keep":
			if (name ~= "^(Ant|King Beetle|Shell)$")
				dm_setStatus("Keeping", name " Amulet")
			Click "Up"
			AmuletOpen := name || "Amulet", gone := 0
			Loop 12 {
				MouseMove windowX + 350, windowY + dm_GameTop() + 100
				Sleep 150
				if !dm_AmuletAt(&keepX, &y, &replaceX) {
					if (++gone = 2) {
						AmuletOpen := ""
						break
					}
					continue
				}
				gone := 0, dm_PressSlowly(keepX, y)
			}
			if AmuletOpen
				dm_setStatus("Failed", "The amulet window is still open, trying again before the next trip")
		case 2, "replace":
			dm_PressSlowly(replaceX, y)
			Loop 25 {
				view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 250 "|" windowY "|500|" windowHeight)
				asked := dm_Seen(view, bitmaps["yes"], &spot, , , , , 2, , 2) = 1, Gdip_DisposeImage(view)
				if asked {
					spot := StrSplit(spot, ","), dm_PressSlowly(windowX + windowWidth // 2 - 250 + spot[1], windowY + spot[2])
					break
				}
				Sleep 100
			}
		case 3, "obtained":
			dm_setStatus("Obtained", name " Amulet")
	}
	dm_setShiftLock(locked)
	return 1
}
dm_AmuletAt(&keepX, &y, &replaceX) {
	left := windowX + windowWidth // 2 - 250, view := Gdip_BitmapFromScreen(left "|" windowY "|500|" windowHeight)
	found := dm_AmuletBox(view, &keepX, &y, &replaceX), Gdip_DisposeImage(view)
	keepX += left, replaceX += left, y += windowY
	return found
}
dm_PressSlowly(x, y) {
	MouseMove x, y, 5
	Sleep 200
	MouseMove 2, 1, 2, "R"
	Sleep 50
	Click "Down"
	Sleep 80
	Click "Up"
	Sleep 300
}
dm_FindItem(number, *) {
	SetTimer Look, -1
	Look() {
		dm_GamePlace()
		if !windowWidth
			return Signals.Post(Signals.messenger, Signals.item, 0, 0)
		locked := ShiftLockEnabled, dm_setShiftLock(0), dm_GameFront()
		if !dm_OpenMenu("itemmenu")
			Signals.Post(Signals.messenger, Signals.item, 0, 2)
		else {
			spot := dm_InventorySearch(dm_ItemKey(InventoryItems()[number]))
			Signals.Post(Signals.messenger, Signals.item, spot ? windowY + spot[2] - 50 : 0, spot ? 0 : 1)
			Sleep 1000
			dm_OpenMenu()
		}
		dm_setShiftLock(locked)
	}
}
dm_ItemKey(name) => RegExReplace(name, "[^A-Za-z0-9]")
dm_ClearScreen() {
	game := dm_Game(), away := dm_GameTop(game) + 100
	view := Look(), middle := windowX + windowWidth // 2, center := windowY + windowHeight // 2
	Loop 500 {
		if !view.Find(bitmaps["dialog"], middle - 50, windowY + 2 * windowHeight // 3, 100, windowHeight // 3, 10, 3, , &y)
			break
		MouseMove middle, y - 15
		Click
		Sleep 150
		view := Look()
	}
	Aside()
	if view.Find(bitmaps["no"], middle - 250, center - 52, 500, 150, 2, 3, &x, &y)
		Press(x, y)
	spot := dm_imgSearch("cancel.png", 30, "center", , view)
	if (spot[1] = 0)
		Press(windowX + spot[2], windowY + spot[3])
	if dm_WordsAt("i)blender|craft|sticker|print", middle - 275, windowY + 4 * windowHeight // 10 - 178, 550, 60)
		for down in [Floor(0.48 * windowHeight) - 200, 4 * windowHeight // 10 - 150]
			Press(middle - 250, windowY + down, 150)
	if (dm_imgSearch("e_button.png", 30, "high", , view)[1] = 0)
		Loop 2 {
			if !dm_WordsAt("i)purchase|equip|owned|buy\b|cost", middle, windowY + windowHeight // 4, windowWidth // 2, windowHeight * 3 // 4)
				break
			dm_SendInput "{" SC_E " down}"
			Sleep 100
			dm_SendInput "{" SC_E " up}"
			Sleep 1000
			view := Look()
		}
	if dm_CloseWindow( , , view)
		view := Look()
	if view.Find(bitmaps["MMTitle"], middle - 250, center - 210, 500, 50, 8)
		dm_SolveMemoryMatch()
	Look() => (dm_GamePlace(game), dm_Picture(windowX, windowY, windowWidth, windowHeight))
	Aside() => MouseMove(windowX + 350, windowY + away)
	Press(x, y, wait := 0) {
		MouseMove x, y
		Sleep wait
		Click
		Aside(), view := Look()
	}
}
dm_WordsAt(words, x, y, w, h) {
	if !dm_Ocr.Ready()
		return 0
	view := Gdip_BitmapFromScreen(x "|" y "|" w "|" h), text := dm_Ocr.Text(view), Gdip_DisposeImage(view)
	return RegExMatch(text, words) > 0
}
dm_HideFigures() {
	dm_GamePlace()
	if !dm_Ocr.Ready()
		return
	view := Gdip_BitmapFromScreen(windowX "|" windowY + dm_GameTop() + 34 "|" windowWidth "|28")
	if RegExMatch(dm_Letters(dm_Ocr.Text(view, 2)), "mem.*(cpu|gpu)")
		Send "^{F7}"
	Gdip_DisposeImage(view)
}
