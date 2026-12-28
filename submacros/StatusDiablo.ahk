; Writes the macro's log, sends its lines to Discord, and carries out the commands that D writes there.
; What a line looks like is in lib\StatusLine.ahk, what the commands are in lib\Orders.ahk, how Discord is reached in lib\DiscordLink.ahk.
#SingleInstance Force
#NoTrayIcon
#MaxThreads 255
#Include "%A_ScriptDir%\..\lib"
#Include "Time.ahk"
#Include "ErrorHandling.ahk"
#Include "GameWindow.ahk"
#Include "Picture.ahk"
#Include "Signals.ahk"
#Include "LiveSettings.ahk"
#Include "DiscordLink.ahk"
#Include "StatusLine.ahk"
#Include "Orders.ahk"
#Include "DebugReport.ahk"
SetWorkingDir(A_ScriptDir "\..")
CoordMode("Mouse", "Client")
if !A_Args.Length {
	MsgBox("The macro starts this script by itself.", "Mk.39 Macro")
	ExitApp()
}

waiting := [] ; lines of the macro that weren't sent yet
OnMessage(0xC2, NewLine, 255)
OnMessage(Signals.text, Letter, 255)
OnMessage(Signals.setting, NumberChanged, 255)
OnMessage(0x5553, (*) => (LiveSettings.Again(), 0), 255)
OnMessage(Signals.alive, (*) => (Signals.Post(Signals.guard, Signals.alive, 3), 0))
OnMessage(0x5559, ItemFound)
OnExit(Goodbye)

Choices.Read()
bot := Orders(Helper), Connection.Begin()
Loop {
	Safely(NextLine)
	if (Mod(A_Index, 10) = 0) {
		Safely(() => Choices.Read()), Safely(Listen), Safely(() => HoneyMessage.Update())
		Safely(() => LogFile.Trim()), Safely(() => Post.Again()), Safely(() => Connection.CheckNow())
	}
	Sleep(100)
}

; an error in one part is written down and doesn't end the others: this script also keeps the log
Safely(part) {
	try part()
	catch as e
		dm_NoteError(e)
}

; ---- what comes in ----

NewLine(kind, line, *) {
	Critical()
	text := StrGet(line), waiting.Push(text)
	LogFile.Add(text) ; at once: sending can take a minute
	return 1 ; tells the macro that it arrived
}
; a finished message of the hourly report, as Discord wants it
Letter(kind, letter, *) {
	Critical()
	text := StrGet(NumGet(letter + 2 * A_PtrSize, "Ptr"))
	SetTimer(() => Safely(() => DiscordLink.Send(JSON.parse(text, true), , Choices.Reports())), -10)
	return 0
}
NumberChanged(which, value, *) {
	if (which = Signals.settings["MacroState"])
		Helper.playing := value
	else if (which = 221) ; in a public server
		Choices.public := value
	else
		LiveSettings.Again()
	return 0
}
; the answer to "find item": the place of the item from the top of the screen, or 0 and why not
ItemFound(top, why, *) {
	SetTimer(() => Safely(Answer), -10)
	return 0
	Answer() {
		if !top
			return DiscordLink.Say((why = 0) ? "The game isn't open." : (why = 1) ? "The item isn't in the inventory." : "The inventory doesn't open.", {color: Orders.bad})
		area := GameWindow.Area(GameWindow.Handle())
		DiscordLink.Say("Here it is.", {color: Orders.good, picture: Snaps.Take(area.x, top, 306, 97)})
	}
}

; ---- settings ----

class Choices {
	static public := 0
	static Get(name) => LiveSettings.Get(name)
	static Read() {
		before := this.Bot()
		if !LiveSettings.Read()
			return
		DiscordLink.bot := (this.Get("discordMode") = 1), DiscordLink.webhook := this.Get("webhook"), DiscordLink.token := this.Get("bottoken")
		DiscordLink.channel := (this.Get("MainChannelCheck") = 1 && StrLen(this.Get("MainChannelID")) > 16) ? this.Get("MainChannelID") : ""
		if (before != this.Bot())
			Connection.CheckSoon()
	}
	static Bot() => this.Get("discordMode") "|" this.Get("discordCheck") "|" this.Get("bottoken") "|" this.Get("MainChannelID") "|" this.Get("MainChannelCheck")
	static Reports() => (this.Get("ReportChannelCheck") = 1 && StrLen(this.Get("ReportChannelID")) > 16) ? this.Get("ReportChannelID") : ""
}

; ---- the log ----

