dm_PathVars() => '#Include "WalkReset.ahk"`n#Include "CannonWay.ahk"`n'
dm_createPath(path) => (dm_CloseWindow(), dm_createWalk(path, , dm_PathVars()))
dm_GoTo(kind, place, arrive := 1, way := "") {
	global HiveConfirmed := 0, Outings += 1
	dm_setShiftLock(0)
	dm_createPath(way || dm_FileWay(kind, place) || dm_OwnWay(kind, place))
	if !arrive
		return (dm_WalkWait("D T5 L"), "")
	dm_WalkDone(), note := dm_WalkTitle(), dm_endWalk()
	return note
}
dm_FileWay(kind, place) => paths[kind].Get(StrReplace(place, " "), "")
dm_OwnWay(kind, place) => (kind ~= "^(gtf|gtp|wf)$") ? (field := RegExReplace(place, "(?<=[a-z])(?=[A-Z])", " "), (kind = "gtf") ? Flight.Way(field) : (kind = "gtp") ? Flight.PlanterWay(field) : Flight.Home(field)) : Machines.Way((kind = "gtb") ? place " booster" : place)
dm_gotoCollect(place, arrive := 1) {
	note := dm_GoTo("gtc", place, arrive)
	if (arrive && !youDied && !(place ~= "i)^(commando|tunnelbear|gluedis|samovar|dapper|coconutdis)$|portal|fight|shop"))
		dm_LookAround(place)
	return note
}
dm_gotoBooster(place) {
	note := dm_GoTo("gtb", place)
	if !youDied
		dm_LookAround("booster " place)
	return note
}
dm_LookAround(place) => (dm_WrongSign(1), dm_imgSearch("e_button.png", 30, "high")[1] = 0 && !dm_WrongSign()) || dm_SignRed() || (dm_KeepPicture("arrived " place), dm_StepCloser((place = "stickerstack") ? [[1, BackKey], [2, LeftKey], [4, FwdKey], [1, BackKey], [2, LeftKey], [4, FwdKey], [1, BackKey], [2, LeftKey], [4, FwdKey], [1, BackKey], [2, LeftKey], [4, FwdKey], [3, BackKey]]
	: (place = "booster red") ? ["f8 b4 l25 f8 l10", [3, BackKey], [3, RightKey], [3, FwdKey]]
	: (place = "WindShrine") ? [[5, LeftKey], [5, RightKey], "hop b4 w0.6 hop b12", [3, RightKey], [3, BackKey], [4, LeftKey], [4, LeftKey], [3, FwdKey], [9, RightKey]]
	: [[3, LeftKey], [3, FwdKey], [3, RightKey], [3, RightKey], [3, BackKey], [3, BackKey], [3, LeftKey], [3, LeftKey], [3, FwdKey]]))
