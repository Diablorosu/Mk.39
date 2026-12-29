/*
Diablo Macro - planters: placing, fetching, glitter, pictures.
What goes where is decided in lib\PlanterPlan.ahk; this file walks, looks, and clicks. Two ways to use it (setting PlanterMode):
1 = the player's own cycles per slot, 2 = by nectar.
Each of the three slots is kept in the settings Planter<Name|Field|Nectar|HarvestTime|EstPercent|Glitter|GlitterC|HarvestFull|HarvestNow><slot>;
an empty slot has the name "None" and the harvest time 2147483647.
*/

dm_Planters() {
	global
	if ((PlanterMode != 1 && PlanterMode != 2) || dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt())
		return
	; the stacked field boost is lost when the character is away while it runs out
	if (PlanterMode = 2 && AutoFieldBoostActive && FieldLastBoostedBy = "dice" && nowUnix() - FieldLastBoosted > 360 && nowUnix() - FieldLastBoosted < 900)
		return
	dm_PlanterPhotos()
	(PlanterMode = 1) ? dm_PlanterCycles() : dm_PlanterNectars()
}

;;;;;;;; the slots

dm_PlanterSet(key, i, value) {
	global
	; names that are only put together while the macro runs must be written out once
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

;;;;;;;; by nectar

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
	; twice, because what is on the way home can change while the character walks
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
		; a missing planter is noticed in the field, so the next one is tried without a new walk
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
			else if (result = "taken") ; a planter unknown to the macro: another field for this nectar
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
	MaxAllowedPlanters := most, MainGui["MaxAllowedPlanters"].Value := most
	IniWrite most, "settings\dm_config.ini", "Planters", "MaxAllowedPlanters"
	dm_setStatus("Error", why "`nMaxAllowedPlanters has been reduced.")
}
; a planter was placed: into the plan, the slot, and the notes that survive a restart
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
	if !(name ~= "^(Paper|Ticket)Planter$") ; those are used up
		IniWrite one.field ":" one.nectar ":" now, "settings\dm_config.ini", "Planters", "Where" name
}

; how full a nectar is, in percent: each one has a bar under the honey counter that fills from the bottom, 38 dots high, in its own colour
dm_NectarPercent(nectar) {
	global windowX, windowY
	static colours := Map("Comforting", 0x7E9EB3, "Refreshing", 0x78B375, "Satisfying", 0xB398A7, "Motivating", 0x937DB3, "Invigorating", 0xB35951)
		, dot := Gdip_CreateBitmap(1, 1), height := 38
	local colour := colours[StrTitle(nectar)], hwnd := GetRobloxHWND(), below := GetYOffset(hwnd), view, spot, x, y, full := 0
	GetRobloxClientPos(hwnd)
	view := dm_Picture(windowX, windowY + below + 30, 861, 160)
	Gdip_SetPixel(dot, 0, 0, 0xFF000000 | colour)
	if (view.bitmap <= 0 || Gdip_ImageSearch(view.bitmap, dot, &spot, , , , 121) != 1)
		return 0
	spot := StrSplit(spot, ","), x := windowX + spot[1], y := view.y + spot[2]
	while (full < height && view.Color(x, y + full) = colour)
		full++
	return (full >= height) ? 99.99 : Round(full / height * 100)
}

; leaves a planter or field alone for an hour: it is not in the inventory, or an unknown planter stands there
dm_Aside(name, set := 0) {
	static waits := Map()
	if set
		waits[name] := nowUnix() + 3600
	return waits.Get(name, 0) > nowUnix()
}
; not in a slot, not in the inventory: it may still stand where it was placed last. Puts it into this slot, once, to be fetched next
dm_PlanterBack(name, i) {
	global
	local at := StrSplit(IniRead("settings\dm_config.ini", "Planters", "Where" name, ""), ":")
	if (at.Length != 3)
		return 0
	IniWrite "", "settings\dm_config.ini", "Planters", "Where" name
	Loop 3
		if (PlanterName%A_Index% = name || PlanterField%A_Index% = at[1])
			return 0
	dm_setStatus("Checking", name " may still be in " at[1] ", going back for it")
	dm_PlanterFill(i, name, at[1], at[2], nowUnix() - 1)
	IniWrite at[3], "settings\dm_config.ini", "Planters", "PlanterPlaced" i
	return 1
}
; It isn't in the inventory, and the game offers to harvest something here: then it stands in this field. Puts it into this slot, to be fetched next
dm_PlanterStands(name, field, i) {
	global
	local known, kind, nectar := ""
	if (dm_imgSearch("e_button.png", 10)[1] != 0)
		return 0
	Loop 3
		if (PlanterName%A_Index% = name || PlanterField%A_Index% = field)
			return 0
	for known, kind in FieldNectar()
		if (known = field)
			nectar := kind
	if (nectar = "")
		return 0
	dm_setStatus("Found", name " stands in " field " already, it is harvested")
	dm_PlanterFill(i, name, field, nectar, nowUnix() - 1)
	IniWrite nowUnix() - 86400, "settings\dm_config.ini", "Planters", "PlanterPlaced" i ; long ago: whether it is grown can't be known
	return 1
}
; closed between placing a planter and noting it: note it now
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

