/*
Diablo Macro - trips
Written for Diablo Macro on 2026-12-24. Licensed under GPL-3.0, see LICENSE.md.

Decisions about when to leave a field and what to do on the way:
	- the quicker way home ("Auto" beside Walk and Reset)
	- another round in the field while the bag is almost empty and nothing else is ready
	- how often quests take the place of the main field, and putting a quest aside when it makes no progress
	- one trip for two machines that are close together
*/

; ---- bag ----
; how full the bag is, in percent. Finer than the 5% steps of BackpackPercentFiltered while the bag is less than a quarter full
dm_BagPercent()
{
	if (BackpackPercentFiltered >= 25)
		return BackpackPercentFiltered
	GetRobloxClientPos(hwnd := GetRobloxHWND())
	pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2+60 "|" windowY+GetYOffset(hwnd)+6 "|221|1"), full := 0
	Loop 221
	{
		c := Gdip_GetPixel(pBM, A_Index-1, 0)
		if ((c >> 16 & 0xFF) < 0x80 && (c >> 8 & 0xFF) > 0xC0 && (c & 0xFF) < 0xB0)
			full := A_Index
		else if (A_Index > 3) ; the bar has a round corner
			break
	}
	Gdip_DisposeImage(pBM)
	return full ? Round(full/2.21, 1) : BackpackPercentFiltered
}
; "Walk" or "Reset" for a field set to Auto: a reset is quicker, but empties the bag
dm_WayHome(returnType)
{
	if (returnType != "Auto")
		return returnType
	return (dm_BagPercent() <= (BloomTrips ? Max(10, AutoResetPack) : AutoResetPack)) ? "Reset" : "Walk" ; after blooms it stands a little off its place, and the walk misses the hive more often
}

; ---- another round ----
; called when the time in a field is up. Adds a round to limit and returns 1 when going home now would be a wasted trip
; drift: does the character go back to its sprinkler in this field?
; quest: how far the quest step is, questRound: how far it was when this round began (-1 = not known)
dm_StayLonger(&limit, seconds, start, quest, &questRound, drift := 0)
{
	global StayEnded := "" ; why there was no other round, for the log
	if (!StayCheck || (nowUnix()-start) >= Max(3600, seconds) || !(fieldOverrideReason = "None" || fieldOverrideReason = "Quest"))
		return 0
	if (fieldOverrideReason = "None" && (FieldName2 != "None" || dm_QuestReady())) ; the next field or quest has its turn
		return (StayEnded := "next field or quest", 0)
	if (fieldOverrideReason = "Quest" && QuestShare = "Every 2nd")
		return 0
	if (fieldOverrideReason = "Quest" && questRound >= 0 && quest <= questRound) ; otherwise a quest that makes no progress is never put aside
		return (StayEnded := "no quest progress", 0)
	if BloomTrips ; every walk to a bloom and back leaves the character a little off its place, and in the end off the field
		return (StayEnded := "after " BloomTrips " blooms", 0)
	if (!drift && FieldName != "Pine Tree" && nowUnix()-start+seconds > 660) ; Pine Tree is large enough. The pattern drifts a little with every turn: after 11 minutes it had left Blue Flower through the door of the HQ
		return (StayEnded := "long enough without a new start in the field", 0)
	if ((bag := dm_BagPercent()) > StayPack)
		return (StayEnded := "bag " Round(bag) "%", 0)
	if (due := dm_SomethingDue())
		return (StayEnded := due " is ready", 0)
	limit := nowUnix()-start + seconds, questRound := quest
	dm_setStatus("Gathering", FieldName " - another round`nBag " bag "%, nothing else is ready")
	return 1
}
; what the main loop would do next at the hive, or "" when everything that is switched on is still cooling down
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
	; as in dm_Boost and dm_toAnyBooster: with a quest to gather for, the boosters are left alone unless the quests may use the Boost page
	if ((QuestBoostCheck || !QuestGatherField || QuestGatherField = "None") && now-Max(LastBlueBoost, LastRedBoost, LastMountainBoost) > FieldBoosterMins*60)
		for colour in boosters
			Loop 3
				if (FieldBooster%A_Index% = colour && dm_ClaimReady(colour "Boost"))
					return colour " booster"
	if PlanterMode
		Loop 3
			if (PlanterName%A_Index% != "None" && now >= PlanterHarvestTime%A_Index%)
				return "Planter"
	balloon := now-Max(LastConvertBalloon, BalloonTried) ; a try counts too: a small load doesn't always refresh it, and going home again at once wouldn't help
	if ((ConvertBalloon = "Every" && balloon > ConvertMins*60) || (ConvertBalloon != "Never" && balloon > 2700))
		return "Balloon"
	return ""
}

