#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\SideWindow.ahk"
class ToolsPage {
	__New(window, left, top, macro) {
		this.window := window, page := this.form := Form(window, left, top)
		page.Card("Bees", 0, 0, 276, 216)
		page.Idle(page.Button("HatchButton", "Hatch a gifted Basic Bee", 12, 36, 252, 36, () => macro.Hatch()))
		page.Idle(page.Button("FeedButton", "Feed Bitterberries", 12, 80, 252, 36, () => macro.Feed()))
		page.Idle(page.Button("JellyButton", "Royal Jelly until it is right", 12, 124, 252, 36, () => JellyWindow.Open(window, macro)))
		page.Idle(page.Button("BeeListButton", "Copy the list of my bees", 12, 168, 252, 36, () => macro.BeeList()))
		this.clicker := page.Card("", 0, 226, 276, 86)
		page.Button("ClickerButton", "Settings and start", 12, 38, 252, 36, () => ClickerWindow.Open(window, macro))
		page.Card("The macro", 287, 0, 276, 172)
		page.Button("KeysButton", "Hotkeys", 12, 36, 252, 36, () => KeysWindow.Open(window, macro, this))
		page.Button("LogButton", "The log file", 12, 80, 252, 36, () => LogWindow.Open(window, macro))
		page.Button("AtLogonButton", "Start with Windows", 12, 124, 252, 36, () => AtLogonWindow.Open(window))
		page.Card("Discord", 287, 182, 276, 86)
		page.Button("NightButton", "Tell others when it is night", 12, 38, 252, 36, () => NightWindow.Open(window))
		page.Card("What the macro sees", 574, 0, 276, 128)
		page.Idle(page.Button("CheckButton", "Check it in the game", 12, 36, 252, 36, () => macro.Check()))
		page.Button("ReportsButton", "Folder with the reports", 12, 80, 252, 36, () => macro.Reports())
		page.Card("Roblox", 574, 138, 276, 86)
		page.Idle(page.Button("FpsButton", "Frames per second", 12, 38, 252, 36, () => macro.Fps()))
		page.Card("Calculators", 574, 234, 276, 86)
		page.Button("SheetsButton", "Sheets by other players", 12, 38, 252, 36, () => SheetsWindow.Open(window))
		this.ShowKeys(), page.Refresh()
	}
	ShowKeys() => this.clicker.Text := "Clicker (" Form.Value("AutoClickerHotkey") ")"
}
class KeysWindow extends SideWindow {
	static Keys := [["StartHotkey", "Start", "F1"], ["PauseHotkey", "Pause", "F2"], ["StopHotkey", "Stop", "F3"], ["AutoClickerHotkey", "Clicker", "F4"], ["TimersHotkey", "Planter times", "F5"], ["DebugHotkey", "Copy the log", "F6"]]
	static Open(owner, macro, tools) {
		page := this.Make(owner, "Hotkeys"), this.macro := macro, this.tools := tools, this.boxes := Map()
		for at, key in KeysWindow.Keys {
			page.Label(key[2], 0, (at - 1) * 32 + 4, 110)
			box := this.boxes[key[1]] := page.Put("Hotkey", 116, (at - 1) * 32, 150, 26, "v" key[1])
			box.OnEvent("Change", this.Typed.Bind(this, key[1])), box.Value := Form.Value(key[1])
		}
		page.Button("KeysBack", "Back to F1 to F6", 0, 200, 266, 28, () => this.Back())
		page.Check("ShowOnPause", "Show the macro when I pause", 0, 238, 266)
		this.Fit(286, UiGui.Cap + 278)
	}
	static Typed(name, box, *) {
		new := box.Value
		if (new ~= "^[!^+]+$")
			return
		if (why := this.Wrong(name, new)) {
			box.Value := Form.Value(name)
			if (why != "same")
				MsgBox(why, "Hotkeys", 0x1030 " Owner" this.window.Hwnd)
			return
		}
		this.Use(name, new)
	}
	static Wrong(name, key) {
		if (key = "" || key = Form.Value(name))
			return "same"
		for one in KeysWindow.Keys
			if (one[1] != name && Form.Value(one[1]) = key)
				return "This key is already for: " one[2] "."
		return this.macro.KeyTaken(key) ? "The macro needs this key in the game: to walk, to look around, for the hotbar or for the menu." : ""
	}
	static Use(name, key) {
		old := Form.Value(name)
		Form.Keep(name, key), this.macro.Hotkey(name, old, key), this.tools.ShowKeys()
	}
	static Back() {
		for key in KeysWindow.Keys
			this.macro.Hotkey(key[1], Form.Value(key[1]), "")
		for key in KeysWindow.Keys
			Form.Keep(key[1], key[3]), this.macro.Hotkey(key[1], "", key[3]), this.boxes[key[1]].Value := key[3]
		this.tools.ShowKeys()
	}
}
class ClickerWindow extends SideWindow {
	static Open(owner, macro) {
		page := this.Make(owner, "Clicker")
		page.Check("ClickMode", "Go on until I stop it", 0, 0, 240)
		page.Label("Times to click", 0, 36, 150), page.Digits("ClickCount", 7, 160, 34, 90, , () => !Form.Value("ClickMode"))
		page.Label("Wait between, ms", 0, 68, 150), page.Digits("ClickDelay", 5, 160, 66, 90)
		page.Label("Hold down, ms", 0, 100, 150), page.Digits("ClickDuration", 4, 160, 98, 90)
		page.Button("ClickerStart", "Start (" Form.Value("AutoClickerHotkey") ")", 0, 136, 250, 30, () => (this.Close(), owner.Minimize(), macro.Click()), , "primary")
		this.Fit(270, UiGui.Cap + 186)
	}
}
class LogWindow extends SideWindow {
	static Open(owner, macro) {
		page := this.Make(owner, "The log file")
		page.Check("DebugLogEnabled", "Write everything in the log", 0, 0, 270)
		page.Button("LogFile", "Show the file", 0, 32, 270, 28, () => Run('explorer.exe /select,"' A_WorkingDir '\settings\debug_log.txt"'))
		page.Button("LogCopy", "Copy the last part (" Form.Value("DebugHotkey") ")", 0, 68, 270, 28, () => macro.CopyLog())
		this.Fit(290, UiGui.Cap + 116)
	}
}
class AtLogonWindow extends SideWindow {
	static Place := "HKCU\Software\Microsoft\Windows\CurrentVersion\Run", Name := "DiabloMacro"
	static Open(owner) {
		if A_IsAdmin
			MsgBox("The macro runs as administrator now, but Windows will start it without those rights.`n`nIf it needs them, make a task with the highest privileges in the Task Scheduler of Windows yourself. Better is to put the macro in a folder where it doesn't need them.", "Start with Windows", 0x40030 " T120 Owner" owner.Hwnd)
		page := this.Make(owner, "Start with Windows"), this.wait := 0
		this.shown := page.Put("Text", 0, 0, 330, 62)
		this.play := page.Put("CheckBox", 0, 74, 300, 20, "Checked vLogonPlay", "Press Start by itself too")
		page.Label("Wait first, seconds", 0, 106, 150)
		page.Put("Edit", 156, 104, 60, 24, "Number Limit4 vLogonWait", 0).OnEvent("Change", (box, *) => this.wait := Min(3599, box.Value || 0))
		page.Button("LogonOn", "Switch on", 0, 142, 160, 28, () => this.On(), , "primary"), page.Button("LogonOff", "Switch off", 170, 142, 160, 28, () => this.Off())
		this.ShowNow(), this.Fit(350, UiGui.Cap + 190)
	}
	static Now(&play := 0, &wait := 0) {
		if !(line := RegRead(this.Place, this.Name, ""))
			return 0
		parts := [], at := 1
		while RegExMatch(line, 'A)\s*"([^"]*)"', &part, at)
			parts.Push(part[1]), at += part.Len
		play := parts.Has(2) && parts[2] = 1, wait := (parts.Has(4) && IsInteger(parts[4])) ? parts[4] : 0
		return (parts.Has(1) && parts[1] = A_WorkingDir "\START.bat") ? 1 : 2
	}
	static ShowNow() {
		state := this.Now(&play, &wait)
		this.shown.Text := (state = 0) ? "Off: Windows doesn't start the macro." : (state = 2) ? "Windows starts the macro from another folder. Switch it on again to use this one."
			: "On: Windows starts the macro" (wait ? " after " wait " seconds" : "") (play ? " and it begins to play." : ", and you press Start yourself.")
	}
	static On() {
		if (this.Now() && MsgBox("This takes the place of what is set now. Go on?", "Start with Windows", 0x40024 " T30 Owner" this.window.Hwnd) != "Yes")
			return
		RegWrite('"' A_WorkingDir '\START.bat" "' (this.play.Value ? 1 : "") '" "" "' (this.wait || "") '"', "REG_SZ", this.Place, this.Name)
		this.ShowNow()
	}
	static Off() {
		try RegDelete(this.Place, this.Name)
		this.ShowNow()
	}
}
class NightWindow extends SideWindow {
	static Open(owner) {
		page := this.Make(owner, "Tell others when it is night"), on := () => Form.Value("NightAnnouncementCheck")
		page.Check("NightAnnouncementCheck", "Send a message when night falls", 0, 0, 300)
		page.Help("NightHelp", "Tell others when it is night", "Others can then join your server to fight the Vicious Bee with you. The macro only watches for the night when Vicious Bee is switched on, on the Kill page.`n`nName: whose server it is, in the message.`n`nMention: the id of a user, or & and the id of a role. It can stay empty.`n`nWebhook: of the channel where the message goes. Everyone there can read it.", 380, 0)
		page.Label("Name", 0, 36, 80), page.Text("NightAnnouncementName", 90, 34, 310, (text) => !InStr(text, "\"), "A name can't have a \ in it.", on)
		page.Label("Mention", 0, 68, 80), page.Text("NightAnnouncementPingID", 90, 66, 310, (text) => text ~= "^&?\d*$", "This is the number of a user, or & and the number of a role.", on)
		page.Label("Webhook", 0, 100, 80), page.Text("NightAnnouncementWebhook", 90, 98, 310, (text) => (text = "") || (RegExMatch(text, "i)https://((canary|ptb)\.)?discord(app)?\.com/api/webhooks/\d+/[\w-]+", &found) ? found[0] : false), "This is not the address of a Discord webhook. Copy it whole.", on)
		this.Fit(420, UiGui.Cap + 142)
	}
}
class SheetsWindow extends SideWindow {
	static Sheets := [["Ticket shop", "1_5JP_9uZUv7PUqjL76T5orEA3MIHe4R8gLu27L8KJ-A"], ["Star Amulet", "1nupF_6g1TLJk1W5MpLBsfe1yk6C99-ooMMffuxdn580"], ["Bond", "1TFTAahwsB4WRmRkX4YiM8mPQyk53CDmfAKOSOYv-Bow"], ["Beequips", "10_7oay1yHgykAccrhqYp5gr-P_0jpEKMbTJS9ty4JA8"]]
	static Open(owner) {
		page := this.Make(owner, "Calculators")
		for at, sheet in SheetsWindow.Sheets
			page.Button("Sheet" at, sheet[1], 0, (at - 1) * 36, 240, 28, ((id) => Run("https://docs.google.com/spreadsheets/d/" id "/")).Bind(sheet[2]))
		page.Label("Made by SP and gyhkijffk.", 0, 148, 240, "cMuted")
		this.Fit(260, UiGui.Cap + 186)
	}
}
class JellyWindow extends SideWindow {
	static Bees := ["Bomber", "Brave", "Bumble", "Cool", "Hasty", "Looker", "Rad", "Rascal", "Stubborn", "Bubble", "Bucko", "Commander", "Demo", "Exhausted", "Fire", "Frosty", "Honey", "Rage", "Riley", "Shocked"
		, "Baby", "Carpenter", "Demon", "Diamond", "Lion", "Music", "Ninja", "Shy", "Buoyant", "Fuzzy", "Precise", "Spicy", "Tadpole", "Vector"]
	static Changes := Map("Ability", "Ability rate", "Gather", "Gather amount", "Convert", "Convert amount", "Instant", "Instant conversion", "Crit", "Critical chance", "Attack", "Attack", "Energy", "Energy", "Movespeed", "Move speed")
	static file := 0
	static Load() {
		if this.file
			return this.file
		parts := Map("bees", Map("selectAll", 0), "mutations", Map("Mutations", 0), "extrasettings", Map("mythicStop", 0, "giftedStop", 0))
		for bee in this.Bees
			parts["bees"][bee] := 0
		for change in this.Changes
			parts["mutations"][change] := 0
		return this.file := SettingFile(A_WorkingDir "\settings\mutations.ini", parts).Open()
	}
	static Open(owner, macro) {
		file := this.Load(), page := this.Make(owner, "Royal Jelly until it is right"), this.rules := []
		page.Card("Stop at these bees", 0, 0, 690, 232)
		this.Box("selectAll", "Every bee", 12, 32, 120)
		for at, bee in this.Bees
			this.Box(bee, bee, 12 + Mod(at - 1, 6) * 112, 60 + (at - 1) // 6 * 27, 111, () => !file.Get("selectAll"))
		page.Card("And only with one of these", 0, 242, 690, 118)
		this.Box("Mutations", "Look at the mutation", 12, 32, 220), at := 0
		for change, name in this.Changes
			this.Box(change, name, 12 + Mod(at, 4) * 168, 60 + at++ // 4 * 26, 164, () => file.Get("Mutations"))
		page.x := page.y := 0
		this.Box("mythicStop", "Stop at every mythic bee", 12, 370, 220), this.Box("giftedStop", "Stop at every gifted bee", 250, 370, 220)
		page.Button("JellyStart", "Start", 0, 402, 550, 30, () => this.Begin(macro), , "primary")
		page.Button("JellyHelp", "How it works", 560, 402, 130, 30, () => MsgBox("The macro uses Royal Jelly on one bee until it is one that you ticked.`n`n- Tick bees, and mutations if you want one of those`n- Set the Auto-Jelly of the game itself as you want it`n- For a mutation: put a neonberry on the bee first`n- Use Royal Jelly on the bee once, so that its window is open`n- Press Start, and Esc to stop", "Royal Jelly", 0x40000 " Owner" this.window.Hwnd))
		this.Tidy(), this.Fit(710, UiGui.Cap + 452)
	}
	static Box(name, label, x, y, w, when := 0) {
		box := this.page.Put("CheckBox", x, y, w, 20, "v" name (this.file.Get(name) ? " Checked" : ""), label)
		box.OnEvent("Click", (*) => (this.file.Store(name, box.Value), this.Tidy()))
		this.rules.Push([box, when])
	}
	static Tidy() {
		for rule in this.rules
			rule[1].Enabled := !rule[2] || !!rule[2].Call()
	}
	static Begin(macro) {
		file := this.file, wanted := {bees: [], changes: [], mythic: file.Get("mythicStop"), gifted: file.Get("giftedStop")}
		for bee in this.Bees
			if (file.Get("selectAll") || file.Get(bee))
				wanted.bees.Push(bee)
		if file.Get("Mutations")
			for change in this.Changes
				if file.Get(change)
					wanted.changes.Push(change)
		if !wanted.bees.Length
			return MsgBox("Tick at least one bee.", "Royal Jelly", 0x40030 " Owner" this.window.Hwnd)
		this.Close(), macro.Jelly(wanted)
	}
}
