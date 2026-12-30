Gdip_Startup() {
	DllCall("LoadLibrary", "Str", "gdiplus")
	wish := Buffer(24, 0), NumPut("UInt", 1, wish)
	return DllCall("gdiplus\GdiplusStartup", "UPtr*", &running := 0, "Ptr", wish, "Ptr", 0) ? 0 : running
}
Gdip_Shutdown(running) => DllCall("gdiplus\GdiplusShutdown", "UPtr", running)
Gdip_CreateBitmap(w, h) => (DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", &made := 0), made)
Gdip_CreateBitmapFromFile(path) => (DllCall("gdiplus\GdipCreateBitmapFromFile", "Str", path, "Ptr*", &made := 0), made)
Gdip_CreateBitmapFromHBITMAP(handle) => (DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", handle, "Ptr", 0, "Ptr*", &made := 0), made)
Gdip_CreateHBITMAPFromBitmap(picture, behind := 0xFFFFFFFF) => (DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", picture, "Ptr*", &handle := 0, "UInt", behind), handle)
Gdip_CloneBitmapArea(picture, x, y, w, h) {
	DllCall("gdiplus\GdipCloneBitmapArea", "Float", x, "Float", y, "Float", w, "Float", h, "Int", 0x26200A, "Ptr", picture, "Ptr*", &made := 0)
	return made
}
Gdip_BitmapFromBase64(text) {
	DllCall("crypt32\CryptStringToBinary", "Str", text, "UInt", 0, "UInt", 1, "Ptr", 0, "UInt*", &size := 0, "Ptr", 0, "Ptr", 0)
	bytes := Buffer(Max(1, size))
	DllCall("crypt32\CryptStringToBinary", "Str", text, "UInt", 0, "UInt", 1, "Ptr", bytes, "UInt*", &size, "Ptr", 0, "Ptr", 0)
	if !(stream := DllCall("shlwapi\SHCreateMemStream", "Ptr", bytes, "UInt", size, "Ptr"))
		return 0
	DllCall("gdiplus\GdipCreateBitmapFromStream", "Ptr", stream, "Ptr*", &made := 0), ObjRelease(stream)
	return made
}
Gdip_BitmapFromScreen(place) {
	part := IsObject(place) ? place : StrSplit(place, "|")
	for number in part
		if !IsNumber(number)
			return -1
	if (part.Length < 4 || part[3] < 1 || part[4] < 1)
		return -1
	w := Integer(part[3]), h := Integer(part[4]), screen := GetDC(), canvas := CreateCompatibleDC(screen)
	sheet := CreateDIBSection(w, h, screen), before := SelectObject(canvas, sheet)
	BitBlt(canvas, 0, 0, w, h, screen, Integer(part[1]), Integer(part[2])), ReleaseDC(screen)
	SelectObject(canvas, before), made := Gdip_CreateBitmapFromHBITMAP(sheet)
	DeleteObject(sheet), DeleteDC(canvas)
	return made || -2
}
Gdip_DisposeImage(picture) => (picture > 0) ? DllCall("gdiplus\GdipDisposeImage", "Ptr", picture) : 0
Gdip_GetImageDimensions(picture, &w, &h) {
	w := h := 0
	if (picture <= 0)
		return
	DllCall("gdiplus\GdipGetImageWidth", "Ptr", picture, "UInt*", &w), DllCall("gdiplus\GdipGetImageHeight", "Ptr", picture, "UInt*", &h)
}
Gdip_GetImageWidth(picture) => (Gdip_GetImageDimensions(picture, &w, &h), w)
Gdip_GetImageHeight(picture) => (Gdip_GetImageDimensions(picture, &w, &h), h)
Gdip_GetPixel(picture, x, y) => (DllCall("gdiplus\GdipBitmapGetPixel", "Ptr", picture, "Int", x, "Int", y, "UInt*", &color := 0), color)
Gdip_SetPixel(picture, x, y, color) => DllCall("gdiplus\GdipBitmapSetPixel", "Ptr", picture, "Int", x, "Int", y, "UInt", color)
Gdip_LockBits(picture, x, y, w, h, &stride, &scan, &data, use := 3, format := 0x26200A) {
	stride := scan := 0
	if (picture <= 0)
		return 2
	part := Buffer(16), NumPut("Int", x, "Int", y, "Int", w, "Int", h, part), data := Buffer(32, 0)
	if (failed := DllCall("gdiplus\GdipBitmapLockBits", "Ptr", picture, "Ptr", part, "UInt", use, "Int", format, "Ptr", data))
		return failed
	stride := NumGet(data, 8, "Int"), scan := NumGet(data, 16, "Ptr")
	return 0
}
Gdip_UnlockBits(picture, &data) => DllCall("gdiplus\GdipBitmapUnlockBits", "Ptr", picture, "Ptr", data)
Gdip_SaveBitmapToFile(picture_, path, quality := 75) {
	SplitPath path, , , &ending
	return DllCall("gdiplus\GdipSaveImageToFile", "Ptr", picture_, "Str", path, "Ptr", Picture.Encoder(ending), "Ptr", Picture.Quality(ending, quality))
}
Gdip_GraphicsFromImage(picture) => (DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", picture, "Ptr*", &g := 0), g)
Gdip_GraphicsFromHDC(canvas) => (DllCall("gdiplus\GdipCreateFromHDC", "Ptr", canvas, "Ptr*", &g := 0), g)
Gdip_DeleteGraphics(g) => DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
Gdip_GraphicsClear(g, color := 0x00FFFFFF) => DllCall("gdiplus\GdipGraphicsClear", "Ptr", g, "UInt", color)
Gdip_SetSmoothingMode(g, way) => DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", way)
Gdip_SetInterpolationMode(g, way) => DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", way)
Gdip_BrushCreateSolid(color := 0xFF000000) => (DllCall("gdiplus\GdipCreateSolidFill", "UInt", color, "Ptr*", &brush := 0), brush)
Gdip_DeleteBrush(brush) => DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
Gdip_CreatePen(color, thick) => (DllCall("gdiplus\GdipCreatePen1", "UInt", color, "Float", thick, "Int", 2, "Ptr*", &pen := 0), pen)
Gdip_DeletePen(pen) => DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
Gdip_FillRectangle(g, brush, x, y, w, h) => DllCall("gdiplus\GdipFillRectangle", "Ptr", g, "Ptr", brush, "Float", x, "Float", y, "Float", w, "Float", h)
Gdip_FillEllipse(g, brush, x, y, w, h) => DllCall("gdiplus\GdipFillEllipse", "Ptr", g, "Ptr", brush, "Float", x, "Float", y, "Float", w, "Float", h)
Gdip_DrawLine(g, pen, x1, y1, x2, y2) => DllCall("gdiplus\GdipDrawLine", "Ptr", g, "Ptr", pen, "Float", x1, "Float", y1, "Float", x2, "Float", y2)
Gdip_DrawLines(g, pen, points) => (list := Picture.Points(points), DllCall("gdiplus\GdipDrawLines", "Ptr", g, "Ptr", pen, "Ptr", list, "Int", points.Length))
Gdip_DrawImage(g, picture_, x, y, w := "", h := "", fromX := 0, fromY := 0, fromW := "", fromH := "", solid := 1) {
	Gdip_GetImageDimensions(picture_, &wide, &tall)
	fromW := (fromW = "") ? wide : fromW, fromH := (fromH = "") ? tall : fromH, w := (w = "") ? fromW : w, h := (h = "") ? fromH : h
	return Picture.Prototype.Put.Call({pencil: g}, {bitmap: picture_, width: wide, height: tall}, x, y, w, h, fromX, fromY, fromW, fromH, solid)
}
GetDC(window := 0) => DllCall("GetDC", "Ptr", window, "Ptr")
ReleaseDC(canvas, window := 0) => DllCall("ReleaseDC", "Ptr", window, "Ptr", canvas)
CreateCompatibleDC(canvas := 0) => DllCall("CreateCompatibleDC", "Ptr", canvas, "Ptr")
DeleteDC(canvas) => DllCall("DeleteDC", "Ptr", canvas)
SelectObject(canvas, thing) => DllCall("SelectObject", "Ptr", canvas, "Ptr", thing, "Ptr")
DeleteObject(thing) => DllCall("DeleteObject", "Ptr", thing)
BitBlt(to, x, y, w, h, from, fromX, fromY) => DllCall("BitBlt", "Ptr", to, "Int", x, "Int", y, "Int", w, "Int", h, "Ptr", from, "Int", fromX, "Int", fromY, "UInt", 0xCC0020)
CreateDIBSection(w, h, canvas := 0) {
	header := Buffer(40, 0), NumPut("UInt", 40, "Int", w, "Int", -h, "UShort", 1, "UShort", 32, header)
	return DllCall("CreateDIBSection", "Ptr", canvas, "Ptr", header, "UInt", 0, "Ptr*", 0, "Ptr", 0, "UInt", 0, "Ptr")
}
SetImage(control, handle) {
	if (before := SendMessage(0x172, 0, handle, control))
		DeleteObject(before)
	return before
}
#Include "%A_LineFile%\..\Picture.ahk"
