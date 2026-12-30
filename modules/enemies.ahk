dm_Bugrun() {
	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt() || dm_BeesmasInterrupt() || dm_MemoryMatchInterrupt())
		return
	dm_setShiftLock(0)
	here := 0
	for i, stop in BugRun.Stops {
		if (i = 4 || i = 8) {
			if (dm_NightInterrupt() || (i = 8 && HiveBees < 15))
				return
			dm_Mondo()
		}
		if !BugRun.DueAt(stop) {
			here := 0
			continue
		}
		dm_updateAction("Bugrun")
		if !BugRun.Visit(stop, here)
			return
		here := 0
		if (stop.HasOwnProp("on") && !youDied && BugRun.DueAt(BugRun.Stops[i + 1])) {
			dm_setStatus("Traveling", BugRun.Shown(BugRun.Stops[i + 1]))
			BugRun.Cross(stop.field, BugRun.Stops[i + 1].field), here := 1
		}
	}
	if (HiveBees < 15)
		return
	for name in ["TunnelBear", "KingBeetle", "StumpSnail", "Commando", "CoconutCrab"] {
		if dm_NightInterrupt()
			return
		if Bosses.Due(name)
			dm_updateAction("Bugrun"), Bosses.Fight(name)
	}
}
dm_RespawnShare() => 1 - (MonsterRespawnTime ? MonsterRespawnTime : 0) * 0.01
dm_CountUp(what, amount := 1) {
	global TotalBossKills, SessionBossKills, TotalViciousKills, SessionViciousKills, TotalBugKills, SessionBugKills
	static places := Map("BossKills", 1, "ViciousKills", 2, "BugKills", 3)
	IniWrite Total%what% += amount, "settings\dm_config.ini", "Status", "Total" what
	IniWrite Session%what% += amount, "settings\dm_config.ini", "Status", "Session" what
	PostSubmacroMessage("StatMonitor", 0x5555, places[what], amount)
}
dm_searchForE() {
	sides := "Loop 16 {`n" 'Send "{" FwdKey " down}"' "`nWalk(3 * Ceil(A_Index / 2))`n" 'Send "{" FwdKey " up}{" RotRight " 2}"' "`n}"
	dm_GamePlace()
	MouseMove windowX + 350, windowY + dm_GameTop() + 100
	dm_createWalk(sides), KeyWait("F14", "D T5 L")
	end := A_TickCount + 90000, found := 0
	while (!(found := dm_SeesE()) && GetKeyState("F14") && A_TickCount < end)
		Sleep 10
	dm_endWalk()
	if !found
		return 0
	Loop 9 {
		Sleep 500
		if dm_SeesE()
			return 1
		dm_WalkAll(dm_Walk(1.5, BackKey), 5)
	}
	return 0
}
dm_SeesE() {
	dm_GamePlace()
	x := windowX + windowWidth // 2 - 200, y := windowY + dm_GameTop() + 36
	return dm_Picture(x, y, 200, 120).Find(bitmaps["e_button"], x, y, 200, 120, 30)
}
