; Windows of the game that were opened by accident, such as that of a bee: a click that lands on the hive opens it (asked for by D, 2026-12-26)
; It is known by its shape, not by its words or its place: a red square with a dark X, and beside it a title bar in one colour

; closes such a window. Returns whether there was one
; holding: the mouse button is held down for the tool. locked: Shift Lock is on, which holds the mouse still. view: a dm_Picture of the whole game, just taken
dm_CloseWindow(holding := 0, locked := 0, view := 0)
{
	static ignore := 0 ; when it can't be closed: until when to leave it alone
	if (A_TickCount < ignore || !(hwnd := GetRobloxHWND()))
		return 0
	GetRobloxClientPos(hwnd)
	if (windowWidth < 300 || !((view && view.bitmap > 0 && view.x = windowX && view.y = windowY) ? dm_FindWindow(view.bitmap, &x, &y) : Seen(&x, &y)))
		return 0
	MouseGetPos &mouseX, &mouseY
	if locked
		dm_setShiftLock(0)
	Loop 3
	{
		if holding
			Click "Up"
		ActivateRoblox()
		dm_SendEvent "{Click " windowX+x " " windowY+y " 0}"
		Sleep 80
		Click
		Sleep 60
		MouseMove mouseX, mouseY
		Sleep 400
		if !(open := Seen(&x, &y))
			break
	}
	if locked
		dm_setShiftLock(1)
	if holding
		Click "Down"
	if open
		ignore := A_TickCount + 600000, dm_SaveDiagnostics("window-not-closed")
	action := state, what := objective
	dm_setStatus(open ? "Warning" : "Closed", open ? "A window of the game is open and can't be closed" : "A window of the game that was open by accident")
	dm_setStatus(action, what)
	return 1

	Seen(&x, &y)
	{
		pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
		found := dm_FindWindow(pBM, &x, &y), Gdip_DisposeImage(pBM)
		return found
	}
}
; looks for the window in a picture. x and y are the middle of its red X
dm_FindWindow(pBitmap, &x := 0, &y := 0)
{
	Gdip_GetImageDimensions(pBitmap, &w, &h)
	if (w < 300 || h < 60 || Gdip_LockBits(pBitmap, 0, 0, w, h, &stride, &scan, &data))
		return 0
	found := 0, py := 5
	while (py < h-30 && !found)
	{
		row := scan + py*stride, px := 5
		while (px < w-250)
		{
			if Red(NumGet(row + px*4, "UInt"))
			{
				; how far does the red go to both sides? Above the X it isn't interrupted
				left := right := px
				while (left > 0 && px-left < 60 && Red(At(left-1, py)))
					left--
				while (right < w-1 && right-left < 60 && Red(At(right+1, py)))
					right++
				if (Square(left, right, py))
				{
					found := 1
					break
				}
				px := right
			}
			px += 10
		}
		py += 8
	}
	Gdip_UnlockBits(pBitmap, &data)
	return found

	At(x, y) => NumGet(scan + y*stride + x*4, "UInt")
	Red(c) => Abs((c >> 16 & 255) - 224) < 16 && Abs((c >> 8 & 255) - 62) < 16 && Abs((c & 255) - 52) < 16
	Near(a, b) => Abs((a >> 16 & 255) - (b >> 16 & 255)) < 10 && Abs((a >> 8 & 255) - (b >> 8 & 255)) < 10 && Abs((a & 255) - (b & 255)) < 10
	Square(left, right, py)
	{
		size := right-left+1
		if (size < 26 || size > 58)
			return 0
		top := bottom := py
		while (top > 0 && py-top < 60 && Red(At(left+2, top-1)))
			top--
		while (bottom < h-1 && bottom-top < 60 && Red(At(left+2, bottom+1)))
			bottom++
		if (Abs(bottom-top+1 - size) > 6 || right+size*5 >= w)
			return 0
		; the title bar: one colour in the row above its letters, and not red
		title := At(right+size//4, top+2)
		if Red(title)
			return 0
		Loop 8
			if !Near(title, At(right + size//4 + A_Index*size*4//8, top+2))
				return 0
		; the X: dark in the middle, red between its arms
		dark := arms := 0, middle := (left+right)//2, center := (top+bottom)//2
		Loop 9
		{
			c := At(middle-5+A_Index, center)
			dark += (c >> 16 & 255) < 110 && (c >> 8 & 255) < 110
		}
		for d in [size*3//8, -size*3//8]
			arms += Red(At(middle+d, center)) + Red(At(middle, center+d))
		if (dark < 3 || arms < 4)
			return 0
		x := middle, y := center
		return 1
	}
}
