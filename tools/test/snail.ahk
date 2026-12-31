; 30 pretend seconds beside the Stump Snail: tokens fall at random, dm_Ai has to fetch them and stay off the rim, where the snail crawls.
; The character really walks a quarter further than the AI believes and is pushed ahead, as in the game: only the door behind the field tells
#NoTrayIcon
#Warn All, Off
#SingleInstance Off
OnError((e, *) => (FileAppend("FAIL snail: " e.Message " " e.Extra " (" e.Line ")`n", "*"), ExitApp()))
FwdKey := "w", LeftKey := "a", BackKey := "s", RightKey := "d", LookTime := 0, AiGreen := 0, AiSave := 0, AiNote := 0
AiField := {front: 0, side: 0, frontMax: 4, sideMax: 4, turn: 0, loot: 0, round: 2}, AiSpeed() => 7
#Include "%A_ScriptDir%\..\..\lib\AiWalk.ahk"
class dm_Vision {
	static Ready() => 1
}
Send(*) => 0
dm_GamePlace(*) => 1
windowX := windowY := 0, windowWidth := 640, windowHeight := 339
; a wall with the door in it, as seen from the real place. Every row of the picture is the same one
Gdip_GetImageDimensions(p, &w, &h) => (w := 640, h := 339)
Gdip_LockBits(p, x, y, w, h, &stride, &scan, &data, *) => (stride := 0, scan := World.Wall(), data := 0)
Gdip_UnlockBits(*) => 0
Gdip_BitmapFromScreen(*) => 1
Gdip_DisposeImage(*) => 0
class World {
	static fallen := [], inside := 0, got := 0, far := 0, still := 0, looks := 0, next := 0, x := 0, y := 0, wasX := 0, wasY := 0, hidden := 0, row := Buffer(2560)
	static Wall() {
		wide := 339/(2.53 - 0.103*this.y), left := 320 + wide*(0.095 - this.x/18) - wide/2
		Loop 640
			NumPut("UInt", (!this.hidden && A_Index > left && A_Index <= left + wide) ? 0xFF555A5E : 0xFF90BED5, this.row, (A_Index - 1)*4)
		return this.row.Ptr
	}
	static Move(ai, *) {
		this.x += (ai.x - this.wasX)*1.25, this.y += (ai.y - this.wasY)*1.25 + (ai.keys != "")*0.02, this.wasX := ai.x, this.wasY := ai.y
	}
	static ByDoor(ai, picture) {
		RealByDoor(ai, picture), this.wasX := ai.x, this.wasY := ai.y
	}
	static Look(ai, *) {
		ai.speed := AiSpeed(), ai.Count(), now := A_TickCount, this.looks++
		this.Move(ai), ai.ByDoor(1)
		this.far := Max(this.far, Sqrt(this.x ** 2 + this.y ** 2)), this.still += (ai.keys = "")
		if (now > this.next) {
			turn := Random(0.0, 6.283), out := Random(0.0, 6.7), this.next := now + 700
			this.fallen.Push({x: out * Cos(turn), y: out * Sin(turn), until: now + 5000}), this.inside += (out < 5)
		}
		i := this.fallen.Length, list := []
		while i {
			t := this.fallen[i]
			if (Sqrt((t.x - this.x) ** 2 + (t.y - this.y) ** 2) < 1)
				this.got += (Sqrt(t.x ** 2 + t.y ** 2) < 5), this.fallen.RemoveAt(i)
			else if (now > t.until)
				this.fallen.RemoveAt(i)
			else
				list.Push({kind: "token", x: t.x - this.x + ai.x, y: t.y - this.y + ai.y, sure: 0.9, wide: 1})
			i--
		}
		return list
	}
}
RealByDoor := dm_Ai.GetOwnPropDesc("ByDoor").call, dm_Ai.DefineProp("ByDoor", {call: (ai, picture) => World.ByDoor(ai, picture)}), dm_Ai.DefineProp("Correct", {call: (ai, *) => World.Move(ai)})
dm_Ai.DefineProp("Look", {call: (ai, *) => World.Look(ai)})
Loop 3
	dm_Ai.Roam(10000)
w := World, end := Sqrt(w.x ** 2 + w.y ** 2)
good := w.got > 0.6 * w.inside && w.far < 6 && w.still < 0.1 * w.looks && end < 1
FileAppend((good ? "PASS" : "FAIL") " snail: " w.got " of " w.inside " tokens, at most " Round(w.far, 1) " tiles from the middle, still in " w.still " of " w.looks " looks, ends " Round(end, 1) " from it`n", "*")
w.hidden := 1, dm_Ai.Roam(5000), x := w.x, y := w.y, dm_Ai.Roam(3000), gone := Sqrt((w.x - x) ** 2 + (w.y - y) ** 2)
FileAppend((gone < 0.1 ? "PASS" : "FAIL") " snail: without the door in sight it walks " Round(gone, 1) " tiles`n", "*")
ExitApp
