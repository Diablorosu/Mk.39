; What the background script notices in one picture of the game, once a second, and what it tells the others about it.
; It doesn't look or send by itself: `eyes` finds things in the picture and `tell` passes news on, so it can be tested without a game.
;	eyes.Sees(name): whether something of our own pictures is there: "you died", "guiding star", "pop star"
;	eyes.Bag(): 0 to 100;	eyes.IsNight();	eyes.StarField(): the field where a guiding star was announced, or ""
;	tell.Event(name, value) to the main script, tell.Line(text, kind) for its log, tell.Night(state) and tell.Report(...) to the others
class Observer {
	static nothing := {StingerCheck: 0, NightMemoryMatchCheck: 0, AnnounceGuidingStar: 0, EmergencyBalloonPingCheck: 0, ConvertBalloon: "Never"
		, ReconnectInterval: "", ReconnectHour: "", ReconnectMin: ""}
	playing := 2 ; 0 stopped, 1 paused, 2 playing
	doing := 0 ; what the macro is busy with, 1 for gathering

	__New(eyes, tell, now) {
		this.eyes := eyes, this.tell := tell, this.set := Observer.nothing
		this.reset := this.balloon := now ; the last reset of the character, the last time the balloon was converted
		this.night := NightWatch(), this.bags := []
	}

	; every check for itself: an error in one doesn't end the others. onError(e) hears about it
	Look(now, onError) {
		for check in ["Death", "GuidingStar", "PopStar", "Night_", "Bag", "Announcement", "Reconnect", "Balloon_"]
			try this.%check%(now)
			catch as e
				onError(e)
	}

	; the line stays on the screen for a while, and a reset looks much the same as a death
	death_ := 0
	Death(now) {
		if (now - this.reset <= 15 || now - this.death_ <= 10 || !this.eyes.Sees("you died"))
			return
		this.death_ := now
		this.tell.Event("died", 1), this.tell.Line("You Died")
	}

	; the boost of a guiding star among the buffs at the top. It counts as over after five looks without it
	star := {on: false, since: 0, missed: 0}
	GuidingStar(now) {
		if this.eyes.Sees("guiding star") {
			this.star.missed := 0
			if (!this.star.on && this.doing = 1)
				this.star.on := true, this.star.since := now, this.tell.Event("guiding star", 1), this.tell.Line("Detected: Guiding Star Active")
		} else if (this.star.on && now - this.star.since > 5 && ++this.star.missed >= 5)
			this.star.on := false, this.star.missed := 0, this.tell.Event("guiding star", 0)
	}

	; the counter of the pop star is there while it charges and goes while it works
	pop := {owned: false, works: false}
	PopStar(now) {
		counts := this.eyes.Sees("pop star")
		if (counts && !this.pop.owned)
			this.pop.owned := true, this.tell.Event("pop star ready", 1)
		if !this.pop.owned
			return
		works := !counts && (this.pop.works || this.doing = 1)
		if (works != this.pop.works)
			this.pop.works := works, this.tell.Event("pop star", works), this.tell.Report("pop star", works)
	}

	shownNight := 0
	Night_(now) {
		if !(this.set.StingerCheck || this.set.NightMemoryMatchCheck)
			return
		state := this.night.Take(this.eyes.IsNight(), now, &began)
		if began
			this.tell.Night(1, true), this.tell.Line("Detected: Night")
		if (state != this.shownNight)
			this.shownNight := state, this.tell.Night(state, false)
	}

	; the main script gets the reading itself and the average of the last six. The hourly report gets the average every sixth time
	lastBag := "", lastAverage := "", bagTurn := 0
	Bag(now) {
		bag := this.eyes.Bag()
		if (bag != this.lastBag)
			this.tell.Event("bag", this.lastBag := bag)
		this.bags.Push(bag)
		if (this.bags.Length > 6)
			this.bags.RemoveAt(1)
		sum := 0
		for one in this.bags
			sum += one
		average := Round(sum / this.bags.Length)
		if (Mod(this.bagTurn++, 6) = 0)
			this.tell.Report("bag", average)
		if (average != this.lastAverage)
			this.tell.Event("bag average", this.lastAverage := average)
	}

	; somebody's guiding star in a field, from the line at the bottom right
	announced := 0
	Announcement(now) {
		if (!this.set.AnnounceGuidingStar || now - this.announced < 10 || (field := this.eyes.StarField()) = "")
			return
		this.announced := now, this.tell.Line(field, 1)
	}

	; the reconnect at fixed times: from ReconnectHour:ReconnectMin on, every ReconnectInterval hours, in UTC
	reconnected := 0
	Reconnect(now) {
		if (this.playing != 2 || now - this.reconnected < 60 || !this.IsReconnectTime(now))
			return
		this.reconnected := now, this.tell.Line("Closing: Roblox, Daily Reconnect"), this.tell.Reconnect()
	}
	IsReconnectTime(now) {
		hour := this.set.ReconnectHour, minute := this.set.ReconnectMin, every := this.set.ReconnectInterval
		if !(IsNumber(hour) && IsNumber(minute) && IsNumber(every) && every > 0)
			return false
		if (Mod(now // 60, 60) != Number(minute))
			return false
		return Mod(Mod(now // 3600, 24) - Number(hour) + 24, 24) / every = Mod(Mod(now // 3600, 24) - Number(hour) + 24, 24) // every
	}

	; the balloon at the hive bursts after an hour: a warning every minute in the last quarter
	warned := 0
	Balloon_(now) {
		age := now - this.balloon
		if (!this.set.EmergencyBalloonPingCheck || this.set.ConvertBalloon = "Never" || age <= 2700 || age >= 3600 || now - this.warned <= 60)
			return
		this.warned := now, this.tell.Line("Detected: No Balloon Convert in " DurationFromSeconds(age, "m'm' ss's'"))
	}
}
