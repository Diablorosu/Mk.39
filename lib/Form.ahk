; Pages of the main window: controls that belong to a setting. A control shows the setting, a change is kept at once.
; Places are in pixels from the top left of the page. Every control is named after its setting.
#Include "%A_LineFile%\..\Settings.ahk"

class Form {
	static All := [] ; every page made, to lock and unlock them together
	static Tell := (name, value) => 0 ; called with every changed setting, to pass it on to the other scripts
	static Locked := true ; nothing can be changed while the macro is starting or playing

	; window: the UiGui; left, top: where the page begins in it; free: a window of its own, which is never locked
	__New(window, left := 0, top := 0, free := false) {
		this.window := window, this.left := left, this.top := top, this.x := this.y := 0
		this.rules := [], this.views := Map(), this.views.CaseSense := false
		this.made := [], this.limits := Map(), this.visible := true
		this.free := free
		if !free
			Form.All.Push(this)
	}

	; ---- building ----

	; a box with a title. What follows is placed from its corner
	Card(title, x, y, w, h) {
		this.x := this.y := 0
		this.window.SetFont("s8 w700")
		card := this.Put("GroupBox", x, y, w, h, , title)
		this.window.SetFont("s8 cDefault Norm")
		this.x := x, this.y := y
		return card
	}

	Label(text, x, y, w, look := "") => this.Put("Text", x, y, w, 20, look, text)
	Head(text, x, y, w) => this.Label(text, x, y, w, "Center cMuted") ; the small name above a control

	; when: a function that says whether the control can be used now; also: what else has to happen after a change, gets the new value
	Check(name, label, x, y, w, also := 0, when := 0) {
		box := this.Put("CheckBox", x, y, w, 20, "v" name, label)
		box.OnEvent("Click", (ctrl, *) => this.Changed(name, ctrl.Value, also))
		return this.Bind(name, box, (value) => box.Value := !!value, when)
	}

	; one from a list that opens
	Pick(name, list, x, y, w, also := 0, when := 0) {
		box := this.Put("DropDownList", x, y, w, "", "v" name, list)
		box.OnEvent("Change", (ctrl, *) => this.Changed(name, ctrl.Text, also))
		return this.Bind(name, box, Choose, when)
		Choose(value) {
			for at, item in list
				if (item = value)
					return box.Choose(at)
			box.Choose(0) ; not in the list: nothing is shown as chosen
		}
	}

	; one from a short list, with a button on each side to step through it. The list can be a function that gives it
	Turn(name, list, x, y, w, also := 0, when := 0) {
		shown := this.Put("Text", x + 22, y, w - 44, 20, "Center v" name)
		for side, by in Map("Left", -1, "Right", 1) {
			button := this.Put("Button", (by < 0) ? x : x + w - 22, y - 2, 22, 24, "v" name side, (by < 0) ? "<" : ">")
			button.OnEvent("Click", Step.Bind(by))
			this.rules.Push({ctrl: button, when: when})
		}
		return this.Bind(name, shown, (value) => shown.Text := value)
		Step(by, *) {
			now := (by > 0) ? 0 : 1, choices := HasMethod(list, "Call") ? list() : list
			for at, item in choices
				if (item = Form.Value(name))
					now := at
			shown.Text := next := choices[Mod(now - 1 + by + choices.Length, choices.Length) + 1]
			this.Changed(name, next, also)
		}
	}

	; choices in order of importance: a later one can't repeat an earlier one, and after None nothing follows. where(place) gives [x, y, w]
	Rank(names, list, where, also := 0) {
		for place, name in names
			this.Turn(name, Left.Bind(place), where(place)[1], where(place)[2], where(place)[3], Tidy, (place = 1) ? 0 : Open.Bind(place))
		Left(place) {
			free := ["None"]
			for item in list {
				Loop place - 1
					if (Form.Value(names[A_Index]) = item)
						continue 2
				free.Push(item)
			}
			return free
		}
		Open(place) => Form.Value(names[place - 1]) != "None"
		Tidy(value) {
			seen := " "
			for name in names {
				item := Form.Value(name)
				if (item != "None" && (InStr(seen, " " item " ") || InStr(seen, " None ")))
					this.Set(name, item := "None")
				seen .= item " "
			}
			if also
				also(value)
		}
	}

