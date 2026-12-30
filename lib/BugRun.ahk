class BugRun {
	static Bugs := Map(
		"Ladybugs", {minutes: 5, name: "Ladybug", shown: "Ladybugs", wish: ["Riley"]},
		"RhinoBeetles", {minutes: 5, name: "Rhino Beetle", shown: "Rhino Beetles", wish: ["Bucko"]},
		"Spider", {minutes: 30, name: "Spider", shown: "Spider", wish: []},
		"Mantis", {minutes: 20, name: "Mantis", shown: "Mantis", wish: ["Bucko"]},
		"Scorpions", {minutes: 20, name: "Scorpion", shown: "Scorpions", wish: ["Riley"]},
		"Werewolf", {minutes: 60, name: "Werewolf", shown: "Werewolf", wish: []})
	static Stops := [
		{field: "Spider", kinds: ["Spider"], bees: 5, rest: 20, seconds: 40, count: 1, loot: [6, 3, 0, 9], on: 1, done: Map("Spider", 0)},
		{field: "Strawberry", kinds: ["Ladybugs"], bees: 5, rest: 5, seconds: 20, count: 2, loot: [3, 8, 9, 5], on: 1, sure: 1, done: Map()},
		{field: "Mushroom", kinds: ["Ladybugs"], bees: 0, rest: 5, seconds: 20, count: 1, loot: [5, 6, 5, 4], done: Map()},
		{field: "Clover", kinds: ["Ladybugs", "RhinoBeetles"], bees: 0, rest: 10, seconds: 25, count: 2, loot: [6, 4, 8, 7], on: 1, sure: 1, still: 1, done: Map("Ladybugs", 0)},
		{field: "Blue Flower", kinds: ["RhinoBeetles"], bees: 0, rest: 5, seconds: 30, count: 1, loot: [4, 5, 7, 2], done: Map("RhinoBeetles", 5)},
		{field: "Bamboo", kinds: ["RhinoBeetles"], bees: 5, rest: 10, seconds: 30, count: 2, loot: [5, 3, 9, 9], done: Map("RhinoBeetles", 10)},
		{field: "Pineapple", kinds: ["Mantis", "RhinoBeetles"], bees: 10, rest: 20, seconds: 60, count: 2, pace: 1, loot: [10, 5, 5, 9], done: Map("RhinoBeetles", 0, "Mantis", 15)},
		{field: "Pumpkin", kinds: ["Werewolf"], bees: 15, rest: 20, seconds: 60, count: 1, pace: 1, late: 6, loot: [8, 5, 8, 8], done: Map("Werewolf", 0)},
		{field: "Pine Tree", kinds: ["Mantis"], bees: 15, rest: 20, seconds: 60, count: 2, pace: 2, loot: [10, 5, 10, 10], done: Map("Mantis", 0)},
		{field: "Rose", kinds: ["Scorpions"], bees: 15, rest: 20, seconds: 45, count: 2, pace: 2, into: [6.5, -4.5], loot: [7, 7, 8, 8], done: Map("Scorpions", 0)}]
	static Wanted(kind) {
		if (Bugrun%kind%Check || Quest%kind% || RileyAll)
			return 1
		for giver in this.Bugs[kind].wish
			if %giver%%kind%
				return 1
		return 0
	}
	static Rest(kind) => Round(this.Bugs[kind].minutes * 60 * dm_RespawnShare())
	static Due(kind) => this.Wanted(kind) && nowUnix() - LastBugrun%kind% > Floor((this.Bugs[kind].minutes * 60 + 30) * dm_RespawnShare())
	static Note(kind, when := nowUnix()) {
		global LastBugrunLadybugs, LastBugrunRhinoBeetles, LastBugrunSpider, LastBugrunMantis, LastBugrunScorpions, LastBugrunWerewolf
		IniWrite LastBugrun%kind% := when, "settings\dm_config.ini", "Collect", "LastBugrun" kind
	}
	static DueAt(stop) {
		if (HiveBees < stop.bees)
			return 0
		for kind in stop.kinds
			if this.Due(kind)
				return 1
		return 0
	}
	static Shown(stop) {
		names := ""
		for kind in stop.kinds
			if this.Wanted(kind)
				names .= (names = "" ? "" : " / ") this.Bugs[kind].shown
		return names (names = stop.field ? "" : " (" stop.field ")")
	}
	static Visit(stop, here := 0) {
		won := 0, shown := this.Shown(stop), names := "", longest := 0
		for kind in stop.kinds
			names .= (names = "" ? "" : "|") this.Bugs[kind].name, longest := Max(longest, this.Rest(kind))
		Loop 2 {
			if !here {
				dm_Reset(1, Max(0, Min(stop.rest, 50 - HiveBees)) * 1000)
				dm_setStatus("Traveling", shown)
				dm_gotoField(stop.field)
				if stop.HasOwnProp("into")
					Sprinklers.Step(stop.into[2], 0), Sprinklers.Step(0, stop.into[1])
			}
			here := 0
			found := this.Seen(3)
			if !found {
				left := dm_MobBack(names, longest)
				if (left >= longest - 20 && left)
					won := 1
				else if (left && stop.kinds.Length = 1 && this.Bugs[stop.kinds[1]].minutes > 5) {
					this.Note(stop.kinds[1], nowUnix() + left - longest)
					return !dm_NightInterrupt()
				}
				else if (left || (stop.HasOwnProp("sure") && !youDied))
					won := 1
				else if stop.HasOwnProp("late")
					found := this.Seen(stop.late)
			}
			if found {
				dm_setStatus("Attacking", shown)
				won := this.Fight(stop)
			}
			if (won || dm_NightInterrupt())
				break
		}
		if (!won && dm_NightInterrupt())
			return 0
		for kind, below in stop.done
			if (!below || HiveBees < below)
				this.Note(kind)
		if won
			dm_CountUp("BugKills", stop.count)
		if (won && this.Loots(stop) && !dm_NightInterrupt()) {
			dm_setStatus("Looting", shown), this.Tool(1), dm_PickUp(stop.loot), this.Tool(0)
		}
		return !dm_NightInterrupt()
	}
	static Seen(seconds) {
		end := A_TickCount + seconds * 1000
		Loop {
			if HealthBars().Length
				return 1
			Sleep 150
		} until A_TickCount > end
		return 0
	}
	static Fight(stop) {
		dm_SendInput "{" RotUp " 4}"
		this.Tool(1)
		won := dm_FightMobs(stop.seconds, !stop.HasOwnProp("still"), stop.HasOwnProp("pace") ? stop.pace : 0)
		dm_SendInput "{" RotDown " 4}"
		Sleep 500
		this.Tool(0)
		return won
	}
	static Tool(use) {
		if !use
			Click "Up"
		else if !DisableToolUse
			Click "Down"
	}
	static Loots(stop) {
		for kind in stop.kinds
			if (this.Wanted(kind) && Bugrun%kind%Loot)
				return 1
		return 0
	}
	static Cross(from, to) {
		a := Flight.OnFoot.Has(from) ? Flight.OnFoot[from] : Flight.Places[from], b := Flight.OnFoot.Has(to) ? Flight.OnFoot[to] : Flight.Places[to]
		turned := a[3] * 0.785398, east := b[1] - a[1], north := b[2] - a[2]
		right := east * Cos(turned) - north * Sin(turned), ahead := east * Sin(turned) + north * Cos(turned)
		both := Min(Abs(right), Abs(ahead)), side := right < 0 ? LeftKey : RightKey, on := ahead < 0 ? BackKey : FwdKey, code := ""
		if (Abs(Abs(right) - Abs(ahead)) >= 1)
			code := dm_Walk(Round(Abs(Abs(right) - Abs(ahead)), 1), Abs(right) > Abs(ahead) ? side : on) "`n"
		if (both >= 1)
			code .= dm_Walk(Round(both * Sqrt(2), 1), on, side)
		dm_WalkAll(code, 60)
		if (eighths := Mod(b[3] - a[3] + 8, 8))
			dm_SendInput(eighths > 4 ? "{" RotLeft " " 8 - eighths "}" : "{" RotRight " " eighths "}")
	}
}
