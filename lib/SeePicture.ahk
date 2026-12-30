#Include "%A_LineFile%\..\Drawing.ahk"
#Include "%A_LineFile%\..\FindPicture.ahk"
#Include "%A_LineFile%\..\TextSearch.ahk"
#Include "%A_LineFile%\..\ColorShare.ahk"
#Include "%A_LineFile%\..\OwnPictures.ahk"
dm_Seen(view, small, &spot := "", left := 0, top := 0, right := 0, bottom := 0, near := 0, clear := "", order := 1, most := 1) {
	static orders := ["top left", "bottom left", "bottom right", "top right", "left top", "left bottom", "right bottom", "right top"]
	spot := ""
	if !(view > 0 && small > 0)
		return 0
	big := LockedPicture(view, DotFormat(view)), little := (clear = "") ? LockedPicture(small) : LockedPicture.Without(small, clear)
	if !(big.pixels && little.pixels)
		return 0
	area := [Max(0, left), Max(0, top), right || big.width, bottom || big.height], how := {near: near, order: orders[order], area: area}
	if (most != 1) {
		found := FindEveryPicture(big, little, how)
		while (most && found.Length > most)
			found.Pop()
		for one in found
			spot .= (A_Index = 1 ? "" : "`n") one.x "," one.y
		return found.Length
	}
	word := dm_Text.Needles.Get(small, 0)
	if !(there := word ? 0 : FindPicture(big, little, &x, &y, how)) && word
		there := dm_Text.Find(big.Told(), little.Told(), &x, &y, area[1], area[2], area[3], area[4], word)
	if !there
		return 0
	big := little := 0
	spot := x "," y, OwnPictures.Keep(view, small, x, y)
	return 1
}
DotFormat(picture_) => (DllCall("gdiplus\GdipGetImagePixelFormat", "Ptr", picture_, "Int*", &format := 0), format = 0x22009 ? format : 0x26200A)
class LockedPicture {
	__New(handle, format := 0x26200A) {
		Gdip_GetImageDimensions(handle, &w, &h), this.width := w, this.height := h, this.handle := handle, this.pixels := 0
		if (w && h && !Gdip_LockBits(handle, 0, 0, w, h, &stride, &scan, &data, 1, format))
			this.data := data, this.pixels := scan, this.stride := stride
	}
	Told() => {scan: this.pixels, stride: this.stride, w: this.width, h: this.height}
	static Without(handle, color) {
		one := LockedPicture(handle)
		if !one.pixels
			return one
		size := Abs(one.stride) * one.height, start := Min(0, one.stride) * (one.height - 1), copy := Buffer(size), DllCall("RtlMoveMemory", "Ptr", copy, "Ptr", one.pixels + start, "UPtr", size)
		Loop size // 4
			if (NumGet(copy, at := (A_Index - 1) * 4, "UInt") & 0xFFFFFF = color)
				NumPut("UInt", color, copy, at)
		return {pixels: copy.Ptr - start, memory: copy, width: one.width, height: one.height, stride: one.stride, Told: (this) => {scan: this.pixels, stride: this.stride, w: this.width, h: this.height}}
	}
	__Delete() => this.pixels ? Gdip_UnlockBits(this.handle, &data := this.data) : 0
}
