class Sprinklers {
	static sizes := Map("sunflower", [5.625, 9], "dandelion", [11.25, 4.5], "mushroom", [5.625, 7.875], "blue flower", [12.375, 3.375], "clover", [9, 6.75]
		, "spider", [9, 9], "strawberry", [6.75, 9], "bamboo", [13.5, 5.625], "pineapple", [7.875, 13.5], "stump", [6.75, 6.75], "cactus", [6.75, 11.25]
		, "pumpkin", [6.75, 11.25], "pine tree", [11.25, 7.875], "rose", [11.25, 6.75], "mountain top", [10.125, 6.75], "pepper", [6.75, 10.125], "coconut", [6.75, 10.125])
	static others := Map("Silver", [[1, 0]], "Golden", [[1, 0], [1, 1]], "Diamond", [[1, 0], [1, 1], [0, 1]])
	static Place(field, place, distance) {
		if (SprinklerType = "None")
			return
		half := this.sizes[StrLower(field)]
		ahead := InStr(place, "Upper") ? 1 : InStr(place, "Lower") ? -1 : 0, side := InStr(place, "Right") ? 1 : InStr(place, "Left") ? -1 : 0
		this.Step(ahead * half[1] * distance / 10, 0), this.Step(0, side * half[2] * distance / 10)
		if (!ahead && !side)
			Sleep 1000
		if !this.others.Has(SprinklerType) {
			Send "{" SC_1 "}"
			return
		}
		inward := (ahead = 1) ? -4.5 : 4.5, across := (side = -1) ? 4.5 : -4.5, at := [0, 0]
		this.InJump(1)
		for spot in this.others[SprinklerType] {
			this.Step((spot[1] - at[1]) * inward, (spot[2] - at[2]) * across), at := spot
			if (dm_NightInterrupt() || youDied)
				return
			Sleep 500
			this.InJump()
		}
		this.Step(-at[1] * inward, -at[2] * across)
	}
	static Step(ahead, right) {
		if (!ahead && !right)
			return
		fore := (ahead > 0) ? FwdKey : BackKey, side := (right > 0) ? RightKey : LeftKey
		code := !right ? dm_Walk(Abs(ahead), fore) : !ahead ? dm_Walk(Abs(right), side) : dm_Walk(Sqrt(ahead ** 2 + right ** 2), fore, side)
		dm_WalkAll(code, 15)
	}
	static InJump(first := 0) {
		static wait := 200
		if first
			wait := 200
		Loop 3 {
			Send "{" SC_Space " down}"
			Sleep wait
			Send "{" SC_1 "}{" SC_Space " up}"
			Sleep 500
			dm_GamePlace()
			x := windowX + windowWidth - 356, y := windowY + windowHeight - 326, view := dm_Picture(x, y, 340, 300)
			change := view.Find(bitmaps["standing"], x, y, 340, 300, 20) ? -50 : view.Find(bitmaps["thisclose"], x, y, 340, 300, 20) ? 50 : 0
			Sleep 600 - wait
			if !change
				return 1
			wait := Max(100, Min(500, wait + change))
		}
		return 0
	}
	static Nearest(&x := 0, &y := 0) {
		dm_GamePlace(), top := dm_GameTop() + 75
		if (windowWidth < 100 || windowHeight - top < 100)
			return 0
		view := dm_Picture(windowX, windowY + top, windowWidth, windowHeight - top)
		for share in [0.09, 0.2, 0.36, 0.6, 1] {
			w := Round(windowWidth * share), h := Round((windowHeight - top) * share)
			left := windowX + (windowWidth - w) // 2, up := windowY + top + (windowHeight - top - h) // 2
			for name in sprinklerImages
				if view.Find(bitmaps[name], left, up, w, h, 50, 1, &x, &y) {
					x -= windowX, y -= windowY
					return 1
				}
		}
		return 0
	}
	static Return() {
		held := Map(), lost := 0, end := A_TickCount + 6000
		if !this.Nearest(&x, &y)
			return
		if !DisableToolUse
			Click "Down"
		while (A_TickCount < end) {
			aside := x / windowWidth - 0.5, below := y / windowHeight - 0.5, near := 0.032
			this.Hold(held, LeftKey, aside < -near), this.Hold(held, RightKey, aside > near)
			this.Hold(held, FwdKey, below < -near), this.Hold(held, BackKey, below > near)
			if !held.Count
				break
			Sleep 20
			if this.Nearest(&x, &y) {
				lost := 0
				continue
			}
			lost := lost || A_TickCount
			for key in [LeftKey, RightKey, FwdKey, BackKey]
				this.Hold(held, key, 0)
			while (A_TickCount - lost < 700 && !(there := this.Nearest(&x, &y)))
				Sleep 20
			if !there
				break
		}
		for key in [LeftKey, RightKey, FwdKey, BackKey]
			this.Hold(held, key, 0)
		Click "Up"
	}
	static Hold(held, key, down) {
		if (down && !held.Has(key))
			dm_SendInput("{" key " down}"), held[key] := 1
		else if (!down && held.Has(key))
			dm_SendInput("{" key " up}"), held.Delete(key)
	}
}
