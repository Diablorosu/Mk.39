#Include "%A_LineFile%\..\KeepNewest.ahk"
class dm_Ai
{
	static x := 0, y := 0, at := 0, speed := 0, keys := "", spots := [], bad := [], took := 0, seen := 0, saved := 0, busy := 0, last := 0, pBM := 0, ref := 0, offX := 0, offY := 0, sure := 0, odd := 0, inX := 0, inY := 0, red := [], bubbles := 0, popped := 0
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
	static Count()
	{
		now := dm_QPC(), time := this.at ? now - this.at : 0, this.at := now
		if (this.keys != "" && time < 1)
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
	static Toward(x, y)
	{
		n := Mod(Round(dm_ATan2(x, y)/0.785398) + 8, 8)
		return ((n = 7 || n <= 1) ? "{" FwdKey "}" : (n >= 3 && n <= 5) ? "{" BackKey "}" : "") ((n >= 1 && n <= 3) ? "{" RightKey "}" : (n >= 5) ? "{" LeftKey "}" : "")
	}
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
			if (dm_GamePlace() && windowWidth >= 300)
				this.speed := AiSpeed(), this.Count(), pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight), this.Correct(pBM), (AiField.round) && this.ByDoor(pBM), Gdip_DisposeImage(pBM)
		this.Hold("")
	}
	static Look(least := 0.4)
	{
		this.speed := AiSpeed(), dm_GamePlace(), this.Count(), this.pBM := 0
		if (windowWidth < 300)
			return []
		x := this.x, y := this.y, t := dm_QPC()
		pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
		this.Correct(pBM), (AiField.round) && this.ByDoor(pBM), x := this.x, y := this.y
		list := dm_Vision.Look(pBM, Min(least, 0.35)), this.pBM := pBM, this.took := dm_QPC() - t
		out := []
		for s in list
		{
			if (s.sure < (s.kind = "token" ? 0.35 : s.kind = "bubble" ? 0.5 : least))
				continue
			if (s.y < windowHeight*(s.kind = "petal" ? 0.12 : 0.2) || s.y > windowHeight*0.87 && Abs(s.x - windowWidth/2) < windowHeight*0.4
				|| s.x > windowWidth - windowHeight*0.2 && s.y < windowHeight*0.6 || s.x < windowHeight*0.27 && s.y < windowHeight*0.25)
				continue
			if (s.kind = "token" && ((size := Max(s.w, s.h)/Max(5, 0.143*s.y - 0.0166*windowHeight)) < 0.72 || size > 3.5))
				continue
			s.x := x + s.right, s.y := y + s.ahead, out.Push(s)
		}
		return (AiField.round || AiField.loot) ? out : this.InField(pBM, out)
	}
	; leaves out what lies beside the field: fetching it leads the character out of the field
	static InField(pBM, list)
	{
		Gdip_GetImageDimensions(pBM, &w, &h), out := []
		if Gdip_LockBits(pBM, 0, 0, w, h, &stride, &scan, &data, 1)
			return list
		view := {pixels: scan, width: stride//4, height: h}, look := (AiField.edge && dm_Vision.edge) ? EdgeLook : GroundLook, beside := []
		if (this.busy && AiField.edge)
			look.Edge(view, &x, &y), this.inX := x, this.inY := y
		for s in list
			((s.kind = "token" || s.kind = "bubble" || s.kind = "star") && look.Beyond(view, s.right, s.ahead) ? beside : out).Push(s)
		Gdip_UnlockBits(pBM, &data)
		; also when it took the spot for field from further away
		for s in beside
		{
			i := this.spots.Length
			while i
				(Sqrt((this.spots[i].x - s.x)**2 + (this.spots[i].y - s.y)**2) < 1.2) && this.spots.RemoveAt(i), i--
		}
		return out
	}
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
	; the dark door behind the Stump field never moves: how wide and where it is seen says how far the character is from the middle, in tiles
	static ByDoor(pBM)
	{
		if !this.Door(pBM, &left, &wide)
			return
		Gdip_GetImageDimensions(pBM, &w, &h), x := (0.095 - (left + wide/2 - w/2)/wide)*18 - this.x, y := (2.53 - h/wide)/0.103 - this.y
		; something in front of the door can shift it for a look or two
		if (this.sure && Sqrt(x*x + y*y) > 3 && ++this.odd < 4)
			return
		share := (this.sure && !this.odd) ? 0.4 : 1, this.odd := 0, this.sure := A_TickCount
		this.x += x*share, this.y += y*share
		if this.ref
			this.ref.x += x*share, this.ref.y += y*share
	}
	static Door(pBM, &left, &wide)
	{
		Gdip_GetImageDimensions(pBM, &w, &h), left := wide := 0
		if (w < 300 || h < 200 || Gdip_LockBits(pBM, 0, 0, w, h, &stride, &scan, &data, 1))
			return 0
		step := Max(1, w//640), many := w//step, gap := many//83, lefts := [], rights := []
		Loop 24
		{
			row := scan + stride*Round(h*(0.08 + A_Index*0.0115)), from := -1, blue := seen := most := 0
			Loop many
			{
				dot := NumGet(row, (A_Index - 1)*step*4, "UInt")
				if (4*((dot & 255) - (dot >> 16 & 255)) > (dot & 255))
				{
					if (++blue = gap)
					{
						if (seen && from >= 0 && (long := A_Index - gap - from) > most && long > many*0.13 && long < many*0.45)
							most := long, start := from
						seen := 1, from := -1
					}
				}
				else
				{
					if (blue >= gap || from < 0)
						from := A_Index - 1
					blue := 0
				}
			}
			if most
				lefts.Push(start), rights.Push(start + most)
		}
		Gdip_UnlockBits(pBM, &data)
		if ((a := this.Often(lefts)) < 0 || (b := this.Often(rights)) < 0)
			return 0
		left := a*step, wide := (b - a)*step
		return wide > w*0.13
	}
	static Often(list)
	{
		most := 4, best := -1
		for one in list
		{
			many := sum := 0
			for other in list
				if (Abs(other - one) < 4)
					many++, sum += other
			if (many > most)
				most := many, best := sum/many
		}
		return best
	}
	static Save(group, every, keep)
	{
		static last := Map()
		if !this.pBM
			return
		if (AiSave && A_TickCount - last.Get(group, -999999) >= every)
		{
			last[group] := A_TickCount, folder := "settings\diagnostics\ai\" group
			try DirCreate(folder), Gdip_SaveBitmapToFile(this.pBM, folder "\" FormatTime(, "MMdd-HHmmss") "-" Mod(A_TickCount, 1000) ".jpg", 85), (Mod(++this.saved, 10) = 1) && dm_KeepNewest(folder "\*.jpg", keep)
		}
		Gdip_DisposeImage(this.pBM), this.pBM := 0
	}
	static Inside(x, y, more := 1)
	{
		side := AiField.side + x*Cos(AiField.turn) + y*Sin(AiField.turn), front := AiField.front + y*Cos(AiField.turn) - x*Sin(AiField.turn)
		if AiField.round
			return side*side + front*front <= (AiField.sideMax + more)**2
		return (Abs(side) <= AiField.sideMax + more && Abs(front) <= AiField.frontMax + more)
	}
	static Remember(list)
	{
		now := A_TickCount, this.red := []
		for s in list
		{
			if (s.kind = "spike" && s.sure >= 0.5 && s.wide > 0.5 && s.wide < 12)
				this.red.Push(s)
			if !(s.kind = "token" || (AiGreen && s.kind = "star") || s.kind = "petal" || (s.kind = "bubble" && this.bubbles && s.wide > 1 && s.wide < 12))
				continue
			for spot in this.spots
				if (spot.kind = s.kind && Sqrt((spot.x-s.x)**2 + (spot.y-s.y)**2) < (s.kind = "star" ? 2 : s.kind = "bubble" ? Max(1.5, s.wide*0.35) : 1.2))
				{
					spot.x := s.x, spot.y := s.y, spot.last := now, spot.sure := Max(spot.sure*0.8, s.sure), spot.wide := s.wide, spot.times++
					continue 2
				}
			this.spots.Push({kind: s.kind, x: s.x, y: s.y, sure: s.sure, first: now, last: now, times: 1, wide: s.wide, stood: 0})
		}
		i := this.spots.Length
		while i
		{
			spot := this.spots[i], near := Sqrt((spot.x-this.x)**2 + (spot.y-this.y)**2)
			if (spot.kind != "star" && near < (spot.kind = "bubble" ? Max(0.9, spot.wide/2 - 0.5) : 0.9))
			{
				(spot.kind = "bubble") ? this.popped += (spot.times > 1) : this.seen += (spot.times > 1), this.bad.Push({x: spot.x, y: spot.y, until: now + 5000, bubble: spot.kind = "bubble"}), this.spots.RemoveAt(i)
			}
			else if (now - spot.last > (spot.times > 1 ? 1200 : 400))
				this.spots.RemoveAt(i)
			i--
		}
		while (this.bad.Length && this.bad[1].until < now)
			this.bad.RemoveAt(1)
	}
	; the best token, petal or green dot; a bubble only when there is none of them
	static Best(x, y, reach, inField := 1)
	{
		best := bubble := 0, most := mostBubble := 0
		for spot in this.spots
		{
			if (Sqrt((spot.x-x)**2 + (spot.y-y)**2) > reach || (spot.sure < 0.5 && spot.times < 2) || (inField && !this.Inside(spot.x, spot.y)))
				continue
			for b in this.bad
				if (b.bubble = (spot.kind = "bubble") && Sqrt((spot.x-b.x)**2 + (spot.y-b.y)**2) < (b.bubble ? 2 : 1))
					continue 2
			if (this.red.Length && this.Behind(spot))
				continue
			worth := (spot.kind = "star") ? 3 : 1
			if (spot.kind = "star" && Sqrt((spot.x-this.x)**2 + (spot.y-this.y)**2) - 0.35*spot.wide > this.speed*(4500 - A_TickCount + spot.first)/1000)
				continue
			for other in this.spots
				if (other != spot && Sqrt((spot.x-other.x)**2 + (spot.y-other.y)**2) < 3)
					worth += 0.35
			away := Sqrt((spot.x-this.x)**2 + (spot.y-this.y)**2)
			this.Way(this.keys, &kx, &ky), turn := away ? 1 - (kx*(spot.x-this.x) + ky*(spot.y-this.y))/away : 0
			worth := worth*(0.4 + spot.sure)/(away + 1.5 + turn)
			if (spot.kind = "bubble")
				(worth > mostBubble) && (mostBubble := worth, bubble := spot)
			else if (worth > most)
				most := worth, best := spot
		}
		return best || bubble
	}
	; a red spot lies on it or in the way: dodging comes before collecting
	static Behind(spot)
	{
		dx := spot.x-this.x, dy := spot.y-this.y, steps := Ceil(2*Sqrt(dx*dx + dy*dy)) || 1
		Loop steps
			if this.Danger(this.red, this.x + dx*A_Index/steps, this.y + dy*A_Index/steps)
				return 1
		return 0
	}
	static Roam(ms, quiet := 0)
	{
		if !dm_Vision.Ready()
			return 0
		start := lastSeen := A_TickCount, n := 1, places := this.Round(), this.at := this.ref := 0, lost := 0, this.bubbles := !(quiet || AiField.round)
		while (A_TickCount - start < ms)
		{
			this.Remember(this.Look()), this.Save(quiet ? "loot" : "field", quiet ? 3000 : 10000, 300)
			if (lost := (AiField.round = 2 && A_TickCount - this.sure > 4000))
			{
				this.Hold(""), dm_Rest(100)
				continue
			}
			if this.Danger(this.red, this.x, this.y)
			{
				this.Hold((away := this.Out(this.red, [0, 0])) = "stay" ? "" : away), dm_Rest(50)
				continue
			}
			if (spot := this.Best(this.x, this.y, 14))
			{
				lastSeen := A_TickCount
				left := this.Step(spot.x, spot.y)
				if (spot.kind = "star" && left < 0.6)
					{
					this.Hold(""), (spot.stood || spot.stood := A_TickCount)
					if (A_TickCount - spot.stood > 4500)
						this.bad.Push({x: spot.x, y: spot.y, until: A_TickCount + 6000, bubble: 0}), this.seen++
				}
				continue
			}
			if (quiet && A_TickCount - lastSeen > quiet)
				break
			if (this.Step(places[n][1], places[n][2]) < 0.6)
				n := Mod(n, places.Length) + 1
		}
		if !(quiet || lost)
			this.Go(0, 0)
		this.Hold(""), this.Note(quiet ? "loot" : "without path", A_TickCount - start)
		return 1
	}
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
		if (this.busy || !dm_Walks() || A_TickCount - this.last < 500)
			return
		this.busy := this.bubbles := 1, begin := A_TickCount
		held := ""
		for k in [FwdKey, LeftKey, BackKey, RightKey]
			held .= GetKeyState(k) ? "{" k "}" : ""
		this.x := this.y := 0, this.keys := held, this.at := this.ref := 0, this.spots := []
		looked := dm_QPC(), this.inX := this.inY := 0, this.Remember(this.Look()), this.Save("field", 10000, 300), inX := this.inX, inY := this.inY
		spot := this.Best(0, 0, 5, 0), LookTime := dm_QPC() - looked, this.Count()
		; near the edge of the field the pattern moves inward, as every detour ends a little off and nothing else puts it right
		if (spot || inX || inY)
		{
			fromX := this.x - this.offX + inX, fromY := this.y - this.offY + inY
			while (spot && A_TickCount - begin < (spot.kind = "bubble" ? 2500 : 5000))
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
		AwayTime := dm_QPC() - looked - LookTime
		this.last := A_TickCount, this.busy := 0
	}
	static Petals(ms)
	{
		if !dm_Vision.Ready()
			return 0
		start := last := A_TickCount, this.at := this.ref := 0, n := 1, this.bubbles := 0
		while (A_TickCount - start < ms && A_TickCount - last < 3000)
		{
			list := this.Look(0.4), this.Save("petals", 400, 300)
			this.Remember(list), best := 0, least := 999
			for s in list
			{
				if (s.kind != "petal" || s.x*s.x + s.y*s.y > 100 || !this.Inside(s.x, s.y, 3))
					continue
				last := A_TickCount
				away := Sqrt((s.x-this.x)**2 + (s.y-this.y)**2), wait := s.up/1.5, need := away/Max(1, this.speed)
				if ((cost := need + 0.5*wait + (need > wait + 1.5 ? 5 : 0) - 0.5*s.sure) < least)
					least := cost, best := s
			}
			if best
				this.Step(best.x, best.y, 80)
			else if (spot := this.Best(this.x, this.y, 5))
				this.Step(spot.x, spot.y)
			else
			{
				p := [[3, 0], [3, 3], [-3, 3], [-3, -3], [3, -3], [3, 0], [0, 0]][n]
				if (this.Step(p[1], p[2]) < 0.6)
					n := Mod(n, 7) + 1
			}
		}
		this.Go(0, 0), this.Note("petals", A_TickCount - start)
		return 1
	}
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
	static Danger(spikes, x, y)
	{
		most := 0
		for s in spikes
			most := Max(most, s.wide/2 + 0.45 - Sqrt((s.x-x)**2 + (s.y-y)**2))
		return most
	}
	static Out(spikes, corner)
	{
		if !spikes.Length
			return ""
		here := this.Danger(spikes, this.x, this.y), dx := corner[1]-this.x, dy := corner[2]-this.y, far := Sqrt(dx*dx + dy*dy)
		if !here
		{
			Loop 4
				if (far && this.Danger(spikes, this.x + dx/far*Min(far, A_Index*0.5), this.y + dy/far*Min(far, A_Index*0.5)))
					return "stay"
			return ""
		}
		best := "stay", least := here*10
		for keys in ["{" FwdKey "}", "{" BackKey "}", "{" LeftKey "}", "{" RightKey "}", "{" FwdKey "}{" LeftKey "}", "{" FwdKey "}{" RightKey "}", "{" BackKey "}{" LeftKey "}", "{" BackKey "}{" RightKey "}"]
		{
			this.Way(keys, &wx, &wy)
			Loop 16
			{
				x := this.x + wx*A_Index*0.5, y := this.y + wy*A_Index*0.5
				if !(d := this.Danger(spikes, x, y))
				{
					cost := A_Index*0.5 + Max(0, Sqrt((x-2)**2 + (y-2)**2) - 5)*0.7 - ((keys = this.keys) ? 0.5 : 0)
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
				FileAppend FormatTime(, "MM-dd HH:mm:ss") "`t" what "`t" Round(ms/1000, 1) "`t" this.seen "`t" Round(this.took*1000) "`t" this.popped "`n", file
			}
		this.seen := this.popped := 0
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
