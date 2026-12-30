HealthBars(right := 0) {
	static shot := 0, green := 0, red := 0, LEFT := 0x1FE744, GONE := 0x6B131A
	if !green
		green := Block(LEFT), red := Block(GONE)
	dm_GameFront(), dm_GamePlace()
	BossHealth.widest := 0, bars := [], w := right ? windowWidth // 2 : windowWidth, h := windowHeight
	if (w < 50 || h < 50)
		return bars
	if (!shot || shot.width != w || shot.height != h)
		shot := Shot_(w, h)
	shot.Take(windowX + windowWidth - w, windowY)
	for piece in [green, red]
		while (bars.Length < 40 && shot.Find(piece, &x, &y)) {
			full := Along(x, y, LEFT), all := full + Along(x + full, y, GONE), tall := 1
			while (y + tall < h && (colour := shot.Color(x, y + tall)) = LEFT || y + tall < h && colour = GONE)
				tall++
			bars.Push(Round(100 * full / all, 2)), BossHealth.widest := Max(BossHealth.widest, all)
			Loop tall
				DllCall("RtlZeroMemory", "Ptr", shot.pixels + ((y + A_Index - 1) * w + x) * 4, "UPtr", all * 4)
		}
	return bars
	Along(x, y, colour) {
		n := 0
		while (x + n < w && shot.Color(x + n, y) = colour)
			n++
		return n
	}
	Block(colour) {
		dots := Buffer(16)
		Loop 4
			NumPut("UInt", 0xFF000000 | colour, dots, 4 * A_Index - 4)
		return {pixels: dots.Ptr, memory: dots, width: 1, height: 4}
	}
}
Shot_(w, h) => Shot(w, h)
class BossHealth {
	static widest := 0
	__New(kind) {
		this.kind := kind, this.health := (Input%kind%Health > 0) ? Input%kind%Health : 100, this.since := A_TickCount, this.began := A_TickCount
		this.next := A_TickCount + 60000
	}
	Minutes => (A_TickCount - this.began) / 60000
	Look() {
		global InputSnailHealth, InputChickHealth
		if (A_TickCount < this.next)
			return
		this.next := A_TickCount + 60000
		seen := []
		Loop 5
			for percent in HealthBars()
				if (percent > 0 && percent < 100)
					seen.Push(percent)
		now := 0
		for percent in seen
			if (!now || Abs(percent - this.health) < Abs(now - this.health))
				now := percent
		lost := this.health - now, minutes := (A_TickCount - this.since) / 60000
		if (!now || lost < 2.5)
			return
		left := now / (lost / minutes)
		dm_setStatus("Detected", "Health`nBoss: " this.kind "`nHealth: " Round(now, 1) "%, " Round(this.health, 1) "% before`nLoses " Round(lost / minutes, 2) "% a minute"
			. "`nDefeated in about " (left >= 60 ? Floor(left / 60) " hours " : "") Round(Mod(left, 60)) " minutes`nFighting for " Round(this.Minutes) " minutes")
		Input%this.kind%Health := this.health := now, this.since := A_TickCount
		IniWrite now, "settings\dm_config.ini", "Collect", "Input" this.kind "Health"
	}
	Over() {
		global InputSnailHealth, InputChickHealth
		Input%this.kind%Health := 100.0
		IniWrite 100.0, "settings\dm_config.ini", "Collect", "Input" this.kind "Health"
	}
}
