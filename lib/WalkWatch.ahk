/*
Diablo Macro - notices when a walk home is blocked
Written for Diablo Macro on 2026-12-25. Licensed under GPL-3.0, see LICENSE.md.

Included in the walk script by dm_walkFrom in travel.ahk. While the character walks, nearly the whole picture changes four
times a second; in front of a fence only the bees and numbers around it move (measured: 45% or more against 15% or less).
In a long corridor little changes from one look to the next, so it is also compared with where the standing began.

Many steps end against a wall on purpose. The paths say how far such a step usually gets, as the fourth value of dm_Walk:
only when it stops well before that, something is in the way. Without the value only steps from 60 tiles on are watched, and
at least 40% must be left.

BlockedCheck: 1 to act, 0 to only take notes; BagLow: 1 when a reset costs next to nothing.
What happened is left in the title of the walk script's hidden window, where dm_walkFrom reads it: "blocked reset",
"blocked aside" or "blocked stuck".
*/

WatchedWalk(tiles, key, usual := 0)
{
	if !usual
		usual := tiles * 0.6 + 8
	left := tiles, start := A_TickCount, said := []
	; which way to step aside: a little to one side, then as far to the other, then further
	sides := ((key = FwdKey) || (key = BackKey)) ? [RightKey, LeftKey, RightKey] : [FwdKey, BackKey, FwdKey]
	for aside in [5, 10, 15, 0]
	{
		view := WalkView(), stopped := 0, walked := 0
		Send "{" key " down}"
		Walk(left, , Look)
		Send "{" key " up}"
		if !stopped
			break
		left -= stopped - 0.5, usual -= stopped - 0.5
		if BagLow
			return GiveUp("reset")
		if !aside
			return Result("stuck")
		Result("aside")
		Send "{" sides[A_Index] " down}"
		Walk(aside)
		Send "{" sides[A_Index] " up}"
	}
	Note()

	; called while walking, with the tiles done so far. Returns 1 to stop
	Look(done)
	{
		walked := done
		if !view.Still()
			return (view.at := done, 0)
		if (view.StillTime < 1500 || view.at > usual - 8)
			return 0
		if (said.Length = 0 || said[-1] != Round(view.at, 1))
			said.Push(Round(view.at, 1))
		return BlockedCheck ? (stopped := Max(view.at, 0.6), 1) : 0
	}

	Result(what)
	{
		WinSetTitle "blocked " what, A_ScriptHwnd
		if (what != "aside")
			Note(what)
	}

	; let the macro know that the walk is over, although the path isn't
	GiveUp(what)
	{
		Result(what)
		Send "{F14 up}"
		Exit
	}

	Blocks()
	{
		text := ""
		for tile in said
			text .= ", blocked after " tile
		return text
	}

	; for tests: a line for every long step, if the file is there
	Note(what := "")
	{
		if FileExist("settings\walk_log.txt")
			try FileAppend FormatTime(, "HH:mm:ss") " " tiles " tiles " key ": " Round((A_TickCount - start) / 1000, 1) " s, moved until " Round(view.at, 1) " of " Round(left, 1) ", most change " view.Most "%, least " view.Least "%" Blocks() " " what "`n", "settings\walk_log.txt"
	}
}

class WalkView
{
	static Columns := 48, Rows := 27
	StillTime := 0, at := 0, Most := 0, Least := 100
	time := 0, since := 0, bees := 0

	__New()
	{
		info := Buffer(40, 0), NumPut("UInt", 40, "Int", WalkView.Columns, "Int", -WalkView.Rows, "UShort", 1, "UShort", 32, info)
		this.dc := CreateCompatibleDC(), this.now := Buffer(WalkView.Columns * WalkView.Rows * 4), this.old := Buffer(this.now.Size), this.first := Buffer(this.now.Size)
		this.bitmap := DllCall("CreateDIBSection", "Ptr", this.dc, "Ptr", info, "UInt", 0, "Ptr*", &bits := 0, "Ptr", 0, "UInt", 0, "Ptr")
		this.bits := bits, this.before := SelectObject(this.dc, this.bitmap)
		DllCall("SetStretchBltMode", "Ptr", this.dc, "Int", 3) ; take single points, quick
	}
	__Delete() => (SelectObject(this.dc, this.before), DeleteObject(this.bitmap), DeleteDC(this.dc))

	; 1 if the character has stopped. Looks at most four times a second
	Still()
	{
		if ((gap := A_TickCount - this.time) < 250)
			return (this.StillTime > 0)
		first := (gap > 1000), this.time := A_TickCount ; also after a pause
		this.Take()
		if first
			return (this.StillTime := 0)
		change := this.Compare(this.old)
		this.Most := Max(this.Most, change), this.Least := Min(this.Least, change)
		if (change >= 25)
			return (this.StillTime := 0)
		if (this.StillTime && this.Compare(this.first) >= 25) ; slowly, but it does move
			return (this.StillTime := 0)
		if !this.StillTime
			DllCall("RtlMoveMemory", "Ptr", this.first, "Ptr", this.old, "UPtr", this.old.Size), this.since := A_TickCount - gap, this.bees := 0
		this.bees := Max(this.bees, change), this.StillTime := A_TickCount - this.since
		if !this.bees ; not even a bee moves: the game itself is stuck
			return (this.StillTime := 0)
		return 1
	}

	Take()
	{
		DllCall("RtlMoveMemory", "Ptr", this.old, "Ptr", this.now, "UPtr", this.now.Size)
		GetRobloxClientPos()
		screen := GetDC() ; without the menus at the top, the quest log on the left and the hotbar
		DllCall("StretchBlt", "Ptr", this.dc, "Int", 0, "Int", 0, "Int", WalkView.Columns, "Int", WalkView.Rows, "Ptr", screen
			, "Int", windowX + windowWidth * 22 // 100, "Int", windowY + windowHeight * 18 // 100, "Int", windowWidth * 76 // 100, "Int", windowHeight * 62 // 100, "UInt", 0x00CC0020)
		ReleaseDC(screen), DllCall("GdiFlush")
		DllCall("RtlMoveMemory", "Ptr", this.now, "Ptr", this.bits, "UPtr", this.now.Size)
	}

	; how many of the points look different now than in an earlier picture, in percent. The middle, where the character is, doesn't count
	Compare(earlier)
	{
		differ := 0, points := 0
		Loop WalkView.Rows
		{
			y := A_Index - 1
			Loop WalkView.Columns
			{
				x := A_Index - 1
				if (x > 9 && x < 25 && y > 7)
					continue
				a := NumGet(this.now, at := (y * WalkView.Columns + x) * 4, "UInt"), b := NumGet(earlier, at, "UInt")
				differ += (Abs((a>>16 & 255) - (b>>16 & 255)) + Abs((a>>8 & 255) - (b>>8 & 255)) + Abs((a & 255) - (b & 255)) > 45), points++
			}
		}
		return Round(100 * differ / points)
	}
}
