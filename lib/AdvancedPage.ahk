#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\SideWindow.ahk"
#Include "%A_LineFile%\..\DebugReport.ahk"
class AdvancedPage {
	__New(window, left, top, macro, server) {
		this.window := window, this.macro := macro, this.files := ["", ""]
		page := this.form := Form(window, left, top)
		page.Card("When your own server fails", 0, 0, 420, 146)
		Loop 3
			page.Label("Server " A_Index, 12, 36 + (A_Index - 1) * 34, 70), page.Text("FallbackServer" A_Index, 86, 34 + (A_Index - 1) * 34, 320, server, "This is not a link to a private server of Bee Swarm Simulator. Copy it whole.")
		page.Card("Handle with care", 0, 156, 420, 140)
		page.Check("AnnounceGuidingStar", "Tell the game chat about a Guiding Star", 12, 34, 330, (on) => this.StarChosen(on))
		page.Idle(page.Check("HideErrors", "Go on after an error in the macro", 12, 62, 330, (on) => this.ErrorsChosen(on)))
		page.Button("OrderButton", "What the macro does first", 12, 96, 396, 30, () => OrderWindow.Open(window, macro))
		page.Card("Discord", 430, 0, 420, 72)
		page.Check("ssDebugging", "Send pictures for finding errors too", 12, 36, 330)
		page.Card("Try a path or a pattern", 430, 82, 420, 214)
		this.use := [], this.shown := []
		Loop 2 {
			y := 34 + (A_Index - 1) * 32
			this.use.Push(page.Put("CheckBox", 12, y, 24, 20, "vTryUse" A_Index))
			this.shown.Push(page.Label("no file yet", 40, y + 2, 270, "-Wrap"))
			page.Button("TryFile" A_Index, "Choose", 318, y - 2, 90, 26, this.Choose.Bind(this, A_Index))
		}
		page.Label("Times", 12, 104, 50), this.times := page.Put("Edit", 66, 102, 60, 24, "Number Limit5 vTryTimes", 1)
		this.endless := page.Put("CheckBox", 140, 104, 200, 20, "vTryEndless", "Until I stop it"), this.endless.OnEvent("Click", (*) => page.Refresh())
		page.rules.Push({ctrl: this.times, when: () => !this.endless.Value})
		page.Label("Each time", 12, 138, 80), this.again := page.Put("CheckBox", 94, 136, 120, 20, "Checked vTryReset", "reset first"), this.ask := page.Put("CheckBox", 220, 136, 120, 20, "vTryAsk", "ask me")
		page.Idle(page.Button("TryButton", "Try it", 12, 170, 396, 30, () => this.Try()))
		page.Refresh()
	}
	static Welcome(owner) => MsgBox("This page is for trying things out and for finding errors. Leave it alone when you aren't sure what something does.", "Advanced", 0x40040 " T20 Owner" owner.Hwnd)
	StarChosen(on) {
		if (on && MsgBox("When a Guiding Star shines on a field, the macro writes in the chat of the game where it is and until when.`n`nPlayers have been warned by Roblox for such messages, and an account can be banned for them, in a private server too. Use this only in a private server, and at your own risk.`n`nUse it?", "Guiding Star", 0x40031 " Owner" this.window.Hwnd) != "OK")
			Form.SetAnywhere("AnnounceGuidingStar", 0)
	}
	ErrorsChosen(on) {
		if (!on && MsgBox("Every error in the macro will then open a window and wait for you, and the macro stands still meanwhile. This is only useful for finding an error.`n`nThe macro starts again to change this. Go on?", "Errors", 0x40031 " Owner" this.window.Hwnd) != "OK")
			return this.form.Set("HideErrors", 1)
		if on
			MsgBox("The macro starts again to change this.", "Errors", 0x40040 " Owner" this.window.Hwnd)
		this.macro.Restart()
	}
	Choose(which) {
		path := FileSelect(1, A_WorkingDir "\paths", "A path or a pattern", "Scripts (*.ahk)")
		if (path != "")
			this.Take(which, path)
	}
	Take(which, path) {
		if (SubStr(path, -4) != ".ahk")
			return MsgBox("That is not a script of a path or a pattern.", "Try it", 0x40030 " T20 Owner" this.window.Hwnd)
		SplitPath(path, &name)
		this.files[which] := path, this.shown[which].Text := name, this.use[which].Value := 1
	}
	Try() {
		chosen := []
		for which, path in this.files
			if this.use[which].Value
				chosen.Push(path)
		wrong := !this.macro.Game() ? "Open the game first." : !chosen.Length ? "Tick a file first." : ""
		for path in chosen
			if (path = "" || !FileExist(path))
				wrong := wrong || "Choose a file for each tick."
		if wrong
			return MsgBox(wrong, "Try it", 0x40030 " T20 Owner" this.window.Hwnd)
		this.macro.Try(chosen, {times: this.endless.Value ? 0 : Max(1, this.times.Value || 1), reset: this.again.Value, ask: this.ask.Value})
	}
}
class OrderWindow extends SideWindow {
	static Work := ["Night and Vicious Bee", "Mondo Chick", "Planters", "Bugs", "Collecting", "Quests", "Boosts", "Gathering"]
	static Open(owner, macro) {
		if macro.Busy()
			return MsgBox("Pause or stop the macro first: this window would lie over the game.", "What the macro does first", "Iconi T10")
		page := this.Make(owner, "What the macro does first")
		page.Label("Drag the work into order. This says what comes first, not how long it takes.", 0, 0, 330, "h42 cMuted")
		this.list := UiOrder(page.Put("Text", 0, 46, 330, UiOrder.Row * 8, "vOrderList"), (key, after) => this.Moved(key, after))
		page.Button("OrderBack", "As it came", 0, 54 + UiOrder.Row * 8, 330, 28, () => this.Use(12345678))
		this.ShowOrder(), this.Fit(350, UiGui.Cap + UiOrder.Row * 8 + 102)
	}
	static ShowOrder() {
		rows := []
		for digit in StrSplit(Form.Value("priorityListNumeric"))
			rows.Push({key: digit, text: this.Work[digit], note: "", on: 1, tick: 0})
		this.list.Set(rows)
	}
	static Use(number) => (Form.Keep("priorityListNumeric", Integer(number)), this.ShowOrder())
	static Moved(key, after) {
		left := StrReplace(Form.Value("priorityListNumeric"), key)
		this.Use((after = "") ? key left : StrReplace(left, after, after key))
	}
}
class FpsWindow extends SideWindow {
	static Open(owner) {
		page := this.Make(owner, "Frames per second"), this.rows := []
		for at, name in ["Roblox from the website", "Roblox from the Microsoft Store"] {
			path := RobloxInstall.SettingsFile(at = 2), now := path ? RobloxInstall.Fps(path) : 0, y := (at - 1) * 32
			label := page.Label(name, 0, y + 2, 236), box := page.Put("Edit", 240, y, 60, 24, "Number Limit4 vFps" at, now || "")
			label.Enabled := box.Enabled := now > 0
			this.rows.Push({name: name, path: path, now: now, box: box})
		}
		page.Button("FpsUse", "Change it", 0, 72, 260, 28, () => this.Use(), , "primary")
		page.Help("FpsHelp", "Frames per second", "The macro writes this in the settings file of Roblox on this computer, so Roblox has to be closed. Nothing is sent anywhere.`n`nTo change it in Roblox itself: join a game, press Esc, and look for the maximum frame rate in the settings.", 280, 76)
		this.Fit(320, UiGui.Cap + 120)
	}
	static Use() {
		done := ""
		for row in this.rows {
			new := row.now ? Integer(row.box.Value || row.now) : 0
			if (new = row.now)
				continue
			row.box.Value := new := Max(15, Min(1000, new))
			if (new < 25 && MsgBox("With fewer than 25 frames a second the macro walks less exactly. Go on?", "Frames per second", 0x40034 " Owner" this.window.Hwnd) != "Yes")
				continue
			while this.Playing()
				if (MsgBox("Close Roblox first, then press Retry.", "Frames per second", 0x40035 " Owner" this.window.Hwnd) != "Retry")
					return
			if RobloxInstall.SetFps(row.path, new)
				row.now := new, done .= row.name ": at most " new ".`n"
			else
				MsgBox("The settings file of Roblox can't be changed:`n" DebugReport.Private(row.path), "Frames per second", 0x40030 " Owner" this.window.Hwnd)
		}
		if done
			MsgBox(done, "Frames per second", 0x40040 " Owner" this.window.Hwnd)
	}
	static Playing() => WinExist("ahk_exe RobloxPlayerBeta.exe") || WinExist("Roblox ahk_exe ApplicationFrameHost.exe")
}
