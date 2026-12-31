; A pretend game: the top bar, the sign at the hive and the honey colour. Its argument is the folder of the macro
#NoTrayIcon
#Include "%A_ScriptDir%\..\..\lib"
#Include "Drawing.ahk"
#Include "GameWindow.ahk"
#Include "SeePicture.ahk"
folder := A_Args[1], W := 1280, H := 720, Gdip_Startup()
view := Gdip_CreateBitmap(W, H), g := Gdip_GraphicsFromImage(view), Gdip_GraphicsClear(g, 0xFF3C7A3C)
Part(x, y, w, h, color) => (made := Gdip_CreateBitmap(w, h), to := Gdip_GraphicsFromImage(made), Gdip_GraphicsClear(to, color), Gdip_DeleteGraphics(to), Gdip_DrawImage(g, made, x, y, w, h, 0, 0, w, h), Gdip_DisposeImage(made))
Part(0, H * 3 // 4 - 20, W, H // 4 + 20, 0xFFE0A020), Part(W // 2 - 200, 0, 400, 40, 0xFFF0F0F0)
if (A_Args.Length > 1) ; a boss with 80% of its health, and honey that moves
	Part(W // 2 - 100, 200, 160, 12, 0xFF1FE744), Part(W // 2 + 60, 200, 40, 12, 0xFF6B131A), Part(W // 2 - 85, 4, 20, 10, 0xFFFFE280)
; the word Pollen, dot for dot from the look the macro searches
for y, line in PollenLabel.look
	Loop Parse line
		if (A_LoopField = "#")
			Part(W // 2 + PollenLabel.left + A_Index - 1, PollenLabel.usualRow + y - 1, 1, 1, 0xFF101010)
sign := Gdip_CreateBitmapFromFile(folder "\dm_image_assets\own\makehoney.png"), cannon := Gdip_CreateBitmapFromFile(folder "\dm_image_assets\own\cannon sign.png")
Gdip_SaveBitmapToFile(view, plain := folder "\settings\test\plain.png")
Part(W // 2 - 190, 45, 380, 75, 0xFF202020), Gdip_DrawImage(g, sign, W // 2 - 180, 70), Gdip_DrawImage(g, cannon, W // 2 - 40, 60), Gdip_DeleteGraphics(g), Gdip_SaveBitmapToFile(view, drawn := folder "\settings\test\game.png")
game := Gui(, "Roblox"), game.MarginX := game.MarginY := 0, shown := game.Add("Picture", "x0 y0 w" W " h" H, drawn)
game.OnEvent("Close", (*) => ExitApp()), game.Show("x100 y60 w" W " h" H)
; no sign, as away from the hive, while settings\test\away.txt exists
goneFile := folder "\settings\test\away.txt", was := ""
Away() {
	global was
	if ((now := FileExist(goneFile)) != was)
		was := now, shown.Value := now ? plain : drawn
}
SetTimer(Away, 200)
