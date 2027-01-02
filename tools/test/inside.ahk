; Runs inside a test copy of the macro (as its settings\personal.ahk). Asks and answers through files in settings\test
SetTimer TestWhenReady, 300
TestWhenReady() {
	if !(Desk.main && Desk.main.buttons["Start"].Enabled)
		return
	SetTimer , 0
	job := Trim(FileRead("settings\test\job.txt"), " `r`n")
	try %"Test" job%()
	catch as e
		TestSay(0, job, e.Message " " e.Extra " (" e.File " " e.Line ")")
	FileAppend "done`n", "settings\test\result.txt"
	if !(job ~= "^(Play|Trip)$")
		ExitApp
}
TestSay(good, name, why := "") => FileAppend((good ? "PASS " : "FAIL ") name (good || why = "" ? "" : ": " why) "`n", "settings\test\result.txt", "UTF-8-RAW")
TestCode() {
	TestNames(), TestFields(), TestWays(), TestMark(), TestMemory(), TestStride(), TestReturn(), TestSignal(), TestGround(), TestAside(), TestTimes(), TestAgain(), TestSprouts(), TestShrine(), TestUntilDone()
}
TestUntilDone() {
	; "Gather until complete": the quest keeps its turn, its trip has no end, nothing puts it aside; petals only with the second box
	global
	local kept := Map(), name, was := [], limit, round, got, start := nowUnix() - 400, step
	for name in ["GatherUntilDone", "PetalsUntilDone", "QuestShare", "QuestStuckMins", "BloomMode", "SprinklerType", "StayCheck", "FieldName", "FieldName2", "PolarQuestCheck", "LogQuestCheck", "QuestGatherField", "QuestGatherFieldSlot", "RotateQuest", "LastGatherReason", "fieldOverrideReason", "BeesmasQuests", "BeesmasQuest", "BloomTrips", "QuestOff", "QuestOrder"]
		kept[name] := %name%
	Say(gather, petals) => (GatherUntilDone := gather, PetalsUntilDone := petals, (dm_QuestStays() ? 1 : 0) (dm_QuestTurn() ? 1 : 0) (dm_PetalsStay() ? 1 : 0) (dm_BloomWanted() ? 1 : 0) (dm_QuestSkipped() ? 1 : 0) " ")
	PolarQuestCheck := 1, RotateQuest := "Polar", QuestGatherField := FieldName := "Pineapple", QuestGatherFieldSlot := 1, FieldName2 := "None", fieldOverrideReason := LastGatherReason := "Quest", BloomMode := "Never", QuestStuckMins := 10, StayCheck := 0, SprinklerType := "Supreme", BloomTrips := 0
	PolarQuest := "Trail Mix", QuestShare := "Every 2nd", dm_QuestAside("Polar", 0)
	got := Say(0, 0) Say(1, 0) Say(0, 1)
	TestSay(got = "00000 11000 00000 ", "until complete: pollen keeps its turn", got)
	PolarQuest := "Petal Tabbouleh", QuestShare := "Not petals", dm_QuestAside("Polar", 3600)
	got := Say(0, 0) Say(1, 0) Say(0, 1) Say(1, 1)
	TestSay(got = "00001 00001 00001 11110 ", "until complete: petals only with their box", got)
	PolarQuest := "Trail Mix", dm_QuestTrip("Pineapple", 1, 5, 5, 99999), dm_QuestAside("Polar", 0), got := ""
	for step in [[0, 400, 0], [1, 400, 0], [1, 3700, 0], [1, 400, 1]]
		GatherUntilDone := step[1], BloomTrips := step[3], SprinklerType := step[3] ? "Basic" : "Supreme", limit := 300, round := 5, got .= dm_StayLonger(&limit, 300, nowUnix() - step[2], 5, &round, 1) (limit >= 700 ? "+" : "") " "
	TestSay(got = "0 1+ 0 0 ", "until complete: the trip goes on without progress, for an hour", got)
	GatherUntilDone := 1, dm_QuestTrip("Pineapple", 1, 5, 5, 99999), got := dm_QuestAside("Polar") ? 1 : 0, GatherUntilDone := 0, dm_QuestTrip("Pineapple", 1, 5, 5, 99999), got .= dm_QuestAside("Polar") ? 1 : 0, dm_QuestAside("Polar", 0)
	TestSay(got = "01", "until complete: never put aside", got)
	LogQuestCheck := 1, QuestOff := "", RotateQuest := "Log", BeesmasQuest := "testquest", QuestGatherField := "Clover", QuestShare := "Always", BloomTrips := 0
	BeesmasQuests := [{title: "Test Quest", letters: "testquest", beesmas: 0, page: 1, steps: [{text: "Collect 50 Green Petals.", done: 0, fill: 0}]}], got := ""
	for step in [[0, 0], [1, 0], [1, 1]]
		GatherUntilDone := step[1], PetalsUntilDone := step[2], got .= dm_BeesmasStep("Collect 50 Green Petals.").do " " dm_PetalStep() (dm_PetalsStay() ? 1 : 0) ", "
	TestSay(got = "wait 00, wait 00, gather Green1, ", "until complete: petals of other quests", got)
	PetalsUntilDone := 0, got := dm_BeesmasAmount("Collect 5 Petals") > dm_BeesmasAmount("Collect 9,000,000,000 Pollen")
	TestSay(got, "until complete: pollen before petals")
	for name in kept
		%name% := kept[name]
}
TestShrine() {
	; donations from the Boost page are made while a quest gathers; the field boosters still wait. run.sh puts TestTrip, TestSign and TestGive in the trip's place
	global
	local wrong := ""
	QuestBoostCheck := 0, QuestGatherField := "Pineapple", StickerStackCheck := 0, MondoBuffCheck := 0, TestTrips := 0, TestSign := 0
	ShrineItem1 := "RedExtract", ShrineAmount1 := 5, ShrineIndex1 := 1, ShrineItem2 := "BlueExtract", ShrineAmount2 := 5, ShrineIndex2 := 1, ShrineRot := 1, ShrineCheck := 0, LastShrine := 0
	dm_Boost(), TestSay(TestTrips = 1 && ShrineIndex1 = 0 && ShrineRot = 2 && nowUnix() - LastShrine < 5, "shrine: donates while a quest gathers", TestTrips " " ShrineIndex1 " " ShrineRot)
	dm_Boost(), TestSay(TestTrips = 1, "shrine: once an hour")
	LastShrine := nowUnix() - 3601, dm_Boost(), TestSay(TestTrips = 2 && ShrineIndex2 = 0 && !ShrineCheck, "shrine: then the second place, then off", TestTrips " " ShrineIndex2 " " ShrineCheck)
	ShrineIndex1 := 1, LastShrine := 0, TestSign := 1, dm_Boost()
	TestSay(TestTrips = 4 && ShrineIndex1 = 1 && InStr(FileRead("settings\debug_log.txt"), "Wind Shrine not reached"), "shrine: not reached is tried twice, logged and kept", TestTrips " " ShrineIndex1)
	ShrineItem1 := ShrineItem2 := "None", ShrineCheck := 0, QuestGatherField := "None"
}
TestGive() {
	global
	ShrineIndex%ShrineRot% -= 1, ShrineRot := 3 - ShrineRot, dm_ShrineRotation()
	return 1
}
TestAside() {
	; what is left out for an hour stands in the file, so the next start knows it. TestAsideAgain is that next start
	global PlanterMode, PlanterName1, PlanterField1
	file := "settings\claim_times.ini", now := nowUnix(), kept := [PlanterMode, PlanterName1, PlanterField1], PlanterMode := 2
	dm_Aside("TackyPlanter", 1), dm_Aside("Blue Flower", 1), dm_Aside("CandyPlanter", 1)
	TestSay(dm_Aside("TackyPlanter") && !dm_Aside("Clover") && IniRead(file, "Aside", "Blue Flower", 0) >= now + 3600, "aside: kept in the file")
	PlanterName1 := "CandyPlanter", PlanterField1 := "Rose", dm_SlotDone(1, "CandyPlanter", "Rose")
	TestSay(!dm_Aside("CandyPlanter") && dm_Aside("TackyPlanter"), "aside: a harvested planter can be used again")
	IniWrite now - 5, file, "Aside", "PlasticPlanter"
	IniWrite now + 99999, file, "Aside", "PetalPlanter"
	PlanterMode := kept[1], PlanterName1 := kept[2], PlanterField1 := kept[3]
}
TestTimes() {
	TestSay(Bosses.Time("King Beetle 21:04:33", 86400) = 75873 && !Bosses.Time("25:04:33", 86400) && !Bosses.Time("4:33", 86400) && Bosses.Time("0:59:01", 86400) = 3541, "boss: reads when it is back")
	TestSay(Bosses.Rest("KingBeetle") = Floor(86400 * dm_RespawnShare()) && Bosses.Rest("Commando") = Floor(1800 * dm_RespawnShare()) && dm_Claims()["Clock"][2] = 3600 && dm_Claims()["GlueDis"][3] = 3600 && Countdown.Of("BugrunWerewolf") = 3630, "times: from one list")
	IniWrite now := nowUnix(), "settings\dm_config.ini", "Collect", "LastBugrunSpider"
	global LastBugrunSpider := now - 1700
	was := BugRun.Ready("Spider"), LastBugrunSpider := now - 1900
	TestSay(was = (MonsterRespawnTime > 7) && BugRun.Ready("Spider"), "times: a bug is ready when its time is over")
	names := ""
	for task in dm_QueueTasks()
		names .= task[2] ","
	TestSay(!ClockCheck || InStr(names, "Wealth Clock,"), "times: the queue of tasks", names)
	dm_QuestAside("Bucko", 10800), dm_Until("HandIn", "0|poiarbear", 3600), dm_Kept("HandInMisses", "0|poiarbear", 2), dm_Until("Machine", "x|Clock", 3600), dm_Until("Machine", "y|Clock", 3600), dm_Until("Machine", "y|Clock", 0)
	TestSay(Abs(dm_QuestAside("Bucko") - nowUnix() - 10800) < 5 && !dm_QuestAside("Polar"), "aside: a quest without progress for 3 hours")
}
TestPlant(name, field, slot, there) => (TestPlanted.Push(name " " field " " there), "placed")
TestPlanted := []
TestAgain() { ; the next planter goes into the same field at once, and only when it belongs there
	global
	local field, kept := [PlanterMode, AutomaticHarvestInterval, MaxAllowedPlanters, n1priority], name, now := nowUnix(), nectar, plan, one, i
	Loop 3
		dm_PlanterEmpty(A_Index)
	PlanterMode := 1, MSlot1Cycle1Planter := "Candy", MSlot1Cycle1Field := "Rose", MSlot1Cycle2Planter := "Paper", MSlot1Cycle2Field := "Rose", MSlot1Cycle3Planter := "Plastic", MSlot1Cycle3Field := "Clover", MSlot1Cycle4Field := "", PlanterManualCycle1 := 1
	dm_PlanterFill(1, "CandyPlanter", "Rose", "", now), dm_SlotDone(1, "CandyPlanter", "Rose"), dm_PlantAgain(1, "Rose")
	TestSay(TestPlanted.Length = 1 && TestPlanted[1] = "PaperPlanter Rose 1" && PlanterName1 = "PaperPlanter" && PlanterField1 = "Rose", "planters: the next in the same field at once (own order)", TestPlanted.Length ? TestPlanted[1] : "nothing")
	dm_SlotDone(1, "PaperPlanter", "Rose"), dm_PlantAgain(1, "Rose")
	TestSay(TestPlanted.Length = 1 && PlanterName1 = "None" && dm_CycleStep(1).field = "Clover", "planters: the next in another field waits for its own trip (own order)")
	PlanterMode := 2, MaxAllowedPlanters := 3
	for name in PlanterHours()
		%name%Check := 1
	for field, nectar in FieldNectar()
		%StrReplace(field, " ")%FieldCheck := field != "Coconut"
	n1priority := "Comforting", GatherFieldSipping := 0
	for i in [0, 1] {
		AutomaticHarvestInterval := i, TestPlanted := [], dm_PlanterEmpty(1), dm_PlanterEmpty(2), dm_PlanterEmpty(3)
		plan := PlanterPlan(dm_PlanterState()), one := i ? plan.Best(Map()) : PlanterRound(plan).Next()
		dm_PlantAgain(1, one.field = "Rose" ? "Clover" : "Rose"), wrong := TestPlanted.Length, dm_PlantAgain(1, one.field)
		TestSay(!wrong && TestPlanted.Length = 1 && TestPlanted[1] = one.planter.name " " one.field " 1" && PlanterField1 = one.field, "planters: the same by nectar" (i ? ", automatic" : ""), wrong " " TestPlanted.Length)
	}
	Loop 3
		dm_PlanterEmpty(A_Index)
	PlanterMode := kept[1], AutomaticHarvestInterval := kept[2], MaxAllowedPlanters := kept[3], n1priority := kept[4]
}
TestAsideAgain() {
	TestSay(dm_QuestAside("Bucko") && dm_Until("HandIn", "0|poiarbear") && dm_Kept("HandInMisses", "0|poiarbear") = 2 && dm_Until("Machine", "x|Clock") && !dm_Until("Machine", "y|Clock"), "aside: quests, hand-ins and machines remembered after a restart")
	TestSay(dm_Aside("TackyPlanter") && dm_Aside("Blue Flower"), "aside: remembered after a restart")
	TestSay(!dm_Aside("CandyPlanter") && !dm_Aside("PlasticPlanter") && !dm_Aside("PetalPlanter") && !dm_Aside("Clover"), "aside: nothing else is left out")
}
TestNames() {
	; every name the loader has never seen a value for has to have one by now: a setting. The rest are slips of the pen
	wrong := "", count := 0
	Hotbar.Load(), FieldPlan.TakeSlot(1) ; AFBGui: a window that is gone, only used inside a try
	Loop Parse FileRead("settings\test\names.txt"), "`n", "`r" {
		if !RegExMatch(A_LoopField, "Specifically: (\w+) (\w+)", &m)
			continue
		count++
		if (m[1] != "global" || (m[2] != "AFBGui" && !Known(m[2])))
			wrong .= " " m[2]
	}
	TestSay(wrong = "", "names: " count " set while running", wrong && "never get a value:" wrong)
	Known(name) {
		try return (value := %name%, 1)
		return 0
	}
}
TestFields() {
	; every field has settings that work, they are used whatever was set before, and only the advanced settings let the own ones through
	global AdvancedGather, FieldName1, FieldPattern1, FieldUntilMins1, FieldPattern, FieldUntilMins, FieldName, FieldSprinklerLoc
	wrong := "", keep := [AdvancedGather, FieldName1, FieldPattern1, FieldUntilMins1]
	TestSay(AdvancedGather == 0, "fields: fixed settings at first", "AdvancedGather is '" AdvancedGather "'")
	FieldPattern1 := "Lines", FieldUntilMins1 := 77
	for name, best in Settings.standard {
		for part in GatherPage.Parts
			if !GatherPage.Fits(best[part[2]], part[3] || patternlist, part[1] = "UntilPack")
				wrong .= " " name " " part[2] ";"
		FieldName1 := name, AdvancedGather := 0, FieldPlan.TakeSlot(1)
		if (FieldName != name || FieldPattern != best["pattern"] || FieldSprinklerLoc != best["sprinkler"] || FieldUntilMins != 10)
			wrong .= " " name " doesn't use its best settings;"
		FieldPlan.Take(name)
		if (FieldPattern != best["pattern"])
			wrong .= " " name " doesn't use them for a quest;"
		AdvancedGather := 1, FieldPlan.TakeSlot(1)
		if (FieldName != name || FieldPattern != "Lines" || FieldUntilMins != 77)
			wrong .= " " name " doesn't use the own settings;"
	}
	TestSay(wrong = "", "fields: " Settings.standard.Count " with their best settings", wrong)
	AdvancedGather := keep[1], FieldName1 := keep[2], FieldPattern1 := keep[3], FieldUntilMins1 := keep[4]
	; a folder of an older Mark: Bamboo as it came, Rose changed
	folder := A_WorkingDir "\settings\test\older", DirCreate(folder), text := "", now := [Settings.main, Settings.fields, Settings.planters]
	for name, before in Settings.FieldParts(FieldDefaultsBefore()) {
		before["convert"] := "Walk", text .= "[" name "]`n"
		if (name = "Rose")
			before["pattern"] := "Snake"
		for what, value in before
			text .= what "=" value "`n"
	}
	FileAppend("[Gather]`nFieldName1=Rose`nFieldPattern1=Snake`n", folder "\dm_config.ini"), FileAppend(text, folder "\field_config.ini")
	Settings.Open(patternlist, folder), own := Settings.fields.parts, first := own["Bamboo"]["pattern"] " " own["Bamboo"]["convert"] " " own["Rose"]["pattern"] " " Settings.main.Get("FieldPattern1") " " Settings.main.Get("AdvancedGather")
	TestSay(first = "Kettle Auto Snake Snake 0", "fields: settings of an older Mark kept where they were changed", first)
	own["Bamboo"]["pattern"] := "Fork", Settings.fields.Save(), Settings.Open(patternlist, folder)
	TestSay(Settings.fields.parts["Bamboo"]["pattern"] = "Fork", "fields: changed only once", Settings.fields.parts["Bamboo"]["pattern"])
	Settings.main := now[1], Settings.fields := now[2], Settings.planters := now[3]
}
TestWays() {
	all := []
	for field in Settings.standard {
		plain := StrReplace(field, " ")
		for kind in ["gtf", "gtp", "wf"]
			if (code := dm_FileWay(kind, plain) || dm_OwnWay(kind, plain))
				all.Push([kind " " field, code])
	}
	for place in Machines.Places
		all.Push(["to " place, Machines.Way(place)])
	for kind, ways in paths
		for place, code in ways
			all.Push(["file " kind "-" place, code])
	for name in Trails.Names()
		all.Push(["pattern " name, Trails.Code(name)])
	bodies := calls := ""
	for at, one in all
		bodies .= "Way" at "() {`n" one[2] "`n}`n", calls .= 'Trace("' one[1] '", Way' at ")`n"
	vars := "size := 1, reps := 2, facingcorner := 0`n"
	Write("test_walks.ahk", "#Warn All, StdOut`n#Warn LocalSameAsGlobal, Off`n" dm_WalkText("", dm_PathVars() '#Include "WalkWatch.ahk"`nBlockedCheck := 1, BagLow := 0, WatchStep := WatchedWalk`n' vars) bodies)
	Write("test_trace.ahk", FileRead("settings\test\trace.ahk", "UTF-8") "`n" dm_KeyVars() "HiveSlot := 3, HiveBees := 50, KeyDelay := 0, MoveSpeedNum := 28, MoveMethod := `"`"`n" vars calls "ExitApp`n" bodies)
	TestSay(all.Length > 80, "ways: " all.Length " written out")
	Write(name, text) => ((f := FileOpen(name, "w", "UTF-8")).Write(text), f.Close())
}
TestMark() {
	line := RegExMatch(FileRead("CHANGES.md", "UTF-8"), "m)^- \*\*(Mark \S+) \(([\d.]+)\)", &m) ? m[1] " " m[2] : ""
	TestSay(line = dm_Mark(VersionID) " " VersionID, "mark: " dm_Mark(VersionID), "first in CHANGES.md: " line)
}
class PretendBoard extends MemoryBoard {
	__New(game, turns) {
		this.game := game, this.wide := (game = "Extreme" || game = "Winter"), this.tiles := [], this.turns := turns, this.found := [], this.wrong := ""
		count := this.wide ? 20 : 16, hidden := [], prizes := []
		for key, prize in MemoryPrizes()
			if (prize.games & MemoryGames()[game].bit)
				prizes.Push(key)
		Loop count // 2
			key := prizes[Random(1, prizes.Length)], hidden.Push(key, key)
		Loop count
			this.tiles.Push({x: A_Index, y: 0, pic: 0, item: "", gone: 0, hides: hidden.RemoveAt(Random(1, hidden.Length)), taken: 0})
	}
	__Delete() => 0
	Open() => this.turns > 0
	TurnsLeft(n) => this.turns = n
	Same(a, b) => a.pic && b.pic && !a.gone && !b.gone && a.item = b.item
	first := 0
	Turn(tile) {
		if (tile.taken || tile = this.first)
			this.wrong .= " turned a tile that is gone or open;"
		tile.pic := 1, tile.item := tile.hides
		if !this.first
			return this.first := tile
		if (this.first.hides = tile.hides)
			this.found.Push(tile.hides), this.first.taken := tile.taken := 1
		this.last := this.first, this.first := 0, this.turns--
	}
	Stay(a, b) => a.hides = b.hides
	Ended() => 0
}
TestMemory() {
	for game in MemoryWishes.games {
		pairs := 0, wrong := "", games := 40
		Loop games {
			board := PretendBoard(game, 10), board.Play(), pairs += board.found.Length, wrong := wrong || board.wrong
			if (board.turns)
				wrong := wrong || " " board.turns " turns were not used"
		}
		; ten turns with a perfect memory find about 5 of 8 pairs, without one 1 or 2
		TestSay(wrong = "" && pairs / games > 3, "memory match " game ": " Round(pairs / games, 1) " pairs in 10 turns", wrong)
	}
	bad := "", count := 0
	for key in MemoryPrizes()
		if GamePictures.HasPrize(key) {
			pic := Gdip_CreateBitmapFromFile(GamePictures.folder "prizes\" key ".png"), count++
			if (GamePictures.Prize(pic) != key)
				bad .= " " key
			Gdip_DisposeImage(pic)
		} else
			bad .= " " key " (no picture)"
	TestSay(bad = "", "memory match: " count " prize pictures told apart", bad)
}
TestStride() {
	wrong := ""
	for speed, own in Map("28", [28, 1], "33.6", [33.6, 1], "33.35", [29, 1.15], "33.4", [29, 1.15], "33", [30, 1.1], "35.4", [28, 1.265])
		if ((split := Stride.Split(speed)).bare != own[1] || split.gear != own[2])
			wrong .= " " speed " is taken for " split.bare " x " split.gear
	TestSay(wrong = "", "stride: speeds split", wrong)
	; walks with a look that takes 12 ms: how far a character goes while the key is down, against what was asked. Haste comes on halfway
	for haste in [0, 1] {
		apart := most := 0
		Loop 40 {
			tiles := Random(1.0, 6.0), from := Stride.Clock(), rise := haste ? tiles * 4 / 40 * 500 : 1e9
			Stride.Go(tiles, Look), time := Stride.Clock() - from
			went := (40 * Min(time, rise) + 80 * Max(0, time - rise)) / 4000
			apart += went - tiles, most := Max(most, Abs(went - tiles))
		}
		TestSay(Abs(apart / 40) < 0.06, "stride" (haste ? " with haste coming on" : "") ": " Round(apart / 40, 3) " tiles too far on average, at most " Round(most, 2))
	}
	Look() {
		asked := Stride.Clock()
		while (Stride.Clock() - asked < 12)
			continue
		return (Stride.Clock() - from > rise) ? 80 : 40
	}
}
; A field with a sprinkler at 0, 0: keys move the character, the light is where the camera would show it
class PretendField extends Sprinklers {
	static Begin(x, y, speed, hidden := 0) => (this.missed := 0, this.x := x, this.y := y, this.speed := speed, this.hidden := hidden, this.view := 0, this.turns := 0, this.keys := Map(), this.at := A_TickCount)
	static Go() {
		time := (A_TickCount - this.at) / 1000, this.at := A_TickCount
		right := this.keys.Has(RightKey) - this.keys.Has(LeftKey), ahead := this.keys.Has(FwdKey) - this.keys.Has(BackKey), long := Sqrt(right ** 2 + ahead ** 2)
		if long
			turn := this.view * 0.785398, right *= this.speed * time / long, ahead *= this.speed * time / long
				, this.x += right * Cos(turn) + ahead * Sin(turn), this.y += ahead * Cos(turn) - right * Sin(turn)
	}
	static Hold(held, key, down) => (this.Go(), down ? this.keys[key] := held[key] := 1 : held.Has(key) && (held.Delete(key), this.keys.Delete(key)))
	static Turn(steps) => (this.Go(), this.view := Mod(this.view + steps + 8, 8), this.turns++)
	static Nearest(&x := 0, &y := 0) {
		global windowWidth := 1920, windowHeight := 1017
		Sleep 15
		this.Go(), turn := this.view * 0.785398, right := -this.x * Cos(turn) + this.y * Sin(turn), ahead := -this.y * Cos(turn) - this.x * Sin(turn)
		far := (ahead + 12.4) * Cos(0.4014) + 5.26 * Sin(0.4014), low := 5.26 * Cos(0.4014) - (ahead + 12.4) * Sin(0.4014)
		if (this.hidden || far < 0.5)
			return 0
		x := windowWidth / 2 + right / far * 0.714 * windowHeight, y := windowHeight / 2 + low / far * 0.714 * windowHeight
		return x > 0 && x < windowWidth && y > 75 && y < windowHeight * 0.95
	}
}
; A drawn field, 22 tiles wide and 16 deep with its middle at 0, 0, and plain ground around it: does the character know where it is, and get back?
class PretendGround extends Ground {
	static sheet := 0
	static Begin(x, y, plain, bees := 0) => (this.x := x, this.y := y, this.plain := plain, this.bees := bees, this.view := 0, this.jumps := 0)
	static Turn(steps) => this.view := Mod(this.view + steps + 8, 8)
	static Look(times := 1, view := 0) {
		if !this.sheet
			this.sheet := Picture(1920, 1017), this.Lay(1920, 1017)
		this.sheet.Clear(this.plain), turn := this.view * 0.785398
		for place in this.places {
			x := this.x + place.right * Cos(turn) + place.ahead * Sin(turn), y := this.y + place.ahead * Cos(turn) - place.right * Sin(turn), s := place.size
			if (Abs(x) <= 11 && Abs(y) <= 8)
				this.sheet.Box(0xFF2F8A45, place.x - s / 2, place.y - s / 4, s, s / 2), this.sheet.Box(0xFF3050D0, place.x - s / 4, place.y - s / 8, s / 2, s / 4)
			if (this.bees && Mod(A_Index, 3) = 0)
				this.sheet.Box(0xFF20B0A8, place.x - s / 4, place.y - s / 4, s / 2, s / 2)
		}
		return super.Look(1, this.sheet)
	}
	static Share(&field, &bare, times) => super.Share(&field, &bare, 1)
	static Away(times, &right, &ahead) => super.Away(1, &right, &ahead)
	static Target(times, &right, &ahead) => super.Target(1, &right, &ahead)
	static Go(way) {
		key := ""
		Loop Parse way, "`n" {
			if RegExMatch(A_LoopField, 'Send "\{(\w+) down\}', &m)
				key := m[1]
			else if InStr(A_LoopField, SC_Space)
				this.jumps++
			else if RegExMatch(A_LoopField, "Walk\(([\d.]+)\)", &m)
				right := ((key = RightKey) - (key = LeftKey)) * m[1], ahead := ((key = FwdKey) - (key = BackKey)) * m[1], turn := this.view * 0.785398
					, this.x += right * Cos(turn) + ahead * Sin(turn), this.y += ahead * Cos(turn) - right * Sin(turn)
		}
	}
}
TestSignal() {
	global SprinklerType
	Send "{F14 up}"
	before := dm_Walks(), SetTimer(() => Send("{F14 down}"), -300), down := dm_WalkWait("D T5 L"), there := dm_Walks()
	SetTimer(() => Send("{F14 up}"), -300), up := dm_WalkWait("T5 L"), began := A_TickCount, late := dm_WalkWait("D T0.5 L")
	TestSay(!before && down && there && up && !dm_Walks() && !late && Abs(A_TickCount - began - 500) < 300, "sees when a walk begins and ends, and doesn't wait longer than told")
	kept := [SprinklerType, Sprinklers.refused, Sprinklers.square], SprinklerType := "Diamond", Sprinklers.square := [0, 0, 0, 0]
	Sprinklers.refused := 4, began := A_TickCount, all := dm_OutsideField() && A_TickCount - began < 500, Sprinklers.refused := 3
	some := dm_OutsideField(), SprinklerType := kept[1], Sprinklers.refused := kept[2], Sprinklers.square := kept[3]
	TestSay(all && !some, "no sprinkler could be set anywhere: knows that this is no field")
}
TestGround() {
	wrong := "", count := 0
	for plain in [0xFFFFFFFF, 0xFF50A050, 0xFF8A6A48]
		for bees in [0, 1] {
			for spot in [[0, 0], [8, 0], [-9, 5], [0, -6]]
				if (count++, PretendGround.Begin(spot[1], spot[2], plain, bees), PretendGround.Outside())
					wrong .= " in the field at " spot[1] "," spot[2] " taken for outside;"
			for spot in [[-15, 0], [15, 3], [0, -12], [2, 13], [-14, -11], [18, 6]] {
				count++, PretendGround.Begin(spot[1], spot[2], plain, bees)
				if !PretendGround.Outside()
					wrong .= " beside it at " spot[1] "," spot[2] " not noticed (" Format("{:X}", plain) " " bees ");"
				else if (!PretendGround.Back() || Abs(PretendGround.x) > 11 || Abs(PretendGround.y) > 8 || PretendGround.view || !PretendGround.jumps)
					wrong .= " from " spot[1] "," spot[2] " came to " Round(PretendGround.x, 1) "," Round(PretendGround.y, 1) ";"
			}
		}
	TestSay(wrong = "", "notices when it is beside the field and walks back: " count " places", wrong)
	wrong := ""
	for spot in [[-10, 0, 1, 0], [10, 0, -1, 0], [0, -7, 0, 1], [-10, -7, 1, 1], [0, 0, 0, 0]] {
		PretendGround.Begin(spot[1], spot[2], 0xFFFFFFFF), there := PretendGround.Inward(&right, &ahead)
		if (there != !!(spot[3] || spot[4]) || right * spot[3] < 0 || ahead * spot[4] < 0 || (there && right * spot[3] + ahead * spot[4] < 2))
			wrong .= " at " spot[1] "," spot[2] ": " there " " Round(right, 1) "," Round(ahead, 1) ";"
	}
	TestSay(wrong = "", "near the edge it steps inward, in the middle it doesn't", wrong)
	PretendGround.Begin(-8, 0, 0xFFFFFFFF), PretendGround.Look()
	TestSay(PretendGround.Beyond(PretendGround.sheet, -7, 0) && !PretendGround.Beyond(PretendGround.sheet, 3, 0), "tells a token beside the field from one in it")
	wrong := ""
	for spot in [[-9, 0, 1, 0], [9.5, 0, -1, 0], [0, -6.5, 0, 1], [-9, -6.5, 1, 1], [0, 0, 0, 0], [5, 2, 0, 0]] {
		PretendGround.Begin(spot[1], spot[2], 0xFFFFFFFF), PretendGround.Look(), PretendGround.Edge(PretendGround.sheet, &right, &ahead)
		if (!right != !spot[3] || !ahead != !spot[4] || right * spot[3] < 0 || ahead * spot[4] < 0 || Max(Abs(right), Abs(ahead)) > 3)
			wrong .= " at " spot[1] "," spot[2] ": " right "," ahead ";"
	}
	TestSay(wrong = "", "keeps the pattern away from the edge of the field, on the right side", wrong)
	PretendGround.Begin(60, 60, 0xFFFFFFFF)
	TestSay(!PretendGround.Back() && !PretendGround.view, "no field in sight: looks around once and gives up")
	global FieldName
	before := FieldName, FieldName := "Mountain Top"
	PretendGround.Begin(14, 0, 0xFFFFFFFF), near := PretendGround.Back()
	PretendGround.Begin(60, 60, 0xFFFFFFFF), began := A_TickCount, far := PretendGround.Back() || PretendGround.view || A_TickCount - began > 3000
	PretendGround.Begin(22, 0, 0xFFFFFFFF), other := PretendGround.Back()
	TestSay(near && !far && !other, "Mountain Top: back from right beside it, no walk to a field further away", near " " far " " other)
	FieldName := before
}
TestReturn() {
	global DisableToolUse
	before := DisableToolUse, DisableToolUse := 1, wrong := "", count := 0, slowest := 0
	for speed in [7, 12, 20]
		for spot in [[3, 2], [-6, 5], [0, 9], [10, -9], [0, 14], [-12, 11], [15, 0], [2, -16]] {
			PretendField.Begin(spot[1], spot[2], speed), began := A_TickCount, PretendField.Return(), PretendField.Go()
			left := Sqrt(PretendField.x ** 2 + PretendField.y ** 2), count++, slowest := Max(slowest, A_TickCount - began)
			if (left > 1.8 || PretendField.view || PretendField.keys.Count)
				wrong .= " from " spot[1] "," spot[2] " at " speed ": " Round(left, 1) " away, camera " PretendField.view ";"
		}
	TestSay(wrong = "", "return to the sprinkler: " count " times, at most " Round(slowest / 1000, 1) " s", wrong)
	PretendField.Begin(2, 2, 12), PretendField.Return(4), near := PretendField.x = 2
	PretendField.Begin(6, 3, 12), PretendField.Return(4), far := Abs(PretendField.x) < 2
	TestSay(near && far, "return: where it isn't ticked only when clearly away")
	PretendField.Begin(5, 5, 12, 1)
	Loop 5
		PretendField.Return()
	TestSay(PretendField.x = 5 && !PretendField.view && PretendField.turns = 8, "return: no light, looks around twice and stays", PretendField.turns " turns, camera " PretendField.view)
	DisableToolUse := before
	; the Diamond Drenchers, drawn as the camera would show them with some posts hidden: is the first one found?
	wrong := "", square := [[0, 0], [-4.5, 0], [-4.5, 4.5], [0, 4.5]], count := 0
	for turn in [0, -2, 3]
		for home in [[0, 0], [1.5, 2], [-3, -1], [5, 4], [-8, 3]]
			for hidden in [0, 1, 3] {
				view := Picture(1920, 1017), view.Clear(0xFF3C9650), angle := turn * 0.785398
				for at, post in square
					if (at != hidden)
						Draw(home[1] + post[2] * Cos(angle) - post[1] * Sin(angle), home[2] + post[1] * Cos(angle) + post[2] * Sin(angle))
				count++, spots := Sprinklers.Posts(view), right := ahead := 99
				if (!Sprinklers.Fit(spots, square, angle, &right, &ahead) || Abs(right - home[1]) > 0.7 || Abs(ahead - home[2]) > 0.7)
					wrong .= " turn " turn " home " home[1] "," home[2] " without " hidden ": " Round(right, 1) "," Round(ahead, 1) " (" spots.Length " seen);"
			}
	TestSay(wrong = "", "return to the Diamond Drenchers: " count " times", wrong)
	Draw(right, ahead) {
		far := (ahead + 12.4) * Cos(0.4014), deep := far + 6.41 * Sin(0.4014), high := far + 5.69 * Sin(0.4014)
		if (high < 1)
			return
		y := 508.5 + (5.69 * Cos(0.4014) - (ahead + 12.4) * Sin(0.4014)) / high * 726, low := 508.5 + (6.41 * Cos(0.4014) - (ahead + 12.4) * Sin(0.4014)) / deep * 726
		view.Box(0xFF328F87, 960 + right / high * 726 - 110 / high, y, 220 / high, low - y)
	}
}
TestPages() {
	DirCreate "settings\test\pages"
	Desk.Advanced(true)
	for name in Desk.main.pages {
		Desk.main.Open(name), Sleep(400)
		WinGetPos(&x, &y, &w, &h, Desk.main.window)
		view := Gdip_BitmapFromScreen(x "|" y "|" w "|" h), colors := Map()
		Gdip_SaveBitmapToFile(view, "settings\test\pages\" name ".png")
		Loop 400
			colors[Gdip_GetPixel(view, Random(180, w - 10), Random(150, h - 40))] := 1
		Gdip_DisposeImage(view)
		TestSay(colors.Count > 8, "page " name, "looks empty")
	}
	Shoot(name) => (WinGetPos(&x, &y, &w, &h, Desk.main.window), view := Gdip_BitmapFromScreen(x "|" y "|" w "|" h), Gdip_SaveBitmapToFile(view, "settings\test\pages\" name ".png"), Gdip_DisposeImage(view))
	Desk.main.Open("Gather"), Form.SetAnywhere("FieldName2", "Pine Tree"), Sleep(300), Shoot("Gather two fields")
	fixed := MainGui["FieldPattern1"].Visible, Form.SetAnywhere("AdvancedGather", 1), Sleep(400), Shoot("Gather advanced")
	TestSay(!fixed && MainGui["FieldPattern1"].Visible && MainGui["PasteGather1"].Visible, "fields: settings only shown when advanced")
	Desk.main.Open("Settings"), Sleep(300), Shoot("Settings advanced"), Desk.main.Open("Gather"), Form.SetAnywhere("AdvancedGather", 0), Sleep(300)
	TestSay(!MainGui["FieldPattern1"].Visible, "fields: hidden again"), Form.SetAnywhere("FieldName2", "None")
	TestTripsPage(Shoot), TestAmulets(Shoot), TestPriority(Shoot), TestSproutPage(Shoot), TestLock(), TestThemes()
}
TestTripsPage(shoot) { ; the box for petals only shows while "Gather until complete" is ticked
	Press(name) => (SendMessage(0xF5, 0, 0, MainGui[name]), Sleep(300))
	State() => (MainGui["PetalsUntilDone"].Visible ? 1 : 0) Form.Value("GatherUntilDone") Form.Value("PetalsUntilDone") " "
	Desk.main.Open("Trips"), Sleep(300), said := State(), Press("GatherUntilDone"), said .= State(), Press("PetalsUntilDone"), said .= State(), shoot("Trips until complete")
	kept := IniRead("settings\dm_config.ini", "Trips", "GatherUntilDone", "") IniRead("settings\dm_config.ini", "Trips", "PetalsUntilDone", "")
	Desk.main.Open("Quests"), Sleep(200), Desk.main.Open("Trips"), Sleep(200), said .= State(), Press("PetalsUntilDone"), Press("GatherUntilDone"), said .= State()
	Desk.main.Open("Quests"), Sleep(200), Desk.main.Open("Trips"), Sleep(200), said .= State()
	TestSay(said = "000 110 111 111 000 000 " && kept = "11", "trips: the box for petals appears and goes", said kept)
}
TestAmulets(shoot) { ; Keep old (1) and Do nothing (0): one of them or neither (2)
	Press(name) => (SendMessage(0xF5, 0, 0, MainGui[name]), Sleep(150))
	State(name) => MainGui[name].Value MainGui[name "2"].Value Form.Value(name) " "
	Desk.main.Open("Collect"), Press("KillSubTab"), Sleep(300)
	for name in ["KingBeetleAmuletMode", "ShellAmuletMode"] {
		kept := Form.Value(name), Form.SetAnywhere(name, 0), said := State(name), Form.SetAnywhere(name, 1), said .= State(name)
		for box in ["2", "2", "", "2", "", ""]
			Press(name box), said .= State(name)
		TestSay(said = "010 101 010 002 101 010 101 002 ", "amulet: " name ", one box ticked or none", said)
		if (A_Index = 1)
			shoot("Kill neither")
		Form.SetAnywhere(name, kept)
	}
	Press("CollectSubTab")
	TestSay(SettingRules.Check("ShellAmuletMode", 2).value = 2, "amulet: neither can be imported too")
}
TestLock() { ; Start locks what can be set on every page, whichever is open, a pause opens it but for what uses the game, and afterwards all is as before
	free := "^(SproutsOpen|SproutsBack|PriorityOpen|PriorityBack|QuestStepsShow|BeesmasQuestList|TimersButton|MPage(Left|Right)|StartButton|PauseButton|StopButton|Try(Use|Times|Endless|Reset|Ask)\w*|.*Help\d?|\w*SubTab|Notices|What is new|)$", all := []
	for hwnd, ctrl in MainGui
		if (ctrl.Type ~= "^(Button|CheckBox|Edit|DDL|UpDown|Slider)$" && !(ctrl.HasOwnProp("UiLook") && ctrl.UiLook ~= "nav|menu"))
			all.Push(ctrl)
	States(pages := Desk.main.pages) {
		found := Map()
		for name in pages {
			Desk.main.tabs.Choose(name), Desk.main.window.ui.page := name
			for ctrl in all
				if ctrl.Visible
					found[name " " (ctrl.Name || ctrl.Text)] := ctrl.Enabled
		}
		return found
	}
	Open(states) {
		text := ""
		for name, on in states
			if (on && !(SubStr(name, InStr(name, " ") + 1) ~= free))
				text .= " " name ","
		return text
	}
	planters := Form.Value("PlanterMode"), MainGui["PlanterMode1"].Enabled && SendMessage(0xF5, 0, 0, MainGui["PlanterMode1"]), before := States(), usable := StrSplit(Open(before), ",").Length
	Desk.main.Open("Gather"), DiscordWindow.Open(Desk.main.window), opened := !!DiscordWindow.window
	Desk.Playing(1), left := Open(States())
	TestSay(usable > 100 && left = "", "lock: " usable " controls locked on " Desk.main.pages.Count " pages", left)
	TestSay(opened && !DiscordWindow.window, "lock: windows with settings are closed")
	Desk.Playing(0, 1), shut := ""
	for name, on in States()
		if (before.Has(name) && before[name] != on)
			shut .= SubStr(name, InStr(name, " ") + 1) " "
	TestSay(Sort(shut, "D ") = Sort("HideErrors TryButton HatchButton FeedButton JellyButton BeeListButton CheckButton FpsButton ResetAll TestJoin ImportButton ", "D "), "lock: a pause opens the settings, not what uses the game", shut)
	Desk.Playing(1), Desk.main.Open("Priority"), kept := Form.Value("QuestOrder") Form.Value("PolarQuestCheck") Form.Value("BlackQuestCheck")
	Loop 2
		y := A_Index = 1 ? 45 : 75, SendMessage(0x201, 1, y << 16 | 32, QuestList.c), SendMessage(0x202, 0, y << 16 | 32, QuestList.c), Sleep(100)
	TestSay(!QuestList.drag && kept = Form.Value("QuestOrder") Form.Value("PolarQuestCheck") Form.Value("BlackQuestCheck"), "lock: the list of quests too")
	Desk.main.Open("Gather"), Desk.Playing(0), changed := ""
	for name, on in States()
		if (!before.Has(name) || before[name] != on)
			changed .= " " name ","
	TestSay(changed = "", "lock: all as before afterwards", changed)
	Form.SetAnywhere("PlanterMode", planters)
}
TestPriority(shoot) { ; the way from the Quests page to the priority and back, also while the macro runs, and what is set there
	Press(name) => (SendMessage(0xF5, 0, 0, MainGui[name]), Sleep(400))
	Mouse(msg, x, y) => (SendMessage(msg, 1, y << 16 | x, QuestList.c), Sleep(60))
	Kept(name) => IniRead("settings\dm_config.ini", "Quests", name, "")
	for name, place in Desk.main.pages
		if (place != "side" && place != "top" && name != "Priority" && name != "Sprouts")
			TestSay(0, "page " name, "nothing is known to open it")
	for running in [1, 0] {
		Desk.main.Open("Priority"), Desk.Playing(running), locked := !MainGui["QuestPriorityCheck"].Enabled && !MainGui["QuestPinCheck"].Enabled, Desk.main.Open("Quests"), Sleep(300), Press("PriorityOpen"), there := Desk.main.window.ui.page
		TestSay(locked = running, "priority: settings " (running ? "locked while running" : "free again"))
		Press("PriorityBack"), TestSay(there = "Priority" && Desk.main.window.ui.page = "Quests", "priority: there and back" (running ? " while running" : ""), there " " Desk.main.window.ui.page)
	}
	Form.SetAnywhere("PolarQuestCheck", 1), Press("PriorityOpen"), Sleep(600), first := QuestList.rows[1].key, second := QuestList.rows[2]
	TestSay(second.key = "Polar" && second.on, "priority: shows what is ticked on the Quests page")
	Mouse(0x201, 32, 75), Mouse(0x202, 32, 75), Sleep(300), TestSay(Kept("BlackQuestCheck") = 1 && Form.Value("BlackQuestCheck") && MainGui["BlackQuestCheck"].Value, "priority: a tick counts on the Quests page too")
	Mouse(0x201, 200, 75), Mouse(0x200, 200, 40)
	Loop 6
		Mouse(0x200, 200, 40 - A_Index * 6)
	Sleep(300), Mouse(0x202, 200, 4), Sleep(700), TestSay(InStr(Kept("QuestOrder"), "Black," first) = 1, "priority: dragged to the top", Kept("QuestOrder")), shoot("Priority used")
	Press("QuestPriorityCheck"), TestSay(Kept("QuestPriorityCheck") = "0" && !QuestList.rows[1].on, "priority: switched off")
	dm_QuestPriorityAsk("enable"), Sleep(100), TestSay(MainGui["QuestPriorityCheck"].Value && Kept("QuestPriorityCheck") = "1", "priority: switched on from Discord")
	was := [Form.Value("BlackQuestCheck"), Form.Value("LogQuestCheck"), QuestOff], woods := "Log waikthroughthewoods", said := "" ; Black Bear's story quests follow his box
	Form.SetAnywhere("LogQuestCheck", 1), Form.SetAnywhere("QuestOff", "")
	for on in [0, 1]
		Form.SetAnywhere("BlackQuestCheck", on), said .= Done(woods) Done("Log waikthroughthevoods") Done("Log swayaway") " "
	Form.SetAnywhere("BlackQuestCheck", 0), dm_QuestTicked(woods, 1), said .= Done(woods) Done("Log whispyandcrispy") " ", dm_QuestTicked(woods, 0), said .= Done(woods) " " QuestOff
	TestSay(said = "001 111 10 0 " woods, "priority: Black Bear's story quests follow his box, or their own tick", said)
	Form.SetAnywhere("BlackQuestCheck", was[1]), Form.SetAnywhere("LogQuestCheck", was[2]), Form.SetAnywhere("QuestOff", was[3])
	Done(key) => dm_LogOn(key) ? "1" : "0"
	Press("QuestOrderReset"), TestSay(QuestList.rows[1].key = first && !InStr(Kept("QuestOrder"), "Black") = 0 && InStr(Kept("QuestOrder"), "Beesmas") = 1, "priority: order reset", Kept("QuestOrder"))
	all := ["Polar", "Honey", "Black", "Brown", "Bucko", "Riley", "Beesmas", "Log"], was := Map(), missing := "", passes := [Form.Value("AntPassCheck"), Form.Value("AntPassAction")]
	for name in all
		was[name] := Form.Value(name "QuestCheck")
	Press("PriorityBack"), Form.SetAnywhere("AntPassCheck", 0), Form.SetAnywhere("QuestOff", "Log gummybear"), before := Ticks(), SetTimer(Shut, 200), Press("DoAllQuests"), SetTimer(Shut, 0)
	for name in all
		missing .= (Kept(name "QuestCheck") = "1" && Form.Value(name "QuestCheck")) ? "" : name " "
	TestSay(missing = "" && Kept("QuestOff") = "" && QuestOff = "" && Form.Value("AntPassCheck"), "quests: all ticked with one box", missing QuestOff), shoot("Quests all")
	Press("PriorityOpen"), Sleep(300), missing := ""
	for row in QuestList.rows
		missing .= row.tick ? "" : row.key " "
	TestSay(missing = "", "quests: all ticked in the priority too", missing)
	Ticks(text := "") {
		for name in all
			text .= Form.Value(name "QuestCheck") ? 1 : 0
		return text " " QuestOff " " Form.Value("AntPassCheck") " " MainGui["DoAllQuests"].Value
	}
	Press("PriorityBack"), said := Ticks() "; ", Press("DoAllQuests"), said .= Ticks()
	TestSay(said = "11111111  1 1; " before, "quests: unticked brings back what was ticked", said " / " before)
	Form.SetAnywhere("QuestOff", "")
	for name in all
		Form.SetAnywhere(name "QuestCheck", 1)
	Desk.quests.ShowAll(), said := MainGui["DoAllQuests"].Value, Press("DoAllQuests")
	TestSay(said && InStr(Ticks(), "00000000 ") = 1 && !MainGui["DoAllQuests"].Value, "quests: nothing known from before, all off", said " " Ticks())
	SetTimer(Shut, 200), Press("DoAllQuests"), SetTimer(Shut, 0), Press("BrownQuestCheck")
	TestSay(!MainGui["DoAllQuests"].Value && Kept("QuestsBefore") = "", "quests: one unticked, the box is off too", Kept("QuestsBefore"))
	for name in all
		Form.SetAnywhere(name "QuestCheck", was[name])
	Form.SetAnywhere("AntPassCheck", passes[1]), Form.SetAnywhere("AntPassAction", passes[2])
	Form.SetAnywhere("PolarQuestCheck", 0), Form.SetAnywhere("BlackQuestCheck", 0), dm_QuestOrderShow()
	Shut() => WinExist("All quests ahk_class #32770") ? WinClose() : 0
}
TestSproutPage(shoot) { ; the types of sprouts: there and back, a tick, an order, and back to the usual one
	Press(name) => (SendMessage(0xF5, 0, 0, MainGui[name]), Sleep(400))
	Mouse(msg, x, y) => (SendMessage(msg, 1, y << 16 | x, list.c), Sleep(60))
	Kept(name) => IniRead("settings\dm_config.ini", "Collect", name, "")
	Desk.main.Open("Collect"), Sleep(200), Press("SproutsOpen"), list := Desk.sprouts.list, Sleep(500), names := ""
	for row in list.rows
		names .= row.key (row.tick ? " " : "- ")
	TestSay(Desk.main.window.ui.page = "Sprouts" && names = "Supreme Legendary Epic Gummy Rare Moon Common- ", "sprouts: seven types, all ticked but the common one", names), shoot("Sprouts")
	Mouse(0x201, 32, 195), Mouse(0x202, 32, 195), Mouse(0x201, 32, 15), Mouse(0x202, 32, 15), Sleep(300)
	TestSay(Kept("SproutOff") = "Supreme" && !list.rows[1].on && list.rows[7].on, "sprouts: a tick is kept", Kept("SproutOff"))
	Mouse(0x201, 200, 75), Mouse(0x200, 200, 40)
	Loop 6
		Mouse(0x200, 200, 40 - A_Index * 6)
	Sleep(300), Mouse(0x202, 200, 4), Sleep(700), TestSay(InStr(Kept("SproutOrder"), "Epic,Supreme,Legendary,Gummy") = 1, "sprouts: dragged to the top", Kept("SproutOrder"))
	Press("SproutOrderReset"), TestSay(list.rows[1].key = "Supreme" && Kept("SproutOrder") = "", "sprouts: order reset")
	Press("SproutsBack"), TestSay(Desk.main.window.ui.page = "Collect", "sprouts: back to Collect"), Form.SetAnywhere("SproutOff", "Common")
}
TestSprouts() { ; chat lines as Windows reads them, which one comes first, and a beam of light over a drawn sky
	global SproutOrder := "Rare,Epic", SproutOff := "Common", SproutCheck := 1
	text := ""
	for line in ["[e 7P0INT has planted a pare Sprout... e]", "[A Sprout has appeared... ]", "[An Epic Sprout has appeared...]", "A Supreme Sprout has appeared", "[+25 Treats (from Sprout)]", "A Festive Sprout has appeared", "A Rune has appeared near the Sunflower Field", "a Legendary Sprout has appeared", "A Moon Sprout has appeared", "a Gummy Sprout has appeared"]
		text .= ((one := Sprouts.Type(line)) ? one.type (one.planted ? "+" : "") : "-") " "
	TestSay(text = "Rare+ Common Epic Supreme - - - Legendary Moon Gummy ", "sprouts: the type stands in the chat", text)
	Said(type, y) => {type: type, planted: 0, y: y}
	counts := ""
	for lines in [[Said("Common", 300)], [Said("Common", 260)], [Said("Common", 200), Said("Epic", 300)], [Said("Epic", 120), Said("Epic", 290)], [Said("Epic", 250)]]
		counts .= Sprouts.Fresh(lines).Length
	TestSay(counts = "10110", "sprouts: an old line of the chat isn't a new sprout", counts)
	counts := "", Sprouts.known := [], Sprouts.live := []
	for lines in [[Said("Common", 300)], [Said("Moon", 290)], [Said("Common", 280)], [Said("Moon", 280), Said("Common", 300)]] {
		for one in Sprouts.Fresh(lines)
			Sprouts.live.Push(one), counts .= one.type " "
		counts .= Sprouts.live.Length " "
	}
	TestSay(counts = "Common 1 Moon 1 1 Common 2 ", "sprouts: a line read again with its type is the same sprout", counts)
	now := nowUnix(), Sprouts.live := [{type: "Common", at: now}, {type: "Supreme", at: now}, {type: "Epic", at: now}, {type: "Rare", at: now - 400}]
	TestSay(Sprouts.Waiting().type = "Epic" && Sprouts.live.Length = 2, "sprouts: the highest ticked one that is still there"), Sprouts.live := [], Sprouts.known := [], SproutOrder := "", SproutCheck := 0
	TestSay(Sprouts.Near(28, -55)[1] = "Rose" && Sprouts.Near(-4, -125)[1] = "Pumpkin" && Sprouts.Near(-4, -125)[2] = "Cactus", "sprouts: the field of a place")
	view := Gdip_CreateBitmap(1920, 1017), pen := Gdip_GraphicsFromImage(view), unit := 1017 / 1.400415
	for part in [[0, 300, 0xFF63A8D1], [300, 717, 0xFF2F6B35]]
		brush := Gdip_BrushCreateSolid(part[3]), Gdip_FillRectangle(pen, brush, 0, part[1], 1920, part[2]), Gdip_DeleteBrush(brush)
	nothing := Sprouts.Beams(view).Length
	for at in [20, -30] { ; a camera tilted 23 degrees down sees upright lines lean
		for part in [[0, 300, 0xA2, 0xDC, 0xE0], [300, 1017, 0x75, 0xA8, 0x72]] {
			points := ""
			for corner in [[at - 2.5, part[1]], [at + 2.5, part[1]], [at + 2.5, part[2]], [at - 2.5, part[2]]]
				points .= (A_Index > 1 ? "|" : "") Round(960 + unit * Tan(corner[1] * 0.0174533) * (Cos(0.401426) + (508.5 - corner[2]) / unit * Sin(0.401426)), 1) "," corner[2]
			brush := Gdip_BrushCreateSolid(0xFF000000 | part[3] << 16 | part[4] << 8 | part[5]), spots := StrSplit(points, ["|", ","]), room := Buffer(32)
			for value in spots
				NumPut("Float", value, room, (A_Index - 1) * 4)
			DllCall("gdiplus\GdipFillPolygon", "Ptr", pen, "Ptr", brush, "Ptr", room, "Int", 4, "Int", 0), Gdip_DeleteBrush(brush)
		}
	}
	found := Sprouts.Beams(view), Gdip_DeleteGraphics(pen), Gdip_DisposeImage(view), text := nothing " "
	for beam in found
		text .= Round(beam.at, 1) "/" Round(beam.wide, 1) "/" Round(beam.far) " "
	TestSay(!nothing && found.Length = 2 && Abs(found[1].at + 30) < 0.5 && Abs(found[2].at - 20) < 0.5 && Abs(found[1].wide - 5) < 0.5 && Abs(found[2].wide - 5) < 0.5, "sprouts: beams of light in a picture", text)
}
TestThemes() { ; the colours menu belongs to Mk.39, the other themes can't be changed, also not by colours kept by an older Mark
	Shown() {
		text := ""
		for name in UiTheme.Choices
			text .= MainGui["Hex" name].Value " " MainGui["Reset" name].Enabled " " UiTheme.Chosen[name] "|"
		return text
	}
	Desk.main.Open("Appearance"), Sleep(300)
	IniWrite "#123456", "settings\dm_config.ini", "Appearance", "UiPage"
	dm_ThemeButton(MainGui["ThemeMk39"]), dm_SetColor("Accent", "#00AA11"), dm_ApplyTheme(), before := Shown()
	TestSay(UiTheme.Colors["Accent"] = "00AA11", "theme Mk39: takes the chosen colour", UiTheme.Colors["Accent"])
	for mode in ["Steam", "Charcoal", "Paper"] {
		dm_ThemeButton(MainGui["Theme" mode]), preset := UiTheme.Presets[mode]
		TestSay(UiTheme.Mode = mode && UiTheme.Colors["Page"] = preset["Page"] && UiTheme.Colors["Accent"] = preset["Accent"], "theme " mode ": its own colours", UiTheme.Colors["Page"] " " UiTheme.Colors["Accent"])
		TestSay(Shown() = before, "theme " mode ": colours menu stays", Shown())
		MainGui["HexPlay"].Value := "#ABCDEF", dm_TypeColor(MainGui["HexPlay"])
		TestSay(UiTheme.Colors["Play"] = (preset.Has("Play") ? preset["Play"] : preset["Accent"]), "theme " mode ": can't be changed", UiTheme.Colors["Play"])
		dm_ResetColor(MainGui["ResetPlay"])
	}
	WinGetPos(&x, &y, &w, &h, Desk.main.window), Sleep(400)
	view := Gdip_BitmapFromScreen(x "|" y "|" w "|" h), Gdip_SaveBitmapToFile(view, "settings\test\pages\Theme on Paper.png"), Gdip_DisposeImage(view)
	dm_ThemeButton(MainGui["ThemeMk39"]), TestSay(Shown() = before && UiTheme.Colors["Accent"] = "00AA11", "theme Mk39: back as it was", Shown())
	dm_ResetColor(MainGui["ResetLook"]), IniDelete("settings\dm_config.ini", "Appearance", "UiPage")
}
TestSnail() {
	; fights a pretend Stump Snail for 45 seconds: the walk has to be the AI's, and it has to press keys
	global TokenAI := "Without path", SprinklerType := "Supreme", SnailTime := 0.75, youDied := 0
	pressed := Map(), watch := () => (currentWalk.name = "snail" && Watched())
	SetTimer watch, 50
	Desk.main.window.Hide(), dm_GameFront(), Sleep(1500)
	result := Bosses.StumpSnail()
	SetTimer watch, 0
	TestSay(result = "later", "snail: fights until the time is over", "ended with '" result "'")
	TestSay(pressed.Count > 2, "snail: walks in " pressed.Count " directions", "stands still")
	notes := FileExist(file := "settings\diagnostics\ai\walks.txt") ? FileRead(file) : ""
	TestSay(InStr(notes, "without path"), "snail: the AI did the walking", "no round of the AI ended")
	TestSay(!currentWalk.pid && !GetKeyState(FwdKey) && !GetKeyState("LButton"), "snail: lets go of everything at the end")
	Watched() {
		for key in [FwdKey, LeftKey, BackKey, RightKey]
			if GetKeyState(key)
				pressed[key] := 1
	}
}
TestCrab() {
	; the fight with the Coconut Crab before a pretend game that shows a boss's bar but no field: the AI has to run and stand still, and all ends when the character dies
	global youDied := 0, currentWalk
	die := () => (youDied := 1)
	Desk.main.window.Hide(), dm_GameFront(), Sleep(1500), SetTimer(die, -30000)
	result := Bosses.CoconutCrab()
	TestSay(result = "", "crab: stops when the character dies", "ended with '" result "'")
	notes := FileExist(file := "settings\diagnostics\ai\walks.txt") ? FileRead(file) : ""
	TestSay(InStr(notes, "coconut crab ("), "crab: the AI ran", "no round of the AI ended")
	TestSay(!currentWalk.pid && !GetKeyState(FwdKey) && !GetKeyState("LButton"), "crab: lets go of everything at the end")
	TestSay(!Bosses.Due("CoconutCrab"), "crab: switched off by default", "is due")
	youDied := 0, FileAppend("train|CoconutCrab|0.015`nloop`n", "settings\test_plan.txt", "UTF-8-RAW"), SetTimer(die, -70000), dm_FeatureTest(), said := FileRead("settings\test_results.txt", "UTF-8")
	TestSay(InStr(said, "not won, died") && InStr(said, "1 fights") && !FileExist("settings\test_plan.txt"), "crab: training from a test list", said)
	global CoconutCrabCheck := 1, youDied := 0
	TestSay(Bosses.Due("CoconutCrab"), "crab: due once switched on", "is not due"), Bosses.Note("CoconutCrab")
	TestSay(!Bosses.Due("CoconutCrab"), "crab: rests 36 hours after a win", "is due again")
}
TestTrip() => (Form.Keep("ClockCheck", 0), start())
TestPlay() {
	Form.Keep("ClockCheck", 0), UiTick.Set(TestPause, 1000), start()
}
TestPause() { ; in a real run: pauses with the button, changes the pattern and then the field, and goes on; timers of the script rest in a pause, so UiTick
	static step := 0, since := 0
	Press(name) => (SendMessage(0xF5, 0, 0, MainGui[name]), since := A_TickCount, step++)
	Late() => A_TickCount - since > 60000
	switch step {
		case 0: (state = "Gathering" && currentWalk.pid) ? Press("PauseButton") : 0
		case 1, 4:
			if (A_TickCount - since < 1500)
				return
			TestSay(MacroState = 1 && MainGui["FieldName1"].Enabled, "pause " step ": the settings are open", "state " MacroState)
			if (step = 1)
				Form.SetAnywhere("AdvancedGather", 1), Form.SetAnywhere("FieldPattern1", "Snake"), Form.SetAnywhere("FieldUntilMins1", 7)
			else
				Form.SetAnywhere("FieldName1", "Clover")
			Press(step = 1 ? "PauseButton" : "StartButton")
		case 2:
			if (good := MacroState = 2 && FieldPattern = "Snake" && FieldUntilMins = 7 && currentWalk.pid && state = "Gathering" && InStr(objective, "new settings")) || Late()
				TestSay(good, "pause: the trip goes on with the new pattern", "state " MacroState " " state " " objective " " FieldPattern " " FieldUntilMins), TestSay(!MainGui["FieldName1"].Enabled, "pause: locked again"), step++
		case 3: Press("PauseButton")
		case 5:
			if (good := MacroState = 2 && FieldName = "Clover" && state = "Traveling") || Late()
				TestSay(good, "pause: goes to the new field", "state " MacroState " " state " " objective " " FieldName), FileAppend("done`n", "settings\test\result.txt"), UiTick.Set(TestPause, 0), step++
	}
}
; Quests against questgame.ahk. Windows' reading of text is replaced by what the game says it shows; a visit to a giver by an order to the game
TestVisits := []
TestVisit(giver) {
	global HiveConfirmed := 0, QuestLogRead := 0
	TestVisits.Push(giver), dm_OpenMenu(), QuestOrderSend("talk " giver), Sleep(300), HiveConfirmed := 1
	return 1
}
QuestOrderSend(order) {
	FileAppend(order, "settings\test\order.txt")
	while FileExist("settings\test\order.txt")
		Sleep 30
	Sleep 200
}
QuestClicks() => Integer(StrSplit(FileRead("settings\test\clicks.txt"), " ")[1])
QuestShut() => StrSplit(FileRead("settings\test\clicks.txt"), " ")[2] = "0"
QuestLines(owner, view, *) {
	Gdip_GetImageDimensions(view, &w, &h), found := []
	if (w != 306 || h < 300)
		return found
	Loop Parse FileRead("settings\test\log.txt", "UTF-8"), "`n", "`r"
		if (A_LoopField != "")
			p := StrSplit(A_LoopField, " ", , 5), found.Push({x: Integer(p[1]), y: Integer(p[2]), w: Integer(p[3]), h: Integer(p[4]), text: p[5]})
	return found
}
TestQuests() {
	global
	local kind, name, before, been, start, used, quest
	dm_Ocr.DefineProp("Ready", {call: (*) => 1}), dm_Ocr.DefineProp("Lines", {call: QuestLines})
	HiveConfirmed := 1, GatherFieldBoostedStart := nowUnix() - 3600, dm_GamePlace(dm_Game()), dm_GameTop(dm_Game()), QuestPinCheck := 0
	for kind in ["Ladybugs", "RhinoBeetles", "Spider", "Mantis", "Scorpions", "Werewolf"]
		LastBugrun%kind% := nowUnix()
	for name in ["Polar", "Black", "Bucko", "Riley", "Brown", "Honey", "Beesmas", "Log"]
		IniWrite 0, "settings\dm_config.ini", "Quests", name "QuestCheck"
	IniWrite 0, "settings\dm_config.ini", "Quests", "QuestPinCheck"
	Went() {
		text := ""
		for giver in TestVisits
			text .= giver " "
		return (TestVisits := [], Trim(text))
	}
	Round(what, visits, clicks) {
		before := QuestClicks(), start := A_TickCount, dm_QuestRotate(), dm_OpenMenu(), been := Went(), used := QuestClicks() - before
		TestSay(been = visits && used = clicks && QuestShut(), "quests: " what " (" used " clicks on the tab, " (A_TickCount - start) // 1000 " s)", "visited: " been ", wanted: " visits ", " clicks " clicks" (QuestShut() ? "" : ", left open"))
	}
	Slow(ms) => (QuestOrderSend("slow " ms), QuestLogRead := 0, before := QuestClicks(), dm_OpenMenu("questlog"), dm_OpenMenu(), TestSay(QuestClicks() - before = 2 && QuestShut(), "quests: a game that needs " ms " ms", QuestClicks() - before " clicks, not 2"), QuestOrderSend("slow 0"))
	Slow(300), Slow(900)
	QuestOrderSend("white 1"), before := QuestClicks(), dm_OpenMenu("questlog"), dm_OpenMenu()
	TestSay(QuestClicks() - before = 2 && QuestShut(), "quests: snow behind the tabs", QuestClicks() - before " clicks, not 2"), QuestOrderSend("white 0")
	if !IsSet(HandInQuestCheck) ; an older Mark: only the clicks can be compared
		return
	QuestOrderSend("deaf 1"), Round("nothing ticked, givers don't take them", "Brown Panda Polar", 8)
	QuestOrderSend("deaf 0"), QuestLogRead := 0, Round("tried again only after an hour", "", 2)
	Round("nothing ticked: not even looked at again", "", 0)
	QuestOrderSend("finish Bucko"), QuestLogRead := 0, Round("nothing ticked: a finished one is handed in", "Bucko", 4)
	IniWrite 1, "settings\dm_config.ini", "Quests", "PolarQuestCheck"
	Round("Polar ticked, but not taken an hour ago", "", 0)
	for quest in QuestLog
		dm_Until("HandIn", dm_HandInKey(quest), InStr(quest.letters, "poiar") ? 0 : 3600)
	Round("Polar ticked: hands in and starts the next", "Polar", 2)
	TestSay(QuestGatherField = "Pineapple", "quests: gathers for it", "field " QuestGatherField)
	Round("next round goes by what was read", "", 0)
	TestSay(QuestGatherField = "Pineapple", "quests: still gathers for it", "field " QuestGatherField)
	QuestLogOld := 1, Round("after another trip nothing to look at for a quest that only gathers", "", 0)
	IniWrite 1, "settings\dm_config.ini", "Quests", "BlackQuestCheck"
	Round("no visit to a giver without a quest in the log", "", 0)
	IniWrite 0, "settings\dm_config.ini", "Quests", "BlackQuestCheck"
	IniWrite 1, "settings\dm_config.ini", "Quests", "RileyQuestCheck"
	QuestLogOld := 1, wasRead := QuestLogRead, Round("after another trip it looks at the quest with mobs", "", 2)
	TestSay(QuestLogRead = wasRead, "quests: without reading the whole log")
	IniWrite 0, "settings\dm_config.ini", "Quests", "RileyQuestCheck"
	dm_OpenMenu("questlog"), QuestLogRead := A_TickCount - 400000, fieldOverrideReason := "Quest", dm_LogAfterTrip(""), dm_OpenMenu()
	Round("read at the end of a trip, so not at the hive", "", 0)
	IniWrite 1, "settings\dm_config.ini", "Quests", "BrownQuestCheck"
	LastBrownQuest := nowUnix(), Round("Brown started less than an hour ago", "", 0)
	TestSay(ReadyFrom("Honey") && ReadyFrom("Brown"), "quests: Honey Bee's stays, Brown's waits")
	ReadyFrom(giver) {
		for quest in QuestLog
			if (dm_QuestFinished(quest) && dm_HandInTo(quest) = giver)
				return 1
		return 0
	}
}
; the Sticker Stack against stackgame.ahk
TestStack() {
	global
	MainGui.Hide(), dm_GamePlace(dm_Game()), dm_GameTop(dm_Game()), StickerStackMode := 0
	local began, given
	Try1(what, cells, item, hive, wanted, stays := 1, says := "") {
		global StickerStackCheck := 1, StickerStackItem := item, StickerStackHive := hive, StickerStackCub := StickerStackVoucher := 1, StickerStackTimer := 1940
		QuestOrderSend(cells), WinActivate(dm_Game()), Sleep(200), began := A_TickCount, dm_StackSticker(), given := ""
		try given := FileRead("settings\test\given.txt")
		TestSay(given = wanted && StickerStackCheck = stays && (says = "" || InStr(objective, says)) && StickerStackTimer = 1940 + (wanted != "" && wanted != "tickets" ? 10 : 0), "stack: " what " (" (A_TickCount - began) // 1000 " s)", "gave '" given "', wanted '" wanted "', on " StickerStackCheck ", timer " StickerStackTimer ", last: " state ": " objective)
	}
	Try1("the first ordinary sticker", "ohnnhnnn", "Sticker", 0, "3")
	Try1("one far down the list", "ohohhohooohhoohhooooohhhoono", "Sticker", 1, "27")
	Try1("in the last row", "oooooooooooooooooooooohn", "Sticker+Tickets", 0, "24")
	Try1("a hive skin when no ordinary one is left", "oooooooooooooooohooo", "Sticker", 1, "17")
	Try1("no hive skin without its tick: tickets", "ohhoooohhooooohhooho", "Sticker+Tickets", 0, "tickets")
	Try1("nothing left", "ohho", "Sticker", 0, "", 0)
	Try1("tickets only", "nnnn", "Tickets", 0, "tickets")
	Try1("the game doesn't ask", "nnnn mute", "Sticker", 0, "", , "didn't ask")
	Try1("the window doesn't open", "nnnn dead", "Sticker", 0, "", , "didn't open")
}
; the search for a planter in itemgame.ahk's inventory, and an own planter the macro had lost track of
TestItems() {
	global
	MainGui.Hide(), dm_GamePlace(dm_Game()), dm_GameTop(dm_Game())
	local low := "Basic Egg|Gold Egg|Diamond Egg|Star Egg|Gifted Gold Egg|Royal Jelly|Star Jelly|Rascal Bee Egg|Gifted Frosty Bee Egg|Festive Bee Jelly|Gummy Bee Jelly|Puppy Bee Jelly|Tabby Bee Jelly|Vicious Bee Jelly"
		, high := "Ticket|Glitter|Glue|Oil|Enzymes|Treat|Star Treat|Strawberry|Pineapple|Blueberry|Neonberry|Moon Charm|Gingerbread Bear", bag := "|Pink Balloon|Red Balloon|White Balloon|Black Balloon|Soft Wax|Hard Wax|Caustic Wax|Swirled Wax|Slot Swapper|"
	Try1(what, items, found, passed, most) {
		FileAppend(items, "settings\test\items.txt", "UTF-8"), Sleep(500), WinActivate(dm_Game()), Sleep(200), began := A_TickCount
		y := dm_InventorySearch("PesticidePlanter", "up", 4), rolled := 0
		Sleep 100
		try rolled := FileRead("settings\test\rolled.txt")
		TestSay(!!y = found && ItemList.passed = passed && rolled <= most, "inventory: " what " (" (A_TickCount - began) // 1000 " s, " rolled " rows up)", "found " (!!y) ", passed " ItemList.passed)
	}
	Try1("a planter among others", high bag "Paper Planter|Plastic Planter|Candy Planter|Tacky Planter|Pesticide Planter|" low, 1, 0, 20)
	Try1("the only planter", high bag "Pesticide Planter|" low, 1, 0, 20)
	Try1("not there, stops after the planters", high bag "Paper Planter|Ticket Planter|Plastic Planter|Candy Planter|" low, 0, 1, 24)
	Try1("not there, no planter at all", high bag low, 0, 1, 20)
	Try1("nothing known above the planters: to the top", high "|Plastic Planter|" low, 0, 0, 200)
	Try1("few items, all in sight at once", "Ticket|Soft Wax|Pesticide Planter|Basic Egg", 1, 0, 200)
	TestSay(dm_PlanterRead(dm_Letters("Harvest the Pesticide`nPlanter")) = "PesticidePlanter" && dm_PlanterRead(dm_Letters("Harvest the Heat-Treated Planter")) = "HeatTreatedPlanter" && dm_PlanterRead(dm_Letters("Harvest The Planter Of Plenty")) = "PlanterOfPlenty"
		&& dm_PlanterRead(dm_Letters("Harvest the Blue Clay Planter")) = "BlueClayPlanter" && dm_PlanterRead(dm_Letters("Spend 10 Tickets to Use the Ant Pass Dispenser")) = "", "planters: the sign's planter is known")
	local i
	Stands(what, sign, slot, wanted) {
		TestKind := sign, TestFetched := "", said := dm_PlanterStands("PesticidePlanter", "Spider", slot)
		TestSay(said = (wanted != "") && TestFetched = wanted, "planters: " what, "said " said ", fetched '" TestFetched "'")
	}
	Loop 3
		dm_PlanterEmpty(A_Index)
	Stands("no sign, nothing is fetched", "", 1, "")
	Stands("a lost one is harvested where it stands", "PesticidePlanter", 2, "2 PesticidePlanter Spider Motivating 1 1")
	Stands("one the macro knows of is left to its own trip", "PesticidePlanter", 1, "")
	dm_PlanterEmpty(2)
	Stands("another kind in the way is harvested too (own order)", "TackyPlanter", 0, "1 TackyPlanter Spider Motivating 1 1")
	IniWrite "Spider:Motivating:1000", "settings\dm_config.ini", "Planters", "WherePesticidePlanter"
	local times := 0
	Loop 5
		dm_PlanterEmpty(1), dm_PlanterEmpty(2), times += dm_PlanterBack("PesticidePlanter", 2)
	TestSay(times = 3, "planters: goes back three times for one that couldn't be fetched", times)
	dm_PlanterEmpty(2)
}
TestKind := "", TestFetched := ""
TestFetch(i, there) {
	global TestFetched := i " " PlanterName%i% " " PlanterField%i% " " PlanterNectar%i% " " there " " (PlanterHarvestTime%i% < nowUnix())
	return 1
}
