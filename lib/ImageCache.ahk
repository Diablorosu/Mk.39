; Diablo Macro - keeps the pictures for ImageSearch in memory
; Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.
; Usage: ImageSearch(&x, &y, x1, y1, x2, y2, "*5 " dm_Image("name.png")). A missing file is left to ImageSearch, which reports it
dm_Image(name)
{
	static handles := Map()
	if handles.Has(name)
		return handles[name]
	path := A_WorkingDir "\dm_image_assets\" name
	try
		return handles[name] := "HBITMAP:*" LoadPicture(path, , &type)
	catch
		return path
}

; a picture of a part of the screen, for several searches in a row: every look at the screen waits for the next frames (31 ms on D's PC)
class dm_Picture
{
	bitmap := 0
	__New(x, y, w, h)
	{
		; only what is on the screen: all monitors together
		left := SysGet(76), top := SysGet(77), right := left + SysGet(78), bottom := top + SysGet(79)
		w := Min(x + w, right) - (x := Max(x, left)), h := Min(y + h, bottom) - (y := Max(y, top))
		this.x := x, this.y := y, this.w := w, this.h := h
		if (w > 0 && h > 0)
			this.bitmap := Gdip_BitmapFromScreen(x "|" y "|" w "|" h)
	}
	__Delete() => (this.bitmap > 0) && Gdip_DisposeImage(this.bitmap)
	; one of the pictures in bitmaps, in the part x, y, w, h of the screen. foundX and foundY: its place on the screen
	Find(needle, x, y, w, h, variation := 0, direction := 1, &foundX := 0, &foundY := 0)
	{
		left := Max(0, x-this.x), top := Max(0, y-this.y), right := Min(this.w, x+w-this.x), bottom := Min(this.h, y+h-this.y)
		if (this.bitmap <= 0 || right <= left || bottom <= top || Gdip_ImageSearch(this.bitmap, needle, &pos, left, top, right, bottom, variation, , direction) != 1)
			return 0
		foundX := this.x + SubStr(pos, 1, InStr(pos, ",")-1), foundY := this.y + SubStr(pos, InStr(pos, ",")+1)
		return 1
	}
	Color(x, y) => (this.bitmap > 0) ? Gdip_GetPixel(this.bitmap, x - this.x, y - this.y) & 0xFFFFFF : 0
}

; ImageSearch for one of the pictures. If it shows a word and isn't found exactly, it is searched for as text (see TextSearch.ahk)
; view: a dm_Picture to search in; it has to contain the area. Without it the screen is read, once for both searches
dm_ImageSearch(&x, &y, x1, y1, x2, y2, options, name, view := 0)
{
	static words := Map(), small := Map(), exact := Map()
	if !exact.Has(name)
		exact[name] := (SubStr(image := dm_Image(name), 1, 9) = "HBITMAP:*") ? Gdip_CreateBitmapFromHBITMAP(SubStr(image, 10)) : 0 ; the same pixels that ImageSearch compares
	if exact[name]
		OwnPictures.Files[exact[name]] := name
	if (!exact[name] || !RegExMatch(options, "^\*(\d+)$", &variation)) ; a missing file, or a transparent colour
		return ImageSearch(&x, &y, x1, y1, x2, y2, options " " dm_Image(name))
	if !view
		view := dm_Picture(x1, y1, x2-x1+1, y2-y1+1)
	if (view.bitmap <= 0)
		return 0
	left := Max(0, x1-view.x), top := Max(0, y1-view.y), right := Min(view.w, x2-view.x+1), bottom := Min(view.h, y2-view.y+1)
	if (right <= left || bottom <= top)
		return 0
	found := (Gdip_ImageSearch(view.bitmap, exact[name], &pos, left, top, right, bottom, variation[1]) = 1)
	if (!found && (limit := dm_Text.FileLimit(name)))
	{
		if (x2-x1 <= 310 && y2-y1 <= 40 && dm_Ocr.Ready()) ; the title of a quest: read it
			return dm_TitleHas(x1, y1, x2, y2, RegExReplace(name, "i)\.png$")) ? (x := x1, y := y1, 1) : 0
		if !words.Has(name)
			words[name] := Gdip_CreateBitmapFromFile(A_WorkingDir "\dm_image_assets\" name)
		if !(needle := words[name])
			return 0
		dm_Text.Needles[needle] := limit, OwnPictures.Files[needle] := name
		if !(found := (Gdip_ImageSearch(view.bitmap, needle, &pos, left, top, right, bottom) = 1)) && (x2-x1 <= 310) ; the quest log: since Beesmas 2026 its titles are smaller
		{
			if !small.Has(name)
				small[name] := dm_SmallTitle(needle), dm_Text.Needles[small[name]] := limit, OwnPictures.Files[small[name]] := name
			found := (Gdip_ImageSearch(view.bitmap, small[name], &pos, left, top, right, bottom) = 1)
		}
	}
	if found
		x := view.x + SubStr(pos, 1, InStr(pos, ",")-1), y := view.y + SubStr(pos, InStr(pos, ",")+1)
	return found
}
dm_SmallTitle(pBitmap)
{
	static size := 0.853
	Gdip_GetImageDimensions(pBitmap, &w, &h)
	p := Gdip_CreateBitmap(nw := Round(w*size), nh := Round(h*size)), g := Gdip_GraphicsFromImage(p), Gdip_SetInterpolationMode(g, 7)
	Gdip_GraphicsClear(g, 0xFFE5F0F7), Gdip_DrawImage(g, pBitmap, 0, 0, nw, nh, 0, 0, w, h), Gdip_DeleteGraphics(g)
	return p
}
; is this name in the title of a quest? The face at the left and the box at the right are left out
dm_TitleHas(x1, y1, x2, y2, name)
{
	static place := "", title := "", read := 0
	if (place != x1 "," y1 || A_TickCount-read > 2000)
	{
		pBM := Gdip_BitmapFromScreen(x1+44 "|" y1 "|" x2-x1-72 "|" y2-y1)
		title := dm_Letters(dm_Ocr.Text(pBM)), Gdip_DisposeImage(pBM), place := x1 "," y1, read := A_TickCount
	}
	return !!InStr(title, dm_Letters(name))
}
#Include "%A_LineFile%\..\ReadText.ahk"
