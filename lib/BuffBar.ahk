#Include "%A_LineFile%\..\Picture.ahk"
class BuffBar {
	static size := 38, down := 34, folder := "dm_image_assets\own\buffs"
	static drawings := 0
	static fading := "|comforting|refreshing|satisfying|motivating|invigorating|bloat|"
	static Load() {
		all := Map()
		Loop Files this.folder "\*.png" {
			made := Picture.Load(A_LoopFileFullPath), one := {ink: [], around: [], tone: 0}
			Loop 24 {
				y := A_Index - 1
				Loop this.size {
					color := made.Color(x := A_Index - 1, y), solid := color >> 24
					if (solid > 200)
						one.ink.Push([x, y, color >> 16 & 255, color >> 8 & 255, color & 255]), one.tone += ((color >> 16 & 255) + (color >> 8 & 255) + (color & 255)) / 3
					else if (solid > 60)
						one.around.Push([x, y])
				}
			}
			if one.ink.Length
				one.tone /= one.ink.Length, all[SubStr(A_LoopFileName, 1, -4)] := one
		}
		all["guiding"] := all["inspire"]
		return all
	}
	static Read(shot, top) {
		if !this.drawings
			this.drawings := this.Load()
		seen := Map(), y := top + this.down
		Loop Min(shot.width // this.size, 30) {
			x := (A_Index - 1) * this.size
			if ((name := this.At(shot, x, y)) != "" && !seen.Has(name))
				seen[name] := InStr(this.fading, "|" name "|") ? this.Left(shot, x, y, this.drawings[name]) : this.Number(shot, x, y)
		}
		return seen
	}
	static At(shot, left, top) {
		best := "", most := 0.8
		for name, one in this.drawings
			if ((share := this.Share(shot, left, top, one, most)) > most)
				if (!one.around.Length || (this.Around(shot, left, top, one) < 0.25 && this.Bright(shot.Color(left + 4, top + 36)) > 140))
					best := name, most := share
		if (best = "guiding" || best = "inspire") ; the same white star: Inspire on strong yellow, Guiding Star on pale yellow
			color := shot.Color(left + 4, top + 36), blue := color & 255, best := ((color >> 16 & 255) > 220 && (color >> 8 & 255) > 200 && blue > 100 && blue < 190) ? "guiding" : "inspire"
		return best
	}
	static Share(shot, left, top, one, least) {
		wrong := 0, allowed := one.ink.Length * (1 - least)
		for dot in one.ink {
			color := shot.Color(left + dot[1], top + dot[2])
			if (Abs((color >> 16 & 255) - dot[3]) > 35 || Abs((color >> 8 & 255) - dot[4]) > 35 || Abs((color & 255) - dot[5]) > 35)
				if (++wrong > allowed)
					return 0
		}
		return 1 - wrong / one.ink.Length
	}
	static Around(shot, left, top, one) {
		same := 0
		for dot in one.around
			same += (Abs(this.Bright(shot.Color(left + dot[1], top + dot[2])) - one.tone) < 20)
		return same / one.around.Length
	}
	static Bright(color) => ((color >> 16 & 255) + (color >> 8 & 255) + (color & 255)) // 3
	static Left(shot, left, top, one) {
		best := 0, most := 9, before := 0
		Loop this.size {
			y := A_Index - 1, row := [0, 0, 0]
			for x in [1, 2, 35, 36]
				color := shot.Color(left + x, top + y), row[1] += (color >> 16 & 255) / 4, row[2] += (color >> 8 & 255) / 4, row[3] += (color & 255) / 4
			if (before && (step := Abs(row[1] - before[1]) + Abs(row[2] - before[2]) + Abs(row[3] - before[3])) > most)
				best := y, most := step
			before := row
		}
		return Round((this.size - best) * 100 / this.size)
	}
	static digits := Map(
		2, "..#####.../.##.oo.##./#.oooooo##/.oo.##.o.#/##.#.##o.#/....##.o.#/...##.oo#./.##.oo.##./.#.oo.##../##oo##..../#.o#######/#ooooooo.#/#oooooooo#/##########",
		3, "..#####.../.#..o..#../..ooooo.#./...###oo#./######.o#./.....oo.#./.....oo.#./....##.o../.....##o.#/#.##.##o.#/.o.###.o#./#.ooooo.#./##..o..#../..#####...",
		4, ".....####./....#.o.#./...##oo.#./..##.oo.#./..#.o.o.#./##.o.#o.#./#.o.##o.#./#oo###o.##/.o....oo.#/.oooooooo#/######o.##/.....#o.#./.....#o.#./.....####.",
		5, "#########./#ooooooo#./#oo.....#./#o.######./#o..o..#../#oooooo.#./#..###.o#./####.##o.#/.....##o.#/....##.o#./#####.o.#./#ooooo.##./#..o..##.o/######..oo",
		6, "........../..##..#.##/..#.o.####/.#.o.#####/##oo######/#.o#######/#oo.o..###/#oooooo.##/.o.###.o.#/.o#####o.#/#o.###.o.#/#.ooooo.##/##..o..###/##########",
		7, "#########./.ooooooo../......oo.#/######oo#./....#.o.#./....#oo#../...#.o.#../...#.o#.../...#o.#.../...#o.#.../o.#.o##.../..#.o#..../..#.o#..../..####....",
		8, "..#####.../.#..o..#../#.ooooo.#./#oo###oo#./#oo###oo#./#.ooooo.#./#.ooooo.#./#o.###.o#./.o.#.##o.#/.o.#.##o.#/#oo###.o#./#.ooooo.#./.#..o..#../..#####...",
		9, "##########/##..o..###/#.ooooo.##/#o.###.o##/.o#####o.#/#o.###.o.#/#.oo.ooo.#/##..o.oo##/######o.##/#####.o###/####.o.###/###.o.####/####.#####/##########",
		10, "..#######./.##..o..##/##.ooooo.#/#.o.###oo#/#.o##.#.o./#oo#..##o./#oo#..##o./#oo#..##o./#oo#..##o./#.o##.#.o./#.o.###oo#/.#.ooooo.#/.##..o..##/..######..")
	static Number(shot, left, top) {
		if !(ones := this.Digit(shot, left, top, 0))
			return (tens := this.Digit(shot, left, top, 6)) ? Mod(tens, 10) * 10 + 1 : 1
		tens := this.Digit(shot, left, top, 11) || this.Digit(shot, left, top, 9)
		return tens ? tens * 10 + Mod(ones, 10) : ones
	}
	static Digit(shot, left, top, shift) {
		static signs := 0
		if !signs {
			signs := Map()
			for number, text in this.digits {
				signs[number] := list := []
				for y, line in StrSplit(text, "/")
					Loop Parse line
						if (A_LoopField != ".")
							list.Push([25 + A_Index, 21 + y, A_LoopField = "o"])
			}
		}
		best := 0.81, found := 0
		for number, list in signs {
			for place in [[0, 0], [1, 0], [0, 2], [2, 2]] {
				fits := 0, side := place[1], low := place[2]
				for dot in list
					if (dot[1] - shift + side < this.size)
						light := this.Bright(shot.Color(left + dot[1] - shift + side, top + dot[2] + low)), fits += dot[3] ? light >= 200 : light <= 130
					else
						fits += 0.5
				if (fits / list.Length > best)
					best := fits / list.Length, found := number
			}
		}
		return found
	}
}
