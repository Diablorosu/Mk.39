/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_Reset(checkAll:=1, wait:=2000, convert:=1, force:=0){
	global resetTime, youDied, KeyDelay, SC_E, SC_Esc, SC_R, SC_Enter, RotRight, RotLeft, RotUp, RotDown, ZoomOut, objective, AFBrollingDice, AFBuseGlitter, AFBuseBooster, currentField, HiveConfirmed, GameFrozenCounter, bitmaps
	global AmuletOpen, KingBeetleAmuletMode, ShellAmuletMode
	global FieldAt := "", BeesAsleep, OwnHive ; see routes.ahk
	;check for game frozen conditions
	if (GameFrozenCounter>=3) { ;3 strikes
		dm_setStatus("Detected", "Roblox Game Frozen, Restarting")
		CloseRoblox()
		GameFrozenCounter:=0
	}
	DisconnectCheck()
	dm_setShiftLock(0)
	dm_OpenMenu()
	if (AmuletOpen || (KingBeetleAmuletMode = 1 && ShellAmuletMode = 1)) ; every amulet is kept: a window that is still open, also from before a restart
		dm_AmuletPrompt(1, AmuletOpen)
	died := youDied && !(instr(objective, "mondo") || CheckNight) ; after a death it waits for the bees, except when fighting bosses
	;mondo, or the crab in the coconut field, likely killed you here! skip over this field if possible
	if(youDied && (currentField="mountain top" || currentField="coconut"))
		dm_currentFieldDown()
	youDied:=0
	dm_AutoFieldBoost(currentField) ; start rolling dice in background() if needed

	; High priority interrupts. Will interrupt any reset not marked with the checkAll flag. Added to avoid infinite recursion
	if checkAll {
		dm_fieldBoostBooster()
		dm_Night()
	}
	if(force=1) {
		HiveConfirmed:=0
	}
	while (!HiveConfirmed) {
		;failsafe game frozen
		if(Mod(A_Index, 10) = 0) {
			dm_setStatus("Closing", "and Re-Open Roblox")
			CloseRoblox()
			DisconnectCheck()
			continue
		}
		DisconnectCheck()
		ActivateRoblox()
		dm_setShiftLock(0)
		dm_OpenMenu()

		hwnd := GetRobloxHWND()
		offsetY := GetYOffset(hwnd)
		;check that performance stats is disabled
		GetRobloxClientPos(hwnd)
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+36 "|" windowWidth "|24")
		if ((Gdip_ImageSearch(pBMScreen, bitmaps["perfmem"], &pos, , , , , 2, , 5) = 1)
		&& (Gdip_ImageSearch(pBMScreen, bitmaps["perfwhitefill"], , x := SubStr(pos, 1, (comma := InStr(pos, ",")) - 1), y := SubStr(pos, comma + 1), x + 17, y + 7, 2) = 0)) {
			if ((Gdip_ImageSearch(pBMScreen, bitmaps["perfcpu"], &pos, x + 17, y, , y + 7, 2) = 1)
			&& (Gdip_ImageSearch(pBMScreen, bitmaps["perfwhitefill"], , x := SubStr(pos, 1, (comma := InStr(pos, ",")) - 1), y := SubStr(pos, comma + 1), x + 17, y + 7, 2) = 0)) {
				if ((Gdip_ImageSearch(pBMScreen, bitmaps["perfgpu"], &pos, x + 17, y, , y + 7, 2) = 1)
				&& (Gdip_ImageSearch(pBMScreen, bitmaps["perfwhitefill"], , x := SubStr(pos, 1, (comma := InStr(pos, ",")) - 1), y := SubStr(pos, comma + 1), x + 17, y + 7, 2) = 0)) {
					Send "^{F7}"
				}
			}
		}
		Gdip_DisposeImage(pBMScreen)
		; the checks for open windows share one picture of the game, because each look at the screen takes 31 ms or more. After every click there is a new one
		view := look()
		;check to make sure you are not in dialog before reset
		Loop 500
		{
			if !view.Find(bitmaps["dialog"], windowX+windowWidth//2-50, windowY+2*windowHeight//3, 100, windowHeight//3, 10, 3, , &y)
				break
			MouseMove windowX+windowWidth//2, y-15
			Click
			Sleep 150
			view := look()
		}
		MouseMove windowX+350, windowY+offsetY+100
		;check to make sure you are not in a yes/no prompt
		if view.Find(bitmaps["no"], windowX+windowWidth//2-250, windowY+windowHeight//2-52, 500, 150, 2, 3, &x, &y) {
			MouseMove x, y
			Click
			MouseMove windowX+350, windowY+offsetY+100
			view := look()
		}
		;check to make sure you are not in feed window on accident
		imgPos := dm_imgSearch("cancel.png", 30, "center", , view)
		If (imgPos[1] = 0){
			MouseMove windowX+(imgPos[2]), windowY+(imgPos[3])
			Click
			MouseMove windowX+350, windowY+offsetY+100
			view := look()
		}
		;check to make sure you are not in blender screen
		if view.Find(bitmaps["CloseGUI"], windowX+windowWidth//2 - 275, windowY+Floor(0.48*windowHeight) - 220, 550, 400, 5) {
			MouseMove windowX+windowWidth//2 - 250, windowY+Floor(0.48*windowHeight) - 200
			Sleep 150
			click
			view := look()
		}
		;check to make sure you are not in sticker screen
		if view.Find(bitmaps["CloseGUI"], windowX+windowWidth//2 - 275, windowY+4*windowHeight//10-178, 56, 56, 5) {
			MouseMove windowX+windowWidth//2 - 250, windowY+4*windowHeight//10 - 150
			sleep 150
			click
			view := look()
		}
		;check to make sure you are not in shop before reset
		searchRet := dm_imgSearch("e_button.png", 30, "high", , view)
		If (searchRet[1] = 0) {
			loop 2 {
				if (dm_imgSearch("shop_corner_G.png", 30, "right", , view)[1] != 0 && dm_imgSearch("shop_corner_R.png", 30, "right", , view)[1] != 0)
					break
				dm_SendInput "{" SC_E " down}"
				Sleep 100
				dm_SendInput "{" SC_E " up}"
				Sleep 1000
				view := look()
			}
		}
		;check to make sure there is not a window open
		if dm_CloseWindow( , , view)
			view := look()
		searchRet := dm_imgSearch("close.png", 30, "full", , view)
		If (searchRet[1] = 0) {
			MouseMove windowX+searchRet[2],windowY+searchRet[3]
			click
			MouseMove windowX+350, windowY+offsetY+100
			Sleep 1000
			view := look()
		}
		;check to make sure there is no Memory Match
		if view.Find(bitmaps["MMTitle"], windowX+windowWidth//2-250, windowY+windowHeight//2-210, 500, 50, 8)
			dm_SolveMemoryMatch()
		view := 0

		if dm_GameCovered()
			dm_setStatus("Warning", "Another window is covering the game")
		dm_GameOnTop()
		dm_setStatus("Resetting", "Character " . Mod(A_Index, 10))
		MouseMove windowX+350, windowY+offsetY+100
		PrevKeyDelay:=A_KeyDelay
		SetKeyDelay 250+KeyDelay

		resetTime:=nowUnix(), BeesAsleep := 1
		PostSubmacroMessage("background", 0x5554, 1, resetTime)

		;reset
		ActivateRoblox()
		GetRobloxClientPos()
		; The game often doesn't show the health bar running empty, and it can look empty all the time against a grey background. But when the
		; hive's prompt isn't there now, it can only come from the respawn at the hive, whatever the health bar says
		away := !dm_ConfirmAtHive()
		dm_PressReset()
		n := seen := 0, pressed := A_TickCount
		while ((n < 2) && (A_Index <= (n ? 80 : 25))) {
			Sleep 100
			pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|50")
			n += ((Gdip_ImageSearch(pBMScreen, bitmaps["emptyhealth"], , , , , , 10) || dm_HealthBar()) = (n = 0))
			Gdip_DisposeImage(pBMScreen)
			if (away && (seen := dm_ConfirmAtHive() ? seen + 1 : 0) >= 3 && A_TickCount - pressed >= 3000) ; the respawn is over by then
				break
		}

		SetKeyDelay PrevKeyDelay

		; give a slow PC time to show the hive, but go on as soon as our own hive's prompt is there
		settle := A_TickCount + 2000 + 1000 * A_Index
		while (A_TickCount < settle && !(seen >= 3 && (n = 2 || (away && A_TickCount - pressed >= 3000)))) ; n = 2: the character has respawned, so this isn't the prompt from before the reset
		{
			Sleep 150
			seen := dm_ConfirmAtHive() ? seen + 1 : 0
		}

		; hive check
		if !atHive() && dm_DetectSpawn() {
			Sleep 500
			GetRobloxClientPos(hwnd)
			MouseMove windowX+350, windowY+offsetY+100
			send "{" ZoomOut " 8}"
			movement := dm_spawnMoveTo(slotMove[HiveSlot])
			dm_createWalk(movement)
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T20 L"
			dm_endWalk()
			sleep 500
			if (atHive() || dm_TakeHive())
				HiveConfirmed := 1
		} else {
			dm_SetHiveCameraDirection(4)
		}
		;keep evidence of what the hive check was looking at
		if (!HiveConfirmed && (Mod(A_Index, 10) = 4))
			dm_SaveDiagnostics("hive-not-recognised")
	}
	;convert
	(convert=1) && dm_convert()
	;ensure minimum delay has been met
	elapsed := (nowUnix()-resetTime)*1000 ;miliseconds
	if(elapsed<wait) {
		remaining:=floor((wait-elapsed)/1000) ;seconds
		if(remaining>5){
			Sleep 1000
			dm_setStatus("Waiting", remaining . " Seconds")
			Sleep (remaining-1)*1000
		}
		else {
			Sleep (remaining*1000) ;miliseconds
		}
	}
	if died
		dm_WaitForBees()

	look() {
		GetRobloxClientPos(hwnd)
		return dm_Picture(windowX, windowY, windowWidth, windowHeight)
	}
	atHive() {
		ActivateRoblox()
		GetRobloxClientPos()
		pBMScreen := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 150 "|" windowY + GetYOffset() + 40 "|350|60")
		success := (Gdip_ImageSearch(pBMScreen, bitmaps["colhey"],,,,,,5) = 1)
		Gdip_DisposeImage(pBMScreen)
		; the bees may still be making honey from before the reset: "Stop Making Honey" is there too, and the spawn has no E prompt at all
		if !success
		{
			pBMScreen := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + GetYOffset() "|400|125")
			; "Claim Hive" has the E too, but then no hive is ours yet, such as after the game moved everyone to a new server
			success := (Gdip_ImageSearch(pBMScreen, bitmaps["e_button"], , , , , , 2, , 6) = 1)
				&& (Gdip_ImageSearch(pBMScreen, bitmaps["claimhive"], , , , , , 2, , 6) != 1)
			Gdip_DisposeImage(pBMScreen)
			; beside another player the sign is "Send Trade Request to ...": then it is their hive.
			; At a hive that was seen to be ours it is only a visitor
			if (success && OwnHive != HiveSlot && dm_Ocr.Ready() && dm_Letters(dm_SignText()) ~= "trade|request")
				return 0
		}

		return success || dm_ConfirmAtHive()
	}
}
; Standing on the platform of HiveSlot after a reset, and it isn't our hive. If the macro was started after joining by hand,
; no hive has been claimed yet: claim this one if it is free. Otherwise go past the other platforms, until our own hive or
; a free one is found. Returns 1 when standing at our own hive
dm_TakeHive() {
	global HiveSlot
	Loop HiveSlot ; to the right, down to slot 1
	{
		if (A_Index > 1)
			step(1, RightKey)
		if check(HiveSlot - A_Index + 1)
			return 1
	}
	Loop (6 - HiveSlot) ; then the ones to the left of where we began
	{
		step((A_Index = 1) ? HiveSlot : 1, LeftKey)
		if check(HiveSlot + A_Index)
			return 1
	}
	dm_setStatus("Failed", "No own or free hive found")
	return 0

	step(slots, dir) {
		dm_createWalk(dm_Walk(9.2 * slots, dir))
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T20 L"
		dm_endWalk()
		Sleep 500
	}
	check(slot) {
		if !dm_ConfirmAtHive()
		{
			if !freeHive()
				return 0
			Loop 3
			{
				ActivateRoblox()
				Send "{" SC_E " down}"
				Sleep 100
				Send "{" SC_E " up}"
				Loop 20
				{
					Sleep 100
					if !freeHive()
						break 2
				}
				if (A_Index = 3)
					return 0
			}
			dm_setStatus("Claimed", "Hive Slot " slot)
		}
		if (slot != HiveSlot)
		{
			HiveSlot := slot
			MainGui["HiveSlot"].Text := HiveSlot
			IniWrite HiveSlot, "settings\dm_config.ini", "Settings", "HiveSlot"
		}
		return 1
	}
	freeHive() {
		GetRobloxClientPos()
		pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+GetYOffset() "|400|125")
		found := (Gdip_ImageSearch(pBMScreen, bitmaps["claimhive"], , , , , , 2, , 6) = 1)
		Gdip_DisposeImage(pBMScreen)
		return found
	}
}
dm_HealthBar() { 
	local detection := 0
	static isDead(c) =>   ((((c) & 0x00FF0000 >= 0x004D0000) && ((c) & 0x00FF0000 <= 0x00830000)) ; 4D4D4D-blackBG|838383-whiteBG
						&& (((c) & 0x0000FF00 >= 0x00004D00) && ((c) & 0x0000FF00 <= 0x00008300))
						&& (((c) & 0x000000FF >= 0x0000004D) && ((c) & 0x000000FF <= 0x00000083)))
	GetRobloxClientPos()
	pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth-100 "|" windowY+24 "|50|20")
	if isDead(Gdip_GetPixel(pBMScreen, 25, 12))
		detection:=1
	Gdip_DisposeImage(pBMScreen)
	return detection
}
; The game doesn't always draw the sign at the hive on the same fraction of a pixel, and then the small pictures of its words don't fit.
; So the words are read too, at most twice a second
dm_HiveWords(only := "") {
	static last := 0, letters := ""
	if (A_TickCount - last >= 500)
	{
		letters := ""
		if dm_Ocr.Ready()
			dm_SignText(&text), letters := dm_Letters(text)
		last := A_TickCount
	}
	if only
		return !!InStr(letters, dm_Letters(only))
	return InStr(letters, dm_Letters("Make Honey")) || InStr(letters, dm_Letters("Collect Pollen")) || InStr(letters, dm_Letters("Flower Fields"))
}
; is "Make Honey" on the sign, so that E starts it? pBM begins 36 pixels below the top of the game's own bar, as in dm_convert
dm_MakeHoneySign(pBM) {
	if (Gdip_ImageSearch(pBM, bitmaps["makehoney"], , , , 400, 120, 2, , 2) = 1)
		return 1
	return (Gdip_ImageSearch(pBM, bitmaps["e_button"], , , , 400, 120, 2, , 6) = 1) && dm_HiveWords("Make Honey")
}
dm_ConfirmAtHive(){
	global OwnHive
	offsetY := GetYOffset()
	pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
	if ((Gdip_ImageSearch(pBMScreen, bitmaps["makehoney"], , , , , , 2, , 2) = 1) || (Gdip_ImageSearch(pBMScreen, bitmaps["collectpollen"], , , , , , 2, , 2) = 1)
		|| (Gdip_ImageSearch(pBMScreen, bitmaps["collectpollen2"], , , , , , 2, , 2) = 1) || dm_HiveWords()){
		Gdip_DisposeImage(pBMScreen)
		OwnHive := HiveSlot
		return dm_SignKnown("hive", 1)
	}
	Gdip_DisposeImage(pBMScreen)
	return dm_SignKnown("hive", 0)
}
dm_DetectSpawn() { ; some of the code was from hive check, repurposing it here since it seems to reliably detect hive slots even when the stuff is really bad
    ActivateRoblox()
    GetRobloxClientPos()
    send "{" RotDown " 11}{" RotUp " 5}"
	loop 5
		send("{" ZoomIn "}"), Sleep(50)

	sconf := windowWidth**2//3200
    spawnConfirmed := 0

	loop 4 {
		sleep 250
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight//4), s := 0
		for i, k in bitmaps["spawn"] {
			s := Max(s, Gdip_ImageSearch(pBMScreen, k, , , , , , 5, , , sconf))
			if (s >= sconf) {
				Gdip_DisposeImage(pBMScreen)
				spawnConfirmed := 1 
				break 2
			}
		}
		Gdip_DisposeImage(pBMScreen)
		dm_SendInput "{" RotRight " 4}"
	}
	;rotate back
	Send "{" RotUp " 2}"
	loop 5
		send("{" ZoomOut "}"), Sleep(50)
	return spawnConfirmed
}
dm_detectHiveSlots() {
	static isUnclaimed(c) => ; only for day/night (detects red tint)
		(((c>>16)&0xFF) > (((c>>8)&0xFF) + 7))
		&& (((c>>16)&0xFF) > ((c & 0xFF) + 7))
	hwnd := GetRobloxHWND()
	GetRobloxClientPos(hwnd)
	ActivateRoblox()
	offsetsX := [0.9013, 0.7007, 0.4954, 0.3046, 0.1021, 0.0561], offsetsY := [0, 0, 0, 0, 0, 0.6985], detected := 0
	w := windowHeight*0.4*2, h := windowHeight*0.1
	loop 5
		send "{" RotUp "}{" ZoomIn "}"
	loop 4 {
		sleep(100), unclaimed := []
		pBMScreen := Gdip_BitmapFromScreen(windowX + (windowWidth//2) - (windowHeight*0.4) "|" windowY + (windowHeight//2) - (windowHeight*0.25) "|" w "|" h)
		loop 6 {
			val := isUnclaimed(Gdip_GetPixel(pBMScreen, w*offsetsX[A_Index], h*offsetsY[A_Index]))
			unclaimed.Push({HiveSlot:A_Index,Claimed:val ? "Empty" : "Claimed"}), detected += val
		}
		Gdip_DisposeImage(pBMScreen)
		if detected > 0
			break
		send "{" RotRight " 4}"
	}
	send "{" RotDown " 4}"
	loop 5
		send "{" ZoomOut "}"
	return unclaimed
}
dm_spawnMoveTo(moves) {
    script := ""
    for k in moves {
        dirs := (Type(k.dir) = "Array") ? k.dir : [k.dir]
        for dir in dirs
            script .= 'Send "{' %dir "Key"% ' down}"`n'
        script .= "Walk(" k.dist ")" "`n"
        for dir in dirs
            script .= 'Send "{' %dir "Key"% ' up}"`n'
    }
    return script
}
dm_SetHiveCameraDirection(rotations){
	global HiveConfirmed
	static hivedown := 0
	if hivedown
		dm_SendInput "{" RotDown "}"
	region := windowX "|" windowY+3*windowHeight//4 "|" windowWidth "|" windowHeight//4
	sconf := windowWidth**2//3200
	loop (maxindex := 8/rotations*2) { ; 2 full rotations
		sleep 250+KeyDelay
		pBMScreen := Gdip_BitmapFromScreen(region), s := 0
		for i, k in bitmaps["hive"] {
			s := Max(s, Gdip_ImageSearch(pBMScreen, k, , , , , , 4, , , sconf))
			if (s >= sconf) {
				Gdip_DisposeImage(pBMScreen)
				HiveConfirmed := 1
				dm_SendInput "{" RotRight " 4}" (hivedown ? ("{" RotUp "}") : "")
				Send "{" ZoomOut " 5}"
				return 1
			}
		}
		Gdip_DisposeImage(pBMScreen)
		dm_SendInput "{" RotRight " " rotations "}" ((maxindex/2 = A_Index) ? ("{" ((hivedown := !hivedown) ? RotDown : RotUp) "}") : "")
	}
}
dm_setShiftLock(state, *){
	global bitmaps, SC_LShift, ShiftLockEnabled

	if !(hwnd := WinExist("Roblox ahk_exe RobloxPlayerBeta.exe")) ; Shift Lock is not supported on UWP app at the moment
		return

	ActivateRoblox()
	GetRobloxClientPos(hwnd)

	pBMScreen := Gdip_BitmapFromScreen(windowX+5 "|" windowY+windowHeight-54 "|50|50")

	switch (v := Gdip_ImageSearch(pBMScreen, bitmaps["shiftlock"], , , , , , 2))
	{
		; shift lock enabled - disable if needed
		case 1:
		if (state = 0)
		{
			send "{" SC_LShift "}"
			result := 0
		}
		else
			result := 1

		; shift lock disabled - enable if needed
		case 0:
		if (state = 1)
		{
			send "{" SC_LShift "}"
			result := 1
		}
		else
			result := 0
	}

	Gdip_DisposeImage(pBMScreen)
	return (ShiftLockEnabled := result)
}
; decision: "keep", 1; "replace", 2; "obtained", 3 // returns 0 - no prompt, 1 - prompt exists, 2 - no roblox window
; decision 1: keeps the old amulet and makes sure that the window closes, because nothing can be claimed while it is open
dm_AmuletPrompt(decision:=0, type:=0, *){
	global bitmaps, ShiftLockEnabled, AmuletOpen

	Prev_ShiftLock := ShiftLockEnabled
	dm_setShiftLock(0)

	GetRobloxClientPos()
	if (windowWidth = 0)
		return 2
	else
		ActivateRoblox()
	offsetY := GetYOffset()

	if dm_AmuletAt(&x, &y, &xReplace)
	{
		switch decision, 0
		{
			case "keep",1:
			if type = "Ant" || type = "King Beetle" || type = "Shell"
				dm_setStatus("Keeping", type " Amulet")	
			Click "Up" ; still held down from collecting
			AmuletOpen := type || "Amulet", gone := 0
			loop 12
			{
				MouseMove windowX+350, windowY+offsetY+100
				Sleep 150
				if dm_AmuletAt(&x, &y, &xReplace)
				{
					gone := 0
					MouseMove x, y, 5
					Sleep 200
					MouseMove 2, 1, 2, "R" ; the game only notices the mouse on the button when it moves there
					Sleep 50
					Click "Down"
					Sleep 80
					Click "Up"
					Sleep 300 ; moved away at once, the click was lost when the game ran slowly
				}
				else if (++gone = 2) ; closed
				{
					AmuletOpen := ""
					break
				}
			}
			if AmuletOpen
				dm_setStatus("Failed", "The amulet window is still open, trying again before the next trip")
			dm_setShiftLock(Prev_ShiftLock)
			return 1

			case "replace",2:
			MouseMove xReplace, y, 5
			Sleep 100
			Click
			Loop 25
			{
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY "|500|" windowHeight)
				if (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], &pos, , , , , 2, , 2) = 1)
				{
					MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1), windowY+SubStr(pos, InStr(pos, ",")+1), 5
					Click
					Gdip_DisposeImage(pBMScreen)
					break
				}
				Gdip_DisposeImage(pBMScreen)
				Sleep 100
			}
			dm_setShiftLock(Prev_ShiftLock)
			return 1

			case "obtained",3:
			dm_setStatus("Obtained", type " Amulet")
			dm_setShiftLock(Prev_ShiftLock)
			return 1

			default:
			dm_setShiftLock(Prev_ShiftLock)
			return 1
		}
	}
	else
	{
		AmuletOpen := ""
		dm_setShiftLock(Prev_ShiftLock)
		return 0
	}
}
; the middle of Keep Old and of Replace on the screen, by their colours, and by the word Keep if that finds nothing. Returns 0 if the window isn't open
dm_AmuletAt(&x, &y, &xReplace){
	left := windowX+windowWidth//2-250
	pBMScreen := Gdip_BitmapFromScreen(left "|" windowY "|500|" windowHeight)
	if !(found := dm_AmuletBox(pBMScreen, &x, &y, &xReplace))
		if (found := (Gdip_ImageSearch(pBMScreen, bitmaps["keep"], &pos, , , , , 2, , 2) = 1))
			x := SubStr(pos, 1, InStr(pos, ",")-1)+10, y := SubStr(pos, InStr(pos, ",")+1)+10, xReplace := x+180
	Gdip_DisposeImage(pBMScreen)
	x += left, y += windowY, xReplace += left
	return found
}
dm_FindItem(chosenItem, *) {
	global shiftLockEnabled, bitmaps
	static items := ["Cog", "Ticket", "SprinklerBuilder", "BeequipCase", "Gumdrops", "Coconut", "Stinger", "Snowflake", "MicroConverter", "Honeysuckle", "Whirligig", "FieldDice", "SmoothDice", "LoadedDice", "JellyBeans", "RedExtract", "BlueExtract", "Glitter", "Glue", "Oil", "Enzymes", "TropicalDrink", "PurplePotion", "SuperSmoothie", "MarshmallowBee", "Sprout", "MagicBean", "FestiveBean", "CloudVial", "NightBell", "BoxOFrogs", "AntPass", "BrokenDrive", "7ProngedCog", "RoboPass", "Translator", "SpiritPetal", "Present", "Treat", "StarTreat", "AtomicTreat", "SunflowerSeed", "Strawberry", "Pineapple", "Blueberry", "Bitterberry", "Neonberry", "MoonCharm", "GingerbreadBear", "AgedGingerbreadBear", "WhiteDrive", "RedDrive", "BlueDrive", "GlitchedDrive", "ComfortingVial", "InvigoratingVial", "MotivatingVial", "RefreshingVial", "SatisfyingVial", "PinkBalloon", "RedBalloon", "WhiteBalloon", "BlackBalloon", "SoftWax", "HardWax", "CausticWax", "SwirledWax", "Turpentine", "PaperPlanter", "TicketPlanter", "FestivePlanter", "PlasticPlanter", "CandyPlanter", "RedClayPlanter", "BlueClayPlanter", "TackyPlanter", "PesticidePlanter", "HeatTreatedPlanter", "HydroponicPlanter", "PetalPlanter", "ThePlanterOfPlenty", "BasicEgg", "SilverEgg", "GoldEgg", "DiamondEgg", "MythicEgg", "StarEgg", "GiftedSilverEgg", "GiftedGoldEgg", "GiftedDiamondEgg", "GiftedMythicEgg", "RoyalJelly", "StarJelly", "BumbleBeeEgg", "BumbleBeeJelly", "RageBeeJelly", "ShockedBeeJelly"]
	GetRobloxClientPos()
	DetectHiddenWindows 1
	if windowWidth == 0 {
		if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
			sendMessage 0x5559
		DetectHiddenWindows 0
		return 0
	}
	Prev_ShiftLock := ShiftLockEnabled
	yOffset := GetYOffset()
	dm_setShiftLock(0)
	ActivateRoblox()
	if (dm_OpenMenu("itemmenu") = 0) {
		if WinExist("StatusDiablo.ahk ahk_class AutoHotkey")
			SendMessage 0x5559,, 2
		DetectHiddenWindows 0
		dm_setShiftLock(Prev_ShiftLock)
		return 0
	}
	MouseMove windowX+46, windowY+yOffset+219
	Loop 60 {
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+150 "|306|" windowHeight-300)
		if (Gdip_ImageSearch(pBMScreen, bitmaps[items[chosenitem]], &itemCoords,,,,,5)) {
			Gdip_DisposeImage(pBMScreen)
			break
		}
		for k,v in items {
			if (Gdip_ImageSearch(pBMScreen, bitmaps[v], , , , , , 5)) {
				Send "{Wheel" (k > chosenItem ? "Up" : "Down") " 1}"
				break
			}
			if A_Index = items.length
				Send "{WheelUp 1}"
		}
		Gdip_DisposeImage(pBMScreen)
		sleep 300
	}
	DetectHiddenWindows 1
	if !itemCoords
		WinExist("StatusDiablo.ahk ahk_class AutoHotkey") ? SendMessage(0x5559, 0, 1, , , , , , 2000) : ""
	else
		WinExist("StatusDiablo.ahk ahk_class AutoHotkey") ? SendMessage(0x5559, StrSplit(itemCoords,",")[2]+windowY+140, , , , , , , 2000) : ""
	sleep 1000
	DetectHiddenWindows 0
	dm_OpenMenu()
	dm_setShiftLock(Prev_ShiftLock)
}
; After a reset or a death the bees fly home and sleep for some 18 seconds. How long that takes in all depends on the field they come from: 26 seconds
; from the Sunflower Field, over 40 from the Pepper Patch (seen in the game). Every trip into a field or to a fight waits for them at the hive, because
; the character can't defend itself without them. The macro looks at the place around the character: it is still while they sleep, and full of bees
; when they are awake. Tokens from festive gifts fly in a wider circle
; field: where the trip goes. In these three nothing attacks, so the bees may wake up while the character walks there, as in the search for the Vicious Bee
dm_WaitForBees(field := "")
{
	global BeesAsleep
	static most := 60
	if (!BeesAsleep || !HiveConfirmed || nowUnix() - resetTime >= most || field ~= "i)^(pepper|sunflower|dandelion)$")
		return
	goal := objective, doing := state, begin := A_TickCount, told := 0, moved := [], last := dm_PadPixels()
	while (nowUnix() - resetTime < most)
	{
		Sleep 400
		now := dm_PadPixels(), moved.Push(dm_PadMoved(last, now)), last := now
		if (moved.Length > 4)
			moved.RemoveAt(1)
		sum := 0
		for share in moved
			sum += share
		if (moved.Length = 4 && sum/4 >= 0.3)
			break
		if (!told && A_TickCount - begin > 2000)
			told := 1, dm_setStatus("Waiting", "for the bees to wake up")
	}
	BeesAsleep := 0
	if told
		dm_setStatus(doing, goal)
}
; the place around the character on its pad, 120 x 30 pixels
dm_PadPixels()
{
	GetRobloxClientPos()
	pixels := Buffer(14400, 0)
	if (windowWidth < 1)
		return pixels
	pBMScreen := Gdip_BitmapFromScreen(windowX+Round(windowWidth*0.408) "|" windowY+Round(windowHeight*0.489) "|" (w := Round(windowWidth*0.184)) "|" (h := Round(windowHeight*0.082)))
	pBM := Gdip_CreateBitmap(120, 30), G := Gdip_GraphicsFromImage(pBM)
	Gdip_DrawImage(G, pBMScreen, 0, 0, 120, 30, 0, 0, w, h), Gdip_DeleteGraphics(G), Gdip_DisposeImage(pBMScreen)
	Gdip_LockBits(pBM, 0, 0, 120, 30, &stride, &scan, &data)
	DllCall("RtlMoveMemory", "Ptr", pixels, "Ptr", scan, "UPtr", 14400)
	Gdip_UnlockBits(pBM, &data), Gdip_DisposeImage(pBM)
	return pixels
}
; the share of these pixels that changed
dm_PadMoved(a, b)
{
	n := 0
	Loop 3600
	{
		p := 4*(A_Index-1)
		if (Abs(NumGet(a, p, "UChar") - NumGet(b, p, "UChar")) > 45 || Abs(NumGet(a, p+1, "UChar") - NumGet(b, p+1, "UChar")) > 45 || Abs(NumGet(a, p+2, "UChar") - NumGet(b, p+2, "UChar")) > 45)
			n++
	}
	return n/3600
}
; along the middle of the hive pads, not along the hives: some hive skins stick out, and the character climbs up on their edges
dm_gotoRamp(){
	global FwdKey, BackKey, RightKey, HiveSlot, state, objective, HiveConfirmed
	HiveConfirmed := 0

	movement :=
	(
	dm_Walk(5, FwdKey) "
	" ((HiveSlot > 1) ? dm_Walk(4, BackKey) : "") "
	" dm_Walk(9.2*HiveSlot-4, RightKey) "
	" ((HiveSlot > 1) ? dm_Walk(4, FwdKey) : "")
	)

	dm_createWalk(movement)
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T60 L"
	dm_endWalk()
}
dm_gotoCannon(){
	global LeftKey, RightKey, FwdKey, BackKey, currentWalk, objective, SC_Space, bitmaps

	dm_setShiftLock(0)

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	GetRobloxClientPos(hwnd)
	MouseMove windowX+350, windowY+offsetY+100

	success := 0
	Loop 10
	{
		movement :=
		(
		'Send "{' SC_Space ' down}{' RightKey ' down}"
		Sleep 100
		Send "{' SC_Space ' up}"
		Walk(2)
		Send "{' FwdKey ' down}"
		Walk(1.5)
		Send "{' FwdKey ' up}"'
		)
		dm_createWalk(movement)
		KeyWait "F14", "D T5 L"
		DllCall("GetSystemTimeAsFileTime","int64p",&s:=0)
		n := s, f := s+200000000
		while (n < f)
		{
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
			if (Gdip_ImageSearch(pBMScreen, bitmaps["redcannon"], , , , , , 2, , 2) = 1)
			{
				success := 1, Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMScreen)
			DllCall("GetSystemTimeAsFileTime","int64p",&n)
		}
		dm_endWalk()

		if (success = 1) ; check that cannon was not overrun, at the expense of a small delay
		{
			Loop 10
			{
				if (A_Index = 10)
				{
					success := 0
					break
				}
				Sleep 500
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY "|400|125")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["redcannon"], , , , , , 2, , 2) = 1)
				{
					Gdip_DisposeImage(pBMScreen)
					break 2
				}
				else
				{
					movement := dm_Walk(1.5, LeftKey)
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T5 L"
					dm_endWalk()
				}
				Gdip_DisposeImage(pBMScreen)
			}
		}

		if (success = 0)
		{
			obj := objective
			dm_Reset()
			dm_setStatus("Traveling", obj)
			dm_gotoRamp()
		}
	}
	if (success = 0) { ;game frozen close roblox
		dm_setStatus("Detected", "Roblox Game Frozen, Restarting")
		CloseRoblox()
	}
}
dm_findHiveSlot(){
	global FwdKey, LeftKey, BackKey, RightKey, RotLeft, RotRight, ZoomIn, ZoomOut, KeyDelay, HiveConfirmed, bitmaps

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	GetRobloxClientPos(hwnd)
	MouseMove windowX+350, windowY+offsetY+100

	back := RightKey, other := LeftKey
	if dm_ConfirmAtHive()
		HiveConfirmed := 1
	else if along(LeftKey, 280000 / MoveSpeedNum) ; past all six
		HiveConfirmed := 1
	else if stepped(RightKey, 22, 2.5) ; at full speed the prompt can come and go between two looks. Back along the same line, with a look after every step
		HiveConfirmed := 1, back := LeftKey, other := RightKey
	else ; too close to the wall the prompt doesn't show. Look once more, further from it
	{
		dm_createWalk(dm_Walk(3, BackKey))
		KeyWait "F14", "D T5 L"
		KeyWait "F14", "T5 L"
		dm_endWalk()
		if along(LeftKey, 280000 / MoveSpeedNum)
			HiveConfirmed := 1, back := RightKey, other := LeftKey
	}

	if (HiveConfirmed = 1) ; check that hive slot was not overrun, at the expense of a small delay
	{
		Loop 10
		{
			if (A_Index = 10)
			{
				HiveConfirmed := 0
				break
			}
			Sleep 500
			if dm_ConfirmAtHive() {
				dm_convert()
				break
			}
			else if (A_Index = 1) ; go back without stopping, until the prompt shows again
			{
				n := A_TickCount, seen := 0
				dm_SendInput "{" back " down}"
				while (!seen && (A_TickCount - n < 1500))
					seen := dm_ConfirmAtHive()
				dm_SendInput "{" back " up}"
				if seen ; if that went too far as well, the hive is on the other side again
					back := other
			}
			else
			{
				movement := dm_Walk(1.5, back)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T5 L"
				dm_endWalk()
			}
		}
	}

	if !HiveConfirmed
		dm_setStatus("Failed", "Hive not found, bag " Round(dm_BagPercent()) "%")
	return HiveConfirmed

	stepped(key, steps, tiles) {
		Loop steps
		{
			dm_createWalk(dm_Walk(tiles, key))
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T5 L"
			dm_endWalk()
			Sleep 120
			if dm_ConfirmAtHive()
				return 1
		}
		return 0
	}
	along(key, ms) {
		start := A_TickCount, seen := 0
		dm_SendInput "{" key " down}"
		while (!seen && (A_TickCount - start < ms))
			seen := dm_ConfirmAtHive()
		dm_SendInput "{" key " up}"
		return seen
	}
}

;//todo: add: 1. cooldown detection, set Last__ according to detected time, 2. remove double loop for going to collects unless cooldown could not be detected
