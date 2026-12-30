dm_loot(long, lanes, side, early := 0) {
	way := dm_AiWay(), across := (side = "left") ? LeftKey : RightKey, code := ""
	if (way = "without")
		code := "if dm_Ai.Roam(" Round(long * lanes * 1000) ", 3000) {`nSend '{F14 up}'`nreturn`n}`n"
	code .= "Loop " lanes " {`n" dm_Walk(long, FwdKey) "`n" dm_Walk(1.5, across) "`n" dm_Walk(long, BackKey) "`n" dm_Walk(1.5, across) "`n}"
	if (way = "with")
		code .= "`ndm_Ai.Roam(6000, 1200)"
	wide := 3 * lanes, turned := (side = "left") = (way = "without")
	dm_createWalk(code, , way ? dm_AiVars({front: -long / 2, side: turned ? wide / 2 : -wide / 2, frontMax: long / 2, sideMax: wide / 2, turn: 0, loot: 1}) : "")
	KeyWait "F14", "D T5 L"
	began := A_TickCount
	while (GetKeyState("F14") && A_TickCount - began < long * lanes * 1000 + 1000) {
		Sleep 50
		if (!early || A_TickCount - began < 1000)
			continue
		dm_GamePlace()
		x := windowX + windowWidth - 400, y := windowY + windowHeight - 400
		if dm_Picture(x, y, 400, 400).Find(bitmaps["tokenlink"], x, y, 400, 400, 50, 7)
			break
	}
	dm_endWalk()
}
dm_setSprinkler(field, place, distance) => Sprinklers.Place(field, place, distance)
dm_fieldDriftCompensation() => Sprinklers.Return()
dm_FieldHalf(field) => [Sprinklers.sizes[StrLower(field)][1] * 1000 / 4.5, Sprinklers.sizes[StrLower(field)][2] * 1000 / 4.5]
