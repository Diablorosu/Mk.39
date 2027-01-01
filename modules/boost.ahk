dm_Boost() {
	global QuestBoostCheck, QuestGatherField
	if (dm_NightInterrupt() || dm_MondoInterrupt())
		return
	dm_StickerStack()
	dm_shrine()
	if (!QuestBoostCheck && QuestGatherField && QuestGatherField != "None")
		return
	dm_toAnyBooster()
}
dm_PressE() {
	global SC_E
	dm_SendInput "{" SC_E " down}"
	Sleep 100
	dm_SendInput "{" SC_E " up}"
}
dm_BoostNote(name, value, part := "Boost") {
	global
	global FieldNextBoostedBy, ShrineAmount1, ShrineAmount2, ShrineIndex1, ShrineIndex2
	%name% := value
	IniWrite value, "settings\dm_config.ini", part, name
}
dm_StickerStack() {
	global
	if (!StickerStackCheck || nowUnix() - LastStickerStack <= StickerStackTimer)
		return
	Loop 2 {
		dm_Reset()
		dm_setStatus("Traveling", "Sticker Stack" (A_Index > 1 ? " (Attempt 2)" : ""))
		dm_gotoCollect("stickerstack")
		if (dm_imgSearch("e_button.png", 30, "high")[1] = 0) {
			dm_StackSticker()
			break
		}
		if dm_OnCooldown(1)
			break
	}
	if !StickerStackCheck
		return
	dm_BoostNote("LastStickerStack", nowUnix())
	if !StickerStackMode {
		Desk.Show("StickerStackTimer")
		dm_BoostNote("StickerStackTimer", StickerStackTimer)
	}
}
dm_StackSticker() {
	global
	local view, spot, time, given := "", kind, left, top, asked := 0, open
	dm_PressE()
	Sleep 500
	dm_GamePlace()
	left := windowX + windowWidth // 2 - 275, top := windowY + 4 * windowHeight // 10
	view := Gdip_BitmapFromScreen(left "|" top "|550|220"), open := dm_StackOpen(view)
	if (time := StackTime(view)) {
		dm_setStatus("Detected", "Stack Boost Time: " hmsFromSeconds(time))
		if !StickerStackMode
			StickerStackTimer := time
	} else {
		dm_setStatus("Warning", "Stack Boost time not readable, using " hmsFromSeconds(StickerStackTimer))
		try DirCreate("settings\diagnostics"), Gdip_SaveBitmapToFile(view, "settings\diagnostics\sticker_stack.png")
	}
	Gdip_DisposeImage(view)
	if (!open && !time) {
		dm_setStatus("Failed", "Sticker Stack: its window didn't open")
		return
	}
	if InStr(StickerStackItem, "Sticker")
		for kind in [["stickernormal", "Sticker", 1], ["stickerhive", "Hive Skin", StickerStackHive], ["stickercub", "Cub Skin", StickerStackCub], ["stickervoucher", "Voucher", StickerStackVoucher]]
			if (kind[3] = 1 && GamePictures.Known(kind[1]) && (spot := dm_StackFind(bitmaps[kind[1]], left, top))) {
				given := kind[2]
				break
			}
	if (given != "") {
		MouseMove left + spot[1] + 24, top + spot[2] - 10
		if !StickerStackMode
			StickerStackTimer += 10
	} else if InStr(StickerStackItem, "Tickets") {
		given := "Tickets"
		MouseMove windowX + windowWidth // 2 + 105, top - 78
	} else {
		dm_StackOff("No Stickers left to stack!")
		return
	}
	dm_setStatus("Stacking", given)
	Sleep 100
	Click
	Loop 16 {
		Sleep 250
		if dm_Answer("yes") {
			if (++asked >= 4 && (given = "Sticker" || given = "Tickets")) {
				dm_setStatus("Error", "Yes/No appeared too many times!")
				Sleep 500
				dm_PressE()
				return
			}
		} else if asked
			break
	}
	if (!asked && given != "Tickets") {
		if !StickerStackMode
			StickerStackTimer -= 10
		dm_setStatus("Failed", "Sticker Stack: the game didn't ask about the " given)
		dm_PressE()
		return
	}
	if !asked {
		dm_StackOff("No Tickets left to use!")
		return
	}
	Sleep 2000
	dm_setStatus("Collected", "Sticker Stack")
}
; every sticker has a small white badge at its lower left that tells its kind. Looks for one through the whole list, from the top
dm_StackFind(badge, left, top) {
	local view, spot, seen, look, last := ""
	MouseMove left + 262, top + 120
	Sleep 100
	Loop 3 {
		Send "{WheelUp 15}"
		Sleep 100
	}
	Loop 60 {
		Sleep 300
		view := Gdip_BitmapFromScreen(left "|" top "|550|220")
		seen := dm_StackOpen(view) && dm_Seen(view, badge, &spot, , 30, 265, , 25) = 1, look := seen ? "" : dm_StackLooks(view)
		Gdip_DisposeImage(view)
		if seen
			return StrSplit(spot, ",")
		if (look = last)
			return 0
		last := look
		Send "{WheelDown}"
	}
	return 0
}
dm_StackLooks(view) {
	local look := "", at := 0
	Loop 1200
		at := A_Index - 1, look .= Chr(32 + (Gdip_GetPixel(view, 12 + Mod(at, 40) * 6, 20 + at // 40 * 6) >> 10 & 63))
	return look
}
dm_StackOpen(view) {
	local y, color
	for y in [20, 120, 200] {
		color := Gdip_GetPixel(view, 8, y)
		if (Abs((color >> 16 & 255) - 34) > 12 || Abs((color >> 8 & 255) - 87) > 12 || Abs((color & 255) - 168) > 12)
			return 0
	}
	return 1
}
dm_StackOff(why) {
	global StickerStackCheck
	dm_setStatus("Error", why "`nSticker Stack has been disabled.")
	StickerStackCheck := 0
	Sleep 500
	dm_PressE()
}
dm_shrine() {
	global
	dm_ShrineRotation()
	if (!ShrineCheck || nowUnix() - LastShrine <= 3600)
		return
	Loop 2 {
		dm_Reset()
		dm_setStatus("Traveling", "Wind Shrine" (A_Index > 1 ? " (Attempt 2)" : ""))
		dm_gotoCollect("WindShrine")
		if (dm_imgSearch("e_button.png", 30, "high")[1] = 0) {
			if dm_ShrineGive()
				break
			if (A_Index = 2)
				dm_setStatus("Failed", "Wind shrine")
		} else if dm_OnCooldown()
			break
		else if (A_Index = 2)
			dm_setStatus("Failed", "Wind Shrine not reached, trying again in an hour")
	}
	dm_BoostNote("LastShrine", nowUnix(), "Shrine"), dm_BoostNote("ShrineRot", ShrineRot, "Shrine")
}
dm_ShrineGive() {
	global
	local item := ShrineItem%ShrineRot%, named := SubStr(item, 1, 1) = "=", x, y, view, spot, there, looks := named ? 110 : 60, hwnd
	dm_PressE()
	Sleep 2000 + KeyDelay
	dm_GamePlace(hwnd := dm_Game())
	x := windowX + Floor(0.515 * windowWidth), y := windowY + Floor(0.535 * windowHeight)
	MouseMove windowX + windowWidth // 2, windowY + Floor(0.74 * windowHeight) - 5
	Sleep 150
	Click
	Sleep 300
	Loop {
		Sleep 150
		if dm_ShrineShows(named ? SubStr(item, 2) : item)
			break
		if (A_Index = looks)
			return 0
		MouseMove x + 157, y - 45
		Sleep 150
		Click
		Sleep 100
	}
	Sleep 200
	MouseMove x + 157, y + 40
	Sleep 150
	Loop ShrineAmount%ShrineRot% - 1 {
		Click
		Sleep 35
	}
	Sleep 300
	MouseMove x - 72, y + 116
	Sleep 150
	Click
	Sleep 2000
	dm_GamePlace(hwnd)
	x := windowX + windowWidth // 2, y := windowY + 2 * windowHeight // 3
	Loop 500 {
		view := Gdip_BitmapFromScreen(x - 50 "|" y "|100|" windowHeight // 3)
		there := dm_Seen(view, bitmaps["dialog"], &spot, , , , , 10, , 3) = 1
		Gdip_DisposeImage(view)
		if !there
			break
		MouseMove x, y + StrSplit(spot, ",")[2] - 15
		Click
		Sleep 150
	}
	Sleep 500
	dm_createWalk(Legs("fr7 f10 fr10 b9 r2 b1.75 l3  4x(l5 b1.5 r5 b1.5)  2x(l15 f1 r15 f1)  l15  4x(f1.5 r5 f1.5 l5)"))
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T60 L"
	dm_endWalk()
	dm_setStatus("Collected", "Wind Shrine")
	if (ShrineIndex%ShrineRot% != "Infinite") {
		dm_BoostNote("ShrineIndex" ShrineRot, ShrineIndex%ShrineRot% - 1, "Shrine")
		Desk.Show("ShrineIndex" ShrineRot)
	}
	ShrineRot := 3 - ShrineRot
	dm_ShrineRotation()
	return 1
}
dm_ShrineRotation() {
	global
	Loop 2 {
		if (ShrineItem%ShrineRot% != "None" && ShrineItem%ShrineRot% != "" && (ShrineIndex%ShrineRot% = "Infinite" || ShrineIndex%ShrineRot% > 0)) {
			dm_BoostNote("ShrineCheck", 1, "Shrine")
			return
		}
		ShrineRot := 3 - ShrineRot
	}
	if ShrineCheck {
		dm_BoostNote("ShrineCheck", 0, "Shrine")
		dm_setStatus("Confirmed", "No more items to rotate through. Turning shrine off")
	}
}
dm_toAnyBooster() {
	global
	static before := ""
	local list := [], name, one, at := 0, coconut := BoostChaserCheck && CoconutBoosterCheck && CoconutDisCheck
	if (nowUnix() - Max(LastBlueBoost, LastRedBoost, LastMountainBoost, coconut ? LastCoconutDis : 1) <= FieldBoosterMins * 60)
		return
	if (coconut && dm_ClaimReady("CoconutDis")) {
		dm_toBooster("coconut")
		return
	}
	Add(name) {
		for one in list
			if (one = name)
				return
		list.Push(name)
	}
	Loop 3 {
		if (FieldBooster%A_Index% = "None")
			break
		Add(StrTitle(FieldBooster%A_Index%))
	}
	if QuestRedBoost
		Add("Red")
	if QuestBlueBoost
		Add("Blue")
	for one in list
		if (one = before)
			at := A_Index
	Loop list.Length {
		name := list[Mod(at + A_Index - 1, list.Length) + 1]
		if dm_ClaimReady(name "Boost") {
			before := name
			dm_toBooster(StrLower(name))
			return
		}
	}
}
dm_toBooster(which) {
	global
	local claim := (which = "coconut") ? "CoconutDis" : StrTitle(which) "Boost", field, booster
	dm_ClaimResult(claim, "")
	Loop 2 {
		dm_Reset(0)
		dm_setStatus("Traveling", ((which = "mountain") ? "Mountain Top Booster" : StrTitle(which) " Field Booster") (A_Index = 2 ? " (Attempt 2)" : ""))
		(which = "coconut") ? dm_gotoCollect("coconutdis") : dm_gotoBooster(which)
		if (dm_imgSearch("e_button.png", 30, "high")[1] = 0 && !dm_WrongSign())
			break
		if dm_ClaimBlocked(claim)
			return
		if (A_Index = 2) {
			dm_ClaimEnd(claim)
			return
		}
	}
	dm_PressE()
	dm_ClaimDone(claim)
	Sleep 1000
	dm_createWalk(Legs((which = "mountain") ? "l8" : (which = "red") ? "b8 fr9" : "r8"))
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T10 L"
	dm_endWalk()
	Loop 10 {
		for field, booster in FieldBoosters()
			if ((which = "coconut" ? field = "coconut" : booster[1] = which) && dm_fieldBoostCheck(field)) {
				RecentFBoost := StrTitle(field)
				dm_setStatus("Boosted", RecentFBoost)
				return
			}
		names := []
		for field in FieldBoosters()
			names.Push(field)
		if (A_Index < 4)
			FieldBoosts.Learn(names)
		Sleep 200
	}
	dm_setStatus("Failed", "Could not find field boost!")
}
dm_fieldBoostCheck(field, alone := 0) {
	times := FieldBoosts.Now().Get(StrReplace(StrLower(field), " "), 0)
	return alone ? times = 1 : times > 0
}
dm_BoosterOf(field) {
	for name, booster in FieldBoosters()
		if (name = field)
			return {name: booster[1], stacks: booster[2], by: (booster[1] = "none") ? "" : SubStr(booster[1], 1, 1) "booster"}
	return {name: "none", stacks: 0, by: ""}
}
dm_AutoFieldBoost(field) {
	global
	local since := nowUnix() - FieldLastBoosted, booster := dm_BoosterOf(field)
	if !AutoFieldBoostActive
		return
	if (AFBHoursLimitEnable && nowUnix() - serverStart > AFBHoursLimit * 3600) {
		dm_FieldBoostOff()
		return
	}
	if (AFBrollingDice || (since >= 0 && since <= AutoFieldBoostRefresh * 60))
		return
	if (since >= 900)
		dm_BoostNote("FieldBoostStacks", 0), dm_BoostNote("FieldLastBoostedBy", "None")
	if (AFBFieldEnable && booster.name != "none" && nowUnix() - Last%booster.name%Boost > 2700)
		AFBuseBooster := 1
	if (AFBDiceEnable && (FieldLastBoostedBy != "dice" || !AFBGlitterEnable)) {
		AFBrollingDice := 1
		dm_setStatus(0, "Boosting Field: Dice")
	} else if (AFBGlitterEnable && FieldLastBoostedBy != "glitter") {
		AFBuseGlitter := 1
		dm_setStatus(0, "Boosting Field: Glitter")
	}
}
dm_FieldBoostOff() {
	global
	dm_KeepSetting("AutoFieldBoostActive", 0)
}
dm_FieldBoostUsedUp(which) {
	global
	try AFBGui[which].Value := 0
	dm_BoostNote(which, 0)
	if (!AFBDiceEnable && !AFBGlitterEnable)
		dm_FieldBoostOff()
}
dm_FieldBoosted(by, stacks) {
	global
	local booster := dm_BoosterOf(CurrentField), ready, next
	dm_BoostNote("FieldLastBoosted", nowUnix()), dm_BoostNote("FieldLastBoostedBy", by), dm_BoostNote("FieldBoostStacks", FieldBoostStacks + stacks)
	ready := AFBFieldEnable && booster.name != "none" && by != booster.by && nowUnix() - Last%booster.name%Boost > 3600 - AutoFieldBoostRefresh * 60
	if ready
		next := booster.by
	else if (by = "dice")
		next := AFBGlitterEnable ? "glitter" : "dice"
	else if (by = "glitter")
		next := AFBDiceEnable ? "dice" : "glitter"
	else
		next := AFBDiceEnable ? "dice" : AFBGlitterEnable ? "glitter" : by
	dm_BoostNote("FieldNextBoostedBy", next)
}
dm_fieldBoostBooster() {
	global
	local booster := dm_BoosterOf(CurrentField)
	if !AFBuseBooster
		return
	AFBuseBooster := 0
	if (booster.name = "none")
		return
	dm_setStatus(0, "Boosting Field: Booster")
	dm_toBooster(booster.name)
	Sleep 5000
	if !dm_fieldBoostCheck(CurrentField)
		return
	dm_setStatus(0, "Field was Boosted: Booster")
	dm_FieldBoosted(booster.by, booster.stacks)
}
dm_fieldBoostDice() {
	global
	if dm_fieldBoostCheck(CurrentField) {
		AFBrollingDice := 0
		dm_setStatus(0, "Field was Boosted: Dice")
		dm_FieldBoosted("dice", FieldLastBoostedBy != "dice" || FieldBoostStacks = 0)
		return
	}
	Send "{sc00" AFBDiceHotbar + 1 "}"
	dm_BoostNote("AFBdiceUsed", AFBdiceUsed + 1)
	if (AFBDiceLimitEnable && AFBdiceUsed >= AFBDiceLimit) {
		AFBrollingDice := 0
		dm_FieldBoostUsedUp("AFBDiceEnable")
	}
}
dm_fieldBoostGlitter() {
	global
	if !AFBuseGlitter
		return
	Send "{sc00" AFBGlitterHotbar + 1 "}"
	Sleep 2000
	if !dm_fieldBoostCheck(CurrentField)
		return
	AFBuseGlitter := 0
	dm_setStatus(0, "Field was Boosted: Glitter")
	dm_BoostNote("AFBglitterUsed", AFBglitterUsed + 1)
	if (AFBGlitterLimitEnable && AFBglitterUsed >= AFBGlitterLimit)
		dm_FieldBoostUsedUp("AFBGlitterEnable")
	dm_FieldBoosted("glitter", 1)
}
