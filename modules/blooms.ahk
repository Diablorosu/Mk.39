dm_BloomWanted() => (dm_PetalsStay() || BloomMode = "Always" || (BloomMode = "Petal quests" && fieldOverrideReason = "Quest" && (dm_PetalStep() !== 0 || (RotateQuest = "Beesmas" && dm_BeesmasPetals()))))
dm_BloomSee(&right, &ahead, any := 0)
{
	right := ahead := 0
	dm_GamePlace()
	if (windowWidth < 100)
		return 0
	pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
	Loop 3
	{
		if !(size := dm_BloomSign.Find(pBM, &x, &y))
			break
		tile := 2.2*size + 0.0128*windowHeight
		right := (x + 1.2*size - windowWidth/2)/tile
		ahead := ((windowHeight/2 - y)/tile - 2.46)/0.53
		if (any || !dm_BloomMissing(pBM, x + 1.2*size, y + 2.6*tile, 1.6*tile))
			break
		g := Gdip_GraphicsFromImage(pBM), brush := Gdip_BrushCreateSolid(0xff000000)
		Gdip_FillRectangle(g, brush, x-size, y-size, 2*size, 2*size), Gdip_DeleteBrush(brush), Gdip_DeleteGraphics(g)
		size := right := ahead := 0
	}
	Gdip_DisposeImage(pBM)
	return size
}
dm_BloomMissing(pBM, x, y, r)
{
	if (BloomMode = "Always" || !((want := dm_PetalStep()) ~= "^(Blue|Green|Pink)$"))
		return 0
	n := all := 0
	Loop 21
	{
		px := Round(x + (A_Index-11)*r/10)
		Loop 21
		{
			py := Round(y + (A_Index-11)*r/10)
			if (px < 0 || py < 0 || px >= windowWidth || py >= windowHeight*0.88)
				continue
			c := Gdip_GetPixel(pBM, px, py), red := c >> 16 & 0xFF, green := c >> 8 & 0xFF, blue := c & 0xFF, all++
			n += (want = "Blue") ? (red < 45 && green < 75 && blue > 65 && blue > 2.2*green + 15) : (want = "Green") ? (green > 140 && red < 60 && blue < 60) : (red > 200 && green > 80 && green < 190 && blue > 120 && red-green > 50)
		}
	}
	return (all > 300 && n < (want = "Blue" ? 20 : 6))
}
dm_BloomField()
{
	half := dm_FieldHalf(FieldName), share := (SprinklerType = "None") ? 0 : FieldSprinklerDist/10
	f := {frontMax: half[1]*0.0045, sideMax: half[2]*0.0045
		, turn: (FieldRotateDirection = "None") ? 0 : FieldRotateTimes*0.785398*(FieldRotateDirection = "left" ? -1 : 1)}
	f.front := f.frontMax*share*(InStr(FieldSprinklerLoc, "Upper") ? 1 : InStr(FieldSprinklerLoc, "Lower") ? -1 : 0)
	f.side := f.sideMax*share*(InStr(FieldSprinklerLoc, "Right") ? 1 : InStr(FieldSprinklerLoc, "Left") ? -1 : 0)
	return f
}
dm_BloomInField(right, ahead)
{
	f := dm_BloomField()
	return (Abs(f.side + right*Cos(f.turn) + ahead*Sin(f.turn)) <= f.sideMax + 4 && Abs(f.front + ahead*Cos(f.turn) - right*Sin(f.turn)) <= f.frontMax + 4)
}
dm_BloomKeepIn(&right, &ahead, wentRight, wentAhead)
{
	f := dm_BloomField(), x := wentRight + right, y := wentAhead + ahead
	side := f.side + x*Cos(f.turn) + y*Sin(f.turn), front := f.front + y*Cos(f.turn) - x*Sin(f.turn)
	side := Max(-f.sideMax-0.5, Min(f.sideMax+0.5, side)) - f.side, front := Max(-f.frontMax-0.5, Min(f.frontMax+0.5, front)) - f.front
	right := side*Cos(f.turn) - front*Sin(f.turn) - wentRight, ahead := front*Cos(f.turn) + side*Sin(f.turn) - wentAhead
}
dm_BloomHunt()
{
	global BloomTrips
	static again := 0
	if (A_TickCount < again || !dm_BloomWanted() || !dm_BloomSee(&right, &ahead) || Max(Abs(right), Abs(ahead)) > 18 || !dm_BloomInField(right, ahead))
		return 0
	dm_setStatus("Gathering", FieldName " - bloom " Round(Abs(right)) " tiles " (right < 0 ? "left" : "right") ", " Round(Abs(ahead)) (ahead < 0 ? " back" : " ahead"))
	dm_endWalk()
	if FieldPatternShift
		dm_setShiftLock(0)
	Sleep 250
	if (!Look(1200) || Max(Abs(right), Abs(ahead)) > 18 || !dm_BloomInField(right, ahead))
	{
		if FieldPatternShift
			dm_setShiftLock(1)
		again := A_TickCount + 1000
		return 1
	}
	away := [0, 0], there := 0, BloomTrips++
	Loop 4
	{
		if (there := (Abs(right) <= 2 && Abs(ahead) <= 2))
			break
		dm_BloomKeepIn(&right, &ahead, away*)
		if (Abs(right) + Abs(ahead) < 1)
			break
		Go(right, ahead)
		if !Look(700, 1)
			break
	}
	dm_createWalk("Loop 12 {`n" dm_Walk(1.5, FwdKey) "`n" dm_Walk(1.5, RightKey) "`n" dm_Walk(3, BackKey) "`n" dm_Walk(3, LeftKey) "`n" dm_Walk(3, FwdKey) "`n" dm_Walk(1.5, RightKey) "`n" dm_Walk(1.5, BackKey) "`n}")
	start := seen := A_TickCount
	while (A_TickCount - start < 24000 && A_TickCount - seen < 1000 && !youDied && BackpackPercentFiltered < 98)
	{
		if dm_BloomSee(&right, &ahead, 1)
		{
			seen := A_TickCount
			if (Max(Abs(right), Abs(ahead)) > 5)
				dm_endWalk(), dm_BloomKeepIn(&right, &ahead, away*), Go(right, ahead), dm_createWalk("Loop 12 {`n" dm_Walk(2, FwdKey) "`n" dm_Walk(2, RightKey) "`n" dm_Walk(2, BackKey) "`n" dm_Walk(2, LeftKey) "`n}")
		}
		Sleep 200
	}
	dm_endWalk()
	if (!youDied && PetalAI && dm_AiReady())
	{
		f := dm_BloomField(), f.front += away[2]*Cos(f.turn) - away[1]*Sin(f.turn), f.side += away[1]*Cos(f.turn) + away[2]*Sin(f.turn)
		dm_createWalk("dm_Ai.Petals(14000)", , dm_AiVars(f))
		dm_WalkWait "D T5 L"
		dm_WalkWait "T20 L"
		dm_endWalk()
	}
	else if !youDied
		Walk(dm_Walk(3, RightKey) "`n" dm_Walk(3, FwdKey) "`n" dm_Walk(6, LeftKey) "`n" dm_Walk(6, BackKey) "`n" dm_Walk(6, RightKey) "`n" dm_Walk(3, FwdKey) "`n" dm_Walk(3, LeftKey))
	if (!youDied && (away[1] || away[2]))
		Go(-away[1], -away[2])
	if FieldPatternShift
		dm_setShiftLock(1)
	again := A_TickCount + 1000
	return 1
	Look(ms, any := 0)
	{
		t := A_TickCount
		while (A_TickCount - t < ms)
		{
			if dm_BloomSee(&right, &ahead, any)
				return 1
			Sleep 50
		}
		return 0
	}
	Go(x, y)
	{
		x := Max(-18, Min(18, x)), y := Max(-18, Min(18, y)), keyX := (x < 0) ? LeftKey : RightKey, keyY := (y < 0) ? BackKey : FwdKey
		away[1] += x, away[2] += y, x := Abs(x), y := Abs(y), both := Min(x, y)
		Walk((both > 0.3 ? dm_Walk(Round(both*1.414, 2), keyY, keyX) : "") "`n" (x-both > 0.3 ? dm_Walk(Round(x-both, 2), keyX) : "") "`n" (y-both > 0.3 ? dm_Walk(Round(y-both, 2), keyY) : ""))
	}
	Walk(steps)
	{
		if (Trim(steps, "`n") = "")
			return
		dm_createWalk(steps)
		dm_WalkWait "D T5 L"
		dm_WalkWait "T20 L"
		dm_endWalk()
	}
}
