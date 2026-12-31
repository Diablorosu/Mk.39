#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\SideWindow.ahk"
#Include "%A_LineFile%\..\RobloxInstall.ahk"
class SettingsPage {
	static Game := 1537690962
	__New(window, left, top, macro) {
		this.window := window, this.macro := macro
		page := this.form := Form(window, left, top)
		page.Card("This window", 0, 0, 276, 126)
		page.Button("ColoursButton", "Colours and background", 12, 32, 252, 26, () => macro.Colours())
		page.Label("See-through, %", 12, 68, 130), page.Scale("GuiTransparency", this.Steps(14, 5), 150, 68, 66, (*) => this.Look())
		page.Check("AlwaysOnTop", "Always on top", 12, 94, 200, (*) => this.Look())
		page.Card("Hive", 0, 136, 276, 126)
		page.Label("Slot, 6 to 1 from the left", 12, 34, 178), page.Count("HiveSlot", 1, 6, 194, 34, 54)
		page.Label("Bees", 12, 64, 60), page.Digits("HiveBees", 2, 194, 62, 38, , , 50)
		page.Help("HiveBeesHelp", "Bees", "How many bees are in your hive. It needn't be exact.`n`nThe macro uses it to know where you can go (the area for 35 bees, the Red Cannon) and how long to wait at the hive: with a lower number it waits longer after converting and before a fight.`n`nIf the bees aren't ready in time, put a lower number here, but at least 35 to keep the whole map open.", 246, 62)
		page.Label("Claim", 12, 94, 50), page.Turn("ClaimMethod", ["Detect", "To Slot"], 80, 94, 160, (way) => this.ClaimChosen(way))
		page.Help("ClaimMethodHelp", "Claiming a hive", "To Slot: walks straight to your slot. The surest way, and the best one in a private server.`n`nDetect: looks for the red arrows above free hives. Quicker in a public server, but a large tool such as the Tide Popper can hide the arrows.", 246, 92)
		page.Card("Start over", 0, 272, 276, 100)
		page.Button("ResetFields", "Settings of a field", 12, 34, 252, 26, () => ResetWindow.Open(window), () => Form.Value("AdvancedGather"))
		page.Idle(page.Button("ResetAll", "All settings", 12, 66, 252, 26, () => this.ResetAll()))
		page.Card("Joining the game", 287, 0, 276, 312)
		page.Idle(page.Button("TestJoin", "Try it", 194, 30, 70, 24, () => this.TestJoin()))
		page.Label("Your private server", 12, 34, 180)
		page.Text("PrivServer", 12, 58, 252, (text) => this.Server(text), "This is not a link to a private server of Bee Swarm Simulator. Copy it whole.")
		page.Label("Join by", 12, 94, 70), page.Turn("ReconnectMethod", ["Deeplink", "Browser"], 80, 94, 160, (way) => this.JoinChosen(way))
		page.Help("ReconnectMethodHelp", "Joining", "Deeplink: opens Roblox directly. Quicker, and it works for public servers too.`n`nBrowser: opens the link in your browser first. Only for when Deeplink doesn't work: browsers differ, a page can stay open, or Roblox isn't signed in there. Public servers are still joined with Deeplink.", 246, 92)
		page.Check("PublicFallback", "Else a public server", 12, 122, 200)
		page.Help("PublicFallbackHelp", "Public server", "After three tries that fail, the macro joins a public server.`n`nWithout this it keeps trying your own server until that works.", 246, 122)
		page.Head("Join again every day, if you like", 0, 158, 276)
		page.Label("Every", 12, 188, 46), page.Text("ReconnectInterval", 60, 186, 34, (text) => text = "" || text = 0 || Mod(24, text) = 0, "The day has to be divided evenly: 1, 2, 3, 4, 6, 8, 12 or 24 hours.", , "Number Limit2"), page.Label("hours, from", 100, 188, 86)
		hour := page.Text("ReconnectHour", 188, 186, 30, (text) => text = "" || text < 24, "The hour goes from 0 to 23.", , "Number Limit2"), page.Label(":", 220, 188, 8), minute := page.Text("ReconnectMin", 230, 186, 30, (text) => text = "" || text < 60, "The minutes go from 0 to 59.", , "Number Limit2")
		page.Label("in UTC, the same for everyone", 12, 216, 220, "cMuted")
		page.Button("ReconnectTimeHelp", "?", 246, 214, 20, 20, () => MsgBox(this.Times(), "When the game is joined again", 0x40000 " Owner" window.Hwnd))
		page.Label("Roblox found:", 12, 258, 100), this.roblox := page.Label("", 116, 258, 126, "vRobloxFound")
		page.Help("RobloxFoundHelp", "Roblox", "Which Roblox opens the game: the one from the website, or a launcher of its own such as Bloxstrap.`n`nThe one from the Microsoft Store doesn't work with this macro.", 246, 256)
		page.Check("FixRobloxSettings", "Correct its settings", 12, 284, 200)
		page.Help("FixRobloxHelp", "Settings of Roblox", "The macro can only work with some settings of Roblox, and puts these right:`n`n- graphics by hand, on the lowest quality`n- the smallest text`n- the shift lock switch on`n- the classic camera, not inverted`n- moving with the keyboard`n- no measurements on the screen`n`nRoblox has to be closed for that. If something is wrong when you press Start, Roblox closes and the macro joins the game again.`n`nYour own settings are kept in settings\roblox_settings_before.xml.`n`nSwitch this off to do it yourself. The macro then tells you what is wrong.", 246, 284)
		page.Card("Gathering", 287, 322, 276, 50)
		page.Check("AdvancedGather", "Advanced gathering settings", 12, 24, 228, (on) => Form.SetAnywhere("AdvancedGather", on))
		page.Help("AdvancedGatherHelp", "Advanced gathering settings", "Every field has its own best settings: pattern, start, camera, time and way home, chosen to go well with the AI that goes to tokens. That is all you need, so on the Gather page you only choose the fields.`n`nWith this on, you set all of it yourself on the Gather page. What you set there is kept when you switch this off again, but not used.", 246, 24)
		page.Card("Character", 574, 0, 276, 252)
		page.Label("Speed without haste", 12, 34, 150), page.Text("MoveSpeedNum", 200, 32, 62, (text) => text ~= "^(\d+\.?\d*|\.\d+)$", "The speed is a number, for example 33.6", , "Limit5")
		page.Check("NewWalk", "Correct for haste", 12, 60, 180)
		page.Help("NewWalkHelp", "Haste", "The macro watches everything that makes you faster (haste, a bear, the coconut, oil, a smoothie) and measures how far you really walked. That makes every walk much more exact.`n`nIt needs your speed exactly as the game shows it in its settings, without haste: 33.6 is 33.6 and not 34. The scale of your screen has to be 100%.", 246, 60)
		page.Label("Travels by the red cannon", 12, 94, 250)
		page.Label("Sprinkler", 12, 122, 80), page.Turn("SprinklerType", ["None", "Basic", "Silver", "Golden", "Diamond", "Supreme"], 104, 122, 160)
		page.Label("Balloon", 12, 150, 80), page.Turn("ConvertBalloon", ["Never", "Every", "Always", "Gather"], 104, 150, 160)
		every := () => Form.Value("ConvertBalloon") = "Every"
		page.Only(every, () => (page.Label("convert it every", 32, 178, 120), page.Digits("ConvertMins", 3, 156, 176, 44), page.Label("minutes", 204, 178, 64)))
		page.Only(() => !every(), () => page.Label(" ", 32, 178, 200))
		page.Check("DisableToolUse", "Don't use the tool", 12, 202, 200)
		page.Label("Extra wait per key, ms", 12, 228, 170), page.Count("KeyDelay", 0, 9999, 184, 228, 70)
		page.Card("Another copy of the macro", 574, 262, 276, 110)
		page.Idle(page.Button("ImportButton", "Take over its settings", 12, 36, 252, 28, () => macro.Import()))
		page.Button("ExportButton", "Save these settings", 12, 72, 252, 28, () => macro.Export())
		for box in [hour, minute]
			box.OnEvent("LoseFocus", TwoDigits), TwoDigits(box)
		if (Form.Value("ClaimMethod") = "ToSlot")
			page.Set("ClaimMethod", "To Slot")
		this.ShowRoblox(), page.Refresh()
		TwoDigits(box, *) => (box.Value != "") ? box.Value := Format("{:02}", box.Value) : 0
	}
	Steps(count, size) {
		list := []
		Loop count + 1
			list.Push((A_Index - 1) * size)
		return list
	}
	Look() {
		hidden := Form.Value("GuiTransparency")
		try WinSetTransparent(hidden ? 255 - Floor(hidden * 2.55) : "Off", this.window)
		this.window.Opt((Form.Value("AlwaysOnTop") ? "+" : "-") "AlwaysOnTop")
	}
	ShowRoblox() {
		found := {name: RobloxInstall.Words(kind := RobloxInstall.Kind()), works: RobloxInstall.Works(kind)}
		this.roblox.Text := found.name, this.roblox.UiInk := found.works ? "Link" : "Red", this.roblox.Redraw()
	}
	Sure(question, title) => MsgBox(question, title, 0x1034 " T60 Owner" this.window.Hwnd) = "Yes"
	ClaimChosen(way) {
		if (way = "Detect" && !this.Sure("The red arrows above free hives can be hidden, for example by a large tool. The macro then goes to a wrong hive.`n`nUse Detect?", "Claiming a hive"))
			this.form.Set("ClaimMethod", "To Slot")
	}
	JoinChosen(way) {
		if (way = "Browser" && !this.Sure("Joining by the browser fails more often. If Deeplink gives trouble, it is better to solve that.`n`nUse the browser?", "Joining"))
			this.form.Set("ReconnectMethod", "Deeplink")
	}
	TestJoin() => this.macro.Join() ? MsgBox("The game was joined.", "Joining", 0x1000) : 0
	ResetAll() {
		if this.Sure("Every setting goes back to what it was at the very first start, and every timer begins again.`n`nKeep a copy of the settings folder if you may want them back.`n`nGo on?", "All settings")
			DirDelete(A_WorkingDir "\settings", true), this.macro.Restart()
	}
	Server(text) {
		static asked := Map()
		if (text = "")
			return true
		if RegExMatch(text, "i)roblox\.com/(\w\w/)?games/" SettingsPage.Game "\b[^?]*\?.*privateServerLinkCode=([a-z0-9]{32})", &found)
			return "https://www.roblox.com/games/" SettingsPage.Game "/?privateServerLinkCode=" found[2]
		if !RegExMatch(text, "i)roblox\.com/share\?code=([a-f0-9]{32})&type=Server", &found)
			return false
		link := "https://www.roblox.com/share?code=" found[1] "&type=Server"
		if (link = Form.Value("PrivServer"))
			return link
		if !asked.Has(link)
			asked[link] := this.ForThisGame(link)
		return asked[link] ? link : false
	}
	ForThisGame(link) {
		try {
			web := ComObject("WinHttp.WinHttpRequest.5.1"), web.Open("GET", link, true), web.Send()
			return web.WaitForResponse(3) && web.Status = 200 && InStr(web.ResponseText, 'content="' SettingsPage.Game '"') > 0
		}
		return false
	}
	Times() {
		every := Form.Value("ReconnectInterval"), hour := Form.Value("ReconnectHour"), minute := Form.Value("ReconnectMin")
		ahead := Round(DateDiff(A_Now, A_NowUTC, "Seconds") / 60)
		text := "UTC is the time that is the same all over the world. Everyone in a server can type the same numbers here.`n`nNow it is " FormatTime(A_NowUTC, "HH:mm") " in UTC and " FormatTime(, "HH:mm") " on this computer.`n`n"
		if (!every || hour = "" || minute = "")
			return text "Nothing is planned: fill in all three numbers."
		text .= "The game is joined again at:"
		Loop 24 // every {
			at := Mod(hour + (A_Index - 1) * every, 24) * 60 + minute, here := Mod(at + ahead + 1440, 1440)
			text .= Format("`n{:02}:{:02} in UTC, {:02}:{:02} here", at // 60, Mod(at, 60), here // 60, Mod(here, 60))
		}
		return text
	}
}
class ResetWindow extends SideWindow {
	static Open(owner) {
		page := this.Make(owner, "Settings of a field")
		page.Label("Go back to how the macro came, for:", 0, 0, 400), at := 0
		for name in Settings.standard
			page.Button("Reset" StrReplace(name, " "), name, Mod(at, 3) * 150, 28 + at++ // 3 * 34, 142, 28, this.One.Bind(this, name))
		page.Button("ResetEvery", "All of them", Mod(at, 3) * 150, 28 + at // 3 * 34, 142, 28, () => this.Every(), , "primary")
		this.Fit(462, UiGui.Cap + 48 + Ceil((at + 1) / 3) * 34)
	}
	static One(name) {
		new := Settings.standard[name]
		text := name " will again be gathered like this:`n`nPattern: " new["pattern"] ", size " new["size"] ", width " new["width"]
			. "`nTurned over: " (new["invertFB"] ? "front to back " : "") (new["invertLR"] ? "left to right" : "") (new["invertFB"] || new["invertLR"] ? "" : "no")
			. "`nShift lock: " (new["shiftlock"] ? "on" : "off") "`nCamera: " new["camera"] ", " new["turns"] " times`n`nUntil: " new["gathertime"] " minutes or a bag of " new["percent"] "%"
			. "`nHome by: " new["convert"] "`nSprinkler: " new["sprinkler"] ", distance " new["distance"]
		if (this.Ask(text "`n`nGo on?"))
			this.Put(name), Settings.fields.Save(), this.Done(name)
	}
	static Every() {
		if !(this.Ask("Every field goes back to how the macro came. What you changed for them is lost.`n`nGo on?") && this.Ask("Really for every field?"))
			return
		for name in Settings.standard
			this.Put(name)
		Settings.fields.Save(), this.Done("Every field")
	}
	static Put(name) {
		for what, value in Settings.standard[name]
			Settings.fields.parts[name][what] := value
	}
	static Ask(question) => MsgBox(question, "Settings of a field", 0x40034 " Owner" this.window.Hwnd) = "Yes"
	static Done(what) => MsgBox(what " is as it came. The fields on the Gather page keep what they show until you choose them again.", "Settings of a field", 0x40040 " Owner" this.window.Hwnd)
}
