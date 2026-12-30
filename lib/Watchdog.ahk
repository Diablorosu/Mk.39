class Watchdog {
	static patience := Map("main", 120, "watcher", 120, "messenger", 120, "game", 600)
	static reasons := Map("main", "Macro Unresponsive Timeout!", "watcher", "Background Script Timeout!", "messenger", "Status Script Timeout!", "game", "No Roblox Window Timeout!")
	static needed := [[], ["main", "messenger"], ["main", "watcher", "messenger", "game"]]
	state := 0
	__New(now) => this.Forgive(now)
	Forgive(now) => (this.seen := Map("main", now, "watcher", now, "messenger", now, "game", now), this.looked := now)
	Alive(who, now) => this.seen[who] := now
	Look(now) {
		if (Abs(now - this.looked) > 60)
			this.Forgive(now)
		passed := now - this.looked, this.looked := now
		duty := Watchdog.needed[this.state + 1]
		for who in ["main", "watcher", "messenger", "game"] {
			busy := false
			for name in duty
				busy := busy || (name = who)
			if !busy
				this.seen[who] := Min(now, this.seen[who] + passed)
			else if (now - this.seen[who] > Watchdog.patience[who])
				return Watchdog.reasons[who]
		}
		return ""
	}
}
