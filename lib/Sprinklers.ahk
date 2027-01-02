class Sprinklers {
	static missed := 0, square := [], refused := 0 ; refused: how many of the spots the game called outside a field, however high it jumped
	static sizes := Map("sunflower", [5.625, 9], "dandelion", [11.25, 4.5], "mushroom", [5.625, 7.875], "blue flower", [12.375, 3.375], "clover", [9, 6.75]
		, "spider", [9, 9], "strawberry", [6.75, 9], "bamboo", [13.5, 5.625], "pineapple", [7.875, 13.5], "stump", [6.75, 6.75], "cactus", [6.75, 11.25]
		, "pumpkin", [6.75, 11.25], "pine tree", [11.25, 7.875], "rose", [11.25, 6.75], "mountain top", [10.125, 6.75], "pepper", [6.75, 10.125], "coconut", [6.75, 10.125])
	static others := Map("Silver", [[1, 0]], "Golden", [[1, 0], [1, 1]], "Diamond", [[1, 0], [1, 1], [0, 1]])
	static Place(field, place, distance) {
		this.missed := this.refused := 0, this.square := []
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
		inward := (ahead = 1) ? -4.5 : 4.5, across := (side = -1) ? 4.5 : -4.5, at := [0, 0], this.square := [[0, 0]]
		this.InJump(1)
		for spot in this.others[SprinklerType] {
			this.Step((spot[1] - at[1]) * inward, (spot[2] - at[2]) * across), at := spot, this.square.Push([spot[1] * inward, spot[2] * across])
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
		this.refused += (change < 0)
		return 0
	}
	static Nearest(&x := 0, &y := 0) {
		dm_GamePlace(), top := dm_GameTop() + 75
		if (windowWidth < 100 || windowHeight - top < 100)
			return 0
		view := dm_Picture(windowX, windowY + top, windowWidth, windowHeight - top)
		for look in [["saturator", 50, 5, 6], ["saturatorPale", 35, 9, 13]]
			for share in [0.09, 0.2, 0.36, 0.6, 1] {
				w := Round(windowWidth * share), h := Round((windowHeight - top) * share)
				if view.Find(bitmaps[look[1]], windowX + (windowWidth - w) // 2, windowY + top + (windowHeight - top - h) // 2, w, h, look[2], 1, &x, &y) {
					x += look[3] - windowX, y += look[4] - windowY
					return 1
				}
			}
		return 0
	}
	static Off(x, y) {
		down := 0.4014 + ATan((y / windowHeight - 0.5) / 0.714), far := 5.26 / Tan(Max(0.05, down))
		return Sqrt((far - 12.4) ** 2 + ((x - windowWidth / 2) / (0.714 * windowHeight) * (5.26 * Sin(0.4014) + far * Cos(0.4014))) ** 2)
	}
	static Seen(ms, &x, &y) {
		end := A_TickCount + ms
		while !(there := this.Nearest(&x, &y) && this.Off(x, y) < 20) && A_TickCount < end
			Sleep 30
		return there
	}
	static Search(&turned, &x, &y) {
		if this.Seen(400, &x, &y)
			return 1
		if (this.missed >= 2 || youDied)
			return 0
		for turn in [4, 2, 4] {
			this.Turn(turn), turned := Mod(turned + turn, 8)
			Sleep 100
			if this.Seen(200, &x, &y)
				return 1
		}
		return 0
	}
	; turns the camera and looks whether it did: a turn the game doesn't take leaves every later way, also the one home, in a wrong direction
	static Turn(steps) {
		static view := 0
		view := view || WalkView(), key := steps > 0 ? RotRight : RotLeft
		Loop Abs(steps) {
			step := A_Index
			Loop 2 {
				view.Take(), DllCall("RtlMoveMemory", "Ptr", view.first, "Ptr", view.now, "UPtr", view.now.Size)
				dm_SendInput("{" key " down}")
				Sleep 50
				dm_SendInput("{" key " up}"), most := looks := 0, began := A_TickCount
				while (looks < 3 && A_TickCount - began < 4000) { ; the game can stand still for seconds: it takes the keys when it goes on
					Sleep looks ? 150 : 60
					view.Take(), most := Max(most, view.Compare(view.first)), looks += most > 2
					if (most >= 35)
						continue 3
				}
				dm_AppendFile("settings\walk_log.txt", FormatTime(, "HH:mm:ss") " turn " step " of " steps (dm_GameInFront() ? "" : ", the game isn't in front") ": the picture changed " most "%`n")
				if !looks
					return dm_SendInput("{" key " " Abs(steps) - step "}")
			}
		}
	}
	static Posts(view) {
		static looks := [[0x328F87, 34], [0x1D6B5C, 22]], small := 0
		size := view.height / 1017, w := Max(3, Round(9 * size)), h := Max(8, Round(24 * size)), high := Round(48 * size), found := [], spots := []
		if (!small || small[1].width != w || small[1].height != h) {
			small := []
			for look in looks {
				small.Push({width: w, height: h, dots: dots := Buffer(w * h * 4), pixels: dots.Ptr})
				Loop w * h
					NumPut("UInt", 0xFF000000 | look[1], dots, (A_Index - 1) * 4)
			}
		}
		for at, look in looks
			Loop 11 {
				up := Round(330 * size) + (A_Index - 1) * high, left := 0
				while FindPicture(view, small[at], &x, , {near: look[2], order: "left top", area: [left, up, view.width, up + high + h]}) {
					FindPicture(view, small[at], &x, &y, {near: look[2], area: [x, up, x + 3 * w, up + high + h]}), left := x + 3 * w
					for one in found
						if (Abs(one[1] - x) < 24 * size && Abs(one[2] - y) < 80 * size)
							continue 2
					found.Push([x, y])
					if (found.Length > 10)
						return []
				}
			}
		for one in found
			down := 0.4014 + ATan((one[2] / view.height - 0.5) / 0.714), far := 5.69 / Tan(Max(0.05, down))
				, spots.Push([(one[1] + w / 2 - view.width / 2) / (0.714 * view.height) * (far * Cos(0.4014) + 5.69 * Sin(0.4014)), far - 12.4])
		return spots
	}
	static Fit(spots, square, turn, &right, &ahead) {
		most := 1, least := 20, corners := []
		for one in square
			corners.Push([one[2] * Cos(turn) - one[1] * Sin(turn), one[1] * Cos(turn) + one[2] * Sin(turn)])
		for spot in spots
			for corner in corners {
				x := spot[1] - corner[1], y := spot[2] - corner[2], away := Sqrt(x * x + y * y), fits := 0
				for other in corners
					for one in spots
						if ((one[1] - x - other[1]) ** 2 + (one[2] - y - other[2]) ** 2 < 0.81) {
							fits++
							break
						}
				if (away < (fits > 2 ? 20 : 15) && (fits > most || fits > 1 && fits = most && away < least))
					most := fits, least := away, right := x, ahead := y
			}
		return most > 1
	}
	static Post(ms, turned, &right, &ahead, far := 10) {
		static view := 0
		turn := ((FieldRotateDirection = "None" ? 0 : FieldRotateTimes * (FieldRotateDirection = "Left" ? -1 : 1)) + turned) * 0.785398, end := A_TickCount + ms
		Loop {
			dm_GamePlace()
			if (windowWidth < 300 || windowHeight < 200)
				return 0
			if (!view || view.width != windowWidth || view.height != windowHeight)
				view := Shot(windowWidth, windowHeight)
			; bees and trees can look like posts: none lies far off or beside the field
			if (this.Fit(this.Posts(view.Take(windowX, windowY)), this.square, turn, &right, &ahead) && Sqrt(right ** 2 + ahead ** 2) <= far && !GroundLook.Beyond(view, right, ahead))
				return 1
			Sleep 50
		} until A_TickCount > end
		return 0
	}
	static ReturnToPosts(least) {
		if (this.square.Length < 4)
			return 0
		turned := 0, there := this.Post(500, 0, &right, &ahead)
		if (!there && this.missed < 2)
			for turn in [4, 2, 4] {
				this.Turn(turn), turned := Mod(turned + turn, 8)
				Sleep 100
				if (youDied || (there := this.Post(200, turned, &right, &ahead)))
					break
			}
		this.missed := there ? 0 : this.missed + 1
		Loop 3 {
			if (!there || youDied || Sqrt(right ** 2 + ahead ** 2) <= (A_Index = 1 ? Max(1.5, least) : 1.5))
				break
			way := (Abs(ahead) < 0.4) ? "" : dm_Walk(Round(Abs(ahead), 2), ahead > 0 ? FwdKey : BackKey) "`n"
			this.Go(way ((Abs(right) < 0.4) ? "" : dm_Walk(Round(Abs(right), 2), right > 0 ? RightKey : LeftKey)))
			there := this.Post(400, turned, &right, &ahead, 5)
		}
		if turned
			this.Turn(turned > 4 ? 8 - turned : -turned)
	}
	static Go(way) => dm_WalkAll(way, 15)
	static Return(least := 0) {
		if (SprinklerType = "Diamond")
			return this.ReturnToPosts(least)
		held := Map(), turned := 0
		there := this.Search(&turned, &x, &y), this.missed := there ? 0 : this.missed + 1
		if (there && ((away := this.Off(x, y)) > least || turned || !least)) {
			end := A_TickCount + 2500 + 250 * away
			if !DisableToolUse
				Click "Down"
			while (A_TickCount < end && !youDied) {
				aside := x / windowWidth - 0.5, below := y / windowHeight - 0.5, near := 0.025
				this.Hold(held, LeftKey, aside < -near), this.Hold(held, RightKey, aside > near)
				this.Hold(held, FwdKey, below < -near), this.Hold(held, BackKey, below > near)
				if !held.Count
					break
				Sleep 25
				if (Abs(aside) < 0.08 && Abs(below) < 0.08) {
					this.Free(held)
					Sleep 50
				}
				if this.Nearest(&x, &y)
					continue
				this.Free(held)
				if !(this.Seen(300, &x, &y) || (!turned && this.Search(&turned, &x, &y)))
					break
			}
			this.Free(held)
			Click "Up"
		}
		if turned
			this.Turn(turned > 4 ? 8 - turned : -turned)
		return there
	}
	static Free(held) {
		for key in [LeftKey, RightKey, FwdKey, BackKey]
			this.Hold(held, key, 0)
	}
	static Hold(held, key, down) {
		if (down && !held.Has(key))
			dm_SendInput("{" key " down}"), held[key] := 1
		else if (!down && held.Has(key))
			dm_SendInput("{" key " up}"), held.Delete(key)
	}
}
