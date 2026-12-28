; Whether it is night in the game, from the colour of the grass: at night a field and the lawn at the hives each have one dark green that
; hardly changes. Measured in our own pictures: at night 27 to 66 of every 100 dots have it, by day never more than 1.
class NightSky {
	static field := [17, 71, 29], lawn := [24, 72, 32], near := 6

	; the share, in percent, of the lower half of the game that has the green of the night. shot: a picture of the whole game
	static Share(shot) {
		top := shot.height // 2, bottom := shot.height - 90, seen := onField := onLawn := 0 ; below that are the game's own buttons
		y := top
		while (y < bottom) {
			at := shot.pixels + y * shot.width * 4, stop := at + shot.width * 4
			while (at < stop) {
				color := NumGet(at, "UInt"), r := (color >> 16) & 255, g := (color >> 8) & 255, b := color & 255
				if (g >= 65 && g <= 78) {
					onField += (Abs(r - 17) <= 6 && Abs(g - 71) <= 6 && Abs(b - 29) <= 6)
					onLawn += (Abs(r - 24) <= 6 && Abs(g - 72) <= 6 && Abs(b - 32) <= 6)
				}
				seen++, at += 48 ; every twelfth dot is plenty
			}
			y += 12
		}
		return seen ? Max(onField, onLawn) * 100 / seen : 0
	}
	static Is(shot) => this.Share(shot) >= 8
}

; One look can be wrong. Night counts after several looks that agree, and then holds for as long as a night in the game lasts
class NightWatch {
	static sure := 6, lasts := 300
	hints := 0, since := 0

	; look: whether this picture looks like night. Returns 0 day, 1 night, 2 perhaps. began: true at the moment when a night is found
	Take(look, now, &began := false) {
		began := false
		if (this.since && now >= this.since && now - this.since < NightWatch.lasts)
			return 1
		this.hints := look ? this.hints + 1 : Max(0, this.hints - 2)
		if (this.hints < NightWatch.sure)
			return (this.hints > 1) ? 2 : 0
		this.hints := 0, this.since := now, began := true
		return 1
	}
}
