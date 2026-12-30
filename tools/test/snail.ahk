; 30 pretend seconds beside the Stump Snail: tokens fall at random, dm_Ai has to fetch them and stay off the rim, where the snail crawls
#NoTrayIcon
#Warn All, Off
#SingleInstance Off
OnError((e, *) => (FileAppend("FAIL snail: " e.Message " " e.Extra " (" e.Line ")`n", "*"), ExitApp()))
FwdKey := "w", LeftKey := "a", BackKey := "s", RightKey := "d", LookTime := 0, AiGreen := 0, AiSave := 0, AiNote := 0
AiField := {front: 0, side: 0, frontMax: 4, sideMax: 4, turn: 0, loot: 0, round: 1}, AiSpeed() => 7
#Include "%A_ScriptDir%\..\..\lib\AiWalk.ahk"
class dm_Vision {
	static Ready() => 1
}
Send(*) => 0
dm_GamePlace(*) => 0
windowX := windowY := windowWidth := windowHeight := 0
class World {
	static fallen := [], inside := 0, got := 0, far := 0, still := 0, looks := 0, next := 0
	static Look(ai, *) {
		ai.speed := AiSpeed(), ai.Count(), now := A_TickCount, this.looks++
		this.far := Max(this.far, Sqrt(ai.x ** 2 + ai.y ** 2)), this.still += (ai.keys = "")
		if (now > this.next) {
			turn := Random(0.0, 6.283), out := Random(0.0, 6.7), this.next := now + 700
			this.fallen.Push({x: out * Cos(turn), y: out * Sin(turn), until: now + 5000}), this.inside += (out < 5)
		}
		i := this.fallen.Length, list := []
		while i {
			t := this.fallen[i]
			if (Sqrt((t.x - ai.x) ** 2 + (t.y - ai.y) ** 2) < 1)
				this.got += (Sqrt(t.x ** 2 + t.y ** 2) < 5), this.fallen.RemoveAt(i)
			else if (now > t.until)
				this.fallen.RemoveAt(i)
			else
				list.Push({kind: "token", x: t.x, y: t.y, sure: 0.9, wide: 1})
			i--
		}
		return list
	}
}
dm_Ai.DefineProp("Look", {call: (ai, *) => World.Look(ai)})
Loop 3
	dm_Ai.Roam(10000)
end := Sqrt(dm_Ai.x ** 2 + dm_Ai.y ** 2), w := World
good := w.got > 0.6 * w.inside && w.far < 5.6 && w.still < 0.1 * w.looks && end < 0.5
FileAppend((good ? "PASS" : "FAIL") " snail: " w.got " of " w.inside " tokens, at most " Round(w.far, 1) " tiles from the middle, still in " w.still " of " w.looks " looks, ends " Round(end, 1) " from it`n", "*")
ExitApp
