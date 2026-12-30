class WalkView
{
	static Columns := 48, Rows := 27
	StillTime := 0, at := 0, Most := 0, Least := 100
	time := 0, since := 0, bees := 0
	__New()
	{
		info := Buffer(40, 0), NumPut("UInt", 40, "Int", WalkView.Columns, "Int", -WalkView.Rows, "UShort", 1, "UShort", 32, info)
		this.dc := CreateCompatibleDC(), this.now := Buffer(WalkView.Columns * WalkView.Rows * 4), this.old := Buffer(this.now.Size), this.first := Buffer(this.now.Size)
		this.bitmap := DllCall("CreateDIBSection", "Ptr", this.dc, "Ptr", info, "UInt", 0, "Ptr*", &bits := 0, "Ptr", 0, "UInt", 0, "Ptr")
		this.bits := bits, this.before := SelectObject(this.dc, this.bitmap)
		DllCall("SetStretchBltMode", "Ptr", this.dc, "Int", 3)
	}
	__Delete() => (SelectObject(this.dc, this.before), DeleteObject(this.bitmap), DeleteDC(this.dc))
	Still()
	{
		if ((gap := A_TickCount - this.time) < 250)
			return (this.StillTime > 0)
		first := (gap > 1000), this.time := A_TickCount
		this.Take()
		if first
			return (this.StillTime := 0)
		change := this.Compare(this.old)
		this.Most := Max(this.Most, change), this.Least := Min(this.Least, change)
		if (change >= 25)
			return (this.StillTime := 0)
		if (this.StillTime && this.Compare(this.first) >= 25)
			return (this.StillTime := 0)
		if !this.StillTime
			DllCall("RtlMoveMemory", "Ptr", this.first, "Ptr", this.old, "UPtr", this.old.Size), this.since := A_TickCount - gap, this.bees := 0
		this.bees := Max(this.bees, change), this.StillTime := A_TickCount - this.since
		if !this.bees
			return (this.StillTime := 0)
		return 1
	}
	Take()
	{
		DllCall("RtlMoveMemory", "Ptr", this.old, "Ptr", this.now, "UPtr", this.now.Size)
		dm_GamePlace()
		screen := GetDC()
		DllCall("StretchBlt", "Ptr", this.dc, "Int", 0, "Int", 0, "Int", WalkView.Columns, "Int", WalkView.Rows, "Ptr", screen
			, "Int", windowX + windowWidth * 22 // 100, "Int", windowY + windowHeight * 18 // 100, "Int", windowWidth * 76 // 100, "Int", windowHeight * 62 // 100, "UInt", 0x00CC0020)
		ReleaseDC(screen), DllCall("GdiFlush")
		DllCall("RtlMoveMemory", "Ptr", this.now, "Ptr", this.bits, "UPtr", this.now.Size)
	}
	Compare(earlier)
	{
		differ := 0, points := 0
		Loop WalkView.Rows
		{
			y := A_Index - 1
			Loop WalkView.Columns
			{
				x := A_Index - 1
				if (x > 9 && x < 25 && y > 7)
					continue
				a := NumGet(this.now, at := (y * WalkView.Columns + x) * 4, "UInt"), b := NumGet(earlier, at, "UInt")
				differ += (Abs((a>>16 & 255) - (b>>16 & 255)) + Abs((a>>8 & 255) - (b>>8 & 255)) + Abs((a & 255) - (b & 255)) > 45), points++
			}
		}
		return Round(100 * differ / points)
	}
}
