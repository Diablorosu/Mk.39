; Going places: from the hive to a field, a planter, a machine, a booster or a quest giver, and from a field back to the hives.
; The ways themselves are in the folder paths: gtf to a field, gtp to a planter, gtc to a machine, gtb to a booster, gtq to a quest giver,
; and wf from a field to the hives. modules\walking.ahk walks them.

; what a way needs besides the steps: the ramp, the cannon, and a reset when the cannon was missed
dm_PathVars() => '#Include "WalkReset.ahk"`n#Include "CannonWay.ahk"`n'
dm_createPath(path) => (dm_CloseWindow(), dm_createWalk(path, , dm_PathVars()))

; Sets off. way: steps to take instead of those in the folder paths. arrive: 1 to come back when the character is there, 0 as soon as it goes: the caller then waits for F14 and ends the walk itself.
; Returns what the walk left in its title
dm_GoTo(kind, place, arrive := 1, way := "") {
	global HiveConfirmed := 0
	dm_setShiftLock(0)
	dm_createPath(way || paths[kind][StrReplace(place, " ")])
	if !arrive
		return (KeyWait("F14", "D T5 L"), "")
	dm_WalkDone(), note := dm_WalkTitle(), dm_endWalk()
	return note
}
dm_gotoCollect(place, arrive := 1) {
	if !arrive
		return dm_GoTo("gtc", place, 0)
	dm_GoTo("gtc", place, , MachineTry.Choose(place)), MachineTry.Arrived()
}
dm_gotoBooster(place) => (dm_GoTo("gtb", place, , MachineTry.Choose(place " booster")), MachineTry.Arrived())
; placing: 1 when a planter will be placed there; that decides which way it is fetched by
dm_gotoPlanter(field, arrive := 1, placing := 0) => (dm_WaitForBees(field), dm_GoTo("gtp", field, arrive, PlanterTry.Choose(field, placing)))
dm_gotoField(field, way := "") {
	dm_WaitForBees(field)
	if (dm_GoTo("gtf", field, , way) != "no hive")
		return
	; no hive is ours any more. Most likely the game has moved everyone to a new server
	dm_setStatus("Detected", "The hive is gone, such as after a move to a new server")
	dm_Reset(0, 2000, 0, 1) ; claims a free one
	dm_WaitForBees(field)
	dm_setStatus("Traveling", field)
	dm_GoTo("gtf", field)
}

; From a field to the hives. Returns 0 if something was in the way and a reset is quicker, else 1. path: steps to take instead of the usual ones
dm_walkFrom(field, path := "") {
	global HiveConfirmed
	path := path || paths["wf"][StrReplace(field, " ")]
	if (field = "Pine Tree") ; first firmly into the corner that the way starts from: from further out it misses the cannon
		path := dm_Walk(10, LeftKey, FwdKey) "`n" path
	dm_setShiftLock(0)
	bag := dm_BagPercent()
	; long steps are watched, see WalkWatch.ahk. That needs the walks that go by the speed
	dm_createWalk(path, , dm_PathVars() '#Include "WalkWatch.ahk"`nBlockedCheck := ' BlockedCheck ', BagLow := ' (bag <= AutoResetPack ? 1 : 0) (NewWalk ? ', WatchStep := WatchedWalk' : ''))
	KeyWait "F14", "D T5 L"
	dm_setStatus("Traveling", "Hive")
	KeyWait "F14", "T120 L"
	note := dm_WalkTitle(), dm_endWalk()
	if (note = "blocked reset") {
		dm_setStatus("Detected", "Walk is blocked - Return: Reset, bag " Round(bag) "%")
		return HiveConfirmed := 0
	}
	if (note = "blocked aside")
		dm_setStatus("Detected", "Walk was blocked - stepped aside")
	else if (note = "blocked stuck")
		dm_setStatus("Detected", "Walk is blocked - no way around found")
	return 1
}

; the character may stop just beside a machine, where neither its sign to press E nor the red one shows. Takes the given small steps, such as
; [[4, FwdKey], [3, RightKey]], until one of them does. Returns what dm_imgSearch found for the E
dm_StepCloser(steps) {
	found := dm_imgSearch("e_button.png", 30, "high")
	for step in steps {
		if (found[1] = 0 || dm_SignRed())
			break
		dm_WalkAll(dm_Walk(step*), 20)
		Sleep 300
		found := dm_imgSearch("e_button.png", 30, "high")
	}
	return found
}