; ---- quests and the main field ----
; the petals a quest step asks for. "" = the colour isn't known, 0 = this step has nothing to do with petals
dm_PetalStep()
{
	static steps := Map("Petal Tabbouleh", ["Green", "Pink"], "Mashed Blooms", ["", "", ""], "Petals", ["", "", ""])
	try quest := %RotateQuest%Quest
	catch
		return 0
	if (quest = "Petals" && RotateQuest = "Bucko") ; "Catch 15 Blue Bloom Petals in the Clover Field": all three steps ask for blue ones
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
; the quest being done, as it is called in the list of the Priority page
dm_QuestNow()
{
	if (RotateQuest = "Beesmas" || RotateQuest = "Log")
		for quest in BeesmasQuests
			if (quest.letters = BeesmasQuest)
				return dm_BeesmasKey(quest)
	return RotateQuest
}
; and as it is called in messages
dm_QuestShown()
{
	if (RotateQuest = "Log")
		for quest in BeesmasQuests
			if (quest.letters = BeesmasQuest)
				return quest.title
	return RotateQuest " quest"
}
; 1 when the quest being looked at has a field to gather in, but shouldn't be done now
dm_QuestSkipped() => (QuestGatherField && QuestGatherField != "None" && IsSet(RotateQuest)
	&& (dm_QuestAside(dm_QuestNow()) || (QuestShare = "Not petals" && dm_PetalStep() !== 0)))
; leaves such a quest's field out, so that the next quest or the main field gets its turn
dm_DropQuest()
{
	global QuestGatherField
	if !dm_QuestSkipped()
		return 0
	QuestGatherField := "None"
	return 1
}
; should this gather be for the quest?
dm_QuestTurn() => !dm_QuestSkipped() && !(QuestShare = "Every 2nd" && LastGatherReason = "Quest")
dm_QuestReady() => ((BlackQuestCheck || BrownQuestCheck || BuckoQuestCheck || RileyQuestCheck || PolarQuestCheck || BeesmasQuestCheck || LogQuestCheck) && QuestGatherField && QuestGatherField != "None" && !dm_QuestSkipped())
; length in pixels of the green part of the bar of the current quest step, -1 if the bar can't be read. The quest log must be open
dm_QuestFill()
{
	try if QuestLogFill[RotateQuest].Length ; read together with the rest of the log
		return QuestLogFill[RotateQuest].Has(QuestGatherFieldSlot) ? QuestLogFill[RotateQuest][QuestGatherFieldSlot] : -1
	try y := %RotateQuest%Start[3]
	catch
		return -1
	if !(y && QuestGatherFieldSlot)
		return -1
	GetRobloxClientPos()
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
; how far a step is, 0 to 288. From its numbers when they fit the bar, because a trip can be too little to move a bar by a pixel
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
; The time a quest has been gathered for without moving. After QuestStuckMins of it (0 = never) it is put aside for an hour, and the next one in
; the list has its turn (D, 2026-12-27: after about 10 minutes). The time adds up over trips and starts again when the quest moves
dm_QuestStuck(seconds?)
{
	static stuck := Map()
	key := dm_QuestNow()
	if IsSet(seconds)
		stuck[key] := seconds
	return stuck.Has(key) ? stuck[key] : 0
}
; is this more than before? The numbers can be read once and not the next time; then only a step of the bar counts
dm_QuestGained(from, to) => Floor(to) > Floor(from) || (to > from && IsFloat(to) && IsFloat(from))
; called after a gather: seconds = how long it hasn't moved at the end of it, before that time from earlier trips was added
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

; ---- machines close together ----
; called right after a machine was used, with the character still beside it: goes on to a neighbour that is ready too
dm_TripNext(here)
{
	global TripFrom
	if (!JoinTrips || youDied || dm_NightInterrupt() || dm_MondoInterrupt())
		return
	TripFrom := here
	switch here
	{
		case "clock": dm_BlueberryDis()
		case "blueberrydis": dm_StrawberryDis()
		case "treatdis": dm_MemoryMatch("Normal")
		case "honeydis": (QuestAnt || AntPassAction = "challenge") ? 0 : dm_Ant()
	}
	TripFrom := ""
}
; gets ready for a trip: a reset, or nothing when there is a way from where the character stands. Then dm_gotoCollect(dm_TripPath(name))
dm_TripReset(name, reset*)
{
	global TripFrom
	if (TripFrom && paths["gtc"].Has(TripFrom "-" name))
		return
	TripFrom := "", dm_Reset(reset*)
}
dm_TripPath(name)
{
	global TripFrom
	path := TripFrom ? TripFrom "-" name : name, TripFrom := "" ; if this way fails, the next attempt starts at the hive
	return path
}
