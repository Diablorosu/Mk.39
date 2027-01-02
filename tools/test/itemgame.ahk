; A pretend game with an open inventory that scrolls one row a notch. Its argument is the folder of the macro
; settings\test\items.txt: the names in the inventory, with | between them; settings\test\rolled.txt: notches upwards so far
#NoTrayIcon
#Include "%A_ScriptDir%\..\..\lib"
#Include "Drawing.ahk"
folder := A_Args[1], wide := 1280, high := 720, Gdip_Startup(), items := [], at := rolled := other := 0, own := folder "\dm_image_assets\own\", mark := Gdip_CreateBitmapFromFile(own "item.png"), pictures := Map()
game := Gui(, "Roblox"), game.MarginX := game.MarginY := 0
Draw(), shown := game.Add("Picture", "x0 y0 w" wide " h" high, drawn)
game.OnEvent("Close", (*) => ExitApp()), game.Show("x100 y60 w" wide " h" high)
OnMessage(0x20A, Rolled_), SetTimer(Order, 40)
Rolled_(wParam, *) {
	global at, rolled
	up := !(wParam >> 16 & 0x8000), at := Max(0, Min(Max(0, items.Length - 7), at + (up ? -1 : 1))), rolled += up
	SetTimer(Show, -10)
}
Order() {
	global items, at, rolled
	try text := FileRead(folder "\settings\test\items.txt", "UTF-8")
	catch
		return
	items := StrSplit(text, "|"), at := rolled := 0, Show()
	try FileDelete(folder "\settings\test\items.txt")
}
Show() {
	Draw(), shown.Value := drawn
	try FileOpen(folder "\settings\test\rolled.txt", "w").Write(rolled)
}
Draw() {
	global drawn, other
	view := Gdip_CreateBitmap(wide, high), g := Gdip_GraphicsFromImage(view), Gdip_GraphicsClear(g, 0xFF3C7A3C)
	Loop Min(7, items.Length) {
		y := 160 + (A_Index - 1) * 72, name := items[at + A_Index], file := FileExist(cut := own StrReplace(name, " ") ".png") ? cut : own "words\item " name ".png"
		Part(0, y, 306, 70, 0xFFF0F0F0)
		Gdip_DrawImage(g, mark, 0, y + 45, 3, 20, 0, 0, 3, 20)
		if !pictures.Has(name)
			pictures[name] := FileExist(file) ? Gdip_CreateBitmapFromFile(file) : 0
		if (small := pictures[name])
			Gdip_GetImageDimensions(small, &w, &h), Gdip_DrawImage(g, small, 190 - w // 2, y + 8, w, h, 0, 0, w, h)
	}
	Gdip_DeleteGraphics(g), Gdip_SaveBitmapToFile(view, drawn := folder "\settings\test\game" (other := !other) ".png"), Gdip_DisposeImage(view)
	Part(x, y, w, h, color) => (made := Gdip_CreateBitmap(w, h), to := Gdip_GraphicsFromImage(made), Gdip_GraphicsClear(to, color), Gdip_DeleteGraphics(to), Gdip_DrawImage(g, made, x, y, w, h, 0, 0, w, h), Gdip_DisposeImage(made))
}
