#Include "%A_LineFile%\..\Form.ahk"
class MainWindow {
	static Width := 1062, Side := 170, Top := 76, Bar := 66, Foot := 30, Left := 190, Begin := 156, PageHeight := 372
	__New(title, mark, macro) {
		this.title := title, this.macro := macro, this.names := [], this.pages := Map(), this.clicks := []
		w := this.window := UiGui((Form.Value("AlwaysOnTop") ? "+AlwaysOnTop " : "") "+Border +OwnDialogs", title)
		w.OnEvent("Close", (*) => macro.Close())
		if (hidden := Form.Value("GuiTransparency"))
			WinSetTransparent(255 - Floor(hidden * 2.55), w)
		frame := w.ui, frame.raw := 1, frame.top := MainWindow.Top, frame.side := MainWindow.Side, frame.bottomBar := MainWindow.Foot
		frame.play := {y: MainWindow.Top, h: MainWindow.Bar}
		w.TitleBar()
		w.SetFont("s8 cDefault Norm")
		this.now := w.Add("Text", "x728 y108 w310 h20 -Wrap BackgroundTrans vState", "Starting")
		this.field := w.Add("Text", "x590 y108 w92 h20 Center BackgroundTrans vCurrentField")
		w.SetFont("s7 cDefault Norm")
		w.Add("Text", "x574 y88 w130 h16 cMuted BackgroundTrans", "FIELD NOW"), w.Add("Text", "x728 y88 w200 h16 cMuted BackgroundTrans", "STATUS")
		w.SetFont("s8 cDefault Norm")
		this.steps := [w.Add("Button", "x568 y107 w20 h22 Disabled vFieldBefore", "<"), w.Add("Button", "x684 y107 w20 h22 Disabled vFieldAfter", ">")]
		for at, button in this.steps
			button.OnEvent("Click", this.NextField.Bind(this, at * 2 - 3))
		this.buttons := Map()
		for name, at in Map("Pause", 364, "Stop", 460)
			this.buttons[name] := w.Add("Button", "x" at " y92 w88 h34 -Wrap Disabled v" name "Button")
		w.SetFont("s11 cDefault w600")
		this.buttons["Start"] := w.Add("Button", "x192 y88 w160 h42 -Wrap Disabled vStartButton"), this.buttons["Start"].UiLook := "primary"
		for name, button in this.buttons
			button.OnEvent("Click", Pressed.Bind(name))
		w.SetFont("s8 cDefault Norm")
		this.version := w.Add("Text", "x22 y506 w140 h18 cTitle BackgroundTrans 0x100 vVersionText", mark), this.version.OnEvent("Click", (*) => this.VersionClicked())
		this.ShowKeys(), this.ShowField()
		this.tabs := w.Add("Tab", "x-3000 y-3000 w200 h60 -Wrap -TabStop")
		Pressed(name, *) {
			if !(GetKeyState("Space", "P") || GetKeyState("Enter", "P"))
				(Form.Started && !Form.Locked) ? UiTick.Set(() => macro.%name%(), -10) : SetTimer(() => macro.%name%(), -10) ; timers of the script rest in a pause
		}
	}
	Add(name, label, place, build, old := false) {
		w := this.window, frame := w.ui
		this.tabs.Add([name]), this.pages[name] := place
		if (place = "side" || place = "top") {
			this.tabs.UseTab(), frame.tab := "", frame.raw := 1
			w.SetFont((place = "side") ? "s12 cDefault w600" : "s8 cDefault Norm")
			button := w.Add("Button", "x0 y" (place = "side" ? MainWindow.Top : UiGui.Cap) " w" (place = "side" ? MainWindow.Side - 1 : 200) " h" (place = "side" ? 40 : 37) " -Wrap", label)
			button.UiLook := (place = "side") ? "nav" : "menu", button.UiSplit := 0, button.UiPage := name
			button.OnEvent("Click", (*) => this.Open(name)), this.names.Push(button)
			w.SetFont("s8 cDefault Norm")
		}
		this.tabs.UseTab(name), frame.tab := name, frame.raw := 0, frame.OX := MainWindow.Left, frame.OY := MainWindow.Begin, frame.Y0 := 22
		if !old
			frame.placed[name] := true
		build(MainWindow.Left, MainWindow.Begin)
		this.tabs.UseTab(), frame.tab := "", frame.part := ""
	}
	refresh := Map()
	Open(name) {
		w := this.window
		if (w.ui.page = name)
			return
		if this.refresh.Has(name)
			this.refresh[name].Call()
		seen := DllCall("IsWindowVisible", "Ptr", w.Hwnd), lit := (this.pages[name] = "side" || this.pages[name] = "top") ? name : this.pages[name]
		if seen
			w.Veil()
		for button in this.names
			button.UiSelected := (button.UiPage = lit)
		if seen
			w.SetMarks(), SendMessage(0xB, 0, 0, w)
		this.tabs.Choose(name), w.ui.page := name
		if seen
			SendMessage(0xB, 1, 0, w), w.Refresh(1)
	}
	Ready(first := "") {
		w := this.window, frame := w.ui
		height := Max(w.Arrange(), MainWindow.Begin + MainWindow.PageHeight) + 14 + MainWindow.Foot
		w.arranged := 1, frame.arranged := 1, this.version.Move(, height - 24)
		side := [], top := []
		for button in this.names
			((button.UiLook = "nav") ? side : top).Push(button)
		area := height - MainWindow.Foot - MainWindow.Top
		for at, button in side
			button.Move(0, from := MainWindow.Top + area * (at - 1) // side.Length, , MainWindow.Top + area * at // side.Length - from)
		for at, button in top
			button.UiSplit := at > 1, button.Move(from := MainWindow.Width * (at - 1) // top.Length, , MainWindow.Width * at // top.Length - from)
		if first
			this.Open(first)
		w.SetMarks(1), frame.raw := 1
		x := Form.Value("GuiX"), y := Form.Value("GuiY")
		w.Title := this.title
		w.Show((first ? ((x != "" && y != "" && this.OnScreen(x, y)) ? "x" x " y" y : "Center") : "") " w" MainWindow.Width " h" height), frame.raw := 0
		for name, button in this.buttons
			button.Enabled := true
	}
	OnScreen(x, y) => DllCall("MonitorFromPoint", "Int64", (x + 100) & 0xFFFFFFFF | (y + 20) << 32, "UInt", 0, "Ptr") != 0
	Loading(percent) => this.window.Title := this.title " (" Round(percent) "%)"
	KeepPlace() {
		place := Buffer(44, 0), NumPut("UInt", 44, place)
		if !DllCall("GetWindowPlacement", "Ptr", this.window.Hwnd, "Ptr", place)
			return
		Form.Keep("GuiX", NumGet(place, 28, "Int")), Form.Keep("GuiY", NumGet(place, 32, "Int"))
	}
	Say(text) => (this.now.Text != text) ? this.now.Text := text : 0
	ShowKeys() {
		for name, button in this.buttons
			button.Text := ((name = "Start") ? "START" : name) " (" Form.Value(name "Hotkey") ")"
	}
	ShowField() => this.field.Text := Form.Value("FieldName" Form.Value("CurrentFieldNum"))
	NextField(by, *) {
		at := Form.Value("CurrentFieldNum")
		Loop 3
			at := Mod(at - 1 + by + 3, 3) + 1
		until (Form.Value("FieldName" at) != "None")
		Form.Keep("CurrentFieldNum", at), this.ShowField()
	}
	Lock(on := true) {
		static mend := 0
		Form.Lock(on)
		for button in this.steps
			button.Enabled := !on
		if !mend
			mend := ObjBindMethod(this.window, "Upkeep")
		this.window.Soon(400), SetTimer(mend, on ? 1000 : 0)
	}
	advanced := 0
	VersionClicked() {
		this.clicks.Push(A_TickCount)
		if (this.clicks.Length > 7)
			this.clicks.RemoveAt(1)
		if (this.advanced && this.clicks.Length = 7 && A_TickCount - this.clicks[1] < 5000)
			run := this.advanced, this.advanced := 0, run()
	}
}