;;;;;;;; the player's own cycles

; the planter and field of a slot's current step
dm_CycleStep(i) {
	global
	local step := PlanterManualCycle%i%, name := MSlot%i%Cycle%step%Planter
	return {name: StrReplace(name, " ") (name = "Planter Of Plenty" || name = "" ? "" : "Planter"), field: MSlot%i%Cycle%step%Field, nr: step}
}
dm_CycleOn(i) {
	global
	PlanterManualCycle%i% := (PlanterManualCycle%i% >= MSlot%i%MaxCycle) ? 1 : PlanterManualCycle%i% + 1
	mp_UpdateCycles()
}

dm_PlanterCycles() {
	global
	local i, row
	Loop 6 { ; the slots twice, so that a slot that was just emptied is filled again
		i := Mod(A_Index - 1, 3) + 1
		if !MSlot%i%Cycle1Field
			continue
		if (PlanterField%i% = "None")
			dm_PlanterSet("PlanterHarvestNow", i, 0)
		; a planter is only held for its smoke while that is chosen, and until the player asks for the harvest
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
		; glitter saves a quarter of the time that is left, so only in the first half
		if (dm_GlitterDue(i) && PlanterHarvestFull%i% == "Full" && (row := dm_PlanterRow(PlanterName%i%, PlanterField%i%))
			&& PlanterHarvestTime%i% - nowUnix() >= Round(row.hours * 1800))
			dm_GlitterPlanter(i)
	}
}
dm_GlitterDue(i) {
	global
	return PlanterGlitterC%i% && !PlanterGlitter%i% && nowUnix() - LastGlitter >= 900
}

