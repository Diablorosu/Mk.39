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

#Include "WalkView.ahk"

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
