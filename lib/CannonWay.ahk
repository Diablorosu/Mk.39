; The two beginnings that nearly every way from the hive has: to the ramp at the red end of the hives, and from there into the red cannon.
; For walks only, see modules\walking.ahk. The hives stand in a row, 9.2 tiles from one to the next, the first one beside the ramp.

#Include "WalkView.ahk"

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"

; from the own hive to the foot of the ramp
dm_gotoRamp() {
	along := 9.2 * HiveSlot - 4
	if (HiveSlot = 1)
		return (dm_Walk(5, FwdKey), dm_Walk(along, RightKey))
	; first against the hive, then one tile out of it: some hives have edges that the character would climb, so it passes them at a distance
	dm_Walk(5, FwdKey), dm_Walk(4, BackKey)
	dm_Walk(along, RightKey)
	dm_Walk(4, FwdKey)
}

; from the foot of the ramp over the wooden step beside it, and so many tiles on to the right. Many ways to the red side begin like this.
; When the hop came too short, the character stands before the step and nothing moves any more: then it begins again from there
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

	; the first 16 tiles are free of walls
	Stopped(done) => stuck := done < 16 && view.Still() && view.StillTime >= 500
}

; from the foot of the ramp onto the cannon, until the game offers to enter it. After a miss it begins again from the hive
dm_gotoCannon() {
	GetRobloxClientPos(GetRobloxHWND())
	dm_SendEvent "{Click " windowX + 350 " " windowY + offsetY + 100 " 0}" ; the mouse off everything that shows a hint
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

	; to the right until the sign of the cannon shows, for so many milliseconds at most. When it takes longer than usual, the first hop
	; came too short and the character runs against the edge of the step: then it hops again and again
	RunUntilSign(limit) {
		Send "{" RightKey " down}"
		began := A_TickCount, next := began + 2000
		while (!(seen := AtCannon()) && A_TickCount - began < limit)
			if (A_TickCount > next)
				Hop(), next := A_TickCount + 1000
		Send "{" RightKey " up}"
		return seen
	}
	; the character slides on a little. If the sign is gone once it stands, it goes back in small steps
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

; the sign at the top of the game says that this is the cannon
AtCannon() {
	static sign := CannonSign()
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 200 "|" windowY + offsetY "|400|125")
	found := (Gdip_ImageSearch(view, sign, , , , , , 2, , 2) = 1)
	Gdip_DisposeImage(view)
	return found
}
