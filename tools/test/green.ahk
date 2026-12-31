; 50 pretend seconds in a field: tokens lie 5 seconds, green dots (small stars, large coconuts) land 4 seconds after they show. dm_Ai has to stand in them at that moment, and first of all leave red spots before they strike (1.5 seconds). Bubbles lie about too: it goes to them when no token is there
#NoTrayIcon
#Warn All, Off
#SingleInstance Off
OnError((e, *) => (FileAppend("FAIL green: " e.Message " " e.Extra " (" e.Line ")`n", "*"), ExitApp()))
FwdKey := "w", LeftKey := "a", BackKey := "s", RightKey := "d", LookTime := 0, AiGreen := 1, AiSave := 0, AiNote := 0
AiField := {front: 0, side: 0, frontMax: 9, sideMax: 12, turn: 0, loot: 0, round: 0}, AiSpeed() => 7
#Include "%A_ScriptDir%\..\..\lib\AiWalk.ahk"
class dm_Vision {
	static Ready() => 1
}
Send(*) => 0
dm_GamePlace(*) => 1
Gdip_BitmapFromScreen(*) => 1
Gdip_DisposeImage(*) => 0
windowX := windowY := 0, windowWidth := 640, windowHeight := 339
class World {
	static things := [], next := 0, nextRed := 0, green := 0, caught := 0, reach := 0, tokens := 0, got := 0, red := 0, hit := 0, bubbles := 0, popped := 0, nextBubble := 0, bad := 0
	static Look(ai, *) {
		ai.speed := AiSpeed(), dm_Rest(90), ai.Count(), now := A_TickCount
		if (now > this.next) {
			this.next := now + 900, k := Random(1, 12), wide := (k = 1) ? 2.1 : (k = 2) ? 5 : 1, x := Random(-12.0, 12.0), y := Random(-9.0, 9.0)
			this.things.Push({kind: k < 3 ? "star" : "token", x: x, y: y, wide: wide, until: now + (k < 3 ? 4000 : 5000)})
			if (k < 3)
				this.green++, this.reach += Sqrt((x - ai.x)**2 + (y - ai.y)**2) < 24
			else
				this.tokens++
		}
		if (now > this.nextBubble)
			this.nextBubble := now + 3000, this.bubbles++, this.things.Push({kind: "bubble", x: Random(-11.0, 11.0), y: Random(-8.0, 8.0), wide: 4, until: now + 12000})
		if (now > this.nextRed)
			this.nextRed := now + 5000, this.red++, this.things.Push({kind: "spike", x: ai.x + Random(-1.0, 1.0), y: ai.y + Random(-1.0, 1.0), wide: 4, until: now + 1500})
		i := this.things.Length, list := []
		while i {
			t := this.things[i], away := Sqrt((t.x - ai.x)**2 + (t.y - ai.y)**2)
			if (now > t.until)
				this.caught += (t.kind = "star" && away < t.wide/2), this.hit += (t.kind = "spike" && away < 2), this.things.RemoveAt(i)
			else if (t.kind = "token" && away < 1)
				this.got++, this.things.RemoveAt(i)
			else if (t.kind = "bubble" && away < 1.9)
				this.popped++, this.things.RemoveAt(i)
			else if (Random(1, 10) > 2)
				list.Push({kind: t.kind, x: t.x + Random(-0.15, 0.15), y: t.y + Random(-0.15, 0.15), sure: 0.7, wide: t.wide})
			i--
		}
		return list
	}
}
dm_Ai.DefineProp("Look", {call: (ai, *) => World.Look(ai)}), dm_Ai.DefineProp("Correct", {call: (*) => 0})
Loop 2
	dm_Ai.Roam(25000)
w := World
FileAppend((w.caught >= 0.35*w.green && w.got >= 0.25*w.tokens && w.hit <= 0.1*w.red && w.popped >= 0.3*w.bubbles ? "PASS" : "FAIL") " green: in " w.caught " of " w.green " green dots when they landed, " w.got " of " w.tokens " tokens, " w.popped " of " w.bubbles " bubbles, hit by " w.hit " of " w.red " red spots`n", "*")
ExitApp