class LogFile {
	static path := "settings\debug_log.txt", most := 8000000, kept := 4194304
	static Add(line) {
		if (Choices.Get("DebugLogEnabled") = 1)
			try FileAppend(StrReplace(line, "`n", " - ") "`n", this.path)
	}
	; a log that got too long keeps its newest part
	static Trim() {
		if (!FileExist(this.path) || FileGetSize(this.path) < this.most)
			return
		Critical() ; no line may come in between
		try {
			file := FileOpen(this.path, "r"), file.Seek(-this.kept, 2), file.ReadLine(), text := file.Read(), file.Close()
			file := FileOpen(this.path, "w"), file.Write(text), file.Close()
		}
		Critical("Off")
	}
}

; ---- lines to Discord ----

NextLine() {
	if !waiting.Length
		return
	line := StatusLine(waiting.RemoveAt(1)), set := (name) => Choices.Get(name)
	if (set("discordCheck") = 1) {
		if ((goes := line.Honey(set)) != "")
			HoneyMessage.on := goes, HoneyMessage.color := line.Color(set)
		calls := line.Calls(set), wants := line.Picture(set)
		if (wants != "none" || calls || set("DiscordHideSmall") != 1 || !line.Small()) {
			picture := 0
			if (wants != "none")
				Safely(() => picture := (wants = "game") ? (Snaps.Game() || Snaps.Screen()) : Snaps.Honey(1, wants = "both")) ; without a picture the line still goes out
			Post.Line({text: line.shown, color: line.Color(set), ping: calls ? "<@" set("discordUID") ">" : "", picture: picture, channel: line.Leaders() ? Choices.Reports() : ""})
		}
	}
	if (line.whole = "Detected: Night")
		TellNight(set)
}
class Post {
	static late := [], tried := 0
	; what can't be sent now is kept, at most 30 lines and without the picture, and goes out in the right order later
	static Line(message) {
		if !this.late.Length {
			DiscordLink.Say(message.text, message)
			if !DiscordLink.unreached
				return
			this.tried := A_TickCount
		}
		message.picture := 0, this.late.Push(message)
		if (this.late.Length > 30)
			this.late.RemoveAt(1)
	}
	static Again() {
		if (!this.late.Length || A_TickCount - this.tried < 60000)
			return
		while this.late.Length {
			DiscordLink.Say(this.late[1].text, this.late[1]), this.tried := A_TickCount
			if DiscordLink.unreached
				return
			this.late.RemoveAt(1)
		}
	}
}
; one message with the honey and the bag that changes every second while the character gathers or converts
class HoneyMessage {
	static on := 0, color := 0, id := ""
	static Update() {
		if !(this.on && Choices.Get("HoneyUpdateSSCheck") = 1 && Choices.Get("discordCheck") = 1)
			return this.id := ""
		if !(picture := Snaps.Honey(1, 1))
			return
		message := Map("embeds", [Map("description", "[" A_Hour ":" A_Min ":" A_Sec "] Honey and bag", "color", this.color, "image", Map("url", "attachment://honey.png"))], "attachments", [])
		files := [{name: "honey.png", bytes: picture.Bytes("png")}]
		if (this.id = "")
			this.id := DiscordLink.Send(message, files)
		else if !DiscordLink.Change(this.id, message, files)
			this.id := ""
	}
}
; tells others that it is night here, only when this is the own server
TellNight(set) {
	if (set("NightAnnouncementCheck") != 1 || Choices.public || set("NightAnnouncementWebhook") = "")
		return
	name := set("NightAnnouncementName"), who := set("NightAnnouncementPingID"), link := set("PrivServer")
	DiscordLink.Send(Map("content", (who = "") ? "" : "<@" who ">", "embeds", [Map("title", "Night in " (name = "" ? "the" : name "'s") " server", "url", link, "color", 0x1B2A49
		, "description", "There may be a Vicious Bee in [this server](" link ").", "timestamp", FormatTime(A_NowUTC, "yyyy-MM-ddTHH:mm:ssZ"))]), , , set("NightAnnouncementWebhook"))
}

; ---- pictures ----

