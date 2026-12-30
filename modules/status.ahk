dm_setStatus(what := 0, about := 0) {
	global state, objective, LastCollected, LastProgress
	static unsent := [], told := 0, sending := -5000
	if (what = "Collected")
		LastCollected := about
	if (what != "Detected")
		LastProgress := A_TickCount, state := what || state, objective := about || objective
	line := (what || state) ": " (about || objective)
	try Desk.Say(line)
	SetTimer dm_QueueUpdate, -1000
	doing := (state = "Gathering" && !InStr(objective, "Ended")) ? 1 : (state = "Converting" && !(objective ~= "i)Refreshed|Emptied")) ? 2 : 0
	if (what != "Detected" && doing != told) {
		told := doing
		Signals.Post(Signals.report, 0x5554, doing, 60 * A_Min + A_Sec)
		Signals.Post(Signals.watcher, 0x5555, doing, nowUnix())
	}
	unsent.Push(FormatTime(, "[MM/dd][HH:mm:ss] ") line)
	if (unsent.Length > 50)
		unsent.RemoveAt(1)
	if (A_TickCount - sending < 5000)
		return
	while (unsent.Length && (sending := A_TickCount, Signals.Wait(Signals.messenger, 0xC2, 0, StrPtr(unsent[1])) = 1))
		if (unsent.Length)
			unsent.RemoveAt(1)
	sending := -5000
}
dm_updateAction(action) {
	global CurrentAction, PreviousAction
	if (CurrentAction != action)
		PreviousAction := CurrentAction, CurrentAction := action
}
dm_setStats() {
	now := nowUnix(), running := {}
	if (MacroState = 2)
		running := {Runtime: now - MacroStartTime, GatherTime: GatherStartTime ? now - GatherStartTime : 0, ConvertTime: ConvertStartTime ? now - ConvertStartTime : 0}
	try Desk.Count(running)
}
PostSubmacroMessage(script, message, rest*) => Signals.Post(script "Diablo.ahk", message, rest*)
dm_imgSearch(name, near, aim := "full", through := "none", view := 0) {
	static parts := Map("full", [0, 0, 1, 1], "high", [0, 0, 1, 0.5], "low", [0, 0.5, 1, 1], "left", [0, 0, 0.5, 1], "right", [0.5, 0, 1, 1]
		, "highleft", [0, 0, 0.5, 0.5], "highright", [0.5, 0, 1, 0.5], "lowright", [0.5, 0.5, 1, 1], "center", [0.25, 0.25, 0.75, 0.75]
		, "actionbar", [0.25, 0.75, 0.75, 1], "buff", [0, 0, 1, 150], "abovebuff", [0, 0, 1, 30], "quest", [0, 150, 310, 1], "questbrown", [0, 0, 310, 0.5])
	dm_GamePlace()
	if !DirExist("dm_image_assets")
		return (dm_ImageMissing(name, 0), [3, 0, 0])
	part := parts[aim], at := []
	for i, share in part
		at.Push((share > 1) ? share : Floor(share * (Mod(i, 2) ? windowWidth : windowHeight)))
	try found := dm_ImageSearch(&x, &y, windowX + at[1], windowY + at[2], windowX + at[3], windowY + at[4], near, name, view)
	catch as e
		found := dm_ImageMissing(name, e)
	if (name = "e_button.png" && dm_SignKnown("E", found = 1) && found != 1)
		return [0, windowWidth // 2 - 150, 90]
	return (found = 1) ? [0, x - windowX, y - windowY] : [1, 0, 0]
}
dm_ImageMissing(name, e) {
	static told := Map()
	if (A_TickCount - told.Get(name, -3600000) >= 3600000) {
		told[name] := A_TickCount
		if e
			dm_NoteError(e)
		dm_setStatus("Error", FileExist("dm_image_assets\" name) ? "The picture " name " could not be read" : "The picture " name " is missing in dm_image_assets. Put it back by opening Diablo Macro.exe")
	}
	return 0
}
