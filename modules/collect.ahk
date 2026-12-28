/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_Collect(){
	global GatherFieldBoostedStart, LastGlitter, resetTime

	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt())
		return

	;MACHINES
	dm_Clock()
	dm_Blender()
	dm_RoboPass()

	;DISPENSERS
	dm_HoneyDis() ; goes on to the Ant Pass when that is ready too
	dm_Ant()
	dm_TreatDis()
	dm_BlueberryDis()
	dm_StrawberryDis()
	dm_CoconutDis()
	dm_GlueDis()
	dm_RoyalJellyDis()

	;BEESMAS
	if beesmasActive {
		dm_Stockings()
		dm_Feast()
		dm_GingerbreadHouse()
		dm_SnowMachine()
		dm_Candles()
		dm_Samovar()
		dm_LidArt()
		dm_GummyBeacon()
		dm_RBPDelevel()
		dm_MemoryMatch("Winter")
		if dm_ClaimDue("Wreath") ; not only on a walk home: its path starts at the hive
			dm_Reset(), dm_Wreath()
	}

	;MEMORY MATCH
	dm_MemoryMatch("Normal")
	dm_MemoryMatch("Mega")
	dm_MemoryMatch("Extreme")

	;OTHER
	dm_Honeystorm()
	dm_HoneyLB()
	dm_StickerPrinter()
}
dm_Clock(){
	global ClockCheck, LastClock
	if dm_ClaimStart("Clock") { ;1 hour
		hwnd := GetRobloxHWND()
		offsetY := GetYOffset(hwnd)
		GetRobloxClientPos(hwnd)
		dm_updateAction("Collect")

		Loop 2 {
			dm_Reset()
			dm_setStatus("Traveling", "Wealth Clock" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("clock")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("Clock")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("Clock")) {
				Sleep 500
				dm_setStatus("Collected", "Wealth Clock")
				break
			}
		}

		dm_ClaimEnd("Clock")
		if (beesmasActive && dm_ClaimResult("Clock") != "" && dm_ClaimDue("Stockings", 20)) ; from the clock, so only if it got there
			dm_Stockings(1)
		else if (dm_ClaimResult("Clock") = "claimed")
			dm_TripNext("clock")
	}
}
dm_Blender(){
	global BlenderCheck, BlenderRot, LastBlenderRot, BlenderEnd, TimerInterval
	, BlenderIndex1, BlenderIndex2, BlenderIndex3
	, BlenderItem1, BlenderItem2, BlenderItem3
	, BlenderTime1, BlenderTime2, BlenderTime3
	, BlenderAmount1, BlenderAmount2, BlenderAmount3
	, BlenderCount1, BlenderCount2, BlenderCount3

	dm_BlenderRotation()
	TimeForBlender := BlenderTime%LastBlenderRot% - TimerInterval ; due to BlenderTime being calcuted with TimerInterval integrated to fix that we simply subtract it before

	if (BlenderCheck && (nowUnix() - TimeForBlender) > TimerInterval) {
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			z := A_Index ;Set variable for fail safe
			dm_Reset()
			dm_setStatus("Traveling", "Blender" ((A_Index > 1) ? " (Attempt 2)" : ""))
			dm_gotoCollect("Blender")

			searchRet := dm_imgSearch("e_button.png", 30, "high")
			if (searchRet[1] && dm_OnCooldown()) ; found, but not ready yet
				break
			If (searchRet[1] = 0) {
				dm_SendInput "{" SC_E " down}"
				Sleep 100
				dm_SendInput "{" SC_E " up}"
				Sleep 500

				SearchX := windowX+windowWidth//2 - 275, SearchY := windowY+Floor(0.48*windowHeight) - 220, BlenderSS := Gdip_BitmapFromScreen(SearchX "|" SearchY "|550|400")

				if (Gdip_ImageSearch(BlenderSS, bitmaps["CancelCraft"], , , , , , 2, , 7) > 0) {
					MouseMove windowX+windowWidth//2 + 230, windowY+Floor(0.48*windowHeight) + 130 ; click cancel button
					Sleep 150
					Click
				}

				if (!BlenderEnd && Gdip_ImageSearch(BlenderSS, bitmaps["EndCraftR"], , , , , , 3, , 6) > 0)
				{
					dm_setStatus("Confirmed", "Blender is already in use")
					MouseMove windowX+windowwidth//2 - 250, windowY+Floor(0.48*windowHeight) - 200
					Gdip_disposeimage(BlenderSS) ;Close GUI and dispose of bitmap
					Sleep 150
					Click
					break
				} else if (BlenderEnd && Gdip_ImageSearch(BlenderSS, bitmaps["EndCraftR"], , , , , , 3, , 6) > 0) {
					IniWrite 0, "settings\dm_config.ini", "Blender", "BlenderEnd"
					BlenderEnd := 0
					MouseMove windowX+windowWidth//2 - 120, windowY+Floor(0.48*windowHeight) + 120 ; close red craft button
					Sleep 150
					Click
				}

				if (Gdip_ImageSearch(BlenderSS, bitmaps["EndCraftG"], , , , , , 4, , 6) > 0) {
					MouseMove windowX+WindowWidth//2 - 120, windowY+Floor(0.48*windowHeight) + 120 ; close green craft button
					Sleep 150
					Click
				}
				gdip_disposeimage(BlenderSS)
				Sleep 800
				loop
				{
					BlenderSS := Gdip_BitmapFromScreen(SearchX "|" SearchY "|170|245")

					Blender := %("BlenderItem" BlenderRot)%
					BlenderIMG := Blender "B"

					if (Gdip_ImageSearch(BlenderSS, bitmaps[BlenderIMG], , , , , , 2, , 4) > 0 || dm_BlenderShows(Blender)) ; its picture, or its name
					{
						gdip_disposeimage(BlenderSS)  ; Dispose of the bitmap
						Sleep 200
						BlenderSS := Gdip_BitmapFromScreen(SearchX "|" SearchY "|553|400")
						if (Gdip_ImageSearch(BlenderSS, bitmaps["NoItems"], , , , , , 2) > 0) {
							BlenderItem%BlenderRot% := "None", BlenderAmount%BlenderRot% := 0, BlenderIndex%BlenderRot% := 1, BlenderTime%BlenderRot% := 0

							IniWrite "None", "settings\dm_config.ini", "Blender", "BlenderItem" BlenderRot
							IniWrite 0, "settings\dm_config.ini", "Blender", "BlenderAmount" BlenderRot
							IniWrite 1, "settings\dm_config.ini", "Blender", "BlenderIndex" BlenderRot
							IniWrite 0, "settings\dm_config.ini", "Blender", "BlenderTime" BlenderRot

							MainGui["BlenderAdd" BlenderRot].Text := ((BlenderItem%BlenderRot% = "None" || BlenderItem%BlenderRot% = "") ? "Add" : "Clear")
							MainGui["BlenderData" BlenderRot].Text := "(" BlenderAmount%BlenderRot% ") [" ((BlenderIndex%BlenderRot% = "Infinite") ? "∞" : BlenderIndex%BlenderRot%) "]"

							MainGui["BlenderItem" BlenderRot "Picture"].Value := ""
							gdip_disposeimage(BlenderSS)
							dm_BlenderRotation()
							if !(BlenderCheck)
								break 2
							break
						}
						gdip_disposeimage(BlenderSS)
						MouseMove windowX+windowWidth//2, windowY+Floor(0.48*windowHeight) + 130 ;Open item menu
						Sleep 150
						click
						Sleep 150
						MouseMove windowX+windowWidth//2 - 60, windowY+Floor(0.48*windowHeight) + 140 ;Add more of x item
						Sleep 150
						While (A_Index < BlenderAmount%BlenderRot%) {
							Click
							Sleep 30
						}
						Sleep 200
						IniWrite 0, "settings\dm_config.ini", "Blender", "BlenderCount" LastBlenderRot ; reset GUI counter

						dm_setStatus("Collected", "Blender")

						BlenderTime%BlenderRot% := BlenderAmount%BlenderRot% * 300 ;calculate first time variable
						BlenderTimeTemp := BlenderTime%BlenderRot% ;set up a temporary varible to hold time
						TempBlenderRot := BlenderRot ; save a temporary rotation holder

						BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add nowunix for time after temporoary varible has been created
						IniWrite BlenderTime%TempBlenderRot%, "settings\dm_config.ini", "Blender", "BlenderTime" TempBlenderRot ; save timer to config

						loop {
							TempBlenderRot := Mod(TempBlenderRot, 3) + 1
							if (TempBlenderRot = BlenderRot) ;makes sure it doesnt do the already calculated time again
								break

							if ((BlenderIndex%TempBlenderRot% = "Infinite" || BlenderIndex%TempBlenderRot% > 0) && (BlenderItem%TempBlenderRot% != "None" && BlenderItem%TempBlenderRot% != "")) { ;start time calculation process
								BlenderTime%TempBlenderRot% := (BlenderAmount%TempBlenderRot% * 300) + BlenderTimeTemp ;add previous time to this one after to show time until its done
								BlenderTimeTemp := BlenderTime%TempBlenderRot% ;create a new temp for next
								BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add now unix to it for the counter
								IniWrite BlenderTime%TempBlenderRot%, "settings\dm_config.ini", "Blender", "BlenderTime" TempBlenderRot ;save the value to the config for GUI use and Remote control
							}
						}
						TimerInterval := BlenderAmount%BlenderRot% * 300 ;set up time
						IniWrite BlenderRot, "settings\dm_config.ini", "Blender", "LastBlenderRot" ; define this for GUI and to reset counter as used above

						BlenderRot := Mod(BlenderRot, 3) + 1
						dm_BlenderRotation()
						if (BlenderIndex%BlenderRot% != "Infinite") {
							BlenderIndex%BlenderRot%-- ;subtract from blenderindex for looping only if its a number
							MainGui["BlenderData" BlenderRot].Text := "(" BlenderAmount%BlenderRot% ") [" ((BlenderIndex%BlenderRot% = "Infinite") ? "∞" : BlenderIndex%BlenderRot%) "]"
							IniWrite BlenderIndex%BlenderRot%, "settings\dm_config.ini", "Blender", "BlenderIndex" BlenderRot
						}
						Sleep 100
						MouseMove windowX+windowWidth//2 + 70, windowY+Floor(0.48*windowHeight) + 130 ;Click Confirm
						Sleep 150
						Click
						Sleep 100
						MouseMove windowX+windowWidth//2 - 250, windowY+Floor(0.48*windowHeight) - 200 ;Close GUI
						Sleep 150
						Click
						break 2
					} else {
						Sleep 50
						MouseMove windowX+windowWidth//2 + 230, windowY+Floor(0.48*windowHeight) + 110 ;not found go next item
						Sleep 150
						Click
						Sleep 100
						if (A_Index = 60) {
							if (z = 2) {
								dm_setStatus("Failed", "Blender")
								MouseMove windowX+windowWidth//2 - 250, windowY+Floor(0.48*windowHeight) - 200 ;Close GUI
								Sleep 150
								Click

								BlenderTime%BlenderRot% := BlenderAmount%BlenderRot% * 300 ;calculate first time variable
								BlenderTimeTemp := BlenderTime%BlenderRot% ;set up a temporary varible to hold time
								TempBlenderRot := BlenderRot ; save a temporary rotation holder

								BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add nowunix for time after temporoary varible has been created
								IniWrite BlenderTime%TempBlenderRot%, "settings\dm_config.ini", "Blender", "BlenderTime" TempBlenderRot ; save timer to config

								loop {
									TempBlenderRot := Mod(TempBlenderRot, 3) + 1
									if (TempBlenderRot = BlenderRot) ;makes sure it doesnt do the already calculated time again
										break

									if ((BlenderIndex%TempBlenderRot% = "Infinite" || BlenderIndex%TempBlenderRot% > 0) && (BlenderItem%TempBlenderRot% != "None" && BlenderItem%TempBlenderRot% != "")) { ;start time calculation process
										BlenderTime%TempBlenderRot% := (BlenderAmount%TempBlenderRot% * 300) + BlenderTimeTemp ;add previous time to this one after to show time until its done
										BlenderTimeTemp := BlenderTime%TempBlenderRot% ;create a new temp for next
										BlenderTime%TempBlenderRot% := BlenderTime%TempBlenderRot% + nowUnix() ;add now unix to it for the counter
										IniWrite BlenderTime%TempBlenderRot%, "settings\dm_config.ini", "Blender", "BlenderTime" TempBlenderRot ;save the value to the config for GUI use and Remote control
									}
								}
							}
							break
						}
					}
				}
			}
		}
		IniWrite TimerInterval, "settings\dm_config.ini", "Blender", "TimerInterval"
		IniWrite BlenderRot, "settings\dm_config.ini", "Blender", "BlenderRot"
		IniWrite BlenderIndex%BlenderRot%, "settings\dm_config.ini", "Blender", "BlenderIndex" BlenderRot
	}
}
dm_BlenderRotation() {
	global BlenderRot, BlenderItem1, BlenderItem2, BlenderItem3, BlenderIndex1, BlenderIndex2, BlenderIndex3, BlenderCheck
	loop {
		if ((BlenderIndex%BlenderRot% = "Infinite" || BlenderIndex%BlenderRot% > 0) && (BlenderItem%BlenderRot% != "None" && BlenderItem%BlenderRot% != "")) {
			BlenderCheck := 1
			IniWrite BlenderCheck, "settings\dm_config.ini", "Blender", "BlenderCheck"
			break
		} else {
			BlenderRot := Mod(BlenderRot, 3) + 1
			if (A_Index = 4) {
				if (BlenderCheck) {
					BlenderCheck := 0
					IniWrite BlenderCheck, "settings\dm_config.ini", "Blender", "BlenderCheck"
					dm_setStatus("Confirmed", "No more items to rotate through. Turning blender off")
				}
				break
			}
		}
	}
}
; what the red sign at a pass dispenser says: "full" (You Already Have 10 or More Ant Passes), "wait" (Use the Free Ant Pass Dispenser (1:06:28)) or "".
; The picture for "full" is only the beginning of "Already" and also fits "Ant", so the words decide when they can be read
dm_PassSign(pBMScreen) {
	full := (Gdip_ImageSearch(pBMScreen, bitmaps["passfull"], , , , , , 2, , 2) = 1)
	wait := (Gdip_ImageSearch(pBMScreen, bitmaps["passcooldown"], , , , , , 2, , 2) = 1)
	if !(full || wait || dm_SignRed())
		return ""
	for look in [[3, 1], [2, 1], [3, 0], [2, 0]]
	{
		text := dm_SignText(, look*)
		if (text ~= "i)already|or\s?more")
			return "full"
		if (text ~= "i)dispens|use\s?the|\bfree\b|\d\s?:\s?\d\d")
			return "wait"
	}
	return full ? "full" : wait ? "wait" : ""
}
dm_Ant() { ;collect Ant Pass then do Challenge
	global AntPassCheck, AntPassBuyCheck, AntPassAction, QuestAnt, LastAntPass
	global AntPassNum

	free := dm_ClaimStart("AntPass")
	if (free || (QuestAnt && ((AntPassNum>0) || (AntPassBuyCheck = 1)))) { ; the free pass, or an ant quest
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_TripReset("antpass", 1, (QuestAnt || (AntPassAction = "challenge")) ? 20000 : 2000)
			dm_setStatus("Traveling", (QuestAnt ? "Ant Challenge" : ("Ant " . AntPassAction)) ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect(dm_TripPath("antpass"))

			if (dm_imgSearch("e_button.png",30,"high")[1] = 0 && dm_ClaimPress("AntPass")) {
				dm_setStatus("Collected", "Ant Pass")
				if (++AntPassNum >= 10 && AntPassAction != "challenge")
					dm_ClaimFull("AntPass")
				break
			}
			else {
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
				if ((sign := dm_PassSign(pBMScreen)) = "full") {
					(AntPassNum < 10) && dm_setStatus("Confirmed", "10/10 Ant Passes")
					AntPassNum:=10, (AntPassAction = "challenge") ? dm_ClaimResult("AntPass", "wait") : dm_ClaimFull("AntPass")
					Gdip_DisposeImage(pBMScreen)
					break
				}
				if (sign = "wait" && dm_ClaimBlocked("AntPass")) {
					Gdip_DisposeImage(pBMScreen)
					break
				}
				Gdip_DisposeImage(pBMScreen)
			}
		}

		if free
			dm_ClaimEnd("AntPass")

		;do ant challenge
		if(QuestAnt || AntPassAction="challenge"){
			QuestAnt:=0
			movement :=
			(
			dm_Walk(12, FwdKey, RightKey) '
			' dm_Walk(4, FwdKey)
			)
			dm_createWalk(movement)
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T30 L"
			dm_endWalk()
			Sleep 500
			Loop 2 {
				If (dm_imgSearch("e_button.png",30,"high")[1] = 0) {
					dm_SendInput "{" SC_E " down}"
					Sleep 100
					dm_SendInput "{" SC_E " up}"
					--AntPassNum, dm_ClaimWaitClear("AntPass") ; there is room for a pass again
					dm_setStatus("Attacking", "Ant Challenge")
					Sleep 500
					send "{" SC_1 "}"
					movement :=
					(
					dm_Walk(9, BackKey) "
					" dm_Walk(3, RightKey, FwdKey) "
					" dm_Walk(1, FwdKey)
					)
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T30 L"
					dm_endWalk()
					click "down"
					loop 300 {
						if (Mod(A_Index, 10) = 1)
							PostSubmacroMessage("background", 0x5554, 1, nowUnix())
						if dm_AmuletPrompt(1, "Ant") {
							MouseMove windowX+350, windowY+offsetY+100
							break 2
						}
						sleep 1000
					}
					click "up"
				}
				else {
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
					if (Gdip_ImageSearch(pBMScreen, bitmaps["passnone"], , , , , , 2, , 2) = 1) {
						Gdip_DisposeImage(pBMScreen)
						AntPassNum:=0
						if ((AntPassBuyCheck = 1) && (A_Index = 1)) {
							movement :=
							(
							dm_Walk(6, LeftKey) "
							" dm_Walk(10, BackKey, LeftKey)
							)
							dm_createWalk(movement)
							KeyWait "F14", "D T5 L"
							KeyWait "F14", "T30 L"
							dm_endWalk()
							Sleep 200

							If (dm_imgSearch("e_button.png",30,"high")[1] = 0) {
								dm_SendInput "{" SC_E " down}"
								Sleep 100
								dm_SendInput "{" SC_E " up}"
								Sleep 500
								dm_setStatus("Bought", "Ant Pass")
								++AntPassNum
							} else {
								dm_setStatus("Aborting", "Cannot buy Ant Pass")
								break
							}

							movement :=
							(
							dm_Walk(10, FwdKey, RightKey) "
							" dm_Walk(6, RightKey)
							)
							dm_createWalk(movement)
							KeyWait "F14", "D T5 L"
							KeyWait "F14", "T30 L"
							dm_endWalk()
							Sleep 200
							continue
						} else {
							dm_setStatus("Aborting", "No Ant Pass in Inventory")
							break
						}
					}
					Gdip_DisposeImage(pBMScreen)
				}
			}
		}
	}
}
dm_RoboPass(){
	global RoboPassCheck, LastRoboPass
	global RoboPassNum

	if dm_ClaimStart("RoboPass") {
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Robo Pass" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("robopass")

			if (dm_imgSearch("e_button.png",30,"high")[1] = 0 && dm_ClaimPress("RoboPass")) {
				dm_setStatus("Collected", "Robo Pass")
				if (++RoboPassNum >= 10)
					dm_ClaimFull("RoboPass")
				break
			}
			else {
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
				if ((sign := dm_PassSign(pBMScreen)) = "full") {
					(RoboPassNum < 10) && dm_setStatus("Confirmed", "10/10 Robo Passes")
					RoboPassNum:=10, dm_ClaimFull("RoboPass")
					Gdip_DisposeImage(pBMScreen)
					break
				}
				if (sign = "wait" && dm_ClaimBlocked("RoboPass")) {
					Gdip_DisposeImage(pBMScreen)
					break
				}
				Gdip_DisposeImage(pBMScreen)
			}
		}
		dm_ClaimEnd("RoboPass")
	}
}
dm_HoneyDis(){
	global HoneyDisCheck, LastHoneyDis
	there := 0
	if dm_ClaimStart("HoneyDis") { ;1 hour
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Honey Dispenser" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("honeydis")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			; the walk may stop a few tiles short, or in front of the platform when it began away from the hive: go on to the left up
			; to the shop's wall, then ahead and right over the platform, until the prompt shows
			for keys in [[LeftKey], [FwdKey, RightKey]]
			{
				if (!searchRet[1] || dm_OnCooldown(0, 1))
					break
				n := A_TickCount
				for key in keys
					dm_SendInput "{" key " down}"
				while (searchRet[1] && (A_TickCount - n < 1200) && !dm_OnCooldown(0, 1))
					searchRet := dm_imgSearch("e_button.png",30,"high")
				for key in keys
					dm_SendInput "{" key " up}"
				Sleep 300
				searchRet := dm_imgSearch("e_button.png",30,"high")
			}
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("HoneyDis")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("HoneyDis")) {
				Sleep 500
				dm_setStatus("Collected", "Honey Dispenser"), there := 1
				break
			}
		}
		dm_ClaimEnd("HoneyDis")
		if there
			dm_TripNext("honeydis")
	}
}
dm_TreatDis(){
	global TreatDisCheck, LastTreatDis
	there := 0
	if dm_ClaimStart("TreatDis") { ;1 hour
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Treat Dispenser" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("treatdis")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("TreatDis")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("TreatDis")) {
				Sleep 500
				dm_setStatus("Collected", "Treat Dispenser"), there := 1
				break
			}
		}
		dm_ClaimEnd("TreatDis")
		if there
			dm_TripNext("treatdis")
	}
}
dm_BlueberryDis(){
	global BlueberryDisCheck, LastBlueberryDis
	if dm_ClaimStart("BlueberryDis") { ;4 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_TripReset("blueberrydis")
			dm_setStatus("Traveling", "Blueberry Dispenser" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect(dm_TripPath("blueberrydis"))

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("BlueberryDis")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("BlueberryDis")) {
				sleep 500
				dm_setStatus("Collected", "Blueberry Dispenser")
				break
			}
		}
		dm_ClaimEnd("BlueberryDis")
		if (dm_ClaimResult("BlueberryDis") = "claimed")
			dm_TripNext("blueberrydis")
	}
}
dm_StrawberryDis(){
	global StrawberryDisCheck, LastStrawberryDis
	early := (TripFrom = "blueberrydis") ? 30 : 0 ; from the other dispenser it's worth leaving a moment too soon
	if dm_ClaimStart("StrawberryDis", early) { ;4 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_TripReset("strawberrydis")
			dm_setStatus("Traveling", "Strawberry Dispenser" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect(dm_TripPath("strawberrydis"))
			while (early && A_Index <= 30 && dm_OnCooldown(0, 1))
				Sleep 1000

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("StrawberryDis")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("StrawberryDis")) {
				sleep 500
				dm_setStatus("Collected", "Strawberry Dispenser")
				break
			}
		}
		dm_ClaimEnd("StrawberryDis")
	}
}
dm_CoconutDis(){
	global CoconutDisCheck, LastCoconutDis, CoconutBoosterCheck, BoostChaserCheck, youDied
	if (!(CoconutBoosterCheck && BoostChaserCheck) && dm_ClaimStart("CoconutDis")) { ;4 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Coconut Dispenser" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("coconutdis")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("CoconutDis")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("CoconutDis")) {
				sleep 500
				dm_setStatus("Collected", "Coconut Dispenser")
				break
			}
			if youDied { ; the Coconut Crab is there. It would only happen again
				dm_setStatus("Failed", "Coconut Dispenser: the Coconut Crab is there")
				break
			}
		}
		dm_ClaimEnd("CoconutDis")
	}
}
dm_GlueDis(){
	global GlueDisCheck, LastGlueDis
	if dm_ClaimStart("GlueDis") { ;22 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_OpenMenu("itemmenu")

			dm_setStatus("Traveling", "Glue Dispenser" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("gluedis", 0) ; do not wait for end

			;locate gumdrops
			if ((gumdropPos := dm_InventorySearch("gumdrops")) = 0) { ;~ new function
				dm_OpenMenu()
				continue
			}
			MouseMove windowX+gumdropPos[1], windowY+gumdropPos[2]
			KeyWait "F14", "T120 L"
			dm_endWalk()

			dm_Drag(windowX+gumdropPos[1], windowY+gumdropPos[2], windowX+(windowWidth//2), windowY+(windowHeight//2), 5)
			;close inventory
			dm_OpenMenu()
			Sleep 500
			;inside gummy lair
			movement := dm_Walk(6, FwdKey)
			dm_createWalk(movement)
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T20 L"
			dm_endWalk()
			Sleep 500
			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("GlueDis")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("GlueDis")) {
				Sleep 1000
				dm_setStatus("Collected", "Glue Dispenser")
				break
			}
		}
		dm_ClaimEnd("GlueDis")
	}
}
dm_RoyalJellyDis(){
	global RoyalJellyDisCheck, LastRoyalJellyDis
	if (MoveMethod != "Walk" && dm_ClaimStart("RoyalJellyDis")) { ;22 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Royal Jelly Dispenser" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("royaljellydis")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("RoyalJellyDis")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("RoyalJellyDis")) {
				Sleep 500
				dm_setStatus("Collected", "Royal Jelly Dispenser")
				sleep 10000
				break
			}
		}
		dm_ClaimEnd("RoyalJellyDis")
	}
}
dm_Wreath(){
	global LastWreath, WreathCheck, HiveConfirmed
	if dm_ClaimStart("Wreath") {
		dm_setStatus("Traveling", "Honey Wreath")
		dm_gotoCollect("wreath")

		searchRet := dm_imgSearch("e_button.png",30,"high")
		if (searchRet[1] = 0 && dm_ClaimPress("Wreath")) {
			Sleep 4000

			;loot
			movement :=
			(
			dm_Walk(1, BackKey) "
			" dm_Walk(4.5, BackKey, LeftKey) "
			" dm_Walk(1, LeftKey) "
			Loop 3 {
				" dm_Walk(6, FwdKey) "
				" dm_Walk(1.25, RightKey) "
				" dm_Walk(6, BackKey) "
				" dm_Walk(1.25, RightKey) "
			}
			" dm_Walk(6, FwdKey)
			)
			dm_createWalk(movement)
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T60 L"
			dm_endWalk()

			dm_setStatus("Collected", "Honey Wreath")
		}
		else if !dm_ClaimBlocked("Wreath")
			dm_ClaimEnd("Wreath")
		HiveConfirmed := 0 ; the next trip starts with a reset: the walk back got stuck behind the wreath now and then
	}
}
dm_Stockings(fromClock:=0){
	global StockingsCheck, LastStockings
	if dm_ClaimStart("Stockings", fromClock ? 20 : 0) { ;1 hour
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			if (fromClock && (A_Index = 1)) {
				Sleep 500
				dm_setStatus("Traveling", "Stockings (Clock)")

				movement :=
				(
				'
				Send "{' FwdKey ' down}"
				Walk(6.5)
				Send "{' SC_Space ' down}"
				Sleep 100
				Send "{' SC_Space ' up}"
				Walk(6.5)
				Send "{' FwdKey ' up}"
				' dm_Walk(24.5, RightKey) '
				' dm_Walk(3, FwdKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()
			} else {
				dm_Reset()
				dm_setStatus("Traveling", "Stockings" ((A_Index > 1) ? " (Attempt 2)" : ""))

				dm_gotoCollect("stockings")
			}

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("Stockings")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("Stockings")) {
				Sleep 500

				movement :=
				(
				dm_Walk(8, FwdKey) '
				' dm_Walk(2.5, BackKey) '
				' dm_Walk(3, RightKey) '
				Send "{' SC_Space ' down}"
				HyperSleep(500)
				Send "{' SC_Space ' up}"
				DllCall("GetSystemTimeAsFileTime", "int64p", &s:=0)
				' dm_Walk(3, RightKey) '
				DllCall("GetSystemTimeAsFileTime", "int64p", &t:=0)
				Sleep 600-(t-s)//10000
				' dm_Walk(9, LeftKey) '
				Send "{' SC_Space ' down}"
				HyperSleep(500)
				Send "{' SC_Space ' up}"
				DllCall("GetSystemTimeAsFileTime", "int64p", &s:=0)
				' dm_Walk(3, LeftKey) '
				DllCall("GetSystemTimeAsFileTime", "int64p", &t:=0)
				Sleep 600-(t-s)//10000
				' dm_Walk(6, RightKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()

				dm_setStatus("Collected", "Stockings")
				break
			}
		}
		dm_ClaimEnd("Stockings")
	}
}
dm_Feast(){ ; Beesmas Feast
	global FeastCheck, LastFeast
	if dm_ClaimStart("Feast") { ;1.5 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Beesmas Feast" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("feast")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("Feast")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("Feast")) {
				Sleep 3000
				dm_SendInput "{" RotLeft "}"

				movement :=
				(
				dm_Walk(3, FwdKey, RightKey) '
				' dm_Walk(1, RightKey) '
				Loop 2 {
					' dm_Walk(5, BackKey) '
					' dm_Walk(1.5, LeftKey) '
					' dm_Walk(5, FwdKey) '
					' dm_Walk(1.5, LeftKey) '
				}
				' dm_Walk(5, BackKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()

				dm_setStatus("Collected", "Beesmas Feast")
				break
			}
		}
		dm_ClaimEnd("Feast")
	}
}
dm_GingerbreadHouse(){
	global GingerbreadCheck, LastGingerbread
	if dm_ClaimStart("Gingerbread") { ;2 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Gingerbread House" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("gingerbread")

			searchRet := dm_StepCloser([[4, FwdKey], [3, FwdKey]])
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("Gingerbread")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("Gingerbread")) {
				Sleep 3000
				dm_setStatus("Collected", "Gingerbread House")
				break
			}
		}
		dm_ClaimEnd("Gingerbread")
	}
}
dm_SnowMachine(){
	global SnowMachineCheck, LastSnowMachine
	if dm_ClaimStart("SnowMachine") { ;2 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Snow Machine" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("snowmachine")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("SnowMachine")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("SnowMachine")) {
				dm_setStatus("Collected", "Snow Machine")
				dm_Honeystorm(1) ;collect Honeystorm on the way, then loot
				return
			}
		}
		dm_ClaimEnd("SnowMachine")
	}
}
dm_Candles(){
	global CandlesCheck, LastCandles
	if dm_ClaimStart("Candles") { ;4 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Candles" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("candles")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("Candles")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("Candles")) {
				Sleep 4000

				movement :=
				(
				dm_Walk(4, FwdKey) "
				" dm_Walk(6, RightKey) "
				" dm_Walk(10, LeftKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()

				dm_setStatus("Collected", "Candles")
				break
			}
		}
		dm_ClaimEnd("Candles")
	}
}
dm_Samovar(){
	global SamovarCheck, LastSamovar
	if dm_ClaimStart("Samovar") { ;6 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Samovar" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("samovar")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("Samovar")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("Samovar")) {
				Sleep 5000

				movement :=
				(
				dm_Walk(4, FwdKey, RightKey) "
				" dm_Walk(1, RightKey) "
				Loop 3 {
					" dm_Walk(6, BackKey) "
					" dm_Walk(1.25, LeftKey) "
					" dm_Walk(6, FwdKey) "
					" dm_Walk(1.25, LeftKey) "
				}
				" dm_Walk(6, BackKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()

				dm_setStatus("Collected", "Samovar")
				break
			}
		}
		dm_ClaimEnd("Samovar")
	}
}
dm_LidArt(){
	global LidArtCheck, LastLidArt
	if dm_ClaimStart("LidArt") { ;8 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Lid Art" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("lidart")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("LidArt")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("LidArt")) {
				Sleep 5000

				movement :=
				(
				dm_Walk(3, FwdKey, RightKey) "
				Loop 2 {
					" dm_Walk(4.5, BackKey) "
					" dm_Walk(1.25, LeftKey) "
					" dm_Walk(4.5, FwdKey) "
					" dm_Walk(1.25, LeftKey) "
				}
				" dm_Walk(4.5, BackKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()

				dm_setStatus("Collected", "Lid Art")
				break
			}
		}
		dm_ClaimEnd("LidArt")
	}
}
dm_GummyBeacon(){
	global GummyBeaconCheck, LastGummyBeacon
	if (MoveMethod != "Walk" && dm_ClaimStart("GummyBeacon")) { ;8 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Gummy Beacon" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("gummybeacon")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("GummyBeacon")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("GummyBeacon")) {
				Sleep 500
				dm_setStatus("Collected", "Gummy Beacon")
				break
			}
		}
		dm_ClaimEnd("GummyBeacon")
	}
}
dm_RBPDelevel(){ ;Robo Bear Party De-level
	global RBPDelevelCheck, LastRBPDelevel
	if (MoveMethod != "Walk" && dm_ClaimStart("RBPDelevel")) { ;3 hours
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "RBP De-Level" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("rbpdelevel")

			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("RBPDelevel")) ; found, but not ready yet
				break
			if (searchRet[1] = 0 && dm_ClaimPress("RBPDelevel")) {
				Sleep 500
				dm_setStatus("Collected", "RBP De-Level")
				break
			}
		}
		dm_ClaimEnd("RBPDelevel")
	}
}
; Memory Match code written by OfficerAC
dm_MemoryMatch(MemoryMatchGame) {

	global NormalMemoryMatchCheck, MegaMemoryMatchCheck, ExtremeMemoryMatchCheck, NightMemoryMatchCheck, WinterMemoryMatchCheck
		, LastNormalMemoryMatch, LastMegaMemoryMatch, LastExtremeMemoryMatch, LastNightMemoryMatch, LastWinterMemoryMatch

	if (dm_AmuletPrompt() || !dm_ClaimStart(MemoryMatchGame "MemoryMatch"))
		return

	success := deaths := 0
	loop 2 {
		if (MemoryMatchGame = "Night" && A_Index = 2 && !dm_confirmNight())
			return ; the way up disappears in the morning
		dm_TripReset(MemoryMatchGame "mm", MemoryMatchGame = "Night" ? 0 : 1, 0, 0)
		dm_SetStatus("Traveling", MemoryMatchGame " Memory Match" ((A_Index > 1) ? " (Attempt 2)" : "" ))
		dm_GoToCollect(dm_TripPath(MemoryMatchGame "mm"), 0)
		loop 720 { ; 3 min timeout
			Sleep 250
			if ((!GetKeyState("F14") && success := 1) || (youDied && ++deaths))
				break
		}
		dm_endWalk()
		if (success = 1 && MemoryMatchGame = "Extreme") ; it stopped at the left edge of the circle
			dm_StepCloser([[3, RightKey], [2, FwdKey], [3, RightKey]])

		If ((success = 1) && dm_imgSearch("e_button.png",30,"high")[1] = 0) {
			dm_setStatus("Found", MemoryMatchGame " Memory Match")
			dm_SendInput "{" SC_E " down}"
			Sleep 100
			dm_SendInput "{" SC_E " up}"
			dm_ClaimDone(MemoryMatchGame "MemoryMatch")
			sleep 1500
			Break
		} else if ((success = 1) && dm_ClaimBlocked(MemoryMatchGame "MemoryMatch"))
			return
		else if (A_Index = 2) {
			(MemoryMatchGame != "Night") && dm_ClaimEnd(MemoryMatchGame "MemoryMatch")
			return
		}
	} ;  close Try twice to find MM

	dm_SolveMemoryMatch(MemoryMatchGame)
}
dm_SolveMemoryMatch(MemoryMatchGame:="") {

	; initialize variables
	GetRobloxClientPos()
	middleX := windowX+(windowWidth//2)
	middleY := windowY+(windowHeight//2)

	switch MemoryMatchGame {
		case "Extreme","Winter":
		Xoffset := 40, Tiles := 20

		case "Normal","Mega","Night":
		Xoffset := 0, Tiles := 16

		default:
		pBMScreen := Gdip_BitmapFromScreen(middleX-250 "|" middleY-210 "|500|50")
		if (Gdip_ImageSearch(pBMScreen, bitmaps["MMTitle"], , , , , , 8) = 1)
		{
			; the boards with 20 tiles reach further to the left: is it yellow there?
			edge := Gdip_GetPixel(pBMScreen, 35, 20)
			wide := Abs((edge >> 16 & 255) - 235) < 20 && Abs((edge >> 8 & 255) - 200) < 20 && Abs((edge & 255) - 76) < 30
			Xoffset := wide ? 40 : 0, Tiles := wide ? 20 : 16
		}
		else {
			Gdip_DisposeImage(pBMScreen)
			return
		}
		Gdip_DisposeImage(pBMScreen)
	}

	StoreItemOAC := [], StoreItemOAC.Default := "", StoreItemOAC.Length := 20
	IgnoreItemOAC := [], IgnoreItemOAC.Default := 0, IgnoreItemOAC.Length := 20

	GridOAC:= [] ;Define MM Tile Coordinates
	Loop 5 {
		Xcord:=middleX-200+80*A_Index
		x:=A_index
		Loop 4 {
			row := []
			Ycord:=middleY-200+80*A_Index
			R:=A_index+(x-1)*4
			Row.push(Xcord)
			Row.push(Ycord)
			GridOAC.push(row)
		}
	}
	Tile:=0
	PriorityClaimedOAC:=0
	MMTempTile1OAC:=0
	MMTempTile2OAC:=0
	PairFoundOAC:=0
	MatchFoundOAC:=0
	ClickNum:=0
	Chances:=8
	LastChance:=0

	Loop 10 { ; Numer of available Chances.
		if ((A_Index > 1) && !isOpen()) ; over already
			break
		if(Chances=2) {
			Loop 1000 {
				pBMScreen := Gdip_BitmapFromScreen(middleX-275-Xoffset "|" middleY-146 "|100|100") ; Detect Number of Chances
				if(Gdip_ImageSearch(pBMScreen, bitmaps["Chances1"], , , , , , 10, , 2) = 1)  {
					LastChance := 1
					Gdip_DisposeImage(pBMScreen)
					break
				}
				Gdip_DisposeImage(pBMScreen)
				sleep 10
			}
		}
		loop 2 { ;Click tile, store item and compare
			if(A_Index=1) {
				; Compare Tiles before Click 1
				loop Tiles {
					i:=A_index
					loop Tiles {
						j := A_index

						if (i = j)
							continue ; Skip self-comparison

						; Check if either variable is Null or Ignored
						if(StoreitemOAC[i] = 0 || StoreitemOAC[j] = 0 || IgnoreitemOAC[i] = 1 || IgnoreitemOAC[j] = 1 || StoreitemOAC[i] = "" || StoreitemOAC[j] = "")
							continue ; Skip the comparison if either Item is Null or Not Priority

						; Check if variables have the same value
						if (Gdip_ImageSearch(StoreitemOAC[i], StoreitemOAC[j], , , , , , 10, , 2)=1) {
							MMTempTile1OAC:=i
							MMTempTile2OAC:=j
							Gdip_DisposeImage(StoreitemOAC[i]), StoreitemOAC[i]:=0	;claimed
							Gdip_DisposeImage(StoreitemOAC[j]), StoreitemOAC[j]:=0	;claimed
							PairFoundOAC:=1
							Break 2
						} else {
							PairFoundOAC:=0
						}
					}
				}
				;end compare1
				if(PairFoundOAC) {
					LastTile:=Tile
					Tile:=MMTempTile1OAC ;-1
				}
			} else {
				if(PairFoundOAC=0 || LastChance=1) {
					; Compare all other tiles to click 1
					j:=Tile

					loop Tiles {
						i:=A_index

						if (i = Tile)
							continue ; Skip self-comparison

						; Check if either variable is Null or Ignored
						if(StoreitemOAC[i] = 0 || StoreitemOAC[j] = 0 || (IgnoreitemOAC[i] = 1 && LastChance!=1) || StoreitemOAC[i] = "" || StoreitemOAC[j] = "")
							continue ; Skip the comparison if either Item is Null or Not Priority

						; Check if Items are the same.
						if (Gdip_ImageSearch(StoreitemOAC[j], StoreitemOAC[i], , , , , , 10, , 2)=1) {
							MMTempTile2OAC:=i
							Gdip_DisposeImage(StoreitemOAC[i]), StoreitemOAC[i]:=0	;claimed
							Gdip_DisposeImage(StoreitemOAC[j]), StoreitemOAC[j]:=0	;claimed
							MatchFoundOAC:=1
							Break
						} else {
							MatchFoundOAC:=0
						}
					}
					;end compare2
					if(MatchFoundOAC) {
						LastTile:=Tile
						Tile:=MMTempTile2OAC
					}
				}
				if(PairFoundOAC)
					Tile:=MMTempTile2OAC
			}

			if(!MatchFoundOAC && !PairFoundOAC) {
				Loop 20 {
					Tile := Random(1, Tiles)
					If(StoreItemOAC[Tile]="")
						break
				}
			}
			;tile:=1
			TileXCordOAC:=GridOAC[Tile][1]-Xoffset ; Determine click coordinates
			TileYCordOAC:=GridOAC[Tile][2]
			ClickNum++
			MMItemOAC:=0

			MouseMove TileXCordOAC, TileYCordOAC
			sleep 400 ; I know this looks excessive, but it is to compensate for lag.
			dm_SendInput "{click down}"
			sleep 100
			dm_SendInput "{click up}"
			DllCall("GetSystemTimeAsFileTime", "int64p", &s:=0)
			sleep 100
			MouseMove middleX, middleY-190
			DllCall("GetSystemTimeAsFileTime", "int64p", &f:=s)
			Sleep Max(500 - (f - s)//10000, -1) ; match previous version's total sleep 500

			Loop 300 {
				pBMScreen := Gdip_BitmapFromScreen(TileXCordOAC-35 "|" TileYCordOAC-20 "|45|30") ; Detect Clicked Item
				;Gdip_SaveBitmapToFile(pBMScreen, "empty" A_index ".png")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["MMBorder"], , , , 8, 20, 1, , 2) = 1) {
					if (Gdip_ImageSearch(pBMScreen, bitmaps["MMEmptyTile"], , 25, 10, , , 1, , 2) != 1) {
						MMItemOAC := 1
						Gdip_DisposeImage(pBMScreen)
						break
					}
				}
				Gdip_DisposeImage(pBMScreen)
				sleep 10
			}
			Sleep 300

			if(MMItemOAC=1 && PairFoundOAC!=1 && (A_Index=1 || (A_Index=2 && MatchFoundOAC!=1))) {
				StoreItemOAC[Tile] := Gdip_BitmapFromScreen(TileXCordOAC-25 "|" TileYCordOAC-25 "|50|50") ; Detect Clicked Item
				;dm_CreateFolder(path := A_WorkingDir "\MMScreenshots"), Gdip_SaveBitmapToFile(StoreItemOAC[Tile], path "\image" Tile ".png") ; comment out this line for public release
				for item, data in MemoryMatch {
  					if ((MemoryMatchGame && (%item%MatchIgnore & MemoryMatchGames[MemoryMatchGame].bit)) || (!MemoryMatchGame && (%item%MatchIgnore = data.games))) {
						loop 2 {
							bitmap:="MM" . item . A_index
							if (Gdip_ImageSearch(StoreItemOAC[Tile], bitmaps[bitmap], , , , , , 10, , 2) = 1 && LastChance!=1) {
								IgnoreitemOAC[Tile]:=1
								Break 2
							}
						}
					}
				}
			}

			if(A_index=1) {
				pBMScreen := Gdip_BitmapFromScreen(middleX-275-Xoffset "|" middleY-146 "|100|100") ; Detect Number of Chances
				if (Gdip_ImageSearch(pBMScreen, bitmaps["Chances2"], , , , , , 10, , 2) = 1)
				Chances:=2
				Gdip_DisposeImage(pBMScreen)
			}

			if(A_Index=1) {
				Click1Tile:=Tile
				if(PairFoundOAC) {
					Tile:=MMTempTile2OAC
				}
			} else {
				if((Gdip_ImageSearch(StoreitemOAC[Click1Tile], StoreitemOAC[Tile], , , , , , 10, , 2) = 1) && PairFoundOAC!=1 && MatchFoundOAC!=1) {
					Gdip_DisposeImage(StoreitemOAC[Click1Tile]), StoreitemOAC[Click1Tile]:=0 ;"claimed"
					Gdip_DisposeImage(StoreitemOAC[Tile]), StoreitemOAC[Tile]:=0 ;"claimed"
					Continue
				}
				if(PairFoundOAC || MatchFoundOAC) {
					Tile:=LastTile
					if(PairFoundOAC)
						PairFoundOAC:=0
					if(MatchFoundOAC)
						MatchFoundOAC:=0
				}
			}

			if(A_Index=2 && LastChance=1)
				break 2
		} ;Close loop 2 Click tile, store item, and compare
	} ;close Chances Loop

	; dispose remnant bitmaps
	for pBM in StoreitemOAC
		IsSet(pBM) && IsInteger(pBM) && (pBM > 0) && Gdip_DisposeImage(pBM)

	MouseMove windowX+350, windowY+GetYOffset()+100
	Sleep 1200
	dm_setStatus("Collected", (MemoryMatchGame ? (MemoryMatchGame " ") : "") "Memory Match")

	; wait for window to close
	Loop 50 {
		if !isOpen()
			break
		Sleep 250
	}

	isOpen()
	{
		pBM := Gdip_BitmapFromScreen(middleX-250 "|" middleY-210 "|500|50")
		found := Gdip_ImageSearch(pBM, bitmaps["MMTitle"], , , , , , 8)
		Gdip_DisposeImage(pBM)
		return found = 1
	}
}
dm_Honeystorm(fromSnowMachine:=0){
	global HoneystormCheck, LastHoneyStorm
	if (dm_ClaimStart("Honeystorm") || fromSnowMachine) {
		Loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			if (fromSnowMachine && (A_Index = 1)) {
				movement :=
				(
				dm_Walk(18, LeftKey) '
				' dm_Walk(7, RightKey) '
				' dm_Walk(11, FwdKey) '
				' dm_Walk(2, LeftKey) '
				Sleep 1000
				'
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T30 L"
				dm_endWalk()
			} else {
				dm_Reset()
				dm_setStatus("Traveling", "Honeystorm" ((A_Index > 1) ? " (Attempt 2)" : ""))

				dm_gotoCollect("honeystorm")
			}

			collected := 0
			if dm_ClaimDue("Honeystorm") {
				if (dm_imgSearch("e_button.png",30,"high")[1] = 0 && dm_ClaimPress("Honeystorm")) {
					collected := 1
					dm_setStatus("Collected", "Honeystorm")
				}
				else if (dm_ClaimBlocked("Honeystorm") && !fromSnowMachine)
					break
			}

			if (fromSnowMachine || collected) {
				movement :=
				(
				dm_Walk(11, FwdKey) '
				loop 2 {
					loop 3 {
					' dm_Walk(20, LeftKey) '
					' dm_Walk(3, FwdKey) '
					' dm_Walk(20, RightKey) '
					' dm_Walk(3, FwdKey) '
					}
					' dm_Walk(1.5, FwdKey) '
					loop 3 {
					' dm_Walk(20, LeftKey) '
					' dm_Walk(3, BackKey) '
					' dm_Walk(20, RightKey) '
					' dm_Walk(3, BackKey) '
					}
				}'
				)

				if(!DisableToolUse)
					Click "Down"
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T35 L"
				dm_endWalk()
				Click "Up"

				if (!collected && dm_ClaimDue("Honeystorm")) ;try again if Honeystorm collection failed but enabled
					continue
				else
					break
			}
		}
		if dm_ClaimDue("Honeystorm")
			dm_ClaimEnd("Honeystorm")
	}
}
dm_HoneyLB(){ ;Daily Honey LB
	global HoneySSCheck
	static LastHoneyLB:=1
	if (HoneySSCheck) {
		utc_hour := FormatTime(A_NowUTC, "H")
		if ((utc_hour = 4) && (nowUnix()-LastHoneyLB)>3600) {
			dm_Reset()
			dm_setStatus("Traveling", "Daily Honey LB")
			dm_gotoCollect("honeylb")
			FormatStr := Buffer(256), DllCall("GetLocaleInfoEx", "Ptr",0, "UInt",0x20, "Ptr",FormatStr.Ptr, "Int",256)
			DateStr := Buffer(512), DllCall("GetDateFormatEx", "Ptr",0, "UInt",0, "Ptr",0, "Ptr",FormatStr.Ptr, "Ptr",DateStr.Ptr, "Int",512, "Ptr",0)
			dm_setStatus("Reporting", "Daily Honey LB`nDate: " StrGet(DateStr))
			LastHoneyLB:=nowUnix()
		}
	}
}
dm_StickerPrinter(){
	global StickerPrinterCheck, LastStickerPrinter, StickerPrinterEgg

	if dm_ClaimStart("StickerPrinter") { ;1 hour
		loop 2 {
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			dm_updateAction("Collect")

			dm_Reset()
			dm_setStatus("Traveling", "Sticker Printer" ((A_Index > 1) ? " (Attempt 2)" : ""))

			dm_gotoCollect("stickerprinter")
			searchRet := dm_imgSearch("e_button.png",30,"high")
			if ((searchRet[1] || dm_SignRed()) && dm_ClaimBlocked("StickerPrinter")) ; found, but not ready yet
				break
			If (searchRet[1] = 0) {
				dm_SendInput "{" SC_E " down}"
				Sleep 100
				dm_SendInput "{" SC_E " up}"
				Sleep 500 ;//todo: wait for GUI with timeout instead of fixed time
				GetRobloxClientPos()
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2+150 "|" windowY+4*windowHeight//10+160 "|100|60")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["stickerprinterCD"], , , , , , 10) = 1) {
					Gdip_DisposeImage(pBMScreen)
					dm_ClaimResult("StickerPrinter", "wait"), dm_ClaimWaitSet("StickerPrinter", nowUnix()+900)
					dm_setStatus("Detected", "Sticker Printer on Cooldown")
					Sleep 500
					dm_SendInput "{" SC_E " down}"
					Sleep 100
					dm_SendInput "{" SC_E " up}"
					break
				}
				Gdip_DisposeImage(pBMScreen)
				pos := Map("basic",-95, "silver",-40, "gold",15, "diamond",70, "mythic",125)
				MouseMove windowX+windowWidth//2+pos[StrLower(StickerPrinterEgg)], windowY+4*windowHeight//10-20
				Sleep 200
				Click
				Sleep 200
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2+150 "|" windowY+4*windowHeight//10+160 "|100|60")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["stickerprinterConfirm"], , , , , , 10) != 1) {
					Gdip_DisposeImage(pBMScreen)
					dm_ClaimResult("StickerPrinter", "wait"), dm_ClaimWaitSet("StickerPrinter", nowUnix()+21600) ; eggs can come in later
					dm_setStatus("Error", "No " StickerPrinterEgg " Eggs left in inventory!`nThe Sticker Printer is tried again in 6 hours.")
					Sleep 500
					dm_SendInput "{" SC_E " down}"
					Sleep 100
					dm_SendInput "{" SC_E " up}"
					break
				}
				Gdip_DisposeImage(pBMScreen)
				MouseMove windowX+windowWidth//2+225, windowY+4*windowHeight//10+195
				Sleep 200
				Click
				i := 0
				loop 16 {
					sleep 250
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
					if (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], &pos, , , , , 2, , 2) = 1) {
						MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1)-50, windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
						sleep 150
						Click
						sleep 100
						i++
					} else if (i > 0) {
						Gdip_DisposeImage(pBMScreen)
						break
					}
					Gdip_DisposeImage(pBMScreen)
					if (A_Index = 16)
						break
				}
				dm_ClaimDone("StickerPrinter")
				Sleep 8000 ; wait for printer to print
				dm_setStatus("Collected", "Sticker Printer (" StickerPrinterEgg " Egg)")
				break
			}
		}
		if (StickerPrinterCheck = 1)
			dm_ClaimEnd("StickerPrinter")
	}
}

