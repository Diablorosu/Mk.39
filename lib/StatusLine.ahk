; One line of the macro's log, "[12/28][20:15:03] Gathering: Pine Tree", and what Discord should make of it.
; set(name): the value of a setting.
class StatusLine {
	static rainbow := [0xFF3B30, 0xFF9500, 0xFFD60A, 0x34C759, 0x0A84FF, 0x5E5CE6, 0xBF5AF2], turn := 0

	__New(line) {
		at := InStr(line, "] "), this.line := line, this.whole := at ? SubStr(line, at + 2) : line
		parts := StrSplit(this.whole, ": ", , 2)
		this.state := (parts.Length = 2) ? parts[1] : "", this.about := parts.Length ? parts[parts.Length] : ""
		this.shown := StrReplace(StrReplace(SubStr(line, InStr(line, "]") + 1), "`t", "  "), "`r") ; the time stays, the date goes
	}

	Is(states*) {
		for one in states
			if (this.state = one)
				return true
		return false
	}
	Has(words*) {
		for one in words
			if InStr(this.whole, one)
				return true
		return false
	}

	; the colour of the frame, so that a glance at the channel tells how it goes
	Color(set) {
		if set("WebhookEasterEgg")
			return StatusLine.rainbow[StatusLine.turn := Mod(StatusLine.turn, StatusLine.rainbow.Length) + 1]
		if (this.Is("Disconnected", "You Died", "Failed", "Error", "Aborting", "Missing", "Canceling") || this.Has("Phantom", "No Balloon Convert"))
			return 0xE5342B ; something went wrong
		if this.Has("Tunnel Bear", "King Beetle", "Vicious Bee", "Snail", "Crab", "Mondo", "Commando")
			return 0x6C5CE7 ; a strong enemy
		if (this.Is("Placing", "Collecting", "Holding") || this.Has("Planter"))
			return 0x12B5E5
		if this.Is("Interrupted", "Reporting", "Warning")
			return 0xE0D341 ; worth a look
		if this.Is("Gathering")
			return 0x93DB6E
		if this.Is("Converting")
			return 0x8A6414
		if (this.Is("Boosted", "Looting", "Keeping", "Claimed", "Completed", "Collected", "Obtained") || this.Has("confirmed", "found"))
			return 0x14B814 ; something was gained
		if this.Is("Starting")
			return 0xF7A723
		if this.Is("Startup", "GUI", "Detected", "Closing", "Begin", "End")
			return 0xEDEDED
		return 0x30343A
	}

	; whether D is called for it
	Calls(set) {
		if (!set("criticalCheck") || !set("discordUID"))
			return false
		return (set("CriticalErrorPingCheck") && this.Is("Error")) || (set("DisconnectPingCheck") && this.Has("Disconnected"))
			|| (set("GameFrozenPingCheck") && this.Try() && Mod(this.Try(), 10) = 5) || (set("PhantomPingCheck") && this.Has("Phantom"))
			|| (set("UnexpectedDeathPingCheck") && this.Is("You Died")) || (set("EmergencyBalloonPingCheck") && this.Has("No Balloon Convert"))
			|| (set("PlanterSSCheck") && this.Is("Holding") && this.Has("Planter")) || (this.Is("Obtained") && this.Has("Amulet"))
	}
	; "Resetting: Character 5": the how-manyth reset in a row, else 0
	Try() => (this.Is("Resetting") && RegExMatch(this.about, "^Character (\d+)", &count)) ? Integer(count[1]) : 0

	; which picture goes with it: "game", "bag", "honey", "none"
	Picture(set) {
		if !set("ssCheck")
			return "none"
		if ((set("CriticalSSCheck") && this.Calls(set)) || (set("AmuletSSCheck") && this.Has("Amulet")) || (set("MachineSSCheck") && this.Is("Collected"))
			|| (set("BalloonSSCheck") && this.whole = "Converting: Balloon") || (set("ViciousSSCheck") && this.Has("Completed: Vicious Bee"))
			|| (set("DeathSSCheck") && this.Is("You Died")) || (this.Is("Detected") && this.Has("Night"))
			|| (set("PlanterSSCheck") && this.Is("Detected", "Screenshot", "Holding") && this.Has("Planter")) || (set("HoneySSCheck") && this.Leaders())
			|| (set("ssDebugging") && (this.Is("Placing", "Collecting", "Failed") || this.Has("Next Quest Step"))))
			return "game"
		if (set("HoneyUpdateSSCheck") && this.Is("Gathering") && !InStr(this.about, "Ended"))
			return "honey"
		if (set("HoneyUpdateSSCheck") && this.whole = "Converting: Backpack")
			return "both"
		return "none"
	}
	; the daily honey list goes to the channel for reports
	Leaders() => this.Has("Reporting: Daily Honey LB")

	; the message with honey and bag that is kept up to date goes on (1), ends (0), or stays as it is ("")
	Honey(set) {
		if !(set("ssCheck") && set("HoneyUpdateSSCheck"))
			return ""
		if ((this.Is("Gathering") && !InStr(this.about, "Ended")) || (this.Is("Converting") && !this.Has("Refreshed", "Emptied")))
			return 1
		return this.Is("Detected") ? "" : 0
	}

	; routine that "Hide small messages" keeps out of Discord
	Small() {
		if (this.Is("Error", "Warning", "Failed", "Missing", "Disconnected", "Canceling", "Closing", "Obtained", "Completed", "Defeated", "Killed", "Tested"
			, "Reporting", "Queue", "Paused", "Begin", "End") || InStr(this.state, "You Died"))
			return false
		if this.Is("Detected")
			return !(this.about ~= "i)Discord bot|Frozen|No Balloon Convert|Guiding Star")
		return !(this.Try() && Mod(this.Try(), 5) = 0) ; every fifth reset in a row: it may be stuck
	}
}
