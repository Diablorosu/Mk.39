#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\SideWindow.ahk"
#Include "%A_LineFile%\..\Time.ahk"
class StatusPage {
	static Times := Map("Runtime", "Playing", "GatherTime", "Gathering", "ConvertTime", "Converting")
	static Order := ["Runtime", "GatherTime", "ConvertTime", "ViciousKills", "BossKills", "BugKills", "PlantersCollected", "QuestsComplete", "Disconnects"]
	static Names := ["Playing", "Gathering", "Converting", "Vicious Bees", "Bosses", "Bugs", "Planters", "Quests", "Disconnects"]
	static Rows := 8
	__New(window, left, top, turned := (*) => 0) {
		this.window := window, this.lines := []
		page := this.form := Form(window, left, top)
		page.Card("Log", 0, 0, 420, 208)
		page.Check("StatusLogReverse", "Newest on top", 12, 30, 150, (on) => (this.ShowLog(), turned(on)))
		this.log := page.Put("Text", 12, 51, 398, 154, "-Wrap vStatusLog")
		page.Card("What comes next", 0, 218, 420, 154)
		page.Check("QueueDiscord", "Show it on Discord too", 12, 30, 220)
		this.next := page.Put("Text", 12, 52, 398, 98, "-Wrap vNextTasks", "The next 5 tasks stand here while the macro plays.")
		page.Card("Counted", 430, 0, 420, 262)
		page.Head("In total", 150, 34, 120), page.Head("This time", 280, 34, 120)
		this.shown := Map()
		for at, what in StatusPage.Order {
			y := 58 + (at - 1) * 19
			page.Label(StatusPage.Names[at], 12, y, 130)
			for since, x in Map("Total", 150, "Session", 280)
				this.shown[since what] := page.Label("", x, y, 120, "Center v" since what)
		}
		page.Button("ResetTotals", "Total from 0", 292, 232, 116, 24, () => this.StartOver("Total"))
		page.Card("Discord", 430, 272, 420, 100)
		page.Always(page.Check("DiscordHideSmall", "Leave out the small messages", 12, 34, 260))
		page.Button("DiscordSettings", "Discord settings", 12, 62, 396, 28, () => DiscordWindow.Open(window))
		this.ShowCounts(), page.Refresh()
	}
	Add(text) {
		this.lines.Push(FormatTime(, "[HH:mm:ss] ") StrSplit(text, "`n", "`r")[1])
		if (this.lines.Length > StatusPage.Rows)
			this.lines.RemoveAt(1)
		this.ShowLog()
	}
	ShowLog() {
		text := ""
		for line in this.lines
			text := Form.Value("StatusLogReverse") ? line "`n" text : text line "`n"
		this.Write(this.log, RTrim(text, "`n"))
	}
	ShowNext(text) => this.Write(this.next, text)
	ShowCounts(running := {}) {
		for key, ctrl in this.shown {
			what := RegExReplace(key, "^(Total|Session)"), value := Form.Value(key)
			this.Write(ctrl, StatusPage.Times.Has(what) ? DurationFromSeconds(value + (running.HasOwnProp(what) ? running.%what% : 0)) : value)
		}
	}
	StartOver(since) {
		for what in StatusPage.Order
			Form.Keep(since what, 0)
		this.ShowCounts()
	}
	Write(ctrl, text) => (ctrl.Text != text) ? ctrl.Text := text : 0
}
class DiscordWindow extends SideWindow {
	static Pictures := Map("CriticalSSCheck", "Critical events", "AmuletSSCheck", "Amulets", "MachineSSCheck", "Machines", "BalloonSSCheck", "Balloon", "ViciousSSCheck", "Vicious Bee"
		, "DeathSSCheck", "Deaths", "PlanterSSCheck", "Planters", "HoneySSCheck", "Honey after converting", "HoneyUpdateSSCheck", "Honey every hour")
	static Calls := Map("CriticalErrorPingCheck", "Critical errors", "DisconnectPingCheck", "Disconnects", "GameFrozenPingCheck", "Game is frozen", "PhantomPingCheck", "Phantom"
		, "UnexpectedDeathPingCheck", "Unexpected deaths", "EmergencyBalloonPingCheck", "Balloon nearly lost")
	static Open(owner) {
		page := this.Make(owner, "Discord"), this.tabs := []
		on := () => Form.Value("DiscordCheck"), bot := () => Form.Value("DiscordMode")
		page.Check("DiscordCheck", "Send messages to Discord", 0, 4, 220)
		for at, name in ["By webhook", "By bot"]
			this.tabs.Push(tab := page.Button("DiscordBy" at, name, 260 + (at - 1) * 150, 0, 150, 28, this.Choose.Bind(this, at - 1), ((at) => () => Form.Value("DiscordMode") != at - 1)(at), "segment"))
		page.Card("Where to", 0, 40, 560, 140)
		id := (text) => text = "" || text ~= "^\d{17,20}$", who := (text) => text = "" || text ~= "^&?\d{17,20}$"
		page.Only(() => !bot(), () => (page.Label("Webhook", 12, 36, 90)
			, page.Text("Webhook", 106, 34, 370, (text) => this.Webhook(text), "This is not the address of a Discord webhook. Copy it whole.", on)
			, page.Button("CopyWebhook", "Copy", 484, 34, 64, 24, () => A_Clipboard := Form.Value("Webhook"), on)))
		page.Only(bot, () => (page.Label("Bot token", 12, 36, 90)
			, page.Text("BotToken", 106, 34, 370, (text) => this.Token(text), "This is not the token of a bot. Copy it whole.", on)
			, page.Button("CopyToken", "Copy", 484, 34, 64, 24, () => A_Clipboard := Form.Value("BotToken"), on)))
		for at, kind in ["Main", "Report"]
			page.Only(bot, Channel.Bind(kind, 12 + (at - 1) * 272))
		page.Only(bot, () => (page.Label("Who may give commands (user or &&role)", 12, 106, 300), page.Text("discordUIDCommands", 330, 104, 218, who, "An id has 17 to 20 digits, with & in front for a role.", on)))
		page.Only(() => !bot(), () => page.Label("Channels and commands need a bot.", 12, 72, 400, "cMuted"))
		page.Card("Pictures", 0, 190, 275, 292)
		pictures := () => on() && Form.Value("ssCheck")
		page.Check("ssCheck", "Send pictures with", 12, 32, 200, , on)
		this.List(DiscordWindow.Pictures, page, pictures)
		page.Card("Call someone", 285, 190, 275, 292)
		calls := () => on() && Form.Value("criticalCheck")
		page.Check("criticalCheck", "Mention", 12, 32, 84, , on)
		page.Text("discordUID", 98, 30, 165, who, "An id has 17 to 20 digits, with & in front for a role.", calls)
		this.List(DiscordWindow.Calls, page, calls)
		page.Show(), this.Fit(580, UiGui.Cap + 498)
		Channel(kind, x) {
			mine := () => on() && Form.Value(kind "ChannelCheck")
			page.Check(kind "ChannelCheck", (kind = "Main") ? "Messages" : "Reports", x, 70, 92, , on)
			page.Text(kind "ChannelID", x + 94, 68, 170, id, "A channel id has 17 to 20 digits.", mine)
		}
	}
	static List(choices, page, when) {
		at := 0
		for name, label in choices
			page.Check(name, label, 28, 58 + at++ * 25, 230, , when)
	}
	static Choose(mode) {
		Form.Keep("DiscordMode", mode)
		this.page.Show(), this.page.Refresh()
		try this.window.Refresh(1)
	}
	static Webhook(text) => (text = "") || (RegExMatch(text, "i)https://((canary|ptb)\.)?discord(app)?\.com/api/webhooks/\d+/[\w-]+", &found) ? found[0] : false)
	static Token(text) => (text = "") || (RegExMatch(text, "[\w-]{20,}\.[\w-]{5,}\.[\w-]{25,}", &found) ? found[0] : false)
}