class Snaps {
	static Take(x, y, w, h) {
		if (w < 1 || h < 1)
			return 0
		made := Picture(w, h), seen := Shot(w, h).Take(x, y)
		Loop w * h ; the screen knows no transparency, a file has to say that it is solid
			NumPut("UInt", NumGet(seen.pixels, A_Index * 4 - 4, "UInt") | 0xFF000000, made.pixels, A_Index * 4 - 4)
		return made
	}
	static Game() {
		area := GameWindow.Area(GameWindow.Handle())
		return this.Take(area.x, area.y, area.w, area.h)
	}
	; all: every screen, else only the first
	static Screen(all := true) {
		size := (number) => DllCall("GetSystemMetrics", "Int", number)
		return all ? this.Take(size(76), size(77), size(78), size(79)) : this.Take(0, 0, A_ScreenWidth, A_ScreenHeight)
	}
	static Window() {
		try {
			WinGetClientPos(&x, &y, &w, &h, "A")
			return this.Take(x, y, w, h)
		}
		return this.Screen()
	}
	; the two bars at the top of the game: honey left of the middle, the bag right of it. In the picture they stand below each other
	static Honey(honey, bag) {
		handle := GameWindow.Handle(), area := GameWindow.Area(handle)
		if (area.w <= 600)
			return 0
		top := area.y + GameWindow.TopOffset(handle), middle := area.x + area.w // 2, both := Picture(294, 36 * honey + 35 * bag)
		if honey
			both.Put(this.Take(middle - 300, top, 294, 36), 0, 0)
		if bag
			both.Put(this.Take(middle, top, 294, 35), 0, 36 * honey)
		return both
	}
}

; ---- commands ----

; reads the channel once a second
Listen() {
	if (Choices.Get("discordCheck") != 1 || !DiscordLink.bot || DiscordLink.channel = "")
		return
	for order in DiscordLink.News(DiscordLink.channel)
		; the first look finds the newest message, which may be old. An old command, or a restart that was already done, mustn't be carried out again
		if !(order.first && (order.text ~= "i)^\s*.{0,3}\s*(pc\s+)?restart\b" || nowUnix() - DiscordLink.WrittenAt(order.id) > 90))
			Helper.answering := order.id, bot.Do(order)
}

; what Orders asks for
class Helper {
	static playing := 0, answering := ""
	static Get(name) => Choices.Get(name)
	static Change(name, value) => LiveSettings.Change(name, value)
	static Answer(message, picture := 0) {
		files := []
		if picture {
			files.Push({name: "picture.png", bytes: picture.Bytes("png")})
			if message.Has("embeds")
				message["embeds"][1]["image"] := Map("url", "attachment://picture.png")
		}
		DiscordLink.Send(DiscordLink.Reply(message, this.answering), files)
	}
	; the macro puts its answer in a file, because a message between scripts is only a number
	static Ask(what, more := "") {
		reply := "settings\bot_reply.txt", question := "settings\bot_ask.txt", text := ""
		for file in [reply, question]
			try FileDelete(file)
		if (more != "")
			FileAppend(more, question, "UTF-8")
		if (Signals.Wait(Signals.main, Signals.ask, what, 0, 5000) != "")
			try text := FileRead(reply, "UTF-8")
		try FileDelete(reply)
		return text
	}
	static Main(action, value := 0) {
		switch action {
			case "start", "pause", "stop": return Signals.Post(Signals.main, Signals.key, Map("start", 1, "pause", 2, "stop", 3)[action]) || ""
			case "rejoin": return Signals.Post(Signals.main, Signals.sample, value) || ""
			case "amulet": return Signals.Wait(Signals.main, Signals.amulet, value)
			case "shift lock": return Signals.Wait(Signals.main, Signals.shiftLock, value)
			case "find item":
				for item in InventoryItems()
					if (item = value)
						return Signals.Post(Signals.main, Signals.item, A_Index) || ""
			case "restart":
				SplitPath(A_WorkingDir, , &folder)
				if !FileExist(program := folder "\Diablo Macro.exe")
					throw Error("Diablo Macro.exe isn't in its folder any more, so the macro can't start itself again.")
				Run('"' program '"' (this.playing ? " 1" : ""))
		}
		return ""
	}
	static Screen(kind) => (kind = "game") ? Snaps.Game() : (kind = "window") ? Snaps.Window() : Snaps.Screen(kind = "all")
	static SendLog() => DiscordLink.SendFile(LogFile.path, this.answering)
	static Roles(writer) {
		channel := DiscordLink.Ask("channels/" DiscordLink.channel)
		if (channel.status != 200)
			return []
		member := DiscordLink.Ask("guilds/" JSON.parse(channel.text)["guild_id"] "/members/" writer)
		return (member.status = 200) ? JSON.parse(member.text)["roles"] : []
	}

