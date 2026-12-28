/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; MAIN LOOP
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
dm_Start(){
	ActivateRoblox()
	global serverStart := nowUnix()
	dm_FeatureTest()
	Loop
	{
		done := 0
		for i in priorityList
		{
			if dm_GroupRests(i) ; it kept failing, see keep_running.ahk
				continue
			dm_FreshStart()
			global QueueGroup := i ; see queue.ahk
			(%"dm_" i%)(), done := 1
		}
		if !done
			Sleep 1000
	}
	dm_planter() => (mp_Planter(),ba_planter())
}

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
#Include "%A_ScriptDir%\..\lib"
#Include "dm_OpenMenu.ahk"
#Include "dm_CloseWindow.ahk"
#Include "dm_InventorySearch.ahk"
;interrupts
dm_MondoInterrupt() => (utc_min := FormatTime(A_NowUTC, "m"), now := nowUnix(),
	((MondoBuffCheck = 1) && ((utc_min<14 && (now-LastMondoBuff)>960 && MondoAction="Kill")
		|| (!dm_GatherBoostInterrupt()
			&& ((utc_min<14 && (now-LastMondoBuff)>960 && MondoAction="Buff")
			|| (utc_min<12 && (now-LastGuid)<60 && PMondoGuid && MondoAction="Guid")
			|| (utc_min<=8 && (now-LastMondoBuff)>960 && PMondoGuid && MondoAction="Tag")))
		)
	)
)
dm_BeesmasInterrupt() {
	global BeesmasGatherInterruptCheck
	now := nowUnix()
	return ((beesmasActive = 1) && (BeesmasGatherInterruptCheck = 1)
		&& (dm_ClaimDue("Stockings")
		|| dm_ClaimDue("Feast")
		|| (MoveMethod != "Walk" && dm_ClaimDue("RBPDelevel")) ; without the cannon it can't get there
		|| dm_ClaimDue("Gingerbread")
		|| dm_ClaimDue("SnowMachine")
		|| dm_ClaimDue("Candles")
		|| dm_ClaimDue("Samovar")
		|| dm_ClaimDue("LidArt")
		|| (MoveMethod != "Walk" && dm_ClaimDue("GummyBeacon"))
		|| dm_ClaimDue("WinterMemoryMatch"))
	)
}
dm_BugrunInterrupt(ahead := 0) { ; ahead: is one back within so many seconds?
	global BugrunInterruptCheck
	now := nowUnix() + ahead
	multiplier := 1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01
	return ((((BugrunInterruptCheck && BugrunLadybugsCheck)
			|| (PolarQuestCheck && PolarQuestGatherInterruptCheck && QuestLadybugs)
			|| (RileyQuestCheck && RileyQuestGatherInterruptCheck && (RileyLadybugs || RileyAll)))
			&& ((now-LastBugrunLadybugs)>floor(330*multiplier)))
		|| (((BugrunInterruptCheck && BugrunRhinoBeetlesCheck)
			|| (PolarQuestCheck && PolarQuestGatherInterruptCheck && QuestRhinoBeetles)
			|| (RileyQuestCheck && RileyQuestGatherInterruptCheck && RileyAll)
			|| (BuckoQuestCheck && BuckoQuestGatherInterruptCheck && BuckoRhinoBeetles))
			&& ((now-LastBugrunRhinoBeetles)>floor(330*multiplier)))
		|| (((BugrunInterruptCheck && BugrunSpiderCheck)
			|| (PolarQuestCheck && PolarQuestGatherInterruptCheck && QuestSpider)
			|| (RileyQuestCheck && RileyQuestGatherInterruptCheck && RileyAll))
			&& ((now-LastBugrunSpider)>floor(1830*multiplier)))
		|| (((BugrunInterruptCheck && BugrunMantisCheck)
			|| (PolarQuestCheck && PolarQuestGatherInterruptCheck && QuestMantis)
			|| (RileyQuestCheck && RileyQuestGatherInterruptCheck && RileyAll)
			|| (BuckoQuestCheck && BuckoQuestGatherInterruptCheck && BuckoMantis))
			&& ((now-LastBugrunMantis)>floor(1230*multiplier)))
		|| (((BugrunInterruptCheck && BugrunScorpionsCheck)
			|| (PolarQuestCheck && PolarQuestGatherInterruptCheck && QuestScorpions)
			|| (RileyQuestCheck && RileyQuestGatherInterruptCheck && (RileyScorpions || RileyAll)))
			&& ((now-LastBugrunScorpions)>floor(1230*multiplier)))
		|| (((BugrunInterruptCheck && BugrunWerewolfCheck)
			|| (PolarQuestCheck && PolarQuestGatherInterruptCheck && QuestWerewolf)
			|| (RileyQuestCheck && RileyQuestGatherInterruptCheck && RileyAll))
			&& ((now-LastBugrunWerewolf)>floor(3630*multiplier))))
}
dm_GatherBoostInterrupt() => (now := nowUnix(), ((now-GatherFieldBoostedStart<900) || (now-LastGlitter<900) || dm_boostBypassCheck()))
dm_MemoryMatchInterrupt() {
	global MemoryMatchInterruptCheck
	now := nowUnix()
	return ((MemoryMatchInterruptCheck = 1)
		&& (dm_ClaimDue("NormalMemoryMatch")
		|| dm_ClaimDue("MegaMemoryMatch")
		|| dm_ClaimDue("ExtremeMemoryMatch")
		|| ((beesmasActive = 1) && dm_ClaimDue("WinterMemoryMatch"))) ; a visit that failed waits too, otherwise this stops every gather and all bugs
	)
}

