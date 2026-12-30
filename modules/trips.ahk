dm_BagPercent()
{
	if (BackpackPercentFiltered >= 25)
		return BackpackPercentFiltered
	dm_GamePlace(hwnd := dm_Game())
	pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2+60 "|" windowY+dm_GameTop(hwnd)+6 "|221|1"), full := 0
	Loop 221
	{
		c := Gdip_GetPixel(pBM, A_Index-1, 0)
		if ((c >> 16 & 0xFF) < 0x80 && (c >> 8 & 0xFF) > 0xC0 && (c & 0xFF) < 0xB0)
			full := A_Index
		else if (A_Index > 3)
			break
	}
	Gdip_DisposeImage(pBM)
	return full ? Round(full/2.21, 1) : BackpackPercentFiltered
}
dm_WayHome(returnType)
{
	if (returnType != "Auto")
		return returnType
	return (dm_BagPercent() <= (BloomTrips ? Max(10, AutoResetPack) : AutoResetPack)) ? "Reset" : "Walk"
}
dm_StayLonger(&limit, seconds, start, quest, &questRound, drift := 0)
{
	global StayEnded := ""
	if (!StayCheck || (nowUnix()-start) >= Max(3600, seconds) || !(fieldOverrideReason = "None" || fieldOverrideReason = "Quest"))
		return 0
	if (fieldOverrideReason = "None" && (FieldName2 != "None" || dm_QuestReady()))
		return (StayEnded := "next field or quest", 0)
	if (fieldOverrideReason = "Quest" && QuestShare = "Every 2nd")
		return 0
	if (fieldOverrideReason = "Quest" && questRound >= 0 && quest <= questRound)
		return (StayEnded := "no quest progress", 0)
	if BloomTrips
		return (StayEnded := "after " BloomTrips " blooms", 0)
	if (!drift && FieldName != "Pine Tree" && nowUnix()-start+seconds > 660)
		return (StayEnded := "long enough without a new start in the field", 0)
	if ((bag := dm_BagPercent()) > StayPack)
		return (StayEnded := "bag " Round(bag) "%", 0)
	if (due := dm_SomethingDue())
		return (StayEnded := due " is ready", 0)
	limit := nowUnix()-start + seconds, questRound := quest
	dm_setStatus("Gathering", FieldName " - another round`nBag " bag "%, nothing else is ready")
	return 1
}
dm_SomethingDue()
{
	static machines := ["Clock", "HoneyDis", "TreatDis", "BlueberryDis", "StrawberryDis", "CoconutDis", "GlueDis", "RoyalJellyDis", "RoboPass", "AntPass"
		, "NormalMemoryMatch", "MegaMemoryMatch", "ExtremeMemoryMatch"]
		, bugs := ["Ladybugs", 330, "RhinoBeetles", 330, "Spider", 1830, "Mantis", 1230, "Scorpions", 1230, "Werewolf", 3630]
		, boosters := ["Blue", "Red", "Mountain"]
	now := nowUnix()
	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_BugrunInterrupt() || dm_BeesmasInterrupt())
		return "Interrupt"
	Loop machines.Length
		if dm_ClaimDue(machines[A_Index])
			return machines[A_Index]
	Loop bugs.Length//2
		if (Bugrun%bugs[2*A_Index-1]%Check && now-LastBugrun%bugs[2*A_Index-1]% > bugs[2*A_Index]*(1-(MonsterRespawnTime ? MonsterRespawnTime : 0)*0.01))
			return bugs[2*A_Index-1]
	if ((QuestBoostCheck || !QuestGatherField || QuestGatherField = "None") && now-Max(LastBlueBoost, LastRedBoost, LastMountainBoost) > FieldBoosterMins*60)
		for colour in boosters
			Loop 3
				if (FieldBooster%A_Index% = colour && dm_ClaimReady(colour "Boost"))
					return colour " booster"
	if PlanterMode
		Loop 3
			if (PlanterName%A_Index% != "None" && now >= PlanterHarvestTime%A_Index%)
				return "Planter"
	balloon := now-Max(LastConvertBalloon, BalloonTried)
	if ((ConvertBalloon = "Every" && balloon > ConvertMins*60) || (ConvertBalloon != "Never" && balloon > 2700))
		return "Balloon"
	return ""
}
dm_PetalStep()
{
	static steps := Map("Petal Tabbouleh", ["Green", "Pink"], "Mashed Blooms", ["", "", ""], "Petals", ["", "", ""])
	try quest := %RotateQuest%Quest
	catch
		return 0
	if (quest = "Petals" && RotateQuest = "Bucko")
		return "Blue"
	return (steps.Has(quest) && steps[quest].Has(QuestGatherFieldSlot)) ? steps[quest][QuestGatherFieldSlot] : 0
}
dm_QuestAside(quest, seconds?)
{
	static skipUntil := Map()
	if IsSet(seconds)
		skipUntil[quest] := nowUnix()+seconds
	return (skipUntil.Has(quest) && nowUnix() < skipUntil[quest]) ? skipUntil[quest] : 0
}
dm_QuestNow()
{
	if (RotateQuest = "Beesmas" || RotateQuest = "Log")
		for quest in BeesmasQuests
			if (quest.letters = BeesmasQuest)
				return dm_BeesmasKey(quest)
	return RotateQuest
}
dm_QuestShown()
{
	if (RotateQuest = "Log")
		for quest in BeesmasQuests
			if (quest.letters = BeesmasQuest)
				return quest.title
	return RotateQuest " quest"
}
dm_QuestSkipped() => (QuestGatherField && QuestGatherField != "None" && IsSet(RotateQuest)
	&& (dm_QuestAside(dm_QuestNow()) || (QuestShare = "Not petals" && dm_PetalStep() !== 0)))
