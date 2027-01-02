dm_GoGather() {
	global fieldOverrideReason, LastGatherReason, FieldAt, QueueGatherEnd, BloomTrips, GatherStartTime, TotalGatherTime, SessionGatherTime, FieldReturnType
		, ConvertGatherFlag
	if (dm_NightInterrupt() || dm_MondoInterrupt())
		return
	if (!Sprouts.field && !dm_GatherBoostInterrupt() && (dm_BugrunInterrupt() || dm_BeesmasInterrupt() || dm_MemoryMatchInterrupt()))
		return
	dm_AvoidMondo()
	fieldOverrideReason := LastGatherReason := FieldPlan.Choose()
	FieldPlan.Begin()
	dm_OpenMenu()
	if (fieldOverrideReason = "None" || fieldOverrideReason = "Boost")
		dm_Reset(2), dm_SeeBoost()
	else if (FieldAt != FieldName)
		dm_Reset()
	if (FieldPlan.Renew() = 2 || !dm_GatherTravel() || FieldPlan.Renew() = 2)
		return
	if (Sprouts.field && !Sprouts.Here())
		return
	dm_autoFieldBoost(FieldName), dm_fieldBoostGlitter(), dm_PlanterTimeUpdate(FieldName)
	quest := dm_QuestStart(), ConvertGatherFlag := !(fieldOverrideReason = "Quest" && RotateQuest ~= "^(Polar|Black)$")
	what := (fieldOverrideReason = "None") ? FieldName (GatherFieldBoosted ? " - Boosted" : "")
		: ((fieldOverrideReason = "Quest") ? dm_QuestShown() : fieldOverrideReason) " - " FieldName
	dm_setStatus("Gathering", what "`n" ((fieldOverrideReason = "Quest" && dm_QuestStays()) ? "Until complete" : "Limit " DurationFromSeconds(FieldUntilMins * 60, "mm:ss")) " - " FieldPattern " - " FieldPatternSize " - " FieldSprinklerLoc " " FieldSprinklerDist)
	if !quest.there {
		dm_setSprinkler(FieldName, FieldSprinklerLoc, FieldSprinklerDist)
		if (dm_OutsideField() && !dm_FieldAgain(FieldName, FieldSprinklerLoc, FieldSprinklerDist))
			return
	}
	dm_TurnCamera(1), dm_PatternKeys()
	trip := GatherTrip(quest), trip.Mouse(), GatherStartTime := trip.began, QueueGatherEnd := trip.began + trip.limit, BloomTrips := 0
	if FieldPatternShift
		dm_setShiftLock(1)
	way := dm_AiWay(1), dm_AiTrip(1, way, FieldName), bag := BackpackPercentFiltered
	trip.Run()
	; a way home only fits its own field, and nobody knows where the character stands now: with little in the bag a reset is safer. A sprout doesn't wait for the walk
	FieldReturnType := (trip.reason ~= "^(Left Field|Sprout)$" && dm_BagPercent() < 30) ? "Reset" : dm_WayHome(FieldReturnType)
	dm_QuestResult(trip)
	seconds := trip.Seconds, dm_AiTrip(0, way, FieldName, seconds, BackpackPercentFiltered - bag)
	why := trip.reason ? (InStr(trip.reason, "Backpack") ? "Bag Limit" : trip.reason) : "Time Limit" (StayEnded ? " (" StayEnded ")" : "")
	dm_setStatus("Gathering", "Ended`nTime " DurationFromSeconds(seconds, "mm:ss") " - " why " - Return: " FieldReturnType)
	TotalGatherTime += seconds, SessionGatherTime += seconds, GatherStartTime := 0
	dm_setShiftLock(0)
	if !GatherTrip.Urgent(trip.reason) {
		dm_TurnCamera(-1), dm_LogAfterTrip(trip.reason), dm_OpenMenu(), dm_PlanterTimeUpdate(FieldName)
		onward := (trip.reason = "Next Quest Step") ? dm_StraightTo(FieldName) : 0
		if (onward = 2)
			return dm_GoGather()
		if !onward
			dm_GatherHome(trip.reason)
	}
	if (trip.reason != "New Settings" && !Sprouts.field)
		dm_currentFieldDown()
	dm_AvoidMondo()
}
dm_AvoidMondo() {
	if (CurrentField = "Mountain Top" && FormatTime(A_NowUTC, "m") < 15)
		dm_currentFieldDown()
}
dm_Used(what) {
	global LastGlitter, LastMicroConverter, LastWhirligig, LastEnzymes
	IniWrite %what% := nowUnix(), "settings\dm_config.ini", "Boost", what
}
dm_SeeBoost() {
	global GatherFieldBoosted := 0, GatherFieldBoostedStart
	if !dm_fieldBoostCheck(FieldName)
		return
	if (nowUnix() - GatherFieldBoostedStart > 2700 && dm_fieldBoostCheck(FieldName, 1))
		GatherFieldBoostedStart := nowUnix()
	GatherFieldBoosted := (nowUnix() - GatherFieldBoostedStart < 1800)
}
dm_GatherTravel() {
	global FieldAt
	if !(fieldOverrideReason = "Quest" && FieldAt = FieldName) {
		dm_setStatus("Traveling", FieldName)
		if (FieldAt = "" && HiveConfirmed && !dm_GatherBoostInterrupt()) {
			dm_WaitForBees(FieldName)
			if dm_BugrunInterrupt(25) {
				dm_setStatus("Waiting", "a bug is about to come back")
				Loop 60 {
					if dm_BugrunInterrupt()
						break
					Sleep 500
				}
				return 0
			}
		}
		dm_gotoField(FieldName)
	}
	FieldAt := ""
	return !(dm_NightInterrupt() || youDied)
}
dm_QuestStart() {
	quest := {slot: 0, from: -1, to: -1, there: 0}
	if !(fieldOverrideReason = "Quest" && RotateQuest && %RotateQuest%QuestCheck = 1)
		return quest
	field := FieldName, over := () => (field != QuestGatherField || %RotateQuest%QuestComplete)
	dm_%RotateQuest%QuestProg()
	quest.slot := QuestGatherFieldSlot, quest.from := quest.to := dm_QuestFill()
	Loop 2 {
		if !over()
			return quest
		Sleep 1000
		dm_%RotateQuest%QuestProg()
	}
	quest.there := over()
	return quest
}
dm_QuestResult(trip) {
	static empty := 0
	if (fieldOverrideReason != "Quest" || !(trip.reason ~= "^$|^(Backpack|Inactive Honey|No Quest Progress)"))
		return
	empty := (trip.reason = "Inactive Honey") ? empty + 1 : 0
	if (empty != 1)
		dm_QuestTrip(FieldName, trip.quest.slot, trip.quest.from, trip.quest.to, nowUnix() - trip.still)
}
dm_TurnCamera(way) {
	if (FieldRotateDirection = "None" || !FieldRotateTimes)
		return
	dm_SendInput "{" (((FieldRotateDirection = "Left") = (way = 1)) ? RotLeft : RotRight) " " FieldRotateTimes "}"
}
dm_PatternKeys() {
	global TCFBKey := FieldPatternInvertFB ? BackKey : FwdKey, AFCFBKey := FieldPatternInvertFB ? FwdKey : BackKey
		, TCLRKey := FieldPatternInvertLR ? RightKey : LeftKey, AFCLRKey := FieldPatternInvertLR ? LeftKey : RightKey
}
dm_FacesCorner() {
	static corners := Map("pine tree", "^upper( left)?$", "spider", "^upper( left)?$", "pineapple", "^upper left$")
	field := StrLower(FieldName)
	return corners.Has(field) && FieldRotateDirection = "Left" && FieldRotateTimes = 1 && (StrLower(FieldSprinklerLoc) ~= corners[field])
}
dm_gather(name, round, size := "M", width := 1, corner := 0) {
	global FieldPattern
	static sizes := Map("XS", 0.25, "S", 0.5, "M", 1, "L", 1.5, "XL", 2)
	if !patterns.Has(name) {
		missing := name, name := FieldPattern := FieldDefault[FieldName]["pattern"] := StandardFieldDefault[FieldName]["pattern"]
		IniWrite name, "settings\field_config.ini", FieldName, "pattern"
		dm_setStatus("Error", "The pattern '" missing "' isn't there any more`nBack to '" name "'")
	}
	DetectHiddenWindows 1
	runs := round > 1 && currentWalk.pid && WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
	DetectHiddenWindows 0
	if runs
		Send "{F13}"
	else {
		way := dm_AiWay()
		settings := "size := " (sizes.Has(size) ? sizes[size] : 1) "`nreps := " width "`nfacingcorner := " corner "`n" FieldPlan.Code()
		place := dm_BloomField(), place.edge := FieldName != "Stump" ; the snail's shell looks like plain ground
		settings .= dm_CameraCode(!!way) (way ? "`n" dm_AiVars(place) : "")
		dm_createWalk(dm_AiPattern(patterns[name], way), "pattern", settings)
	}
	if !dm_WalkWait("D T5 L")
		dm_endWalk()
}
dm_CameraCode(level) => StrReplace("
(
	dm_CameraRotation(way, count) {
		static right := 0, down := 0, once := OnExit((*) => (Turn(RotRight, RotLeft, -Mod(right, 8)), Turn(RotDown, RotUp, -down)), -1)
		if (way = "Left" || way = "Right")
			right += (way = "Right") ? count : -count
		else if LEVEL
			return
		else
			down += (way = "Down") ? count : -count
		Send "{" Rot%way% " " count "}"

		Turn(key, other, steps) => steps && Send("{" (steps > 0 ? key : other) " " Abs(steps) "}")
	}
)", "LEVEL", level)
dm_GatherHome(reason) {
	if (WhirligigKey != "None" && nowUnix() - LastWhirligig > 180)
		return dm_Whirligig()
	if (FieldReturnType != "Walk")
		return
	there := dm_walkFrom(FieldName)
	DisconnectCheck()
	if !there
		return
	dm_HomeMisses(FieldName, dm_findHiveSlot())
	if (HiveConfirmed && BeesmasActive && (reason = "" || InStr(reason, "Backpack")))
		dm_Wreath()
}
dm_Whirligig() {
	dm_GamePlace()
	x := windowX + windowWidth // 2 - 260, y := windowY + windowHeight - 101
	if (GamePictures.Known("whirligigslot") && !dm_Picture(x, y, 525, 66).Find(bitmaps["whirligigslot"], x, y, 525, 66, 10, 3)) {
		dm_setStatus("Warning", "No Whirligigs")
		return
	}
	Send "{" WhirligigKey "}"
	Sleep 2000
	Send "{" RotDown " 10}{" RotUp " 7}{" ZoomIn " 10}"
	if !HiveView.Face(1)
		dm_setStatus("Warning", "Unable to confirm hive!")
	dm_Used("LastWhirligig"), dm_convert()
}
dm_SaveQuestLog(name) {
	static n := 0, folder := "settings\diagnostics\quests"
	try {
		n := Mod(n, 10) + 1, DirCreate(folder)
		dm_GamePlace()
		view := dm_Picture(windowX, windowY, 400, windowHeight)
		Gdip_SaveBitmapToFile(view.bitmap, folder "\" n ".png")
		steps := StrReplace(IniRead("settings\dm_config.ini", "Quests", name "QuestProgress", ""), "|", "; ")
		dm_AppendFile(folder "\log.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") " " n ".png " name " field " QuestGatherField ", complete " %name%QuestComplete ", " steps "`n")
	}
}