;stats/status
dm_setStats(){
	global
	local rundelta:=0, gatherdelta:=0, convertdelta:=0, TotalStatsString, SessionStatsString

	if (MacroState=2) {
		rundelta:=(nowUnix()-MacroStartTime)
		if(GatherStartTime > 0)
			gatherdelta:=(nowUnix()-GatherStartTime)
		if(ConvertStartTime > 0)
			convertdelta:=(nowUnix()-ConvertStartTime)
	}

	TotalStatsString :=
	(
		"Runtime: " DurationFromSeconds(TotalRuntime+rundelta) "
		Gather: " DurationFromSeconds(TotalGatherTime+gatherdelta) "
		Convert: " DurationFromSeconds(TotalConvertTime+convertdelta) "
		ViciousKills=" TotalViciousKills "
		BossKills=" TotalBossKills "
		BugKills=" TotalBugKills "
		PlantersCollected=" TotalPlantersCollected "
		QuestsComplete=" TotalQuestsComplete "
		Disconnects=" TotalDisconnects
	)

	SessionStatsString :=
	(
		"Runtime: " DurationFromSeconds(SessionRuntime+rundelta) "
		Gather: " DurationFromSeconds(SessionGatherTime+gatherdelta) "
		Convert: " DurationFromSeconds(SessionConvertTime+convertdelta) "
		ViciousKills=" SessionViciousKills "
		BossKills=" SessionBossKills "
		BugKills=" SessionBugKills "
		PlantersCollected=" SessionPlantersCollected "
		QuestsComplete=" SessionQuestsComplete "
		Disconnects=" SessionDisconnects
	)

	if (MainGui["TotalStats"].Text != TotalStatsString)
		MainGui["TotalStats"].Text := TotalStatsString
	if (MainGui["SessionStats"].Text != SessionStatsString)
		MainGui["SessionStats"].Text := SessionStatsString
}
dm_setStatus(newState:=0, newObjective:=0){
	global state, objective, StatusLogReverse, DebugLogEnabled
	static statuslog:=[], status_number:=0, unsent:=[]

	if ((DebugLogEnabled = 1) && (statuslog.Length = 0) && FileExist("settings\debug_log.txt")) {
		txt := FileOpen("settings\debug_log.txt", "r"), c := f := 0
		while ((c < 15) && !f && (A_Index < 100))
			txt.Seek(- (((p := (A_Index * 128)) > txt.Length) ? (f := txt.Length) : p), 2), log := txt.Read(), StrReplace(log, "`n", , , &c)
		txt.Close()
		Loop Parse SubStr(RTrim(log, "`r`n"), f ? 1 : InStr(log, "`n", , , Max(c - 15, 1)) + 1), "`n", "`r"
			statuslog.Push(SubStr(A_LoopField, 8))
	}

	if (newState = "Collected")
		global LastCollected := newObjective
	if (newState != "Detected") {
		global LastProgress := A_TickCount
		if(newState)
			state:=newState
		if(newObjective)
			objective:=newObjective
	}
	stateString := ((newState ? newState : state) . ": " . (newObjective ? newObjective : objective))

	statuslog.Push("[" A_Hour ":" A_Min ":" A_Sec "] " (InStr(stateString, "`n") ? SubStr(stateString, 1, InStr(stateString, "`n")-1) : stateString))
	statuslog.RemoveAt(1,(statuslog.Length>8) ? statuslog.Length-8 : 0), len:=statuslog.Length
	statuslogtext:=""
	for k,v in statuslog
		i := ((StatusLogReverse) ? len+1-k : k), statuslogtext .= (((A_Index>1) ? "`r`n" : "") statuslog[i])

	try {
		MainGui["state"].Text := stateString
		MainGui["statuslog"].Text := statuslogtext
	}

	SetTimer dm_QueueUpdate, -1000

	; update status
	DetectHiddenWindows 1
	if (newState != "Detected") {
		num := ((state = "Gathering") && !InStr(objective, "Ended")) ? 1 : ((state = "Converting") && !InStr(objective, "Refreshed") && !InStr(objective, "Emptied")) ? 2 : 0
		if (num != status_number) {
			status_number := num
			if WinExist("StatMonitorDiablo.ahk ahk_class AutoHotkey")
				try PostMessage 0x5554, status_number, 60 * A_Min + A_Sec
			if WinExist("backgroundDiablo.ahk ahk_class AutoHotkey")
				try PostMessage 0x5555, status_number, nowUnix()
		}
	}
	; lines for which the log script wasn't there, or only just starting (it answers 1 when it has one), go with the next line
	unsent.Push("[" A_MM "/" A_DD "][" A_Hour ":" A_Min ":" A_Sec "] " stateString)
	if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
		while unsent.Length
		{
			line := unsent.RemoveAt(1)
			try
			{
				if SendMessage(0xC2, 0, StrPtr(line))
					continue
				unsent.InsertAt(1, line)
			}
			break
		}
	if (unsent.Length > 50)
		unsent.RemoveAt(1)
	DetectHiddenWindows 0
}
dm_updateAction(action){
	global CurrentAction, PreviousAction
	if(CurrentAction!=action){
		PreviousAction:=CurrentAction
		CurrentAction:=action
	}
}
dm_PlanterDetection()
{
	static pBMProgressStart, pBMProgressEnd, pBMRemain

	;defines the bitmaps via hex color
	if !(IsSet(pBMProgressStart) && IsSet(pBMProgressEnd) && IsSet(pBMRemain))
	{
		pBMProgressStart := Gdip_CreateBitmap(1,8)
		pGraphics := Gdip_GraphicsFromImage(pBMProgressStart), Gdip_GraphicsClear(pGraphics, 0xff86d570), Gdip_DeleteGraphics(pGraphics)
		pBMProgressEnd := Gdip_CreateBitmap(1,2)
		pGraphics := Gdip_GraphicsFromImage(pBMProgressEnd), Gdip_GraphicsClear(pGraphics, 0xff86d570), Gdip_DeleteGraphics(pGraphics)
		pBMRemain := Gdip_CreateBitmap(1,8)
		pGraphics := Gdip_GraphicsFromImage(pBMRemain), Gdip_GraphicsClear(pGraphics, 0xff567848), Gdip_DeleteGraphics(pGraphics)
	}

	ActivateRoblox(1)
	GetRobloxClientPos()
	pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)

	if ((sPlanterStart := Gdip_ImageSearch(pBMScreen, pBMProgressStart, &PStart, , , , , , , 5)) = 1) {
		x := SubStr(PStart, 1, InStr(PStart, ",")-1), y := SubStr(PStart, InStr(PStart, ",")+1)
		sPlanterEnd := Gdip_ImageSearch(pBMScreen, pBMProgressEnd, &PEnd, x, y, , y+2, , , 8)
		sPBarEnd := Gdip_ImageSearch(pBMScreen, pBMRemain, &PBarEnd, x, y, , y+8, , , 8)
	}

	Gdip_DisposeImage(pBMScreen)

	if !((sPlanterStart = 0) || (sPlanterEnd = 0) || (sPBarEnd = 0))
	{
		cx2 := SubStr(PEnd, 1, InStr(PEnd, ",")-1)+1, dx2 := SubStr(PBarEnd, 1, InStr(PBarEnd, ",")-1)+1
		PlanterBarRemain := Round((dx2-cx2)/(dx2-x)*100, 2)
		PlanterBarProgress := (cx2-x)/(dx2-x)
		return PlanterBarProgress
	}
	else
		return 0
}
dm_PlanterTimeUpdate(FieldName, SetStatus := 1)
{
	global
	local i, field, k, v, r:=0, PlanterGrowTime, PlanterBarProgress, CurrentPlanterBarProgress, NewPlanterBarProgress, VerifiedPlanterBarProgress

	Loop 3
	{
		i := A_Index
		if ((((PlanterMode = 2) && HarvestFullGrown) || ((PlanterMode = 1) && (PlanterHarvestFull%i% = "Full"))) && (PlanterField%i% = FieldName))
		{
			field := StrReplace(FieldName, " ")
			for k,v in %field%Planters
			{
				if (v[1] = PlanterName%i%)
				{
					PlanterGrowTime := v[4]
					break
				}
			}

			dm_SendInput "{" RotUp " 4}"
			Sleep 200

			; get prior PlanterBarProgress bounds for comparison
			CurrentPlanterBarProgress := 1 - ((PlanterHarvestTime%i% - nowUnix()) / 3600 / PlanterGrowTime)  ; PlanterBarProgress0

			Loop 20
			{
				if (((PlanterBarProgress := dm_PlanterDetection()) > 0) && PlanterBarProgress <= 1)
				{
					; if new estimate within +/-10%, update
					if (Abs(PlanterBarProgress - CurrentPlanterBarProgress) <= 0.10)
					{
						PlanterHarvestTime%i% := nowUnix() + Round((1 - PlanterBarProgress) * PlanterGrowTime * 3600)
						IniWrite PlanterHarvestTime%i%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" i
						(SetStatus) && dm_setStatus("Detected", PlanterName%i% "`nField: " FieldName " - Est. Progress: " Round(PlanterBarProgress*100) "%")
						;NewPlanterBarProgress := PlanterBarProgress  ; variable only needed here for testing status update
						break
					}
					else ; if new estimate not within +/-10%, screenshot again
					{
						NewPlanterBarProgress := PlanterBarProgress  ; PlanterBarProgress1

						sleep 2000

						dm_SendInput "{" RotRight " 2}"
						sleep 100
						PlanterBarProgress := dm_PlanterDetection()
						dm_SendInput "{" RotLeft " 2}"
						sleep 100

						; if second screenshot within +/-10% of first, update
						if ((PlanterBarProgress > 0) && (PlanterBarProgress <= 1) && (Abs(PlanterBarProgress - NewPlanterBarProgress) <= 0.10))
						{
							VerifiedPlanterBarProgress := PlanterBarProgress  ; PlanterBarProgress2, variable only needed for testing status update
							PlanterBarProgress := (NewPlanterBarProgress + PlanterBarProgress) / 2

							PlanterHarvestTime%i% := nowUnix() + Round((1 - PlanterBarProgress) * PlanterGrowTime * 3600)
							IniWrite PlanterHarvestTime%i%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" i
							(SetStatus) && dm_setStatus("Detected", PlanterName%i% "`nField: " FieldName " - Est. Progress: " Round(PlanterBarProgress*100) "%")
							break
						}
					}
				}

				Sleep 100
				dm_SendInput "{" ZoomOut "}"
				if (A_Index = 10)
				{
					dm_SendInput "{" RotLeft " 2}"
					r := 1
				}
			}
			dm_SendInput "{" RotDown " 4}" ((r = 1) ? "{" RotRight " 2}" : "")
			Sleep 500
		}
	}
}
;syspalk if you're reading this hi
;(+) Keep this in for the final
dm_HealthDetection(w:=0)
{
	static pBMHealth, pBMDamage
	HealthBars := []
	if !(IsSet(pBMHealth) && IsSet(pBMDamage))
	{
		pBMHealth := Gdip_CreateBitmap(1,4)
		pGraphics := Gdip_GraphicsFromImage(pBMHealth), Gdip_GraphicsClear(pGraphics, 0xff1fe744), Gdip_DeleteGraphics(pGraphics)
		pBMDamage := Gdip_CreateBitmap(1,4)
		pGraphics := Gdip_GraphicsFromImage(pBMDamage), Gdip_GraphicsClear(pGraphics, 0xff6b131a), Gdip_DeleteGraphics(pGraphics)
	}
	ActivateRoblox()
	GetRobloxClientPos()
	if w = 1 ; king beetle, right half search only to avoid false detections
		pBMScreen := Gdip_BitmapFromScreen((windowX + windowWidth//2) "|" windowY "|" windowWidth//2 "|" windowHeight)
	else
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)	
	G := Gdip_GraphicsFromImage(pBMScreen)
	pBrush := Gdip_BrushCreateSolid(0xff000000)
	while ((Gdip_ImageSearch(pBMScreen, pBMHealth, &HPStart, , , , , , , 5) > 0) || (Gdip_ImageSearch(pBMScreen, pBMDamage, &HPStart, , , , , , , 5) > 0))
	{
		x := SubStr(HPStart, 1, InStr(HPStart, ",")-1), y := SubStr(HPStart, InStr(HPStart, ",")+1)
		x1 := x, y1 := y, x2 := 0 ; not the end of the bar before this one
		Loop (windowWidth - x)
		{
			i := x + A_Index - 1
			switch Gdip_GetPixel(pBMScreen, i, y)
			{
				case 4280280900:
				x1++

				case 4285207322:
				x2 := i

				default:
				Break
			}
		}
		Loop (windowHeight - y)
		{
			switch Gdip_GetPixel(pBMScreen, x, y1)
			{
				case 4280280900, 4285207322:
				y1++

				default:
				Break
			}
		}
		HealthBarPercent := (x1 > x) ? ((x2 > x) ? Round((x1-x)/(x2-x)*100, 2) : 100.00) : 0.00
		Gdip_FillRectangle(G, pBrush, x, y, i-x, y1-y)
		HealthBars.Push(HealthBarPercent)
		if (A_Index > 100)
		{
			Break
		}
	}
	Gdip_DeleteBrush(pBrush), Gdip_DeleteGraphics(G), Gdip_DisposeImage(pBMScreen)
	Return HealthBars
}
;;Time interval in minutes
dm_KillTimeEstimation(bossName, bossTimer)
{
	global InputSnailHealth, SnailTime, InputChickHealth, ChickTime, intialHealthCheck
	static bosses := Map()
	confidenceArray := []
	confidenceTotal := 0
	if (!IsSet(intialHealthCheck) || (intialHealthCheck = 0) || !bosses.Has(bossName "Health"))
	{
		bosses[bossName "Health"] := (Input%bossName%Health > 0) ? Input%bossName%Health : 100
		intialHealthCheck := 1
	}
	bosses[bossName "TimeInterval"] := bossTimer
	loop 5
	{
		HealthBars := dm_HealthDetection()
		for i, v in HealthBars
		{
			if (v = 100.00) ;Not enough damage was dealt or there is a planter detected
			{
				continue
			}
			else if (!IsSet(healthDiff) || Abs(bosses[bossName "Health"] - v) < healthDiff)
			{
				healthDiff := Abs(bosses[bossName "Health"] - v)
				lastHealth := v
				confidenceArray.Push(v)
			}
		}
	}
	if (!IsSet(lastHealth) || (confidenceArray.Length = 0))
		return 0
	for index, value in confidenceArray
	{
		confidenceTotal += value
	}
	confidenceMean := confidenceTotal / confidenceArray.Length
	if ((confidenceMean >= lastHealth - 1) && (confidenceMean <= lastHealth + 1))
	{
		dmgDealt := round((bosses[bossName "Health"]-lastHealth)/(bosses[bossName "TimeInterval"]/60000), 4)
		if ((dmgDealt > 0) && ((abs(bosses[bossName "Health"]-lastHealth) >= 2.5) && lastHealth > 0))
		{
			timeEstimation := round(lastHealth/abs(dmgDealt), 2)
			elapsedMins := floor(bossTimer/60000)
			elapsedSecs := Mod(bossTimer, 60)
			if (timeEstimation > 60)
			{
				sHours := Floor(timeEstimation/60)
				sMinutes := Mod(timeEstimation, 60)
				dm_setStatus("Detected",
					(
					"Health
					Boss: " bossName "
					Est Previous Health: " round(bosses[bossName "Health"], 2) "%
					Est Current Health: " lastHealth "%
					Est Change of health: " round(abs(dmgDealt), 2) "% Per minute
					Est Time until dead: " round(sHours) " Hours " round(sMinutes) " Minutes
					Time Elasped: " elapsedMins " Minutes " elapsedSecs " Seconds"
					)
				)
			}
			else
			{
				sMinutes := Floor(timeEstimation)
				Sseconds := Round((timeEstimation - sMinutes) * 60)
				dm_setStatus("Detected",
					(
					"Health
					Boss: " bossName "
					Est Previous Health: " round(bosses[bossName "Health"], 2) "%
					Est Current Health: " lastHealth "%
					Est Change of health: " round(abs(dmgDealt), 2) "% Per minute
					Est Time until dead: " round(sMinutes) " Minutes " round(sSeconds) " Seconds
					Time Elasped: " elapsedMins " Minutes " elapsedSecs " Seconds"
					)
				)
			}
			IniWrite lastHealth, "settings\dm_config.ini", "Collect", "Input" bossName "Health"
			bosses[bossName "Health"] := lastHealth
		}
		else
		{
			Return 0
		}
	}
}
dm_imgSearch(fileName,v,aim := "full", trans:="none", view := 0){
	GetRobloxClientPos()
	;xi := 0
	;yi := 0
	;ww := windowWidth
	;wh := windowHeight
	xi:=(aim="actionbar") ? windowWidth//4 : (aim="highright") ? windowWidth//2 : (aim="right") ? windowWidth//2 : (aim="center") ? windowWidth//4 : (aim="lowright") ? windowWidth//2 : 0
	yi:=(aim="low") ? windowHeight//2 : (aim="actionbar") ? (windowHeight//4)*3 : (aim="center") ? windowHeight//4 : (aim="lowright") ? windowHeight//2 : (aim="quest") ? 150 : 0
	ww:=(aim="actionbar") ? xi*3 : (aim="highleft") ? windowWidth//2 : (aim="left") ? windowWidth//2 : (aim="center") ? xi*3 : (aim="quest" || aim="questbrown") ? 310 : windowWidth
	wh:=(aim="high") ? windowHeight//2 : (aim="highright") ? windowHeight//2 : (aim="highleft") ? windowHeight//2 : (aim="buff") ? 150 : (aim="abovebuff") ? 30 : (aim="center") ? yi*3 : (aim="quest") ? Max(560, windowHeight-100) : (aim="questbrown") ? windowHeight//2 : windowHeight
	static ready := 0
	if (ready || (ready := !!DirExist(A_WorkingDir "\dm_image_assets")))
	{
		try result := dm_ImageSearch(&FoundX, &FoundY, windowX + xi, windowY + yi, windowX + ww, windowY + wh, "*" v ((trans != "none") ? (" *Trans" trans) : ""), fileName, view)
		catch as e {
			result := dm_ImageMissing(fileName, e)
		}
		if (fileName = "e_button.png" && dm_SignKnown("E", result = 1) && result != 1)
			return [0, windowWidth//2-150, 90]
		if (result = 1)
			return [0,FoundX-windowX,FoundY-windowY]
		else
			return [1, 0, 0]
	} else {
		result := dm_ImageMissing(fileName, 0)
		return [3, 0, 0]
	}
}
PostSubmacroMessage(submacro, args*){
	DetectHiddenWindows 1
	if WinExist("\" submacro "Diablo.ahk ahk_class AutoHotkey")
		try PostMessage(args*)
	DetectHiddenWindows 0
}

; a picture of the macro is missing or can't be read: say it once an hour and go on as if it wasn't on the screen, instead of stopping everything
dm_ImageMissing(name, e)
{
	static told := Map()
	if (A_TickCount - told.Get(name, -3600000) >= 3600000)
	{
		told[name] := A_TickCount
		(e is Error) && dm_NoteError(e)
		dm_setStatus("Error", FileExist(A_WorkingDir "\dm_image_assets\" name) ? "The picture " name " could not be read" : "The picture " name " is missing in dm_image_assets. Put it back by opening Diablo Macro.exe")
	}
	return 0
}
