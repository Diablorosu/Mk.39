/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_searchForE(){
	global FwdKey, LeftKey, BackKey, RightKey, RotLeft, RotRight, bitmaps

	movement :=
	(
	'
	Loop 8
	{
		i := A_Index
		Loop 2
		{
			Send "{' FwdKey ' down}"
			Walk(3*i)
			Send "{' FwdKey ' up}{' RotRight ' 2}"
		}
	}
	'
	)
	dm_createWalk(movement)
	KeyWait "F14", "D T5 L"

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	GetRobloxClientPos(hwnd)
	MouseMove windowX+350, windowY+offsetY+100
	success := 0
	DllCall("GetSystemTimeAsFileTime","int64p",&s:=0)
	n := s, f := s+90*10000000 ; 90 second timeout
	while (n < f && GetKeyState("F14"))
	{
		pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY+36 "|200|120")
		if (Gdip_ImageSearch(pBMScreen, bitmaps["e_button"], , , , , , 2, , 6) = 1)
		{
			success := 1, Gdip_DisposeImage(pBMScreen)
			break
		}
		Gdip_DisposeImage(pBMScreen)
		DllCall("GetSystemTimeAsFileTime","int64p",&n)
	}
	dm_endWalk()

	if (success = 1) ; check that planter was not overrun, at the expense of a small delay
	{
		Loop 10
		{
			if (A_Index = 10)
			{
				success := 0
				break
			}
			Sleep 500
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY+36 "|200|120")
			if (Gdip_ImageSearch(pBMScreen, bitmaps["e_button"], , , , , , 2, , 6) = 1)
			{
				Gdip_DisposeImage(pBMScreen)
				break
			}
			else
			{
				movement := dm_Walk(1.5, BackKey)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T5 L"
				dm_endWalk()
			}
			Gdip_DisposeImage(pBMScreen)
		}
	}
	return success
}
dm_boostBypassCheck() => 0 ; always returns 0 for now: no field boost bypass implemented
dm_Night(){
	global CheckNight

	if CheckNight != 1
		return
	if !dm_NightInterrupt() ; nothing to do at night now: no trip to look whether it is dark
		return CheckNight := 0

	if !dm_confirmNight()
		return CheckNight := 0

	dm_NightMemoryMatch()
	dm_ViciousBee()
	CheckNight := 0
}

