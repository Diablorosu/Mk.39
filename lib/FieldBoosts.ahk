class FieldBoosts {
	static known := 0, row := 0, taken := 0, learned := "settings\pictures\boost"
	static Ink(file) {
		made := Picture.Load(file), list := []
		Loop 24 {
			y := A_Index - 1, edge := made.Color(1, y)
			Loop 38 {
				color := made.Color(x := A_Index - 1, y)
				if (color >> 24 > 200 && (edge >> 24 < 200 || Max(Abs((color >> 16 & 255) - (edge >> 16 & 255)), Abs((color >> 8 & 255) - (edge >> 8 & 255)), Abs((color & 255) - (edge & 255))) > 48))
					list.Push([x, y, color >> 16 & 255, color >> 8 & 255, color & 255])
			}
		}
		return {ink: list, around: [], tone: 0}
	}
	static Gold(color) => (r := color >> 16 & 255, g := color >> 8 & 255, b := color & 255, r > 90 && r < 245 && Abs(r * 0.88 - g) < 26 && b < g * 0.72 && b > g * 0.2)
	static Load() {
		all := Map()
		for folder in ["dm_image_assets\own\boost", this.learned]
			Loop Files folder "\*.png"
				all[SubStr(A_LoopFileName, 1, -4)] := this.Ink(A_LoopFileFullPath)
		return all
	}
	static Now() {
		if !this.known
			this.known := this.Load()
		dm_GamePlace(), found := Map()
		if (windowWidth < 300)
			return found
		if (!this.row || this.row.width != windowWidth)
			this.row := Shot(windowWidth, 160)
		if (A_TickCount - this.taken > 250)
			this.row.Take(windowX, windowY), this.taken := A_TickCount
		top := dm_GameTop() + 2 + BuffBar.down
		Loop windowWidth // 38 {
			left := (A_Index - 1) * 38, corner := this.row.Color(left + 1, top + 36)
			if !(this.Gold(corner) && this.Gold(this.row.Color(left + 36, top + 36)))
				continue
			best := "", most := 0.72
			for field, one in this.known
				if (one.ink.Length > 40 && (share := BuffBar.Share(this.row, left, top, one, most)) > most)
					best := field, most := share
			if (best != "")
				found[best] := BuffBar.Number(this.row, left, top)
			else if !found.Has("?")
				found["?"] := left
		}
		return found
	}
	static Learn(fields) {
		if !((now := this.Now()).Has("?") && dm_Ocr.Ready())
			return ""
		view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 "|" windowY + windowHeight // 2 "|" windowWidth // 2 "|" windowHeight // 2)
		text := dm_Letters(dm_Ocr.Text(view)), Gdip_DisposeImage(view), name := ""
		for field in fields
			if InStr(text, dm_Letters(field)) {
				if (name != "" || this.known.Has(StrReplace(StrLower(field), " ")))
					return ""
				name := StrReplace(StrLower(field), " ")
			}
		if (name = "")
			return ""
		DirCreate this.learned
		cell := Gdip_BitmapFromScreen(windowX + now["?"] "|" windowY + dm_GameTop() + 2 + BuffBar.down "|38|38")
		Gdip_SaveBitmapToFile(cell, this.learned "\" name ".png"), Gdip_DisposeImage(cell)
		this.known[name] := this.Ink(this.learned "\" name ".png")
		return name
	}
}