dm_PlantCycle(i) {
	global
	local step, row, due, other, nectar := "", field, one
	; steps whose field or planter is in use elsewhere are passed over
	Loop {
		if (A_Index > MSlot%i%MaxCycle)
			return
		step := dm_CycleStep(i)
		if !(PlanterField1 = step.field || PlanterField2 = step.field || PlanterField3 = step.field || PlanterName1 = step.name || PlanterName2 = step.name || PlanterName3 = step.name)
			break
		dm_CycleOn(i)
	}
	if (dm_PlacePlanter(step.name, step.field, 0) != "placed")
		return

	for field, one in FieldNectar()
		if (field = step.field)
			nectar := one
	if (MSlot%i%Cycle%step.nr%AutoFull = "Full" && row := dm_PlanterRow(step.name, step.field))
		due := nowUnix() + Round(row.hours * 3600)
	else {
		due := nowUnix() + Integer(3600 * ((MHarvestInterval = "30 mins") ? 0.5 : Number(StrSplit(MHarvestInterval, " ")[1])))
		Loop 3 ; within five minutes of another one: fetched together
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

dm_GlitterPlanter(i, there := 0) {
	global
	dm_setShiftLock(0)
	if !there {
		dm_Reset(), dm_OpenMenu("itemmenu")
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

;;;;;;;; placing

; Looks an item up in the inventory, waits until the character has arrived, and pulls the item onto the field until it has left the list
; or a question is on the screen. 1: done, 0: not in the inventory, -1: the inventory can't be seen
dm_TakeItem(name) {
	global windowX, windowY, windowWidth, windowHeight, bitmaps
	local hwnd, spot, top, view, seen, asked
	if !(spot := dm_InventorySearch(name, "up", 4))
		return 0
	GetRobloxClientPos()
	MouseMove windowX + spot[1], windowY + spot[2]
	KeyWait "F14", "T120 L" ; F14 is held for as long as the character walks
	dm_endWalk()
	if (name != "glitter")
		dm_setStatus("Placing", name)

	hwnd := GetRobloxHWND(), top := GetYOffset(hwnd) + 150
	Look() => (GetRobloxClientPos(hwnd), Gdip_BitmapFromScreen(windowX "|" windowY + top "|" windowWidth // 2 "|" Max(480, windowHeight - top)))
	; a red rim lies over the picture after a hit. The heading of the inventory shows when it is gone
	seen := 0
	Loop 40 {
		view := Look(), seen := Gdip_ImageSearch(view, bitmaps["item"], , , , 6, , 2) = 1
		Gdip_DisposeImage(view)
		if seen
			break
		Sleep 50
	}
	if !seen
		return -1
	Loop 10 {
		view := Look()
		seen := Gdip_ImageSearch(view, bitmaps[name], &spot, , , 306, , 10, , 5) = 1
		asked := name != "glitter" && Gdip_ImageSearch(view, bitmaps["yes"], , windowWidth // 2 - 250, , , , 2, , 2) = 1
		Gdip_DisposeImage(view)
		if (!seen || asked)
			break
		dm_Drag(windowX + 30, windowY + top + StrSplit(spot, ",")[2] + 40, windowX + windowWidth // 2, windowY + windowHeight // 2, 5)
		Sleep 200
	}
	return 1
}

; clicks an answer ("yes" or "no") in the question in the middle of the screen. Returns 1 when it was there
dm_Answer(word) {
	global windowX, windowY, windowWidth, windowHeight, bitmaps
	local hwnd := GetRobloxHWND(), left, top, view, spot, there
	GetRobloxClientPos(hwnd), left := windowX + windowWidth // 2 - 250, top := windowY + windowHeight // 2 - 52
	view := Gdip_BitmapFromScreen(left "|" top "|500|150")
	there := Gdip_ImageSearch(view, bitmaps[word], &spot, , , , , 2, , (word = "yes") ? 2 : 3) = 1
	Gdip_DisposeImage(view)
	if !there
		return 0
	spot := StrSplit(spot, ",")
	MouseMove left + spot[1], top + spot[2]
	Sleep 150
	Click
	Sleep 100
	MouseMove windowX + 350, windowY + GetYOffset(hwnd) + 100
	return 1
}

; Goes to a field (unless `there`) and places a planter. `slot`: the slot it is for when it goes by nectar, 0 for a cycle.
; Returns "placed", "missing", "taken" (another planter is in this field), "lost" (not in a field), or "full" (nothing more to place now)
dm_PlacePlanter(name, field, slot, there := 0) {
	global
	local found, asked := 0, picture, meaning, result := "placed"
	dm_updateAction("Planters"), dm_setShiftLock(0)
	if !there {
		dm_Reset(), dm_OpenMenu("itemmenu")
		dm_setStatus("Traveling", name " (" field ")")
		dm_gotoPlanter(field, 0, 1)
	}
	found := dm_TakeItem(name)
	if (!found && slot) {
		; with the camera very close the wheel zooms instead of moving the list
		dm_setStatus("Searching", name " in the inventory, second look")
		KeyWait "F14", "T120 L"
		if dm_PlanterStands(name, field, slot)
			return "full"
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
		if slot ; noted before the click, so that a planter isn't forgotten when the macro is closed now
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
	; the game says at the bottom right why it can't be placed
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
	if (result = "lost")
		PlanterTry.Missed()
	IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
	if (result = "full") {
		slot ? dm_PlanterLimit(Max(0, MaxAllowedPlanters - 1), "3 Planters already placed!") : dm_setStatus("Error", "3 Planters already placed!")
		Sleep 500
	}
	return result
}

;;;;;;;; fetching

; Fetches the planter of a slot, or looks after it. Returns 1 when the slot is settled, 0 to try again
dm_FetchPlanter(i) {
	global
	local name := PlanterName%i%, field := PlanterField%i%, cycles := PlanterMode = 1, loot := cycles ? MGatherPlanterLoot : GatherPlanterLoot
		, hold := cycles && MPuffModeA = 1 && MPuffMode%i% = 1 && !PlanterHarvestNow%i%, grown := cycles ? PlanterHarvestFull%i% == "Full" : HarvestFullGrown = 1
		, guarded := field ~= "i)^(Rose|Pine Tree|Pumpkin|Cactus|Spider)$", step
	dm_updateAction("Planters"), dm_setShiftLock(0)
	; the bugs of these fields disturb the way along the loot, so the bees rest a little longer before
	dm_Reset(1, (guarded && (cycles || loot)) ? Min(20000, (60 - HiveBees) * 1000) : 0)
	dm_setStatus("Traveling", name " (" field ")")
	dm_gotoPlanter(field)
	dm_setStatus(hold ? "Checking" : "Collecting", name " (" field ")")
	if !dm_PlanterInReach(name, field) {
		dm_setStatus("Checking", "Phantom Planter: " name)
		ActivateRoblox()
		if !dm_InventorySearch(name, "up", 4)
			return cycles
		dm_setStatus("Found", name ". Clearing Data.") ; it is in the inventory, so it can't stand in the field
		dm_SlotDone(i, name, field)
		return 1
	}
	if hold { ; the planter stays for its smoke; only its time is read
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

	dm_SendInput "{" SC_E " down}"
	Sleep 100
	dm_SendInput "{" SC_E " up}"
	if !dm_PromptGone()
		return 0
	Sleep 50
	if (grown && !PlanterHarvestNow%i%) {
		Loop 3 { ; the question means that it isn't fully grown: leave it, and read how long it still needs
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
	if (loot = 1) {
		dm_setStatus("Looting", name " Loot")
		Sleep 1000
		dm_createWalk(dm_Walk(7, BackKey, RightKey))
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T20 L"
		dm_endWalk()
		dm_loot(9, 5, "left")
	}
	if ((cycles ? MConvertFullBagHarvest : ConvertFullBagHarvest) = 1 && BackpackPercent >= 95)
		dm_HomeFromPlanter(field, loot = 1)
	return 1
}

; empties a slot; a cycle goes on to its next step when this was the planter of the current one
dm_SlotDone(i, name, field) {
	global
	local step
	if (PlanterMode = 1 && (step := dm_CycleStep(i)).name = name && step.field = field)
		dm_CycleOn(i)
	dm_PlanterEmpty(i)
}

; the prompt with the E shows that something can be used here
dm_PlanterInReach(name, field) {
	Loop 5 {
		if (dm_imgSearch("e_button.png", 10)[1] = 0)
			return (PlanterTry.Arrived(1), 1)
		Sleep 200
	}
	PlanterTry.Arrived(0)
	dm_setStatus("Searching", name " (" field ")")
	return dm_searchForE()
}
dm_PromptGone() {
	global windowX, windowY, windowWidth, bitmaps
	local hwnd := GetRobloxHWND(), below := GetYOffset(hwnd), view, there
	Loop 50 {
		GetRobloxClientPos(hwnd)
		view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + below + 36 "|200|120")
		there := Gdip_ImageSearch(view, bitmaps["e_button"], , , , , , 2, , 6)
		Gdip_DisposeImage(view)
		if (there = 0)
			return 1
		Sleep 100
	}
	return 0
}

; The game asks before it gives up a planter that isn't grown. Says yes until the question is closed, since a click is lost when another
; window lies over the game. A planter that is far from grown always brings the question; one past its time hardly ever does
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
	if (looted && (field = "Cactus" || field = "Sunflower")) { ; the loot ends too far left there for the way home
		Sleep 200
		dm_Move(Round(27000 / MoveSpeedNum), RightKey)
		Sleep 200
	}
	there := dm_walkFrom(field)
	DisconnectCheck()
	if there
		dm_findHiveSlot()
}

;;;;;;;; pictures of planters, asked for from Discord

dm_PlanterPhotos() {
	global
	local i, field, hidden
	Loop 3 {
		i := A_Index, field := PlanterField%i%
		if !PlanterSS%i%
			continue
		dm_setShiftLock(0)
		dm_Reset(1, (field ~= "i)^(Rose|Pine Tree|Pumpkin|Cactus|Spider)$") ? Min(20000, (60 - HiveBees) * 1000) : 0)
		dm_setStatus("Traveling", PlanterName%i% " (" field ")")
		dm_gotoPlanter(field, 1)
		; closer, then in fields where something stands in front: turned and from further away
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
		dm_setStatus("Screenshot", PlanterName%i% " (" field ")") ; the Discord script sends the picture with this line
		Sleep 2000
		dm_PlanterSet("PlanterSS", i, 0)
	}
}
