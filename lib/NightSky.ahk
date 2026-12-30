class NightSky {
	static field := [17, 71, 29], lawn := [24, 72, 32], near := 6
	static Share(shot) {
		top := shot.height // 2, bottom := shot.height - 90, seen := onField := onLawn := 0
		y := top
		while (y < bottom) {
			at := shot.pixels + y * shot.width * 4, stop := at + shot.width * 4
			while (at < stop) {
				color := NumGet(at, "UInt"), r := (color >> 16) & 255, g := (color >> 8) & 255, b := color & 255
				if (g >= 65 && g <= 78) {
					onField += (Abs(r - 17) <= 6 && Abs(g - 71) <= 6 && Abs(b - 29) <= 6)
					onLawn += (Abs(r - 24) <= 6 && Abs(g - 72) <= 6 && Abs(b - 32) <= 6)
				}
				seen++, at += 48
			}
			y += 12
		}
		return seen ? Max(onField, onLawn) * 100 / seen : 0
	}
	static Is(shot) => this.Share(shot) >= 8
}
class NightWatch {
	static sure := 6, lasts := 300
	hints := 0, since := 0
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
