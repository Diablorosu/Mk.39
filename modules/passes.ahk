dm_PassSign() {
	view := dm_TopSign()
	full := dm_Seen(view, bitmaps["passfull"], , , , , , 2, , 2) = 1, wait := dm_Seen(view, bitmaps["passcooldown"], , , , , , 2, , 2) = 1
	Gdip_DisposeImage(view)
	if !(full || wait || dm_SignRed())
		return ""
	for look in [[3, 1], [2, 1], [3, 0], [2, 0]] {
		words := dm_SignText(, look*)
		if (words ~= "i)already|or\s?more")
			return "full"
		if (words ~= "i)dispens|use\s?the|\bfree\b|\d\s?:\s?\d\d")
			return "wait"
	}
	return full ? "full" : wait ? "wait" : ""
}
dm_TopSign() => (dm_GamePlace(hwnd := dm_Game()), Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + dm_GameTop(hwnd) "|400|125"))
dm_TakePass(name, &have) {
	if (dm_imgSearch("e_button.png", 30, "high")[1] = 0 && !dm_WrongSign() && dm_ClaimPress(name)) {
		have++, dm_setStatus("Collected", dm_Claims()[name][1])
		return "claimed"
	}
	sign := dm_PassSign()
	if (sign = "full") {
		if (have < 10)
			dm_setStatus("Confirmed", "10/10 " dm_Claims()[name][1] "es")
		have := 10
	}
	return (sign = "wait" && !dm_ClaimBlocked(name)) ? "" : sign
}
dm_RoboPass() {
	global RoboPassNum
	if !dm_ClaimStart("RoboPass")
		return
	Loop 2 {
		dm_updateAction("Collect"), dm_Reset(), dm_VisitNote("Robo Pass", A_Index), dm_gotoCollect("robopass")
		state := dm_TakePass("RoboPass", &RoboPassNum)
	} until (state != "")
	if (RoboPassNum >= 10 && (state = "claimed" || state = "full"))
		dm_ClaimFull("RoboPass")
	dm_ClaimEnd("RoboPass")
}
dm_Ant() {
	global AntPassNum, QuestAnt
	fight := QuestAnt || AntPassAction = "challenge", free := dm_ClaimStart("AntPass")
	if !(free || (QuestAnt && (AntPassNum > 0 || AntPassBuyCheck)))
		return
	Loop 2 {
		dm_updateAction("Collect"), dm_TripReset("antpass", 1, fight ? 20000 : 2000)
		dm_VisitNote(QuestAnt ? "Ant Challenge" : "Ant " AntPassAction, A_Index), dm_gotoCollect(dm_TripPath("antpass"))
		state := dm_TakePass("AntPass", &AntPassNum)
	} until (state != "")
	if (AntPassNum >= 10 && (state = "claimed" || state = "full"))
		(AntPassAction = "challenge") ? (state = "full" && dm_ClaimResult("AntPass", "wait")) : dm_ClaimFull("AntPass")
	if free
		dm_ClaimEnd("AntPass")
	if fight
		QuestAnt := 0, dm_AntChallenge()
}
dm_AntChallenge() {
	global AntPassNum
	dm_PartWay("antpass-challenge", 30)
	Sleep 500
	if (dm_imgSearch("e_button.png", 30, "high")[1] != 0) {
		view := dm_TopSign(), none := dm_Seen(view, bitmaps["passnone"], , , , , , 2, , 2) = 1, Gdip_DisposeImage(view)
		if !none
			return
		AntPassNum := 0
		if !AntPassBuyCheck
			return dm_setStatus("Aborting", "No Ant Pass in Inventory")
		dm_PartWay("challenge-passshop", 30)
		Sleep 200
		if (dm_imgSearch("e_button.png", 30, "high")[1] != 0)
			return dm_setStatus("Aborting", "Cannot buy Ant Pass")
		dm_PressE()
		Sleep 500
		dm_setStatus("Bought", "Ant Pass"), AntPassNum++, dm_PartWay("passshop-challenge", 30)
		Sleep 200
		if (dm_imgSearch("e_button.png", 30, "high")[1] != 0)
			return
	}
	dm_PressE(), AntPassNum--, dm_ClaimWaitClear("AntPass")
	dm_setStatus("Attacking", "Ant Challenge")
	Sleep 500
	Send "{" SC_1 "}"
	dm_PartWay("challenge-fight", 30)
	Click "Down"
	over := 0
	Loop 300 {
		if (Mod(A_Index, 10) = 1)
			PostSubmacroMessage("background", 0x5554, 1, nowUnix())
		if (over := dm_AmuletPrompt(1, "Ant"))
			break
		Sleep 1000
	}
	Click "Up"
	if over
		MouseMove windowX + 350, windowY + dm_GameTop() + 100
}
