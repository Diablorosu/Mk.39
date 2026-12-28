/*
Diablo Macro - the quests of the quest log: those of Beesmas, the winter event, and all others
Written for Diablo Macro on 2026-12-25. Licensed under GPL-3.0, see LICENSE.md.

Beesmas quests have a red page with a green title in the quest log, so all of them are found, whatever they are called. All other quests that
aren't the repeatable ones of Polar Bear, Black Bear, Bucko Bee, Riley Bee, Brown Bear or Honey Bee are done in the same way ("Other quests").
Their steps are read as text (quest_log.ahk): the macro gathers the pollen, items and goo they ask for, defeats the bugs, uses the machines
(quest_steps.ahk), and hands a quest in when all of its steps are done. After a Beesmas quest it switches the machine of this quest on,
uses it once and reports whether it works.
Steps the macro can't do on purpose (hive combos, stickers ...) are listed as such; they still count when they happen.
BeesmasQuests holds the quests of both kinds, BeesmasQuest is the one that is being done.
*/

; how much a step asks for: "Collect 2,500 White Pollen" -> 2500. Items take far longer than pollen, one counts as 50,000
dm_BeesmasAmount(text)
{
	if !RegExMatch(text, "\d[\dO.,]*", &m)
		return 1e12
	return RegExReplace(StrReplace(m[], "O", "0"), "\D") * (InStr(text, "Pollen") || InStr(text, "Goo") ? 1 : 50000)
}
; does a Beesmas quest still ask for petals?
dm_BeesmasPetals()
{
	for quest in dm_LogActive()
		for step in quest.steps
			if (!step.done && InStr(step.text, "Petal"))
				return 1
	return 0
}
; the machine a quest unlocks, by its title: [name in the settings, name in the status, function], or 0
dm_BeesmasMachine(letters)
{
	static machines := ["feast", "Feast", "Beesmas Feast", dm_Feast, "snowmachine", "SnowMachine", "Snow Machine", dm_SnowMachine, "stocking", "Stockings", "Stockings", dm_Stockings
		, "gingerbread", "Gingerbread", "Gingerbread House", dm_GingerbreadHouse, "candie", "Candles", "Candles", dm_Candles, "samovar", "Samovar", "Samovar", dm_Samovar
		, "iidart", "LidArt", "Lid Art", dm_LidArt, "beacon", "GummyBeacon", "Gummy Beacon", dm_GummyBeacon, "wreath", "Wreath", "Honey Wreath", dm_Wreath
		, "deievei", "RBPDelevel", "RBP De-Level", dm_RBPDelevel, "partycake", "RBPDelevel", "RBP De-Level", dm_RBPDelevel, "onett", "LidArt", "Lid Art", dm_LidArt, "memorymatch", "WinterMemoryMatch", "Memory Match", dm_MemoryMatch.Bind("Winter")]
	Loop machines.Length//4
		if InStr(letters, machines[4*A_Index-3])
			return [machines[4*A_Index-2], machines[4*A_Index-1], machines[4*A_Index]]
	return 0
}
; who has given the quest: "Polar Bear's Beesmas Feast" -> "Polar". Bee Bear's quests have no name in the title ("Beesmas Begins"), "" is for the others
dm_BeesmasGiver(quest)
{
	static givers := Map("Polar", "poiarbear", "Bucko", "buckobee", "Riley", "riiey?bee", "Black", "biackbear", "Brown", "brownbear", "Honey", "honey?bee", "Bee", "beebear"
		, "Mother", "motherbear", "Panda", "pandabear", "Science", "sciencebear", "Onett", "onett", "Dapper", "dapperbear", "Stick", "stickbug", "Robo", "robobear"
		, "Spirit", "spiritbear", "Gummy", "gummybear")
	for giver, start in givers
		if RegExMatch(quest.letters, "^i?" start)
			return giver
	for step in quest.steps ; "... Sticker to give to Onett."
		for giver, start in givers
			if RegExMatch(dm_Letters(step.text), "giveto" start)
				return giver
	return (quest.title = "" || RegExMatch(quest.title, "i)['’`]\s?s\b")) ? "" : "Bee"
}
dm_BeesmasReady(quest)
{
	for step in quest.steps
		if !step.done
			return 0
	return quest.steps.Length > 0
}
; who has given a quest of the log, Beesmas or not
dm_GiverOf(quest) => quest.beesmas ? dm_BeesmasGiver(quest) : dm_QuestGiver(quest)
; the quests of both kinds that are switched on, in the order of the Priority page
dm_LogActive()
{
	list := []
	for quest in dm_BeesmasSorted()
		if dm_LogOn(quest)
			list.Push(quest)
	return list
}
dm_LogQuestProg() => dm_BeesmasQuestProg()
; the whole log was read: keeps its quests for the list, also those that are switched off
dm_LogKeep()
{
	global BeesmasQuests := [], BeesmasScanned := nowUnix()
	for quest in QuestLog
		if dm_IsLogQuest(quest)
			BeesmasQuests.Push(quest)
	dm_LogTexts()
}
; the quests with their steps and what the macro does for them, as text for the pages, Discord and the next start
dm_LogTexts()
{
	global BeesmasQuestProgress, LogQuestProgress
	texts := Map(0, "", 1, "")
	for quest in dm_BeesmasSorted()
	{
		text := StrReplace(quest.title, "|", "I"), kind := quest.beesmas ? 1 : 0
		for step in quest.steps
			text .= "|    " (step.done ? "Done: " : Format("{}%: ", step.fill*100//288)) StrReplace(step.text, "|", "I") (step.done ? "" : "  (" dm_BeesmasStep(step.text).note ")")
		texts[kind] .= (texts[kind] = "" ? "" : "|") StrReplace(text, "`n", " ")
	}
	if (texts[1] != BeesmasQuestProgress)
		IniWrite BeesmasQuestProgress := texts[1], "settings\dm_config.ini", "Quests", "BeesmasQuestProgress"
	if (texts[0] != LogQuestProgress)
		IniWrite LogQuestProgress := texts[0], "settings\dm_config.ini", "Quests", "LogQuestProgress"
}
; reads the quests and chooses where to gather for them
dm_BeesmasQuestProg()
{
	global QuestGatherField := "None", QuestGatherFieldSlot := 0, BeesmasQuestComplete := 1, LogQuestComplete := 1, BeesmasQuests, BeesmasQuest, BeesmasScanned
		, QuestLogFill, RotateQuest
	if !(BeesmasQuestCheck || LogQuestCheck)
		return
	dm_setShiftLock(0), dm_OpenMenu("questlog")
	if !dm_Ocr.Ready()
	{
		dm_setStatus("Error", "The quests of the quest log need the text recognition of Windows: " dm_Ocr.Error)
		return
	}
	if (BeesmasQuest != "" && (nowUnix()-BeesmasScanned < 900 || (BeesmasScanned && !HiveConfirmed))) ; only the quest that is being done. In a field always
	{
		quest := dm_LogFind((q) => dm_IsLogQuest(q) && q.letters = BeesmasQuest)
		if IsObject(quest)
			for i, known in BeesmasQuests
				if (known.letters = BeesmasQuest)
					BeesmasQuests[i] := quest
	}
	else
	{
		if (A_TickCount-QuestLogRead > 45000 || !QuestLogRead)
			dm_LogScan()
		else
			dm_LogKeep()
	}
	BeesmasQuest := "", smallest := 0
	for quest in dm_LogActive() ; the highest on the Priority page that has something to gather
		if !dm_QuestAside(dm_BeesmasKey(quest)) ; it made no progress: the next one
			for i, step in quest.steps
				if (!step.done && (plan := dm_BeesmasStep(step.text)).do = "gather"
					&& (QuestGatherField = "None" || (BeesmasQuest = quest.letters && dm_BeesmasAmount(step.text) < smallest))) ; its shortest step first
					smallest := dm_BeesmasAmount(step.text), QuestGatherField := SameField(quest, plan), QuestGatherFieldSlot := i, BeesmasQuest := quest.letters, BeesmasQuestComplete := LogQuestComplete := 0
	for quest in BeesmasQuests
		if (quest.letters = BeesmasQuest)
		{
			if (!IsSet(RotateQuest) || RotateQuest = "Beesmas" || RotateQuest = "Log")
				RotateQuest := quest.beesmas ? "Beesmas" : "Log"
			QuestLogFill["Beesmas"] := QuestLogFill["Log"] := fills := []
			for step in quest.steps
				fills.Push(dm_StepFill(step))
		}
	dm_LogTexts()

	; for a colour: the field that another open step of this quest names, when that has the colour too. So both steps are done at once
	SameField(quest, plan)
	{
		if plan.HasOwnProp("fields")
			for other in quest.steps
				if (!other.done && (that := dm_BeesmasStep(other.text)).do = "gather" && !that.HasOwnProp("fields"))
					for field in plan.fields
						if (field = that.what)
							return field
		return plan.what
	}
}
; the turn of these quests: hands in, asks for new ones, uses machines, defeats bugs. The field to gather in is left in QuestGatherField
dm_BeesmasQuest()
{
	global
	local quest, step, giver, wanted, plan, before, bug, value
	static handIn := Map(), kills := ["Ladybugs", 330, "RhinoBeetles", 330, "Spider", 1830, "Mantis", 1230, "Scorpions", 1230, "Werewolf", 3600]
	if !(BeesmasQuestCheck || LogQuestCheck)
		return
	RotateQuest := "Beesmas"
	dm_BeesmasQuestProg()
	for quest in dm_LogActive()
	{
		if (!dm_BeesmasReady(quest) || (handIn.Has(quest.letters) && nowUnix()-handIn[quest.letters] < 3600))
			continue
		handIn[quest.letters] := nowUnix()
		if ((giver := dm_GiverOf(quest)) && paths["gtq"].Has(StrLower(giver)))
			dm_BeesmasHandIn(quest, giver)
		else
			dm_setStatus("Warning", "Quest finished: " quest.title "`nThe macro doesn't know the way to its giver, please hand it in")
		if dm_NightInterrupt()
			return
	}
	if BeesmasQuestCheck
		dm_BeesmasVisit()
	if (dm_NightInterrupt() || dm_MondoInterrupt())
		return
	if dm_QuestMachine()
	{
		RotateQuest := "Beesmas"
		if (dm_NightInterrupt() || dm_MondoInterrupt())
			return
	}
	; bugs: the bug run looks at the settings of Polar Bear's quests, so they are set for one run
	wanted := Map()
	for quest in dm_LogActive()
		for step in quest.steps
			if (!step.done && (plan := dm_BeesmasStep(step.text)).do = "bug")
				Loop kills.Length//2
					if (kills[2*A_Index-1] = plan.what && nowUnix()-LastBugrun%plan.what% > kills[2*A_Index]*(1-(MonsterRespawnTime ? MonsterRespawnTime : 0)*0.01))
						wanted[plan.what] := 1
	if wanted.Count
	{
		before := Map()
		for bug in wanted
			before[bug] := Quest%bug%, Quest%bug% := 1
		dm_Bugrun()
		for bug, value in before
			Quest%bug% := value
		BeesmasScanned := 0
	}
	if (dm_NightInterrupt() || dm_MondoInterrupt())
		return
	RotateQuest := "Beesmas"
	dm_BeesmasQuestProg()
}
dm_BeesmasHandIn(quest, giver)
{
	global BeesmasScanned, TotalQuestsComplete, SessionQuestsComplete
	dm_updateAction("Quest")
	dm_VisitGiver(giver)
	BeesmasScanned := 0, dm_BeesmasQuestProg()
	for known in BeesmasQuests
		if (known.letters = quest.letters && dm_BeesmasReady(known))
			return dm_setStatus("Warning", "Quest couldn't be handed in: " quest.title)
	dm_setStatus("Completed", (quest.beesmas ? "Beesmas quest: " : "Quest: ") quest.title)
	TotalQuestsComplete++, SessionQuestsComplete++
	PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
	IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
	IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
	dm_BeesmasNote("completed: " quest.title)
	if (quest.beesmas && (machine := dm_BeesmasMachine(quest.letters)))
		dm_BeesmasTest(machine)
}
; switches a Beesmas machine on, uses it once and says whether that worked
dm_BeesmasTest(machine)
{
	global
	local name := machine[1], label := machine[2], use := machine[3], works, before
	EnableBeesmasTime := nowUnix() + 30*86400 ; also when the web page behind this can't be reached after a restart
	IniWrite EnableBeesmasTime, "settings\dm_config.ini", "Settings", "EnableBeesmasTime"
	if !beesmasActive
		dm_EnableBeesmas(1)
	before := %name%Check, %name%Check := 1, Last%name% := 0, LastCollected := ""
	try MainGui[name "Check"].Value := 1
	dm_setStatus("Testing", label)
	if (name = "Wreath") ; its path starts at the hive
		dm_Reset()
	use()
	works := InStr(LastCollected, label) ? 1 : 0
	if (works || before)
		IniWrite 1, "settings\dm_config.ini", "Collect", name "Check"
	else ; not used: try again with the next quest or after a restart
	{
		%name%Check := 0
		try MainGui[name "Check"].Value := 0
	}
	dm_setStatus(works ? "Tested" : "Warning", label (works ? " works, and is used from now on" : " couldn't be used after its quest"))
	dm_BeesmasNote(label (works ? " works" : " couldn't be used"))
	return works
}
dm_BeesmasNote(text)
{
	dm_AppendFile("settings\diagnostics\quests\beesmas.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") "  " text "`n")
}
; Gummy Bear is left out: each visit costs a gumdrop, and he throws visitors without a Gummy Mask or Gummy Boots out instead of talking to them.
; The way to him exists (paths\gtq-gummy.ahk) and is used to hand a quest of his in
; goes to the quest givers it knows the way to for their Beesmas quest, each at most every 12 hours. Bee Bear has several, one after another: every 3 hours
dm_BeesmasVisit()
{
	global BeesmasScanned, BeesmasVisits, HoneyQuestCheck
	seen := Map()
	Loop Parse BeesmasVisits, ","
		if ((part := StrSplit(A_LoopField, ":")).Length = 2)
			seen[part[1]] := part[2]
	for giver in ["Bee", "Mother", "Black", "Brown", "Panda", "Science", "Polar", "Bucko", "Onett", "Riley", "Dapper", "Stick", "Robo", "Spirit", "Honey"]
	{
		pause := (giver = "Bee") ? 10800 : 43200
		if (seen.Has(giver) && nowUnix()-seen[giver] < pause)
			continue
		for quest in BeesmasQuests ; one at a time from each
			if (quest.beesmas && dm_BeesmasGiver(quest) = giver)
				continue 2
		if (dm_NightInterrupt() || dm_MondoInterrupt())
			return
		dm_updateAction("Quest")
		seen[giver] := dm_VisitGiver(giver) ? nowUnix() : nowUnix()-pause+7200 ; not reached: again in 2 hours
		BeesmasScanned := 0, BeesmasVisits := ""
		for name, time in seen
			BeesmasVisits .= (BeesmasVisits = "" ? "" : ",") name ":" time
		IniWrite BeesmasVisits, "settings\dm_config.ini", "Quests", "BeesmasVisits"
		return ; one per turn, the rest of the macro goes on in between
	}
}
; for the queue: what these quests are waiting for, apart from gathering
dm_BeesmasQueue()
{
	list := []
	for quest in dm_LogActive()
	{
		if (dm_BeesmasReady(quest) && dm_GiverOf(quest))
			list.Push("Hand in: " quest.title)
		else
			for step in quest.steps
				if (!step.done && (plan := dm_BeesmasStep(step.text)).do = "machine" && dm_QuestMachineReady(plan))
				{
					list.Push("Machine for: " quest.title)
					break
				}
	}
	return list
}
; the buttons on the Quests and Priority pages: every step, and what the macro does for it
dm_BeesmasList(*)
{
	text := ""
	for part in [BeesmasQuestProgress, LogQuestProgress]
		if (part != "" && part != "Unknown")
			text .= (text = "" ? "" : "`n") StrReplace(part, "|", "`n")
	if (text = "")
		text := "No quest has been read yet.`n`nTick at least one quest and start the macro. It reads them from the quest log."
	dm_ShowText("Quests and their objectives", text)
}
; a long text in a window of its own, in the colours of the macro
dm_ShowText(title, text)
{
	static g := 0
	if g
		try g.Destroy()
	g := Gui("+AlwaysOnTop -MinimizeBox +Owner" MainGui.Hwnd, title)
	g.BackColor := UiTheme.Colors["Panel"], g.MarginX := g.MarginY := 10
	g.SetFont("s9 c" UiTheme.Colors["Text"], "Segoe UI")
	c := g.Add("Edit", "w560 h420 ReadOnly Multi -E0x200 Background" UiTheme.Colors["Field"], StrReplace(text, "`n", "`r`n"))
	try UiGui_NativeTheme(c)
	g.OnEvent("Escape", (*) => g.Destroy())
	g.Show(), SendMessage(0xB1, 0, 0, c) ; nothing selected
}
