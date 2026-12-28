/*
Diablo Macro - boosts: the field boosters, the Wind Shrine, the Sticker Stack, and holding a boost in the gathering field with dice and
glitter ("Auto Field Boost"). When something can be claimed again is kept in claim_times.ahk.
*/

dm_Boost() {
	global QuestBoostCheck, QuestGatherField
	if (dm_NightInterrupt() || dm_MondoInterrupt())
		return
	dm_StickerStack()
	; while there is a field to gather in for a quest, boosts wait, unless the player wants them then too
	if (!QuestBoostCheck && QuestGatherField && QuestGatherField != "None")
		return
	dm_shrine()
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
	global FieldNextBoostedBy, ShrineAmount1, ShrineAmount2, ShrineIndex1, ShrineIndex2 ; names that are only put together elsewhere must be written out once
	%name% := value
	IniWrite value, "settings\dm_config.ini", part, name
}

;;;;;;;; Sticker Stack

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
	if !StickerStackCheck ; nothing left to give: it was turned off
		return
	dm_BoostNote("LastStickerStack", nowUnix())
	if !StickerStackMode { ; the time is read from the game
		MainGui["StickerStackTimer"].Value := StickerStackTimer
		dm_BoostNote("StickerStackTimer", StickerStackTimer)
	}
}
; in front of the stack: gives a sticker, or tickets
dm_StackSticker() {
	global
	local view, spot, time, given := "", kind, left, top, asked := 0, picture
	dm_PressE()
	Sleep 500
	GetRobloxClientPos()
	left := windowX + windowWidth // 2 - 275, top := windowY + 4 * windowHeight // 10
	view := Gdip_BitmapFromScreen(left "|" top "|550|220")
	if (time := StackTime(view, bitmaps["stickerstackdigits"])) {
		dm_setStatus("Detected", "Stack Boost Time: " hmsFromSeconds(time))
		if !StickerStackMode
			StickerStackTimer := time
	} else {
		dm_setStatus("Warning", "Stack Boost time not readable, using " hmsFromSeconds(StickerStackTimer))
		try DirCreate("settings\diagnostics"), Gdip_SaveBitmapToFile(view, "settings\diagnostics\sticker_stack.png")
	}
	; ordinary stickers first; hive skins, cub skins and vouchers only where the player allows them
	if InStr(StickerStackItem, "Sticker")
		for kind in [["stickernormal", "Sticker", 1], ["stickernormalalt", "Sticker", 1], ["stickerhive", "Hive Skin", StickerStackHive], ["stickercub", "Cub Skin", StickerStackCub], ["stickervoucher", "Voucher", StickerStackVoucher]]
			if (kind[3] = 1 && Gdip_ImageSearch(view, bitmaps[kind[1]], &spot, , , 275, , 25) = 1) {
				given := kind[2], spot := StrSplit(spot, ",")
				break
			}
	Gdip_DisposeImage(view)
	if (given != "") {
		MouseMove left + spot[1] + 26, top + spot[2] - 10
		if !StickerStackMode
			StickerStackTimer += 10 ; each sticker makes it a little longer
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
	; special ones are asked for several times, ordinary ones not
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
	if !asked {
		dm_StackOff("No Tickets left to use!")
		return
	}
	Sleep 2000
	dm_setStatus("Collected", "Sticker Stack")
}
dm_StackOff(why) {
	global StickerStackCheck
	dm_setStatus("Error", why "`nSticker Stack has been disabled.")
	StickerStackCheck := 0
	Sleep 500
	dm_PressE() ; closes the window
}

;;;;;;;; Wind Shrine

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
	}
	dm_BoostNote("LastShrine", nowUnix(), "Shrine"), dm_BoostNote("ShrineRot", ShrineRot, "Shrine")
}
; in front of the shrine: leafs through the items to the wanted one, gives it, and picks up what falls. 1: done
dm_ShrineGive() {
	global
	local item := ShrineItem%ShrineRot%, named := SubStr(item, 1, 1) = "=", x, y, view, spot, there, looks := named ? 110 : 60, hwnd
	dm_PressE()
	Sleep 2000 + KeyDelay
	GetRobloxClientPos(hwnd := GetRobloxHWND())
	x := windowX + Floor(0.515 * windowWidth), y := windowY + Floor(0.535 * windowHeight)
	MouseMove windowX + windowWidth // 2, windowY + Floor(0.74 * windowHeight) - 5 ; the text of the shrine
	Sleep 150
	Click
	Sleep 300
	Loop {
		Sleep 150
		if named ; typed by the player: read by its name
			there := dm_ShrineShows(SubStr(item, 2))
		else {
			view := Gdip_BitmapFromScreen(x - 250 "|" y - 100 "|500|300")
			there := Gdip_ImageSearch(view, Shrine[item], , , , , , 2, , 4) > 0
			Gdip_DisposeImage(view)
			there := there || dm_ShrineShows(item)
		}
		if there
			break
		if (A_Index = looks)
			return 0
		MouseMove x + 157, y - 45 ; next item
		Sleep 150
		Click
		Sleep 100
	}
	Sleep 200
	MouseMove x + 157, y + 40 ; one more of it
	Sleep 150
	Loop ShrineAmount%ShrineRot% - 1 {
		Click
		Sleep 35
	}
	Sleep 300
	MouseMove x - 72, y + 116 ; donate
	Sleep 150
	Click
	Sleep 2000
	GetRobloxClientPos(hwnd)
	x := windowX + windowWidth // 2, y := windowY + 2 * windowHeight // 3
	Loop 500 { ; what the shrine says, until its box is gone
		view := Gdip_BitmapFromScreen(x - 50 "|" y "|100|" windowHeight // 3)
		there := Gdip_ImageSearch(view, bitmaps["dialog"], &spot, , , , , 10, , 3) = 1
		Gdip_DisposeImage(view)
		if !there
			break
		MouseMove x, y + StrSplit(spot, ",")[2] - 15
		Click
		Sleep 150
	}
	Sleep 500
	; around the shrine to its right side, then to and fro on the right, in front, and on the left of it
	dm_createWalk(Legs("fr7 f10 fr10 b9 r2 b1.75 l3  4x(l5 b1.5 r5 b1.5)  2x(l15 f1 r15 f1)  l15  4x(f1.5 r5 f1.5 l5)"))
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T60 L"
	dm_endWalk()
	dm_setStatus("Collected", "Wind Shrine")
	if (ShrineIndex%ShrineRot% != "Infinite") {
		dm_BoostNote("ShrineIndex" ShrineRot, ShrineIndex%ShrineRot% - 1, "Shrine")
		MainGui["ShrineData" ShrineRot].Text := "(" ShrineAmount%ShrineRot% ") [" ShrineIndex%ShrineRot% "]"
	}
	ShrineRot := 3 - ShrineRot
	dm_ShrineRotation()
	return 1
}
; two items take turns. Goes on to the other one when this one is used up, and turns the shrine off when both are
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

;;;;;;;; field boosters

; Goes to one booster when the last boost is long enough ago. They take turns in the chosen order, so that one that is ready early doesn't
; keep the others from their turn. Quests can ask for the red or blue one
dm_toAnyBooster() {
	global
	static before := ""
	local list := [], name, one, at := 0, coconut := BoostChaserCheck && CoconutBoosterCheck && CoconutDisCheck
	if (nowUnix() - Max(LastBlueBoost, LastRedBoost, LastMountainBoost, coconut ? LastCoconutDis : 1) <= FieldBoosterMins * 60)
		return
	if (coconut && dm_ClaimReady("CoconutDis")) {
		dm_updateAction("Booster"), dm_toBooster("coconut")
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
			dm_updateAction("Booster"), dm_toBooster(StrLower(name))
			return
		}
	}
}

