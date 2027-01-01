class Sprouts extends MemoryWishes { ; finds sprouts by the chat and by their beam of light, and gathers in their field
	static Types := [["Supreme", "Supreme Sprout", "glows green"], ["Legendary", "Legendary Sprout", "teal"], ["Epic", "Epic Sprout", "gold"], ["Gummy", "Gummy Sprout", "see-through pink"]
		, ["Rare", "Rare Sprout", "silver"], ["Moon", "Moon Sprout", "glows blue"], ["Common", "Common Sprout", "green"]]
	; left, right, back and front edge, in tiles from the ramp, seen from above (no sprouts in Coconut and Pepper)
	static Fields := Map("Sunflower", [-8.9, 11.6, -56.9, -23.8], "Dandelion", [-62.6, -25.9, -37.9, -19.7], "Mushroom", [-45.2, -12.6, -68, -45.1], "Blue Flower", [-111, -67.5, -68, -51.1]
		, "Clover", [-105.1, -78.9, -50.3, -20.8], "Strawberry", [-17.9, 4.4, -100.5, -74.3], "Spider", [-55.4, -27, -100.5, -75.4], "Bamboo", [-105.1, -65.7, -100.5, -82.5]
		, "Cactus", [-21.1, 12.6, -119.8, -102], "Pumpkin", [-21.1, 12.6, -140.2, -123.1], "Pine Tree", [19.7, 43, -148.7, -116.9], "Rose", [15.6, 47.2, -62.1, -41.8]
		, "Mountain Top", [-83.9, -59.3, -141.1, -112.8], "Pineapple", [-133.4, -110.8, -148.7, -126.1], "Stump", [-172, -146.4, -141.5, -115.9])
	static live := [], known := [], begun := 0, busy := 0, field := "", loot := 0, seen := 0, ended := "", next := 0
	static Order(*) {
		order := [], has := Map()
		for type in this.Types
			has[type[1]] := 1
		for key in StrSplit(SproutOrder, ",")
			if has.Has(key)
				order.Push(key), has.Delete(key)
		for type in this.Types
			if has.Has(type[1])
				order.Push(type[1])
		return order
	}
	static Off(*) {
		off := Map()
		for key in StrSplit(SproutOff, ",")
			off[key] := 1
		return off
	}
	static About(key) {
		for type in this.Types
			if (type[1] = key)
				return type
		return ["", "Special Sprout", ""]
	}
	static Rows() {
		rows := [], off := this.Off()
		for key in this.Order()
			rows.Push({key: key, text: this.About(key)[2], note: this.About(key)[3], on: !off.Has(key), tick: !off.Has(key)})
		return rows
	}
	static Type(line) { ; "A Sprout has appeared...", "An Epic Sprout has appeared...", "X has planted a Rare Sprout...": which one, or 0
		text := dm_Letters(line)
		if (!(text ~= "spr.{1,2}ut") || !RegExMatch(text, "app.?ar|p.ant.?d", &m) || text ~= "festive|sticker|debug|fest.ve|st.cker")
			return 0
		for key, sign in Map("Supreme", "supre", "Legendary", "iegen|endary", "Epic", "epic", "Gummy", "gumm", "Moon", "moon", "Rare", "[rp]a.{1,2}spr")
			if (text ~= sign)
				return {type: key, planted: m[0] ~= "^p"}
		return {type: "Common", planted: m[0] ~= "^p"}
	}
	static Fresh(lines) { ; lines only move up in the chat: one that stands lower than the one known before is new
		new := [], left := this.known.Clone()
		Loop lines.Length {
			one := lines[lines.Length + 1 - A_Index], best := 0
			for at, old in left
				if (old.type = one.type && old.planted = one.planted && old.y >= one.y - 8 && (!best || old.y < left[best].y))
					best := at
			if best
				left[best].y := one.y, left[best].seen := nowUnix(), left.RemoveAt(best)
			else
				one.at := one.seen := nowUnix(), new.InsertAt(1, one)
		}
		Loop (spot := new.Length) { ; the same line read as "A Sprout" once and with its type another time: the type counts
			one := new[spot--]
			for at, old in left
				if ((old.type = "Common") != (one.type = "Common") && old.planted = one.planted && old.y >= one.y - 8 && nowUnix() - old.seen <= 300) {
					left.RemoveAt(at)
					if (one.type = "Common" || old.HasOwnProp("done"))
						old.type := (one.type = "Common") ? old.type : one.type, old.y := one.y, old.seen := nowUnix(), new.RemoveAt(spot + 1)
					else
						one.at := old.at, Drop(this.known, old), Drop(this.live, old)
					break
				}
		}
		this.known.Push(new*)
		Loop (at := this.known.Length)
			if (nowUnix() - this.known[at--].seen > 600)
				this.known.RemoveAt(at + 1)
		return new
		Drop(list, one) {
			for at, other in list
				if (other = one)
					return list.RemoveAt(at)
		}
	}
	static Read() {
		dm_GamePlace(), p := ViciousBee.Place(), view := dm_Picture(p.x, p.y, p.w, p.h), lines := []
		for line in dm_Ocr.Lines(view.bitmap)
			if (one := this.Type(line.text))
				one.y := line.y, lines.Push(one)
		return this.Fresh(lines)
	}
	static Watch() {
		if (!SproutCheck || !SproutWildCheck || this.busy || A_TickCount < this.next || !dm_Ocr.Ready())
			return
		this.next := A_TickCount + 10000, new := this.Read()
		if this.begun ; what stands there at the start can be old
			for one in new
				this.live.Push(one), dm_setStatus("Detected", this.About(one.type)[2] (this.Off().Has(one.type) ? " - not ticked" : ""))
		this.begun := 1
	}
	static Hurry => this.busy || this.Waiting() ; the balloon can wait, a sprout is gone after five minutes
	static Waiting() { ; the one to go to first. Without anyone it is gone after five minutes
		off := this.Off(), best := 0, rank := Map()
		for at, key in this.Order()
			rank[key] := at
		Loop (at := this.live.Length)
			if (off.Has(this.live[at--].type) || nowUnix() - this.live[at + 1].at > 270)
				this.live.RemoveAt(at + 1)
		for one in this.live
			if (!best || rank[one.type] < rank[best.type])
				best := one
		return (SproutCheck && !this.busy) ? best : 0
	}
	static Tend() {
		static opened := 0
		if (SproutCheck && SproutWildCheck && (!opened || A_TickCount - opened > 60000)) ; closed after every time the game is joined. Not while gathering: a walking key would be typed into it
			dm_OpenChat(), Sleep(700), opened := A_TickCount, this.next := 0
		this.Watch()
		while ((one := this.Waiting()) && !dm_NightInterrupt() && !dm_MondoInterrupt()) {
			for at, other in this.live
				if (other = one) {
					this.live.RemoveAt(at)
					break
				}
			this.Fetch(one)
		}
	}
	static Planted() { ; called after the summoner gave one
		new := []
		Loop 6 {
			if !Mod(A_Index, 3)
				dm_OpenChat()
			Sleep 500
			for one in this.Read()
				if one.planted
					new.Push(one)
			if new.Length
				break
		}
		one := new.Length ? new[new.Length] : {type: "", at: nowUnix()}, name := this.About(one.type)[2], off := this.Off().Has(one.type)
		dm_setStatus("Detected", name (off ? " - not ticked" : ""))
		if !off
			this.Fetch(one, 1)
	}
	static Fetch(one, sure := 0) {
		name := this.About(one.type)[2], this.busy := one.done := 1
		try {
			dm_Reset(0), fields := this.Where(name)
			if (!fields.Length && sure)
				dm_Reset(0, 0), fields := this.Where(name)
			for field in fields {
				if (this.Gather(field) || nowUnix() - one.at > 300)
					break
			}
			if !fields.Length
				dm_setStatus("Not Found", name ": no beam of light in the sky")
		}
		finally
			this.busy := 0, this.field := ""
	}
	static Gather(field) {
		global FieldAt
		this.field := field, this.seen := 0
		Loop 3 { ; again when the bag was full before the sprout
			dm_Reset(0, 0), this.loot := 0, this.ended := "", FieldAt := field, dm_GoGather()
			if (!this.seen || this.loot || this.ended != "")
				break
		}
		dm_setStatus(this.loot ? "Collected" : "Not Found", "Sprout (" field ")")
		return this.seen
	}
	static Here() { ; the beam is near in one of four directions
		found := 0, at := Flight.Places.Get(FieldName, 0) || Flight.OnFoot.Get(FieldName, 0)
		Loop 4 {
			if !found {
				Sleep 150
				look := at ? at[3] * 45 + (A_Index - 1) * 90 : 0
				for beam in this.InView()
					if (beam.far < (at ? 60 : 25) && (!at || this.Gap(FieldName, this.Spot(at[1], at[2], look, beam)*) < 4))
						found := 1
			}
			Send "{" RotRight " 2}"
		}
		if found
			this.seen := nowUnix()
		else
			dm_KeepPicture("no sprout in " FieldName)
		return found
	}
	static InView() {
		dm_GamePlace(), view := dm_Picture(windowX, windowY, windowWidth, windowHeight)
		return this.Beams(view.bitmap)
	}
	static Spot(x, y, look, beam) { ; where a beam stands, seen from a character that looks so many degrees to the right. The camera is 9 tiles behind it
		to := (look + beam.at) * 0.0174533, look *= 0.0174533
		return [x - Sin(look) * 9 + Sin(to) * beam.far, y - Cos(look) * 9 + Cos(to) * beam.far]
	}
	static Over() { ; why the trip ends, looked at once a second
		if (nowUnix() - this.loot > 1 && this.Loots())
			this.loot := nowUnix()
		else if (!this.loot && nowUnix() - this.seen > 3 && this.InView().Length)
			this.seen := nowUnix()
		return this.ended := (this.loot && nowUnix() - this.loot > 12) ? "Sprout Collected" : (!this.loot && nowUnix() - this.seen > 60) ? "Sprout Gone" : ""
	}
	static Loots() { ; "+25 Treats (from Sprout)", bottom right
		dm_GamePlace(), view := dm_Picture(windowX + windowWidth - 390, windowY + windowHeight - 160, 380, 155)
		for line in dm_Ocr.Lines(view.bitmap)
			if (dm_Letters(line.text) ~= "fro.{1,8}spr.{1,2}ut")
				return 1
		return 0
	}
	; the cannon throws the character high over the map. Eight pictures on the way, turning round: every beam in them gives a place
	static Where(name) {
		global HiveConfirmed := 0
		dm_setStatus("Searching", name), shots := [], places := [], fields := []
		dm_createPath("dm_gotoRamp()`ndm_gotoCannon()`n"), dm_WalkDone(), dm_endWalk()
		dm_GamePlace()
		Send "{" RotRight " 2}"
		usual := A_KeyDelay, began := A_TickCount
		SetKeyDelay 30
		dm_PressE()
		Sleep 200 ; the flight takes 1.5 s, then the glider opens over Mountain Top
		Loop 8 {
			shots.Push({view: dm_Picture(windowX, windowY, windowWidth, windowHeight), at: (A_TickCount - began) / 1000, turn: 45 * (A_Index + 1)})
			Send "{" RotRight " 1}"
			Sleep 90
		}
		Send "{" RotRight " 6}"
		SetKeyDelay usual
		try {
			DirCreate("settings\diagnostics\sprouts")
			for shot in shots
				Gdip_SaveBitmapToFile(shot.view.bitmap, "settings\diagnostics\sprouts\look " A_Index ".jpg", 80)
		}
		for shot in shots
			for beam in this.Beams(shot.view.bitmap) {
				spot := this.Spot(Flight.From[1] + Flight.Throw[1] * shot.at, Flight.From[2] + Flight.Throw[2] * shot.at, shot.turn, beam), x := spot[1], y := spot[2], places.Push({x: x, y: y, far: beam.far})
				this.Note(name " " Round(shot.at, 2) " s, turned " Mod(shot.turn, 360) ": at " Round(beam.at, 1) ", wide " Round(beam.wide, 1) ", far " Round(beam.far) ", place " Round(x) "," Round(y) " " this.Near(x, y)[1])
			}
		if !places.Length {
			this.Note(name ": nothing, " Round(shots[1].at, 2) " to " Round(shots[8].at, 2) " s")
			return fields
		}
		best := places[1]
		for place in places ; the nearest was measured best
			if (place.far < best.far)
				best := place
		for place in [best, places*]
			if !Has(near := this.Near(place.x, place.y)[1])
				fields.Push(near)
		if !Has(near := this.Near(best.x, best.y)[2])
			fields.InsertAt(2, near)
		return fields
		Has(field) {
			for one in fields
				if (one = field)
					return 1
			return 0
		}
	}
	static Note(text) => (dm_AppendFile("settings\diagnostics\sprouts.txt", FormatTime(, "MM-dd HH:mm:ss") " " text "`n"))
	static Gap(field, x, y) => (edge := this.Fields[field], Sqrt(Max(edge[1] - x, 0, x - edge[2]) ** 2 + Max(edge[3] - y, 0, y - edge[4]) ** 2))
	static Near(x, y) { ; the two fields nearest to a place
		first := second := "", least := next := 9999
		for field, edge in this.Fields {
			far := this.Gap(field, x, y) + 0.01 * (Abs(x - (edge[1] + edge[2]) / 2) + Abs(y - (edge[3] + edge[4]) / 2))
			if (far < least)
				second := first, next := least, first := field, least := far
			else if (far < next)
				second := field, next := far
		}
		return [first, second]
	}
	; a sprout stands in a beam of light, a pipe of 5 tiles up into the sky. Seen through it, every colour c is 0.86c + (77, 76, 45).
	; Gives each beam's direction (degrees to the right), width (degrees) and distance (tiles)
	static Beams(bitmap, tilt := -23) {
		beams := [], dots := LockedPicture(bitmap), w := dots.width, h := dots.height
		if !dots.pixels
			return beams
		unit := h / 1.400415, level := Cos(tilt * 0.0174533), lean := Sin(tilt * 0.0174533), sides := [Map(), Map()], middle := w / 2, row := 0
		y := 64
		while (y < h - 187) {
			row++, line := dots.pixels + y * dots.stride, down := level - (h / 2 - y) / unit * lean
			x := (y < 440) ? 284 : 8, last := w - ((y < 380) ? 504 : (y < 600) ? 175 : 4), b1 := NumGet(line + (x - 8) * 4, "UInt"), b2 := NumGet(line + (x - 4) * 4, "UInt")
			while (x < last) {
				c := NumGet(line + x * 4, "UInt"), r := (c >> 16 & 255), s := (b1 >> 16 & 255), side := 0
				if (r > s) {
					if (s < 215 && Abs(r - 0.86 * s - 77) <= 10 && Fits(b1, c))
						side := 1
				} else if (r < 215 && Abs(s - 0.86 * r - 77) <= 10 && Fits(c, b1))
					side := 2
				if side {
					at := ATan(((x - 4 - middle) / unit) / down) * 57.29578, slot := Round(at * 2)
					if !sides[side].Has(slot)
						sides[side][slot] := [0, 0.0, 0]
					one := sides[side][slot], one[2] += at, one[3]++
					if (one[1] >> 8 != row)
						one[1] := row << 8 | ((one[1] & 255) + 1)
				}
				b1 := b2, b2 := c, x += 4
			}
			y += 12
		}
		dots := 0, edges := [Straight(sides[1]), Straight(sides[2])]
		for left in edges[1] ; each left edge with the nearest right edge
			for right in edges[2]
				if ((wide := right - left) > 1 && wide < 60) {
					beams.Push({at: (left + right) / 2, wide: wide, far: 2.5 / Tan(wide * 0.00872665)})
					break
				}
		return beams
		Fits(out, seen) => Abs((seen & 255) - Min(255, 0.86 * (out & 255) + 45)) <= 14 && Abs((seen >> 8 & 255) - Min(255, 0.86 * (out >> 8 & 255) + 76)) <= 14 ; before a pale sky green and blue are at their end
		Straight(slots) { ; where a straight edge runs over eight rows or more
			found := [], last := ""
			for slot, one in slots {
				rows := one[1] & 255, sum := one[2], count := one[3]
				if slots.Has(slot + 1)
					next := slots[slot + 1], rows += next[1] & 255, sum += next[2], count += next[3]
				if (rows < 10)
					continue
				if (last != "" && slot - last.slot <= 2) {
					if (rows > last.rows)
						found.Pop()
					else
						continue
				}
				last := {slot: slot, rows: rows}, found.Push(sum / count)
			}
			return found
		}
	}
}
