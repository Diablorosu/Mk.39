dm_Mondo() {
	if (dm_NightInterrupt() || !dm_MondoInterrupt())
		return
	if !dm_Buff("mondo") {
		dm_updateAction("Mondo")
		while (A_Index = 1 || FormatTime(A_NowUTC, "m") < 15) {
			dm_Reset(0, 2000, 0)
			dm_setStatus("Traveling", "Mondo (" MondoAction ")")
			dm_WaitForBees(), dm_gotoPlanter("Mountain Top")
			dm_WalkAll(dm_Walk(14, RightKey) '`nSend "{" RotLeft "}"', 30)
			if !dm_MondoThere()
				break
			dm_setStatus("Attacking", "Mondo")
			if !(again := dm_Mondo%MondoAction%())
				break
			if (again = "leave")
				return
		}
	}
	global LastMondoBuff := nowUnix()
	IniWrite LastMondoBuff, "settings\dm_config.ini", "Collect", "LastMondoBuff"
}
dm_MondoHurt() {
	for percent in HealthBars()
		if (percent != 100)
			return 1
	return 0
}
dm_MondoThere() {
	Loop 20 {
		if dm_MondoHurt() {
			dm_setStatus("Found", "Mondo")
			return 1
		}
		Sleep 250
	}
	return 0
}
dm_MondoGone() => dm_imgSearch("mondo3.png", 50, "lowright")[1] = 0
dm_MondoBuff() {
	Loop MondoSecs {
		dm_autoFieldBoost(CurrentField)
		if (youDied || AFBrollingDice || AFBuseGlitter || AFBuseBooster)
			break
		Sleep 1000
	}
	return 0
}
dm_MondoTag() {
	dm_WalkAll(Legs("l9 b9 l4.5 f16"), 40)
	Loop 25 {
		if youDied
			break
		Sleep 1000
	}
	return 0
}
dm_MondoGuid() {
	global PMondoGuidComplete
	if (!PMondoGuid || PMondoGuidComplete)
		return 0
	PMondoGuidComplete := 1
	while (nowUnix() - LastGuid <= 210 && FormatTime(A_NowUTC, "m") < 15 && !youDied && !dm_MondoGone())
		Sleep 1000
	return 0
}
dm_MondoKill() {
	unseen := A_TickCount
	Loop {
		if dm_MondoHurt()
			unseen := A_TickCount
		won := A_TickCount - unseen > 15000
		if (Mod(A_Index, 4) = 0) {
			dm_autoFieldBoost(CurrentField)
			if (dm_NightInterrupt() || AFBrollingDice || AFBuseGlitter || AFBuseBooster)
				return "leave"
			if youDied
				return 1
			won := won || dm_MondoGone()
			if (!won && FormatTime(A_NowUTC, "m") > 14)
				return 0
		}
		if won
			break
		if (Mod(A_Index, 40) = 0)
			dm_OpenMenu()
		if (Mod(A_Index, 240) = 0)
			Click
		Sleep 250
	}
	dm_setStatus("Defeated", "Mondo")
	if (MondoLootDirection = "Ignore")
		return 0
	first := (MondoLootDirection = "Random") ? (Random(0, 1) ? "right" : "left") : StrLower(MondoLootDirection), back := (first = "left") ? "right" : "left"
	dm_setStatus("Looting", "Mondo")
	dm_WalkAll('Send "{" RotLeft "}"`n' Legs("fr7.5 " SubStr(first, 1, 1) "7.5"), 30)
	BugRun.Tool(1), end := A_TickCount + 45000
	while (A_TickCount < end && A_Index <= 12)
		dm_loot(16, 5, Mod(A_Index, 2) ? back : first)
	BugRun.Tool(0)
	return 0
}
