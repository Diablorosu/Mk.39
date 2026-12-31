; the fight with the Coconut Crab: sees the field, the red spots, the claws and the crab, and lets the trained net (lib\data\crab.bin, made in tools\train) choose the way.
; Places are tiles right and ahead of the middle of the field; the camera has to look straight ahead at the usual height
class dm_Crab {
	static net := 0, seen := Buffer(160, 0), told := Buffer(400, 0), ways := Buffer(36, 0)
	static half := [15, 10.5], ripe := [[0.24, 0], [0.41, 0.35], [0.62, 0.7], [0.72, 1.05], [0.77, 1.4], [0.85, 1.75], [0.97, 2.1]]
	static Ready(file := "lib\data\crab.bin") {
		if !this.net
			try this.net := FileRead(file, "RAW")
		return this.net && dm_Vision.Ready()
	}
	static ended := -9999
	static Start() {
		this.middle := {x: -5, y: -1.5}, this.wrong := 0, this.fallen := 0, this.empty := 0, this.hurt := 3, this.usual := 8,  this.hp := 100, this.time := 0, this.spots := [], this.quiet := 3, this.claws := [3, 3], this.crab := {x: -12, y: 11, v: 0, unseen: 9}, this.way := 0, this.at := dm_QPC(), this.lost := 0, this.dodged := 0
	}
	static Call(kind, scan, work, model, out, stride := 0, w := 0, h := 0, known := 0) {
		a := Buffer(56, 0), NumPut("Ptr", scan, "Ptr", work, "Ptr", model, "Ptr", out, "Int", stride, "Int", w, "Int", h, "Int", known, "Float", 0, "Int", kind, a)
		return DllCall(dm_Vision.code, "Ptr", a, "Int")
	}
	static See(pBM, x, y) {
		Gdip_GetImageDimensions(pBM, &w, &h)
		if (w < 300 || h < 200 || Gdip_LockBits(pBM, 0, 0, w, h, &stride, &scan, &data, 1))
			return 0
		NumPut("Float", this.middle.x - x, "Float", this.middle.y - y, this.seen)
		this.Call(8, scan, dm_Vision.work.Ptr, 0, this.seen.Ptr, stride, w, h, 1), Gdip_UnlockBits(pBM, &data)
		get := (n) => NumGet(this.seen, n * 4, "Float")
		this.time := time := Min(1, dm_QPC() - this.at), this.at := dm_QPC()
		; where the middle of the field is, slowly corrected: claws and spots hide its edges
		fits := get(2) > 60, mx := x + get(0), my := y + get(1)
		if (fits && Abs(mx - this.middle.x) < 4 && Abs(my - this.middle.y) < 4)
			this.middle.x += 0.15 * (mx - this.middle.x), this.middle.y += 0.15 * (my - this.middle.y), this.wrong := 0
		else if (fits && ++this.wrong > 5)
			this.middle := {x: mx, y: my}, this.wrong := 0
		this.lost := fits ? 0 : this.lost + time
		dx := x - this.middle.x, dy := y - this.middle.y, c := this.crab
		this.fallen := (fits && (dy < -12 || Abs(dx) > 17)) ? this.fallen + time : 0
		if get(4) {
			now := Max(-14, Min(14, get(3) + dx)), c.v := (c.unseen < 1) ? 0.7 * c.v + 0.3 * (now - c.x) / Max(0.03, c.unseen + time) : 0
			c.x := now, c.y := this.half[2] + 0.5, c.unseen := 0
		} else
			c.unseen += time
		; a spot reddens until the coconut lands: the game judges it about 1.6 s after it appeared, the bar drops at 1.9 s
		for s in this.spots
			s.age += time, s.unseen += time
		Loop Integer(get(6)) {
			n := 3 + A_Index * 4, red := get(n + 2)
			if (red < 0.34 || get(n + 3) < 25)
				continue
			sx := get(n) + dx, sy := get(n + 1) + dy, age := this.Age(red)
			for s in this.spots
				if ((s.x - sx) ** 2 + (s.y - sy) ** 2 < 12) {
					s.x += 0.3 * (sx - s.x), s.y += 0.3 * (sy - s.y), s.unseen := 0, s.times++
					continue 2
				}
			this.spots.Push({x: sx, y: sy, age: age, unseen: 0, times: 1}), this.dodged++
		}
		i := this.spots.Length
		while i {
			s := this.spots[i]
			if (s.age > 2.4 || s.unseen > (s.times > 4 ? 2 : s.age > 1.9 ? 0.25 : 0.7) && s.y > dy - 5 && Abs(s.x - dx) < 12)
				this.spots.RemoveAt(i)
			i--
		}
		this.quiet := this.spots.Length ? 0 : this.quiet + time
		cells := get(5), shows := cells >= 15 && cells > 1.4 * this.usual, this.usual += (Min(cells, 2 * this.usual + 5) - this.usual) * Min(1, time / 3), fresh := shows && this.claws[1] > 0.8
		this.claws := [shows ? 0 : this.claws[1] + time, fresh ? 0 : this.claws[2] + time]
		return 1
	}
	; how much of the character's health is left, from the bar at the upper right
	static Health(pBM) {
		full := edge := 0, right := Gdip_GetImageWidth(pBM)
		Loop 12 {
			x := right - 137 + A_Index * 9, light(x, 20, &middle), light(x, 10, &top), light(x, 30, &low)
			edge += top < 75 && low < 75 && middle > top + 20
		}
		if (edge < 9) ; the bar only shows when something is missing
			return 100
		Loop 24
			full += light(right - 138 + A_Index * 5, 20, &most) > 90 && most > 170
		return Round(full / 24 * 100)
		light(x, y, &most) {
			c := Gdip_GetPixel(pBM, x, y), r := c >> 16 & 255, g := c >> 8 & 255, b := c & 255
			return (most := Max(r, g, b)) - Min(r, g, b)
		}
	}
	; one line for each look, to train on: ms, place, health, middle's fit, crab, claws, tokens, way, then the red spots
	static Log(line) {
		static file := "settings\diagnostics\ai\crab.txt"
		if !AiSave
			return
		try {
			if (FileExist(file) && FileGetSize(file) > 6000000)
				FileMove(file, "settings\diagnostics\ai\crab before.txt", 1)
			FileAppend line "`n", file
		}
	}
	static Age(red) {
		last := this.ripe[1]
		for p in this.ripe {
			if (red <= p[1])
				return last[2] + (p[1] > last[1] ? Max(0, red - last[1]) / (p[1] - last[1]) * (p[2] - last[2]) : 0)
			last := p
		}
		return last[2]
	}
	; in reach of the crab, seen from the middle of the field: touching it costs 72% of the health
	static Near(x, y) => y > 0 && Abs(x - this.crab.x) < 10
	static Choose(x, y, speed, tokens) {
		static right := [0, 0, 0.7071, 1, 0.7071, 0, -0.7071, -1, -0.7071], ahead := [0, 1, 0.7071, 0, -0.7071, -1, -0.7071, 0, 0.7071]
		x -= this.middle.x, y -= this.middle.y, c := this.crab, X_ := this.half[1], Y_ := this.half[2], ns := Min(5, this.spots.Length), nt := Min(12, tokens.Length)
		p := NumPut("Float", x, "Float", y, "Float", X_, "Float", Y_, "Float", speed, "Float", this.way, "Float", this.quiet, "Float", this.claws[1], "Float", this.claws[2]
			, "Float", c.x, "Float", c.y, "Float", c.v, "Float", c.unseen < 1, "Float", ns, "Float", nt, "Float", this.hurt, "Float", this.hp / 100, this.told)
		Loop ns
			s := this.spots[A_Index], p := NumPut("Float", s.x, "Float", s.y, "Float", 5.1, "Float", s.age, p)
		Loop nt
			p := NumPut("Float", tokens[A_Index].x - this.middle.x, "Float", tokens[A_Index].y - this.middle.y, p)
		this.Call(7, 0, this.told.Ptr, this.net.Ptr, this.ways.Ptr)
		best := 0, most := -1e9
		Loop 9 {
			good := NumGet(this.ways, A_Index * 4 - 4, "Float"), nx := x + right[A_Index] * speed * 0.3, ny := y + ahead[A_Index] * speed * 0.3
			if (Abs(nx) > X_ - 0.3 && Abs(nx) > Abs(x) || Abs(ny) > Y_ - 0.3 && Abs(ny) > Abs(y)) ; never over the edge, whatever the net says
				continue
			if (ny > y && this.Near(nx, ny) || nx > 7 && ny < -4 && (nx > x || ny < y)) ; nor nearer to the crab, nor into the front right corner, where a block hides the field
				continue
			if (good > most)
				most := good, best := A_Index - 1
		}
		return this.way := best
	}
	static Keys(way) => (way = 8 || way = 1 || way = 2 ? "{" FwdKey "}" : way >= 4 && way <= 6 ? "{" BackKey "}" : "") (way >= 2 && way <= 4 ? "{" RightKey "}" : way >= 6 ? "{" LeftKey "}" : "")
	static Fight(ms) {
		if !this.Ready()
			return 0
		start := A_TickCount
		if (start - this.ended < 2000 && this.lost < 1) ; the next minute of the same fight: it knows where it is
			this.at := dm_QPC()
		else
			dm_Ai.at := dm_Ai.ref := 0, dm_Ai.x := dm_Ai.y := 0, dm_Ai.spots := [], this.Start()
		this.Log("begin " FormatTime(, "MM-dd HH:mm:ss"))
		while (A_TickCount - start < ms && this.lost < 6) {
			away := this.lost > 3 && this.crab.unseen > 3
			if (this.fallen > 1.5 || this.empty > 2 || away) { ; beside the field, dead, or in a place without field and crab: the fight is over, the macro reads this file
				FileAppend(this.empty > 2 ? "died" : away ? "away" : "fell", "settings\crab fallen.txt")
				break
			}
			dm_Ai.Remember(dm_Ai.Look())
			if !dm_Ai.pBM {
				Sleep 50
				continue
			}
			on := this.See(dm_Ai.pBM, dm_Ai.x, dm_Ai.y), health := this.Health(dm_Ai.pBM), this.empty := health ? 0 : this.empty + 1, this.hurt := (health < this.hp - 6) ? 0 : this.hurt + this.time, this.hp := health, dm_Ai.Save("crab", 700, 1500)
			if (!on || this.lost > 2) {
				dm_Ai.Hold("")
				continue
			}
			tokens := []
			calm := this.quiet > 1 && this.claws[1] > 1 && this.hurt > 1.5 ; dodging comes first: while spots or claws are about, no token counts
			for s in dm_Ai.spots
				if (calm && s.kind != "petal" && (s.sure > 0.5 || s.times > 1) && !this.Near(s.x - this.middle.x, s.y - this.middle.y))
					tokens.Push(s)
			dm_Ai.Count(), dm_Ai.Hold(this.Keys(this.Choose(dm_Ai.x, dm_Ai.y, dm_Ai.speed, tokens)))
			line := A_TickCount - start " " Round(dm_Ai.x - this.middle.x, 1) " " Round(dm_Ai.y - this.middle.y, 1) " " health " " Round(NumGet(this.seen, 8, "Float")) " " (this.crab.unseen ? "-" : Round(this.crab.x, 1)) " " Round(NumGet(this.seen, 20, "Float")) " " tokens.Length " " this.way
			for s in this.spots
				line .= " " Round(s.x, 1) "," Round(s.y, 1) "," Round(s.age, 2)
			this.Log(line), dm_Rest(10)
		}
		this.ended := A_TickCount, dm_Ai.Hold(""), dm_Ai.Note("coconut crab (" this.dodged " red spots)", A_TickCount - start)
		return 1
	}
}
