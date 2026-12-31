; 45 pretend seconds of the Coconut Crab: the field, red spots, claws and the crab's bar are drawn as the game shows them, and dm_Crab has to see and dodge them and fetch tokens
; crab.ahk [folder for pictures]
#NoTrayIcon
#Warn All, Off
#SingleInstance Off
OnError((e, *) => (FileAppend("FAIL crab: " e.Message " " e.Extra " (" e.Line ")`n", "*"), ExitApp()))
SetWorkingDir A_ScriptDir "\..\.."
FwdKey := "w", LeftKey := "a", BackKey := "s", RightKey := "d", LookTime := 0, AiGreen := 0, AiSave := 0, AiNote := 0
AiField := {front: 0, side: 0, frontMax: 10, sideMax: 14, turn: 0, loot: 1, round: 0}, AiSpeed() => 7
#Include "%A_ScriptDir%\..\..\lib\Drawing.ahk"
#Include "%A_ScriptDir%\..\..\lib\Vision.ahk"
#Include "%A_ScriptDir%\..\..\lib\AiWalk.ahk"
#Include "%A_ScriptDir%\..\..\lib\CrabMind.ahk"
Send(*) => 0
dm_GamePlace(*) => 0
windowX := windowY := 0, windowWidth := 960, windowHeight := 509, Gdip_Startup(), SetWinDelay(-1)
class World {
	static x := 4, y := -5, at := 0, spots := [], tokens := [], nut := 0, next := 2, phase := 0, wait := 1.5, jabs := 0, crab := 0, away := 1, arm := 0 ; arm: the claws come from the left or right one
	static fell := 0, hit := 0, clawed := 0, struck := 0, got := 0, thrown := 0, out := 0, looks := 0, wrong := 0, brush := Map(), kept := 0, shown := 0, right := 0
	static Move() { ; by the keys held, a little slower than the AI believes
		now := dm_QPC(), time := this.at ? Min(0.5, now - this.at) : 0, this.at := now, dm_Ai.Way(dm_Ai.keys, &x, &y)
		this.x += x * 6.6 * time, this.y += y * 6.6 * time, this.out += (Abs(this.x) > 15.3 || Abs(this.y) > 10.8), this.wait -= time
		i := this.spots.Length
		while i {
			s := this.spots[i], s.age += time
			if (s.age > 1.6 && !s.HasOwnProp("fell")) ; the game judges it 0.3 seconds before the spot is gone
				s.fell := 1, this.fell++, this.hit += (Sqrt((s.x - this.x) ** 2 + (s.y - this.y) ** 2) < 5.3)
			if (s.age > 1.93)
				this.spots.RemoveAt(i)
			i--
		}
		i := this.tokens.Length
		while i {
			t := this.tokens[i], t.age += time
			if (Sqrt((t.x - this.x) ** 2 + (t.y - this.y) ** 2) < 1)
				this.got++, this.tokens.RemoveAt(i)
			else if (t.age > 7)
				this.tokens.RemoveAt(i)
			i--
		}
		if ((this.next -= time) < 0)
			this.next := 0.8, this.thrown++, this.tokens.Push({x: Random(-14.0, 14.0), y: Random(-9.0, 0.0), age: 0})
		if (this.phase != 6 && !Mod(this.phase, 2))
			this.crab += Max(-9 * time, Min(9 * time, this.x - this.crab))
		if (Mod(this.phase, 2) = 0 && this.wait < 0)
			this.phase++, this.jabs := this.nut := 0, this.away := (this.x > this.crab) ? -1 : 1, this.arm := Random(0, 1) ? 3.5 : -3.5
		else if (this.phase = 7 && this.wait < 0) {
			if (++this.nut > 8)
				this.phase := 1, this.jabs := 0
			else
				this.spots.Push({x: (this.nut = 1) ? this.x : Random(-14.0, 14.0), y: (this.nut = 1) ? this.y : Random(-9.5, 9.5), age: 0}), this.wait := 1.06
		} else if (this.phase < 7 && Mod(this.phase, 2) && this.wait < 0) {
			if (++this.jabs > 7)
				this.phase++, this.wait := (this.phase = 6) ? 2.4 : 1.8
			else
				this.struck++, this.clawed += (Abs(this.x - this.crab - this.arm - (Mod(this.jabs, 2) ? 0 : this.away * 0.9 * (11 - this.y))) < 2.6), this.wait := 0.24
		}
	}
	static Draw() {
		view := Gdip_CreateBitmap(960, 509), g := Gdip_GraphicsFromImage(view), Gdip_GraphicsClear(g, 0xFF2A5F9E)
		Ground(-15, -10.5, 15, 10.5, 0xFF2A9440), Shape([[-15, -10.5, 0], [15, -10.5, 0], [15, -10.5, -5], [-15, -10.5, -5]], 0xFF244E07)
		Loop 21 {
			row := A_Index
			Loop 30
				Ground(px := A_Index - 15.8 + Mod(row, 2) * 0.3, py := row - 11.3, px + 0.55, py + 0.6, 0xFFE6EEDD)
		}
		for s in this.spots {
			rim := []
			Loop 28
				rim.Push([s.x + 5.1 * Cos(A_Index * 0.2244), s.y + 5.1 * Sin(A_Index * 0.2244), 0])
			Shape(rim, (Round(255 * Min(1, 0.12 + s.age / 1.93 * 0.88)) << 24) | 0xEB0505)
		}
		if (Mod(this.phase, 2) && this.phase < 7)
			lean := Mod(this.jabs, 2) ? 0 : this.away * 0.9 * 20, Shape([[(mid := this.crab + this.arm) - 2.2, 10, 1], [mid + 2.2, 10, 1], [mid + 2.2 + lean, -10, 1], [mid - 2.2 + lean, -10, 1]], 0xFF96A0AF)
		Place(this.crab, 11, 7, &u, &v), Gdip_FillRectangle(g, Ink(0xFF1FE744), u - 20, v, 40, 6)
		Place(this.x, this.y, 1, &u, &v), Gdip_FillEllipse(g, Ink(0xFFF0F0F0), u - 18, v - 16, 36, 36), Gdip_DeleteGraphics(g)
		return view
		Place(x, y, up, &u, &v) => (a := y - this.y + 12.4, far := a * Cos(0.4014) + (6.41 - up) * Sin(0.4014), u := 480 + (x - this.x) / Max(1, far) * 363.4, v := 254.5 + ((6.41 - up) * Cos(0.4014) - a * Sin(0.4014)) / Max(1, far) * 363.4)
		Ground(x, y, X_, Y_, color) => Shape([[x, y, 0], [X_, y, 0], [X_, Y_, 0], [x, Y_, 0]], color)
		Ink(color) => this.brush.Has(color) ? this.brush[color] : this.brush[color] := Gdip_BrushCreateSolid(color)
		Shape(corners, color) {
			dots := Buffer(8 * corners.Length)
			for c in corners
				Place(c[1], c[2], c[3], &u, &v), NumPut("Float", u, "Float", v, dots, 8 * A_Index - 8)
			brush := Gdip_BrushCreateSolid(color), DllCall("gdiplus\GdipFillPolygon", "Ptr", g, "Ptr", brush, "Ptr", dots, "Int", corners.Length, "Int", 0), Gdip_DeleteBrush(brush)
		}
	}
	static Look(least := 0) { ; as dm_Vision.Look: tokens the camera shows
		list := []
		for t in this.tokens
			if (Abs(t.x - this.x) < 14 && t.y > this.y - 6)
				list.Push({kind: "token", x: 480, y: 300, w: 28, h: 28, sure: 0.8, right: t.x - this.x + Random(-0.2, 0.2), ahead: t.y - this.y + Random(-0.2, 0.2), wide: 1})
		return list
	}
}
Gdip_BitmapScreen(*) {
	World.Move(), view := World.Draw(), World.looks++
	if (A_Args.Length && Mod(World.looks, 40) = 0)
		Gdip_SaveBitmapToFile(view, A_Args[1] "\crab " Format("{:03}", World.looks) ".png")
	return view
}
; the picture comes from the pretend fight instead of the screen
Look(ai, *) {
	ai.speed := AiSpeed(), view := Gdip_BitmapScreen(), ai.Count(), ai.Correct(view), ai.pBM := view, list := World.Look()
	for t in list
		t.x := ai.x + t.right, t.y := ai.y + t.ahead
	return list
}
dm_Ai.DefineProp("Look", {call: Look})
; what is seen against what is there, at the end of every look
See := dm_Crab.GetOwnPropDesc("See").Call
Checked(crab, view, x, y) {
	done := See(crab, view, x, y), w := World
	for s in w.spots
		if (s.age > 0.7 && s.age < 2 && s.y > w.y - 5 && Abs(s.x - w.x) < 12) {
			w.shown++
			for t in crab.spots
				if (Sqrt((t.x - s.x) ** 2 + (t.y - s.y) ** 2) < 3) {
					w.right++
					break
				}
		}
	if (done && (Abs(x - crab.middle.x - w.x) > 2 || Abs(y - crab.middle.y - w.y) > 2))
		w.wrong++
	return done
}
dm_Crab.DefineProp("See", {call: Checked})
done := dm_Crab.Fight(45000), w := World
good := done && w.fell > 6 && w.hit <= Max(1, 0.15 * w.fell) && w.right > 0.8 * w.shown && w.wrong < 0.1 * w.looks && !w.out && w.got && w.clawed < 0.2 * w.struck && !dm_Ai.keys
FileAppend((good ? "PASS" : "FAIL") " crab: hit by " w.hit " of " w.fell " coconuts and " w.clawed " of " w.struck " claws, " w.got " of " w.thrown " tokens, saw " w.right " of " w.shown " red spots, "
	. "wrong about its place in " w.wrong " of " w.looks " looks, over the edge in " w.out "`n", "*")
ExitApp
