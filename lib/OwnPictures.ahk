class OwnPictures
{
	static Folder := A_ScriptDir (DirExist(A_ScriptDir "\modules") ? "" : "\..") "\settings\diagnostics\own"
	static PerPicture := 3, Most := 3000, Pause := 120000
	static Files := Map(), Count := Map(), Last := Map(), Names := Map(), Kept := -1
	static Keep(screen, needle, x, y)
	{
		if (this.Kept >= this.Most || this.Count.Get(needle, 0) >= this.PerPicture || A_TickCount - this.Last.Get(needle, -this.Pause) < this.Pause)
			return
		try
		{
			this.Last[needle] := A_TickCount
			if (this.Kept < 0)
				this.Begin()
			Gdip_GetImageDimensions(needle, &w, &h), Gdip_GetImageDimensions(screen, &sw, &sh)
			if (w * h > 250000 || w < 3 && h < 3)
				return this.Count[needle] := this.PerPicture
			id := this.Print(needle, w, h), have := this.Names.Get(id, 0)
			this.Count[needle] := ++have
			if (have > this.PerPicture)
				return
			this.Names[id] := have
			left := Max(0, x - 40), top := Max(0, y - 30), right := Min(sw, x + w + 40), bottom := Min(sh, y + h + 30)
			cut := Gdip_CloneBitmapArea(screen, left, top, right - left, bottom - top)
			Gdip_SaveBitmapToFile(cut, this.Folder "\" id "-" have ".png"), Gdip_DisposeImage(cut)
			this.Pack(id "-" have)
			this.Kept++
			FileAppend(FormatTime(, "yyyy-MM-dd HH:mm:ss") "|" id "-" have "|" this.NameOf(needle) "|" w "x" h "|" x - left "," y - top "|"
				x "," y "|" sw "x" sh "|" A_ScriptName "`n", this.Folder "\list.txt", "UTF-8")
		}
		catch as e
		{
			this.Kept := this.Most
			try FileAppend(FormatTime(, "yyyy-MM-dd HH:mm:ss") "|error|" e.Message " (line " e.Line ")`n", this.Folder "\list.txt", "UTF-8")
		}
	}
	static Rarely() => this.Kept := (Random(1, 20) = 1) ? -1 : this.Most
	static Begin()
	{
		DirCreate(this.Folder), this.Kept := 0
		Loop Files this.Folder "\*.png"
			if RegExMatch(A_LoopFileName, "^(\w+)-(\d)\.png$", &m)
				this.Names[m[1]] := Max(this.Names.Get(m[1], 0), Integer(m[2])), this.Kept++
		if (this.Kept && !FileExist(this.Folder "\all.bin"))
			Loop Files this.Folder "\*.png"
				this.Pack(SubStr(A_LoopFileName, 1, -4))
	}
	static Pack(name)
	{
		bytes := FileRead(this.Folder "\" name ".png", "RAW"), file := FileOpen(this.Folder "\all.bin", "a", "UTF-8-RAW")
		file.Write(name "|" bytes.Size "`n"), file.RawWrite(bytes), file.Close()
	}
	static Print(needle, w, h)
	{
		if Gdip_LockBits(needle, 0, 0, w, h, &stride, &scan, &data, 1)
			return w "x" h
		sum := 0
		Loop h
			sum := DllCall("ntdll\RtlComputeCrc32", "UInt", sum, "Ptr", scan + (A_Index - 1) * stride, "UInt", w * 4, "UInt")
		Gdip_UnlockBits(needle, &data)
		return w "x" h "_" Format("{:08x}", sum)
	}
	static NameOf(needle)
	{
		global bitmaps
		if this.Files.Has(needle)
			return this.Files[needle]
		if !(IsSet(bitmaps) && bitmaps is Map)
			return ""
		for name, value in bitmaps
		{
			if (value is Map || value is Array)
			{
				for part, inner in value
					if (inner == needle)
						return name "." part
			}
			else if (value == needle)
				return name
		}
		return ""
	}
}
