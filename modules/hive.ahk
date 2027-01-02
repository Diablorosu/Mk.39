dm_ConfirmAtHive() {
	global OwnHive
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + dm_GameTop() "|400|125"), found := 0
	for name in ["makehoney", "collectpollen", "collectpollen2"]
		found := found || dm_Seen(view, bitmaps[name], , , , , , 2, , 2) = 1
	Gdip_DisposeImage(view)
	if (found := found || dm_HiveWords())
		OwnHive := HiveSlot
	return dm_SignKnown("hive", found ? 1 : 0)
}
dm_HiveWords(only := "") {
	static read := -500, letters := ""
	if (A_TickCount - read >= 500) {
		letters := "", read := A_TickCount
		if dm_Ocr.Ready()
			dm_SignText(&text), letters := dm_Letters(text)
	}
	for words in only ? [only] : ["Make Honey", "Collect Pollen", "Flower Fields"]
		if InStr(letters, dm_Letters(words))
			return 1
	return 0
}
dm_AtOwnHive() {
	global OwnHive
	static guest := 0
	dm_GameFront(), dm_GamePlace()
	if dm_ConfirmAtHive()
		return (guest := 0, 1)
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + dm_GameTop() "|400|125")
	any := dm_Seen(view, bitmaps["e_button"], , , , , , 30) = 1, Gdip_DisposeImage(view)
	if (!any || dm_ClaimSign())
		return 0
	if !(dm_Ocr.Ready() && dm_Letters(dm_SignText()) ~= "trade|request")
		return 1
	if (OwnHive = HiveSlot && !guest)
		return guest := 1
	return OwnHive := guest := 0
}
dm_TakeHive() {
	order := [], at := HiveSlot
	Loop HiveSlot
		order.Push(HiveSlot - A_Index + 1)
	Loop 6 - HiveSlot
		order.Push(HiveSlot + A_Index)
	for number in order {
		if (number != at)
			dm_WalkCode(dm_Walk(9.2 * Abs(number - at), (number < at) ? RightKey : LeftKey)), at := number, Sleep(500)
		if dm_ConfirmAtHive()
			return (dm_HiveNumber(number), 1)
		if !dm_ClaimSign()
			continue
		Loop 3 {
			dm_GameFront()
			Send "{" SC_E " down}"
			Sleep 100
			Send "{" SC_E " up}"
			waited := 0
			while ((free := dm_ClaimSign()) && ++waited < 20)
				Sleep 100
			if !free {
				dm_setStatus("Claimed", "Hive Slot " number), dm_HiveNumber(number)
				return 1
			}
		}
	}
	dm_setStatus("Failed", "No own or free hive found")
	return 0
}
dm_HiveNumber(number) => (number != HiveSlot) ? dm_KeepSetting("HiveSlot", number) : 0
dm_SpawnToHive(number) {
	side := 9.2 * (number - 3), code := "", ahead := 22 - Abs(side)
	if side
		code .= "dm_Walk(" Round(Min(Abs(side), 20) * 1.41, 1) ", " (side < 0 ? "RightKey" : "LeftKey") ", FwdKey)`n"
	if (Abs(side) > 20)
		code .= "dm_Walk(" Round(Abs(side) - 20, 1) ", LeftKey)`n"
	if (ahead > 2)
		code .= "dm_Walk(" Round(ahead, 1) ", FwdKey)`n"
	return code "dm_Walk(4, BackKey)`n"
}
dm_findHiveSlot() {
	global HiveConfirmed
	back := LeftKey
	dm_GamePlace(dm_Game())
	MouseMove windowX + 350, windowY + dm_GameTop() + 100
	if dm_HiveWords("Open Shop")
		dm_WalkCode(Machines.Steps("f10 b2 r20 l10 f60 b5 r60"))
	past := 280000 / MoveSpeedNum
	Look()
	; the first goes left and back first, to leave the gap beside the last hive, the second starts from the fence of Dandelion Field
	for way in ["l45 b25 l12 f60 b5 r45", "b4 r60 f10 b2 r20 l10 f60 b5 r60"] {
		if (HiveConfirmed || A_Index = 2 && dm_BagPercent() < 30)
			break
		dm_setStatus("Searching", "Hive not found - trying again, bag " Round(dm_BagPercent()) "%")
		dm_WalkCode(Machines.Steps(way)), Look()
	}
	if HiveConfirmed
		dm_convert()
	else
		dm_setStatus("Failed", "Hive not found, bag " Round(dm_BagPercent()) "%")
	return HiveConfirmed
	Look() {
		if (Find(), !HiveConfirmed)
			return
		HiveConfirmed := 0
		Loop 14 { ; it runs on past the hive, further with Haste, and comes back in steps
			Sleep 500
			if (HiveConfirmed := dm_ConfirmAtHive())
				break
			if (A_Index > 1)
				dm_WalkCode(dm_Walk(2.5, back))
			else if Along(back, 1500)
				back := (back = LeftKey) ? RightKey : LeftKey
		}
	}
	Find() {
		if (HiveConfirmed := dm_ConfirmAtHive())
			back := RightKey
		else if (HiveConfirmed := Along(LeftKey, past))
			back := RightKey
		else if (HiveConfirmed := InSteps(RightKey, 22, 2.5))
			back := LeftKey
		else
			Loop 2 {
				dm_WalkCode(dm_Walk(3, BackKey))
				if (HiveConfirmed := Along(LeftKey, past)) {
					back := RightKey
					break
				}
				back := LeftKey
				if (HiveConfirmed := InSteps(RightKey, 22, 2.5))
					break
			}
	}
	Along(key, most) {
		until_ := A_TickCount + most, seen := 0
		dm_SendInput "{" key " down}"
		while (!seen && A_TickCount < until_)
			seen := dm_ConfirmAtHive()
		dm_SendInput "{" key " up}"
		return seen
	}
	InSteps(key, count, tiles) {
		Loop count {
			dm_WalkCode(dm_Walk(tiles, key))
			Sleep 120
			if dm_ConfirmAtHive()
				return 1
		}
		return 0
	}
}
