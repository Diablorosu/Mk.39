dm_BeesmasAmount(text)
{
	if !RegExMatch(text, "\d[\dO.,]*", &m)
		return 1e12
	return RegExReplace(StrReplace(m[], "O", "0"), "\D") * (InStr(text, "Pollen") || InStr(text, "Goo") ? 1 : 50000) + ((GatherUntilDone && !dm_StepStays(text)) ? 1e13 : 0) ; what is gathered until complete comes before petals
}
dm_BeesmasPetals()
{
	for quest in dm_LogActive()
		for step in quest.steps
			if (!step.done && InStr(step.text, "Petal"))
				return 1
	return 0
}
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
dm_BeesmasGiver(quest)
{
	static givers := Map("Polar", "poiarbear", "Bucko", "buckobee", "Riley", "riiey?bee", "Black", "biackbear", "Brown", "brownbear", "Honey", "honey?bee", "Bee", "beebear"
		, "Mother", "motherbear", "Panda", "pandabear", "Science", "sciencebear", "Onett", "onett", "Dapper", "dapperbear", "Stick", "stickbug", "Robo", "robobear"
		, "Spirit", "spiritbear", "Gummy", "gummybear")
	for giver, start in givers
		if RegExMatch(quest.letters, "^i?" start)
			return giver
	for step in quest.steps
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
dm_GiverOf(quest) => quest.beesmas ? dm_BeesmasGiver(quest) : dm_QuestGiver(quest)
dm_LogActive()
{
	list := []
	for quest in dm_BeesmasSorted()
		if dm_LogOn(quest)
			list.Push(quest)
	return list
}
dm_LogQuestProg() => dm_BeesmasQuestProg()
dm_LogKeep()
{
	global BeesmasQuests := [], BeesmasScanned := nowUnix()
	for quest in QuestLog
		if dm_IsLogQuest(quest)
			BeesmasQuests.Push(quest)
	dm_LogTexts()
}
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
dm_BeesmasQuestProg()
{
	global QuestGatherField := "None", QuestGatherFieldSlot := 0, BeesmasQuestComplete := 1, LogQuestComplete := 1, BeesmasQuests, BeesmasQuest, BeesmasScanned
		, QuestLogFill, RotateQuest
	if !(BeesmasQuestCheck || LogQuestCheck)
		return
	if !dm_Ocr.Ready()
	{
		dm_setStatus("Error", "The quests of the quest log need the text recognition of Windows: " dm_Ocr.Error)
		return
	}
	saved := QuestLogFor > 45000 && dm_LogFresh()
	if !saved
		dm_setShiftLock(0), dm_OpenMenu("questlog")
	if (!saved && BeesmasQuest != "" && (nowUnix()-BeesmasScanned < 3600 || (BeesmasScanned && !HiveConfirmed)))
	{
		quest := dm_LogFind((q) => dm_IsLogQuest(q) && q.letters = BeesmasQuest)
		if IsObject(quest)
			for i, known in BeesmasQuests
				if (known.letters = BeesmasQuest)
					BeesmasQuests[i] := quest
	}
	else
	{
		if dm_LogFresh()
			dm_LogKeep()
		else
			dm_LogScan()
	}
	BeesmasQuest := "", smallest := 0
	for quest in dm_LogActive()
		if (!(aside := dm_QuestAside(dm_BeesmasKey(quest))) || GatherUntilDone)
			for i, step in quest.steps
				if (!step.done && (!aside || dm_StepStays(step.text)) && (plan := dm_BeesmasStep(step.text)).do = "gather"
					&& (QuestGatherField = "None" || (BeesmasQuest = quest.letters && dm_BeesmasAmount(step.text) < smallest)))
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
dm_BeesmasQuest()
{
	global
	local quest, step, giver, wanted, plan, before, bug, value, moved := []
	if !(BeesmasQuestCheck || LogQuestCheck)
		return
	RotateQuest := "Beesmas"
	dm_BeesmasQuestProg()
	for quest in dm_LogActive()
	{
		if (HandInQuestCheck || !dm_BeesmasReady(quest) || dm_Until("HandIn", dm_HandInKey(quest)))
			continue
		dm_Until("HandIn", dm_HandInKey(quest), 3600)
		if ((giver := dm_GiverOf(quest)) && (Machines.Places.Has(StrLower(giver)) || paths["gtq"].Has(giver)))
			dm_BeesmasHandIn(quest, giver)
		else
			dm_setStatus("Warning", "Quest finished: " quest.title "`nThe macro doesn't know the way to its giver, please hand it in")
		if dm_NightInterrupt()
			return
	}
	if dm_QuestMachine()
	{
		RotateQuest := "Beesmas"
		if (dm_NightInterrupt() || dm_MondoInterrupt())
			return
	}
	wanted := Map()
	for quest in dm_LogActive()
		for step in quest.steps
			if (!step.done && (plan := dm_BeesmasStep(step.text)).do = "bug" && BugRun.Ready(plan.what))
				wanted[plan.what] := 1, moved.Push(quest)
	if wanted.Count
	{
		before := Map()
		for bug in wanted
			before[bug] := Quest%bug%, Quest%bug% := 1
		dm_Bugrun()
		for bug, value in before
			Quest%bug% := value
		dm_LogRenew(moved)
	}
	if (dm_NightInterrupt() || dm_MondoInterrupt())
		return
	RotateQuest := "Beesmas"
	dm_BeesmasQuestProg()
}
dm_BeesmasHandIn(quest, giver)
{
	global BeesmasScanned
	dm_VisitGiver(giver)
	BeesmasScanned := 0, dm_BeesmasQuestProg()
	for known in BeesmasQuests
		if (known.letters = quest.letters && dm_BeesmasReady(known))
			return dm_setStatus("Warning", "Quest couldn't be handed in: " quest.title)
	dm_setStatus("Completed", (quest.beesmas ? "Beesmas quest: " : "Quest: ") quest.title)
	dm_CountQuest()
	dm_BeesmasNote("completed: " quest.title)
	if (quest.beesmas && (machine := dm_BeesmasMachine(quest.letters)))
		dm_BeesmasTest(machine)
}
dm_BeesmasTest(machine)
{
	global
	local name := machine[1], label := machine[2], use := machine[3], works, before
	EnableBeesmasTime := nowUnix() + 30*86400
	IniWrite EnableBeesmasTime, "settings\dm_config.ini", "Settings", "EnableBeesmasTime"
	if !beesmasActive
		dm_EnableBeesmas(1)
	before := %name%Check, %name%Check := 1, Last%name% := 0, LastCollected := ""
	Desk.Show(name "Check")
	dm_setStatus("Testing", label)
	if (name = "Wreath")
		dm_Reset()
	use()
	works := InStr(LastCollected, label) ? 1 : 0
	if (works || before)
		IniWrite 1, "settings\dm_config.ini", "Collect", name "Check"
	else
	{
		%name%Check := 0
		Desk.Show(name "Check")
	}
	dm_setStatus(works ? "Tested" : "Warning", label (works ? " works, and is used from now on" : " couldn't be used after its quest"))
	dm_BeesmasNote(label (works ? " works" : " couldn't be used"))
	return works
}
dm_BeesmasNote(text)
{
	dm_AppendFile("settings\diagnostics\quests\beesmas.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") "  " text "`n")
}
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
	g.Show(), SendMessage(0xB1, 0, 0, c)
}
