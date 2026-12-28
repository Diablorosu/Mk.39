/*
Diablo Macro - the queue: the next tasks of the main loop
Written for Diablo Macro on 2026-12-25. Licensed under GPL-3.0, see LICENSE.md.

The queue follows the main loop: its order, what is switched on, and when each thing is ready again. It is a forecast: a quest,
a full bag, the night or a disconnect can change it. It is worked out again whenever the status changes.
*/

; everything that is switched on, in the order of the main loop: an array of [part of the loop, name, ready at, seconds until it is ready again]
dm_QueueTasks()
{
	static machines := ["Clock", "Wealth Clock", 3600, "AntPass", "Ant Pass", 7200, "RoboPass", "Robo Pass", 79200, "HoneyDis", "Honey Dispenser", 3600
			, "TreatDis", "Treat Dispenser", 3600, "BlueberryDis", "Blueberry Dispenser", 14400, "StrawberryDis", "Strawberry Dispenser", 14400
			, "CoconutDis", "Coconut Dispenser", 14400, "GlueDis", "Glue Dispenser", 79200, "RoyalJellyDis", "Royal Jelly Dispenser", 79200]
		, beesmas := ["Stockings", "Stockings", 3600, "Feast", "Beesmas Feast", 5400, "Gingerbread", "Gingerbread House", 7200, "SnowMachine", "Snow Machine", 7200
			, "Candles", "Candles", 14400, "Samovar", "Samovar", 21600, "LidArt", "Lid Art", 28800, "GummyBeacon", "Gummy Beacon", 28800
			, "RBPDelevel", "Robo Bear Party De-level", 10800, "WinterMemoryMatch", "Winter Memory Match", 14400]
		, others := ["NormalMemoryMatch", "Normal Memory Match", 7200, "MegaMemoryMatch", "Mega Memory Match", 14400, "ExtremeMemoryMatch", "Extreme Memory Match", 28800
			, "Honeystorm", "Honeystorm", 14400, "StickerPrinter", "Sticker Printer", 3600]
		, bugs := ["Spider", "Spider", 1830, "Ladybugs", "Ladybugs", 330, "RhinoBeetles", "Rhino Beetles", 330, "Mantis", "Mantis", 1230, "Werewolf", "Werewolf", 3630, "Scorpions", "Scorpions", 1230]
		, bosses := ["TunnelBear", "Tunnel Bear", 172800, "KingBeetle", "King Beetle", 86400, "StumpSnail", "Stump Snail", 345600, "Commando", "Commando Chick", 1800]
	tasks := [], faster := 1 - (MonsterRespawnTime ? MonsterRespawnTime : 0)*0.01
	if (CheckNight = 1)
		tasks.Push(["Night", "Night: Vicious Bee", 0, 86400])
	if MondoBuffCheck ; Mondo Chick comes at every full hour
	{
		minute := Integer(FormatTime(A_NowUTC, "m")), hour := nowUnix() - Mod(nowUnix(), 3600)
		tasks.Push(["Mondo", "Mondo Chick", (minute < 14 && nowUnix()-LastMondoBuff > 960) ? 0 : hour+3600, 3600])
	}
	if PlanterMode
		Loop 3
			if (PlanterName%A_Index% != "None")
				tasks.Push(["Planter", PlanterName%A_Index% " (" PlanterField%A_Index% ")", PlanterHarvestTime%A_Index%, 86400])
	Loop bugs.Length//3
		if (Bugrun%(b := bugs[3*A_Index-2])%Check || dm_QuestKill(b))
			tasks.Push(["Bugrun", bugs[3*A_Index-1], LastBugrun%b% + Floor(bugs[3*A_Index]*faster), bugs[3*A_Index]*faster])
	Loop bosses.Length//3
		if %(b := bosses[3*A_Index-2])%Check
			tasks.Push(["Bugrun", bosses[3*A_Index-1], Last%b% + Floor(bosses[3*A_Index]*faster), bosses[3*A_Index]*faster])
	Machine(machines)
	if beesmasActive
		Machine(beesmas)
	Machine(others)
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

	Machine(list)
	{
		Loop list.Length//3
		{
			name := list[3*A_Index-2]
			if !%name%Check
				continue
			tasks.Push(["Collect", list[3*A_Index-1], dm_ClaimAt(name), list[3*A_Index]])
		}
	}
}
; does a quest that is being done ask for these bugs?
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
; where it will gather next: [name, seconds]
dm_QueueField(round)
{
	if (dm_QuestReady() && !(QuestShare = "Every 2nd" && Mod(round, 2) = (LastGatherReason = "Quest")))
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
; the next tasks: an array of [name, about when]
dm_Queue(count := 5)
{
	list := [], tasks := dm_QueueTasks(), t := nowUnix(), round := 0, at := 1
	for i, group in priorityList
		if (group = QueueGroup)
			at := i
	for task in tasks ; what is being done now isn't next
		if (task[1] = QueueGroup && IsSet(objective) && InStr(objective, task[2]) && task[3] <= t)
			task[3] := t + task[4]
	if (QueueGroup = "GoGather") ; in a field, or on the way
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
; shows the queue on the Status page and sends it to Discord when that is switched on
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
			MainGui["queue"].Text := shown := text
		; not more often than every 5 minutes, and only when the tasks have changed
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
