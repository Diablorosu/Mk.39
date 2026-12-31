; A pretend game with the Sticker Stack's window: E opens and shuts it, its list scrolls, a click on a sticker or on the tickets asks Yes/No. Its argument is the folder of the macro
; settings\test\order.txt: "<cells> [dead|mute]": the stickers' kinds, n ordinary, h hive skin, o one with an unknown badge; dead: E does nothing, mute: a click asks nothing
; settings\test\given.txt tells what was given: the number of the sticker or "tickets"
#NoTrayIcon
#Include "%A_ScriptDir%\..\..\lib"
#Include "Drawing.ahk"
folder := A_Args[1], wide := 1280, high := 720, Gdip_Startup(), isOpen := scroll := asked := other := 0, cells := "n", how := "", left := wide // 2 - 275, top := 4 * high // 10
own := folder "\dm_image_assets\own\", badges := Map("n", Gdip_CreateBitmapFromFile(own "stickernormal.png"), "h", Gdip_CreateBitmapFromFile(own "stickerhive.png")), yes := Gdip_CreateBitmapFromFile(own "yes.png")
game := Gui(, "Roblox"), game.MarginX := game.MarginY := 0
Draw(), shown := game.Add("Picture", "x0 y0 w" wide " h" high, drawn)
game.OnEvent("Close", (*) => ExitApp()), game.Show("x100 y60 w" wide " h" high)
OnMessage(0x202, Clicked), OnMessage(0x20A, Rolled), SetTimer(Pressed, 20), SetTimer(Order, 40)
Pressed() { ; asked for, as Wine hands the message only to a window with the focus
	global isOpen, scroll
	static was := 0
	now := DllCall("GetAsyncKeyState", "Int", 0x45, "Short") < 0
	if (now && !was && how != "dead")
		isOpen := !isOpen, scroll := 0, Show()
	was := now
}
Rolled(wParam, *) {
	global scroll
	if (isOpen && !asked)
		scroll := Max(0, Min(Max(0, Ceil(StrLen(cells) / 4) * 66 - 211), scroll + ((wParam >> 16 & 0x8000) ? 55 : -55))), Show()
}
Clicked(wParam, lParam, *) {
	global asked, isOpen
	x := (lParam & 0xFFFF) - left, y := (lParam >> 16) - top
	if !isOpen
		return
	if asked {
		if (Abs(x + left - wide // 2 + 86) < 20 && Abs(y + top - high // 2 - 27) < 12)
			FileAppend(asked, folder "\settings\test\given.txt"), asked := isOpen := 0
	} else if (how != "mute") {
		if (x > 375 && x < 535 && y > -80 && y < -42)
			asked := "tickets"
		else if (x > 7 && x < 268 && y > 14 && y < 225 && (at := (y - 18 + scroll) // 66 * 4 + (x - 7) // 66 + 1) <= StrLen(cells))
			asked := at
	}
	Show()
}
Order() {
	global cells, how, isOpen, asked, scroll
	try order := StrSplit(FileRead(folder "\settings\test\order.txt") " ", " ")
	catch
		return
	cells := order[1], how := order[2], isOpen := asked := scroll := 0, Show()
	try FileDelete(folder "\settings\test\given.txt")
	try FileDelete(folder "\settings\test\order.txt")
}
Show() => (Draw(), shown.Value := drawn)
Draw() {
	global drawn, other
	view := Gdip_CreateBitmap(wide, high), g := Gdip_GraphicsFromImage(view), Gdip_GraphicsClear(g, 0xFF3C7A3C)
	if isOpen {
		Part(left, top, 550, 236, 0xFF1B4280), Part(left + 7, top + 16, 260, 211, 0xFF2257A8)
		Loop Parse cells {
			x := left + 7 + Mod(A_Index - 1, 4) * 66, y := top + 18 + (A_Index - 1) // 4 * 66 - scroll
			if (y + 50 < top + 16 || y > top + 170)
				continue
			Part(x + 12, y + 8, 44, 34, 0xFF000000 | A_Index * 0x2A1B35 & 0xFFFFFF)
			if badges.Has(A_LoopField)
				Gdip_DrawImage(g, badges[A_LoopField], x + 9, y + 42, 11, 12, 0, 0, 11, 12)
			else
				Part(x + 9, y + 42, 11, 12, 0xFFF0F0F0)
		}
		Part(left, top - 170, 550, 186, 0xFF1B4280), Part(left, top + 227, 550, 60, 0xFF1B4280), Part(left + 375, top - 80, 160, 38, 0xFFFFE000)
		if asked
			Part(wide // 2 - 200, high // 2 - 40, 400, 100, 0xFF303030), Gdip_DrawImage(g, yes, wide // 2 - 100, high // 2 + 20, 29, 15, 0, 0, 29, 15)
	}
	Gdip_DeleteGraphics(g), Gdip_SaveBitmapToFile(view, drawn := folder "\settings\test\game" (other := !other) ".png"), Gdip_DisposeImage(view)
	Part(x, y, w, h, color) => (made := Gdip_CreateBitmap(w, h), to := Gdip_GraphicsFromImage(made), Gdip_GraphicsClear(to, color), Gdip_DeleteGraphics(to), Gdip_DrawImage(g, made, x, y, w, h, 0, 0, w, h), Gdip_DisposeImage(made))
}
