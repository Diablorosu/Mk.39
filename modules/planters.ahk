dm_Planters() {
	global
	if ((PlanterMode != 1 && PlanterMode != 2) || dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt())
		return
	if (PlanterMode = 2 && AutoFieldBoostActive && FieldLastBoostedBy = "dice" && nowUnix() - FieldLastBoosted > 360 && nowUnix() - FieldLastBoosted < 900)
		return
	dm_PlanterPhotos()
	(PlanterMode = 1) ? dm_PlanterCycles() : dm_PlanterNectars()
}
dm_PlanterSet(key, i, value) {
	global
	global LastComfortingField, LastRefreshingField, LastSatisfyingField, LastMotivatingField, LastInvigoratingField
		, PlanterNectar1, PlanterNectar2, PlanterNectar3, PlanterEstPercent1, PlanterEstPercent2, PlanterEstPercent3
		, PlanterGlitter1, PlanterGlitter2, PlanterGlitter3, PlanterGlitterC1, PlanterGlitterC2, PlanterGlitterC3
		, PlanterHarvestFull1, PlanterHarvestFull2, PlanterHarvestFull3, PlanterHarvestNow1, PlanterHarvestNow2, PlanterHarvestNow3
		, MPlanterSmoking1, MPlanterSmoking2, MPlanterSmoking3, MPlanterHold1, MPlanterHold2, MPlanterHold3, PlanterSS1, PlanterSS2, PlanterSS3
	%key%%i% := value
	IniWrite value, "settings\dm_config.ini", "Planters", key i
}
dm_PlanterNote(key, i := "") => IniRead("settings\dm_config.ini", "Planters", key i, 0)
dm_PlanterFill(i, name, field, nectar, due, adds := 0) {
	dm_PlanterSet("PlanterName", i, name), dm_PlanterSet("PlanterField", i, field), dm_PlanterSet("PlanterNectar", i, nectar)
	dm_PlanterSet("PlanterHarvestTime", i, due), dm_PlanterSet("PlanterEstPercent", i, adds)
}
dm_PlanterEmpty(i) {
	dm_PlanterFill(i, "None", "None", "None", 2147483647)
	for key in ["PlanterGlitter", "PlanterGlitterC", "PlanterHarvestNow", "MPlanterSmoking", "MPlanterHold"]
		dm_PlanterSet(key, i, 0)
	dm_PlanterSet("PlanterHarvestFull", i, "")
}
dm_PlanterRow(name, field) {
	for known, rows in FieldPlanters()
		if (known = field)
			for row in rows
				if (row.name = name)
					return row
	return 0
}
dm_PlanterState() {
	global
	local s := {wants: [], has: Map(), slots: [], planters: Map(), fields: Map(), last: Map(), most: MaxAllowedPlanters, here: "", now: nowUnix()
		, sip: GatherFieldSipping && !GotoPlanterField, hours: HarvestInterval, aside: dm_Aside
		, way: AutomaticHarvestInterval ? "auto" : HarvestFullGrown ? "grown" : "hours"}, field, nectar, name
	for field, nectar in FieldNectar() {
		s.fields[field] := %StrReplace(field, " ")%FieldCheck
		if (field = CurrentField)
			s.here := field
		if !s.has.Has(nectar)
			s.has[nectar] := dm_NectarPercent(nectar), s.last[nectar] := Last%nectar%Field
	}
	for name in PlanterHours()
		s.planters[name] := %name%Check
	Loop 5
		if (n%A_Index%priority != "None")
			s.wants.Push({nectar: StrTitle(n%A_Index%priority), least: n%A_Index%minPercent})
	Loop 3
		s.slots.Push(PlanterName%A_Index% = "None" ? {name: "", field: "", nectar: "", due: 2147483647, adds: 0}
			: {name: PlanterName%A_Index%, field: PlanterField%A_Index%, nectar: StrTitle(PlanterNectar%A_Index%), due: PlanterHarvestTime%A_Index%, adds: PlanterEstPercent%A_Index%})
	return s
}
dm_PlanterNectars() {
	global
	local plan, slot, i, placedAt := Map(), one
	Loop 3
		dm_PlanterSet("MPlanterHold", A_Index, 0), dm_PlanterSet("MPlanterSmoking", A_Index, 0)
	dm_PlanterAdopt()
	plan := PlanterPlan(dm_PlanterState())
	if AutomaticHarvestInterval {
		Loop 3
			placedAt[A_Index] := dm_PlanterNote("PlanterPlaced", A_Index)
		if ((i := plan.GiveUp(placedAt)) && PlanterHarvestTime%i% > nowUnix()) {
			dm_setStatus("Nectar", plan.Waiting()[1].nectar " is inactive, so " PlanterName%i% " (" PlanterField%i% ") is harvested early")
			dm_PlanterSet("PlanterHarvestTime", i, nowUnix() - 1)
		}
	}
	Loop 2 {
		plan := PlanterPlan(dm_PlanterState())
		for i in plan.FetchEarly()
			dm_PlanterSet("PlanterHarvestTime", i, nowUnix() - 1)
		Loop 3
			if (PlanterName%A_Index% != "None" && PlanterField%A_Index% != "None" && PlanterHarvestTime%A_Index% < nowUnix())
				dm_PlanterFetchSurely(A_Index)
	}
	plan := PlanterPlan(dm_PlanterState())
	if (!plan.Room() || !plan.s.wants.Length || !plan.EmptySlot())
		return
	AutomaticHarvestInterval ? dm_PlantForAuto(plan) : dm_PlantInRounds(plan)
	dm_endWalk(), dm_OpenMenu()
}
dm_PlanterFetchSurely(i) {
	global
	Loop 5
		if dm_FetchPlanter(i)
			return
	dm_setStatus("Error", "Failed to harvest " PlanterName%i% " in " PlanterField%i% "!")
	dm_PlanterEmpty(i)
}
dm_PlantInRounds(plan) {
	local round := PlanterRound(plan), one, result := "", before := ""
	while (one := round.Next()) {
		result := dm_PlacePlanter(one.planter.name, one.field, one.slot, result = "missing" && one.field = before)
		before := one.field
		if (result = "placed")
			dm_PlanterKeep(plan, one)
		round.Tell(result)
		if (result = "taken")
			dm_PlanterLast(one.nectar, one.field)
	}
	if round.gaveUp
		dm_PlanterLimit(plan.s.most, "Failed to place planter in 10 tries!")
}
dm_PlantForAuto(plan) {
	local tried := Map(), one, result, row, there
	Loop 8 {
		plan.s.now := nowUnix(), plan.missing.Clear()
		if !(one := plan.Best(tried))
			return
		tried[one.nectar] := 1, there := 0
		dm_setStatus("Nectar", one.nectar " runs out first (" Round(one.hours, 1) " hours left)")
		Loop 6 {
			result := dm_PlacePlanter(one.planter.name, one.field, one.slot, there)
			if (result = "full")
				return
			if (result = "placed")
				dm_PlanterKeep(plan, one)
			else if (result = "taken")
				dm_Aside(one.field, 1), dm_PlanterLast(one.nectar, one.field), plan.s.last[one.nectar] := one.field, tried.Delete(one.nectar)
			if (result = "placed" || result = "taken")
				break
			if (there := result = "missing") {
				plan.missing[one.planter.name] := 1
				if !(row := plan.PlanterFor(one.field))
					break
				one.planter := row
			}
		}
		dm_endWalk()
	}
}
dm_PlanterLast(nectar, field) {
	global
	Last%nectar%Field := field
	IniWrite field, "settings\dm_config.ini", "Planters", "Last" nectar "Field"
}
dm_PlanterLimit(most, why) {
	global
	dm_KeepSetting("MaxAllowedPlanters", most)
	dm_setStatus("Error", why "`nMaxAllowedPlanters has been reduced.")
}
dm_PlanterKeep(plan, one) {
	local found, i, now := nowUnix(), name := one.planter.name
	plan.s.now := now, plan.s.has[one.nectar] := dm_NectarPercent(one.nectar)
	found := plan.Harvest(one.planter, one.nectar)
	plan.s.slots[one.slot] := {name: name, field: one.field, nectar: one.nectar, due: found.due, adds: found.adds}, plan.s.last[one.nectar] := one.field
	dm_PlanterFill(one.slot, name, one.field, one.nectar, found.due, found.adds)
	for i in found.along
		if (i != one.slot)
			dm_PlanterSet("PlanterHarvestTime", i, found.due), plan.s.slots[i].due := found.due
	dm_PlanterLast(one.nectar, one.field)
	IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
	IniWrite now, "settings\dm_config.ini", "Planters", "PlanterPlaced" one.slot
	if !(name ~= "^(Paper|Ticket)Planter$")
		IniWrite one.field ":" one.nectar ":" now, "settings\dm_config.ini", "Planters", "Where" name
}
dm_NectarPercent(nectar) {
	global windowX, windowY
	static colours := Map("Comforting", 0x7E9EB3, "Refreshing", 0x78B375, "Satisfying", 0xB398A7, "Motivating", 0x937DB3, "Invigorating", 0xB35951)
		, dot := Gdip_CreateBitmap(1, 1), height := 38
	local colour := colours[StrTitle(nectar)], hwnd := dm_Game(), below := dm_GameTop(hwnd), view, spot, x, y, full := 0
	dm_GamePlace(hwnd)
	view := dm_Picture(windowX, windowY + below + 30, 861, 160)
	Gdip_SetPixel(dot, 0, 0, 0xFF000000 | colour)
	if (view.bitmap <= 0 || dm_Seen(view.bitmap, dot, &spot, , , , 121) != 1)
		return 0
	spot := StrSplit(spot, ","), x := windowX + spot[1], y := view.y + spot[2]
	while (full < height && view.Color(x, y + full) = colour)
		full++
	return (full >= height) ? 99.99 : Round(full / height * 100)
}
dm_Aside(name, set := 0) => !!(set ? dm_Until("Aside", name, set > 0 ? 3600 : 0) : dm_Until("Aside", name))
dm_PlanterBack(name, i) {
	global
	local at := StrSplit(IniRead("settings\dm_config.ini", "Planters", "Where" name, ""), ":"), tries
	if (at.Length < 3)
		return 0
	tries := (at.Length > 3) ? Integer(at[4]) : 0 ; up to three times, as a walk there can fail too
	IniWrite tries < 2 ? at[1] ":" at[2] ":" at[3] ":" tries + 1 : "", "settings\dm_config.ini", "Planters", "Where" name
	Loop 3
		if (PlanterName%A_Index% = name || PlanterField%A_Index% = at[1])
			return 0
	dm_setStatus("Checking", name " may still be in " at[1] ", going back for it")
	dm_PlanterFill(i, name, at[1], at[2], nowUnix() - 1)
	IniWrite at[3], "settings\dm_config.ini", "Planters", "PlanterPlaced" i
	return 1
}
dm_PlanterAdopt() {
	global
	local at := StrSplit(IniRead("settings\dm_config.ini", "Planters", "PlanterPending", ""), "|"), nectar := "", field, one, i := 0
	if (at.Length != 3)
		return
	IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
	for field, one in FieldNectar()
		if (field = at[2])
			nectar := one
	Loop 3 {
		if (PlanterName%A_Index% = at[1] || PlanterField%A_Index% = at[2])
			return
		if (!i && PlanterName%A_Index% = "None")
			i := A_Index
	}
	if (!i || !nectar)
		return
	dm_setStatus("Found", at[1] " (" at[2] "), placed before the macro was closed")
	dm_PlanterFill(i, at[1], at[2], nectar, at[3] + 7200, 8.3)
	IniWrite at[3], "settings\dm_config.ini", "Planters", "PlanterPlaced" i
}
dm_CycleStep(i) {
	global
	local step := PlanterManualCycle%i%, name := MSlot%i%Cycle%step%Planter
	return {name: StrReplace(name, " ") (name = "Planter Of Plenty" || name = "" ? "" : "Planter"), field: MSlot%i%Cycle%step%Field, nr: step}
}
dm_CycleOn(i) {
	global
	PlanterManualCycle%i% := (PlanterManualCycle%i% >= dm_Cycles(i)) ? 1 : PlanterManualCycle%i% + 1
	Loop 3
		dm_KeepSetting("PlanterManualCycle" A_Index, Min(PlanterManualCycle%A_Index%, dm_Cycles(A_Index)))
}
dm_PlanterCycles() {
	global
	local i, row
	Loop 6 {
		i := Mod(A_Index - 1, 3) + 1
		if !MSlot%i%Cycle1Field
			continue
		if (PlanterField%i% = "None")
			dm_PlanterSet("PlanterHarvestNow", i, 0)
		if (!MPuffModeA || !MPuffMode%i% || PlanterField%i% = "None" || PlanterHarvestNow%i%)
			dm_PlanterSet("MPlanterHold", i, 0), dm_PlanterSet("MPlanterSmoking", i, 0)
		if (PlanterHarvestTime%i% >= 2147483647) {
			dm_PlantCycle(i)
			continue
		}
		if (MPlanterHold%i% || PlanterName%i% = "None" || PlanterField%i% = "None")
			continue
		if (nowUnix() >= PlanterHarvestTime%i%)
			dm_FetchPlanter(i)
		if (dm_GlitterDue(i) && PlanterHarvestFull%i% == "Full" && (row := dm_PlanterRow(PlanterName%i%, PlanterField%i%))
			&& PlanterHarvestTime%i% - nowUnix() >= Round(row.hours * 1800))
			dm_GlitterPlanter(i)
	}
}
dm_GlitterDue(i) {
	global
	return PlanterGlitterC%i% && !PlanterGlitter%i% && nowUnix() - LastGlitter >= 900
}
dm_PlantCycle(i, here := "") {
	global
	local step, row, due, other, nectar := "", field, one
	Loop {
		if (A_Index > dm_Cycles(i))
			return
		step := dm_CycleStep(i)
		if !(PlanterField1 = step.field || PlanterField2 = step.field || PlanterField3 = step.field || PlanterName1 = step.name || PlanterName2 = step.name || PlanterName3 = step.name)
			break
		dm_CycleOn(i)
	}
	if ((here != "" && step.field != here) || dm_PlacePlanter(step.name, step.field, 0, here != "") != "placed")
		return
	for field, one in FieldNectar()
		if (field = step.field)
			nectar := one
	if (MSlot%i%Cycle%step.nr%AutoFull = "Full" && row := dm_PlanterRow(step.name, step.field))
		due := nowUnix() + Round(row.hours * 3600)
	else {
		due := nowUnix() + Integer(3600 * ((MHarvestInterval = "30 mins") ? 0.5 : Number(StrSplit(MHarvestInterval, " ")[1])))
		Loop 3
			if ((other := PlanterHarvestTime%A_Index%) < due && other > due - 300)
				due := other
	}
	dm_PlanterFill(i, step.name, step.field, nectar, due)
	dm_PlanterSet("PlanterGlitter", i, 0), dm_PlanterSet("PlanterGlitterC", i, MSlot%i%Cycle%step.nr%Glitter)
	dm_PlanterSet("PlanterHarvestFull", i, MSlot%i%Cycle%step.nr%AutoFull)
	IniWrite nowUnix(), "settings\dm_config.ini", "Planters", "PlanterPlaced" i
	if dm_GlitterDue(i)
		dm_GlitterPlanter(i, 1)
}
; right after a harvest: when the next planter in the order belongs in this same field, it is placed at once
dm_PlantAgain(i, field) {
	global
	local plan, one
	if (PlanterMode = 1)
		return dm_PlantCycle(i, field)
	plan := PlanterPlan(dm_PlanterState())
	if (!plan.Room() || !plan.s.wants.Length)
		return
	one := AutomaticHarvestInterval ? plan.Best(Map()) : PlanterRound(plan).Next()
	if (one && one.field = field && dm_PlacePlanter(one.planter.name, field, one.slot, 1) = "placed")
		dm_PlanterKeep(plan, one)
}
dm_GlitterPlanter(i, there := 0) {
	global
	dm_setShiftLock(0)
	if !there {
		dm_Reset(1, 0), dm_OpenMenu("itemmenu")
		dm_setStatus("Traveling", "Glitter: " PlanterName%i% " (" PlanterField%i% ")")
		dm_gotoPlanter(PlanterField%i%, 0)
	}
	if !dm_TakeItem("glitter") {
		dm_setStatus("Missing", "Glitter"), dm_endWalk()
		return
	}
	LastGlitter := nowUnix()
	IniWrite LastGlitter, "settings\dm_config.ini", "Boost", "LastGlitter"
	dm_setStatus("Boosted", "Glitter: " PlanterName%i%)
	dm_PlanterSet("PlanterGlitter", i, LastGlitter)
	dm_PlanterSet("PlanterHarvestTime", i, LastGlitter + Integer((PlanterHarvestTime%i% - LastGlitter) * 0.75))
}
dm_TakeItem(name) {
	global windowX, windowY, windowWidth, windowHeight, bitmaps
	local hwnd, spot, top, view, seen, asked
	if !(spot := dm_InventorySearch(name, "up", 4))
		return 0
	dm_GamePlace()
	MouseMove windowX + spot[1], windowY + spot[2]
	dm_WalkWait "T120 L"
	dm_endWalk()
	if (name != "glitter")
		dm_setStatus("Placing", name)
	hwnd := dm_Game(), top := dm_GameTop(hwnd) + 150
	Look() => (dm_GamePlace(hwnd), Gdip_BitmapFromScreen(windowX "|" windowY + top "|" windowWidth // 2 "|" Max(480, windowHeight - top)))
	seen := 0
	Loop 40 {
		view := Look(), seen := dm_Seen(view, bitmaps["item"], , , , 6, , 2) = 1
		Gdip_DisposeImage(view)
		if seen
			break
		Sleep 50
	}
	if !seen
		return -1
	Loop 10 {
		view := Look()
		seen := dm_Seen(view, bitmaps[name], &spot, , , 306, , 10, , 5) = 1
		asked := name != "glitter" && dm_Seen(view, bitmaps["yes"], , windowWidth // 2 - 250, , , , 2, , 2) = 1
		Gdip_DisposeImage(view)
		if (!seen || asked)
			break
		dm_Drag(windowX + 30, windowY + top + StrSplit(spot, ",")[2] + 40, windowX + windowWidth // 2, windowY + windowHeight // 2, 5)
		Sleep 200
	}
	return 1
}
dm_Answer(word) {
	global windowX, windowY, windowWidth, windowHeight, bitmaps
	local hwnd := dm_Game(), left, top, view, spot, there
	dm_GamePlace(hwnd), left := windowX + windowWidth // 2 - 250, top := windowY + windowHeight // 2 - 52
	view := Gdip_BitmapFromScreen(left "|" top "|500|150")
	there := dm_Seen(view, bitmaps[word], &spot, , , , , 2, , (word = "yes") ? 2 : 3) = 1
	Gdip_DisposeImage(view)
	if !there
		return 0
	spot := StrSplit(spot, ",")
	MouseMove left + spot[1], top + spot[2]
	Sleep 150
	Click
	Sleep 100
	MouseMove windowX + 350, windowY + dm_GameTop(hwnd) + 100
	return 1
}
dm_PlacePlanter(name, field, slot, there := 0) {
	local result := dm_PlaceHere(name, field, slot, there), times := Integer(IniRead(Flight.learned, "Inward", field, 0)), step := Flight.Inward(field, 1)
	if (result != "lost" || step = "" || dm_FileWay("gtp", field) != "")
		return result
	Loop 3 {
		dm_setStatus("Detected", "Not in the " field " field, trying further in"), dm_WalkCode(step), dm_OpenMenu("itemmenu")
		Loop 48 {
			if dm_imgSearch("standing.png", 30, "lowright")[1]
				break
			Sleep 250
		}
		if ((result := dm_PlaceHere(name, field, slot, 1)) != "lost") {
			if (result = "placed")
				IniWrite times + A_Index, Flight.learned, "Inward", field
			break
		}
	}
	return result
}
dm_PlaceHere(name, field, slot, there) {
	global
	local found, asked := 0, picture, meaning, result := "placed"
	dm_setShiftLock(0)
	if !there {
		dm_Reset(1, 0), dm_OpenMenu("itemmenu")
		dm_setStatus("Traveling", name " (" field ")")
		dm_gotoPlanter(field, 0)
	} else
		dm_OpenMenu("itemmenu")
	found := dm_TakeItem(name)
	if !found {
		dm_WalkWait "T120 L"
		if dm_PlanterStands(name, field, slot)
			return "full"
	}
	if (!found && slot && ItemList.passed) {
		dm_Aside(name, 1)
		if dm_PlanterBack(name, slot)
			return "full"
	} else if (!found && slot) {
		dm_setStatus("Searching", name " in the inventory, second look")
		Loop 5 {
			dm_SendInput "{" ZoomOut "}"
			Sleep 100
		}
		if !(found := dm_TakeItem(name)) {
			dm_Aside(name, 1)
			if dm_PlanterBack(name, slot)
				return "full"
		}
	}
	if (found = 1) {
		if slot
			IniWrite name "|" field "|" nowUnix(), "settings\dm_config.ini", "Planters", "PlanterPending"
		Loop 150 {
			if (asked := dm_Answer("yes"))
				break
			Sleep Mod(A_Index, 3) ? 50 : 150
		}
	}
	if !asked {
		IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
		dm_setStatus("Missing", name)
		return "missing"
	}
	Loop 10 {
		Sleep 100
		for picture, meaning in Map("3Planters.png", "full", "planteralready.png", "taken", "standing.png", "lost")
			if (result = "placed" && dm_imgSearch(picture, 30, "lowright")[1] = 0)
				result := meaning
		if (result != "placed")
			break
	}
	if (result = "placed")
		return result
	IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
	if (result = "full") {
		slot ? dm_PlanterLimit(Max(0, MaxAllowedPlanters - 1), "3 Planters already placed!") : dm_setStatus("Error", "3 Planters already placed!")
		Sleep 500
	}
	return (result = "taken" && dm_PlanterStands("", field, slot)) ? "full" : result
}
; an own planter the macro no longer knows of stands where the character wants to place one: taken over and harvested, or kept until it is ripe
dm_PlanterStands(name, field, slot) {
	global
	local kind := dm_SeesE() ? dm_PlanterSign(name) : "", i := slot, one, nectar := ""
	if (kind = "")
		return 0
	Loop 3 {
		if (PlanterName%A_Index% = kind || PlanterField%A_Index% = field)
			return 0
		if (!i && PlanterName%A_Index% = "None")
			i := A_Index
	}
	if (!i || !(one := dm_PlanterRow(kind, field)))
		return 0
	nectar := FieldNectar().Get(field, "")
	dm_setStatus("Found", kind " still stands in " field)
	dm_PlanterFill(i, kind, field, nectar, nowUnix() - 1), dm_PlanterSet("PlanterHarvestFull", i, "Full")
	IniWrite nowUnix() - Round(one.hours * 3600), "settings\dm_config.ini", "Planters", "PlanterPlaced" i
	dm_OpenMenu(), dm_FetchPlanter(i, 1)
	return 1
}
dm_PlanterSign(name) { ; "Harvest the Pesticide Planter"
	local look, letters, kind, harvest := 0
	if !dm_Ocr.Ready()
		return ""
	Loop 2 {
		for look in [[3, 1], [2, 0], [2, 1], [3, 0]] {
			if (kind := dm_PlanterRead(letters := dm_Letters(dm_SignText(, look*))))
				return kind
			harvest := harvest || letters ~= "harvest.*pian"
		}
		Sleep 300
	}
	return harvest ? name : ""
}
dm_PlanterRead(letters) {
	local kind, hours
	if (letters ~= "harvest")
		for kind, hours in PlanterHours()
			if InStr(letters, dm_Letters(RegExReplace(kind, "Planter$")))
				return kind
	return ""
}
dm_FetchPlanter(i, there := 0) {
	global
	local name := PlanterName%i%, field := PlanterField%i%, cycles := PlanterMode = 1, loot := cycles ? MGatherPlanterLoot : GatherPlanterLoot
		, hold := cycles && MPuffModeA = 1 && MPuffMode%i% = 1 && !PlanterHarvestNow%i%, grown := cycles ? PlanterHarvestFull%i% == "Full" : HarvestFullGrown = 1
	dm_setShiftLock(0)
	if !there {
		dm_Reset(1, 0)
		dm_setStatus("Traveling", name " (" field ")")
		dm_gotoPlanter(field)
	}
	dm_setStatus(hold ? "Checking" : "Collecting", name " (" field ")")
	if !dm_PlanterInReach(name, field) {
		dm_setStatus("Checking", "Phantom Planter: " name)
		dm_GameFront()
		if !dm_InventorySearch(name, "up", 4)
			return cycles
		dm_setStatus("Found", name ". Clearing Data.")
		dm_SlotDone(i, name, field)
		return 1
	}
	if hold {
		Sleep 200
		dm_PlanterTimeUpdate(field)
		Sleep 1000
		if (nowUnix() >= PlanterHarvestTime%i%) {
			dm_setStatus("Holding", name " (" field ")")
			Sleep 2000
			dm_PlanterSet("MPlanterHold", i, 1)
		}
		return 1
	}
	dm_PressE()
	if !dm_PromptGone()
		return 0
	Sleep 50
	if (grown && !PlanterHarvestNow%i%) {
		Loop 3 {
			if dm_Answer("no") {
				dm_PlanterTimeUpdate(field)
				return 1
			}
			Sleep 50
		}
	} else if !dm_ConfirmHarvest(i, name, field)
		return 0
	dm_SlotDone(i, name, field)
	TotalPlantersCollected++, SessionPlantersCollected++
	PostSubmacroMessage("StatMonitor", 0x5555, 4, 1)
	IniWrite TotalPlantersCollected, "settings\dm_config.ini", "Status", "TotalPlantersCollected"
	IniWrite SessionPlantersCollected, "settings\dm_config.ini", "Status", "SessionPlantersCollected"
	Sleep 1000
	dm_PlantAgain(i, field), dm_OpenMenu()
	if (loot = 1) {
		dm_setStatus("Looting", name " Loot")
		dm_createWalk(dm_Walk(7, BackKey, RightKey))
		dm_WalkWait "D T5 L"
		dm_WalkWait "T20 L"
		dm_endWalk()
		dm_loot(9, 5, "left")
	}
	if ((cycles ? MConvertFullBagHarvest : ConvertFullBagHarvest) = 1 && BackpackPercent >= 95)
		dm_HomeFromPlanter(field, loot = 1)
	return 1
}
dm_SlotDone(i, name, field) {
	global
	local step
	if (PlanterMode = 1 && (step := dm_CycleStep(i)).name = name && step.field = field)
		dm_CycleOn(i)
	dm_Aside(name) && dm_Aside(name, -1), dm_Aside(field) && dm_Aside(field, -1)
	dm_PlanterEmpty(i)
}
dm_PlanterInReach(name, field) {
	Loop 5 {
		if (dm_imgSearch("e_button.png", 10)[1] = 0)
			return 1
		Sleep 200
	}
	dm_setStatus("Searching", name " (" field ")")
	return dm_searchForE()
}
dm_PromptGone() {
	global windowX, windowY, windowWidth, bitmaps
	local hwnd := dm_Game(), below := dm_GameTop(hwnd), view, there
	Loop 50 {
		dm_GamePlace(hwnd)
		view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + below + 36 "|200|120")
		there := dm_Seen(view, bitmaps["e_button"], , , , , , 30)
		Gdip_DisposeImage(view)
		if (there = 0)
			return 1
		Sleep 100
	}
	return 0
}
dm_ConfirmHarvest(i, name, field) {
	local row := dm_PlanterRow(name, field), needs := row ? row.hours * 3600 : 0, age := nowUnix() - dm_PlanterNote("PlanterPlaced", i), answered := 0
		, young := age < 0.6 * needs, looks := young ? 40 : (age >= 1.05 * needs) ? 3 : 25
	Loop {
		if (A_Index > (answered ? 40 : looks))
			break
		if dm_Answer("yes") {
			answered := 1
			continue
		}
		if answered
			return 1
		Sleep 50
	}
	if (!answered && !young)
		return 1
	dm_setStatus("Warning", name " (" field "): the question whether to harvest it " (answered ? "stays open" : "wasn't seen") ", trying again")
	return 0
}
dm_HomeFromPlanter(field, looted) {
	global
	local there
	if (looted && (field = "Cactus" || field = "Sunflower")) {
		Sleep 200
		dm_Move(Round(27000 / MoveSpeedNum), RightKey)
		Sleep 200
	}
	there := dm_walkFrom(field)
	DisconnectCheck()
	if there
		dm_HomeMisses(field, dm_findHiveSlot())
}
dm_PlanterPhotos() {
	global
	local i, field, hidden
	Loop 3 {
		i := A_Index, field := PlanterField%i%
		if !PlanterSS%i%
			continue
		dm_setShiftLock(0)
		dm_Reset(1, 0)
		dm_setStatus("Traveling", PlanterName%i% " (" field ")")
		dm_gotoPlanter(field, 1)
		dm_SendInput "{" ZoomIn " 2}"
		if (field = "Rose" || field = "Mountain Top") {
			Sleep 200
			dm_SendInput "{" RotRight " 3}"
		}
		if (field ~= "i)^(Bamboo|Rose|Cactus|Mountain Top)$")
			Loop 3 {
				Sleep 200
				dm_SendInput "{" ZoomOut " 2}"
			}
		Sleep 2000
		dm_setStatus("Screenshot", PlanterName%i% " (" field ")")
		Sleep 2000
		dm_PlanterSet("PlanterSS", i, 0)
	}
}
dm_Cycles(slot) {
	global
	Loop 9
		if (MSlot%slot%Cycle%A_Index%Field = "")
			return Max(A_Index - 1, 1)
	return 9
}
