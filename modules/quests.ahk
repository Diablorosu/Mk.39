/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_HoneyQuest(){
	global HoneyStart
	global HoneyQuestCheck
	global HoneyQuestProgress
	global HoneyQuestComplete:=1
	global QuestBarSize
	global QuestBarGapSize
	global QuestBarInset
	global state, bitmaps
	if(!HoneyQuestCheck)
		return
	dm_setShiftLock(0)
	dm_OpenMenu("questlog")

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	;search for honey quest
	inLog := dm_LogQuest("Honey"), Qfound := [inLog ? 0 : 1, 0, 0]
	Loop (inLog = "") ? 70 : 0
	{
		Qfound:=dm_imgSearch("honeyhunt.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		ActivateRoblox()
		switch A_Index
		{
			case 1:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			Loop 50 ; scroll all the way up
			{
				MouseMove windowX+30, windowY+offsetY+200, 5
				dm_SendInput "{WheelUp}"
				Sleep 50
			}
			pBMLog := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")

			default:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			dm_SendInput "{WheelDown}"
			Sleep 500 ; wait for scroll to finish
			pBMScreen := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")
			if (Gdip_ImageSearch(pBMScreen, pBMLog, , , , , , 50) = 1) { ; end of quest log
				Gdip_DisposeImage(pBMLog), Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMLog), pBMLog := Gdip_CloneBitmap(pBMScreen), Gdip_DisposeImage(pBMScreen)
		}
	}
	Sleep 500

	if(Qfound[1]=0){
		if !inLog
		{
		;locate exact bottom of quest title bar coordinates
		;titlebar = 30 pixels high
		;quest objective bar spacing = 10 pixels
		;quest objective bar height = 40 pixels
		GetRobloxClientPos(hwnd)
		MouseMove windowX+350, windowY+offsetY+100
		xi := windowX
		yi := windowY+Qfound[3]
		ww := windowX+306
		wh := windowY+windowHeight
		fileName:="questbargap.png"
		if DirExist(A_WorkingDir "\dm_image_assets")
		{
			try result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*5", fileName)
			catch as e {
				result := dm_ImageMissing(fileName, e)
			}
		} else {
			result := dm_ImageMissing(fileName, 0)
		}
		HoneyStart:=(result = 1) ? [0, FoundX-windowX, FoundY-windowY] : [1, 0, 0]
		}
		;Update Honey quest progress in GUI
		honeyProgress:=""
		;also set next steps
		questbarColor := inLog ? dm_LogColor(inLog, 1) : PixelGetColor(windowX+QuestBarInset+10, windowY+HoneyStart[3]+QuestBarGapSize+5)
		;temp%A_Index%:=questbarColor
		if((questbarColor=0xF46C55) || (questbarColor=0x6EFF60)) {
			HoneyQuestComplete:=0
			completeness:="Incomplete"
		}
		;border color, white (titlebar), black (text)
		else if((questbarColor!=0x96C3DE) && (questbarColor!=0xE5F0F7) && (questbarColor!=0x1B2A35)) {
			HoneyQuestComplete:=1
			completeness:="Complete"
		} else {
			completeness:="Unknown"
		}
		honeyProgress:=("Honey Tokens: " . completeness)
		IniWrite honeyProgress, "settings\dm_config.ini", "Quests", "HoneyQuestProgress"
		MainGui["HoneyQuestProgress"].Text := StrReplace(honeyProgress, "|", "`n")
	}
	if(HoneyQuestComplete)
	{
		dm_updateAction("Quest")
		dm_VisitGiver("Honey")
		dm_setStatus("Starting", "Honey Quest: Honey Hunt")
	}
}
dm_PolarQuestProg(look:=1){
	global PolarQuestCheck
	global PolarBear
	global PolarQuest
	global PolarStart
	global PolarQuestProgress
	global QuestGatherField:="None"
	global QuestGatherFieldSlot:=0
	global PolarQuestComplete:=1
	global QuestLadybugs
	global QuestRhinoBeetles
	global QuestSpider
	global QuestMantis
	global QuestScorpions
	global QuestWerewolf
	global QuestBarSize
	global QuestBarGapSize
	global QuestBarInset
	global state, bitmaps
	if(!PolarQuestCheck)
		return
	dm_setShiftLock(0)
	dm_OpenMenu("questlog")

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	;search for polar quest
	inLog := dm_LogQuest("Polar", PolarBear), Qfound := [inLog ? 0 : 1, 0, 0]
	Loop (inLog = "") ? 70 : 0
	{
		Qfound:=dm_imgSearch("polar_bear.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("polar_bear2.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("polar_bear3.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		ActivateRoblox()
		switch A_Index
		{
			case 1:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			Loop 50 ; scroll all the way up
			{
				MouseMove windowX+30, windowY+offsetY+200, 5
				dm_SendInput "{WheelUp}"
				Sleep 50
			}
			pBMLog := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")

			default:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			dm_SendInput "{WheelDown}"
			Sleep 500 ; wait for scroll to finish
			pBMScreen := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")
			if (Gdip_ImageSearch(pBMScreen, pBMLog, , , , , , 50) = 1) { ; end of quest log
				Gdip_DisposeImage(pBMLog), Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMLog), pBMLog := Gdip_CloneBitmap(pBMScreen), Gdip_DisposeImage(pBMScreen)
		}
	}
	if !inLog
		Sleep 500

	if(Qfound[1]=0){
		if inLog
			PolarQuest := inLog.name, PolarStart := [0, 0, 0]
		else
		{
		;locate exact bottom of quest title bar coordinates
		;titlebar = 30 pixels high
		;quest objective bar spacing = 10 pixels
		;quest objective bar height = 40 pixels
		GetRobloxClientPos(hwnd)
		MouseMove windowX+350, windowY+offsetY+100
		xi := windowX
		yi := windowY+Qfound[3]
		ww := windowX+306
		wh := windowY+windowHeight
		fileName:="questbargap.png"
		if DirExist(A_WorkingDir "\dm_image_assets")
		{
			try result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*5", fileName)
			catch as e {
				result := dm_ImageMissing(fileName, e)
			}
		} else {
			result := dm_ImageMissing(fileName, 0)
		}
		PolarStart:=(result = 1) ? [0, FoundX-windowX, FoundY-windowY] : [1, 0, 0]
		;determine Quest name
		xi := windowX
		yi := windowY+PolarStart[3]-30
		ww := windowX+306
		wh := windowY+PolarStart[3]
		for key, value in PolarBear {
			filename:=(key . ".png")
			try
				result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*10", fileName)
			catch
				result := 0
			if(result = 1) {
				PolarQuest:=key
				questSteps:=PolarBear[key].Length
				;make sure full quest is visible
				loop 5 {
					found:=0
					NextY:=windowY+PolarStart[3]
					loop questSteps {
						try
							result := dm_ImageSearch(&FoundX, &FoundY, windowX+QuestBarInset, NextY, windowX+QuestBarInset+300, NextY+QuestBarGapSize, "*5", "questbargap.png")
						catch
							result := 0
						if(result = 1) {
							NextY:=NextY+QuestBarSize
							found:=found+1
						} else {
							break
						}
					}
					if(found<questSteps) {
						MouseMove windowX+30, windowY+offsetY+225
						Sleep 50
						Send "{WheelDown 1}"
						Sleep 50
						PolarStart[3]-=150
						Sleep 500
					} else {
						break 2
					}
				}
				break
			}
		}
		}
		;Update Polar quest progress in GUI
		;also set next steps
		QuestGatherField:="None"
		QuestGatherFieldSlot:=0
		newLine:="|"
		polarProgress:=""
		num:=PolarBear[PolarQuest].Length
		loop num {
			action:=PolarBear[PolarQuest][A_Index][2]
			where:=PolarBear[PolarQuest][A_Index][3]
			questbarColor := inLog ? dm_LogColor(inLog, PolarBear[PolarQuest][A_Index][1]) : PixelGetColor(windowX+QuestBarInset+10, windowY+QuestBarSize*(PolarBear[PolarQuest][A_Index][1]-1)+PolarStart[3]+QuestBarGapSize+5)
			if (!inLog && look < 4 && !dm_IsQuestBar(questbarColor)) ; this is not the quest log: it was still opening or moving
				return (Sleep(400), dm_PolarQuestProg(look+1))
			if((questbarColor=0xF46C55) || (questbarColor=0x6EFF60)) {
				PolarQuestComplete:=0
				completeness:="Incomplete"
				if(action="kill"){
					Quest%where%:=1
				}
				else if (action="collect" && QuestGatherField="none") {
					QuestGatherField:=where
					QuestGatherFieldSlot:=PolarBear[PolarQuest][A_Index][1]
				}
			}
			;border color, white (titlebar), black (text)
			else if((questbarColor!=0x96C3DE) && (questbarColor!=0xE5F0F7) && (questbarColor!=0x1B2A35)) {
				completeness:="Complete"
				if(action="kill"){
					Quest%where%:=0
				}
			} else {
				completeness:="Unknown"
			}
			if(A_Index=1)
				polarProgress:=(PolarQuest . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
			else
				polarProgress:=(polarProgress . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
		}
		IniWrite polarProgress, "settings\dm_config.ini", "Quests", "PolarQuestProgress"
		MainGui["PolarQuestProgress"].Text := StrReplace(polarProgress, "|", "`n")
		if(QuestLadybugs=0 && QuestRhinoBeetles=0 && QuestSpider=0 && QuestMantis=0 && QuestScorpions=0 && QuestWerewolf=0 && QuestGatherField="None"){
			PolarQuestComplete:=1
		}
	}
}
dm_PolarQuest(){
	global PolarQuestCheck, PolarQuest, PolarQuestComplete, QuestGatherField, QuestLadybugs, QuestRhinoBeetles, QuestSpider, QuestMantis, QuestScorpions, QuestWerewolf, LastBugrunLadybugs, LastBugrunRhinoBeetles, LastBugrunSpider, LastBugrunMantis, LastBugrunScorpions, LastBugrunWerewolf, MonsterRespawnTime, RotateQuest, TotalQuestsComplete, SessionQuestsComplete
	if(!PolarQuestCheck)
		return
	dm_setShiftLock(0)
	RotateQuest:="Polar"
	dm_PolarQuestProg()
	if(PolarQuestComplete = 1) {
		dm_updateAction("Quest")
		dm_VisitGiver("Polar")
		dm_PolarQuestProg()
		if(!PolarQuestComplete){
			dm_setStatus("Starting", "Polar Quest: " . PolarQuest)
			TotalQuestsComplete:=TotalQuestsComplete+1
			SessionQuestsComplete:=SessionQuestsComplete+1
			PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
			IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
			IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
		}
	}
	;do quest stuff
	if(PolarQuestComplete != 1) {
		if ((QuestLadybugs && (nowUnix()-LastBugrunLadybugs)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (QuestRhinoBeetles && (nowUnix()-LastBugrunRhinoBeetles)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (QuestSpider && (nowUnix()-LastBugrunSpider)>floor(1830*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (QuestMantis && (nowUnix()-LastBugrunMantis)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (QuestScorpions && (nowUnix()-LastBugrunScorpions)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (QuestWerewolf && (nowUnix()-LastBugrunWerewolf)>floor(3600*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))){
			dm_Bugrun()
			dm_QuestHome()
		}
		if dm_NightInterrupt()
			return
		dm_PolarQuestProg()
		if(PolarQuestComplete) {
			dm_updateAction("Quest")
			dm_VisitGiver("Polar")
			dm_PolarQuestProg()
			if(!PolarQuestComplete){
				dm_setStatus("Starting", "Polar Quest: " . PolarQuest)
				TotalQuestsComplete:=TotalQuestsComplete+1
				SessionQuestsComplete:=SessionQuestsComplete+1
				PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
				IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
				IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
			}
		}
	}
}
dm_RileyQuestProg(look:=1){
	global RileyQuestCheck, RileyBee, RileyQuest, RileyStart, HiveBees, FieldName1, LastAntPass, LastRedBoost, RileyLadybugs, RileyScorpions, RileyAll
	global QuestGatherField:="None"
	global QuestGatherFieldSlot:=0
	global RileyQuestComplete:=1
	global RileyQuestProgress
	global QuestAnt:=0
	global QuestRedBoost:=0
	global QuestFeed:="None"
	global QuestBarSize
	global QuestBarGapSize
	global QuestBarInset
	global state
	global LastBugrunLadybugs, MonsterRespawnTime, LastBugrunScorpions, bitmaps
	if(!RileyQuestCheck)
		return
	dm_setShiftLock(0)
	dm_OpenMenu("questlog")

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	;search for riley quest
	inLog := dm_LogQuest("Riley", RileyBee), Qfound := [inLog ? 0 : 1, 0, 0]
	Loop (inLog = "") ? 70 : 0
	{
		Qfound:=dm_imgSearch("riley.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("riley2.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		ActivateRoblox()
		switch A_Index
		{
			case 1:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			Loop 50 ; scroll all the way up
			{
				MouseMove windowX+30, windowY+offsetY+200, 5
				dm_SendInput "{WheelUp}"
				Sleep 50
			}
			pBMLog := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")

			default:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			dm_SendInput "{WheelDown}"
			Sleep 500 ; wait for scroll to finish
			pBMScreen := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")
			if (Gdip_ImageSearch(pBMScreen, pBMLog, , , , , , 50) = 1) { ; end of quest log
				Gdip_DisposeImage(pBMLog), Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMLog), pBMLog := Gdip_CloneBitmap(pBMScreen), Gdip_DisposeImage(pBMScreen)
		}
	}
	if !inLog
		Sleep 500

	if(Qfound[1]=0){
		if inLog
			RileyQuest := inLog.name, RileyStart := [0, 0, 0]
		else
		{
		;locate exact bottom of quest title bar coordinates
		;titlebar = 30 pixels high
		;quest objective bar spacing = 10 pixels
		;quest objective bar height = 40 pixels
		GetRobloxClientPos(hwnd)
		MouseMove windowX+350, windowY+offsetY+100
		xi := windowX
		yi := windowY+Qfound[3]
		ww := windowX+306
		wh := windowY+windowHeight
		fileName:="questbargap.png"
		if DirExist(A_WorkingDir "\dm_image_assets")
		{
			try result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*5", fileName)
			catch as e {
				result := dm_ImageMissing(fileName, e)
			}
		} else {
			result := dm_ImageMissing(fileName, 0)
		}
		RileyStart:=(result = 1) ? [0, FoundX-windowX, FoundY-windowY] : [1, 0, 0]
		;determine Quest name
		xi := windowX
		yi := windowY+RileyStart[3]-30
		ww := windowX+306
		wh := windowY+RileyStart[3]
		for key, value in RileyBee {
			filename:=(key . ".png")
			try
				result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*100", fileName)
			catch
				result := 0
			if(result = 1) {
				RileyQuest:=key
				questSteps:=RileyBee[key].Length
				;make sure full quest is visible
				loop 5 {
					found:=0
					NextY:=windowY+RileyStart[3]
					loop questSteps {
						try
							result := dm_ImageSearch(&FoundX, &FoundY, windowX+QuestBarInset, NextY, windowX+QuestBarInset+300, NextY+QuestBarGapSize, "*5", "questbargap.png")
						catch
							result := 0
						if(result = 1) {
							NextY:=NextY+QuestBarSize
							found:=found+1
						} else {
							break
						}
					}
					if(found<questSteps) {
						MouseMove windowX+30, windowY+offsetY+225
						Sleep 50
						Send "{WheelDown 1}"
						Sleep 50
						RileyStart[3]-=150
						Sleep 500
					} else {
						break 2
					}
				}
				break
			}
		}
		}
		;Update Riley quest progress in GUI
		;also set next steps
		QuestGatherField:="None"
		QuestGatherFieldSlot:=0
		QuestRedAnyField:=0
		RileyLadybugs:=0
		RileyScorpions:=0
		RileyAll:=0
		newLine:="|"
		rileyProgress:=""
		num:=RileyBee[RileyQuest].Length
		loop num {
			action:=RileyBee[RileyQuest][A_Index][2]
			where:=RileyBee[RileyQuest][A_Index][3]
			questbarColor := inLog ? dm_LogColor(inLog, RileyBee[RileyQuest][A_Index][1]) : PixelGetColor(windowX+QuestBarInset+10, windowY+QuestBarSize*(RileyBee[RileyQuest][A_Index][1]-1)+RileyStart[3]+QuestBarGapSize+5)
			if (!inLog && look < 4 && !dm_IsQuestBar(questbarColor)) ; this is not the quest log: it was still opening or moving
				return (Sleep(400), dm_RileyQuestProg(look+1))
			if((questbarColor=0xF46C55) || (questbarColor=0x6EFF60)) {
				RileyQuestComplete:=0
				completeness:="Incomplete"
				if(action="kill"){
					Riley%where%:=1
				}
				else if (action="collect" && QuestGatherField="none") {
					;red, blue, white, any
					if(where="red"){
						if(HiveBees>=35){
							where:="Pepper"
						} else if(HiveBees>=15){
							where:="Rose"
						} else if (HiveBees>=5) {
							where:="Strawberry"
						} else {
							where:="Mushroom"
						}
					} else if (where="blue") {
						if(HiveBees>=15){
							where:="Pine Tree"
						} else if (HiveBees>=5) {
							where:="Bamboo"
						} else {
							where:="Blue Flower"
						}
					} else if (where="white") {
						if (HiveBees>=10) {
							where:="Pineapple"
						} else if (HiveBees>=5) {
							where:="Spider"
						} else {
							where:="Sunflower"
						}
					} else if (where="any") {
						;where:=FieldName1
						where:="None"
						QuestRedAnyField:=1
					}
					QuestGatherField:=where
					QuestGatherFieldSlot:=RileyBee[RileyQuest][A_Index][1]
				}
				else if(action="get"){ ;Ant, RedBoost
					if(where="ant") {
						QuestAnt:=1
					}
					else if(where="RedBoost"){
						QuestRedBoost:=1
					}
				}
				else if(action="feed"){ ;Strawberries
					QuestFeed:=where
				}
			}
			;border color, white (titlebar), black (text)
			else if((questbarColor!=0x96C3DE) && (questbarColor!=0xE5F0F7) && (questbarColor!=0x1B2A35)) {
				completeness:="Complete"
			} else {
				completeness:="Unknown"
			}
			if(A_Index=1)
				rileyProgress:=(RileyQuest . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
			else
				rileyProgress:=(rileyProgress . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
		}
		IniWrite rileyProgress, "settings\dm_config.ini", "Quests", "RileyQuestProgress"
		MainGui["RileyQuestProgress"].Text := StrReplace(rileyProgress, "|", "`n")
		if(RileyLadybugs=0 && RileyScorpions=0 && RileyAll=0 && QuestGatherField="None" && QuestAnt=0 && QuestRedBoost=0 && QuestFeed="None" && QuestRedAnyField=0){
			RileyQuestComplete:=1
		} else { ;check if all doable things are done and everything else is on cooldown
			if(QuestGatherField!="None" || (QuestAnt && (nowUnix()-LastAntPass)<7200) || (RileyLadybugs && (nowUnix()-LastBugrunLadybugs)<floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (RileyScorpions && (nowUnix()-LastBugrunScorpions)<floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))) { ;there is at least one thing no longer on cooldown
				RileyQuestComplete:=0
			} else {
				RileyQuestComplete:=2
			}
		}
	}
}
dm_RileyQuest(){
	global RileyQuestCheck, RileyQuestComplete, RileyQuest, RotateQuest, QuestGatherField, QuestAnt, QuestRedBoost, QuestFeed, LastBugrunLadybugs, LastBugrunRhinoBeetles, LastBugrunSpider, LastBugrunMantis, LastBugrunScorpions, LastBugrunWerewolf, MonsterRespawnTime, RileyLadybugs, RileyScorpions, TotalQuestsComplete, SessionQuestsComplete
	if(!RileyQuestCheck)
		return
	RotateQuest:="Riley"
	dm_RileyQuestProg()
	if(RileyQuestComplete=1) {
		dm_updateAction("Quest")
		dm_VisitGiver("Riley")
		dm_RileyQuestProg()
		if(RileyQuestComplete!=1){
			dm_setStatus("Starting", "Riley Quest: " . RileyQuest)
			TotalQuestsComplete:=TotalQuestsComplete+1
			SessionQuestsComplete:=SessionQuestsComplete+1
			PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
			IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
			IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
		}
	}
	if(RileyQuestComplete!=1){
		if(QuestFeed!="none") {
			dm_updateAction("Quest")
			dm_feed(QuestFeed)
		}
		if(QuestAnt)
			dm_Collect()
		if(QuestRedBoost)
			dm_ToAnyBooster()
		if((RileyLadybugs && (nowUnix()-LastBugrunLadybugs)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (RileyScorpions && (nowUnix()-LastBugrunScorpions)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))) {
			dm_Bugrun()
			dm_QuestHome()
		}
		if dm_NightInterrupt()
			return
		dm_RileyQuestProg()
		if(RileyQuestComplete=1) {
			dm_VisitGiver("Riley")
			dm_RileyQuestProg()
			if(!RileyQuestComplete){
				dm_setStatus("Starting", "Riley Quest: " . RileyQuest)
				TotalQuestsComplete:=TotalQuestsComplete+1
				SessionQuestsComplete:=SessionQuestsComplete+1
				PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
				IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
				IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
			}
		}
	}
}
dm_BuckoQuestProg(look:=1){
	global BuckoQuestCheck, BuckoBee, BuckoQuest, BuckoStart, HiveBees, FieldName1, LastAntPass, LastBlueBoost, BuckoRhinoBeetles, BuckoMantis
	global QuestGatherField:="None"
	global QuestGatherFieldSlot:=0
	global BuckoQuestComplete:=1
	global BuckoQuestProgress
	global QuestAnt:=0
	global QuestBlueBoost:=0
	global QuestFeed:="None"
	global QuestBarSize
	global QuestBarGapSize
	global QuestBarInset
	global state
	global MonsterRespawnTime, LastBugrunRhinoBeetles, LastBugrunMantis, bitmaps
	if(!BuckoQuestCheck)
		return
	dm_setShiftLock(0)
	dm_OpenMenu("questlog")

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	;search for bucko quest
	inLog := dm_LogQuest("Bucko", BuckoBee), Qfound := [inLog ? 0 : 1, 0, 0]
	Loop (inLog = "") ? 70 : 0
	{
		Qfound:=dm_imgSearch("bucko.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("bucko2.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		ActivateRoblox()
		switch A_Index
		{
			case 1:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			Loop 50 ; scroll all the way up
			{
				MouseMove windowX+30, windowY+offsetY+200, 5
				dm_SendInput "{WheelUp}"
				Sleep 50
			}
			pBMLog := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")

			default:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			dm_SendInput "{WheelDown}"
			Sleep 500 ; wait for scroll to finish
			pBMScreen := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")
			if (Gdip_ImageSearch(pBMScreen, pBMLog, , , , , , 50) = 1) { ; end of quest log
				Gdip_DisposeImage(pBMLog), Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMLog), pBMLog := Gdip_CloneBitmap(pBMScreen), Gdip_DisposeImage(pBMScreen)
		}
	}
	if !inLog
		Sleep 500

	if(Qfound[1]=0){
		if inLog
			BuckoQuest := inLog.name, BuckoStart := [0, 0, 0]
		else
		{
		;locate exact bottom of quest title bar coordinates
		;titlebar = 30 pixels high
		;quest objective bar spacing = 10 pixels
		;quest objective bar height = 40 pixels
		GetRobloxClientPos(hwnd)
		MouseMove windowX+350, windowY+offsetY+100
		xi := windowX
		yi := windowY+Qfound[3]
		ww := windowX+306
		wh := windowY+windowHeight
		fileName:="questbargap.png"
		if DirExist(A_WorkingDir "\dm_image_assets")
		{
			try result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*5", fileName)
			catch as e {
				result := dm_ImageMissing(fileName, e)
			}
		} else {
			result := dm_ImageMissing(fileName, 0)
		}
		BuckoStart:=(result = 1) ? [0, FoundX-windowX, FoundY-windowY] : [1, 0, 0]
		;determine Quest name
		xi := windowX
		yi := windowY+BuckoStart[3]-30
		ww := windowX+306
		wh := windowY+BuckoStart[3]
		for key, value in BuckoBee {
			filename:=(key . ".png")
			try
				result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*100", fileName)
			catch
				result := 0
			if(result = 1) {
				BuckoQuest:=key
				questSteps:=BuckoBee[key].Length
				;make sure full quest is visible
				loop 5 {
					found:=0
					NextY:=windowY+BuckoStart[3]
					loop questSteps {
						try
							result := dm_ImageSearch(&FoundX, &FoundY, windowX+QuestBarInset, NextY, windowX+QuestBarInset+300, NextY+QuestBarGapSize, "*5", "questbargap.png")
						catch
							result := 0
						if(result = 1) {
							NextY:=NextY+QuestBarSize
							found:=found+1
						} else {
							break
						}
					}
					if(found<questSteps) {
						MouseMove windowX+30, windowY+offsetY+225
						Sleep 50
						Send "{WheelDown 1}"
						Sleep 50
						BuckoStart[3]-=150
						Sleep 500
					} else {
						break 2
					}
				}
				break
			}
		}
		}
		;Update Bucko quest progress in GUI
		;also set next steps
		BuckoRhinoBeetles:=0
		BuckoMantis:=0
		QuestGatherField:="None"
		QuestGatherFieldSlot:=0
		QuestBlueAnyField:=0
		QuestAnt:=0
		newLine:="|"
		buckoProgress:=""
		num:=BuckoBee[BuckoQuest].Length
		loop num {
			action:=BuckoBee[BuckoQuest][A_Index][2]
			where:=BuckoBee[BuckoQuest][A_Index][3]
			questbarColor := inLog ? dm_LogColor(inLog, BuckoBee[BuckoQuest][A_Index][1]) : PixelGetColor(windowX+QuestBarInset+10, windowY+QuestBarSize*(BuckoBee[BuckoQuest][A_Index][1]-1)+BuckoStart[3]+QuestBarGapSize+5)
			if (!inLog && look < 4 && !dm_IsQuestBar(questbarColor)) ; this is not the quest log: it was still opening or moving
				return (Sleep(400), dm_BuckoQuestProg(look+1))
			if((questbarColor=0xF46C55) || (questbarColor=0x6EFF60)) {
				BuckoQuestComplete:=0
				completeness:="Incomplete"
				if(action="kill"){
					Bucko%where%:=1
				}
				else if (action="collect" && QuestGatherField="none") {
					;red, blue, white, any
					if(where="red"){
						if(HiveBees>=35){
							where:="Pepper"
						} else if(HiveBees>=15){
							where:="Rose"
						} else if (HiveBees>=5) {
							where:="Strawberry"
						} else {
							where:="Mushroom"
						}
					} else if (where="blue") {
						if(HiveBees>=15){
							where:="Pine Tree"
						} else if (HiveBees>=5) {
							where:="Bamboo"
						} else {
							where:="Blue Flower"
						}
					} else if (where="white") {
						if (HiveBees>=10) {
							where:="Pineapple"
						} else if (HiveBees>=5) {
							where:="Spider"
						} else {
							where:="Sunflower"
						}
					} else if (where="any") {
						;where:=FieldName1
						where:="None"
						QuestBlueAnyField:=1
					}
					QuestGatherField:=where
					QuestGatherFieldSlot:=BuckoBee[BuckoQuest][A_Index][1]
				}
				else if(action="get"){ ;Ant, BlueBoost
					if(where="ant") {
						QuestAnt:=1
					}
					else if(where="BlueBoost"){
						QuestBlueBoost:=1
					}
				}
				else if(action="feed"){ ;Blueberries
					QuestFeed:=where
				}
			}
			;border color, white (titlebar), black (text)
			else if((questbarColor!=0x96C3DE) && (questbarColor!=0xE5F0F7) && (questbarColor!=0x1B2A35)) {
				completeness:="Complete"
			} else {
				completeness:="Unknown"
			}
			if(A_Index=1)
				buckoProgress:=(BuckoQuest . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
			else
				buckoProgress:=(buckoProgress . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
		}
		IniWrite buckoProgress, "settings\dm_config.ini", "Quests", "BuckoQuestProgress"
		MainGui["BuckoQuestProgress"].Text := StrReplace(buckoProgress, "|", "`n")
		if(BuckoRhinoBeetles=0 && BuckoMantis=0 && QuestGatherField="None" && QuestAnt=0 && QuestBlueBoost=0 && QuestFeed="None" && QuestBlueAnyField=0) {
				BuckoQuestComplete:=1
			} else { ;check if all doable things are done and everything else is on cooldown
				if(QuestGatherField!="None" || (QuestAnt && (nowUnix()-LastAntPass)<7200) || (BuckoRhinoBeetles && (nowUnix()-LastBugrunRhinoBeetles)<floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (BuckoMantis && (nowUnix()-LastBugrunMantis)<floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))) { ;there is at least one thing no longer on cooldown
					BuckoQuestComplete:=0
				} else {
					BuckoQuestComplete:=2
				}
			}
	}
}
dm_BuckoQuest(){
	global BuckoQuestCheck, BuckoQuestComplete, BuckoQuest, RotateQuest, QuestGatherField, QuestAnt, QuestBlueBoost, QuestFeed, LastBugrunLadybugs, LastBugrunRhinoBeetles, LastBugrunSpider, LastBugrunMantis, LastBugrunScorpions, LastBugrunWerewolf, MonsterRespawnTime, BuckoRhinoBeetles, BuckoMantis, TotalQuestsComplete, SessionQuestsComplete
	if(!BuckoQuestCheck)
		return
	RotateQuest:="Bucko"
	dm_BuckoQuestProg()
	if(BuckoQuestComplete=1) {
		dm_updateAction("Quest")
		dm_VisitGiver("Bucko")
		dm_BuckoQuestProg()
		if(BuckoQuestComplete!=1){
			dm_setStatus("Starting", "Bucko Quest: " . BuckoQuest)
			TotalQuestsComplete:=TotalQuestsComplete+1
			SessionQuestsComplete:=SessionQuestsComplete+1
			PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
			IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
			IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
		}
	}
	if(BuckoQuestComplete!=1){
		if(QuestFeed!="none") {
			dm_updateAction("Quest")
			dm_feed(QuestFeed)
		}
		if(QuestAnt)
			dm_Collect()
		if(QuestBlueBoost)
			dm_ToAnyBooster()
		if((BuckoRhinoBeetles && (nowUnix()-LastBugrunRhinoBeetles)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) || (BuckoMantis && (nowUnix()-LastBugrunMantis)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))) {
			dm_Bugrun()
			dm_QuestHome()
		}
		if dm_NightInterrupt()
			return
		dm_BuckoQuestProg()
		if(BuckoQuestComplete=1) {
			dm_VisitGiver("Bucko")
			dm_BuckoQuestProg()
			if(!BuckoQuestComplete){
				dm_setStatus("Starting", "Bucko Quest: " . BuckoQuest)
				TotalQuestsComplete:=TotalQuestsComplete+1
				SessionQuestsComplete:=SessionQuestsComplete+1
				PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
				IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
				IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
			}
		}
	}
}
dm_BlackQuestProg(look:=1){
	global BlackQuestCheck, BlackBear, BlackQuest, BlackStart, HiveBees, FieldName1
	global QuestGatherField:="None"
	global QuestGatherFieldSlot:=0
	global BlackQuestComplete:=1
	global BlackQuestProgress
	global QuestBarSize
	global QuestBarGapSize
	global QuestBarInset
	global state, bitmaps
	if(!BlackQuestCheck)
		return
	dm_setShiftLock(0)
	dm_OpenMenu("questlog")

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	;search for black quest
	inLog := dm_LogQuest("Black", BlackBear), Qfound := [inLog ? 0 : 1, 0, 0]
	Loop (inLog = "") ? 70 : 0
	{
		Qfound:=dm_imgSearch("black_bear.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("black_bear2.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("black_bear3.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("black_bear4.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("black_bear5.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		Qfound:=dm_imgSearch("black_bear6.png",50,"quest")
		if (Qfound[1]=0) {
			if (A_Index > 1)
				Gdip_DisposeImage(pBMLog)
			break
		}

		ActivateRoblox()
		switch A_Index
		{
			case 1:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			Loop 50 ; scroll all the way up
			{
				MouseMove windowX+30, windowY+offsetY+200, 5
				dm_SendInput "{WheelUp}"
				Sleep 50
			}
			pBMLog := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")

			default:
			GetRobloxClientPos(hwnd)
			MouseMove windowX+30, windowY+offsetY+200, 5
			dm_SendInput "{WheelDown}"
			Sleep 500 ; wait for scroll to finish
			pBMScreen := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")
			if (Gdip_ImageSearch(pBMScreen, pBMLog, , , , , , 50) = 1) { ; end of quest log
				Gdip_DisposeImage(pBMLog), Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMLog), pBMLog := Gdip_CloneBitmap(pBMScreen), Gdip_DisposeImage(pBMScreen)
		}
	}
	if !inLog
		Sleep 500

	if(Qfound[1]=0){
		if inLog
			BlackQuest := inLog.name, BlackStart := [0, 0, 0]
		else
		{
		;locate exact bottom of quest title bar coordinates
		;titlebar = 30 pixels high
		;quest objective bar spacing = 10 pixels
		;quest objective bar height = 40 pixels
		GetRobloxClientPos(hwnd)
		MouseMove windowX+350, windowY+offsetY+100
		xi := windowX
		yi := windowY+Qfound[3]
		ww := windowX+306
		wh := windowY+windowHeight
		fileName:="questbargap.png"
		if DirExist(A_WorkingDir "\dm_image_assets")
		{
			try result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*5", fileName)
			catch as e {
				result := dm_ImageMissing(fileName, e)
			}
		} else {
			result := dm_ImageMissing(fileName, 0)
		}
		BlackStart:=(result = 1) ? [0, FoundX-windowX, FoundY-windowY] : [1, 0, 0]
		;determine Quest name
		xi := windowX
		yi := windowY+BlackStart[3]-30
		ww := windowX+306
		wh := windowY+BlackStart[3]
		for key, value in BlackBear {
			filename:=(key . ".png")
			try
				result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*100", fileName)
			catch
				result := 0
			if(result = 1) {
				BlackQuest:=key
				questSteps:=BlackBear[key].Length
				;make sure full quest is visible
				loop 5 {
					found:=0
					NextY:=windowY+BlackStart[3]
					loop questSteps {
						try
							result := dm_ImageSearch(&FoundX, &FoundY, windowX+QuestBarInset, NextY, windowX+QuestBarInset+300, NextY+QuestBarGapSize, "*5", "questbargap.png")
						catch
							result := 0
						if(result = 1) {
							NextY:=NextY+QuestBarSize
							found:=found+1
						} else {
							break
						}
					}
					if(found<questSteps) {
						MouseMove windowX+30, windowY+offsetY+225
						Sleep 50
						Send "{WheelDown 1}"
						Sleep 50
						BlackStart[3]-=150
						Sleep 500
					} else {
						break 2
					}
				}
				Break
			}
		}
		}
		;Update Black quest progress in GUI
		;also set next steps
		QuestGatherField:="None"
		QuestGatherFieldSlot:=0
		QuestBlackAnyField:=0
		newLine:="|"
		blackProgress:=""
		num:=BlackBear[BlackQuest].Length
		loop num {
			action:=BlackBear[BlackQuest][A_Index][2]
			where:=BlackBear[BlackQuest][A_Index][3]
			questbarColor := inLog ? dm_LogColor(inLog, BlackBear[BlackQuest][A_Index][1]) : PixelGetColor(windowX+QuestBarInset+10, windowY+QuestBarSize*(BlackBear[BlackQuest][A_Index][1]-1)+BlackStart[3]+QuestBarGapSize+5)
			if (!inLog && look < 4 && !dm_IsQuestBar(questbarColor)) ; this is not the quest log: it was still opening or moving
				return (Sleep(400), dm_BlackQuestProg(look+1))
			if((questbarColor=0xF46C55) || (questbarColor=0x6EFF60)) {
				BlackQuestComplete:=0
				completeness:="Incomplete"
				;red, blue, white, any
				if(where="red"){
					if(HiveBees>=35){
						where:="Pepper"
					} else if(HiveBees>=15){
						where:="Rose"
					} else if (HiveBees>=5) {
						where:="Strawberry"
					} else {
						where:="Mushroom"
					}
				} else if (where="blue") {
					if(HiveBees>=15){
						where:="Pine Tree"
					} else if (HiveBees>=5) {
						where:="Bamboo"
					} else {
						where:="Blue Flower"
					}
				} else if (where="white") {
					if (HiveBees>=10) {
						where:="Pineapple"
					} else if (HiveBees>=5) {
						where:="Spider"
					} else {
						where:="Sunflower"
					}
				} else if (where="any") {
					;where:=FieldName1
					where:="None"
					QuestBlackAnyField:=1
				}
				if(QuestGatherField="None") {
					QuestGatherField:=where
					QuestGatherFieldSlot:=BlackBear[BlackQuest][A_Index][1]
				}
			}
			;border color, white (titlebar), black (text)
			else if((questbarColor!=0x96C3DE) && (questbarColor!=0xE5F0F7) && (questbarColor!=0x1B2A35)) {
				completeness:="Complete"
				if(action="kill"){
					Quest%where%:=0
				}
			} else {
				completeness:="Unknown"
			}
			if(A_Index=1)
				blackProgress:=(BlackQuest . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
			else
				blackProgress:=(blackProgress . newline . action . " " . (where = "None" ? "Any" : where) . ": " . completeness)
		}
		IniWrite blackProgress, "settings\dm_config.ini", "Quests", "BlackQuestProgress"
		MainGui["BlackQuestProgress"].Text := StrReplace(blackProgress, "|", "`n")
		if(QuestGatherField="None" && QuestBlackAnyField=0) {
			BlackQuestComplete:=1
		}
	}
}
dm_BlackQuest(){
	global BlackQuestCheck, BlackQuestComplete, BlackQuest, LastBlackQuest, RotateQuest, QuestGatherField, TotalQuestsComplete, SessionQuestsComplete
	if(!BlackQuestCheck)
		return
	RotateQuest:="Black"
	dm_BlackQuestProg()
	if(BlackQuestComplete && (nowUnix()-LastBlackQuest)>3600) {
		dm_updateAction("Quest")
		dm_VisitGiver("Black")
		dm_BlackQuestProg()
		if(!BlackQuestComplete){
			dm_setStatus("Starting", "Black Bear Quest: " . BlackQuest)
			TotalQuestsComplete:=TotalQuestsComplete+1
			SessionQuestsComplete:=SessionQuestsComplete+1
			PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
			IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
			IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
		}
		LastBlackQuest:=nowUnix()
		IniWrite LastBlackQuest, "settings\dm_config.ini", "Quests", "LastBlackQuest"
	}
}
dm_BrownQuestProg(look:=1){
	global BrownQuestCheck, BrownQuest, BrownStart, HiveBees, FieldName1
	global QuestGatherField:="None"
	global QuestGatherFieldSlot:=0
	global BrownQuestComplete:=1
	global BrownQuestProgress
	global QuestBarSize
	global QuestBarGapSize
	global QuestBarInset
	global state, bitmaps
	if(!BrownQuestCheck)
		return
	dm_setShiftLock(0)
	dm_OpenMenu("questlog")

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	static objectiveList := Map("dandelion","Dand", "sunflower","Sunf", "mushroom","Mush", "blueflower","Bluf", "clover","Clove"
		, "strawberry","Straw", "spider","Spide", "bamboo","Bamb", "pineapple","Pinap", "stump","Stump"
		, "cactus","Cact", "pumpkin","Pump", "pinetree","Pine"
		, "rose","Rose", "mountaintop","Mount", "pepper","Pepp", "coconut","Coco"
		, "redpollen","Red", "bluepollen","Blue", "whitepollen","White")
	if (inLog := dm_LogQuest("Brown"))
	{
		BrownStart := [0, 0, 0], objectives := []
		for step in inLog.steps
			objectives.Push((k := dm_ObjectiveIn(step.text, objectiveList)) = "" ? "unknown" : k)
	}
	else if (inLog = 0)
		return
	else ; the old way
	{
	;2 scrolls
	Loop 3 {
		;search for brown quest
		; if possible, move quest to top half of screen, to ensure quest tasks not cut off
		aim := ["questbrown", "quest"]
		loop aim.Length 
		{
			i := A_Index
			Loop 70
			{
				n := A_Index				
				loop 5 
				{
					Qfound:=dm_imgSearch("brown_bear" A_Index ".png",50,aim[i])
					if (Qfound[1]=0) {
						if (n > 1)
							Gdip_DisposeImage(pBMLog)
						break 3
					}
				}

				ActivateRoblox()
				switch A_Index
				{
					case 1:
					GetRobloxClientPos(hwnd)
					MouseMove windowX+30, windowY+offsetY+200, 5
					Loop 50 ; scroll all the way up
					{
						MouseMove windowX+30, windowY+offsetY+200, 5
						dm_SendInput "{WheelUp}"
						Sleep 50
					}
					pBMLog := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")

					default:
					GetRobloxClientPos(hwnd)
					MouseMove windowX+30, windowY+offsetY+200, 5
					dm_SendInput "{WheelDown}"
					Sleep 500 ; wait for scroll to finish
					pBMScreen := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|30|400")
					if (Gdip_ImageSearch(pBMScreen, pBMLog, , , , , , 50) = 1) { ; end of quest log
						Gdip_DisposeImage(pBMLog), Gdip_DisposeImage(pBMScreen)
						if i = 2
							break 2
						else
							continue 2 ; if not detected in top half, search rest
					}
					Gdip_DisposeImage(pBMLog), pBMLog := Gdip_CloneBitmap(pBMScreen), Gdip_DisposeImage(pBMScreen)
				}
			}
		}
		Sleep 500

		if(Qfound[1]=0){
			;locate exact bottom of quest title bar coordinates
			;titlebar = 30 pixels high
			;quest objective bar spacing = 10 pixels
			;quest objective bar height = 40 pixels
			GetRobloxClientPos(hwnd)
			MouseMove windowX+350, windowY+offsetY+100
			xi := windowX
			yi := windowY+Qfound[3]
			ww := windowX+306
			wh := windowY+windowHeight
			fileName:="questbargap.png"
			if DirExist(A_WorkingDir "\dm_image_assets\")
			{
				try result := dm_ImageSearch(&FoundX, &FoundY, xi, yi, ww, wh, "*5", fileName)
				catch as e {
					result := dm_ImageMissing(fileName, e)
				}
			} else {
				result := dm_ImageMissing(fileName, 0)
			}
			BrownStart:=(result = 1) ? [0, FoundX-windowX, FoundY-windowY] : [1, 0, 0]
			;determine Quest objecives
			objectives := []

			GetRobloxClientPos(hwnd)
			while ((objectives.Length < 4) && (A_Index <= 5)) { ; maximum 4 objectives
				objectivePos := objectives.Length * QuestBarSize, objectiveSize := 0
				pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+BrownStart[3]+QuestBarGapSize+objectivePos "|304|" QuestBarSize-QuestBarGapSize)

				if (Gdip_ImageSearch(pBMScreen, bitmaps["questbarinset"], , , , 6, , 5) = 1) {
					for size in [16,15,14,18,17] { ; in approximate order of probability
						if (Gdip_ImageSearch(pBMScreen, bitmaps["s" size "collect"], , 6, , , , 30) = 1) {
							objectiveSize := size
							break
						}
					}

					if (objectiveSize = 0) { ; not the exact letters: take the word that looks most like it
						words := []
						for k in objectiveList {
							for v in objectives
								if (k = v)
									continue 2
							Loop 5
								words.Push("s" (A_Index+13) k)
						}
						if (k := dm_ObjectiveRead(pBMScreen, objectiveList))
							for v in objectives
								if (k = v)
									k := ""
						if (k = "")
							k := dm_Text.Best(pBMScreen, bitmaps, words, 6, 0, 0, 0, 320), k := SubStr(k, 4)
						objectives.Push((k = "") ? "unknown" : k)
					}
					else {
						for k in objectiveList {
							for v in objectives ; if objective already exists, cannot be duplicated
								if (k = v)
									continue 2
							if (bitmaps.Has("s" objectiveSize k) && (Gdip_ImageSearch(pBMScreen, bitmaps["s" objectiveSize k], , 6, , , , 30) = 1))
								objectives.Push(k)
						}
					}
				} else {
					;//todo: replace this with proper questlog endpoint detection (similar to inventory) to determine if quest is cut off or not, instead of next quest title (which may not exist)
					if ((Gdip_ImageSearch(pBMScreen, bitmaps["questbartitle"], , , , 6, , 5) = 1) || (Gdip_ImageSearch(pBMScreen, bitmaps["questbartitlebeesmas"], , , , 6, , 5) = 1)) {
						Gdip_DisposeImage(pBMScreen)
						break ; end of quest reached confirmed, since there is a quest below
					}

					;//todo: detect if scrollbar is already at end before scrolling, or how much has scrolled instead of fixed 150. every quest needs this, should be in rewrite
					Gdip_DisposeImage(pBMScreen)
					; scroll, but only if the questgiver name is in the lower part of the screen
					if (yi > (wh - (windowHeight//2))) {
						MouseMove windowX+30, windowY+offsetY+200, 5
						Sleep 50
						dm_SendInput "{WheelDown 1}" ; to allow for tasks not on screen, if applicable
						Sleep 500 ; wait for scroll to finish
					}
					continue 2
				}

				Gdip_DisposeImage(pBMScreen)
			}
			break
		} else {
			return
		}
	}

	}

	;Update Brown quest progress in GUI
	;also set next steps
	QuestGatherField:="None"
	QuestGatherFieldSlot:=0
	QuestGatherObjective:=""
	newLine:="|"
	brownProgress:=""
	BrownQuest:=(objectives.Length = 1) ? "Solo" : ""
	for i,obj in objectives {
		action:="Collect"
		; decide field (where)
		;//todo: make this into a function for use in other quest functions
		switch obj {
			case "redpollen":
			if(HiveBees>=35){
				where:="Pepper"
			} else if(HiveBees>=15){
				where:="Rose"
			} else if (HiveBees>=5) {
				where:="Strawberry"
			} else {
				where:="Mushroom"
			}

			case "bluepollen":
			if(HiveBees>=15){
				where:="Pine Tree"
			} else if (HiveBees>=5) {
				where:="Bamboo"
			} else {
				where:="Blue Flower"
			}

			case "whitepollen":
			if (HiveBees>=10) {
				where:="Pineapple"
			} else if (HiveBees>=5) {
				where:="Spider"
			} else {
				where:="Sunflower"
			}

			case "blueflower":
			where:="Blue Flower"

			case "pinetree":
			where:="Pine Tree"

			case "mountaintop":
			where:="Mountain Top"

			default:
			where:=StrTitle(obj) ; title case, capitalise first letter
		}

		questbarColor := inLog ? dm_LogColor(inLog, i) : PixelGetColor(windowX+QuestBarInset+10, windowY+QuestBarSize*(i-1)+BrownStart[3]+QuestBarGapSize+5)
		if (!inLog && look < 4 && !dm_IsQuestBar(questbarColor)) ; this is not the quest log: it was still opening or moving
			return (Sleep(400), dm_BrownQuestProg(look+1))
		if((questbarColor=0xF46C55) || (questbarColor=0x6EFF60)) {
			BrownQuestComplete:=0
			completeness:="Incomplete"
			if(QuestGatherField="None" || InStr(QuestGatherObjective, "pollen")) { ; override colour pollen if there is an incomplete field objective
				QuestGatherField:=where
				QuestGatherFieldSlot:=i
				QuestGatherObjective:=obj
			}
		}
		;border color, white (titlebar), black (text)
		else if((questbarColor!=0x96C3DE) && (questbarColor!=0xE5F0F7) && (questbarColor!=0x1B2A35)) {
			completeness:="Complete"
		} else {
			completeness:="Unknown"
		}
		BrownQuest .= "-" . ((obj = "unknown") ? "Unknown" : objectiveList[obj])
		brownProgress .= newline . action . " " . where . ": " . completeness
	}
	brownProgress := (BrownQuest := LTrim(BrownQuest, "-")) . brownProgress

	IniWrite brownProgress, "settings\dm_config.ini", "Quests", "BrownQuestProgress"
	MainGui["BrownQuestProgress"].Text := StrReplace(brownProgress, "|", "`n")
	if(QuestGatherField="None") {
		BrownQuestComplete:=1
	}
}
dm_BrownQuest(){
	global BrownQuestCheck, BrownQuestComplete, BrownQuest, LastBrownQuest, RotateQuest, QuestGatherField, TotalQuestsComplete, SessionQuestsComplete
	if(!BrownQuestCheck)
		return
	RotateQuest:="Brown"
	dm_BrownQuestProg()
	if(BrownQuestComplete && (nowUnix()-LastBrownQuest)>3600) {
		dm_updateAction("Quest")
		dm_VisitGiver("Brown")
		dm_BrownQuestProg()
		if(!BrownQuestComplete){
			dm_setStatus("Starting", "Brown Bear Quest: " . BrownQuest)
			TotalQuestsComplete:=TotalQuestsComplete+1
			SessionQuestsComplete:=SessionQuestsComplete+1
			PostSubmacroMessage("StatMonitor", 0x5555, 5, 1)
			IniWrite TotalQuestsComplete, "settings\dm_config.ini", "Status", "TotalQuestsComplete"
			IniWrite SessionQuestsComplete, "settings\dm_config.ini", "Status", "SessionQuestsComplete"
		}
		LastBrownQuest:=nowUnix()
		IniWrite LastBrownQuest, "settings\dm_config.ini", "Quests", "LastBrownQuest"
	}
}
dm_Feed(food){
	global bitmaps
	dm_setShiftLock(0)
	dm_Reset(0,0,0,1)
	dm_setStatus("Feeding", food)
	;feed
	if !dm_InventorySearch(food)
	{
		dm_setStatus("Missing", food)
		dm_OpenMenu()
		return 0
	}
	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	Loop 10
	{
		GetRobloxClientPos(hwnd)
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" Max(480, windowHeight-offsetY-150))

		if (A_Index = 1)
		{
			; wait for red vignette effect to disappear
			Loop 40
			{
				if (Gdip_ImageSearch(pBMScreen, bitmaps["item"], , , , 6, , 2) = 1)
					break
				else
				{
					if (A_Index = 40)
					{
						Gdip_DisposeImage(pBMScreen)
						dm_setStatus("Missing", food)
						return 0
					}
					else
					{
						Sleep 50
						Gdip_DisposeImage(pBMScreen)
						pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" Max(480, windowHeight-offsetY-150))
					}
				}
			}
		}

		; the list is dark behind the box that asks how many, so the food is no longer found then either
		found := Gdip_ImageSearch(pBMScreen, bitmaps[food], &pos, , , 306, , 10, , 5)
		Gdip_DisposeImage(pBMScreen)
		if ((found != 1) || dm_FeedBox(&x, &y))
			break

		dm_Drag(windowX+30, windowY+SubStr(pos, InStr(pos, ",")+1)+190, windowX+windowWidth//2, windowY+41*windowHeight//100-10*(A_Index-1), 5)
		Sleep 500
	}
	fed := 0
	Loop 20 {
		Sleep 100
		if dm_FeedBox(&x, &y) {
			MouseMove x+200, y ; Number
			Sleep 100
			Click
			Sleep 100
			Send "{Text}100"
			Sleep 1000
			MouseMove x+60, y ; Feed
			Sleep 100
			Click
			Sleep 100
			MouseMove x+60, y-100 ; off the button, which may change colour under the mouse
			Loop 20 { ; fed when the box closes
				Sleep 100
				if (fed := !dm_FeedBox(&x, &y))
					break
			}
			break
		}
	}
	if fed
		dm_setStatus("Completed", "Feed " food)
	else {
		if dm_FeedBox(&x, &y) {
			MouseMove x+60, y+66 ; Cancel
			Sleep 100
			Click
			Sleep 500
		}
		dm_setStatus("Failed", "Feed " food)
	}
	MouseMove windowX+350, windowY+offsetY+100
	;close inventory
	dm_OpenMenu()
	return fed
}
; the box "How many ... will you feed to ... Bee?" in the middle of the game: x is the left side of its green Feed button and y the middle, on the screen.
; By its colours, because Roblox now draws the word Feed too differently from bitmaps["feed"]
dm_FeedBox(&x, &y)
{
	if !GetRobloxClientPos()
		return 0
	left := windowX+windowWidth//2-300, top := windowY+windowHeight//2-250
	pBMScreen := Gdip_BitmapFromScreen(left "|" top "|600|500")
	if (found := dm_FeedBoxIn(pBMScreen, &x, &y))
		x += left, y += top
	Gdip_DisposeImage(pBMScreen)
	return found
}
; a green button with a red one (Cancel) below it, both on light blue
dm_FeedBoxIn(pBitmap, &x, &y)
{
	x := y := 0, Gdip_GetImageDimensions(pBitmap, &w, &h)
	if Gdip_LockBits(pBitmap, 0, 0, w, h, &stride, &scan, &data, 1)
		return 0
	Loop w//6
	{
		col := 6*(A_Index-1), green := red := gap := 0
		Loop h//3
		{
			row := 3*(A_Index-1), c := Color(col, row)
			if (c = "green")
				(gap || red) ? (green := 1, gap := red := 0) : green++, last := gap ? last : row
			else if (green < 7)
				green := 0
			else if (c = "red")
				red++
			else if red
				green := red := gap := 0
			else if (++gap > 15)
				green := gap := 0
			if (red >= 7)
			{
				Loop 10 ; the light blue to the left of the button
					if ((col >= 3*A_Index) && (Color(col-3*A_Index, last) = "blue"))
					{
						x := col, y := last-3*(green-1)//2
						break 3
					}
				break
			}
		}
	}
	Gdip_UnlockBits(pBitmap, &data)
	return x ? 1 : 0

	Color(px, py)
	{
		c := NumGet(scan, py*stride + 4*px, "UInt"), r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
		return (g > 90 && g < 160 && r < 70 && b < 80) ? "green" : (r > 160 && g < 75 && b < 75) ? "red" : (b > 215 && g > 95 && g < 165 && r < 95) ? "blue" : ""
	}
}

; to a quest giver and back to the hive: a visit that worked ends with its own reset (dm_gotoQuestgiver)
dm_VisitGiver(giver){
	if dm_gotoQuestgiver(giver)
		return 1
	dm_Reset()
	return 0
}
; the colours of the quest log: red and light green of an unfinished step, the border, the title, its text, and the changing greens of a finished step
dm_IsQuestBar(c){
	static known := Map(0xF46C55, 1, 0x6EFF60, 1, 0x96C3DE, 1, 0xE5F0F7, 1, 0x1B2A35, 1)
	r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
	return known.Has(c+0) || (g > 0xB0 && g > r + 0x10 && g > b + 0x30)
}
; the field or colour a step of Brown Bear's quest asks for, from its text: "blueflower", "redpollen" ... or ""
dm_ObjectiveRead(pBMStep, names) => dm_Ocr.Ready() ? dm_ObjectiveIn(dm_Ocr.Text(pBMStep), names) : ""
dm_ObjectiveIn(text, names)
{
	text := dm_Letters(text)
	for k in names
		if InStr(text, dm_Letters(k))
			return k
	return ""
}
