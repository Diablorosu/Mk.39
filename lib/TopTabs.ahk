#Include "%A_LineFile%\..\Shot.ahk"
class TopTabs {
	static order := ["itemmenu", "questlog", "beemenu", "badgelist", "settingsmenu", "shopmenu"], open := ""
	static Show(name) {
		if (this.open && this.open != name)
			this.Press(this.open, false)
		if this.Press(name, true)
			this.open := name
		return this.open = name
	}
	static Close() {
		if this.open {
			this.Press(this.open, false), this.open := ""
			return
		}
		if (left := this.Seen()).Length
			Sleep 100
		for name in left
			this.Press(name, false)
	}
	static Press(name, wanted) {
		Loop 11 {
			if (this.Seen(name).Length > 0) = wanted
				return 1
			if (A_Index = 11)
				return 0
			for i, one in this.order
				if (one = name)
					dm_SendEvent "{Click " windowX + 55 * i - 25 " " windowY + this.down + 120 " 0}"
			Click
			dm_SendEvent "{Click " windowX + 350 " " windowY + this.down + 100 " 0}"
			Sleep 500
		}
	}
	static dots := Map(
		"itemmenu", "42 12,43 25,19 28,54 26,35 38,26 39,51 31,44 18,52 21,43 35,35 29,27 33,20 41,32 45",
		"questlog", "100 38,67 22,73 51,91 21,76 35,90 47,100 27,67 41,100 50,91 37,67 31,75 43,93 29,73 26",
		"beemenu", "126 37,155 20,154 52,135 20,133 53,143 38,155 33,123 24,123 48,145 22,138 29,152 42,145 52,136 38",
		"badgelist", "183 35,199 18,205 42,186 21,192 44,182 28,192 18,186 41,199 44,184 24,195 17,189 19,185 38,195 43",
		"settingsmenu", "237 35,272 35,252 55,252 16,266 21,238 50,265 48,238 20,262 30,247 24,247 47,264 39,256 47,257 23",
		"shopmenu", "292 46,326 52,311 27,311 53,297 32,318 42,301 52,299 41,303 26,318 50,323 46,290 52,294 37,297 48")
	static Seen(only := "") {
		static strip := 0
		strip := strip || Shot(350, 80), window := dm_Game(), this.down := dm_GameTop(window), dm_GamePlace(window), strip.Take(windowX, windowY + this.down + 72)
		found := []
		for name in this.order {
			white := all := 0
			Loop Parse this.dots[name], "," {
				dot := StrSplit(A_LoopField, " "), color := strip.Color(dot[1], dot[2]), all++
				white += ((color & 0xFF) >= 250 && (color >> 8 & 0xFF) >= 250 && (color >> 16) >= 250)
			}
			if (white * 2 > all)
				found.Push(name)
		}
		if (found.Length > 2)
			return []
		if only {
			for name in found
				if (name = only)
					return [name]
			return []
		}
		return found
	}
}
dm_OpenMenu(name := "", again := 0) {
	if !dm_Game()
		return 0
	dm_GameFront(name = "" && !TopTabs.open)
	if (name = "" || again)
		TopTabs.Close()
	return (name = "" || again) ? 1 : TopTabs.Show(name)
}
