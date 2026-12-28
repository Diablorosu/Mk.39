; Decides whether the macro has stopped working. It only counts seconds and knows no windows, so it can be tested without waiting.
;	dog := Watchdog(now), dog.Alive("main", now) at every sign of life, reason := dog.Look(now) every few seconds
class Watchdog {
	static patience := Map("main", 120, "watcher", 120, "messenger", 120, "game", 600)
	static reasons := Map("main", "Macro Unresponsive Timeout!", "watcher", "Background Script Timeout!", "messenger", "Status Script Timeout!", "game", "No Roblox Window Timeout!")
	; who has to be there: 0 when the macro is stopped, 1 paused, 2 playing
	static needed := [[], ["main", "messenger"], ["main", "watcher", "messenger", "game"]]
	state := 0

	__New(now) => this.Forgive(now)
	Forgive(now) => (this.seen := Map("main", now, "watcher", now, "messenger", now, "game", now), this.looked := now)
	Alive(who, now) => this.seen[who] := now

	; the reason to start again, or ""
	Look(now) {
		if (Abs(now - this.looked) > 60) ; the computer slept, or its clock was set: nobody could answer in that time
			this.Forgive(now)
		passed := now - this.looked, this.looked := now
		duty := Watchdog.needed[this.state + 1]
		for who in ["main", "watcher", "messenger", "game"] {
			busy := false
			for name in duty
				busy := busy || (name = who)
			if !busy
				this.seen[who] := Min(now, this.seen[who] + passed) ; time off doesn't count
			else if (now - this.seen[who] > Watchdog.patience[who])
				return Watchdog.reasons[who]
		}
		return ""
	}
}
