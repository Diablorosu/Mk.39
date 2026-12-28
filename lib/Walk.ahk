; How far the character has walked, from the speed that the buffs give at each moment. For walks only, see modules\walking.ahk, which sets
; base_movespeed and movespeed_gear (see Stride.ahk) and offsetY.
#Include "BuffNumber.ahk"
#Include "BuffStrips.ahk" ; bitmaps: one row out of the picture of each buff that changes the speed

offsetY := 0
LookTime := AwayTime := 0 ; seconds that AiWalk.ahk spent looking during a walk (the keys stay down), and away from the path to fetch a token

; comes back when this many tiles are walked.
; hasteCap: so many times of Haste don't count. watch: a function that is given the tiles done so far and returns 1 to stop
Walk(tiles, hasteCap := 0, watch := 0) {
	Stride.Go(tiles, () => SpeedNow(hasteCap), watch, Others)

	Others(&busy, &away) {
		global LookTime, AwayTime
		busy := LookTime * 1000, away := AwayTime * 1000, LookTime := AwayTime := 0
	}
}

; the speed in studs a second, 0 when the game is gone
SpeedNow(hasteCap := 0) {
	static row := 0
	GetRobloxClientPos()
	if !windowWidth
		return 0
	if (!row || row.width != windowWidth)
		row := BuffRow(windowWidth)
	row.Take(windowX, windowY + offsetY + 48)
	buffs := {haste: Max(0, ReadHaste(row.dots, row.width, &coconut) - hasteCap), coconut: coconut, bear: 0}
	buffs.hastePlus := row.Has("pBMHastePlus", 0), buffs.oil := row.Has("pBMOil", 4), buffs.smoothie := row.Has("pBMSmoothie", 4)
	for bear in ["Brown", "Black", "Panda", "Polar", "Gummy", "Science", "Mother"]
		if (buffs.bear := row.Has("pBMBear" bear, 8))
			break
	return Stride.Speed({bare: base_movespeed, gear: movespeed_gear}, buffs)
}

; the lower 30 rows of the small buff pictures. The same piece of memory is used again and again, and GDI+ looks at it in place
class BuffRow {
	__New(width) {
		this.width := width, this.dc := CreateCompatibleDC()
		head := Buffer(40, 0), NumPut("UInt", 40, "Int", width, "Int", -30, "UShort", 1, "UShort", 32, head) ; -30: the top row first
		this.dib := DllCall("CreateDIBSection", "Ptr", this.dc, "Ptr", head, "UInt", 0, "Ptr*", &dots := 0, "Ptr", 0, "UInt", 0, "Ptr")
		this.dots := dots, this.before := SelectObject(this.dc, this.dib)
		DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", width, "Int", 30, "Int", width * 4, "Int", 0x22009, "Ptr", dots, "Ptr*", &bitmap := 0)
		this.bitmap := bitmap
	}
	; Nothing is given back at the end: the walk is over then, GDI+ is closed already, and asking it once more brought up an error window

	Take(x, y) {
		screen := GetDC()
		BitBlt(this.dc, 0, 0, this.width, 30, screen, x, y)
		ReleaseDC(screen), DllCall("GdiFlush") ; only now is the picture surely there
	}
	Has(name, tolerance) => Gdip_ImageSearch(this.bitmap, bitmaps[name], , , 25, , 27, tolerance, , 2) = 1
}

/*
Reads how many times Haste is active from the row of buff icons. Returns 0 (no Haste) to 10; coconut: 1 if Coconut Haste is active as well.
	bits: the picture of the buff row, 30 rows of 32-bit pixels, from the top; width: pixels per row

The icons are 38 pixels wide. The lower part of the Haste icon is filled with 0xF0F0F0 for the time that is left, so its bottom row is
always one line of that colour. The Melody icon has the same background, but a black note where the running figure is grey.
*/
ReadHaste(bits, width, &coconut)
{
	static last := 0, seen := 0

	coconut := 0, x := 0, icon := 0
	Loop 2
	{
		if !(next := FindIcon(&x, &bottom))
			break
		if icon
			coconut := 1
		else
			icon := 1, haste := Stack(x, bottom)
		x += 38
	}
	if !icon ; an icon that grows for a moment, as a new one does, isn't recognised: go on with the last reading
		return (A_TickCount - seen < 500) ? last : (last := 0)
	seen := A_TickCount
	return last := haste

	Bright(x, y) => (p := NumGet(bits, (y*width + x)*4, "UInt"), ((p>>16 & 255) + (p>>8 & 255) + (p & 255)) // 3)

	; the next Haste icon from x on; bottom: its last row
	FindIcon(&x, &bottom)
	{
		at := x + 16
		while (at < width - 38)
		{
			Loop 9
			{
				y := 30 - A_Index
				if ((NumGet(bits, (y*width + at)*4, "UInt") & 0xFFFFFF) != 0xF0F0F0)
					continue
				left := at, right := at
				while (left > x && (NumGet(bits, (y*width + left - 1)*4, "UInt") & 0xFFFFFF) = 0xF0F0F0)
					left--
				while (right < width - 1 && right - left < 37 && (NumGet(bits, (y*width + right + 1)*4, "UInt") & 0xFFFFFF) = 0xF0F0F0)
					right++
				if (right - left < 37)
					continue
				figure := (Bright(left + 8, y - 10) + Bright(left + 9, y - 10) + Bright(left + 10, y - 10) + Bright(left + 11, y - 10)) // 4
				if (figure > 75 && figure < 170)
					return (x := left, bottom := y, 1)
				x := left + 38, at := x ; Melody: look on behind it
				break
			}
			at += 16
		}
		return 0
	}

	Stack(x, bottom)
	{
		number := [], dark := 0
		Loop 14
		{
			y := bottom - 16 + A_Index
			Loop 10
				number.Push(v := Bright(x + 25 + A_Index, y)), dark += (v < 60)
		}
		if (last > 1 && MatchBuffDigit(number, last) > 0.97)
			return last
		return FindBuffDigit(number) || ((dark < 10 || !last) ? 1 : last) ; no number: once
	}
}