dm_confirmNight()
{
	isNight := 0
	dm_Reset(0, 0, 0)
	dm_setStatus("Confirming", "Night")
	ActivateRoblox()
	GetRobloxClientPos()

	Send "{" RotUp " 10}"

	loop 7
		Send("{" ZoomOut "}"), Sleep(25)

	pBMArea := Gdip_BitmapFromScreen(windowX+300 "|" windowY+windowHeight//2+50 "|" windowWidth-600 "|" windowHeight//2-50) ; searches bottom middle of the screen with offset

	; at night all of the grass (or snow) is dark; by day the edge of a shadow can have the same colour, but only in a few places. Snow seen from above looks lighter
	isNight := (ColorShare(pBMArea, [0x17481F, 0x56646B, 0x5E6C75, 0x64757D]) >= 5)

	Gdip_DisposeImage(pBMArea)
	Send "{" RotDown " 4}"

	if isNight
		dm_SetStatus("Confirmed", "Night")
	else 
		dm_SetStatus("Aborting", "Not night")

	return isNight
}

dm_NightMemoryMatch(){
	; night (general) + no amulet + nightmm ready + night confirmed (last b/c reset)
	if (!dm_NightInterrupt() || dm_AmuletPrompt() || !dm_ClaimDue("NightMemoryMatch"))
			return
	dm_MemoryMatch("Night")
}
dm_NightInterrupt() => CheckNight=1 && (dm_ClaimDue("NightMemoryMatch") || !(StingerCheck=0 || (StingerDailyBonusCheck=1 && (nowUnix()-VBLastKilled)<79200)))
dm_ViciousBee(){
	if dm_locateVB() = 0
		VBEnd({ result: VBResults.notfound, reason: "All fields checked" })
}
/**
 * Check each enabled field for vicious
 * @returns {x < 0} if not enabled
 * @returns {x = 0} if all fields checked
 * @returns {x = 1} if success
 */
dm_locateVB(){ 
	global VBfieldStart, BeesAsleep, VBStart := nowUnix(), fieldsChecked := 0, attackingVB := 0
	; don't run if disabled or only daily bonus
	if (StingerCheck=0) || (StingerDailyBonusCheck=1 && (VBStart-VBLastKilled)<79200) {
		return -1 
	}

	static VBData := [
		{ field: "Pepper", enabled: StingerPepperCheck
		, bees: 35
		, reps: 1
		, lrdist: 20
		, fbdist: 7
		, initRight: 10
		, initFwd: 7 },

		{ field: "MountainTop", enabled: StingerMountainTopCheck
		, bees: 25
		, reps: 2
		, lrdist: 17
		, fbdist: 5.5
		, initRight: 8.5
		, initFwd: 10.5 },

		{ field: "Rose", enabled: StingerRoseCheck
		, bees: 15
		, reps: 2
		, lrdist: 13
		, fbdist: 6
		, initRight: 6.5
		, initFwd: 12 },

		{ field: "Cactus", enabled: StingerCactusCheck
		, bees: 15
		, reps: 1
		, lrdist: 26
		, fbdist: 5.5
		, initRight: 13
		, initFwd: 3.7 },

		{ field: "Spider", enabled: StingerSpiderCheck
		, bees: 5
		, reps: 2
		, lrdist: 21
		, fbdist: 5.7
		, initRight: 10.5
		, initFwd: 9.5 },

		{ field: "Clover", enabled: StingerCloverCheck
		, bees: 0
		, reps: 2
		, lrdist: 22
		, fbdist: 5.7
		, initRight: 11
		, initFwd: 10 }
	]

	for data in VBData { ; if no fields enabled, return
		if data.enabled
			break
		if A_Index = VBData.Length
			return -2
	}

	
	fought := 0 ; the character has been in the fight
	dm_setStatus("Starting", "Vicious Bee Cycle")
	dm_updateAction("Stingers")
	global VBIgnoreDead := 0
	dm_OpenChat(), Sleep(500)
	seen := dm_VBCheck(), VBIgnoreDead := (seen.result = VBResults.dead) ; it was defeated before this search
	fields := VBData.Clone()
	if (seen.result = VBResults.found) ; the chat already says where it attacks somebody: that field first
		for data in fields
			if (data.field = seen.field)
			{
				fields.InsertAt(1, fields.RemoveAt(A_Index))
				break
			}

	for data in fields
	{
		if !data.enabled || data.bees >= HiveBees
			continue
		; This is built into the game
		if (nowUnix() - VBStart) > 300
			return VBEnd({ result: VBResults.notfound, reason: "The night is over (5 minutes)" })

		fieldsChecked++
		global VBfieldStart := nowUnix()
		
		fieldloop:
		while (A_Index < 4) || attackingVB ; keep going to field if attacking vb, max 3 loops otherwise
		{
			dm_Reset(0, 2000, 0)
			dm_setStatus("Traveling", "Vicious Bee (" data.field ")" ((A_Index > 1) ? " — Attempt " A_Index : ""))
			; it is only there for 5 minutes. While searching, the bees wake up on the way to the field; back to a fight the macro waits for them
			if !attackingVB
				BeesAsleep := 0
			if (attackingVB && !fought && gone())
				return VBEnd({ result: VBResults.dead, reason: VBReasons.otherPlayer })
			dm_gotoField(data.field)
			
			if attackingVB {
				if (!fought && gone())
					return VBEnd({ result: VBResults.dead, reason: VBReasons.otherPlayer })
				fought := 1
				switch (vic := dm_killVB(data.field)).result {
					case VBResults.success, VBResults.failed: ; death message or timeout
						return VBEnd(vic)
					case VBResults.retry: ; return to field
						continue fieldloop
				}
			}
			dm_setStatus("Searching", "Vicious Bee (" data.field ")")

			if !DisableToolUse
				Click "Down"

			patterns := [
				dm_Walk(data.initRight, RightKey) "`n" dm_Walk(data.initFwd, FwdKey),
				dm_Walk(data.lrdist, LeftKey) "`n" dm_Walk(data.fbdist, BackKey) "`n" dm_Walk(data.lrdist, RightKey) "`n" dm_Walk(data.fbdist, BackKey),
				dm_Walk(data.lrdist, LeftKey)
			]

			Loop 3 { ; 1 alignment, 2 search
				i := A_Index
				Loop (i = 2 ? data.reps : 1) { ; only repeat for search pattern
					switch (vic := SearchforVB(patterns[i], data.field)).result {
						case VBResults.success, VBResults.failed, VBResults.dead: ; end loop
							return VBEnd(vic)
						case VBResults.found: ; the chat says it is in another field: go there
							for other in VBData
								if (other.field = vic.field) {
									if (!other.enabled || other.bees >= HiveBees)
										return VBEnd({ result: VBResults.notfound, reason: "It is in a field that is turned off (" vic.field ")" })
									dm_setStatus("Detected", "Vicious Bee (" vic.field ")")
									data := other, attackingVB := 1, VBfieldStart := nowUnix()
									continue fieldloop
								}
						case VBResults.retry: ; return to field
							fought := attackingVB
							continue fieldloop
					}
				}
			}

			; nothing found, no issues
			Click "Up"
			break fieldloop
		}
	}
	; vb not found
	return 0

	; another player defeated it before the character got there: not a win of ours
	gone() {
		if (dm_VBCheck().result != VBResults.dead)
			return 0
		dm_setStatus("Detected", "Vicious Bee - Killed")
		attackingVB := 0
		return 1
	}
}
/**
 * End cycle and send status message using vic Obj
 */
VBEnd(vic){
	global VBLastKilled
	Click "Up"

	dm_setStatus("Completed"
	, "Vicious Bee — " vic.result  " — " vic.reason
	. "`nTime: " DurationFromSeconds(nowUnix() - VBStart, "mm:ss") 
	. "`nFields Checked: " fieldsChecked)

	if vic.result = VBResults.success {
		dm_IncrementStat("ViciousKills")

		IniWrite((VBLastKilled:=nowUnix()), "settings\dm_config.ini", "Collect", "VBLastKilled")
		return 1
	}
}
/** 
 * Create a movement with vicious bee detection. Used in both find and attack VB
 * @returns {{result: found/dead/retry/0, reason?: youDied/inactivehoney}}
 */
WalkwithVBCheck(movement, search:=true, vars:=""){
    local inactiveHoney := 0
    dm_OpenChat() ; just to ensure that chat is open 😭
    start := nowUnix()
    dm_createWalk(movement, , vars)
    KeyWait "F14", "D T5 L"
    while (GetKeyState("F14") && nowUnix()-start <= 20) ;20sec timeout
    {
        vic := dm_VBCheck()
		if (youDied && vic.result != VBResults.dead) { ; before the rest: the line about the attack stays in the chat, and hid this
			dm_endWalk()
			return {result: VBResults.retry, reason: VBReasons.youDied}
		}
		switch {
			case vic.result:
				if (!search && vic.result = VBResults.found) ; we dont care if VB is detected during atk phase
					continue

				dm_endWalk()
				return vic
			case !dm_activeHoney():
				if (inactiveHoney++ >= 10) { ; just increase inactive honey counter, break on 10
					dm_endWalk()
					return {result: VBResults.retry, reason: VBReasons.inactivehoney}
            	}
			case youDied: ; retry field
				dm_endWalk()
            	return {result: VBResults.retry, reason: VBReasons.youDied}
		}
    }
    dm_endWalk()
    return { result: 0 }
}
/**
 * Search for vicious bee
 *  @returns {{result: found | dead | retry | 0 , reason?: otherplayer | inactivehoney | youDied}}
 *  @returns {{result: success | failed | retry , reason?: killed | timeout}} VB found
 */
SearchforVB(movement, field){
	static inactiveHoney := 0
	vic := WalkwithVBCheck(movement)
	switch vic.result {
		case VBResults.found: ; VB found bitmap found
			return (vic.field && vic.field != field) ? vic : dm_killVB(field)
		case VBResults.dead: ; VB dead bitmap found BEFORE VB found bitmap
			dm_setStatus("Detected", "Vicious Bee - Killed")
			vic.reason := VBReasons.otherPlayer
		case VBResults.retry: ; retry field: inactive honey/died
			if (vic.reason = VBReasons.inactivehoney) {
				if (++inactiveHoney >= 5) {
					inactiveHoney := 0
					dm_setStatus("Warning", "Vicious Bee — Inactive Honey — Retrying")
				} else {
					; don't retry yet: not enough inactive honey triggers
					vic.result := 0
				}
			}
	}

	return vic
}
/**
 * Kill vicious bee using battle pattern
 * @returns {{result: retry | success | failed}}
 */
dm_killVB(field) {
	global state:="Attacking", attackingVB := 1
	dm_setStatus("Attacking", "Vicious Bee (" field ")")

	battlepattern :=
	(
		dm_Walk(4, FwdKey) "
		Sleep 1000
		" dm_Walk(4, RightKey) "
		Sleep 1000
		" dm_Walk(4, BackKey) "
		Sleep 1000
		" dm_Walk(4, LeftKey)
	)

	; the AI walks the same square, but keeps out of the red spots where the spikes come up
	battle := battlepattern, vars := ""
	if (SpikeAI && dm_AiReady())
		battle := 'if dm_Ai.Dodge(12000)`n{`nSend "{F14 up}"`nreturn`n}`n' battlepattern, vars := dm_AiVars({front: 0, side: 0, frontMax: 7, sideMax: 7, turn: 0})

	while nowUnix()-VBfieldStart <= 300 { ; 5 minute timeout
		switch (vic := WalkwithVBCheck(battle, false, vars)).result {
			case VBResults.retry:
				dm_setStatus("Retrying", "Vicious Bee (" field ")")
				return vic
			case VBResults.dead:
				dm_setStatus("Killed", "Vicious Bee (" field ")")
				attackingVB := 0
				return {result: VBResults.success, reason: VBReasons.killed}
		}
	}
	dm_setStatus("Aborting", "Vicious Bee - Timeout")
	attackingVB := 0
	return {result: VBResults.failed, reason: VBReasons.timeout}
}
/**
 * Vicious bee detection using chat. The newest line about it counts, so older lines that are still there don't matter
 * @returns {{result: found/dead/0, field?: name of the field, "" if it can't be read}}
 */
dm_VBCheck() {
	global VBIgnoreDead
	static LastRan := 0
	GetRobloxClientPos()
	offsetY := GetYOffset()
	if (nowUnix()-LastRan>=40) { ; chat translucent after 3 seconds, text dissapears after 40 seconds
		if !GetKeyState("F14")
			dm_OpenChat()
		else
			hover()
		sleep 50
		LastRan := nowUnix()
	}

	vic := read()
	if (vic.result = VBResults.found && !attackingVB && dm_Ocr.Ready()) { ; the field behind the chat can look like that line: believe it only when it can be read as well
		if ((words := said(2000)) != "attacking")
			vic.result := (words = "defeated") ? VBResults.dead : 0
	} else if ((vic.result = VBResults.found || attackingVB) && said() = "defeated") ; the picture of that line isn't always recognised
		vic.result := VBResults.dead
	if (vic.result = VBResults.found) {
		VBIgnoreDead := 0
		if !vic.field { ; the chat is see-through: put the mouse over it to make it dark
			hover(), Sleep(400)
			if ((again := read()).result = VBResults.found)
				vic := again
		}
	} else if (vic.result = VBResults.dead && VBIgnoreDead)
		vic.result := 0
	return vic

	; what the newest line about it says, read as text: "attacking", "defeated" or "". Read again after 8 seconds
	said(again := 8000) {
		static verdict := "", LastRead := 0
		local w, h, pBMScreen, line, text, now := ""
		if (A_TickCount - LastRead < again || !dm_Ocr.Ready())
			return verdict
		hover(), Sleep(300)
		w := (windowWidth>=1195 ? 475 : Round(windowWidth/2.5)), h := (windowHeight>=1156 ? 334 : Max(320, Round(windowHeight/3.464)))
		pBMScreen := Gdip_BitmapFromScreen(windowX + windowWidth - 8 - w "|" windowY+offsetY+40 "|" w "|" h)
		for line in dm_Ocr.Lines(pBMScreen) {
			text := dm_Letters(line.text)
			if InStr(text, "viciousbee")
				now := InStr(text, "defeat") ? "defeated" : InStr(text, "attack") ? "attacking" : now
		}
		if (now != verdict) {
			try DirCreate("settings\diagnostics\vicious bee"), Gdip_SaveBitmapToFile(pBMScreen, "settings\diagnostics\vicious bee\" FormatTime(, "MMdd-HHmmss") " " (now ? now : "nothing") ".png"), dm_KeepNewest("settings\diagnostics\vicious bee\*.png", 40)
		}
		Gdip_DisposeImage(pBMScreen), LastRead := A_TickCount
		return verdict := now
	}
	hover() => (MouseMove(windowX + windowWidth - 22, windowY + offsetY + 60), Sleep(50), MouseMove(windowX+350, windowY+offsetY+100))
	read() {
		local vic, y, pos, w, h, pBMScreen
		w := (windowWidth>=1195 ? 475 : Round(windowWidth/2.5)), h := (windowHeight>=1156 ? 334 : Max(320, Round(windowHeight/3.464)))
		pBMScreen := Gdip_BitmapFromScreen(windowX + windowWidth - 8 - w "|" windowY+offsetY+40 "|" w "|" h)
		vic := { result: 0, field: "" }, y := 0
		Loop 20 ; the last line that says it was defeated
			if (Gdip_ImageSearch(pBMScreen, bitmaps["vbdefeated"], &pos, 0, y) = 1)
				vic.result := VBResults.dead, y := StrSplit(pos, ",")[2] + 8
			else
				break
		if (Gdip_ImageSearch(pBMScreen, bitmaps["vbattack"], &pos, 0, y) = 1) { ; attacks somebody after that
			pos := StrSplit(pos, ","), vic.result := VBResults.found
			vic.field := dm_Text.Best(pBMScreen, bitmaps["vbfield"], ["Pepper", "MountainTop", "Rose", "Cactus", "Spider", "Clover"], pos[1]+133, Max(0, pos[2]-1), 0, pos[2]+16, 650)
		}
		Gdip_DisposeImage(pBMScreen)
		return vic
	}
}
;//todo: make it work if someone has chat disabled
; open roblox chat
dm_OpenChat(msg:="") {
    PrevKeyDelay := A_KeyDelay
    SetKeyDelay 50
	Send "{" SC_Slash "}" msg "`n"
    SetKeyDelay PrevKeyDelay
}
dm_IncrementStat(stat, amount:=1){ ; //todo: add to Quests/Bugrun when they are rewritten
	global TotalBossKills, SessionBossKills
	, TotalViciousKills, SessionViciousKills
	, TotalBugKills, SessionBugKills
	, TotalPlanters, SessionPlanters
	, TotalQuestsDone, SessionQuestsDone
	, TotalDisconnects, SessionDisconnects
	StatEnum := Map("BossKills",1
		,"ViciousKills",2
		,"BugKills",3
		,"Planters",4
		,"QuestsDone",5
		,"Disconnects",6
	)
	IniWrite (++Total%stat%), "settings\dm_config.ini", "Status", "Total" stat
	IniWrite (++Session%stat%), "settings\dm_config.ini", "Status", "Session" stat
	PostSubmacroMessage("StatMonitor", 0x5555, StatEnum[stat], amount)
}
