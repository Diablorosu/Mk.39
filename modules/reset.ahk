dm_Reset(first := 1, wait := 2000, convert := 1, again := 0) {
	global youDied, HiveConfirmed, GameFrozenCounter, FieldAt := ""
	if (GameFrozenCounter >= 3) {
		GameFrozenCounter := 0
		dm_setStatus("Detected", "Roblox Game Frozen, Restarting"), CloseRoblox()
	}
	DisconnectCheck()
	dm_setShiftLock(0), dm_OpenMenu()
	if (AmuletOpen || (KingBeetleAmuletMode = 1 && ShellAmuletMode = 1))
		dm_AmuletPrompt(1, AmuletOpen)
	slept := youDied && !CheckNight && !InStr(objective, "mondo")
	if (youDied && (currentField = "Mountain Top" || currentField = "Coconut"))
		dm_currentFieldDown()
	youDied := 0
	dm_AutoFieldBoost(currentField)
	if first
		dm_fieldBoostBooster(), dm_Night()
	if again
		HiveConfirmed := 0
	tries := gone := 0
	while !HiveConfirmed {
		tries++
		if (Mod(tries, 10) = 0) {
			dm_setStatus("Closing", "and Re-Open Roblox"), CloseRoblox(), DisconnectCheck()
			continue
		}
		DisconnectCheck()
		dm_GameFront(), dm_setShiftLock(0), dm_OpenMenu()
		if (Mod(tries, 3) = 2)
			dm_HideFigures()
		dm_ClearScreen()
		if dm_GameCovered()
			dm_setStatus("Warning", "Another window is covering the game")
		dm_GameOnTop()
		dm_setStatus("Resetting", "Character " Mod(tries, 10))
		back := dm_Respawn(2000 + 1000 * tries)
		HiveConfirmed := HiveView.Face(4, 250 + KeyDelay) || (tries > 1 && HiveView.Face(1, 250 + KeyDelay))
		if (!HiveConfirmed && !dm_GameCovered() && (gone := GameWindow.Bars() ? 0 : gone + 1) >= 2) {
			gone := 0, dm_setStatus("Detected", "Another Game, Joining Again"), CloseRoblox(), DisconnectCheck()
			continue
		}
		if (!HiveConfirmed && (back = "elsewhere" || Mod(tries, 2) = 0)) {
			Send "{" ZoomOut " 8}"
			dm_WalkCode(dm_SpawnToHive(HiveSlot))
			Sleep 500
			HiveConfirmed := dm_AtOwnHive() || dm_TakeHive()
		}
		if (!HiveConfirmed && Mod(tries, 10) = 4)
			dm_SaveDiagnostics("hive-not-recognised")
	}
	if convert
		dm_convert()
	if ((left := wait // 1000 - (nowUnix() - resetTime)) > 0) {
		if (left > 5)
			dm_setStatus("Waiting", left " Seconds")
		Sleep left * 1000
	}
	if (slept && wait)
		dm_WaitForBees()
}
dm_Respawn(settle) {
	global resetTime := nowUnix(), BeesAsleep := 1
	Signals.Post("backgroundDiablo.ahk", Signals.number, Signals.numbers["resetTime"], resetTime)
	dm_GameFront(), dm_GamePlace()
	MouseMove windowX + 350, windowY + dm_GameTop() + 100
	away := !dm_ConfirmAtHive()
	usual := A_KeyDelay, pressed := A_TickCount
	SetKeyDelay 250 + KeyDelay
	dm_PressReset()
	SetKeyDelay usual
	died := back := signs := 0
	Loop {
		Sleep 100
		signs := dm_ConfirmAtHive() ? signs + 1 : 0, since := A_TickCount - pressed
		if !back {
			empty := OwnHealth.Empty()
			if (died && !empty)
				back := A_TickCount
			died := died || empty
		}
		if (signs >= 3 && (back || (away && since >= 3000)))
			return "hive"
		if (back ? A_TickCount - back > settle : since > (died ? 10500 : 2500 + settle))
			return back ? "elsewhere" : ""
	}
}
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
dm_PadPixels()
{
	dm_GamePlace()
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
