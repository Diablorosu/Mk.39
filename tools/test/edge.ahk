; a pattern of 3 tiles near the edge of a pretend field, tokens lie on both sides of it: dm_Ai has to fetch tokens and still stay in the field. First with the AI's map of the field, then without it, for comparison
#NoTrayIcon
#Warn All, Off
#SingleInstance Off
OnError((e, *) => (FileAppend("FAIL edge: " e.Message " " e.Extra " (" e.Line ")`n", "*"), ExitApp()))
SetWorkingDir A_ScriptDir "\..\.."
FwdKey := "w", LeftKey := "a", BackKey := "s", RightKey := "d", LookTime := AwayTime := 0, AiGreen := 1, AiSave := 0, AiNote := 0
AiField := {front: 0, side: 0, frontMax: 9, sideMax: 14, turn: 0, loot: 0, round: 0, edge: 1}, AiSpeed() => 7
#Include "%A_ScriptDir%\..\..\lib\GroundLook.ahk"
#Include "%A_ScriptDir%\..\..\lib\EdgeLook.ahk"
#Include "%A_ScriptDir%\..\..\lib\AiWalk.ahk"
class dm_Vision {
	static edge := 1
	static Ready() => 1
	static Look(*) => World.Seen()
	static Field(spot, *) { ; back from the place in the picture to tiles; every eighth time something hides the ground
		down := 0.401426 + ATan((spot.y - 256) / (0.714 * 512)), ahead := 6.41 / Tan(down) - 12.4, right := (spot.x - 480) / (0.714 * 512) * 6.41 / Sin(down) * Cos(down - 0.401426)
		return Random(1, 8) = 1 ? 0 : Max(-4, Min(4, 2 * World.In(World.x + right, World.y + ahead)))
	}
}
GroundLook.DefineProp("Kind", {call: (*) => 0}) ; the colours can't tell, as in a third of the places in real pictures
Send(*) => 0
GetKeyState(*) => 0
dm_Walks() => 1
dm_GamePlace(*) => 1
Gdip_BitmapFromScreen(*) => 1
Gdip_DisposeImage(*) => 0
Gdip_UnlockBits(*) => 0
Gdip_LockBits(pBM, x, y, w, h, &stride, &scan, &data, *) => (stride := 3840, scan := data := 0)
Gdip_GetImageDimensions(pBM, &w, &h) => (w := 960, h := 512)
windowX := windowY := 0, windowWidth := 960, windowHeight := 512
class World {
	static In(x, y) => Min(14 - Abs(x), 9 - Abs(y))   ; tiles to the edge, below 0 outside
	static Begin(x, y) {
		this.x := x, this.y := y, this.at := 0, this.things := [], this.next := this.got := this.looks := this.out := this.far := 0
	}
	static Move() { ; a little slower than the AI believes, and a bit askew
		now := dm_QPC(), time := this.at ? Min(0.5, now - this.at) : 0, this.at := now, dm_Ai.Way(dm_Ai.keys, &x, &y)
		this.x += x * 6.6 * time + 0.15 * time, this.y += y * 6.6 * time
		i := this.things.Length
		while i {
			t := this.things[i], (Sqrt((t.x - this.x) ** 2 + (t.y - this.y) ** 2) < 1) ? (this.got++, this.things.RemoveAt(i)) : (now > t.until) ? this.things.RemoveAt(i) : 0
			i--
		}
	}
	static Seen() {
		dm_Rest(50), dm_Ai.Count(), now := dm_QPC(), list := [], this.looks++, this.out += this.In(this.x, this.y) < 0, this.far := Min(this.far, this.In(this.x, this.y))
		while (this.next < now)
			this.next := Max(this.next, now - 3) + 0.25, this.things.Push({x: Random(-20.0, 20.0), y: Random(-15.0, 15.0), until: now + 5})
		for t in this.things
			if (Abs(t.x - this.x) < 8 && Abs(t.y - this.y) < 6 && Random(1, 10) > 2)
				list.Push({kind: "token", sure: 0.7, right: t.x - this.x, ahead: t.y - this.y, x: 480, y: 250, w: 36, h: 36, wide: 1})
		return list
	}
}
dm_Ai.DefineProp("Correct", {call: (*) => 0}), Count := dm_Ai.GetOwnPropDesc("Count").call, dm_Ai.DefineProp("Count", {call: (ai) => (World.Move(), Count(ai))})
Trip(map, x, y) {
	dm_Vision.edge := map, World.Begin(x, y), dm_Ai.offX := dm_Ai.offY := 0, start := A_TickCount, n := 0
	while (A_TickCount - start < 12000) {
		dm_Ai.last := 0, dm_Ai.Detour(), dm_Ai.keys := "", n++
		way := [[3, 0], [0, 3], [-3, 0], [0, -3]][Mod(n, 4) + 1], World.x += way[1], World.y += way[2], dm_Rest(100)
	}
	return {out: 100 * World.out / World.looks, far: -World.far, got: World.got}
}
a := Trip(1, 11, 0), b := Trip(1, -11, -6), c := Trip(0, 11, 0), d := Trip(0, -11, -6)
say(r) => Round(r.out) "% of the looks outside, at most " Round(r.far, 1) " tiles, " r.got " tokens"
FileAppend((Max(a.out, b.out) <= 12 && Max(a.far, b.far) < 3 && Min(a.got, b.got) >= 2 ? "PASS" : "FAIL") " edge: with the map " say(a) "; " say(b) ". Without it " say(c) "; " say(d) "`n", "*")
ExitApp
