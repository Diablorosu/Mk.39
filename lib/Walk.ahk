#Include "BuffNumber.ahk"
#Include "Picture.ahk"
offsetY := 0
LookTime := AwayTime := NowBuffs := 0
Walk(tiles, hasteCap := 0, watch := 0) {
	Stride.Go(tiles, () => SpeedNow(hasteCap), watch, Others)
	Others(&busy, &away) {
		global LookTime, AwayTime
		busy := LookTime * 1000, away := AwayTime * 1000, LookTime := AwayTime := 0
	}
}
Calm(most := 25) {
	; a count of tiles is only exact at the usual speed: waits until Haste is over
	began := A_TickCount, first := last := SpeedNow()
	while (NowBuffs && (NowBuffs.haste || NowBuffs.hastePlus || NowBuffs.coconut) && A_TickCount - began < most * 1000)
		Sleep(100), last := SpeedNow()
	try FileAppend(FormatTime(, "HH:mm:ss") " calm after " Round((A_TickCount - began) / 1000, 1) " s, speed " Round(first, 1) " to " Round(last, 1) "`n", "settings\walk_log.txt")
}
SpeedNow(hasteCap := 0) {
	global NowBuffs
	static row := 0
	dm_GamePlace()
	if !windowWidth
		return 0
	if (!row || row.width != windowWidth)
		row := BuffRow(windowWidth)
	row.Take(windowX, windowY + offsetY + 48)
	buffs := {haste: Max(0, ReadHaste(row.dots, row.width, &coconut) - hasteCap), coconut: coconut, bear: 0}
	buffs.hastePlus := row.Line(0xEDDB4C, 20), buffs.oil := row.Has("oil"), buffs.smoothie := row.Has("smoothie"), buffs.bear := row.Has("bear")
	NowBuffs := buffs
	return Stride.Speed({bare: base_movespeed, gear: movespeed_gear}, buffs)
}
class BuffRow {
	static folder := A_WorkingDir "\dm_image_assets\own\buffs\", hidden := 12
	__New(width) {
		this.width := width, this.dc := CreateCompatibleDC()
		head := Buffer(40, 0), NumPut("UInt", 40, "Int", width, "Int", -30, "UShort", 1, "UShort", 32, head)
		this.dib := DllCall("CreateDIBSection", "Ptr", this.dc, "Ptr", head, "UInt", 0, "Ptr*", &dots := 0, "Ptr", 0, "UInt", 0, "Ptr")
		this.dots := dots, this.before := SelectObject(this.dc, this.dib), this.drawings := Map()
	}
	Take(x, y) {
		screen := GetDC()
		BitBlt(this.dc, 0, 0, this.width, 30, screen, x, y)
		ReleaseDC(screen), DllCall("GdiFlush")
	}
	Has(name) {
		if !this.drawings.Has(name)
			this.drawings[name] := this.Load(name)
		if !(dots := this.drawings[name]).Length
			return 0
		allowed := dots.Length // 5
		Loop Min(this.width // 38, 30) {
			left := (A_Index - 1) * 38, wrong := 0
			for dot in dots {
				seen := NumGet(this.dots, (dot[2] * this.width + left + dot[1]) * 4, "UInt")
				if ((Abs((seen >> 16 & 255) - dot[3]) > 35 || Abs((seen >> 8 & 255) - dot[4]) > 35 || Abs((seen & 255) - dot[5]) > 35) && ++wrong > allowed)
					continue 2
			}
			return 1
		}
		return 0
	}
	Load(name) {
		dots := []
		if !FileExist(path := BuffRow.folder name ".png")
			return dots
		made := Picture.Load(path)
		Loop 24 - BuffRow.hidden {
			y := A_Index - 1
			Loop made.width
				if ((color := made.Color(x := A_Index - 1, y + BuffRow.hidden)) >> 24 > 200)
					dots.Push([x, y, color >> 16 & 255, color >> 8 & 255, color & 255])
		}
		return dots
	}
	Line(color, long) {
		Loop 5 {
			y := 30 - A_Index * 2, x := long - 1
			while (x < this.width) {
				if (NumGet(this.dots, (y * this.width + x) * 4, "UInt") & 0xFFFFFF = color) {
					Loop long - 1
						if (NumGet(this.dots, (y * this.width + x - A_Index) * 4, "UInt") & 0xFFFFFF != color)
							break
						else if (A_Index = long - 1)
							return 1
				}
				x += long
			}
		}
		return 0
	}
}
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
	if !icon
		return (A_TickCount - seen < 500) ? last : (last := 0)
	seen := A_TickCount
	return last := haste
	Bright(x, y) => (p := NumGet(bits, (y*width + x)*4, "UInt"), ((p>>16 & 255) + (p>>8 & 255) + (p & 255)) // 3)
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
				x := left + 38, at := x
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
		return FindBuffDigit(number) || ((dark < 10 || !last) ? 1 : last)
	}
}
