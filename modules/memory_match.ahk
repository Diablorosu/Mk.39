dm_MemoryMatch(game) {
	name := game "MemoryMatch"
	if (dm_AmuletPrompt() || !dm_ClaimStart(name))
		return
	Loop 2 {
		if (game = "Night" && A_Index = 2 && !dm_confirmNight())
			return
		dm_TripReset(game "mm", game = "Night" ? 0 : 1, 0, 0), dm_VisitNote(game " Memory Match", A_Index)
		if dm_WalkedAlive(dm_TripPath(game "mm")) {
			found := dm_StepCloser(game = "Extreme" ? [[3, RightKey], [2, FwdKey], [3, RightKey]] : [])[1] = 0
			if (found && !dm_WrongSign()) {
				dm_setStatus("Found", game " Memory Match"), dm_PressE(), dm_ClaimDone(name)
				Sleep 1500
				return dm_SolveMemoryMatch(game)
			}
			if dm_ClaimBlocked(name)
				return
		}
	}
	if (game != "Night")
		dm_ClaimEnd(name)
}
dm_WalkedAlive(way) {
	dm_gotoCollect(way, 0), stop := A_TickCount + 180000, arrived := 0
	while (A_TickCount < stop && !youDied && !(arrived := !GetKeyState("F14")))
		Sleep 250
	dm_endWalk()
	return arrived
}
dm_SolveMemoryMatch(game := "") {
	board := MemoryBoard(game)
	if (game = "" && !board.Open())
		return
	board.Play()
	MouseMove windowX + 350, windowY + dm_GameTop() + 100
	Sleep 1200
	dm_setStatus("Collected", (game ? game " " : "") "Memory Match")
	Loop 50
		if board.Open()
			Sleep 250
}