; to a booster ("blue", "red", "mountain", or "coconut"), uses it, and looks which field it has boosted
dm_toBooster(which) {
	global
	local claim := (which = "coconut") ? "CoconutDis" : StrTitle(which) "Boost", field, booster
	dm_ClaimResult(claim, "")
	Loop 2 {
		dm_Reset(0)
		dm_setStatus("Traveling", ((which = "mountain") ? "Mountain Top Booster" : StrTitle(which) " Field Booster") (A_Index = 2 ? " (Attempt 2)" : ""))
		(which = "coconut") ? dm_gotoCollect("coconutdis") : dm_gotoBooster(which)
		if (dm_imgSearch("e_button.png", 30, "high")[1] = 0)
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
	; out of the booster's light, where the buffs can be read; the red one stands under the list of players
	dm_createWalk(Legs((which = "mountain") ? "l8" : (which = "red") ? "b8 fr9" : "r8"))
	KeyWait "F14", "D T5 L"
	KeyWait "F14", "T10 L"
	dm_endWalk()
	Loop 10 {
		for field, booster in FieldBoosters()
			if ((which = "coconut" ? field = "coconut" : booster[1] = which) && dm_fieldBoostCheck(field, 1)) {
				RecentFBoost := StrTitle(field)
				dm_setStatus("Boosted", RecentFBoost)
				return
			}
		Sleep 200
	}
	dm_setStatus("Failed", "Could not find field boost!")
}

; Is there a boost for a field among the buffs? Winds boost fields too, with the same picture on a grey ground; the one of boosters, dice and
; glitter is yellow. `variant`: which picture of the field
dm_fieldBoostCheck(field, variant := 0) {
	global windowX, windowY, windowWidth, bitmaps
	static view := 0, taken := 0, size := 38
	local hwnd := GetRobloxHWND(), top, x, picture := bitmaps["boost"][StrReplace(field, " ") variant], spread := (variant = 0 || variant = 1) ? 35 : 50
	GetRobloxClientPos(hwnd)
	top := windowY + GetYOffset(hwnd) + 36
	; often asked for one field after the other: one look at the screen serves for a quarter of a second
	if (!view || A_TickCount - taken > 250 || view.x != windowX || view.y != top || view.w != windowWidth)
		view := dm_Picture(windowX, top, windowWidth, size), taken := A_TickCount
	Loop windowWidth // size {
		x := (A_Index - 1) * size
		if (Gdip_ImageSearch(view.bitmap, picture, , x, , x + size, , spread) && dm_NearColour(view.Color(windowX + x, top + size - 1), 0xCCB84E, 21))
			return 1
	}
	return 0
}
dm_NearColour(colour, other, by) {
	Loop 3 {
		if (Abs((colour & 255) - (other & 255)) > by)
			return 0
		colour >>= 8, other >>= 8
	}
	return 1
}

