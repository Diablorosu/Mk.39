#Include "WalkView.ahk"
WatchedWalk(tiles, key, usual := 0)
{
	if !usual
		usual := tiles * 0.6 + 8
	left := tiles, start := A_TickCount, said := []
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
	Note(what := "")
	{
		if FileExist("settings\walk_log.txt")
			try FileAppend FormatTime(, "HH:mm:ss") " " tiles " tiles " key ": " Round((A_TickCount - start) / 1000, 1) " s, moved until " Round(view.at, 1) " of " Round(left, 1) ", most change " view.Most "%, least " view.Least "%" Blocks() " " what "`n", "settings\walk_log.txt"
	}
}
