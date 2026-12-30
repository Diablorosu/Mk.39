class Stride {
	static STUDS := 4
	static HOMESTRETCH := 30
	static HICCUP := 100
	static Split(speed) {
		for gear in [1.265, 1.1, 1.15]
			if (Abs(speed / gear - Round(speed / gear)) < 0.005)
				return {bare: Round(speed / gear), gear: gear}
		if (dot := InStr(speed, "."))
			for gear in [1.265, 1.1, 1.15]
				if (Abs(speed - Round(speed / gear) * gear) <= 0.51 / 10 ** (StrLen(speed) - dot))
					return {bare: Round(speed / gear), gear: gear}
		return {bare: speed, gear: 1}
	}
	static Speed(own, buffs) => (own.bare + 10 * buffs.coconut + 4 * buffs.bear) * own.gear
		* (1 + buffs.haste / 10) * (1 + buffs.hastePlus) * (1 + 0.2 * buffs.oil) * (1 + 0.25 * buffs.smoothie)
	static Go(tiles, look, watch := 0, others := (&busy, &away) => (busy := 0, away := 0)) {
		goal := tiles * this.STUDS, done := 0
		others(&busy, &away)
		began := this.Clock(), speed := look(), at := this.Clock(), cost := at - began, others(&busy, &away)
		if !speed
			return 0
		done += speed * Max(0, at - began - away) / 1000
		while (done < goal) {
			left := (goal - done) / speed * 1000
			if (left <= Min(cost, this.HOMESTRETCH)) {
				while ((now := this.Clock()) - at < left)
					continue
				others(&busy, &away), done += speed * Max(0, now - at - away) / 1000 + 0.0001, at := now
				continue
			}
			if (left > this.HOMESTRETCH)
				this.Rest(Min(10, left - this.HOMESTRETCH))
			asked := this.Clock(), next := look(), now := this.Clock(), cost := now - asked, others(&busy, &away)
			if !next
				break
			passed := Max(0, now - at - away)
			if (passed > this.HICCUP + busy)
				passed := Max(0, Min(passed, now - asked - away)) + busy
			done += (speed + next) / 2 * passed / 1000
			speed := next, at := now
			if (watch && watch(done / this.STUDS))
				break
		}
		return done / this.STUDS
	}
	static Clock() {
		static perMs := (DllCall("QueryPerformanceFrequency", "Int64*", &rate := 0), rate / 1000)
		DllCall("QueryPerformanceCounter", "Int64*", &count := 0)
		return count / perMs
	}
	static Rest(ms) {
		DllCall("winmm\timeBeginPeriod", "UInt", 1)
		DllCall("Sleep", "UInt", Ceil(ms))
		DllCall("winmm\timeEndPeriod", "UInt", 1)
	}
}
