; Runs inside a test copy of the macro (as its settings\personal.ahk). Asks and answers through files in settings\test
SetTimer TestWhenReady, 300
TestWhenReady() {
	if !(Desk.main && Desk.main.buttons["Start"].Enabled)
		return
	SetTimer , 0
	job := Trim(FileRead("settings\test\job.txt"), " `r`n")
	try %"Test" job%()
	catch as e
		TestSay(0, job, e.Message " " e.Extra " (" e.File " " e.Line ")")
	FileAppend "done`n", "settings\test\result.txt"
	if (job != "Play")
		ExitApp
}
TestSay(good, name, why := "") => FileAppend((good ? "PASS " : "FAIL ") name (good || why = "" ? "" : ": " why) "`n", "settings\test\result.txt", "UTF-8-RAW")
TestCode() {
	TestNames(), TestWays(), TestMark(), TestMemory()
}
TestNames() {
	; every name the loader has never seen a value for has to have one by now: a setting. The rest are slips of the pen
	wrong := "", count := 0
	Hotbar.Load(), FieldPlan.TakeSlot(1) ; AFBGui: a window that is gone, only used inside a try
	Loop Parse FileRead("settings\test\names.txt"), "`n", "`r" {
		if !RegExMatch(A_LoopField, "Specifically: (\w+) (\w+)", &m)
			continue
		count++
		if (m[1] != "global" || (m[2] != "AFBGui" && !Known(m[2])))
			wrong .= " " m[2]
	}
	TestSay(wrong = "", "names: " count " set while running", wrong && "never get a value:" wrong)
	Known(name) {
		try return (value := %name%, 1)
		return 0
	}
}
TestWays() {
	all := []
	for field in Settings.standard {
		plain := StrReplace(field, " ")
		for kind in ["gtf", "gtp", "wf"]
			if (code := dm_FileWay(kind, plain) || dm_OwnWay(kind, plain))
				all.Push([kind " " field, code])
	}
	for place in Machines.Places
		all.Push(["to " place, Machines.Way(place)])
	for kind, ways in paths
		for place, code in ways
			all.Push(["file " kind "-" place, code])
	for name in Trails.Names()
		all.Push(["pattern " name, Trails.Code(name)])
	bodies := calls := ""
	for at, one in all
		bodies .= "Way" at "() {`n" one[2] "`n}`n", calls .= 'Trace("' one[1] '", Way' at ")`n"
	vars := "size := 1, reps := 2, facingcorner := 0`n"
	Write("test_walks.ahk", "#Warn All, StdOut`n#Warn LocalSameAsGlobal, Off`n" dm_WalkText("", dm_PathVars() '#Include "WalkWatch.ahk"`nBlockedCheck := 1, BagLow := 0, WatchStep := WatchedWalk`n' vars) bodies)
	Write("test_trace.ahk", FileRead("settings\test\trace.ahk", "UTF-8") "`n" dm_KeyVars() "HiveSlot := 3, HiveBees := 50, KeyDelay := 0, MoveSpeedNum := 28, MoveMethod := `"`"`n" vars calls "ExitApp`n" bodies)
	TestSay(all.Length > 80, "ways: " all.Length " written out")
	Write(name, text) => ((f := FileOpen(name, "w", "UTF-8")).Write(text), f.Close())
}
TestMark() {
	line := RegExMatch(FileRead("CHANGES.md", "UTF-8"), "m)^- \*\*(Mark \S+) \(([\d.]+)\)", &m) ? m[1] " " m[2] : ""
	TestSay(line = dm_Mark(VersionID) " " VersionID, "mark: " dm_Mark(VersionID), "first in CHANGES.md: " line)
}
class PretendBoard extends MemoryBoard {
	__New(game, turns) {
		this.game := game, this.wide := (game = "Extreme" || game = "Winter"), this.tiles := [], this.turns := turns, this.found := [], this.wrong := ""
		count := this.wide ? 20 : 16, hidden := [], prizes := []
		for key, prize in MemoryPrizes()
			if (prize.games & MemoryGames()[game].bit)
				prizes.Push(key)
		Loop count // 2
			key := prizes[Random(1, prizes.Length)], hidden.Push(key, key)
		Loop count
			this.tiles.Push({x: A_Index, y: 0, pic: 0, item: "", gone: 0, hides: hidden.RemoveAt(Random(1, hidden.Length)), taken: 0})
	}
	__Delete() => 0
	Open() => this.turns > 0
	TurnsLeft(n) => this.turns = n
	Same(a, b) => a.pic && b.pic && !a.gone && !b.gone && a.item = b.item
	first := 0
	Turn(tile) {
		if (tile.taken || tile = this.first)
			this.wrong .= " turned a tile that is gone or open;"
		tile.pic := 1, tile.item := tile.hides
		if !this.first
			return this.first := tile
		if (this.first.hides = tile.hides)
			this.found.Push(tile.hides), this.first.taken := tile.taken := 1
		this.last := this.first, this.first := 0, this.turns--
	}
	Stay(a, b) => a.hides = b.hides
	Ended() => 0
}
TestMemory() {
	for game in MemoryWishes.games {
		pairs := 0, wrong := "", games := 40
		Loop games {
			board := PretendBoard(game, 10), board.Play(), pairs += board.found.Length, wrong := wrong || board.wrong
			if (board.turns)
				wrong := wrong || " " board.turns " turns were not used"
		}
		; ten turns with a perfect memory find about 5 of 8 pairs, without one 1 or 2
		TestSay(wrong = "" && pairs / games > 3, "memory match " game ": " Round(pairs / games, 1) " pairs in 10 turns", wrong)
	}
	bad := "", count := 0
	for key in MemoryPrizes()
		if GamePictures.HasPrize(key) {
			pic := Gdip_CreateBitmapFromFile(GamePictures.folder "prizes\" key ".png"), count++
			if (GamePictures.Prize(pic) != key)
				bad .= " " key
			Gdip_DisposeImage(pic)
		} else
			bad .= " " key " (no picture)"
	TestSay(bad = "", "memory match: " count " prize pictures told apart", bad)
}
TestPages() {
	DirCreate "settings\test\pages"
	Desk.Advanced(true)
	for name in Desk.main.pages {
		Desk.main.Open(name), Sleep(400)
		WinGetPos(&x, &y, &w, &h, Desk.main.window)
		view := Gdip_BitmapFromScreen(x "|" y "|" w "|" h), colors := Map()
		Gdip_SaveBitmapToFile(view, "settings\test\pages\" name ".png")
		Loop 400
			colors[Gdip_GetPixel(view, Random(180, w - 10), Random(150, h - 40))] := 1
		Gdip_DisposeImage(view)
		TestSay(colors.Count > 8, "page " name, "looks empty")
	}
}
TestSnail() {
	; fights a pretend Stump Snail for 45 seconds: the walk has to be the AI's, and it has to press keys
	global TokenAI := "Without path", SprinklerType := "Supreme", SnailTime := 0.75, youDied := 0
	pressed := Map(), watch := () => (currentWalk.name = "snail" && Watched())
	SetTimer watch, 50
	Desk.main.window.Hide(), dm_GameFront(), Sleep(1500)
	result := Bosses.StumpSnail()
	SetTimer watch, 0
	TestSay(result = "later", "snail: fights until the time is over", "ended with '" result "'")
	TestSay(pressed.Count > 2, "snail: walks in " pressed.Count " directions", "stands still")
	notes := FileExist(file := "settings\diagnostics\ai\walks.txt") ? FileRead(file) : ""
	TestSay(InStr(notes, "without path"), "snail: the AI did the walking", "no round of the AI ended")
	TestSay(!currentWalk.pid && !GetKeyState(FwdKey) && !GetKeyState("LButton"), "snail: lets go of everything at the end")
	Watched() {
		for key in [FwdKey, LeftKey, BackKey, RightKey]
			if GetKeyState(key)
				pressed[key] := 1
	}
}
TestPlay() {
	Form.Keep("ClockCheck", 0), start()
}