	; asks before a check box really goes on. Use it as also
	Ask(name, title, question) => (on) => (on && MsgBox(question, title, 0x40031 " Owner" this.window.Hwnd) != "OK") ? this.Set(name, 0) : 0

	; a whole number with small arrows
	Count(name, low, high, x, y, w, also := 0, when := 0) {
		this.Put("Text", x, y, w, 20, "0x201 Center")
		arrows := this.window.Add("UpDown", "Range" low "-" high " v" name), this.made.Push(arrows)
		arrows.OnEvent("Change", (ctrl, *) => this.Changed(name, ctrl.Value, also))
		return this.Bind(name, arrows, (value) => arrows.Value := IsInteger(value) ? value : low, when)
	}

	; small arrows that go through a list of values: 5, 10, 15 or XS, S, M
	Scale(name, list, x, y, w, also := 0, when := 0) {
		shown := this.Put("Text", x, y, w - 18, 20, "0x201 Center v" name)
		arrows := this.Put("UpDown", x + w - 18, y, 18, 22, "-16 Range1-" list.Length " v" name "UpDown")
		arrows.OnEvent("Change", (ctrl, *) => (shown.Text := list[ctrl.Value], this.Changed(name, list[ctrl.Value], also)))
		this.rules.Push({ctrl: arrows, when: when})
		return this.Bind(name, shown, Show)
		Show(value) {
			shown.Text := value
			for at, item in list
				if (item = value)
					arrows.Value := at
		}
	}

	; a number to type, of so many digits. An empty box isn't kept, a number above the highest becomes the highest, one below the lowest is not kept
	Digits(name, digits, x, y, w, also := 0, when := 0, highest := 0, lowest := 0) {
		box := this.Number(name, digits, x, y, w, (value) => (value < lowest) ? 0 : this.Changed(name, value, also), () => highest)
		box.OnEvent("LoseFocus", (*) => (box.Value = Form.Value(name)) ? 0 : box.Value := Form.Value(name))
		return this.Bind(name, box, (value) => box.Value := value, when)
	}

	; a text to type. accept(text) says whether it can be kept, or gives what to keep instead; why: shown when the box is left with something else in it
	Text(name, x, y, w, accept, why, when := 0, look := "", also := 0) {
		box := this.Put("Edit", x, y, w, 24, look " v" name)
		box.OnEvent("Change", (*) => (Good(&value) && value != Form.Value(name)) ? this.Changed(name, value, also) : 0)
		box.OnEvent("LoseFocus", Left)
		return this.Bind(name, box, (value) => box.Value := value, when)
		Good(&value) {
			answer := accept(text := Trim(box.Value))
			value := (answer is String) ? answer : text
			return (answer is String) || answer
		}
		Left(*) {
			if !Good(&value)
				ToolTip(why), SetTimer(() => ToolTip(), -4000)
			if (box.Value != Form.Value(name))
				box.Value := Form.Value(name)
		}
	}

	; stays usable while the macro plays
	Always(ctrl) {
		for rule in this.rules
			if (rule.ctrl = ctrl)
				return (rule.always := true, ctrl)
		this.rules.Push({ctrl: ctrl, when: 0, always: true})
		return ctrl
	}