;;;;;;;; Auto Field Boost: the gathering field stays boosted. A boost lasts 15 minutes and each further one within that time adds a stack,
; so it is renewed by the booster of the field, dice, and glitter in turns

dm_BoosterOf(field) {
	for name, booster in FieldBoosters()
		if (name = field)
			return {name: booster[1], stacks: booster[2], by: (booster[1] = "none") ? "" : SubStr(booster[1], 1, 1) "booster"}
	return {name: "none", stacks: 0, by: ""}
}
; decides at the hive and while gathering whether it is time, and with what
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
	if (since >= 900) ; it ran out, so the next one starts anew
		dm_BoostNote("FieldBoostStacks", 0), dm_BoostNote("FieldLastBoostedBy", "None")
	if (AFBFieldEnable && booster.name != "none" && nowUnix() - Last%booster.name%Boost > 2700)
		AFBuseBooster := 1
	; dice and glitter each have a pause of their own, so they take turns when both are allowed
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
	try AFBGui["AutoFieldBoostActive"].Value := 0
	MainGui["AutoFieldBoostButton"].Text := "Auto Field Boost`n[OFF]"
	dm_BoostNote("AutoFieldBoostActive", 0)
}
; one of dice and glitter has reached its limit
dm_FieldBoostUsedUp(which) {
	global
	try AFBGui[which].Value := 0
	dm_BoostNote(which, 0)
	if (!AFBDiceEnable && !AFBGlitterEnable)
		dm_FieldBoostOff()
}
; the field has its boost: note by what, and what comes next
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
	if !dm_fieldBoostCheck(CurrentField) ; it was another field's turn
		return
	dm_setStatus(0, "Field was Boosted: Booster")
	dm_FieldBoosted(booster.by, booster.stacks)
}
; called again and again beside the gathering: rolls until the dice hit this field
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
	if !dm_fieldBoostCheck(CurrentField) ; tried again at the next look
		return
	AFBuseGlitter := 0
	dm_setStatus(0, "Field was Boosted: Glitter")
	dm_BoostNote("AFBglitterUsed", AFBglitterUsed + 1)
	if (AFBGlitterLimitEnable && AFBglitterUsed >= AFBGlitterLimit)
		dm_FieldBoostUsedUp("AFBGlitterEnable")
	dm_FieldBoosted("glitter", 1)
}
