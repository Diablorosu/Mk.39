#Include "%A_LineFile%\..\GameWindow.ahk"
dm_Game() => GameWindow.Handle()
dm_GamePlace(handle := GameWindow.Handle()) {
	global windowX, windowY, windowWidth, windowHeight
	area := GameWindow.Area(handle), windowX := area.x, windowY := area.y, windowWidth := area.w, windowHeight := area.h
	return area.w ? 1 : 0
}
dm_GameTop(handle := GameWindow.Handle(), &missing := 0) {
	offset := GameWindow.TopOffset(handle, &found), missing := !found
	return offset
}
dm_GameFront(quick := 0) => GameWindow.Focus(quick)