	; the box alone, for a number that isn't kept as it is typed. use(value) gets it, highest() says what it can be (0: anything)
	Number(name, digits, x, y, w, use, highest) {
		box := this.Put("Edit", x, y, w, 24, "Number Limit" digits " v" name)
		box.OnEvent("Change", Typed)
		return box
		Typed(*) {
			if (box.Value = "")
				return
			value := Integer(box.Value), top := highest()
			if (top && value > top) {
				box.Value := value := top, SendMessage(0xB1, 20, 20, box) ; the cursor behind the number
				ToolTip("The highest number here is " top), SetTimer(() => ToolTip(), -2500)
			}
			use(value)
		}
	}

	Button(name, label, x, y, w, h, press, when := 0, look := "") {
		button := this.Put("Button", x, y, w, h, "v" name, label)
		if look
			button.UiLook := look
		button.OnEvent("Click", (*) => press())
		this.rules.Push({ctrl: button, when: when})
		return button
	}

	; a ? that explains something
	Help(name, title, text, x, y) => this.Button(name, "?", x, y, 20, 20, () => MsgBox(text, title, 0x40000 " Owner" this.window.Hwnd))

	Put(type, x, y, w, h, look := "", value := "") {
		ui := this.window.ui, before := [ui.S, ui.OX, ui.OY, ui.Y0]
		ui.S := 1, ui.OX := this.left, ui.OY := this.top, ui.Y0 := 0
		made := this.window.Add(type, "x" this.x + x " y" this.y + y " w" w (h = "" ? "" : " h" h) " " look, value)
		ui.S := before[1], ui.OX := before[2], ui.OY := before[3], ui.Y0 := before[4]
		this.made.Push(made)
		return made
	}

	Bind(name, ctrl, show, when?) {
		this.views[name] := show
		show(Form.Value(name))
		if IsSet(when)
			this.rules.Push({ctrl: ctrl, when: when})
		return ctrl
	}

	; ---- using ----

	Changed(name, value, also := 0) {
		Form.Keep(name, value)
		if also
			also(value)
		this.Refresh()
	}

	; a new value that doesn't come from the control itself
	Set(name, value) {
		Form.Keep(name, value)
		this.views[name](value)
	}

	; what can be used now
	Refresh() {
		for rule in this.rules {
			on := (this.free || !Form.Locked || rule.HasOwnProp("always")) && (!rule.when || rule.when.Call())
			if (rule.ctrl.Enabled != on)
				rule.ctrl.Enabled := on
		}
		for ctrl, when in this.limits
			if (ctrl.Visible != (on := this.visible && !!when.Call()))
				ctrl.Visible := on
	}

	; shows everything that build() makes only while when() is true
	Only(when, build) {
		first := this.made.Length
		build()
		Loop this.made.Length - first
			this.limits[this.made[first + A_Index]] := when
	}

	; for a page with several sides: only one of them is visible
	Show(on := true) {
		this.visible := on
		for ctrl in this.made
			ctrl.Visible := on && (!this.limits.Has(ctrl) || !!this.limits[ctrl].Call())
	}

	; shows one of several pages that lie in the same place
	static Swap(window, pages, chosen) {
		try window.Veil() ; no half pictures while it changes
		for page in pages
			if (page != chosen)
				page.Show(false)
		chosen.Show(), chosen.Refresh()
		try window.Refresh(1) ; the picture behind the boxes; there is none before the window is shown
	}

	; a new value for a setting that may be on another page
	static SetAnywhere(name, value) {
		this.Keep(name, value)
		for page in this.All
			if page.views.Has(name)
				page.views[name](value), page.Refresh()
	}

	static Lock(on := true) {
		this.Locked := on
		for page in this.All
			page.Refresh()
	}

	static File(name) => Settings.main.PartOf(name) ? Settings.main : Settings.planters
	static Value(name) => this.File(name).Get(name)

	; the settings in memory and in the file, and the variable of that name that the other parts read
	static Keep(name, value) {
		global
		Form.File(name).Store(name, value)
		try %name% := value ; fails when no part reads it: then there is no such variable
		Form.Tell.Call(name, value)
	}
}
