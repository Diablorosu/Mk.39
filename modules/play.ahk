start(*) {
	if (MacroState = 1)
		return dm_Pause()
	guard := dm_LoopGuard()
	dm_StartMacro()
	guard.done := 1
}
dm_StartMacro() {
	global priorityList, MacroState, MacroStartTime, CurrentField, BugDeathCheckLockout, RecentFBoost, QuestGatherField
	global AFBrollingDice, AFBuseGlitter, AFBuseBooster, GatherFieldBoosted, GatherFieldBoostedStart, ConvertGatherFlag
	global QuestLadybugs, QuestRhinoBeetles, QuestSpider, QuestMantis, QuestScorpions, QuestWerewolf, BuckoRhinoBeetles, BuckoMantis
	global RileyLadybugs, RileyScorpions, RileyAll
	if (other := dm_OtherMacroRunning())
		return StartCheck.Say("Error", other " is running too. Both would control the same game.`n`nClose it, then start again.", !(RemoteStart || ForceStart))
	SetKeyDelay 100 + KeyDelay
	Desk.Playing(1)
	dm_setStatus("Begin", "Macro")
	if Startup.CloseElsewhere()
		dm_setStatus("Startup", "Closed this macro in another Windows session")
	priorityList := []
	for digit in StrSplit(priorityListNumeric)
		priorityList.Push(defaultPriorityList[digit])
	if (!ForceStart && !StartCheck.Before()) {
		Desk.Playing(0), dm_setStatus("Error", "Not started")
		return
	}
	dm_GameFront(), DisconnectCheck(), dm_setShiftLock(0)
	game := dm_Game(), offset := dm_GameTop(game, &unseen)
	if !ForceStart
		StartCheck.Game(game, unseen)
	dm_OpenMenu()
	MouseMove windowX + 350, windowY + offset + 100
	try OrderWindow.Close()
	dm_MacroState(2)
	MacroStartTime := nowUnix()
	dm_ResetSessionStats()
	RecentFBoost := QuestGatherField := "None", GatherFieldBoostedStart := nowUnix() - 3600
	BugDeathCheckLockout := AFBrollingDice := AFBuseGlitter := AFBuseBooster := GatherFieldBoosted := ConvertGatherFlag := 0
	QuestLadybugs := QuestRhinoBeetles := QuestSpider := QuestMantis := QuestScorpions := QuestWerewolf := 0
	BuckoRhinoBeetles := BuckoMantis := RileyLadybugs := RileyScorpions := RileyAll := 0
	CurrentField := FieldName%CurrentFieldNum%
	Hotbar.Load()
	try dm_RunBackground()
	if dm_ReportWanted()
		try dm_RunReport()
	dm_setStatus("Begin", "Main Loop")
	dm_Start()
}
class StartCheck {
	static Say(what, text, here := !RemoteStart, ask := 0) {
		if !here
			return (dm_setStatus(what, text), 1)
		return MsgBox(text, "Mk.39 Macro", (ask ? 0x1 : 0) | 0x41030 " T60 Owner" Desk.main.window.Hwnd) != "Cancel"
	}
	static Before() {
		if !RobloxInstall.Works(kind := RobloxInstall.Kind())
			return (this.Say("Error", (kind = "store") ? "Roblox from the Microsoft Store doesn't work with the macro. Please install the one from https://www.roblox.com/download"
				: "Roblox isn't installed. You can get it from https://www.roblox.com/download"), 0)
		dm_CheckRobloxSettings(!RemoteStart)
		if (DllCall("GetSystemMetrics", "Int", 94) & 0x40 && DllCall("GetSystemMetrics", "Int", 95) >= 2)
			this.Say("Warning", "This computer has a touch screen that is switched on. Roblox then changes its menu, and the macro can't reset the character.`n`nSwitch it off in the Device Manager of Windows: Human Interface Devices, HID-compliant touch screen.")
		if AutoFieldBoostActive {
			left := (on, limited, most, used) => !on ? "none" : limited ? most - used : "all of them"
			if !this.Say("Warning", "Auto Field Boost is on. It may use:`nDice: " left(AFBDiceEnable, AFBDiceLimitEnable, AFBDiceLimit, AFBdiceUsed)
				. "`nGlitter: " left(AFBGlitterEnable, AFBGlitterLimitEnable, AFBGlitterLimit, AFBglitterUsed)
				. "`n`nThe boost is lost while the macro is away from the field, so it is best to switch off quests, bugs and other trips.", , 1)
				return 0
		}
		this.Drift(), this.Stickers()
		if AnnounceGuidingStar
			this.Say("Warning", "A Guiding Star will be told in the chat of the game. Only do that in a private server.")
		return 1
	}
	static Drift() {
		if (!AdvancedGather || FDCWarn != 1 || SprinklerType = "Supreme" || SprinklerType = "Diamond")
			return
		fields := ""
		Loop 3
			if (FieldName%A_Index% != "None" && FieldName%A_Index% && FieldDriftCheck%A_Index%)
				fields .= (fields ? ", " : "") FieldName%A_Index%
		if !fields
			return
		this.Say("Warning", "Stop drifting is on for " fields ", but it needs the Supreme Saturator or the Diamond Drenchers, which it looks for. The character may drift out of the field.")
		if (!RemoteStart && MsgBox("Leave this warning out from now on?", "Mk.39 Macro", 0x41124 " T30") = "Yes")
			dm_KeepSetting("FDCWarn", 0)
	}
	static Stickers() {
		if !(StickerStackCheck = 1 && InStr(StickerStackItem, "Sticker"))
			return
		dear := ""
		for what, shown in Map("Hive", "Hive Skins", "Cub", "Cub Skins", "Voucher", "Vouchers")
			if StickerStack%what%
				dear .= "`n- " shown
		this.Say("Warning", "The Sticker Stack gets your stickers. Trade the ones you want to keep to another account first." (dear ? "`n`nIt may also get these, which are worth a lot:" dear : ""))
	}
	static Game(game, unseen) {
		try PostMessage(0x100, 0x7, 0, , "ahk_id " game), PostMessage(0x101, 0x7, 0xC0000000, , "ahk_id " game)
		catch
			this.Say("Error", "Roblox runs as administrator and the macro doesn't, so Windows keeps the macro's keys away from it.`n`nInstall Roblox again without administrator rights, or start the macro as administrator.")
		if unseen
			this.Say("Error", "The bars at the top of the game can't be seen, so the macro won't work well.`n`nIs something lying over the game? Are its language English and its graphics at the lowest quality? Tools, Check it in the game, saves a report.")
	}
}
dm_MacroState(now) {
	global MacroState := now
	for script in [Signals.messenger, Signals.guard, Signals.watcher]
		Signals.Post(script, Signals.setting, Signals.settings["MacroState"], now)
}
dm_CountTime() {
	global MacroStartTime, GatherStartTime, ConvertStartTime
	now := nowUnix(), passed := now - MacroStartTime
	for what, spent in Map("Runtime", passed, "GatherTime", GatherStartTime ? now - GatherStartTime : 0, "ConvertTime", ConvertStartTime ? now - ConvertStartTime : 0)
		dm_KeepSetting("Total" what, Total%what% + spent), dm_KeepSetting("Session" what, Session%what% + spent)
	MacroStartTime := now, GatherStartTime := GatherStartTime ? now : 0, ConvertStartTime := ConvertStartTime ? now : 0
	return passed
}
class HeldKeys {
	static held := []
	static Names() => [FwdKey, BackKey, LeftKey, RightKey, SC_Space]
	static Walking() {
		DetectHiddenWindows 1
		there := currentWalk.pid && WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
		DetectHiddenWindows 0
		return there
	}
	static Release() {
		this.held := []
		if this.Walking()
			return Send("{F16}")
		for key in this.Names()
			if GetKeyState(key)
				this.held.Push(key)
		this.Up()
	}
	static Up() {
		for key in this.Names()
			dm_SendInput "{" key " up}"
		Click "Up"
	}
	static Again() {
		if this.Walking()
			return Send("{F16}")
		for key in this.held
			dm_SendInput "{" key " down}"
		this.held := []
	}
}
dm_Pause(*) {
	global youDied, PauseState, PauseObjective, MacroStartTime, GatherStartTime
	if (state = "Startup" || !MacroState)
		return
	if (MacroState = 1 && !A_IsPaused)
		return dm_setStatus("Paused", "Close the open question or window of the macro first")
	if A_IsPaused {
		Desk.Playing(1), dm_GameFront()
		HeldKeys.Again()
		try OrderWindow.Close()
		dm_MacroState(2), youDied := 0
		MacroStartTime := nowUnix(), GatherStartTime := GatherStartTime ? nowUnix() : 0
		dm_setStatus(PauseState, PauseObjective)
	} else {
		if (ShowOnPause = 1)
			WinActivate "ahk_id " Desk.main.window.Hwnd
		HeldKeys.Release()
		dm_MacroState(1), PauseState := state, PauseObjective := objective
		dm_CountTime()
		dm_setStatus("Paused", "Press " PauseHotkey " to Continue")
		Desk.Playing(0, 1)
	}
	Pause -1
}
stop(*) {
	for key in [StartHotkey, PauseHotkey, StopHotkey]
		try Hotkey key, "Off"
	dm_endWalk(), HeldKeys.Up()
	if (MacroState = 2)
		dm_CountTime()
	dm_setStatus("End", "Macro")
	dm_MacroState(0)
	Reload
	Sleep 10000
}
Background() {
	dm_KeepRunning()
	if (MacroState = 2) {
		if (AFBrollingDice && state != "Disconnected")
			dm_fieldBoostDice()
		dm_hotbar()
		if (state = "Gathering" || state = "Searching" || (state = "Attacking" && dm_NightInterrupt()))
			dm_bugDeathCheck()
	}
	dm_setStats()
}
dm_Goodbye(*) {
	try Desk.main.KeepPlace()
	try dm_endWalk()
	try dm_KeepSetting("TimersOpen", Signals.Window(Signals.planters) ? 1 : 0)
	dm_CloseScripts()
	UiGui.Windows.Clear()
}
dm_Clicker(*) {
	static on := 0
	if (on := !on) {
		hold := IsNumber(ClickDuration) ? ClickDuration : 50, wait := IsNumber(ClickDelay) ? ClickDelay : 10, done := 0
		while (on && (ClickMode || done < ClickCount)) {
			SendInput "{Click down}"
			Sleep hold
			SendInput "{Click up}"
			Sleep wait
			done++
		}
	}
	on := 0
}
dm_ResetSessionStats() {
	for what in StatusPage.Order
		dm_KeepSetting("Session" what, 0)
}
dm_currentFieldDown() {
	global CurrentField
	next := CurrentFieldNum + 1
	if (next > 3 || FieldName%next% = "None")
		next := 1
	dm_KeepSetting("CurrentFieldNum", next), CurrentField := FieldName%next%
}
