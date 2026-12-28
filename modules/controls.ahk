/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; TIMER FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
getout(*){
	global
	dm_saveGUIPos()
	dm_endWalk()
	DetectHiddenWindows 1
	try IniWrite !!WinExist("PlanterTimersDiablo.ahk ahk_class AutoHotkey"), "settings\dm_config.ini", "Planters", "TimersOpen"
	CloseScripts()
	UiGui.Windows.Clear()
	; GDI+ stays on: pictures that are kept, as in dm_fieldBoostCheck, are only released after this, and that crashes without it. Windows cleans up
}

Background(){
	dm_KeepRunning() ; first, so that an error in the rest can't keep it from running
	;auto field boost
	if (AFBrollingDice && state!="Disconnected")
		dm_fieldBoostDice()
	;use/check hotbar boosts
	if PFieldBoosted {
		dm_hotbar(1)
	} else {
		dm_hotbar()
	}
	;bug death check
	if(state="Gathering" || state="Searching" || (dm_NightInterrupt() && state="Attacking"))
		dm_bugDeathCheck()
	;stats
	dm_setStats()
}

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; HOTKEYS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;START MACRO
/**
 * Force start: errors/info are suppressed.
 * RC start: errors/info are sent to status instead of msgboxes.
 */
start(*){
	guard := dm_LoopGuard() ; keep_running.ahk: starts the macro again when an error ends this
	dm_StartMacro()
	guard.done := 1
}
dm_StartMacro()
{
	global
	if (other := dm_OtherMacroRunning()) {
		if (RemoteStart || ForceStart)
			dm_setStatus("Error", other " is running. Close it before starting Mk.39 Macro.")
		else
			MsgBox other " is running too. Both would control the same game.`n`nClose it, then start again.", "Mk.39 Macro", 0x40030 " T60"
		return
	}
	UnlockStartButton() => (MainGui["StartButton"].Enabled := 1, Hotkey(StartHotkey, "On"), dm_LockTabs(0), dm_setStatus("Error", "Incorrect Roblox Configuration"))

	SetKeyDelay 100+KeyDelay
	dm_LockTabs()
	MainGui["StartButton"].Enabled := 0
	Hotkey StartHotkey, "Off"
	dm_setStatus("Begin", "Macro")

	;//todo: make startup errors an array
	
	priorityList := [] ; the one from the start of the program may be older than a change made since
	for i in StrSplit(priorityListNumeric)
		priorityList.push(defaultPriorityList[i])
	
	if !ForceStart {
		robloxtype := dm_DetectRobloxType()
		if RemoteStart && (robloxtype = RobloxTypes.UWP || robloxtype = RobloxTypes.NotFound) {
			dm_setStatus("Error","Unable to start macro. Invalid Roblox installation detected. Please install Roblox from https://www.roblox.com/download")
			return UnlockStartButton()
		} else {
			if robloxtype = RobloxTypes.UWP {
				MsgBox "UWP Roblox installation is detected, Mk.39 Macro currently does not support it.`nPlease install Roblox from https://www.roblox.com/download", "UWP Roblox Detected", 0x40010 " T60"
				return UnlockStartButton()
			}
			if robloxtype = RobloxTypes.NotFound {
				MsgBox "Unable to detect a Roblox installation.`nPlease install Roblox from https://www.roblox.com/download", "Roblox Not Found", 0x40010 " T60"
				return UnlockStartButton()
			}
		}

		dm_CheckRobloxSettings(!RemoteStart)

		if !RemoteStart && !ForceStart && !FixRobloxSettings {
			if dm_MsgBoxIncorrectRobloxSettings()
				(MainGui["StartButton"].Enabled := 1, Hotkey(StartHotkey, "On"), dm_LockTabs(0))
		}

		;Touchscreen WARNING @ start
		if ((DllCall("GetSystemMetrics", "int", 94)) & 0x40 && DllCall("GetSystemMetrics", "int", 95) >= 2) {
			if RemoteStart {
				dm_setStatus("Error", "Touchscreen enabled, please disable it for the macro to function correctly.")
			} else {
				MsgBox "
				(
				It seems like you have Touchscreen enabled. This means the macro will NOT reset your character properly!

				To fix this:
				Press Win+S and type in 'Device Manager' -> Right-click 'HID-compliant touch screen' -> Under 'Human Interface Devices', select 'Disable Device' -> Restart your PC.
				)", "WARNING!!", 0x1030 " T60"
			}
		}

		
		;Auto Field Boost WARNING @ start
		;dm_SetStatus("Debug", "AFB" AutoFieldBoostActive " RC" RemoteStart " Force" ForceStart) 
		if AutoFieldBoostActive {
			local futureDice  := (AFBDiceEnable ? (AFBDiceLimitEnable ? (AFBDiceLimit-AFBdiceUsed) : 'All') : 'None')
			local futureGlitter  := (AFBGlitterEnable ? (AFBGlitterLimitEnable ? (AFBGlitterLimit-AFBglitterUsed) : 'All') : 'None')
			if !RemoteStart {
				MsgBox
				(
				"Automatic Field Boost is ACTIVATED.
				------------------------------------------------------------------------------------
				If you continue the following quantity of items can be used:
				Dice: " futureDice "
				Glitter: " futureGlitter "
	
				HIGHLY RECOMMENDED:
				Disable any non-essential tasks such as quests, bug runs, stingers, etc. Any time away from your gathering field can result in the loss of your field boost."
				), "WARNING!!", 257 " T30"
			} else {
				dm_setstatus("Warning","Automatic Field Boost is ACTIVATED.`nIf you continue the following quantity of items can be used`nDice: " futureGlitter "`nGlitter: " futureGlitter)
			}
		}
		;Field drift compensation warning
		;if gathering in a field with FDC on and without supreme set in settings, warn user
		if (FDCWarn = 1 && SprinklerType != "Supreme") {
			local Driftablefields := []
			Loop 3 {
				if (FieldName%A_Index% != "None" && FieldName%A_Index% && FieldDriftCheck%A_Index%)
					Driftablefields.Push(A_Index)
			}
			if (Driftablefields.Length > 0){
				; humanize text
				local formattedfields := "field" (Driftablefields.Length > 1 ? "s" : "") " "
				local index, field
				for index, field in Driftablefields {
					formattedfields .= field " (" FieldName%field% ")" ((index < Driftablefields.Length) ? (index = Driftablefields.Length-1 ? ", and " : ", ") : "")
				}

				if !RemoteStart {
					MsgBox
					(
					"You have Field Drift Compensation enabled for gathering " formattedfields ". However, you do not have supreme saturator as your sprinkler type set in settings.
					Please note that Field Drift Compensation requires you to own the Supreme saturator, as it searches for the blue pixel."
					), "Field Drift Compensation", 0x1040 " T30"
					if (MsgBox("Would you like to disable this warning for the future?", "Field Drift Compensation", 0x1124 " T30") = "Yes")
						IniWrite (FDCWarn := 0), "settings\dm_config.ini", "Settings", "FDCWarn"
				} else
					dm_setStatus("Warning","`nField Drift Compensation is enabled for gathering " formattedfields " without supreme saturator. This means that you may run out of the fields easily in these fields.")
			}
		}
		;Sticker Warning
		if ((StickerStackCheck = 1) && InStr(StickerStackItem, "Sticker")) { ;Warns user about stickers
			if !RemoteStart
				Msgbox(
				(
					"You have enabled the Sticker option for Sticker Stack!
					Consider trading all of your valuable stickers to alternative account, to ensure that you do not lose any valuable stickers."
					(((StickerStackHive + StickerStackCub + StickerStackVoucher > 0) ?
						(
						"`n`nEXTRA WARNING!!
						You have enabled the donation of:" ((StickerStackHive = 1) ? "`n- Hive Skins" : "") ((StickerStackCub = 1) ? "`n- Cub Skins" : "") ((StickerStackVoucher = 1) ? "`n- Vouchers" : "") "
						Make sure this is correct because the macro WILL use them!"
						))
					: "")
				), "Sticker Stack", 0x1040 " T30")
			else
				dm_setStatus("Warning",
					(StickerStackHive + StickerStackCub > 0) ? ("`nSticker Stack is enabled. Unwanted stickers may be donated.`nYou have also enabled **VALUABLE STICKERS:**"
					(StickerStackHive ? "`n- **__Hive Skins__**" : "") 
					(StickerStackCub ? "`n- **__Cub Skins__**" : "") 
					(StickerStackVoucher ? "`n- **__Vouchers__**" : ""))
				: "")
		}
		;Guid star Warning
		if AnnounceGuidingStar
			if !RemoteStart
				dm_AnnounceGuidWarn(MainGui["AnnounceGuidingStar"])
			else 
				dm_setStatus("Warning","`nAnnounce Guiding Star is enabled. Make sure you are in a private server.")
	}
	ActivateRoblox()
	disconnectCheck()
	dm_setShiftLock(0)
	offsetY := GetYOffset((hRoblox := GetRobloxHWND()), &offsetfail)

	;addition warnings after roblox window is confirmed
	if !ForceStart {
		;check UIPI
		try PostMessage 0x100, 0x7, 0, , "ahk_id " hRoblox
		catch {
			if !RemoteStart 
				MsgBox "
				(
				Your Roblox window is run as admin, but the macro is not!
				This means the macro will be unable to send any inputs to Roblox.
				You must either reinstall Roblox without administrative rights, or run Mk.39 Macro as admin!

				NOTE: It is recommended to stop the macro now, as this issue also causes hotkeys to not work while Roblox is active."
				)", "WARNING!!", 0x1030 " T60"
			else
				dm_setStatus("Error","`nRoblox is run as admin, but the macro is not. The macro cannot work in this state.")
		}
		try PostMessage 0x101, 0x7, 0xC0000000, , "ahk_id " hRoblox
		if (offsetfail = 1)
			if !RemoteStart 
				MsgBox "
				(
				Unable to detect in-game GUI offset!
				This means the macro will NOT work correctly!

				There are a few reasons why this can happen, including:
				- Incorrect graphics settings
				- Your 'Experience Language' is not set to English
				- Something is covering the top of your Roblox window

				Use Misc > Check Game Detection to save a report of what the macro sees.
				)", "WARNING!!", 0x1030 " T60"
			else 
				dm_setStatus("Error","`nUnable to detect in-game GUI offset! Please check that all of your settings are correct.")
	}
	dm_OpenMenu()
	MouseMove windowX+350, windowY+offsetY+100
	DetectHiddenWindows 1
	dm_closePriorityList()
	MacroState:=2
	if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
		try PostMessage 0x5552, 23, MacroState
	if WinExist("HeartbeatDiablo.ahk ahk_class AutoHotkey")
		try PostMessage 0x5552, 23, MacroState
	if WinExist("backgroundDiablo.ahk ahk_class AutoHotkey")
		try PostMessage 0x5552, 23, MacroState
	DetectHiddenWindows 0
	;set stats
	MacroStartTime:=nowUnix()
	global PausedRuntime:=0
	dm_ResetSessionStats()
	global CurrentField
	global RecentFBoost:="None"
	global QuestGatherField:="None"
	global BugDeathCheckLockout:=0
	global AFBrollingDice:=0
	global AFBuseGlitter:=0
	global AFBuseBooster:=0
	global QuestLadybugs:=0
	global QuestRhinoBeetles:=0
	global QuestSpider:=0
	global QuestMantis:=0
	global QuestScorpions:=0
	global QuestWerewolf:=0
	global BuckoRhinoBeetles:=0
	global BuckoMantis:=0
	global RileyLadybugs:=0
	global RileyScorpions:=0
	global RileyAll:=0
	global GatherFieldBoosted:=0
	global GatherFieldBoostedStart:=nowUnix()-3600
	global ConvertGatherFlag:=0
	CurrentField := MainGui["CurrentField"].Text
	;set ActiveHotkeys[]
	global ActiveHotkeys:=[]
	;set hotbar values for actions handled by dm_hotbar()
	whileNames:=["Always", "Attacking", "Gathering", "At Hive", "GatherStart"]
	for key, val in whileNames {
		loop 6 {
			slot:=A_Index+1
			if(HotbarWhile%slot%=val) {
				;calculate seconds
				HBSecs:=HotbarTime%slot%
				;set array values
				last:=LastHotkey%slot%
				ActiveHotkeys.push([val, slot, HBSecs, last])
			}
		}
	}
	;special hotbar cases
	;MicroConverterKey
	global MicroConverterKey
	MicroConverterKey:="None"
	loop 6 {
		slot:=A_Index+1
		if(HotbarWhile%slot%="Microconverter") {
			MicroConverterKey:="sc00" slot+1
			break
		}
	}
	;WhirligigKey
	global WhirligigKey
	WhirligigKey:="None"
	loop 6 {
		slot:=A_Index+1
		if(HotbarWhile%slot%="Whirligig") {
			WhirligigKey:="sc00" slot+1
			break
		}
	}
	;EnzymesKey
	global EnzymesKey
	EnzymesKey:="None"
	loop 6 {
		slot:=A_Index+1
		if(HotbarWhile%slot%="Enzymes") {
			EnzymesKey:="sc00" slot+1
			break
		}
	}
	;GlitterKey
	global GlitterKey
	GlitterKey:="None"
	loop 6 {
		slot:=A_Index+1
		if(HotbarWhile%slot%="Glitter") {
			GlitterKey:="sc00" slot+1
			break
		}
	}
	;Snowflake
	loop 6 {
		slot:=A_Index+1
		if(HotbarWhile%slot%="Snowflake") {
			ActiveHotkeys.push(["Snowflake", slot, HotbarTime%slot%, LastHotkey%slot%])
			break
		}
	}
	;start ancillary macros
	try dm_RunBackground()
	;(re)start stat monitor
	global SessionTotalHoney, HoneyAverage
	if dm_ReportWanted()
		try dm_RunReport()
	;start main loop
	dm_setStatus("Begin", "Main Loop")
	dm_Start()
}
;STOP MACRO
stop(*){
	global
	try {
		Hotkey StopHotkey, "Off"
		Hotkey PauseHotkey, "Off"
		Hotkey StartHotkey, "Off"
	}
	dm_endWalk()
	dm_SendInput "{" FwdKey " up}{" BackKey " up}{" LeftKey " up}{" RightKey " up}{" SC_Space " up}"
	Click "Up"
	if(MacroState) {
		TotalRuntime:=TotalRuntime+(nowUnix()-MacroStartTime)
		SessionRuntime:=SessionRuntime+(nowUnix()-MacroStartTime)
		if(!GatherStartTime)
			GatherStartTime:=nowUnix()
		TotalGatherTime:=TotalGatherTime+(nowUnix()-GatherStartTime)
		SessionGatherTime:=SessionGatherTime+(nowUnix()-GatherStartTime)
		if(!ConvertStartTime)
			ConvertStartTime:=nowUnix()
		TotalConvertTime:=TotalConvertTime+(nowUnix()-ConvertStartTime)
		SessionConvertTime:=SessionConvertTime+(nowUnix()-ConvertStartTime)
	}
	IniWrite TotalRuntime, "settings\dm_config.ini", "Status", "TotalRuntime"
	IniWrite SessionRuntime, "settings\dm_config.ini", "Status", "SessionRuntime"
	IniWrite TotalGatherTime, "settings\dm_config.ini", "Status", "TotalGatherTime"
	IniWrite SessionGatherTime, "settings\dm_config.ini", "Status", "SessionGatherTime"
	IniWrite TotalConvertTime, "settings\dm_config.ini", "Status", "TotalConvertTime"
	IniWrite SessionConvertTime, "settings\dm_config.ini", "Status", "SessionConvertTime"
	dm_setStatus("End", "Macro")
	DetectHiddenWindows 1
	MacroState:=0
	Reload
	Sleep 10000
}
;PAUSE MACRO
dm_Pause(*){
	global
	if(state="startup")
		return
	if(A_IsPaused) {
		dm_LockTabs()
		ActivateRoblox()
		DetectHiddenWindows 1
		if WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
			Send "{F16}"
		else
		{
			if(FwdKeyState)
				dm_SendInput "{" FwdKey " down}"
			if(BackKeyState)
				dm_SendInput "{" BackKey " down}"
			if(LeftKeyState)
				dm_SendInput "{" LeftKey " down}"
			if(RightKeyState)
				dm_SendInput "{" RightKey " down}"
			if(SpaceKeyState)
				dm_SendInput "{" SC_Space " down}"
		}
		dm_closePriorityList()
		MacroState:=2
		if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
			try PostMessage 0x5552, 23, MacroState
		if WinExist("HeartbeatDiablo.ahk ahk_class AutoHotkey")
			try PostMessage 0x5552, 23, MacroState
		if WinExist("backgroundDiablo.ahk ahk_class AutoHotkey")
			try PostMessage 0x5552, 23, MacroState
		youDied:=0
		;manage runtimes
		MacroStartTime:=nowUnix()
		GatherStartTime:=nowUnix()
		DetectHiddenWindows 0
		dm_setStatus(PauseState, PauseObjective)
	} else {
		if (ShowOnPause = 1)
			WinActivate "ahk_id " MainGui.Hwnd
		DetectHiddenWindows 1
		if WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
			Send "{F16}"
		else
		{
			FwdKeyState:=GetKeyState(FwdKey), BackKeyState:=GetKeyState(BackKey), LeftKeyState:=GetKeyState(LeftKey), RightKeyState:=GetKeyState(RightKey), SpaceKeyState:=GetKeyState(SC_Space)
			dm_SendInput "{" FwdKey " up}{" BackKey " up}{" LeftKey " up}{" RightKey " up}{" SC_Space " up}"
			Click "Up"
		}
		MacroState:=1
		if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
			try PostMessage 0x5552, 23, MacroState
		if WinExist("HeartbeatDiablo.ahk ahk_class AutoHotkey")
			try PostMessage 0x5552, 23, MacroState
		if WinExist("backgroundDiablo.ahk ahk_class AutoHotkey")
			try PostMessage 0x5552, 23, MacroState
		PauseState:=state
		PauseObjective:=objective
		;manage runtimes
		TotalRuntime:=TotalRuntime+(nowUnix()-MacroStartTime)
		PausedRuntime:=PausedRuntime+(nowUnix()-MacroStartTime)
		SessionRuntime:=SessionRuntime+(nowUnix()-MacroStartTime)
		if(GatherStartTime) {
			TotalGatherTime:=TotalGatherTime+(nowUnix()-GatherStartTime)
			SessionGatherTime:=SessionGatherTime+(nowUnix()-GatherStartTime)
		}
		IniWrite TotalRuntime, "settings\dm_config.ini", "Status", "TotalRuntime"
		DetectHiddenWindows 0
		dm_setStatus("Paused", "Press " PauseHotkey " to Continue")
		dm_LockTabs(0)
	}
	Pause -1
}
;AUTOCLICKER
autoclicker(*){
	global ClickDuration, ClickDelay
	static toggle:=0
	toggle := !toggle

	for var, default in Map("ClickDuration", 50, "ClickDelay", 10)
		if !IsNumber(%var%)
			%var% := default

	while ((ClickMode || (A_Index <= ClickCount)) && toggle) {
		SendInput "{click down}"
		sleep ClickDuration
		SendInput "{click up}"
		sleep ClickDelay
	}
	toggle := 0
}
;TIMERS
timers(*) => ba_showPlanterTimers()

dm_WM_COPYDATA(wParam, lParam, *){
	Critical
	global LastGuid, PMondoGuid, MondoAction, MondoBuffCheck, currentWalk, FwdKey, BackKey, LeftKey, RightKey, SC_Space
	StringAddress := NumGet(lParam + 2*A_PtrSize, "Ptr")  ; Retrieves the CopyDataStruct's lpData member.
	StringText := StrGet(StringAddress)  ; Copy the string out of the structure.
	if (wParam = 39) ; the name of a setting that another script wrote into the settings file (lib\LiveSettings.ahk)
		return dm_TakeSetting(StringText)
	if(wParam=1){ ;guiding star detected
		dm_setStatus("Detected", "Guiding Star in " . StringText)
		;pause
		DetectHiddenWindows 1
		if WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
			Send "{F16}"
		else
		{
			FwdKeyState:=GetKeyState(FwdKey)
			BackKeyState:=GetKeyState(BackKey)
			LeftKeyState:=GetKeyState(LeftKey)
			RightKeyState:=GetKeyState(RightKey)
			SpaceKeyState:=GetKeyState(SC_Space)
			PauseState:=state
			PauseObjective:=objective
			dm_SendInput "{" FwdKey " up}{" BackKey " up}{" LeftKey " up}{" RightKey " up}{" SC_Space " up}"
			click "up"
		}
		;Announce Guiding Star
		;calculate mins
		GSMins:=SubStr("0" Mod(A_Min+10, 60), -2)
		Sleep 200
		Send "{Text}/<<Guiding Star>> in " StringText " until __:" GSMins "`n"
		sleep 250
		;set LastGuid
		LastGuid:=nowUnix()
		IniWrite LastGuid, "settings\dm_config.ini", "Boost", "LastGuid"
		if(PMondoGuid && MondoBuffCheck && MondoAction="Guid") {
			dm_mondo()
			DetectHiddenWindows 0
			return 0
		} else {
			if WinExist("ahk_class AutoHotkey ahk_pid " currentWalk.pid)
				Send "{F16}"
			else
			{
				if(FwdKeyState)
					dm_SendInput "{" FwdKey " down}"
				if(BackKeyState)
					dm_SendInput "{" BackKey " down}"
				if(LeftKeyState)
					dm_SendInput "{" LeftKey " down}"
				if(RightKeyState)
					dm_SendInput "{" RightKey " down}"
				if(SpaceKeyState)
					dm_SendInput "{" SC_Space " down}"
			}
		}
		DetectHiddenWindows 0
	}
	else {
		InStr(StringText, ": ") ? dm_setStatus(SubStr(StringText, 1, InStr(StringText, ": ")-1), SubStr(StringText, InStr(StringText, ": ")+2)) : dm_setStatus(StringText)
	}
	return 0
}
dm_ForceLabel(wParam, *){
	Critical
	switch wParam
	{
		case 1:
		if (MainGui["StartButton"].Enabled = 1){
			global RemoteStart := 1
			SetTimer start, -500
		}

		case 2:
		dm_pause()

		case 3:
		stop()
	}
	return 0
}
; answers a command from Discord (bot_commands.ahk) in settings\bot_reply.txt: 1 = status, 2 = queue, 3 = quests, 4 = quest priority, 5 = the quests of an NPC. 9 = news about the bot's setup
dm_BotAsk(wParam, *){
	global
	local text := "", item, giver, list, file, seconds
	Critical
	if (wParam = 9)
	{
		try dm_setStatus("Detected", FileRead("settings\bot_state.txt", "UTF-8"))
		return 0
	}
	try switch wParam
	{
		case 1:
		text := "**" (MacroState = 2 ? "Running" : MacroState = 1 ? "Paused" : "Stopped") "**"
		if MacroState
		{
			seconds := SessionRuntime + (MacroState = 2 ? nowUnix()-MacroStartTime : 0)
			text .= " for " seconds//3600 " h " Mod(seconds, 3600)//60 " min`nNow: " (MacroState = 1 ? PauseState ": " PauseObjective : state ": " objective)
				. "`nBag: " BackpackPercentFiltered "%"
				. "`nHoney this session: " IniRead("settings\dm_config.ini", "Status", "SessionTotalHoney", 0) " (" IniRead("settings\dm_config.ini", "Status", "HoneyAverage", 0) " an hour)"
				. "`nQuests " SessionQuestsComplete ", planters " SessionPlantersCollected ", bugs " SessionBugKills ", bosses " SessionBossKills ", Vicious Bees " SessionViciousKills ", disconnects " SessionDisconnects
			if (MacroState = 2)
				text .= "`n`n**Next**`n" Queue(3)
		}

		case 2:
		text := (MacroState = 2) ? "**Next tasks**`n" Queue(8) : "The macro isn't running, so there is no queue."

		case 3:
		for giver in ["Beesmas", "Polar", "Honey", "Black", "Brown", "Bucko", "Riley"]
			if %giver%QuestCheck
				text .= "**" giver "**`n" (%giver%QuestProgress = "Unknown" ? "Not read yet" : StrReplace(%giver%QuestProgress, "|", "`n")) "`n`n"
		if (text = "")
			text := "No quests are switched on."

		case 4:
		text := dm_QuestPriorityAsk(FileExist("settings\bot_ask.txt") ? FileRead("settings\bot_ask.txt", "UTF-8") : "")

		case 5:
		text := dm_QuestAsk(FileRead("settings\bot_ask.txt", "UTF-8"))
	}
	catch as e
		text := "The macro couldn't answer: " e.Message
	try file := FileOpen("settings\bot_reply.txt", "w", "UTF-8"), file.Write(text), file.Close()
	return 1

	Queue(count)
	{
		list := ""
		try for item in dm_Queue(count)
			list .= FormatTime(DateAdd(A_Now, item[2]-nowUnix(), "S"), "HH:mm") "  " item[1] "`n"
		return list = "" ? "Not known yet" : list
	}
}
dm_ForceReconnect(wParam, *){
	Critical
	global ReconnectDelay := wParam
	dm_endWalk()
	CloseRoblox()
	return 0
}
dm_sendHeartbeat(*){
	Critical
	PostSubmacroMessage("Heartbeat", 0x5556, 1)
	return 0
}
dm_backgroundEvent(wParam, lParam, *){
	Critical
	global youDied, BackpackPercent, BackpackPercentFiltered, FieldGuidDetected, HasPopStar, PopStarActive, CheckNight
	static arr:=["youDied", 0, 0, "BackpackPercent", "BackpackPercentFiltered", "FieldGuidDetected", "HasPopStar", "PopStarActive"]
	var := arr[wParam], %var% := lParam
	return 0
}
dm_setGlobalStr(wParam, lParam, *)
{
	global
	Critical
	; enumeration
	#Include "%A_ScriptDir%\..\lib\enum\EnumStr.ahk"
	static sections := ["Boost","Collect","Gather","Planters","Quests","Settings","Status","Blender","Shrine","Trips"]

	local var := arr[wParam], section := sections[lParam]
	try %var% := IniRead("settings\dm_config.ini", section, var)
	dm_UpdateGUIVar(var)
	return 0
}
dm_setGlobalInt(wParam, lParam, *)
{
	global
	Critical
	; enumeration
	#Include "%A_ScriptDir%\..\lib\enum\EnumInt.ahk"

	local var := arr[wParam]
	try %var% := lParam
	dm_UpdateGUIVar(var)
	return 0
}
dm_UpdateGUIVar(var)
{
	global
	local k, z, num

	try
		MainGui[var]
	catch
		k := ""
	else
		k := var

	switch k, 0
	{
		case "FieldPatternSize1", "FieldPatternSize2", "FieldPatternSize3":
		MainGui[k].Text := %k%
		MainGui[k "UpDown"].Value := FieldPatternSizeArr[%k%]

		case "FieldUntilPack1", "FieldUntilPack2", "FieldUntilPack3", "FieldBoosterMins":
		MainGui[k].Text := %k%
		MainGui[k "UpDown"].Value := %k%//5

		case "FieldName1":
		MainGui[k].Text := %k%
		dm_FieldSelect1(1)

		case "FieldName2":
		MainGui[k].Text := %k%
		dm_FieldSelect2(1)

		case "FieldName3":
		MainGui[k].Text := %k%
		dm_FieldSelect3(1)

		case "FieldPattern1", "FieldPattern2", "FieldPattern3":
		MainGui[k].Text := %k%

		case "FieldBooster1", "FieldBooster2", "FieldBooster3":
		MainGui[k].Text := %k%
		dm_FieldBooster()

		case "HotbarWhile2", "HotbarWhile3", "HotbarWhile4", "HotbarWhile5", "HotbarWhile6", "HotbarWhile7":
		MainGui[k].Text := %k%
		dm_HotbarWhile()

		case "KingBeetleAmuletMode", "ShellAmuletMode":
		MainGui[k].Value := %k%
		dm_saveAmulet(MainGui[k])

		case "HotbarTime2", "HotbarTime3", "HotbarTime4", "HotbarTime5", "HotbarTime6", "HotbarTime7":
		MainGui[k].Value := %k%
		dm_HotbarWhile()

		Case "SnailTime":
		MainGui["SnailTimeUpDown"].Value := (SnailTime = "Kill") ? 4 : SnailTime//5
		dm_SnailTime()

		Case "ChickTime":
		MainGui["ChickTimeUpDown"].Value := (ChickTime = "Kill") ? 4 : ChickTime//5
		dm_ChickTime()

		case "InputSnailHealth":
		MainGui["SnailHealthEdit"].Value := Round(30000000*InputSnailHealth/100)
		MainGui["SnailHealthText"].SetFont("c" Format("0x{1:02x}{2:02x}{3:02x}", Round(Min(3*(100-InputSnailHealth), 150)), Round(Min(3*InputSnailHealth, 150)), 0)), MainGui["SnailHealthText"].Redraw()
		MainGui["SnailHealthText"].Text := InputSnailHealth "%"

		case "InputChickHealth":
		MainGui["ChickHealthText"].SetFont("c" Format("0x{1:02x}{2:02x}{3:02x}", Round(Min(3*(100-InputChickHealth), 150)), Round(Min(3*InputChickHealth, 150)), 0)), MainGui["ChickHealthText"].Redraw()
		MainGui["ChickHealthText"].Text := InputChickHealth "%"

		case "MondoAction":
		MainGui[k].Text := %k%
		dm_MondoAction()

		case "":
		k := var
		switch k, 0
		{
			case "BlenderItem1", "BlenderItem2", "BlenderItem3":
			MainGui[k "Picture"].Value := hBitmapsSB[%k%] ? ("HBITMAP:*" hBitmapsSB[%k%]) : ""
			z := SubStr(k, -1)
			MainGui["BlenderAdd" z].Text := (BlenderItem%z% = "None") ? "Add" : "Clear"

			case "BlenderIndex1", "BlenderIndex2", "BlenderIndex3":
			Num := SubStr(k, -1)
			local BlenderData1, BlenderData2, BlenderData3
			BlenderData%Num% := MainGui["BlenderData" Num].Text
			MainGui["BlenderData" Num].Text := StrReplace(BlenderData%Num%, SubStr(BlenderData%Num%, InStr(BlenderData%Num%, " ") + 1), "[" ((%k% = "Infinite") ? "∞" : %k%) "]")

			case "BlenderAmount1", "BlenderAmount2", "BlenderAmount3":
			Num := SubStr(k, -1)
			local BlenderData1, BlenderData2, BlenderData3
			BlenderData%Num% := MainGui["BlenderData" Num].Text
			MainGui["BlenderData" Num].Text := StrReplace(BlenderData%Num%, SubStr(BlenderData%Num%, 1, InStr(BlenderData%Num%, " ") - 1), "(" %k% ")")

			case "ShrineItem1", "ShrineItem2":
			MainGui[k "Picture"].Value := hBitmapsSB[%k%] ? ("HBITMAP:*" hBitmapsSB[%k%]) : ""
			z := SubStr(k, -1)
			MainGui["ShrineAdd" z].Text := (ShrineItem%z% = "None") ? "Add" : "Clear"

			case "ShrineIndex1", "ShrineIndex2":
			Num := SubStr(k, -1)
			local ShrineData1, ShrineData2, ShrineData3
			ShrineData%Num% := MainGui["ShrineData" Num].Text
			MainGui["ShrineData" Num].Text := StrReplace(ShrineData%Num%, SubStr(ShrineData%Num%, InStr(ShrineData%Num%, " ") + 1), "[" ((%k% = "Infinite") ? "∞" : %k%) "]")

			case "ShrineAmount1", "ShrineAmount2":
			Num := SubStr(k, -1)
			local ShrineData1, ShrineData2, ShrineData3
			ShrineData%Num% := MainGui["ShrineData" Num].Text
			MainGui["ShrineData" Num].Text := StrReplace(ShrineData%Num%, SubStr(ShrineData%Num%, 1, InStr(ShrineData%Num%, " ") - 1), "(" %k% ")")

			case "StickerStackMode":
			dm_StickerStackMode()
		}

		default:
		switch MainGui[k].Type, 0
		{
			case "DDL", "Text":
			MainGui[k].Text := %k%
			default: ; "CheckBox", "Edit", "UpDown", "Slider"
			MainGui[k].Value := %k%
		}
	}
}
; reads one setting again, because another script changed it in the file
dm_TakeSetting(name) {
	global
	local part, value, found := 0
	if !(name ~= "^\w+$")
		return 0
	loop parse IniRead("settings\dm_config.ini"), "`n", "`r" {
		value := IniRead("settings\dm_config.ini", A_LoopField, name, "`n")
		if (value != "`n") {
			found := 1
			break
		}
	}
	if !found
		return 0
	%name% := IsInteger(value) ? Integer(value) : value
	dm_UpdateGUIVar(name)
	return 1
}
