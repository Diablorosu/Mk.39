#Include "WalkView.ahk"
CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
dm_gotoRamp() {
	along := 9.2 * HiveSlot - 4
	if (HiveSlot = 1)
		return (dm_Walk(5, FwdKey), dm_Walk(along, RightKey))
	dm_Walk(5, FwdKey), dm_Walk(4, BackKey)
	dm_Walk(along, RightKey)
	dm_Walk(4, FwdKey)
}
dm_overStep(tiles) {
	Send "{" RightKey " down}"
	Loop 4 {
		view := WalkView(), stuck := 0
		Hop()
		Walk(2)
		dm_Walk(1.8, FwdKey)
		Walk(tiles, , Stopped)
	} until !stuck
	Send "{" RightKey " up}"
	Stopped(done) => stuck := done < 16 && view.Still() && view.StillTime >= 500
}
dm_gotoCannon() {
	dm_GamePlace(dm_Game())
	dm_SendEvent "{Click " windowX + 350 " " windowY + offsetY + 100 " 0}"
	Loop 10 {
		Send "{" RightKey " down}"
		Hop()
		dm_Walk(2, RightKey)
		dm_Walk(1.5, FwdKey, RightKey)
		if (RunUntilSign(10000) && BackToSign(9))
			return
		dm_Reset()
		dm_gotoRamp()
	}
	ExitApp
	RunUntilSign(limit) {
		Send "{" RightKey " down}"
		began := A_TickCount, next := began + 2000
		while (!(seen := AtCannon()) && A_TickCount - began < limit)
			if (A_TickCount > next)
				Hop(), next := A_TickCount + 1000
		Send "{" RightKey " up}"
		return seen
	}
	BackToSign(looks) {
		Loop looks {
			Sleep 500
			if AtCannon()
				return 1
			dm_Walk(1.5, LeftKey)
		}
		return 0
	}
}
AtCannon() {
	static sign := CannonSign()
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + offsetY "|400|125")
	found := (dm_Seen(view, sign, , , , , , 2, , 2) = 1)
	Gdip_DisposeImage(view)
	return found
}
ToSign() {
	; feels along the path for the blue cannon: left, less far back to the right, a bit forward, until its sign shows. Counting alone isn't enough, as Haste makes steps too long
	static ways := [[LeftKey, 6, RightKey], [RightKey, 4, LeftKey], [FwdKey, 2.5, BackKey]]
	dm_GamePlace(dm_Game())
	Loop 13 {
		turn := A_Index, Hop()
		for way in ways {
			seen := 0
			Send "{" way[1] " down}"
			Walk(way[2], , Look)
			Send "{" way[1] " up}"
			if (seen || AtCannon())
				Loop 4 {
					Sleep 300
					if AtCannon()
						return Note("found in round " turn)
					dm_Walk(0.7, way[3])
				}
		}
	}
	return !Note("not found")
	Look(done) => seen := AtCannon()
	Note(what) {
		try FileAppend(FormatTime(, "HH:mm:ss") " blue cannon " what "`n", "settings\walk_log.txt")
		return 1
	}
}
