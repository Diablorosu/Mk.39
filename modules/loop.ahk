dm_Start() {
	global serverStart := nowUnix(), QueueGroup, QuestLogOld
	static tasks := Map("Night", dm_Night, "Mondo", dm_Mondo, "Planter", dm_Planters, "Bugrun", dm_Bugrun, "Collect", dm_Collect
		, "QuestRotate", dm_QuestRotate, "Boost", dm_Boost, "GoGather", dm_GoGather)
	dm_GameFront()
	dm_FeatureTest()
	Loop {
		played := 0
		for name in priorityList
			if !dm_GroupRests(name)
				SetKeyDelay(100 + KeyDelay), dm_FreshStart(), QueueGroup := name, went := Outings, tasks[name](), played := 1, QuestLogOld := QuestLogOld || (Outings != went && !(name ~= "^(GoGather|QuestRotate)$"))
		if !played
			Sleep 1000
	}
}
dm_MondoInterrupt() {
	if (MondoBuffCheck != 1)
		return 0
	minute := Integer(FormatTime(A_NowUTC, "m")), rested := nowUnix() - LastMondoBuff > 960
	if (MondoAction = "Kill")
		return minute < 14 && rested
	if dm_GatherBoostInterrupt()
		return 0
	switch MondoAction {
		case "Buff": return minute < 14 && rested
		case "Guid": return minute < 12 && PMondoGuid && nowUnix() - LastGuid < 60
		case "Tag": return minute <= 8 && PMondoGuid && rested
	}
	return 0
}
dm_BeesmasInterrupt() {
	if (beesmasActive != 1 || BeesmasGatherInterruptCheck != 1)
		return 0
	for name in ["Stockings", "Feast", "Gingerbread", "SnowMachine", "Candles", "Samovar", "LidArt", "WinterMemoryMatch"]
		if dm_ClaimDue(name)
			return 1
	return dm_ClaimDue("RBPDelevel") || dm_ClaimDue("GummyBeacon")
}
dm_MemoryMatchInterrupt() {
	if (MemoryMatchInterruptCheck != 1)
		return 0
	for name in ["Normal", "Mega", "Extreme"]
		if dm_ClaimDue(name "MemoryMatch")
			return 1
	return beesmasActive = 1 && dm_ClaimDue("WinterMemoryMatch")
}
dm_GatherBoostInterrupt() => nowUnix() - GatherFieldBoostedStart < 900 || nowUnix() - LastGlitter < 900
dm_BugrunInterrupt(ahead := 0) {
	static kinds := [["Ladybugs", 330], ["RhinoBeetles", 330], ["Spider", 1830], ["Mantis", 1230], ["Scorpions", 1230], ["Werewolf", 3630]]
	polar := PolarQuestCheck && PolarQuestGatherInterruptCheck, bucko := BuckoQuestCheck && BuckoQuestGatherInterruptCheck
	riley := RileyQuestCheck && RileyQuestGatherInterruptCheck
	for kind in kinds {
		name := kind[1]
		wanted := (BugrunInterruptCheck && Bugrun%name%Check) || (polar && Quest%name%) || (riley && RileyAll)
			|| (bucko && ((name = "RhinoBeetles" && BuckoRhinoBeetles) || (name = "Mantis" && BuckoMantis)))
			|| (riley && ((name = "Ladybugs" && RileyLadybugs) || (name = "Scorpions" && RileyScorpions)))
		if (wanted && nowUnix() + ahead - LastBugrun%name% > Floor(kind[2] * (1 - (MonsterRespawnTime || 0) * 0.01)))
			return 1
	}
	return 0
}