dm_DropQuest()
{
	global QuestGatherField
	if !dm_QuestSkipped()
		return 0
	QuestGatherField := "None"
	return 1
}
dm_QuestTurn() => !dm_QuestSkipped() && !(QuestShare = "Every 2nd" && LastGatherReason = "Quest")
dm_QuestReady() => ((BlackQuestCheck || BrownQuestCheck || BuckoQuestCheck || RileyQuestCheck || PolarQuestCheck || BeesmasQuestCheck || LogQuestCheck) && QuestGatherField && QuestGatherField != "None" && !dm_QuestSkipped())
dm_QuestFill()
{
	try if QuestLogFill[RotateQuest].Length
		return QuestLogFill[RotateQuest].Has(QuestGatherFieldSlot) ? QuestLogFill[RotateQuest][QuestGatherFieldSlot] : -1
	try y := %RotateQuest%Start[3]
	catch
		return -1
	if !(y && QuestGatherFieldSlot)
		return -1
	dm_GamePlace()
	pBM := Gdip_BitmapFromScreen(windowX+QuestBarInset "|" windowY+y+QuestBarSize*(QuestGatherFieldSlot-1)+QuestBarGapSize+5 "|300|1"), green := red := 0
	Loop 300
	{
		c := Gdip_GetPixel(pBM, A_Index-1, 0) & 0xFFFFFF
		if (c = 0x6EFF60)
			green := A_Index
		else if (c = 0xF46C55)
			red := A_Index
	}
	Gdip_DisposeImage(pBM)
	return (green || red) ? green : -1
}
dm_StepFill(step)
{
	if step.done
		return 288
	if RegExMatch(step.text, "(\d[\dO.,]*)\s?/\s?(\d[\dO.,]*)", &m)
	{
		have := RegExReplace(StrReplace(m[1], "O", "0"), "\D"), all := RegExReplace(StrReplace(m[2], "O", "0"), "\D")
		if (all > 0 && Abs((exact := 288*have/all) - step.fill) < 3)
			return exact + 0.0
	}
	return step.fill
}
dm_QuestStuck(seconds?)
{
	static stuck := Map()
	key := dm_QuestNow()
	if IsSet(seconds)
		stuck[key] := seconds
	return stuck.Has(key) ? stuck[key] : 0
}
dm_QuestGained(from, to) => Floor(to) > Floor(from) || (to > from && IsFloat(to) && IsFloat(from))
dm_QuestTrip(field, slot, from, to, seconds)
{
	if (from < 0 || to < 0)
		return
	if (slot != QuestGatherFieldSlot)
		return dm_QuestStuck(0)
	if (dm_QuestStuck(seconds) >= QuestStuckMins*60 && QuestStuckMins)
	{
		shown := dm_QuestShown(), dm_QuestStuck(0), dm_QuestAside(dm_QuestNow(), 3600)
		dm_setStatus("Skipping", shown " for an hour`nNo progress in " field " for " seconds//60 " minutes, the next quest in the list has its turn")
	}
}
dm_TripNext(here)
{
	global TripFrom
	if (!JoinTrips || youDied || dm_NightInterrupt() || dm_MondoInterrupt())
		return
	TripFrom := here
	switch here
	{
		case "clock": dm_BlueberryDis()
	}
	TripFrom := ""
}
dm_TripReset(name, reset*)
{
	global TripFrom
	if (TripFrom && Machines.Places.Has(TripFrom "-" name))
		return
	TripFrom := "", dm_Reset(reset*)
}
dm_TripPath(name)
{
	global TripFrom
	path := TripFrom ? TripFrom "-" name : name, TripFrom := ""
	return path
}