dm_gotoPlanter(field, arrive := 1) => dm_GoTo("gtp", field, arrive)
dm_gotoField(field, way := "") {
	dm_WaitForBees(field)
	if (dm_GoTo("gtf", field, , way) != "no hive")
		return
	dm_setStatus("Detected", "The hive is gone, such as after a move to a new server")
	dm_Reset(0, 2000, 0, 1)
	dm_WaitForBees(field)
	dm_setStatus("Traveling", field)
	dm_GoTo("gtf", field)
}
dm_HomeMisses(field, found?) {
	n := IniRead("settings\planter_places.ini", "Ways home", field, 0)
	if IsSet(found)
		IniWrite(n := found ? 0 : n + 1, "settings\planter_places.ini", "Ways home", field)
	return n
}
dm_walkFrom(field, path := "") {
	global HiveConfirmed
	act := BlockedCheck && (path || dm_FileWay("wf", field)) != ""
	bag := dm_BagPercent()
	if (path = "" && bag < 30 && (n := dm_HomeMisses(field)) > 1) {
		dm_setStatus("Detected", "Missed the hive " n " times from " field " - Return: Reset this time, bag " Round(bag) "%")
		IniWrite 1, "settings\planter_places.ini", "Ways home", field
		return HiveConfirmed := 0
	}
	if ((path := path || dm_FileWay("wf", field) || dm_OwnWay("wf", field)) = "")
		return HiveConfirmed := 0
	dm_setShiftLock(0)
	dm_createWalk(path, , dm_PathVars() '#Include "WalkWatch.ahk"`nBlockedCheck := ' (act ? 1 : 0) ', BagLow := ' (bag <= AutoResetPack ? 1 : 0) (NewWalk ? ', WatchStep := WatchedWalk' : ''))
	dm_WalkWait "D T5 L"
	dm_setStatus("Traveling", "Hive")
	dm_WalkWait "T200 L"
	note := dm_WalkTitle(), dm_endWalk(), dm_KeepPicture("way home " field)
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
dm_StepCloser(steps) {
	found := dm_imgSearch("e_button.png", 30, "high")
	for step in steps {
		if ((found[1] = 0 && !dm_WrongSign()) || dm_SignRed())
			break
		dm_WalkAll(IsObject(step) ? dm_Walk(step*) : Machines.Steps(step), 20), dm_WrongSign(1)
		Sleep 300
		found := dm_imgSearch("e_button.png", 30, "high")
	}
	return found
}
dm_GummyLair() {
	dm_OpenMenu("itemmenu"), dm_gotoCollect("gluedis", 0)
	if (drop := dm_InventorySearch("gumdrops")) {
		dm_GamePlace()
		MouseMove windowX + drop[1], windowY + drop[2]
	}
	dm_WalkWait "T120 L"
	dm_endWalk()
	if (drop && (near := dm_GummyNear()))
		dm_Drag(windowX + drop[1], windowY + drop[2], windowX + windowWidth // 2, windowY + windowHeight // 2, 5)
	dm_OpenMenu()
	Sleep 1000
	return drop && near
}
dm_GummyNear() {
	static area := Shot(300, 200)
	Loop 4 {
		Loop 6 {
			dm_GamePlace(), area.Take(windowX + windowWidth - 330, windowY + windowHeight - 200)
			Loop 50 {
				y := (A_Index - 1) * 4, green := 0
				Loop 60
					color := area.Color(A_Index * 5 - 1, y), green += (color >> 16) < 70 && (color >> 8 & 255) > 215 && (color & 255) > 130 && (color & 255) < 200
				if (green > 30)
					return 1
			}
			Sleep 200
		}
		if (A_Index < 4)
			dm_WalkAll(Legs(["f2", "r1.5 f1", "l3 f1"][A_Index]), 20)
	}
	return 0
}
dm_gotoQuestgiver(giver) {
	global HiveConfirmed, QuestLogRead := 0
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
			dm_Reset(0)
			return 1
		}
	}
	return 0
}
dm_FindGiver(giver) {
	if (giver = "Stick")
		steps := [[1.5, LeftKey], [1.5, LeftKey], [1.5, LeftKey], [6.5, RightKey]]
	else
		steps := [[3, BackKey], [3, RightKey], [6, FwdKey], [6, LeftKey], [6, BackKey]]
	if (giver = "Bucko") ; with Haste the way ends behind the platform
		steps.InsertAt(1, "r4 f12 hop f5")
	for step in steps {
		looked := A_TickCount
		Loop {
			Sleep 100
			if (youDied || dm_imgSearch("e_button.png", 30, "high")[1] = 0)
				return
		} until (A_TickCount - looked >= 700)
		dm_WalkAll(IsObject(step) ? dm_Walk(step*) : Machines.Steps(step), 20)
	}
}
dm_Talk() {
	dm_PressE()
	hwnd := dm_Game(), last := ""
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
	MouseMove windowX + 350, windowY + dm_GameTop(hwnd) + 100
}
dm_TalkAt(hwnd) {
	dm_GamePlace(hwnd)
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 50 "|" windowY + 2 * windowHeight // 3 "|100|" windowHeight // 3)
	found := dm_Seen(view, bitmaps["dialog"], &spot, , , , , 10, , 3)
	Gdip_DisposeImage(view)
	return (found = 1) ? spot : ""
}
