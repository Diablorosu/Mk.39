; Any finished quest of the log goes back to its giver, ticked or not. Honey Bee's stays, and Gummy Bear costs a gumdrop, so only when it is ticked
dm_HandInTo(quest) {
	static known := ["Polar", "Bucko", "Riley", "Black", "Brown", "Mother", "Panda", "Science", "Onett", "Dapper", "Stick", "Robo", "Spirit", "Gummy", "Bee"]
	if (quest.letters ~= "oneyhunt|^i?honey?bee")
		return "Honey"
	for step in quest.steps
		if RegExMatch(step.text, "i)talk\W*t[o0]\W*(?:Gifted\W*)?(.+)", &m) {
			if (dm_Letters(m[1]) ~= "^i?honey")
				return "Honey"
			for giver in known
				if (InStr(dm_Letters(m[1]), dm_Letters(giver)) = 1)
					return giver
		}
	return dm_GiverOf(quest)
}
; the game writes "Complete! Talk to ..." only when the whole quest is done
dm_QuestFinished(quest) {
	for step in quest.steps
		if (step.text ~= "i)talk\W*t[o0]\b")
			return dm_BeesmasReady(quest)
	return 0
}
dm_ReadyFrom(giver) {
	if IsObject(QuestLog)
		for quest in QuestLog
			if (dm_QuestFinished(quest) && dm_HandInTo(quest) = giver)
				return 1
	return 0
}
dm_CountQuest() {
	global TotalQuestsComplete, SessionQuestsComplete
	TotalQuestsComplete++, SessionQuestsComplete++, PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
	IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
	IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
}
dm_HandInFinished() {
	global
	static rests := Map(), misses := Map()
	local quest, giver, now, before, key, still, works, machine, new, away
	if !HandInQuestCheck
		return
	Loop 15 {
		now := Next()
		if !(now && !dm_NightInterrupt() && !dm_MondoInterrupt())
			return
		giver := now.giver, before := Map()
		for quest in QuestLog
			if (dm_QuestFinished(quest) && dm_HandInTo(quest) = giver)
				before[Name(quest)] := quest
		dm_updateAction("Quest"), dm_VisitGiver(giver), dm_LogScan(), works := []
		if !QuestLog.Length { ; nothing could be read: neither handed in nor missed
			for key in before
				rests[key] := nowUnix() + 600
			return
		}
		for key, quest in before {
			still := 0
			for other in QuestLog
				still := still || (Name(other) = key && dm_QuestFinished(other))
			if still {
				misses[key] := misses.Get(key, 0) + 1, away := Min(3600 * 2 ** (misses[key] - 1), 43200), rests[key] := nowUnix() + away
				dm_setStatus("Warning", "Quest couldn't be handed in: " quest.title "`nTrying again in " away // 3600 " h")
				continue
			}
			if misses.Has(key)
				misses.Delete(key)
			dm_setStatus("Completed", (quest.beesmas ? "Beesmas quest: " : "Quest: ") quest.title), dm_CountQuest()
			if (quest.beesmas && BeesmasQuestCheck && (machine := dm_BeesmasMachine(quest.letters)))
				dm_BeesmasNote("completed: " quest.title), works.Push(machine)
		}
		if (giver = "Black" || giver = "Brown") {
			new := 0
			for quest in QuestLog
				new := new || (!quest.beesmas && dm_QuestGiver(quest) = giver)
			if (new || nowUnix() - Last%giver%Quest > 3600)
				IniWrite Last%giver%Quest := nowUnix(), "settings\dm_config.ini", "Quests", "Last" giver "Quest"
		}
		for machine in works
			dm_BeesmasTest(machine)
	}
	Name(quest) => quest.beesmas "|" (quest.letters || dm_Letters(quest.steps[1].text))
	Next() {
		for quest in QuestLog {
			if (!dm_QuestFinished(quest) || nowUnix() < rests.Get(Name(quest), 0) || (to := dm_HandInTo(quest)) = "Honey" || (to = "Gummy" && !dm_LogOn(quest)))
				continue
			if (to != "" && (Machines.Places.Has(StrLower(to)) || paths["gtq"].Has(to)))
				return {giver: to}
			rests[Name(quest)] := nowUnix() + 43200
			dm_setStatus("Warning", "Quest finished: " quest.title "`nThe macro doesn't know the way to its giver, please hand it in")
		}
		return 0
	}
}
