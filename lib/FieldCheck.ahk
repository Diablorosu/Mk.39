dm_OutsideField() {
	global SprinklerType, SC_1
	if (SprinklerType = "None")
		return 0
	; the game's message about it can be gone by now
	if (Sprinklers.refused > 1 && Sprinklers.refused = Sprinklers.square.Length)
		return 1
	Loop 4 {
		if (outside := dm_imgSearch("standing.png", 30, "lowright")[1] = 0)
			break
		Sleep 250
	}
	if (!outside || SprinklerType = "Supreme" || SprinklerType = "Basic")
		return outside
	Sleep 7000
	dm_SendInput "{" SC_1 "}"
	Sleep 700
	return dm_imgSearch("standing.png", 30, "lowright")[1] = 0
}
; sets a sprinkler and reads what the game says to that: 1 when it says this is no field
dm_NoField() {
	if (SprinklerType = "None")
		return 0
	Loop 2 {
		dm_SendInput "{" SC_1 "}"
		Loop 4 {
			Sleep 250
			if (dm_imgSearch("standing.png", 30, "lowright")[1] = 0)
				return 1
		}
	}
	return 0
}
dm_FieldAgain(field, loc, dist) {
	dm_setStatus("Failed", "Not in " field ", going there again")
	dm_Reset()
	dm_setStatus("Traveling", field)
	dm_gotoField(field)
	dm_setSprinkler(field, loc, dist)
	if !dm_OutsideField()
		return 1
	dm_setStatus("Failed", "Not in " field " after two tries")
	return 0
}
; 1: it is in the field, 2: it was beside it and walked back, 0: it didn't get back
dm_BackToField(empty := 0) {
	if !Ground.Outside()
		return 1
	dm_setStatus("Detected", "Beside " FieldName ", walking back"), dm_KeepPicture("left " FieldName), began := A_TickCount
	; the yellow hives look like flowers too: with nothing new in the bag the game itself has to say that this is a field
	if (!Ground.Back() || empty && dm_NoField())
		return 0
	dm_setStatus("Gathering", "Back in " FieldName " after " Round((A_TickCount - began) / 1000) " s"), Sprinklers.missed := 0
	return 2
}
; after a round without a sign of its sprinkler
dm_StepInward() {
	if Ground.Inward(&right, &ahead)
		Ground.Go(Ground.Way(right, ahead))
}
; looks at the ground around the character: flowers are field, plain ground is not, bees and balloons in front of it say nothing
class Ground extends GroundLook {
	static behind := -99, places := [], width := 0, height := 0, shot := 0
	; the places to look at, in tiles to the right and ahead: every tile near the character, every second one further off
	static Lay(w, h) {
		this.width := w, this.height := h, this.places := [], this.near := 0, f := 0.714 * h
		Loop 27 {
			ahead := A_Index - 7, down := ATan(6.41 / (ahead + 12.4)), far := 6.41 / Sin(down) * Cos(down - 0.401426), y := h / 2 + f * Tan(down - 0.401426), size := f / far
			Loop 33 {
				right := A_Index - 17, x := w / 2 + right * size, away := Sqrt(right * right + ahead * ahead)
				if (x < size || x > w - size || y < 0.12 * h || y > 0.88 * h || away > 6 && (Mod(right, 2) || Mod(ahead, 2)))
					continue
				weight := away > 6 ? 0 : 1 / (1 + away * away / 9), this.near += weight
				this.places.Push({right: right, ahead: ahead, x: x, y: y, size: size, weight: weight, field: 0, bare: 0})
			}
		}
	}
	; adds up some looks, as bees fly on and show what is under them
	static Look(times := 1, view := 0) {
		if !view {
			dm_GamePlace()
			if (windowWidth < 300 || windowHeight < 200)
				return 0
			if (!this.shot || this.shot.width != windowWidth || this.shot.height != windowHeight)
				this.shot := Shot(windowWidth, windowHeight)
		}
		from := view || this.shot
		if (this.width != from.width || this.height != from.height)
			this.Lay(from.width, from.height)
		for place in this.places
			place.field := place.bare := 0
		Loop times {
			if !view {
				if (A_Index > 1)
					Sleep 200
				from.Take(windowX, windowY)
			}
			for place in this.places
				(kind := this.Kind(from, place)) = 1 ? place.field++ : kind ? place.bare++ : 0
		}
		return 1
	}
	static Share(&field, &bare, times) {
		field := bare := 0
		for place in this.places
			if (place.field * 2 > times)
				field += place.weight
			else if (place.bare >= Min(2, times))
				bare += place.weight
		field /= this.near, bare /= this.near
	}
	; one look while it walks: a round without a path takes 45 seconds, too long to wait for its end. Two in a row have to say so
	static Leaving() {
		static at := 0, before := 0
		if (A_TickCount - at < (before ? 700 : 2500))
			return 0
		at := A_TickCount
		if !this.Look(1)
			return before := 0
		this.Share(&field, &bare, 1), now := bare > 0.2 && bare > field * 1.2
		return (now && before) ? !(before := 0) : (before := now, 0)
	}
	; near the edge while its sprinkler can't be seen: 3 tiles away from the plain ground, before small mistakes add up
	static Inward(&right, &ahead) {
		right := ahead := 0
		if (!this.Look(1) || (this.Share(&field, &bare, 1), bare < 0.08) || !this.Look(3))
			return 0
		return this.Away(3, &right, &ahead)
	}
	static Away(times, &right, &ahead) {
		this.Share(&field, &bare, times), right := ahead := 0
		if (bare < 0.12)
			return 0
		for place in this.places
			if (place.weight && place.field * 2 <= times && place.bare >= Min(2, times))
				right -= place.right * place.weight, ahead -= place.ahead * place.weight
		long := Sqrt(right * right + ahead * ahead)
		if (long < 1)
			return 0
		right *= 3 / long, ahead *= 3 / long
		return 1
	}
	; is the character beside the field? One quick look, and more only when that one shows plain ground
	static Outside(view := 0) {
		if (!this.Look(1, view) || (this.Share(&field, &bare, 1), bare < 0.04 || bare < field * 0.3))
			return 0
		if !this.Look(5, view)
			return 0
		this.Share(&field, &bare, 5)
		return bare > 0.2 && bare > field * 1.2
	}
	; where the field lies: the middle of its largest near piece, as a bee or a sign can look like a flower too
	static Target(times, &right, &ahead) {
		solid := [], best := 0, there := Map()
		for place in this.places
			if (place.field * 2 > times && place.ahead >= this.behind)
				there[place.right "," place.ahead] := 1
		for place in this.places {
			if !there.Has(place.right "," place.ahead)
				continue
			step := (place.weight && Abs(place.right) < 5 && Abs(place.ahead) < 5) ? 1 : 2, around := 0
			for way in [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, 1], [1, -1], [-1, -1]]
				around += there.Has((place.right // step + way[1]) * step "," (place.ahead // step + way[2]) * step)
			if (around >= 4)
				solid.Push({x: place.right, y: place.ahead, tiles: place.weight ? 1 : 4})
		}
		for middle in solid {
			x := y := sum := 0
			for place in solid
				if ((place.x - middle.x) ** 2 + (place.y - middle.y) ** 2 < 37)
					x += place.x * place.tiles, y += place.y * place.tiles, sum += place.tiles
			worth := sum - 2 * Sqrt(middle.x ** 2 + middle.y ** 2)
			if (sum >= 8 && (!best || worth > most))
				best := 1, most := worth, right := x / sum, ahead := y / sum
		}
		return best
	}
	; the way there: the longer part first, with a jump just before the edge, as fields lie higher
	static Way(right, ahead) {
		legs := (Abs(right) > Abs(ahead)) ? [[right, 0], [0, ahead]] : [[0, ahead], [right, 0]], x := y := 0, way := "", jumped := 0
		for leg in legs {
			long := Abs(leg[1] + leg[2])
			if (long < 0.5)
				continue
			key := leg[1] > 0 ? RightKey : leg[1] < 0 ? LeftKey : leg[2] > 0 ? FwdKey : BackKey, jump := -1
			if !jumped
				Loop Ceil(long) {
					part := Min(1, A_Index / long)
					if this.FieldAt(x + leg[1] * part, y + leg[2] * part) {
						jump := Max(0, Min(A_Index, long) - 2), jumped := 1
						break
					}
				}
			way .= 'Send "{' key ' down}"`n' (jump > 0 ? 'Walk(' Round(jump, 2) ')`n' : '') (jump >= 0 ? 'Send "{' SC_Space '}"`n' : '') 'Walk(' Round(long - Max(0, jump), 2) ')`nSend "{' key ' up}"`n'
			x += leg[1], y += leg[2]
		}
		return way
	}
	static FieldAt(x, y) {
		for place in this.places
			if (place.field && Abs(place.right - x) <= 1 && Abs(place.ahead - y) <= 1)
				return 1
		return 0
	}
	static Go(way) => dm_WalkAll(way, 15)
	static Turn(steps) => Sprinklers.Turn(steps)
	; walks back into the field; 0 when that fails
	static Back() {
		; off the edge of Mountain Top the next flowers in sight are another field's, far below: only what lies right beside it counts there
		high := FieldName = "Mountain Top", turned := looks := 0, back := 0, began := A_TickCount
		while (A_Index <= 10 && A_TickCount - began < (high ? 6000 : 45000) && !youDied) {
			if !this.Look(3)
				break
			; Pumpkin Patch lies close behind Pine Tree Forest
			this.behind := (FieldName = "Pine Tree" && FieldRotateDirection = "Left" && FieldRotateTimes = 2 && !turned) ? -3 : -99
			if !this.Target(3, &right, &ahead) {
				if (++looks > (high ? 0 : 3))
					break
				this.Turn(2), turned := Mod(turned + 2, 8)
				Sleep 300
				continue
			}
			if (high && right ** 2 + ahead ** 2 > 100)
				break
			this.Go(this.Way(right, ahead))
			Sleep 300
			if (back := !this.Outside())
				break
		}
		if turned
			this.Turn(turned > 4 ? 8 - turned : -turned)
		return back
	}
}
