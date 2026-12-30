class MemoryBoard {
	__New(game) {
		dm_GamePlace()
		this.x := windowX + windowWidth // 2, this.y := windowY + windowHeight // 2, this.game := game
		this.wide := (game = "") ? this.LooksWide() : (game = "Extreme" || game = "Winter")
		this.tiles := []
		Loop this.wide ? 5 : 4 {
			column := A_Index
			Loop 4
				this.tiles.Push({x: this.x - 200 + 80 * column - (this.wide ? 40 : 0), y: this.y - 200 + 80 * A_Index, pic: 0, item: "", gone: 0})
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
		this.wishes := this.Ranks(), this.played := 0, this.seen := "", this.two := 0
		Loop 20 {
			if (A_Index > 1 && !this.Open())
				break
			left := this.Left(), pairs := this.Pairs()
			if (pairs.Length && (!left || pairs.Length >= left))
				first := pairs[1][1], second := pairs[1][2], this.Turn(first)
			else {
				if !(first := this.Fresh())
					if pairs.Length
						first := pairs[1][1]
					else if !(first := this.Any())
						break
				this.Turn(first)
				if !(second := this.Partner(first, left = 1) || this.Fresh(first) || this.Partner(first, 1) || this.Any(first))
					break
			}
			this.Turn(second), this.played++
			this.seen .= " | " this.About(first) " + " this.About(second)
			if (left != 1 && this.Stay(first, second))
				first.gone := second.gone := 1, this.seen .= " pair"
			if (left = 1)
				break
		}
		this.Ended()
	}
	Ranks() => MemoryWishes.Ranks(this.game || (this.wide ? "Extreme" : "Mega"), (name) => Form.Value(name))
	Left() {
		if (this.two && this.TurnsLeft(1))
			return 1
		if (this.two := this.two || this.TurnsLeft(2)) && this.TurnsLeft(2)
			return 2
		return (all := this.game ? Number(Form.Value("MemoryTurns" this.game) || 0) : 0) ? Max(1, all - this.played) : 0
	}
	Ended() {
		if (this.game && this.played > 2)
			Form.Keep("MemoryTurns" this.game, this.played)
		try FileAppend(FormatTime(, "yyyy-MM-dd HH:mm:ss ") (this.game || "?") ", " this.played " turns" this.seen "`n", "settings\diagnostics\memory match.txt")
	}
	About(tile) => (tile.item || (tile.pic ? "?" : "not seen")) " " this.At(tile)
	At(tile) {
		for at, one in this.tiles
			if (one = tile)
				return at
	}
	Rank(tile) => this.wishes.Get(tile.item, this.wishes["Other"])
	Pairs() {
		pairs := []
		for i, a in this.tiles
			for j, b in this.tiles
				if (j > i && this.Same(a, b) && (rank := this.Rank(a))) {
					at := 1
					while (at <= pairs.Length && pairs[at][3] <= rank)
						at++
					pairs.InsertAt(at, [a, b, rank])
				}
		return pairs
	}
	Partner(tile, unwanted) {
		for other in this.tiles
			if (other != tile && (unwanted || this.Rank(tile)) && this.Same(tile, other))
				return other
		return 0
	}
	Same(a, b) {
		if (!a.pic || !b.pic || a.gone || b.gone || a.item != b.item)
			return 0
		inner := Gdip_CloneBitmapArea(b.pic, 4, 4, 42, 42), same := dm_Seen(a.pic, inner, , , , , , 14) = 1, Gdip_DisposeImage(inner)
		return same
	}
	Fresh(except := 0) => this.Pick((tile) => tile != except && !tile.pic && !tile.gone)
	Any(except := 0) => this.Pick((tile) => tile != except && !tile.gone)
	Pick(fits) {
		some := []
		for tile in this.tiles
			if fits(tile)
				some.Push(tile)
		return some.Length ? some[Random(1, some.Length)] : 0
	}
	Turn(tile) {
		Loop 2 {
			MouseMove tile.x, tile.y
			Sleep 300
			dm_SendInput "{Click Down}"
			Sleep 100
			dm_SendInput "{Click Up}"
			Sleep 100
			MouseMove this.x, this.y - 190
			if (pic := this.Shown(tile)) {
				if tile.pic
					return Gdip_DisposeImage(pic)
				return (tile.pic := pic, tile.item := GamePictures.Prize(pic), tile.item = "" ? this.KeepUnknown(pic) : 0)
			}
		}
	}
	View(tile) => Gdip_BitmapFromScreen(tile.x - 25 "|" tile.y - 25 "|50|50")
	Shown(tile) {
		last := kept := 0, same := 0, stop := A_TickCount + 2500
		while (A_TickCount < stop && same < 2) {
			Sleep 40
			view := this.View(tile), points := this.Points(view)
			if this.Back(points)
				Gdip_DisposeImage(view), last := 0, same := 0
			else
				same := (last && this.Alike(points, last)) ? same + 1 : 0, last := points, kept && Gdip_DisposeImage(kept), kept := view
		}
		return kept
	}
	Stay(a, b) {
		stop := A_TickCount + 2500
		while (A_TickCount < stop) {
			Sleep 60
			view := this.View(a), one := this.Back(this.Points(view)), Gdip_DisposeImage(view), view := this.View(b), two := this.Back(this.Points(view)), Gdip_DisposeImage(view)
			if (one && two)
				return 0
		}
		return !one && !two
	}
	Points(view) {
		points := []
		Loop 36
			points.Push(Gdip_GetPixel(view, 5 + Mod(A_Index - 1, 6) * 8, 5 + (A_Index - 1) // 6 * 8) & 0xFFFFFF)
		return points
	}
	Back(points) {
		for c in points
			if !this.Near(c, 0xB1803E, 8)
				return 0
		return 1
	}
	Alike(a, b) {
		for at, c in a
			if !this.Near(c, b[at], 4)
				return 0
		return 1
	}
	Near(a, b, most) => Abs((a >> 16 & 255) - (b >> 16 & 255)) <= most && Abs((a >> 8 & 255) - (b >> 8 & 255)) <= most && Abs((a & 255) - (b & 255)) <= most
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
