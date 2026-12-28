; Walking a number of tiles while the speed changes. The game's speed is in studs a second, 4 studs to a tile, and buffs come and go on the way,
; so the speed is looked up again and again, and the distance is added up from it.
class Stride {
	static STUDS := 4
	static HOMESTRETCH := 30 ; milliseconds before the end from which the speed is read without a rest, to stop on the spot
	static HICCUP := 100 ; a longer gap between two readings means that the macro was paused or the PC hung

	; the speed without the gear bonus of Hasty Guard (10%) and Gifted Hasty Bee (15%), taken from the speed the player filled in.
	; That number shows which of them it holds: only a whole base speed gives it. Returns {bare, gear}: the real speed is bare * gear
	static Split(speed) {
		for gear in [1.265, 1.1, 1.15]
			if (Abs(speed / gear - Round(speed / gear)) < 0.005)
				return {bare: Round(speed / gear), gear: gear}
		return {bare: Round(speed), gear: 1}
	}

	; the speed with the buffs that are active. buffs: haste (0 to 10, how many times), coconut, bear, hastePlus, oil, smoothie (1 or 0)
	static Speed(own, buffs) => (own.bare + 10 * buffs.coconut + 4 * buffs.bear) * own.gear
		* (1 + buffs.haste / 10) * (1 + buffs.hastePlus) * (1 + 0.2 * buffs.oil) * (1 + 0.25 * buffs.smoothie)

	; comes back when this many tiles are walked.
	; look(): the speed now, or 0 when the game is gone, which ends the walk
	; watch(tiles): called after each reading; a true answer ends the walk.
	; others(&busy, &away): asked after each reading what else was done since the last one, in milliseconds: busy with the keys down, and away
	; from the path, which doesn't count
	static Go(tiles, look, watch := 0, others := (&busy, &away) => (busy := 0, away := 0)) {
		goal := tiles * this.STUDS, done := 0
		others(&busy, &away) ; what was before doesn't matter
		began := this.Clock(), speed := look(), at := this.Clock(), others(&busy, &away)
		if !speed
			return 0
		done += speed * Max(0, at - began - away) / 1000
		while (done < goal) {
			left := (goal - done) / speed * 1000
			if (left > this.HOMESTRETCH)
				this.Rest(Min(10, left - this.HOMESTRETCH))
			asked := this.Clock(), next := look(), now := this.Clock(), others(&busy, &away)
			if !next
				break
			passed := Max(0, now - at - away)
			if (passed > this.HICCUP + busy) ; count only the reading itself, and what was done with the keys down
				passed := Max(0, Min(passed, now - asked - away)) + busy
			done += (speed + next) / 2 * passed / 1000 ; the change came somewhere in between: count half of it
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