	static Computer(action, words, file) {
		switch action {
			case "send": return (Send(words), "Sent ``" words "``.")
			case "click":
				if RegExMatch(words, "i)^mode\s+(screen|window|client)$", &mode)
					return (CoordMode("Mouse", mode[1]), "Places for clicks now count from the " StrLower(mode[1]) ".")
				if RegExMatch(words, "i)^(.*(?:WheelUp|WheelDown|WU|WD))\s+(\d{1,3})$", &wheel) {
					Loop wheel[2]
						Click(wheel[1]), Sleep(50)
				} else
					Click(words)
				return "Clicked ``" (words || "here") "``."
			case "upload":
				if this.Secret(words)
					throw Error("The settings hold the key to your bot, so they aren't sent to Discord.")
				if (why := DiscordLink.SendFile(words, this.answering))
					throw Error(why)
				return ""
			case "download":
				if (file = "" || words = "")
					throw ValueError("Attach a file and say in which folder it belongs.")
				folder := RTrim(StrReplace(words, "/", "\"), "\"), name := RegExReplace(RegExReplace(file, "\?.*$"), "^.*/")
				DirCreate(folder), Download(file, folder "\" name)
				return "Saved ``" folder "\" name "``."
			case "close", "activate", "minimize", "minimise":
				DetectHiddenWindows(false), window := (words = "") ? 0 : WinExist(words)
				if !window
					throw Error("There is no window ``" words "``.")
				title := WinGetTitle("ahk_id " window)
				if (action = "activate")
					WinActivate("ahk_id " window)
				else if (action != "close")
					WinMinimize("ahk_id " window)
				else {
					if ((main := Signals.Window(Signals.main)) && WinGetPID("ahk_id " window) = Signals.Owner(main))
						throw Error("This is the macro itself, so it stays open.")
					WinKill("ahk_id " window, , 3)
				}
				return ((action = "close") ? "Closed" : (action = "activate") ? "Brought to the front:" : "Minimised") " ``" title "``."
			case "restartpc": return (Bye(), "Your computer restarts in 5 seconds.")
			default: return DebugReport.Make(WinExist("Mk.39 Macro ahk_class AutoHotkeyGUI") ? WinGetTitle() : "")
		}
		Bye() => SetTimer(() => Shutdown(6), -5000)
	}
	; whether a path leads to the settings file or a folder that holds it
	static Secret(path) {
		path := Trim(path, " `"\/"), full := ""
		Loop Files path, "FD"
			full := A_LoopFileFullPath
		size := DllCall("GetFullPathName", "Str", full || path, "UInt", 0, "Ptr", 0, "Ptr", 0), long := Buffer(size * 2 + 2, 0)
		DllCall("GetFullPathName", "Str", full || path, "UInt", size, "Ptr", long, "Ptr", 0), long := RTrim(StrGet(long), "\")
		return InStr(long, "dm_config") || (InStr(FileExist(path), "D") && InStr(A_WorkingDir "\settings\", long "\") = 1)
	}
}

; ---- the start ----

; says hello, and looks what is still missing before commands can work
class Connection {
	static at := 0
	static Begin() => (Choices.Get("discordCheck") = 1 && DiscordLink.Say("Connected to Discord.", {color: Orders.good}), this.CheckSoon())
	static CheckSoon() => this.at := A_TickCount + 8000
	static CheckNow() {
		if (!this.at || A_TickCount < this.at)
			return
		this.at := 0
		if (!DiscordLink.bot || Choices.Get("discordCheck") != 1)
			return
		problem := this.Problem(), sign := Choices.Get("commandPrefix")
		if (problem = "")
			DiscordLink.Say("Ready for commands. Send ``" sign "help`` to see them." (Choices.Get("discordUIDCommands") != "" ? "" : "`n`nAnyone who can write here can control the macro. Fill in your own user ID for commands to change that."), {color: Orders.good})
		file := FileOpen("settings\bot_state.txt", "w", "UTF-8"), file.Write("Discord bot: " (problem || "ready for commands")), file.Close()
		Signals.Post(Signals.main, Signals.ask, 9)
	}
	static Problem() {
		if (DiscordLink.token = "")
			return "the bot token is missing"
		app := DiscordLink.Ask("applications/@me")
		if (app.status = 401)
			return "Discord doesn't accept the bot token, copy it again"
		if (app.status != 200)
			return "Discord can't be reached (" app.status ")"
		if !(JSON.parse(app.text).Get("flags", 0xC0000) & 0xC0000)
			return "switch on Message Content Intent on the Bot page of the Discord Developer Portal"
		if (DiscordLink.channel = "")
			return "tick Main Channel and paste its ID"
		if (DiscordLink.Ask("channels/" DiscordLink.channel).status != 200)
			return "the bot can't see the main channel. Invite it to your server and check the channel ID"
		if (DiscordLink.Ask("channels/" DiscordLink.channel "/messages?limit=1").status != 200)
			return "the bot may not read the main channel. Allow it Read Message History"
		return ""
	}
}

; the last lines go out, but not for long: a new start waits two seconds for this script to end
Goodbye(*) {
	Critical()
	DiscordLink.hurry := true, begin := A_TickCount
	while (waiting.Length && A_TickCount - begin < 700)
		try NextLine()
}
