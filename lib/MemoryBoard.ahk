class MemoryBoard {
	__New(game) {
		dm_GamePlace()
		this.x := windowX + windowWidth // 2, this.y := windowY + windowHeight // 2, this.game := game
		this.wide := (game = "") ? this.LooksWide() : (game = "Extreme" || game = "Winter")
		this.tiles := []
		Loop this.wide ? 5 : 4 {
			column := A_Index
			Loop 4
				this.tiles.Push({x: this.x - 200 + 80 * column - (this.wide ? 40 : 0), y: this.y - 200 + 80 * A_Index, pic: 0, gone: 0, unwanted: 0})
		}
	}
	__Delete() {
		for tile in this.tiles
			if tile.pic
				Gdip_DisposeImage(tile.pic)
	}
	Sees(picture, x, y, w, h, variation, direction := 1) {
		view := Gdip_BitmapFromScreen(this.x + x "|" this.y + y "|" w "|" h)
		there := dm_Seen(view, bitmaps[picture], , , , , , variation, , direction) = 1, Gdip_DisposeImage(view)
		return there
	}
	Open() => this.Sees("MMTitle", -250, -210, 500, 50, 8)
	LooksWide() {
		view := Gdip_BitmapFromScreen(this.x - 215 "|" this.y - 190 "|1|1"), c := Gdip_GetPixel(view, 0, 0), Gdip_DisposeImage(view)
		return Abs((c >> 16 & 255) - 235) < 20 && Abs((c >> 8 & 255) - 200) < 20 && Abs((c & 255) - 76) < 30
	}
	TurnsLeft(number) => this.Sees("Chances" number, -275 - (this.wide ? 40 : 0), -146, 100, 100, 10, 2)
	Play() {
		last := next := 0
		Loop 10 {
			if (A_Index > 1 && !this.Open())
				return
			if next {
				Loop 1000 {
					if (last := this.TurnsLeft(1))
						break
					Sleep 10
				}
			}
			pair := this.KnownPair(), first := pair ? pair[1] : this.Covered()
			if !first
				return
			this.Turn(first), next := next || this.TurnsLeft(2)
			second := pair ? pair[2] : this.Partner(first, last)
			if (!second && !(second := this.Covered(first)))
				return
			this.Turn(second)
			if (pair || this.Same(first, second))
				first.gone := second.gone := 1
			if last
				return
		}
	}
	KnownPair() {
		for i, a in this.tiles
			for j, b in this.tiles
				if (j > i && !a.unwanted && !b.unwanted && this.Same(a, b))
					return [a, b]
		return 0
	}
	Partner(tile, last) {
		for other in this.tiles
			if (other != tile && (last || !other.unwanted) && this.Same(tile, other))
				return other
		return 0
	}
	Same(a, b) => a.pic && b.pic && !a.gone && !b.gone && dm_Seen(a.pic, b.pic, , , , , , 10, , 2) = 1
	Covered(except := 0) {
		for wanted in ["new", "seen"] {
			some := []
			for tile in this.tiles
				if (tile != except && !tile.gone && (wanted = "seen" || !tile.pic))
					some.Push(tile)
			if some.Length
				return some[Random(1, some.Length)]
		}
		return 0
	}
	Turn(tile) {
		MouseMove tile.x, tile.y
		Sleep 400
		dm_SendInput "{Click Down}"
		Sleep 100
		dm_SendInput "{Click Up}"
		Sleep 100
		MouseMove this.x, this.y - 190
		Sleep 400
		shown := 0
		Loop 300 {
			view := Gdip_BitmapFromScreen(tile.x - 35 "|" tile.y - 20 "|45|30")
			shown := dm_Seen(view, bitmaps["MMBorder"], , , , 8, 20, 1, , 2) = 1 && !this.Plain(view)
			Gdip_DisposeImage(view)
			if shown
				break
			Sleep 10
		}
		Sleep 300
		if (shown && !tile.pic)
			tile.pic := Gdip_BitmapFromScreen(tile.x - 25 "|" tile.y - 25 "|50|50"), tile.unwanted := this.Unwanted(tile.pic)
	}
	Plain(view) {
		first := Gdip_GetPixel(view, 26, 11)
		Loop 9
			if (Gdip_GetPixel(view, 26 + A_Index, 11 + A_Index) != first || Gdip_GetPixel(view, 35 - A_Index, 11 + A_Index) != first)
				return 0
		return 1
	}
	Unwanted(pic) {
		if ((item := GamePictures.Prize(pic)) = "")
			return (this.KeepUnknown(pic), 0)
		if !MemoryPrizes().Has(item)
			return 0
		crossed := %item%MatchIgnore
		return this.game ? !!(crossed & MemoryGames()[this.game].bit) : crossed = MemoryPrizes()[item].games
	}
	KeepUnknown(pic) {
		static folder := "settings\diagnostics\prizes"
		try {
			DirCreate folder
			file := folder "\" OwnPictures.Print(pic, 50, 50) ".png"
			if !FileExist(file)
				Gdip_SaveBitmapToFile(pic, file)
		}
	}
}
