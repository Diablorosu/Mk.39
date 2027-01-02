dm_QueueTasks()
{
	tasks := [], faster := dm_RespawnShare()
	if (CheckNight = 1)
		tasks.Push(["Night", "Night: Vicious Bee", 0, 86400])
	if MondoBuffCheck
	{
		minute := Integer(FormatTime(A_NowUTC, "m")), hour := nowUnix() - Mod(nowUnix(), 3600)
		tasks.Push(["Mondo", "Mondo Chick", (minute < 14 && nowUnix()-LastMondoBuff > 960) ? 0 : hour+3600, 3600])
	}
	if PlanterMode
		Loop 3
			if (PlanterName%A_Index% != "None")
				tasks.Push(["Planter", PlanterName%A_Index% " (" PlanterField%A_Index% ")", PlanterHarvestTime%A_Index%, 86400])
	for b in ["Spider", "Ladybugs", "RhinoBeetles", "Mantis", "Werewolf", "Scorpions"]
		if (Bugrun%b%Check || dm_QuestKill(b))
			tasks.Push(["Bugrun", BugRun.Bugs[b].shown, LastBugrun%b% + Floor(Countdown.Of("Bugrun" b)*faster), Countdown.Of("Bugrun" b)*faster])
	for b in ["TunnelBear", "KingBeetle", "StumpSnail", "CoconutCrab"]
		if %b%Check
			tasks.Push(["Bugrun", Bosses.List[b].shown, Last%b% + Bosses.Rest(b), Bosses.Rest(b)])
	Machine("Clock,RoboPass,HoneyDis,AntPass,TreatDis,BlueberryDis,StrawberryDis,CoconutDis,GlueDis,RoyalJellyDis")
	if beesmasActive
		Machine("Stockings,Feast,Gingerbread,SnowMachine,Candles,Samovar,LidArt,GummyBeacon,RBPDelevel,WinterMemoryMatch")
	Machine("NormalMemoryMatch,MegaMemoryMatch,ExtremeMemoryMatch,Honeystorm,StickerPrinter,Sprout")
	if (BeesmasQuestCheck || LogQuestCheck)
		for task in dm_BeesmasQueue()
			tasks.Push(["QuestRotate", task, 0, 86400])
	if StickerStackCheck
		tasks.Push(["Boost", "Sticker Stack", LastStickerStack+StickerStackTimer, StickerStackTimer])
	if ShrineCheck
		tasks.Push(["Boost", "Wind Shrine", LastShrine+3600, 3600])
	if !(!QuestBoostCheck && dm_QuestReady())
		for colour in ["Blue", "Red", "Mountain"]
			if (FieldBooster1 = colour || FieldBooster2 = colour || FieldBooster3 = colour)
				tasks.Push(["Boost", colour " Booster", Max(dm_ClaimAt(colour "Boost"), Max(LastBlueBoost, LastRedBoost, LastMountainBoost)+FieldBoosterMins*60), 2700])
	return tasks
	Machine(names)
	{
		Loop Parse names, ","
			if %A_LoopField%Check
				tasks.Push(["Collect", dm_Claims()[A_LoopField][1], dm_ClaimAt(A_LoopField), dm_Claims()[A_LoopField][2]])
	}
}
dm_QuestKill(bug)
{
	try
		if (PolarQuestCheck && Quest%bug%)
			return 1
	try
		if (BuckoQuestCheck && Bucko%bug%)
			return 1
	try
		if (RileyQuestCheck && (RileyAll || Riley%bug%))
			return 1
	return 0
}
dm_QueueField(round)
{
	if (dm_QuestReady() && (dm_QuestStays() || !(QuestShare = "Every 2nd" && Mod(round, 2) = (LastGatherReason = "Quest"))))
		return ["Gather: " QuestGatherField " (" dm_QuestShown() ")", QuestGatherMins*60]
	fields := []
	Loop 3
		if (A_Index = 1 || FieldName%A_Index% != "None")
			fields.Push(A_Index)
	at := 1
	for i, n in fields
		if (n = CurrentFieldNum)
			at := i
	n := fields[Mod(at - 1 + round - 1, fields.Length) + 1]
	return ["Gather: " FieldName%n%, FieldUntilMins%n%*60]
}
dm_Queue(count := 5)
{
	list := [], tasks := dm_QueueTasks(), t := nowUnix(), round := 0, at := 1
	for i, group in priorityList
		if (group = QueueGroup)
			at := i
	for task in tasks
		if (task[1] = QueueGroup && IsSet(objective) && InStr(objective, task[2]) && task[3] <= t)
			task[3] := t + task[4]
	if (QueueGroup = "GoGather")
		t := Max(t+30, QueueGatherEnd), at++, round := 1
	else
		t += 30
	Loop 8
	{
		while (at <= priorityList.Length)
		{
			group := priorityList[at++]
			if (group = "GoGather")
			{
				field := dm_QueueField(++round), list.Push([field[1], t]), t += field[2] + 60
				if (list.Length >= count)
					return list
				continue
			}
			for task in tasks
				if (task[1] = group && task[3] <= t)
				{
					list.Push([task[2], t]), t += 60, task[3] := t + task[4]
					if (list.Length >= count)
						return list
				}
		}
		at := 1
	}
	return list
}
dm_QueueUpdate()
{
	static shown := "", sent := "", sentAt := 0
	try
	{
		if (MacroState != 2)
			return
		text := names := ""
		for item in dm_Queue()
			text .= (A_Index > 1 ? "`r`n" : "") A_Index ". " FormatTime(DateAdd(A_Now, item[2]-nowUnix(), "S"), "HH:mm") "  " item[1], names .= item[1] "`n"
		if (text != shown)
			Desk.Next(shown := text)
		if (QueueDiscord && names != sent && A_TickCount-sentAt > 300000)
		{
			sent := names, sentAt := A_TickCount
			DetectHiddenWindows 1
			if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
				SendMessage 0xC2, 0, StrPtr("[" A_MM "/" A_DD "][" A_Hour ":" A_Min ":" A_Sec "] Queue: next tasks`n" StrReplace(text, "`r")), , , , , , 2000
			DetectHiddenWindows 0
		}
		return StrReplace(text, "`r`n", "; ")
	}
	catch as e
		OutputDebug "Queue: " e.Message " " e.Line
}
