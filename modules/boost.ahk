/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_Boost(){
	if(dm_NightInterrupt() || dm_MondoInterrupt())
		return

	dm_StickerStack()

	if ((QuestBoostCheck = 0) && QuestGatherField && (QuestGatherField != "None"))
		return
	try
		if (dm_PBoost() = 1)
			return
	dm_shrine()
	dm_toAnyBooster()
}
dm_StickerStack(){
	global StickerStackCheck, LastStickerStack, StickerStackItem, StickerStackMode, StickerStackTimer, StickerStackHive, StickerStackCub, StickerStackVoucher, SC_E, bitmaps

	if (StickerStackCheck && (nowUnix()-LastStickerStack)>StickerStackTimer) {
		loop 2 {
			dm_Reset()
			dm_setStatus("Traveling", "Sticker Stack" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("stickerstack")
			GetRobloxClientPos()

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if (searchRet[1] && dm_OnCooldown(1)) ; found, but not ready yet
				break
			If (searchRet[1] = 0) {
				dm_SendInput "{" SC_E " down}"
				Sleep 100
				dm_SendInput "{" SC_E " up}"
				sleep 500 ;//todo: wait for GUI with timeout instead of fixed time

				; detect stack boost time
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-275 "|" windowY+4*windowHeight//10 "|550|220")
				if (time := StackTime(pBMScreen, bitmaps["stickerstackdigits"])) {
					dm_setStatus("Detected", "Stack Boost Time: " hmsFromSeconds(time))
					if (StickerStackMode = 0)
						StickerStackTimer := time
				}
				else {
					dm_setStatus("Warning", "Stack Boost time not readable, using " hmsFromSeconds(StickerStackTimer))
					try DirCreate("settings\diagnostics"), Gdip_SaveBitmapToFile(pBMScreen, "settings\diagnostics\sticker_stack.png")
				}

				; check if sticker is available to donate
				if (InStr(StickerStackItem, "Sticker") && (((Gdip_ImageSearch(pBMScreen, bitmaps["stickernormal"], &pos, , , 275, , 25) = 1) && (stack := "Sticker"))
					|| ((Gdip_ImageSearch(pBMScreen, bitmaps["stickernormalalt"], &pos, , , 275, , 25) = 1) && (stack := "Sticker"))
					|| ((StickerStackHive = 1) && (Gdip_ImageSearch(pBMScreen, bitmaps["stickerhive"], &pos, , , 275, , 25) = 1) && (stack := "Hive Skin"))
					|| ((StickerStackCub = 1) && (Gdip_ImageSearch(pBMScreen, bitmaps["stickercub"], &pos, , , 275, , 25) = 1) && (stack := "Cub Skin"))
					|| ((StickerStackVoucher = 1) && (Gdip_ImageSearch(pBMScreen, bitmaps["stickervoucher"], &pos, , , 275, , 25) = 1) && (stack := "Voucher")))) {
					dm_setStatus("Stacking", stack)
					MouseMove windowX+windowWidth//2-275+SubStr(pos, 1, InStr(pos, ",")-1)+26, windowY+4*windowHeight//10+SubStr(pos, InStr(pos, ",")+1)-10 ; select sticker
					if (StickerStackMode = 0)
						StickerStackTimer += 10
				} else if InStr(StickerStackItem, "Tickets") {
					dm_setStatus("Stacking", stack := "Tickets")
					MouseMove windowX+windowWidth//2+105, windowY+4*windowHeight//10-78 ; select tickets
				} else { ; StickerStackItem = "Sticker", and nosticker was found or error
					Gdip_DisposeImage(pBMScreen)
					dm_setStatus("Error", "No Stickers left to stack!`nSticker Stack has been disabled.")
					StickerStackCheck := 0
					Sleep 500
					dm_SendInput "{" SC_E " down}"
					Sleep 100
					dm_SendInput "{" SC_E " up}"
					break
				}
				Sleep 100
				Click
				Gdip_DisposeImage(pBMScreen)

				i := 0
				loop 16 {
					sleep 250
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
					if (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], &pos, , , , , 2, , 2) = 1) {
						MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1)-50, windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
						sleep 150
						Click
						sleep 100
						; voucher separate for aesthetic
						if ((++i >= 4) && !InStr(stack, "Skin") && !(stack="Voucher")) { ; Yes/No prompt appeared too many times, assume this is not a regular sticker
							Gdip_DisposeImage(pBMScreen)
							dm_setStatus("Error", "Yes/No appeared too many times!")
							Sleep 500
							dm_SendInput "{" SC_E " down}"
							Sleep 100
							dm_SendInput "{" SC_E " up}"
							break 2
						}
					} else if (i > 0) {
						Gdip_DisposeImage(pBMScreen)
						break
					} else if (A_Index = 16) {
						Gdip_DisposeImage(pBMScreen)
						dm_setStatus("Error", "No Tickets left to use!`nSticker Stack has been disabled.")
						StickerStackCheck := 0
						Sleep 500
						dm_SendInput "{" SC_E " down}"
						Sleep 100
						dm_SendInput "{" SC_E " up}"
						break 2
					}
					Gdip_DisposeImage(pBMScreen)
				}
				Sleep 2000
				dm_SetStatus("Collected", "Sticker Stack")
				break
			}
		}
		if (StickerStackCheck = 1) {
			LastStickerStack:=nowUnix()
			IniWrite LastStickerStack, "settings\dm_config.ini", "Boost", "LastStickerStack"
			if (StickerStackMode = 0) {
				MainGui["StickerStackTimer"].Value := StickerStackTimer
				IniWrite StickerStackTimer, "settings\dm_config.ini", "Boost", "StickerStackTimer"
			}
		}
	}
}
dm_shrine(){
	global GatherFieldBoostedStart, LastGlitter, LastShrine, ShrineCheck, ShrineItem1, ShrineItem2, ShrineAmount1, ShrineAmount2, ShrineIndex1, ShrineIndex2, ShrineRot

	dm_ShrineRotation() ; make sure ShrineRot hasnt changed
	if (ShrineCheck && (nowUnix()-LastShrine)>3600) { ;1 hour
		loop 2 {
			z := A_Index
			dm_Reset()
			dm_setStatus("Traveling", "Wind Shrine" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("WindShrine")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if (searchRet[1] && dm_OnCooldown()) ; found, but not ready yet
				break
			If (searchRet[1] = 0) {
				dm_SendInput "{" SC_E " down}"
				Sleep 100
				dm_SendInput "{" SC_E " up}"
				Sleep (2000+KeyDelay)

				GetRobloxClientPos(hwnd := GetRobloxHWND())
				MouseMove windowX+windowWidth//2, windowY+Floor(0.74*windowHeight) - 5 ;dialog
				sleep 150
				Click
				sleep 300
				Loop {
					sleep 150
					pBMScreen := Gdip_BitmapFromScreen(WindowX+Floor(0.515*windowWidth)-250 "|" windowY+Floor(0.535*windowHeight)-100 "|500|300")
					Donation := %("ShrineItem" ShrineRot)%

					if ((SubStr(Donation, 1, 1) = "=") ? dm_ShrineShows(SubStr(Donation, 2)) : (Gdip_ImageSearch(pBMScreen, Shrine[Donation], , , , , , 2, , 4) > 0 || dm_ShrineShows(Donation))) {
						sleep 200
						MouseMove windowX+Floor(0.515*windowWidth)+157, windowY+Floor(0.535*windowHeight)+40 ; add more of x item
						sleep 150
						While (A_index < ShrineAmount%ShrineRot%) {
							Click
							sleep 35
						}
						sleep 300
						MouseMove windowX+Floor(0.515*windowWidth)-72, windowY+Floor(0.535*windowHeight)+116 ; donate button
						Gdip_DisposeImage(pBMScreen)
						sleep 150
						Click
						sleep 2000
						GetRobloxClientPos(hwnd)
						Loop 500 {
							pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-50 "|" windowY+2*windowHeight//3 "|100|" windowHeight//3)
							if (Gdip_ImageSearch(pBMScreen, bitmaps["dialog"], &pos, , , , , 10, , 3) != 1) {
								Gdip_DisposeImage(pBMScreen)
								break
							}
							Gdip_DisposeImage(pBMScreen)
							MouseMove windowX+windowWidth//2, windowY+2*windowHeight//3+SubStr(pos, InStr(pos, ",")+1)-15
							Click
							sleep 150
						}
						sleep 500
						gatherloot :=
						(
							dm_Walk(7, RightKey, FwdKey) "
							" dm_Walk(10, FwdKey) "
							" dm_Walk(10, FwdKey, RightKey) "
							" dm_Walk(7, BackKey) "
							" dm_Walk(2, RightKey) "
							" dm_Walk(3.75, BackKey) "
							" dm_Walk(3, LeftKey) "
							loop 4 {
							" dm_Walk(5, LeftKey) "
							" dm_Walk(1.5, BackKey) "
							" dm_Walk(5, RightKey) "
							" dm_Walk(1.5, BackKey) "
							}
							loop 2 {
							" dm_Walk(15, LeftKey) "
							" dm_Walk(1, FwdKey) "
							" dm_Walk(15, RightKey) "
							" dm_Walk(1, FwdKey) "
							}
							" dm_Walk(15, LeftKey) "
							loop 4 {
							" dm_Walk(1.5, FwdKey) "
							" dm_Walk(5, RightKey) "
							" dm_Walk(1.5, FwdKey) "
							" dm_Walk(5, LeftKey) "
							}"
						)
						dm_createWalk(gatherloot)
						KeyWait "F14", "D T5 L"
						KeyWait "F14", "T60 L"
						dm_endWalk()
						dm_SetStatus("Collected", "Wind Shrine")

						if (ShrineIndex%ShrineRot% != "Infinite")  {
							ShrineIndex%shrineRot%-- ;subtract from shrineindex for looping only if its a number
							MainGui["ShrineData" ShrineRot].Text := "(" ShrineAmount%ShrineRot% ") [" ((ShrineIndex%ShrineRot% = "Infinite") ? "∞" : ShrineIndex%ShrineRot%) "]"
							IniWrite ShrineIndex%ShrineRot%, "settings\dm_config.ini", "Shrine", "ShrineIndex" ShrineRot
						}
						ShrineRot := Mod(ShrineRot, 2) + 1 ; determine Shrinerot
						dm_ShrineRotation()

						break 2
					} else {
						MouseMove windowX+Floor(0.515*windowWidth)+157, WindowY+Floor(0.535*windowHeight)-45
						sleep 150
						click
						Gdip_DisposeImage(pBMScreen)
						if (A_Index = ((SubStr(Donation, 1, 1) = "=") ? 110 : 60)) {
							if (z = 2)
								dm_setStatus("Failed", "Wind shrine")
							break
						}
						sleep 100
					}
				}
			}
		}
		LastShrine := nowUnix()
		IniWrite LastShrine, "settings\dm_config.ini", "Shrine", "LastShrine"
		IniWrite ShrineRot, "settings\dm_config.ini", "Shrine", "ShrineRot"
	}
}
dm_ShrineRotation() {
	global ShrineRot, ShrineItem1, ShrineItem2, ShrineCheck, ShrineIndex1, ShrineIndex2
	loop {
		if ((ShrineItem%ShrineRot% != "None" && ShrineItem%ShrineRot% != "") && (ShrineIndex%ShrineRot% = "Infinite" || ShrineIndex%ShrineRot% > 0)) {
			ShrineCheck := 1
			IniWrite 1, "settings\dm_config.ini", "Shrine", "ShrineCheck"
			break
		} else {
			ShrineRot := Mod(ShrineRot, 2) + 1
			if (A_Index = 3) {
				if (ShrineCheck) {
					ShrineCheck := 0
					IniWrite 0, "settings\dm_config.ini", "Shrine", "ShrineCheck"
					dm_setStatus("Confirmed", "No more items to rotate through. Turning shrine off")
				}
				break
			}
		}
	}
}
dm_toAnyBooster(){	
	global LastBooster

	; prioritise coconut every 4 hours if enabled
	if((BoostChaserCheck && CoconutBoosterCheck && CoconutDisCheck) && (BoosterCooldown("coconut") && LastBoosterCheck()))
		dm_updateAction("Booster"), dm_toBooster("coconut")

	; other
	eligible := [], available := 0
	while(A_Index < 4 && (FieldBooster%A_Index%!="none" || QuestBlueBoost || QuestRedBoost))
	{
		i := A_Index
		for name in ["Red", "Blue", "Mountain"]
		{
			if (FieldBooster%i% = name) || ((name = "Red" || name = "Blue") && Quest%name%Boost)
			{
				loop 2
					if eligible.Length >= A_Index && eligible[A_Index][1] = name
						continue 2

				if BoosterCooldown(name) && LastBoosterCheck() 
					eligible.Push([name, "available"]), available++ 
				else
					eligible.Push([name, "unavailable"])
			}
		}
	}
	; ensure rotation through all available boosters, even if earlier one comes off cool-down
	if available > 0
	{
		loop 1 
		{
			if IsSet(LastBooster) 
			{
				loop eligible.Length
				{
					i := A_Index
					if eligible[i][1] = LastBooster 
					{
						loop eligible.Length
						{
							i := (i < eligible.Length) ? i+1 : 1
							if eligible[i][2] = "available"
							{
								next := eligible[i][1] 
								break 3
							}
						}
						break 
					}
				}
			}
			; otherwise default to first available, for session start and as failsafe
			loop eligible.Length 
				if eligible[A_Index][2] = "available" 
				{
					next := eligible[A_Index][1]
					break 2
				}
		}
		LastBooster := next	
		dm_updateAction("Booster"), dm_toBooster(next)
	}
	LastBoosterCheck() => ((nowUnix()-max(LastBlueBoost, LastRedBoost, LastMountainBoost, (BoostChaserCheck && CoconutBoosterCheck && CoconutDisCheck) ? LastCoconutDis : 1))>(FieldBoosterMins*60))
	BoosterCooldown(booster) => dm_ClaimReady(booster = "coconut" ? "CoconutDis" : booster "Boost")
}
dm_toBooster(location){
	global LastBlueBoost, LastRedBoost, LastMountainBoost, LastCoconutDis, RecentFBoost
	static blueBoosterFields:=["Pine Tree", "Bamboo", "Blue Flower", "Stump"], redBoosterFields:=["Rose", "Strawberry", "Mushroom", "Pepper"], mountainBoosterfields:=["Cactus", "Pumpkin", "Pineapple", "Spider", "Clover", "Dandelion", "Sunflower"], coconutBoosterfields:=["Coconut"]
	
	claim := (location = "coconut") ? "CoconutDis" : StrTitle(location) "Boost", dm_ClaimResult(claim, "")
	Loop 2 {
		dm_Reset(0)
		dm_setStatus("Traveling", ((location="Mountain") ? "Mountain Top Booster" : StrTitle(location) " Field Booster") . ((A_Index=2) ? " (Attempt 2)" : ""))
		(location="coconut") ? (dm_gotoCollect("coconutdis")) : (dm_gotoBooster(location))
		if (dm_imgSearch("e_button.png",30,"high")[1] = 0) {
			dm_SendInput "{" SC_E " down}"
			Sleep 100
			dm_SendInput "{" SC_E " up}"
			dm_ClaimDone(claim)
			Sleep 1000
			
			dm_createWalk((location = "mountain") ? dm_Walk(8, LeftKey) : (location = "red") ? dm_Walk(8, BackKey) : dm_Walk(8, RightKey))
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T10 L"
			dm_endWalk()
			if location = "red"
				dm_Move(2000*round(18/MoveSpeedNum, 3), FwdKey, RightKey) ; red needs additional steps to avoid the leaderboard area
			Loop 10 {
				for k,v in %location%BoosterFields {
					if dm_fieldBoostCheck(v, 1)
					{
						dm_setStatus("Boosted", v), RecentFBoost := v
						break 2
					}

				}
				
				sleep 200
				If A_Index = 10 
					dm_setStatus("Failed", "Could not find field boost!")
			} 
			break
		}
		else if dm_ClaimBlocked(claim)
			break
		else if (A_Index = 2)
			dm_ClaimEnd(claim)
	}
}

;;;;;;;;; START AFB
dm_AutoFieldBoost(fieldName){
	global FieldBooster, AFBrollingDice, AFBuseGlitter, AFBuseBooster, serverStart, AutoFieldBoostActive
		, FieldLastBoosted, FieldLastBoostedBy, FieldBoostStacks, AutoFieldBoostRefresh, AFBHoursLimitEnable
		, AFBHoursLimit, AFBFieldEnable, AFBDiceEnable, AFBGlitterEnable, MainGui, AFBGui
		, LastBlueBoost, LastRedBoost, LastMountainBoost

	if(not AutoFieldBoostActive)
		return
	if(AFBHoursLimitEnable && (nowUnix()-serverStart)>(AFBHoursLimit*60*60)){
		MainGui["AutoFieldBoostButton"].Text := "Auto Field Boost`n[OFF]"
		try AFBGui["AutoFieldBoostActive"].Value := 0
		IniWrite AutoFieldBoostActive := 0, "settings\dm_config.ini", "Boost", "AutoFieldBoostActive"
		return
	}

	if(not AFBrollingDice && ((nowUnix()-FieldLastBoosted)>(AutoFieldBoostRefresh*60) || (nowUnix()-FieldLastBoosted)<0)){ ;refresh period exceeded
		;check for field boost stack reset
		if((nowUnix()-FieldLastBoosted)>=(15*60)){ ;longer than 15 mins since last boost buff
			IniWrite FieldBoostStacks:=0, "settings\dm_config.ini", "Boost", "FieldBoostStacks"
			IniWrite FieldLastBoostedBy:="None", "settings\dm_config.ini", "Boost", "FieldLastBoostedBy"
		}
		;free booster first
		if(AFBFieldEnable){
			;determine which booster applies
			if((booster := FieldBooster[StrLower(fieldName)].booster)!="none") {
				boosterTimer := Last%booster%Boost
				if (nowUnix() - boosterTimer > 2700){
					AFBuseBooster:=1
				}
			}
		}
		;dice next
		if(AFBDiceEnable && not AFBrollingDice && (FieldLastBoostedBy="none" || FieldLastBoostedBy="glitter" || FieldLastBoostedBy="bbooster" || FieldLastBoostedBy="rbooster" || FieldLastBoostedBy="mbooster"
			|| (FieldLastBoostedBy="dice" && not AFBGlitterEnable))) {
			AFBrollingDice:=1
			dm_setStatus(0, "Boosting Field: Dice")
		}
		;glitter next
		if(AFBGlitterEnable && not AFBrollingDice && (FieldLastBoostedBy="none" || FieldLastBoostedBy="dice" || FieldLastBoostedBy="bbooster" || FieldLastBoostedBy="rbooster" || FieldLastBoostedBy="mbooster")) {
			dm_setStatus(0, "Boosting Field: Glitter")
			AFBuseGlitter:=1
		}

	} else { ;refresh period NOT exceeded
		return
	}
}
dm_fieldBoostCheck(fieldName, variant:=0){

	GetRobloxClientPos(hwnd:=GetRobloxHWND())
	; often called for one field after the other: they all look at the same picture of the buffs, as long as it is fresh
	static view := 0, taken := 0
	top := windowY + GetYOffset(hwnd) + 36
	if (!view || A_TickCount - taken > 250 || view.x != windowX || view.y != top || view.w != windowWidth)
		view := dm_Picture(windowX, top, windowWidth, 38), taken := A_TickCount
	pBMScreen := view.bitmap
	loop Floor(windowWidth/38) ; flooring because you won't have half of an icon
	{ 
		ico:=(A_Index-1)*38
		if (Gdip_ImageSearch(pBMScreen, bitmaps["boost"][StrReplace(fieldName, " ") variant],,ico,,ico+38,,(variant=1 || variant=0) ? 35 : 50)) ; testing tighter variation
		{ ; check with original 30 not 35
			p:=view.Color(ico+windowX, top+37)
			if ((p & 0xFF0000 >= 0xa60000) && (p & 0xFF0000 <= 0xcf0000)) ; a6b2b8-blackBG|cfdbe1-whiteBG
			&& ((p & 0x00FF00 >= 0x00b200) && (p & 0x00FF00 <= 0x00db00))
			&& ((p & 0x0000FF >= 0x0000b8) && (p & 0x0000FF <= 0x0000e1))
				continue ; winds: keep searching, winds and booster may both have boosted the field
			else if ((p & 0xFF0000 >= 0xb80000) && (p & 0xFF0000 <= 0xe10000)) ; b8a43a-blackBG|e1cd63-whiteBG
				&& ((p & 0x00FF00 >= 0x00a400) && (p & 0x00FF00 <= 0x00cd00))
				&& ((p & 0x0000FF >= 0x00003a) && (p & 0x0000FF <= 0x000063)) 
					return 1 ; booster
		}
	}
	return 0

}
dm_fieldBoostBooster(){
	global CurrentField, FieldBooster, AFBuseBooster, FieldLastBoosted, FieldBoostStacks, FieldLastBoostedBy, FieldNextBoostedBy, AFBFieldEnable, AFBDiceEnable, AFBGlitterEnable, FieldBoostStacks
	if (!AFBuseBooster)
		return
	AFBuseBooster:=0
	dm_setStatus(0, "Boosting Field: Booster")
	booster := FieldBooster[StrLower(CurrentField)].booster
	if(booster="blue") {
		boosterName:="bbooster"
		dm_toBooster("blue")
	}
	else if(booster="red") {
		boosterName:="rbooster"
		dm_toBooster("red")
	}
	else if(booster="mountain") {
		boosterName:="mbooster"
		dm_toBooster("mountain")
	}
	Sleep 5000
	;check if gathering field was boosted
	if(dm_fieldBoostCheck(CurrentField)) {
		dm_setStatus(0, "Field was Boosted: Booster")
		FieldLastBoosted:=nowUnix()
		FieldLastBoostedBy:=boosterName
		IniWrite FieldLastBoosted, "settings\dm_config.ini", "Boost", "FieldLastBoosted"
		IniWrite FieldLastBoostedBy, "settings\dm_config.ini", "Boost", "FieldLastBoostedBy"
		FieldBoostStacks:=FieldBoostStacks+FieldBooster[StrLower(CurrentField)].stacks
		IniWrite FieldBoostStacks, "settings\dm_config.ini", "Boost", "FieldBoostStacks"
		if(FieldBoostStacks>4)
			return
	}
	;determine next boost item
	;is it dice?
	if(AFBDiceEnable && (FieldLastBoostedBy="bbooster" || FieldLastBoostedBy="rbooster" || FieldLastBoostedBy="mbooster"|| FieldLastBoostedBy="glitter" || (FieldLastBoostedBy="dice" && not AFBGlitterEnable))) {
		FieldNextBoostedBy:="dice"
		IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
	}
	;is it glitter?
	else if(AFBGlitterEnable && (FieldLastBoostedBy="dice" || ((FieldLastBoostedBy="bbooster" || FieldLastBoostedBy="rbooster" || FieldLastBoostedBy="mbooster")|| not AFBDiceEnable) || (FieldLastBoostedBy="glitter" && not AFBDiceEnable))) {
		FieldNextBoostedBy:="glitter"
		IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
	}
	;is it booster?
	else if(AFBFieldEnable && not AFBDiceEnable && not AFBGlitterEnable) {
		FieldNextBoostedBy:=boosterName
		IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
	}
}
dm_fieldBoostDice(){
	global AFBrollingDice, AFBdiceUsed, AFBDiceLimit, AFBDiceLimitEnable, CurrentField, FieldBooster, boostTimer
		, FieldLastBoosted, FieldLastBoostedBy, FieldNextBoostedBy, FieldBoostStacks, AutoFieldBoostRefresh
		, AFBFieldEnable, AFBDiceEnable, AFBGlitterEnable, AFBDiceHotbar, MainGui, AFBGui
	if(not dm_fieldBoostCheck(CurrentField)) {
		send "{sc00" AFBDiceHotbar+1 "}"
		AFBdiceUsed:=AFBdiceUsed+1
		IniWrite AFBdiceUsed, "settings\dm_config.ini", "Boost", "AFBdiceUsed"
		if(AFBDiceLimitEnable && AFBdiceUsed >= AFBDiceLimit) {
			AFBrollingDice:=0
			try AFBGui["AFBDiceEnable"].Value := 0
			IniWrite AFBDiceEnable := 0, "settings\dm_config.ini", "Boost", "AFBDiceEnable"
		}
		if(not AFBGlitterEnable and not AFBDiceEnable){
			try AFBGui["AutoFieldBoostActive"].Value := 0
			MainGui["AutoFieldBoostButton"].Text := "Auto Field Boost`n[OFF]"
			IniWrite AutoFieldBoostActive := 0, "settings\dm_config.ini", "Boost", "AutoFieldBoostActive"
		}
	} else {
		AFBrollingDice:=0
		dm_setStatus(0, "Field was Boosted: Dice")
		if(FieldLastBoostedBy!="dice" || FieldBoostStacks=0) {
			FieldBoostStacks:=FieldBoostStacks+1
			FieldLastBoostedBy:="dice"
			IniWrite FieldLastBoostedBy, "settings\dm_config.ini", "Boost", "FieldLastBoostedBy"
			IniWrite FieldBoostStacks, "settings\dm_config.ini", "Boost", "FieldBoostStacks"
		}
		FieldLastBoosted:=nowUnix()
		IniWrite FieldLastBoosted, "settings\dm_config.ini", "Boost", "FieldLastBoosted"
		;determine next boost item
		;is it booster?
		booster := FieldBooster[StrLower(CurrentField)].booster
		if(booster="blue") {
			boosterName:="bbooster"
			boostTimer := LastBlueBoost
		}
		else if(booster="red") {
			boosterName:="rbooster"
			boostTimer := LastRedBoost
		}
		else if(booster="mountain") {
			boosterName:="mbooster"
			boostTimer := LastMountainBoost
		}
		if(AFBFieldEnable && (nowUnix()-boostTimer)>(3600-AutoFieldBoostRefresh*60)) {
			FieldNextBoostedBy:=boosterName
			IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
		}
		;is it glitter?
		else if(AFBGlitterEnable) {
			FieldNextBoostedBy:="glitter"
			IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
		}
		;is it dice?
		else if(not AFBGlitterEnable) {
			FieldNextBoostedBy:="dice"
			IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
		}
	}
}
dm_fieldBoostGlitter(){
	global AFBuseGlitter, AFBglitterUsed, CurrentField, FieldBooster, boostTimer, FieldLastBoosted, FieldLastBoostedBy, FieldNextBoostedBy, FieldBoostStacks
		, AutoFieldBoostRefresh, AFBFieldEnable, AFBDiceEnable, AFBGlitterEnable, AFBdiceHotbar, AFBGlitterHotbar, AFBGlitterLimit, AFBGlitterLimitEnable
	if(not AFBuseGlitter)
		return
	send "{sc00" AFBGlitterHotbar+1 "}"
	Sleep 2000
	;check if gathering field was boosted
	if(dm_fieldBoostCheck(CurrentField)) {
		dm_setStatus(0, "Field was Boosted: Glitter")
		AFBglitterUsed:=AFBglitterUsed+1
		IniWrite AFBglitterUsed, "settings\dm_config.ini", "Boost", "AFBglitterUsed"
		if(AFBGlitterLimitEnable && AFBglitterUsed >= AFBglitterLimit) {
			try AFBGui["AFBGlitterEnable"].Value := 0
			IniWrite AFBGlitterEnable := 0, "settings\dm_config.ini", "Boost", "AFBGlitterEnable"
		}
		if(not AFBGlitterEnable and not AFBDiceEnable){
			try AFBGui["AutoFieldBoostActive"].Value := 0
			MainGui["AutoFieldBoostButton"].Text := "Auto Field Boost`n[OFF]"
			IniWrite AutoFieldBoostActive := 0, "settings\dm_config.ini", "Boost", "AutoFieldBoostActive"
		}
		AFBuseGlitter:=0
		FieldLastBoosted:=nowUnix()
		FieldLastBoostedBy:="glitter"
		IniWrite FieldLastBoosted, "settings\dm_config.ini", "Boost", "FieldLastBoosted"
		IniWrite FieldLastBoostedBy, "settings\dm_config.ini", "Boost", "FieldLastBoostedBy"
		FieldBoostStacks:=FieldBoostStacks+1
		IniWrite FieldBoostStacks, "settings\dm_config.ini", "Boost", "FieldBoostStacks"
		;determine next boost item
		;is it booster?
		booster := FieldBooster[StrLower(CurrentField)].booster
		if(booster="blue") {
			boosterName:="bbooster"
			boostTimer := LastBlueBoost
		}
		else if(booster="red") {
			boosterName:="rbooster"
			boostTimer := LastRedBoost
		}
		else if(booster="mountain") {
			boosterName:="mbooster"
			boostTimer := LastMountainBoost
		}
		if(AFBFieldEnable && (nowUnix()-boostTimer)>(3600-AutoFieldBoostRefresh*60)) {
			FieldNextBoostedBy:=boosterName
			IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
		}
		;is it dice?
		else if(AFBDiceEnable) {
			FieldNextBoostedBy:="dice"
			IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
		}
		;is it glitter?
		else if(not AFBDiceEnable) {
			FieldNextBoostedBy:="glitter"
			IniWrite FieldNextBoostedBy, "settings\dm_config.ini", "Boost", "FieldNextBoostedBy"
		}

	}
}
;;;;;;;;; END AFB

;//todo: pending rewrite! health detection bugs, generally inefficient
