#Include "%A_LineFile%\..\Settings.ahk"
class Form {
	static All := []
	static Tell := (name, value) => 0
	static Locked := true, Started := false
	__New(window, left := 0, top := 0, free := false) {
		this.window := window, this.left := left, this.top := top, this.x := this.y := 0
		this.rules := [], this.views := Map(), this.views.CaseSense := false
		this.made := [], this.limits := Map(), this.visible := true
		this.free := free
		if !free
			Form.All.Push(this)
	}
	Card(title, x, y, w, h) {
		this.x := this.y := 0
		this.window.SetFont("s8 w700")
		card := this.Put("GroupBox", x, y, w, h, , title)
		this.window.SetFont("s8 cDefault Norm")
		this.x := x, this.y := y
		return card
	}
	Label(text, x, y, w, look := "") => this.Put("Text", x, y, w, 20, look, text)
	Head(text, x, y, w) => this.Label(text, x, y, w, "Center cMuted")
	Check(name, label, x, y, w, also := 0, when := 0, off := label) {
		box := this.Put("CheckBox", x, y, w, 20, "v" name, label)
		box.OnEvent("Click", (ctrl, *) => (box.Text := ctrl.Value ? label : off, this.Changed(name, ctrl.Value, also)))
		return this.Bind(name, box, (value) => (box.Value := !!value, box.Text := value ? label : off), when)
	}
	Either(name, choices, none, y) { ; tick boxes side by side for one setting, at most one ticked; choices: [label, value, x, w]
		boxes := []
		for at, one in choices {
			box := this.Put("CheckBox", one[3], y, one[4], 20, "v" name (at = 1 ? "" : at), one[1]), boxes.Push(box)
			box.OnEvent("Click", Ticked.Bind(one[2])), this.rules.Push({ctrl: box, when: 0})
		}
		return this.Bind(name, boxes[1], Show)
		Ticked(value, ctrl, *) => (Show(value := ctrl.Value ? value : none), this.Changed(name, value))
		Show(value) {
			for at, one in choices
				boxes[at].Value := (one[2] = value)
		}
	}
	Pick(name, list, x, y, w, also := 0, when := 0) {
		box := this.Put("DropDownList", x, y, w, "", "v" name, list)
		box.OnEvent("Change", (ctrl, *) => this.Changed(name, ctrl.Text, also))
		return this.Bind(name, box, Choose, when)
		Choose(value) {
			for at, item in list
				if (item = value)
					return box.Choose(at)
			box.Choose(0)
		}
	}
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
	Ask(name, title, question) => (on) => (on && MsgBox(question, title, 0x40031 " Owner" this.window.Hwnd) != "OK") ? this.Set(name, 0) : 0
	Count(name, low, high, x, y, w, also := 0, when := 0) {
		this.Put("Text", x, y, w, 20, "0x201 Center")
		arrows := this.window.Add("UpDown", "Range" low "-" high " v" name), this.made.Push(arrows)
		arrows.OnEvent("Change", (ctrl, *) => this.Changed(name, ctrl.Value, also))
		return this.Bind(name, arrows, (value) => arrows.Value := IsInteger(value) ? value : low, when)
	}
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
	Digits(name, digits, x, y, w, also := 0, when := 0, highest := 0, lowest := 0) {
		box := this.Number(name, digits, x, y, w, (value) => (value < lowest) ? 0 : this.Changed(name, value, also), () => highest)
		box.OnEvent("LoseFocus", (*) => (box.Value = Form.Value(name)) ? 0 : box.Value := Form.Value(name))
		return this.Bind(name, box, (value) => box.Value := value, when)
	}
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
				ToolTip(why), UiTick.Set(() => ToolTip(), -4000)
			if (box.Value != Form.Value(name))
				box.Value := Form.Value(name)
		}
	}
	Always(ctrl) {
		for rule in this.rules
			if (rule.ctrl = ctrl)
				return (rule.always := true, ctrl)
		this.rules.Push({ctrl: ctrl, when: 0, always: true})
		return ctrl
	}
	Idle(ctrl) { ; not in a pause either: it uses the game or starts the macro again
		for rule in this.rules
			if (rule.ctrl = ctrl)
				return (rule.idle := true, ctrl)
		this.rules.Push({ctrl: ctrl, when: 0, idle: true})
		return ctrl
	}
	Number(name, digits, x, y, w, use, highest) {
		box := this.Put("Edit", x, y, w, 24, "Number Limit" digits " v" name)
		box.OnEvent("Change", Typed)
		return box
		Typed(*) {
			if (box.Value = "")
				return
			value := Integer(box.Value), top := highest()
			if (top && value > top) {
				box.Value := value := top, SendMessage(0xB1, 20, 20, box)
				ToolTip("The highest number here is " top), UiTick.Set(() => ToolTip(), -2500)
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
	Help(name, title, text, x, y) => this.Always(this.Button(name, "?", x, y, 20, 20, () => MsgBox(text, title, 0x40000 " Owner" this.window.Hwnd)))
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
	Changed(name, value, also := 0) {
		Form.Keep(name, value)
		if also
			also(value)
		this.Refresh()
	}
	Set(name, value) {
		Form.Keep(name, value)
		this.views[name](value)
	}
	Refresh() {
		for rule in this.rules {
			on := (this.free || !Form.Locked || rule.HasOwnProp("always")) && !(Form.Started && rule.HasOwnProp("idle")) && (!rule.when || rule.when.Call())
			if (!rule.ctrl.HasOwnProp("UiOn") || rule.ctrl.UiOn != on) ; .Enabled reads 0 on every page that isn't open
				rule.ctrl.Enabled := rule.ctrl.UiOn := on
		}
		for ctrl, when in this.limits
			if (ctrl.Visible != (on := this.visible && !!when.Call()))
				ctrl.Visible := on
	}
	Only(when, build) {
		first := this.made.Length
		build()
		Loop this.made.Length - first
			this.limits[this.made[first + A_Index]] := when
	}
	Show(on := true) {
		this.visible := on
		for ctrl in this.made
			ctrl.Visible := on && (!this.limits.Has(ctrl) || !!this.limits[ctrl].Call())
	}
	static Swap(window, pages, chosen) {
		try window.Veil()
		for page in pages
			if (page != chosen)
				page.Show(false)
		chosen.Show(), chosen.Refresh()
		try window.Refresh(1)
	}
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
	static Value(name) {
		global
		try return %name%
		return Form.File(name).Get(name)
	}
	static Keep(name, value) {
		global
		Form.File(name).Store(name, value)
		try %name% := value
		Form.Tell.Call(name, value)
	}
}
