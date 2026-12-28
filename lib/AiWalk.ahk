/*
Mk.39 Macro - walking by what the model sees (see Vision.ahk)
Written for Mk.39 Macro on 2026-12-28. Licensed under GPL-3.0, see LICENSE.md.

Runs inside the walk script that dm_createWalk starts, so the window stays smooth, and F13, F14 and F16 work as with every walk.
Places are in tiles from where the walk began: x to the right and y ahead, as the camera sees it.
AiField: where the character may go, {front, side (where the walk began, from the middle of the field), frontMax, sideMax, turn}.
AiSpeed(): tiles a second. Both, and AiGreen, AiSave, AiNote and LookTime, are written into the script by modules\vision.ahk.
*/

class dm_Ai
{
	static x := 0, y := 0, at := 0, speed := 0, keys := "", spots := [], bad := [], took := 0, seen := 0, saved := 0, busy := 0, last := 0, pBM := 0, ref := 0, offX := 0, offY := 0

	; ---- moving. The keys stay down between two looks, so the character doesn't stop to think ----
	static Hold(keys)
	{
		this.Count()
		if (keys = this.keys)
			return
		up := down := ""
		for k in [FwdKey, LeftKey, BackKey, RightKey]
			if (InStr(this.keys, "{" k "}") && !InStr(keys, "{" k "}"))
				up .= "{" k " up}"
			else if (InStr(keys, "{" k "}") && !InStr(this.keys, "{" k "}"))
				down .= "{" k " down}"
		Send up down
		this.keys := keys
	}
	; adds what was walked since the last count
	static Count()
	{
		now := dm_QPC(), time := this.at ? now - this.at : 0, this.at := now
		if (this.keys != "" && time < 1) ; longer: it was paused
		{
			this.Way(this.keys, &x, &y)
			this.x += x*this.speed*time, this.y += y*this.speed*time
		}
	}
	static Way(keys, &x, &y)
	{
		x := !!InStr(keys, "{" RightKey "}") - !!InStr(keys, "{" LeftKey "}"), y := !!InStr(keys, "{" FwdKey "}") - !!InStr(keys, "{" BackKey "}")
		if (x && y)
			x *= 0.7071, y *= 0.7071
	}
	; the keys of the direction out of eight that comes nearest
	static Toward(x, y)
	{
		n := Mod(Round(dm_ATan2(x, y)/0.785398) + 8, 8) ; 0 ahead, 2 right, 4 back, 6 left
		return ((n = 7 || n <= 1) ? "{" FwdKey "}" : (n >= 3 && n <= 5) ? "{" BackKey "}" : "") ((n >= 1 && n <= 3) ? "{" RightKey "}" : (n >= 5) ? "{" LeftKey "}" : "")
	}
	; one step of about ms toward a place. Returns the distance that is left
	static Step(x, y, ms := 60)
	{
		this.speed := AiSpeed(), this.Count()
		left := Sqrt((x-this.x)**2 + (y-this.y)**2)
		if (left < 0.35)
			return left
		this.Hold(this.Toward(x-this.x, y-this.y))
		dm_Rest(Min(ms, left/Max(1, this.speed)*1000)), this.Count()
		return Sqrt((x-this.x)**2 + (y-this.y)**2)
	}
	static Go(x, y, ms := 6000)
	{
		t := A_TickCount
		while (A_TickCount - t < ms && this.Step(x, y, 60) >= 0.35)
			if (GetRobloxClientPos() && windowWidth >= 300) ; only where it is, that takes little time
				this.speed := AiSpeed(), this.Count(), pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight), this.Correct(pBM), Gdip_DisposeImage(pBM)
		this.Hold("")
	}

	; ---- looking ----
	static Look(least := 0.45)
	{
		this.speed := AiSpeed(), GetRobloxClientPos(), this.Count(), this.pBM := 0
		if (windowWidth < 300)
			return []
		x := this.x, y := this.y, t := dm_QPC()
		pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
		this.Correct(pBM), x := this.x, y := this.y
		list := dm_Vision.Look(pBM, least), this.pBM := pBM, this.took := dm_QPC() - t
		out := []
		for s in list
		{
			; what is part of the game's own signs: the row at the top, the slots at the bottom, the event at the right and the quest at the left
			if (s.y < windowHeight*(s.kind = "petal" ? 0.12 : 0.2) || s.y > windowHeight*0.87 && Abs(s.x - windowWidth/2) < windowHeight*0.4
				|| s.x > windowWidth - windowHeight*0.2 && s.y < windowHeight*0.6 || s.x < windowHeight*0.27 && s.y < windowHeight*0.25)
				continue
			; the lower in the picture, the nearer and larger a token is: something of another size is a leaf, a cactus or a sign
			if (s.kind = "token" && ((size := Max(s.w, s.h)/Max(5, 0.143*s.y - 0.0166*windowHeight)) < 0.72 || size > 3.5))
				continue
			s.x := x + s.right, s.y := y + s.ahead, out.Push(s)
		}
		return out
	}
	; where the character really is: the flowers on the ground against those of an earlier picture. That one is kept for about two tiles, so
	; that small mistakes don't add up
	static Correct(pBM)
	{
		if !this.ref
		{
			dm_Vision.Moved(pBM, &right := 0, &ahead := 0, 0), dm_Vision.KeepGround(), this.ref := {x: this.x, y: this.y, lost: 0}
			return
		}
		right := this.x - this.ref.x, ahead := this.y - this.ref.y
		if dm_Vision.Moved(pBM, &right, &ahead)
			this.x := this.ref.x + right, this.y := this.ref.y + ahead, this.ref.lost := 0
		else if (++this.ref.lost < 3)
			return
		if (this.ref.lost || right*right + ahead*ahead > 4)
			dm_Vision.KeepGround(), this.ref := {x: this.x, y: this.y, lost: 0}
	}
	; keeps the picture for later training. group: folder, keep: how many
	static Save(group, every, keep)
	{
		static last := Map()
		if !this.pBM
			return
		if (AiSave && A_TickCount - last.Get(group, -999999) >= every)
		{
			last[group] := A_TickCount, folder := "settings\diagnostics\ai\" group
			try DirCreate(folder), Gdip_SaveBitmapToFile(this.pBM, folder "\" FormatTime(, "MMdd-HHmmss") "-" Mod(A_TickCount, 1000) ".jpg", 85), (Mod(++this.saved, 10) = 1) && this.KeepNewest(folder "\*.jpg", keep)
		}
		Gdip_DisposeImage(this.pBM), this.pBM := 0
	}
	static KeepNewest(pattern, keep)
	{
		files := "", count := 0
		Loop Files pattern
			files .= A_LoopFileTimeModified "|" A_LoopFileFullPath "`n", count++
		if (count > keep)
			Loop Parse Sort(RTrim(files, "`n"), "R"), "`n"
				if (A_Index > keep)
					try FileDelete StrSplit(A_LoopField, "|")[2]
	}
	static Inside(x, y, more := 1)
	{
		side := AiField.side + x*Cos(AiField.turn) + y*Sin(AiField.turn), front := AiField.front + y*Cos(AiField.turn) - x*Sin(AiField.turn)
		return (Abs(side) <= AiField.sideMax + more && Abs(front) <= AiField.frontMax + more)
	}
	; tokens and star spots: remembers them for a moment, as a bee in front of one hides it. Something that is still there after the character
	; stood on it isn't a token, and is left alone for a while
	static Remember(list)
	{
		now := A_TickCount
		for s in list
		{
			if !(s.kind = "token" || (AiGreen && s.kind = "star") || s.kind = "petal")
				continue
			for spot in this.spots
				if (spot.kind = s.kind && Sqrt((spot.x-s.x)**2 + (spot.y-s.y)**2) < 1.2)
				{
					spot.x := s.x, spot.y := s.y, spot.last := now, spot.sure := Max(spot.sure*0.8, s.sure), spot.times++
					continue 2
				}
			this.spots.Push({kind: s.kind, x: s.x, y: s.y, sure: s.sure, first: now, last: now, times: 1, wide: s.wide})
		}
		i := this.spots.Length
		while i
		{
			spot := this.spots[i], near := Sqrt((spot.x-this.x)**2 + (spot.y-this.y)**2)
			if (spot.kind != "star" && near < 0.9) ; walked over it
			{
				this.seen += (spot.times > 1), this.bad.Push({x: spot.x, y: spot.y, until: now + 5000}), this.spots.RemoveAt(i)
			}
			else if (now - spot.last > (spot.times > 1 ? 1200 : 400))
				this.spots.RemoveAt(i)
			i--
		}
		while (this.bad.Length && this.bad[1].until < now)
			this.bad.RemoveAt(1)
	}
	; the spot that is worth the way: near, sure, and with others beside it. reach: how far from x, y it may be
	static Best(x, y, reach, inField := 1)
	{
		best := 0, most := 0
		for spot in this.spots
		{
			if (Sqrt((spot.x-x)**2 + (spot.y-y)**2) > reach || (spot.sure < 0.5 && spot.times < 2) || (inField && !this.Inside(spot.x, spot.y)))
				continue
			for b in this.bad
				if (Sqrt((spot.x-b.x)**2 + (spot.y-b.y)**2) < 1)
					continue 2
			worth := (spot.kind = "star") ? 3 : 1
			for other in this.spots
				if (other != spot && Sqrt((spot.x-other.x)**2 + (spot.y-other.y)**2) < 3)
					worth += 0.35
			away := Sqrt((spot.x-this.x)**2 + (spot.y-this.y)**2)
			; the time the character is under way matters: keep on in the same direction when two are alike
			this.Way(this.keys, &kx, &ky), turn := away ? 1 - (kx*(spot.x-this.x) + ky*(spot.y-this.y))/away : 0
			if ((worth := worth*(0.4 + spot.sure)/(away + 1.5 + turn)) > most)
				most := worth, best := spot
		}
		return best
	}

	; ---- without the path: from token to token, and in between slowly over the field so that pollen comes in ----
	static Roam(ms, quiet := 0)
	{
		if !dm_Vision.Ready()
			return 0
		start := lastSeen := A_TickCount, n := 1, places := this.Round(), this.at := this.ref := 0, stood := 0
		while (A_TickCount - start < ms)
		{
			this.Remember(this.Look()), this.Save(quiet ? "loot" : "field", quiet ? 3000 : 10000, 300)
			if (spot := this.Best(this.x, this.y, 14))
			{
				lastSeen := A_TickCount
				left := this.Step(spot.x, spot.y)
				if (spot.kind = "star" && left < 0.6) ; wait for the star, as long as the spot is there
					{
					this.Hold(""), stood := stood || A_TickCount
					if (A_TickCount - stood > 3000)
						this.bad.Push({x: spot.x, y: spot.y, until: A_TickCount + 6000}), stood := 0, this.seen++
				}
				continue
			}
			if (quiet && A_TickCount - lastSeen > quiet)
				break
			if (this.Step(places[n][1], places[n][2]) < 0.6)
				n := Mod(n, places.Length) + 1
		}
		if !quiet
			this.Go(0, 0)
		this.Hold(""), this.Note(quiet ? "loot" : "without path", A_TickCount - start)
		return 1
	}
	; where to walk while there is nothing to pick up: to and fro over the middle part of the allowed field, starting where the character is
	static Round()
	{
		list := []
		for p in [[-1, 0.5], [1, 0.5], [1, 0], [-1, 0], [-1, -0.5], [1, -0.5], [0, 0]]
		{
			side := p[1]*Min(5, AiField.sideMax) + (AiField.loot ? 0 : Max(-AiField.sideMax+3, Min(AiField.sideMax-3, AiField.side)))*(AiField.sideMax > 3) - AiField.side
			front := p[2]*Min(6, AiField.frontMax) + (AiField.loot ? 0 : Max(-AiField.frontMax+3, Min(AiField.frontMax-3, AiField.front)))*(AiField.frontMax > 3) - AiField.front
			list.Push([side*Cos(AiField.turn) - front*Sin(AiField.turn), front*Cos(AiField.turn) + side*Sin(AiField.turn)])
		}
		return list
	}

	; ---- with the path: looks while the pattern walks, leaves it for a token nearby and comes back to the same place ----
	static Beside(on := 1)
	{
		static look := ObjBindMethod(dm_Ai, "Detour")
		if on
			this.last := 0
		if (!on || dm_Vision.Ready())
			SetTimer look, on ? 350 : 0
	}
	static Detour()
	{
		global LookTime, AwayTime
		if (this.busy || !GetKeyState("F14") || A_TickCount - this.last < 500)
			return
		this.busy := 1, begin := A_TickCount
		held := ""
		for k in [FwdKey, LeftKey, BackKey, RightKey]
			held .= GetKeyState(k) ? "{" k "}" : ""
		this.x := this.y := 0, this.keys := held, this.at := this.ref := 0, this.spots := []
		looked := dm_QPC(), this.Remember(this.Look()), this.Save("field", 10000, 300)
		spot := this.Best(0, 0, 5, 0), LookTime := dm_QPC() - looked, this.Count() ; the keys were down while it looked: that way belongs to the path
		if spot
		{
			; the pattern goes on from where it was left. What was missing to that place after the last token is made up for now: thrown away, it
			; adds up on the side where the tokens lie, and in a few minutes the character stands outside the field
			fromX := this.x - this.offX, fromY := this.y - this.offY
			while (spot && A_TickCount - begin < 5000)
			{
				left := this.Step(spot.x, spot.y)
				if (spot.kind = "star" && left < 0.6)
					this.Hold(""), dm_Rest(100)
				this.Remember(this.Look()), this.Save("field", 10000, 300), spot := this.Best(fromX, fromY, 5, 0)
			}
			this.Go(fromX, fromY, 3000), this.offX := this.x - fromX, this.offY := this.y - fromY
			down := ""
			for k in [FwdKey, LeftKey, BackKey, RightKey]
				down .= InStr(held, "{" k "}") ? "{" k " down}" : ""
			Send down
			this.keys := "", this.Note("with path", A_TickCount - begin)
		}
		AwayTime := dm_QPC() - looked - LookTime ; so that the path doesn't take it for a way already walked
		this.last := A_TickCount, this.busy := 0
	}

	; ---- petals of a bloom that burst: goes under them while they come down ----
	static Petals(ms)
	{
		if !dm_Vision.Ready()
			return 0
		start := last := A_TickCount, this.at := this.ref := 0, n := 1
		while (A_TickCount - start < ms && A_TickCount - last < 3000)
		{
			list := this.Look(0.25), this.Save("petals", 400, 300)
			this.Remember(list), best := 0, least := 999
			for s in list
			{
				if (s.kind != "petal" || s.x*s.x + s.y*s.y > 100 || !this.Inside(s.x, s.y, 3)) ; petals fall near the bloom
					continue
				last := A_TickCount
				; the lowest ones first, and those that can still be reached in time (they fall about 1.5 tiles a second)
				away := Sqrt((s.x-this.x)**2 + (s.y-this.y)**2), wait := s.up/1.5, need := away/Max(1, this.speed)
				if ((cost := need + 0.5*wait + (need > wait + 1.5 ? 5 : 0) - 0.5*s.sure) < least)
					least := cost, best := s
			}
			if best
				this.Step(best.x, best.y, 80)
			else if (spot := this.Best(this.x, this.y, 5))
				this.Step(spot.x, spot.y)
			else ; the old ring, a step at a time
			{
				p := [[3, 0], [3, 3], [-3, 3], [-3, -3], [3, -3], [3, 0], [0, 0]][n]
				if (this.Step(p[1], p[2]) < 0.6)
					n := Mod(n, 7) + 1
			}
		}
		this.Go(0, 0), this.Note("petals", A_TickCount - start)
		return 1
	}

	; ---- Vicious Bee: keeps out of the red spots. While there is none it does what the macro always did: a square of 4 tiles, a second at each corner ----
	static Dodge(ms)
	{
		if !dm_Vision.Ready()
			return 0
		start := A_TickCount, this.at := this.ref := 0, corner := 1, reached := 0, dodged := 0
		while (A_TickCount - start < ms)
		{
			spikes := []
			for s in this.Look(0.25)
				if (s.kind = "spike" && s.wide > 0.5 && s.wide < 12)
					spikes.Push(s)
			this.Save("vicious", 700, 400)
			c := [[0, 4], [4, 4], [4, 0], [0, 0]][corner]
			if (away := this.Out(spikes, c))
			{
				(away = "stay") ? this.Hold("") : this.Hold(away), dodged++, reached := 0
				dm_Rest(50)
				continue
			}
			if (this.Step(c[1], c[2]) < 0.6)
			{
				this.Hold(""), reached := reached || A_TickCount
				if (A_TickCount - reached >= 1000)
					corner := Mod(corner, 4) + 1, reached := 0
			}
		}
		this.Go(0, 0), this.Note("vicious (" dodged " looks with spikes in the way)", A_TickCount - start)
		return 1
	}
	; how deep a place is inside the spots: 0 is safe
	static Danger(spikes, x, y)
	{
		most := 0
		for s in spikes
			most := Max(most, s.wide/2 + 0.45 - Sqrt((s.x-x)**2 + (s.y-y)**2))
		return most
	}
	; "" when the way to the corner is free; otherwise the keys for the best way out, or "stay"
	static Out(spikes, corner)
	{
		if !spikes.Length
			return ""
		here := this.Danger(spikes, this.x, this.y), dx := corner[1]-this.x, dy := corner[2]-this.y, far := Sqrt(dx*dx + dy*dy)
		if !here
		{
			Loop 4 ; the next 2 tiles
				if (far && this.Danger(spikes, this.x + dx/far*Min(far, A_Index*0.5), this.y + dy/far*Min(far, A_Index*0.5)))
					return "stay"
			return ""
		}
		best := "stay", least := here*10
		for keys in ["{" FwdKey "}", "{" BackKey "}", "{" LeftKey "}", "{" RightKey "}", "{" FwdKey "}{" LeftKey "}", "{" FwdKey "}{" RightKey "}", "{" BackKey "}{" LeftKey "}", "{" BackKey "}{" RightKey "}"]
		{
			this.Way(keys, &wx, &wy)
			Loop 16 ; how far until it is safe
			{
				x := this.x + wx*A_Index*0.5, y := this.y + wy*A_Index*0.5
				if !(d := this.Danger(spikes, x, y))
				{
					cost := A_Index*0.5 + Max(0, Sqrt((x-2)**2 + (y-2)**2) - 5)*0.7 - ((keys = this.keys) ? 0.5 : 0) ; don't wander off, don't waver
					if (cost < least)
						least := cost, best := keys
					break
				}
			}
		}
		return best
	}
	static Note(what, ms)
	{
		if AiNote
			try
			{
				DirCreate("settings\diagnostics\ai"), file := "settings\diagnostics\ai\walks.txt"
				if (FileExist(file) && FileGetSize(file) > 400000)
					FileMove(file, "settings\diagnostics\ai\walks before.txt", 1)
				FileAppend FormatTime(, "MM-dd HH:mm:ss") "`t" what "`t" Round(ms/1000, 1) "`t" this.seen "`t" Round(this.took*1000) "`n", file
			}
		this.seen := 0
	}
}
dm_QPC()
{
	static freq := (DllCall("QueryPerformanceFrequency", "Int64*", &f := 0), f)
	DllCall("QueryPerformanceCounter", "Int64*", &now := 0)
	return now/freq
}
dm_Rest(ms)
{
	if (ms < 1)
		return
	DllCall("Winmm.dll\timeBeginPeriod", "UInt", 1), DllCall("Sleep", "UInt", Round(ms)), DllCall("Winmm.dll\timeEndPeriod", "UInt", 1)
	Sleep -1
}
dm_ATan2(x, y) => (y > 0) ? ATan(x/y) : (y < 0) ? ATan(x/y) + (x >= 0 ? 3.14159265 : -3.14159265) : (x > 0 ? 1.57079633 : x < 0 ? -1.57079633 : 0)
