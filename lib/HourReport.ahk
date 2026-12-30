#Include "%A_LineFile%\..\Picture.ahk"
#Include "%A_LineFile%\..\HourFacts.ahk"
#Include "%A_LineFile%\..\Countdown.ahk"
class HourReport {
	static wide := 1500, high := 1440, back := 0xFF14161A, card := 0xFF1E2127, edge := 0xFF2D313A, grid := 0xFF343945, soft := 0xFF9AA3B2, white := 0xFFF2F4F8
	static honeyColor := 0xFFF7B733, bagColors := [[0, 0xFFE5342B], [0.5, 0xFFF7B733], [1, 0xFF39B54A]], stateColors := [0xFF93DB6E, 0xFFF7B733, 0xFF6B7280]
	static lines := [["redboost", "Red Boost", 10, 0xFFE46156], ["blueboost", "Blue Boost", 10, 0xFF56A4E4], ["whiteboost", "White Boost", 10, 0xFFE8E8E8], ["haste", "Haste", 10, 0xFFF0F0F0], ["focus", "Focus", 10, 0xFF22C55E]
		, ["bombcombo", "Bomb Combo", 10, 0xFFA0A0A0], ["balloonaura", "Balloon Aura", 10, 0xFF6078F0], ["inspire", "Inspire", 50, 0xFFF4EF14], ["reindeerfetch", "Reindeer Fetch", 10, 0xFFCC2C2C]]
	static spans := [["honeymark", "Honey Mark", 0xFFFFD119], ["pollenmark", "Pollen Mark", 0xFFFFE994], ["festivemark", "Festive Mark", 0xFFC84335], ["popstar", "Pop Star", 0xFF0096FF], ["melody", "Melody", 0xFFF0F0F0]
		, ["bear", "Bear Morph", 0xFFB26F3E], ["babylove", "Baby Love", 0xFF8DE4F3], ["jbshare", "Jelly Bean Share", 0xFFF9CCFF], ["guiding", "Guiding Star", 0xFFFFEF8E]]
	static now := [["clock", "Clock", ""], ["blessing", "Balloon Blessing", ""], ["bloat", "Bloat", ""], ["tideblessing", "Tide Blessing", ""], ["mondo", "Mondo Buff", ""]]
	static nectars := [["comforting", 0xFF7E9EB3], ["refreshing", 0xFF78B375], ["satisfying", 0xFFB398A7], ["motivating", 0xFF937DB3], ["invigorating", 0xFFB35951]]
	__New(facts, sum, about) {
		this.facts := facts, this.sum := sum, this.about := about, p := this.p := Picture(HourReport.wide, HourReport.high)
		p.Clear(HourReport.back)
		this.Honey(this.Box("Honey a second", 20, 20, 1040, 280))
		this.Bag(this.Box("Bag", 20, 316, 1040, 190))
		this.Buffs(this.Box("Buffs", 20, 522, 1040, 898))
		this.Hour(this.Box("Last hour", 1076, 20, 404, 250)), this.Session(this.Box("Session", 1076, 286, 404, 392))
		this.Present(this.Box("Now", 1076, 694, 404, 300)), this.Planters(this.Box("Planters", 1076, 1010, 404, 130))
		this.Counts(this.Box("Counts", 1076, 1156, 404, 144)), this.Lines(this.Box("", 1076, 1316, 404, 104))
	}
	Box(title, x, y, w, h) {
		this.p.RoundBox(HourReport.card, x, y, w, h, 10), this.p.RoundBoxLine(HourReport.edge, 2, x, y, w, h, 10)
		if (title != "")
			this.Write(title, x + 14, y + 8, 300, 20, HourReport.white, "start", true)
		return {x: x, y: y, w: w, h: h}
	}
	Write(text, x, y, w, size := 15, color := HourReport.soft, across := "start", bold := false) => this.p.Text(text, x, y, {w: w, h: size * 1.6, size: size, color: color, across: across, bold: bold})
	Plot(x, y, w, h, from, to, low, high, clock := true, steps := 4) {
		Loop steps + 1
			this.p.Line(HourReport.grid, 1, [[x, y + h * (A_Index - 1) / steps], [x + w, y + h * (A_Index - 1) / steps]])
		if clock
			this.Clock(x, y + h + 4, w, from, to)
		return {x: (time) => x + w * Max(0, Min(1, (time - from) / (to - from))), y: (value) => y + h - h * Max(0, Min(1, (value - low) / Max(1, high - low))), floor: y + h}
	}
	Clock(x, y, w, from, to) {
		Loop 7
			this.Write(FormatTime(DateAdd(A_Now, from + (to - from) * (A_Index - 1) / 6 - this.sum.to, "Seconds"), "HH:mm"), x + w * (A_Index - 1) / 6 - 30, y, 60, 13, , "middle")
	}
	Curve(plot, list, color, steps := false) {
		points := []
		for at, one in list {
			px := (plot.x)(one[1]), py := (plot.y)(one[2])
			if (steps && points.Length)
				points.Push([px, points[points.Length][2]])
			points.Push([px, py])
		}
		if steps && points.Length
			points.Push([(plot.x)(this.sum.to), points[points.Length][2]])
		if (points.Length < 2)
			return
		shape := points.Clone(), shape.Push([points[points.Length][1], plot.floor], [points[1][1], plot.floor])
		this.p.Shape((color & 0xFFFFFF) | 0x40000000, shape), this.p.Line(color, 2, points)
	}
	static Highest(list, least) {
		for one in list
			least := Max(least, one[2])
		return least
	}
	Numbers(x, y, h, low, high) {
		Loop 5
			this.Write(HourFacts.Short(high - (high - low) * (A_Index - 1) / 4), x, y + h * (A_Index - 1) / 4 - 10, 72, 13, , "end")
	}
	Honey(box) {
		sum := this.sum, high := HourReport.Highest(sum.rate, 100) * 1.05
		plot := this.Plot(box.x + 96, box.y + 46, box.w - 120, box.h - 82, sum.from, sum.to, 0, high)
		this.Numbers(box.x + 16, box.y + 46, box.h - 82, 0, high), this.Curve(plot, sum.rate, HourReport.honeyColor)
		if !sum.known
			this.Write("The honey couldn't be read", box.x, box.y + box.h // 2 - 14, box.w, 18, , "middle")
	}
	Bag(box) {
		sum := this.sum, x := box.x + 96, y := box.y + 40, w := box.w - 120, h := box.h - 76
		plot := this.Plot(x, y, w, h, sum.from, sum.to, 0, 100, , 2)
		for at, text in ["100%", "50%", "0%"]
			this.Write(text, box.x + 16, y + h * (at - 1) / 2 - 10, 72, 13, , "end")
		paint := Picture.Fade(x, y, w, h, [[0, HourReport.bagColors[1][2]], [0.5, HourReport.bagColors[2][2]], [1, HourReport.bagColors[3][2]]]), points := []
		for one in HourFacts.Since(this.facts.bag, sum.from)
			points.Push([(plot.x)(one[1]), (plot.y)(one[2])])
		if (points.Length > 1)
			this.p.Line(paint, 2, points)
	}
	Buffs(box) {
		sum := this.sum, x := box.x + 176, w := box.w - 200, y := box.y + 44, row := 62
		for one in HourReport.lines {
			list := HourFacts.Since(this.facts.buffs.Get(one[1], []), sum.from), plot := this.Plot(x, y, w, row - 12, sum.from, sum.to, 0, one[3], false, 2)
			this.Name(one[2], box.x + 14, y + 4), this.Write("x" Round(HourReport.Mean(list, sum.to), 2) " of " one[3], box.x + 14, y + 24, 156, 13)
			this.Curve(plot, list, one[4], true), y += row
		}
		for one in HourReport.spans {
			this.Name(one[2], box.x + 14, y + 2), this.p.Box(HourReport.back, x, y, w, 20), list := HourFacts.Since(this.facts.buffs.Get(one[1], []), sum.from)
			for at, seen in list {
				if (seen[2] <= 0)
					continue
				left := x + w * Max(0, seen[1] - sum.from) / 3600, right := x + w * ((list.Has(at + 1) ? list[at + 1][1] : Min(sum.to, seen[1] + 6)) - sum.from) / 3600
				this.p.Box(one[3], left, y, Max(1, right - left), 20)
			}
			y += 28
		}
		this.Clock(x, y - 2, w, sum.from, sum.to)
	}
	Name(text, x, y) => this.Write(text, x, y, 156, 15, HourReport.white)
	static Mean(list, to) {
		sum := 0, all := 0
		for at, one in list
			long := (list.Has(at + 1) ? list[at + 1][1] : to) - one[1], sum += one[2] * long, all += long
		return all ? sum / all : 0
	}
	Pair(box, y, name, value, size := 16, color := HourReport.white) => (this.Write(name, box.x + 14, box.y + y, 190, size), this.Write(value, box.x + 190, box.y + y, box.w - 204, size, color, "end", true))
	States(box, y, spent) {
		shares := HourFacts.Shares(spent), left := box.x + 14, all := box.w - 28
		for at, share in shares {
			if share
				this.p.Box(HourReport.stateColors[at], left, box.y + y, all * share / 100, 10), left += all * share / 100
			line := box.y + y + 14 + (at - 1) * 26
			this.p.Oval(HourReport.stateColors[at], box.x + 16, line + 7, 10, 10), this.Write(HourFacts.states[at], box.x + 34, line, 150, 15)
			this.Write(Countdown.Text(spent[at]) = "Ready" ? "0s" : Countdown.Text(spent[at]), box.x + 150, line, 160, 15, HourReport.white, "end"), this.Write(share "%", box.x + 320, line, 70, 15, HourReport.white, "end", true)
		}
	}
	Hour(box) {
		sum := this.sum, change := Round(sum.change)
		this.Pair(box, 40, "Honey earned", HourFacts.Short(sum.hour), 18), this.Pair(box, 72, "Average an hour", HourFacts.Short(sum.average), 18)
		if change
			this.Write((change > 0 ? "+" : "") change "% since the last report", box.x + 14, box.y + 104, box.w - 28, 14, (change > 0) ? 0xFF39B54A : 0xFFE5342B, "end")
		this.States(box, 138, sum.spentHour)
	}
	Session(box) {
		sum := this.sum, low := sum.honeyNow, high := 0
		this.Pair(box, 38, "Honey now", HourFacts.Short(sum.honeyNow), 18), this.Pair(box, 68, "Honey earned", HourFacts.Short(sum.session), 18), this.Pair(box, 98, "Lasts", RegExReplace(Countdown.Text(sum.lasted), " \d+s$"), 18)
		this.States(box, 138, sum.spentAll)
		for one in sum.long
			low := Min(low, one[2]), high := Max(high, one[2])
		high := Max(high, low + 1000), plot := this.Plot(box.x + 84, box.y + 252, box.w - 116, box.h - 288, sum.to - 43200, sum.to, low, high, false)
		this.Numbers(box.x + 6, box.y + 252, box.h - 288, low, high), this.Curve(plot, sum.long, HourReport.honeyColor)
		Loop 5
			this.Write(FormatTime(DateAdd(A_Now, -12 + 3 * (A_Index - 1), "Hours"), "HH:mm"), box.x + 84 + (box.w - 116) * (A_Index - 1) / 4 - 30, box.y + box.h - 32, 60, 13, , "middle")
	}
	Last(name) {
		list := this.facts.buffs.Get(name, []), found := 0
		for one in list
			if (one[1] >= this.sum.from && one[2] > 0)
				found := one[2]
		return found
	}
	Present(box) {
		for at, one in HourReport.now
			this.Write(one[2], box.x + 14, box.y + 38 + (at - 1) * 24, 200, 15), this.Write("x" this.Last(one[1]), box.x + 200, box.y + 38 + (at - 1) * 24, box.w - 214, 15, HourReport.white, "end", true)
		for at, one in HourReport.nectars {
			x := box.x + 14 + (at - 1) * 76, y := box.y + 176, value := Min(100, this.Last(one[1])), coming := 0
			for planter in this.about.planters
				if (planter.nectar = one[1])
					coming += planter.gives
			coming := Max(0, Min(100 - value, coming))
			this.p.Oval(HourReport.back, x, y, 70, 70), this.p.Bow(HourReport.edge, 8, x + 5, y + 5, 60, 60, 0, 360)
			if coming
				this.p.Bow((one[2] & 0xFFFFFF) | 0x70000000, 8, x + 5, y + 5, 60, 60, -90 + value * 3.6, coming * 3.6)
			if value
				this.p.Bow(one[2], 8, x + 5, y + 5, 60, 60, -90, value * 3.6)
			this.Write(Round(value) "%", x, y + 24, 70, 14, HourReport.white, "middle", true), this.Write(StrTitle(SubStr(one[1], 1, 3)) (coming ? " +" Round(coming) : ""), x - 4, y + 78, 78, 14, one[2], "middle")
		}
	}
	Planters(box) {
		if !this.about.planters.Length
			return this.Write("none", box.x, box.y + 60, box.w, 16, , "middle")
		wide := (box.w - 20) / 3
		for at, one in this.about.planters
			x := box.x + 10 + (at - 1) * wide, this.Write(one.name, x, box.y + 40, wide, 15, HourReport.white, "middle", true), this.Write(one.field, x, box.y + 64, wide, 14, , "middle"), this.Write(Countdown.Text(one.left), x, box.y + 88, wide, 14, HourReport.honeyColor, "middle")
	}
	Counts(box) {
		for at, name in HourFacts.counted {
			x := box.x + 14 + Mod(at - 1, 2) * 196, y := box.y + 40 + (at - 1) // 2 * 32, more := this.sum.more[at]
			this.Write(name, x, y, 120, 15), this.Write(this.facts.counts[at] (more ? " (+" more ")" : ""), x + 80, y, 100, 15, HourReport.white, "end", true)
		}
	}
	Lines(box) {
		for at, text in this.about.lines
			this.Write(text, box.x + 14, box.y + 10 + (at - 1) * 28, box.w - 28, 15, (at = 1) ? HourReport.white : HourReport.soft, "middle", at = 1)
	}
}