;//todo: pending rewrite of detections?

; is the character at a machine that can't be used yet? The game then shows a red sign with the time left, where the blue "E" sign would be
; blue: also accept a blue sign without "E", such as "Your Sticker Stack Boost is Activated!"
; surely a red sign: red in two rows where a sign that can be used has its white "E" box. Something striped behind the sign can look like the "E"
dm_SignRed() => dm_OnCooldown(0, 1, 1)
dm_OnCooldown(blue := 0, quiet := 0, sure := 0)
{
	GetRobloxClientPos(hwnd := GetRobloxHWND())
	if !(windowWidth && windowHeight)
		return 0
	pBM := Gdip_BitmapFromScreen(windowX + windowWidth//2 - 182 "|" windowY + 60 "|364|70"), found := rows := 0
	Loop 7
	{
		y := A_Index * 10 - 5, red := notice := 0
		for x in [12, 18, 345, 351] ; the sign is see-through: paler in front of something bright
			c := Gdip_GetPixel(pBM, x, y), r := c >> 16 & 255, g := c >> 8 & 255, b := c & 255
				, red += (r > 135 && r < 230 && g < 105 && b < 110 && r-g > 55 && r-b > 50)
				, notice += (blue && r < 90 && Abs(g - 127) < 22 && Abs(b - 215) < 25)
		if ((red = 4 && (Edge(2, 12) || Edge(361, 351))) || notice = 4)
		{
			if (sure && (rows += (A_Index = 2 || A_Index = 3)) < 2)
				continue
			found := 1
			break
		}
	}
	Gdip_DisposeImage(pBM)
	if (found && !quiet)
		dm_setStatus("Detected", "Not ready yet, see the time in the game")
	return found

	; does the colour change between these two points? It does at the side of the sign, but not on a red wall
	Edge(x1, x2)
	{
		c1 := Gdip_GetPixel(pBM, x1, y), c2 := Gdip_GetPixel(pBM, x2, y)
		return Abs((c1 >> 16 & 255) - (c2 >> 16 & 255)) + Abs((c1 >> 8 & 255) - (c2 >> 8 & 255)) + Abs((c1 & 255) - (c2 & 255)) > 40
	}
}
