; A pretend game with a quest log: its tab opens and shuts by a click, it scrolls, and quests can be handed in. Its argument is the folder of the macro
; It tells what it shows in settings\test\log.txt (one line of text each: x y w h text) and counts the clicks on the tab in clicks.txt. Orders come in order.txt
#NoTrayIcon
#Include "%A_ScriptDir%\..\..\lib"
#Include "Drawing.ahk"
#Include "GameWindow.ahk"
#Include "SeePicture.ahk"
CoordMode "Mouse", "Client"
folder := A_Args[1], wide := 1280, high := 720, Gdip_Startup(), isOpen := scroll := clicks := slow := white := deaf := other := 0
quests := []
for line in StrSplit(FileRead(folder "\settings\test\quests.txt"), "`n", "`r")
	if (line != "")
		part := StrSplit(line, "|"), quests.Push({title: part[1], giver: part[2], beesmas: part[3], done: part[4], next: part[5], steps: StrSplit(part[6], ";")})
game := Gui(, "Roblox"), game.MarginX := game.MarginY := 0
Draw(), shown := game.Add("Picture", "x0 y0 w" wide " h" high, drawn)
game.OnEvent("Close", (*) => ExitApp()), game.Show("x100 y60 w" wide " h" high)
OnMessage(0x202, Clicked), OnMessage(0x20A, Rolled), SetTimer(Order, 40)
Clicked(wParam, lParam, *) {
	global clicks, isOpen
	x := lParam & 0xFFFF, y := lParam >> 16
	if (x > 58 && x < 112 && y > 95 && y < 140)
		clicks++, Tell(), slow ? SetTimer(Turn, -slow) : Turn()
}
Turn() {
	global isOpen := !isOpen
	Show()
}
Rolled(wParam, *) {
	global scroll
	if isOpen
		scroll := Max(0, Min(Tall() - 580, scroll + ((wParam >> 16 & 0x8000) ? 100 : -100))), Show()
}
Tall() {
	all := 0
	for quest in quests
		all += 48 + 50 * quest.steps.Length
	return all
}
Order() {
	global slow, white, deaf
	try order := FileRead(folder "\settings\test\order.txt"), FileDelete(folder "\settings\test\order.txt")
	catch
		return
	part := StrSplit(order, " ")
	switch part[1] {
		case "slow": slow := part[2]
		case "white": white := part[2]
		case "deaf": deaf := part[2]
		case "finish":
			for quest in quests
				quest.done := quest.done || quest.giver = part[2]
		case "talk":
			if !deaf
				Loop (all := quests.Length)
					if (quests[n := all - A_Index + 1].giver = part[2] && quests[n].done)
						quests[n].next = "" ? quests.RemoveAt(n) : (quests[n].title := quests[n].next, quests[n].done := 0, quests[n].next := "")
	}
	Show()
}
Show() => (Draw(), shown.Value := drawn, Tell())
Tell() {
	try FileDelete(folder "\settings\test\clicks.txt")
	FileAppend(clicks " " isOpen, folder "\settings\test\clicks.txt")
}
Draw() {
	global drawn, other
	view := Gdip_CreateBitmap(wide, high), g := Gdip_GraphicsFromImage(view), Gdip_GraphicsClear(g, 0xFF3C7A3C), text := ""
	Part(x, y, w, h, color) {
		if (h < 1)
			return
		made := Gdip_CreateBitmap(w, h), to := Gdip_GraphicsFromImage(made), Gdip_GraphicsClear(to, color), Gdip_DeleteGraphics(to), Gdip_DrawImage(g, made, x, y, w, h, 0, 0, w, h), Gdip_DisposeImage(made)
	}
	Clip(x, y, w, h, color) => (top := Max(140, y), Part(x, top, w, Min(high, y + h) - top, color))
	Part(wide // 2 - 200, 0, 400, 40, 0xFFF0F0F0)
	for y, line in PollenLabel.look
		Loop Parse line
			if (A_LoopField = "#")
				Part(wide // 2 + PollenLabel.left + A_Index - 1, PollenLabel.usualRow + y - 1, 1, 1, 0xFF101010)
	if white
		Part(0, 72, 350, 68, 0xFFFFFFFF)
	else if isOpen
		Part(64, 90, 44, 40, 0xFFFFFFFF)
	if isOpen {
		Part(0, 140, 306, high - 140, 0xFF5F87A5), y := 140 - scroll
		for quest in quests {
			Clip(0, y, 306, 30, quest.beesmas ? 0xFF3BB058 : 0xFFE5F0F7), Clip(0, y + 30, 306, 50 * quest.steps.Length + 10, quest.beesmas ? 0xFFD02F1D : 0xFF96C3DE)
			Word(80, y + 8, quest.title), y += 40
			for step in quest.steps {
				finished := quest.done || SubStr(step, 1, 1) = "*", words := LTrim(step, "*")
				Clip(9, y, 288, 40, finished ? 0xFF6CD48C : 0xFFF46C55)
				Word(40, y + 5, words), Word(60, y + 21, quest.done ? "Complete! Talk to " (quest.giver = "Honey" ? "Honey Bee" : quest.giver = "Bucko" ? "Gifted Bucko Bee" : quest.giver " Bear") "." : finished ? "Complete!" : "0/1,000"), y += 50
			}
			y += 8
		}
	}
	Word(x, y, words) => (y >= 140 && y < high - 14) ? text .= x " " y - 140 " 150 12 " words "`n" : 0
	Gdip_DeleteGraphics(g), Gdip_SaveBitmapToFile(view, drawn := folder "\settings\test\game" (other := !other) ".png"), Gdip_DisposeImage(view)
	try FileDelete(folder "\settings\test\log.txt")
	FileAppend(text, folder "\settings\test\log.txt", "UTF-8")
}