; into Gummy Bear's Lair, for one gumdrop: the door opens when it is dropped there, as for the Glue Dispenser. Returns 0 without a gumdrop
dm_GummyLair() {
	dm_OpenMenu("itemmenu")
	dm_gotoCollect("gluedis", 0) ; the item is looked for on the way
	if (drop := dm_InventorySearch("gumdrops")) {
		GetRobloxClientPos()
		MouseMove windowX + drop[1], windowY + drop[2]
	}
	KeyWait "F14", "T120 L"
	dm_endWalk()
	if drop
		dm_Drag(windowX + drop[1], windowY + drop[2], windowX + windowWidth // 2, windowY + windowHeight // 2, 5)
	dm_OpenMenu()
	Sleep 1000
	return drop ? 1 : 0
}

;;;;;;;; quest givers

; Goes to a quest giver and talks until nothing more is said. Two tries. Returns 1 when there was a talk; the character is at the hive then
dm_gotoQuestgiver(giver) {
	global HiveConfirmed, QuestLogRead := 0 ; the quests change
	Loop 2 {
		dm_setShiftLock(0), dm_Reset()
		HiveConfirmed := 0
		dm_setStatus("Traveling", "Questgiver: " giver)
		if (giver = "Gummy" && !dm_GummyLair())
			continue
		dm_GoTo("gtq", giver)
		dm_FindGiver(giver)
		talks := 0
		Loop 2 {
			Sleep 500
			if (dm_imgSearch("e_button.png", 30, "high")[1] = 0)
				talks++, dm_Talk()
		}
		global QuestGatherField := "None"
		if talks {
			; what comes next starts at the hive. Going there now lets the quest log be read while the bees sleep.
			; Night waits for the reset after this one
			dm_Reset(0)
			return 1
		}
	}
	return 0
}

; a way can end a step beside the disc of a quest giver: a few small steps around, until the game offers to talk
dm_FindGiver(giver) {
	if (giver = "Stick") ; stands on a mushroom: only to the left and right
		steps := [[1.5, LeftKey], [1.5, LeftKey], [1.5, LeftKey], [6.5, RightKey]]
	else
		steps := [[3, BackKey], [3, RightKey], [6, FwdKey], [6, LeftKey], [6, BackKey]]
	for step in steps {
		looked := A_TickCount
		Loop {
			Sleep 100
			if (youDied || dm_imgSearch("e_button.png", 30, "high")[1] = 0)
				return
		} until (A_TickCount - looked >= 700)
		dm_WalkAll(dm_Walk(step*), 20)
	}
}

; begins the talk with E and clicks through it
dm_Talk() {
	dm_SendInput "{" SC_E " down}"
	Sleep 100
	dm_SendInput "{" SC_E " up}"
	hwnd := GetRobloxHWND(), last := ""
	; the box slides in: wait until it stands still, for 2 seconds at most
	asked := A_TickCount
	while (A_TickCount - asked < 2000) {
		Sleep 150
		spot := dm_TalkAt(hwnd)
		if (spot != "" && spot = last)
			break
		last := spot
	}
	Loop 500 {
		if ((spot := dm_TalkAt(hwnd)) = "")
			break
		MouseMove windowX + windowWidth // 2, windowY + 2 * windowHeight // 3 + StrSplit(spot, ",")[2] - 15
		Click
		Sleep 150
	}
	MouseMove windowX + 350, windowY + GetYOffset(hwnd) + 100
}
; where the button of a talk is, as "x,y" from the left and top of the part looked at, or "" when nobody talks
dm_TalkAt(hwnd) {
	GetRobloxClientPos(hwnd)
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 50 "|" windowY + 2 * windowHeight // 3 "|100|" windowHeight // 3)
	found := Gdip_ImageSearch(view, bitmaps["dialog"], &spot, , , , , 10, , 3)
	Gdip_DisposeImage(view)
	return (found = 1) ? spot : ""
}
