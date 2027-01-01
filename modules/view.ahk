class Desk {
	static sprouts := 0, quests := 0, main := 0, status := 0, tools := 0
	static Open() {
		global MainGui, QuestList
		dm_LoadTheme()
		Form.Tell := (name, value) => Desk.Told(name, value)
		do := this.Buttons()
		frame := this.main := MainWindow("Mk.39 Macro", dm_Mark(VersionID), do), w := MainGui := frame.window
		icon := (item) => ItemIcons.Of(item)
		frame.Add("Gather", "GATHER", "side", (x, y) => GatherPage(w, x, y, patternlist, (name) => Desk.FieldChosen(name)))
		frame.Loading(15)
		frame.Add("Collect", "COLLECT", "side", (x, y) => Desk.collect := CollectPage(w, x, y, icon, () => Beesmas.Ask(), () => Desk.main.Open("Sprouts")))
		frame.Loading(35)
		frame.Add("Boost", "BOOST", "side", (x, y) => Desk.boost := BoostPage(w, x, y, icon, () => beesmasActive, () => CurrentField))
		frame.Loading(50)
		frame.Add("Quests", "QUESTS", "side", (x, y) => Desk.quests := QuestsPage(w, x, y, dm_BeesmasList, () => Desk.main.Open("Priority")))
		frame.refresh["Quests"] := () => Desk.quests.ShowAll()
		frame.Add("Planters", "PLANTERS", "side", (x, y) => PlantersPage(w, x, y, timers, () => 0))
		frame.Loading(70)
		frame.Add("Status", "STATUS", "side", (x, y) => Desk.status := StatusPage(w, x, y, () => dm_setStatus("Detected", "The log was turned over")))
		frame.Add("Tools", "TOOLS", "side", (x, y) => Desk.tools := ToolsPage(w, x, y, do))
		frame.Add("Settings", "Settings", "top", (x, y) => Desk.settings := SettingsPage(w, x, y, do))
		frame.Add("Trips", "Trips", "top", (x, y) => TripsPage(w, x, y))
		frame.Loading(85)
		frame.Add("Appearance", "Appearance", "top", (*) => dm_AddAppearancePage(), true)
		frame.Add("About", "About", "top", (*) => dm_AddAboutPage(), true)
		frame.Add("Priority", "", "Quests", (x, y) => QuestList := PriorityPage(w, x, y, {Back: (*) => Desk.main.Open("Quests"), Changed: (*) => dm_QuestOrderShow(), Moved: (self, key, after) => dm_QuestMoved(key, after)
			, Ticked: (self, key, on) => dm_QuestTicked(key, on), Reset: (*) => dm_QuestOrderReset(), Steps: (*) => dm_BeesmasList()}).list)
		frame.refresh["Priority"] := dm_QuestOrderShow
		frame.Add("Sprouts", "", "Collect", (x, y) => Desk.sprouts := SproutsPage(w, x, y, {Back: (*) => Desk.main.Open("Collect")}))
		frame.refresh["Sprouts"] := () => Desk.sprouts.Show()
		frame.advanced := () => Desk.Advanced(true)
		if BuffDetectReset
			this.Advanced()
		Beesmas.Look()
		frame.Ready("Gather"), this.Playing(0)
	}
	static Advanced(asked := false) {
		if asked
			AdvancedPage.Welcome(this.main.window), Form.Keep("BuffDetectReset", 1)
		this.main.advanced := 0, w := this.main.window
		this.main.Add("Advanced", "Advanced", "top", (x, y) => AdvancedPage(w, x, y, this.main.macro, (text) => Desk.settings.Server(text)))
		if asked
			this.main.Ready(), this.main.Open("Advanced")
	}
	static FieldChosen(name) {
		global CurrentField
		if (CurrentFieldNum = 1)
			CurrentField := name
		this.main.ShowField()
	}
	static Told(name, value) {
		global CurrentField
		if Signals.numbers.Has(name)
			Signals.Post(Signals.watcher, Signals.number, Signals.numbers[name], value)
		if (name ~= "^(CurrentFieldNum|FieldName\d)$")
			CurrentField := FieldName%CurrentFieldNum%
		if (name ~= "i)^Hotbar(While|Time|Max)")
			Hotbar.Load()
		if (name = "HiveSlot")
			global HiveConfirmed := 0
		if (name = "priorityListNumeric") {
			priorityList.Length := 0
			for digit in StrSplit(value)
				priorityList.Push(defaultPriorityList[digit])
		}
	}
	static Say(line) => (this.main.Say(line), this.status && this.status.Add(line))
	static Count(running) => this.status && this.status.ShowCounts(running)
	static Next(tasks) => this.status && this.status.ShowNext(tasks)
	static Playing(on, started := on) { ; a pause opens the settings, but not what uses the game itself
		Form.Started := started, this.main.Lock(on), dm_LockLook()
		if on
			SideWindow.CloseAll()
		this.main.buttons["Start"].Enabled := !on
		try Hotkey StartHotkey, start, on ? "Off" : "On"
	}
	static Show(name) {
		for page in Form.All
			if page.views.Has(name)
				page.views[name](Form.Value(name)), page.Refresh()
		SideWindow.Update(name)
		if (name ~= "^(CurrentFieldNum|FieldName\d)$")
			this.main.ShowField()
	}
	static Buttons() => {
		Start: (*) => start(), Pause: (*) => dm_Pause(), Stop: (*) => stop(), Close: (*) => ExitApp()
		, Colours: (*) => Desk.main.Open("Appearance"), Import: (*) => dm_ImportButton(), Export: (*) => dm_ExportButton(), Restart: (*) => (Reload(), Sleep(10000))
		, Join: (*) => (CloseRoblox(), DisconnectCheck(1) = 1)
		, Hatch: (*) => BeeTools.Hatch(), Feed: (*) => BeeTools.Feed(), Jelly: (self, wanted) => BeeTools.Jelly(wanted), BeeList: (*) => BeeTools.List()
		, Fps: (*) => FpsWindow.Open(Desk.main.window), Check: (*) => dm_DetectionCheck(), Reports: (*) => Run('explorer.exe "' A_WorkingDir '\settings\diagnostics"')
		, Click: (*) => (Desk.main.window.Minimize(), dm_Clicker()), CopyLog: (*) => dm_copyDebugLog(), Hotkey: (self, name, old, new) => dm_KeyFor(name, old, new), KeyTaken: (self, key) => dm_KeyTaken(key)
		, Busy: (*) => MacroState = 2, Game: (*) => dm_Game(), Try: (self, files, how) => dm_TryWalks(files, how)}
}
timers(*) => (window := Signals.Window(Signals.planters)) ? PostMessage(0x112, 0xF060, 0, , window) : Run('"' exe_path32 '" /script "' A_WorkingDir '\submacros\PlanterTimersDiablo.ahk"')
dm_copyDebugLog(*) {
	A_Clipboard := DebugReport.Make(dm_Mark(VersionID))
	dm_setStatus("Detected", "A report with the last errors is on the clipboard")
	return 0
}
dm_KeyFor(name, old, new) {
	static does := Map("StartHotkey", start, "PauseHotkey", dm_Pause, "StopHotkey", stop, "AutoClickerHotkey", dm_Clicker, "TimersHotkey", timers, "DebugHotkey", dm_copyDebugLog)
	if old
		try Hotkey(old, "Off")
	if new
		try Hotkey(new, does[name], (name = "AutoClickerHotkey") ? "On T2" : "On")
	Desk.main.ShowKeys()
}
dm_KeyTaken(key) {
	number := Format("sc{:03x}", GetKeySC(RegExReplace(key, "^[\^!+#]+(?=.)")))
	for one in [FwdKey, LeftKey, BackKey, RightKey, RotLeft, RotRight, RotUp, RotDown, ZoomIn, ZoomOut, SC_E, SC_R, SC_L, SC_Esc, SC_Enter, SC_LShift, SC_Space, SC_Slash]
		if (one = number)
			return true
	return number >= "sc002" && number <= "sc008"
}
dm_TryWalks(files, how) {
	code := ""
	for file in files
		code .= dm_OwnNames(FileRead(file, "UTF-8")) "`n"
	before := how.ask ? 'if (MsgBox("Go for time " A_Index "?", "Try it", 0x40044) != "Yes")`nExitApp`n' : 'ToolTip "Time " A_Index`n'
	walk := "Loop" (how.times ? " " how.times : "") "`n{`nActivateRoblox()`n" before (how.reset ? "dm_Reset()`n" : "") code '}`nMsgBox "That was it.", "Try it", 0x40040`nExitApp`n'
	dm_createWalk(walk, "try", 'size := reps := 1, facingcorner := 0`n')
}
class Beesmas {
	static Look() {
		on := EnableBeesmasTime > nowUnix() || A_MM = 12 && A_DD >= 15 || A_MM = 1
		dm_EnableBeesmas(on)
	}
	static Ask() {
		answer := InputBox("For how many days do you want the macro to do Beesmas? It switches that on by itself from 15 December to the end of January, and when a quest of Beesmas is handed in.`n`n0: only then.", "Beesmas"
			, "w380 h200", (EnableBeesmasTime > nowUnix()) ? Ceil((EnableBeesmasTime - nowUnix()) / 86400) : 14)
		if (answer.Result != "OK")
			return
		if !(IsInteger(answer.Value) && answer.Value >= 0 && answer.Value <= 90)
			return MsgBox("Give a whole number from 0 to 90.", "Beesmas", 0x40030 " Owner" Desk.main.window.Hwnd)
		dm_KeepSetting("EnableBeesmasTime", answer.Value ? nowUnix() + 86400 * answer.Value : 0), this.Look()
	}
}
dm_EnableBeesmas(on) {
	global beesmasActive := !!on
	try Desk.collect.SetBeesmas(!!on)
	try Desk.boost.form.Refresh()
}
OnExit(dm_Goodbye)
Desk.Open()
for KeyName in ["StartHotkey", "PauseHotkey", "StopHotkey", "AutoClickerHotkey", "TimersHotkey", "DebugHotkey"]
	dm_KeyFor(KeyName, "", %KeyName%)
if (UiTheme.ImagePath != "" && !UiTheme.pImage)
	dm_setStatus("Warning", "The background picture is gone: " UiTheme.ImagePath)
if TimersOpen
	timers()
dm_setStatus("Startup", "UI")
SetTimer Background, 2000
SetTimer () => Beesmas.Look(), 21600000
if (IsNumber(RecordScreens) && RecordScreens > 0)
	Run '"' exe_path32 '" /script "' A_WorkingDir '\submacros\RecorderDiablo.ahk" "' A_ScriptHwnd '" "' RecordScreens '"'
if (A_Args.Length && A_Args[1] = 1)
	ForceStart := 1, SetTimer(start, -1000)
