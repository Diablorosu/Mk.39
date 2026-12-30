#Include "%A_LineFile%\..\GamePictures.ahk"
#Include "%A_LineFile%\..\ReadText.ahk"
dm_ImageSearch(&x, &y, x1, y1, x2, y2, near, name, view := 0)
{
	name := RegExReplace(name, "i)\.png$"), needles := GamePictures.Word(name).Clone(), near := Integer(LTrim(near, "*"))
	if (cut := GamePictures.Cut(name))
		needles.InsertAt(1, cut)
	if !needles.Length
		return 0
	if !view
		view := dm_Picture(x1, y1, x2 - x1 + 1, y2 - y1 + 1)
	left := Max(0, x1 - view.x), top := Max(0, y1 - view.y), right := Min(view.w, x2 - view.x + 1), bottom := Min(view.h, y2 - view.y + 1)
	if (view.bitmap <= 0 || right <= left || bottom <= top)
		return 0
	for needle in needles
		if (dm_Seen(view.bitmap, needle, &spot, left, top, right, bottom, near) = 1)
			return (at := StrSplit(spot, ","), x := view.x + at[1], y := view.y + at[2], 1)
	return 0
}
class dm_Picture
{
	bitmap := 0
	__New(x, y, w, h)
	{
		left := SysGet(76), top := SysGet(77), right := left + SysGet(78), bottom := top + SysGet(79)
		w := Min(x + w, right) - (x := Max(x, left)), h := Min(y + h, bottom) - (y := Max(y, top))
		this.x := x, this.y := y, this.w := w, this.h := h
		if (w > 0 && h > 0)
			this.bitmap := Gdip_BitmapFromScreen(x "|" y "|" w "|" h)
	}
	__Delete() => (this.bitmap > 0) && Gdip_DisposeImage(this.bitmap)
	Find(needle, x, y, w, h, variation := 0, direction := 1, &foundX := 0, &foundY := 0)
	{
		left := Max(0, x-this.x), top := Max(0, y-this.y), right := Min(this.w, x+w-this.x), bottom := Min(this.h, y+h-this.y)
		if (this.bitmap <= 0 || right <= left || bottom <= top || dm_Seen(this.bitmap, needle, &pos, left, top, right, bottom, variation, , direction) != 1)
			return 0
		foundX := this.x + SubStr(pos, 1, InStr(pos, ",")-1), foundY := this.y + SubStr(pos, InStr(pos, ",")+1)
		return 1
	}
	Color(x, y) => (this.bitmap > 0) ? Gdip_GetPixel(this.bitmap, x - this.x, y - this.y) & 0xFFFFFF : 0
}
