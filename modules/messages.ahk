class Mailbox {
	static Open() {
		OnMessage(Signals.text, (kind, letter, *) => this.Line(kind, StrGet(NumGet(letter, 2 * A_PtrSize, "Ptr"))))
		OnMessage(Signals.key, (what, *) => this.Key(what), 255)
		OnMessage(Signals.event, (what, value, *) => this.Event(what, value), 255)
		OnMessage(Signals.shiftLock, dm_setShiftLock, 255)
		OnMessage(Signals.alive, (*) => (Signals.Post(Signals.guard, Signals.alive, 1), 0))
		OnMessage(Signals.sample, (wait, *) => this.Rejoin(wait))
		OnMessage(Signals.amulet, dm_AmuletPrompt)
		OnMessage(Signals.item, dm_FindItem)
		OnMessage(0x5560, dm_copyDebugLog)
		OnMessage(Signals.ask, (what, *) => this.Ask(what))
		OnMessage(Signals.setting, (what, value, *) => this.Dark(what, value), 255)
	}
	static Line(kind, text) {
		Critical
		if (kind = Signals.changed)
			return dm_TakeSetting(text)
		if (kind = 1)
			return this.GuidingStar(text)
		at := InStr(text, ": ")
		at ? dm_setStatus(SubStr(text, 1, at - 1), SubStr(text, at + 2)) : dm_setStatus(text)
		return 0
	}
	static Key(what) {
		global RemoteStart
		Critical
		switch what {
			case 1:
				if !MacroState
					RemoteStart := 1, SetTimer(start, -500)
			case 2: dm_Pause()
			case 3: stop()
		}
		return 0
	}
	static Dark(what, value) {
		global CheckNight
		if (what = Signals.settings["night"])
			CheckNight := value
		return 0
	}
	static Event(what, value) {
		global youDied, BackpackPercent, BackpackPercentFiltered, FieldGuidDetected, HasPopStar, PopStarActive
		local event, number, variable
		static names := Map("died", "youDied", "bag", "BackpackPercent", "bag average", "BackpackPercentFiltered", "guiding star", "FieldGuidDetected"
			, "pop star ready", "HasPopStar", "pop star", "PopStarActive")
		Critical
		for event, number in Signals.events
			if (number = what && names.Has(event))
				variable := names[event], %variable% := value
		return 0
	}
	static Rejoin(wait) {
		global ReconnectDelay := wait
		Critical
		dm_endWalk(), CloseRoblox()
		return 0
	}
	static GuidingStar(field) {
		Critical
		dm_setStatus("Detected", "Guiding Star in " field)
		doing := state, about := objective
		HeldKeys.Release()
		Sleep 200
		Send "{Text}/<<Guiding Star>> in " field " until __:" Format("{:02}", Mod(A_Min + 10, 60)) "`n"
		Sleep 250
		dm_KeepSetting("LastGuid", nowUnix())
		if (PMondoGuid && MondoBuffCheck && MondoAction = "Guid")
			dm_Mondo()
		else
			HeldKeys.Again()
		return 0
	}
	static Ask(what) {
		Critical
		if (what = 9) {
			try dm_setStatus("Detected", FileRead("settings\bot_state.txt", "UTF-8"))
			return 0
		}
		asked := () => FileExist("settings\bot_ask.txt") ? FileRead("settings\bot_ask.txt", "UTF-8") : ""
		try switch what {
			case 1: text := this.Status()
			case 2: text := (MacroState = 2) ? "**Next tasks**`n" this.Next(8) : "The macro isn't running, so there is no queue."
			case 3: text := this.Quests()
			case 4: text := dm_QuestPriorityAsk(asked())
			case 5: text := dm_QuestAsk(asked())
		} catch as e
			text := "The macro couldn't answer: " e.Message
		try (file := FileOpen("settings\bot_reply.txt", "w", "UTF-8")).Write(text), file.Close()
		return 1
	}
	static Status() {
		text := "**" ["Stopped", "Paused", "Running"][MacroState + 1] "**"
		if !MacroState
			return text
		ran := SessionRuntime + (MacroState = 2 ? nowUnix() - MacroStartTime : 0)
		text .= " for " ran // 3600 " h " Mod(ran, 3600) // 60 " min`nNow: " (MacroState = 1 ? PauseState ": " PauseObjective : state ": " objective)
		text .= "`nBag: " BackpackPercentFiltered "%`nHoney this session: " IniRead("settings\dm_config.ini", "Status", "SessionTotalHoney", 0)
			. " (" IniRead("settings\dm_config.ini", "Status", "HoneyAverage", 0) " an hour)"
		text .= "`nQuests " SessionQuestsComplete ", planters " SessionPlantersCollected ", bugs " SessionBugKills ", bosses " SessionBossKills ", Vicious Bees " SessionViciousKills ", disconnects " SessionDisconnects
		return text (MacroState = 2 ? "`n`n**Next**`n" this.Next(3) : "")
	}
	static Next(count) {
		list := ""
		try for task in dm_Queue(count)
			list .= FormatTime(DateAdd(A_Now, task[2] - nowUnix(), "S"), "HH:mm") "  " task[1] "`n"
		return list || "Not known yet"
	}
	static Quests() {
		text := ""
		for giver in ["Beesmas", "Polar", "Honey", "Black", "Brown", "Bucko", "Riley"]
			if %giver%QuestCheck
				text .= "**" giver "**`n" (%giver%QuestProgress = "Unknown" ? "Not read yet" : StrReplace(%giver%QuestProgress, "|", "`n")) "`n`n"
		return text || "No quests are switched on."
	}
}
dm_TakeSetting(name) {
	global
	local part, value
	if !(part := Settings.main.PartOf(name))
		return 0
	value := IniRead(Settings.main.path, part, name, "")
	Settings.main.parts[part][name] := %name% := SettingFile.Value(value)
	try Desk.Told(name, %name%)
	try Desk.Show(name)
	return 1
}
dm_KeepSetting(name, value) {
	global
	%name% := value
	Settings.main.Store(name, value)
	try Desk.Show(name)
}
