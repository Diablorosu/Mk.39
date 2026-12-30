class Visits {
	static List := Map(
		"Clock", {way: "clock", still: 500, then: (*) => dm_AfterClock()},
		"HoneyDis", {way: "honeydis", still: 500, search: (*) => dm_AlongTheHives(), then: (claimed) => claimed && dm_TripNext("honeydis")},
		"TreatDis", {way: "treatdis", still: 500, then: (claimed) => claimed && dm_TripNext("treatdis")},
		"BlueberryDis", {way: "blueberrydis", near: 1, still: 500, then: (claimed) => claimed && dm_TripNext("blueberrydis")},
		"StrawberryDis", {way: "strawberrydis", near: 1, still: 500},
		"CoconutDis", {way: "coconutdis", still: 500, when: () => !(CoconutBoosterCheck && BoostChaserCheck), deadly: "the Coconut Crab is there"},
		"RoyalJellyDis", {way: "royaljellydis", still: 10500},
		"Feast", {way: "feast", still: 3000, turn: -1, loot: [3, 3, 3, 2]},
		"Gingerbread", {way: "gingerbread", still: 3000, steps: () => [[4, FwdKey], [3, FwdKey]]},
		"Candles", {way: "candles", still: 4000, loot: [4, 6, -4, 4]},
		"Samovar", {way: "samovar", still: 5000, loot: [4, 4, 3, 3]},
		"LidArt", {way: "lidart", still: 5000, loot: [3, 2, 2.5, 2]},
		"GummyBeacon", {way: "gummybeacon", still: 500},
		"RBPDelevel", {way: "rbpdelevel", still: 500})
	static Go(name, early := 0) {
		it := this.List[name]
		if ((it.HasOwnProp("when") && !(it.when)()) || !dm_ClaimStart(name, early))
			return 0
		claimed := 0
		Loop 2 {
			dm_updateAction("Collect")
			it.HasOwnProp("near") ? dm_TripReset(it.way) : dm_Reset()
			dm_VisitNote(dm_Claims()[name][1], A_Index)
			dm_gotoCollect(it.HasOwnProp("near") ? dm_TripPath(it.way) : it.way)
			Loop (early ? 30 : 0)
				if dm_OnCooldown(0, 1)
					Sleep 1000
			if it.HasOwnProp("search")
				(it.search)()
			state := this.Claim(name, it.HasOwnProp("steps") ? (it.steps)() : [])
			if (state = "claimed") {
				Sleep it.still
				if it.HasOwnProp("loot")
					dm_PickUp(it.loot, it.HasOwnProp("turn") ? it.turn : 0)
				dm_setStatus("Collected", dm_Claims()[name][1]), claimed := 1
			}
			if (state != "")
				break
			if (it.HasOwnProp("deadly") && youDied) {
				dm_setStatus("Failed", dm_Claims()[name][1] ": " it.deadly)
				break
			}
		}
		dm_ClaimEnd(name)
		if it.HasOwnProp("then")
			(it.then)(claimed)
		return claimed
	}
	static Claim(name, steps := []) {
		found := dm_StepCloser(steps)[1] = 0
		if ((!found || dm_SignRed()) && dm_ClaimBlocked(name))
			return "wait"
		if (!found || dm_WrongSign())
			return ""
		return dm_ClaimPress(name) ? "claimed" : ""
	}
}
