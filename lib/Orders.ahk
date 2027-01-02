#Include "%A_LineFile%\..\SettingRules.ahk"
#Include "%A_LineFile%\..\Countdown.ahk"
#Include "%A_LineFile%\..\GameFacts.ahk"
#Include "%A_LineFile%\..\MemoryWishes.ahk"
#Include "%A_LineFile%\..\JsonText.ahk"
class Orders {
	static good := 0x4D4DFF, bad := 0xFF3B30
	static computer := "i)^(send|click|upload|download|activate|minimi[sz]e|close|restartpc|debug(log)?)$"
	__New(host) => (this.host := host, this.screen := "all")
	Do(order) {
		if (InStr(order.text, this.sign) != 1)
			return
		try {
			if !this.Allowed(order.writer)
				return this.No("Only <@" this.host.Get("discordUIDCommands") "> can use commands.")
			this.file := order.file, words := Trim(SubStr(order.text, StrLen(this.sign) + 1), " `t`r`n")
			this.Choose(words)
		}
		catch as e
			this.No(e.Message)
	}
	sign => this.host.Get("commandPrefix")
	Allowed(writer) {
		who := this.host.Get("discordUIDCommands")
		if (who = "" || who = writer)
			return true
		if (SubStr(who, 1, 1) = "&")
			for role in this.host.Roles(writer)
				if (role = SubStr(who, 2))
					return true
		return false
	}
	Choose(words) {
		static methods := Map("", "Help", "help", "Help", "ss", "Look", "screenshot", "Look", "stop", "Stop", "reload", "Stop", "start", "Start", "pause", "Pause", "resume", "Resume", "unpause", "Resume"
			, "restart", "Restart", "rejoin", "Rejoin", "keep", "Keep", "replace", "Replace", "shiftlock", "ShiftLock", "finditem", "FindItem", "log", "Log", "status", "Status", "queue", "Queue"
			, "quests", "Quests", "quest", "Quest", "priority", "Priority", "field", "Field", "fields", "Field", "on", "On", "off", "Off", "planter", "Planters", "planters", "Planters"
			, "timer", "Timers", "timers", "Timers", "time", "Timers", "shrine", "Shrine", "blender", "Blender", "mm", "Memory", "memorymatch", "Memory", "prefix", "Prefix", "set", "Set", "get", "Get")
		name := StrLower(this.First(&words))
		if (name = "pc") {
			name := StrLower(this.First(&words))
			if (name = "restart")
				name := "restartpc"
			if !(name ~= Orders.computer)
				return this.No("``" this.sign "PC`` goes in front of send, click, upload, download, activate, minimize, close, restart and debug, for example ``" this.sign "PC close Roblox``. All other commands work without it.")
			if (this.host.Get("discordUIDCommands") = "")
				return this.No("For safety, this only works after you have filled in your own Discord user ID for commands, in the Discord settings of the macro.")
			return this.Yes(this.host.Computer(name, words, this.file))
		}
		if (name ~= Orders.computer)
			return this.No("Nothing was done. ``" name "`` acts on your computer, so it needs PC in front: ``" this.sign "PC " Trim(name " " words) "``")
		if (this.Place(Trim(name " " words)))
			return
		if !methods.Has(name)
			return this.No("There is no command ``" this.sign name "``. ``" this.sign "help`` shows them.")
		this.%methods[name]%(words)
	}
	Yes(text, picture := 0) => (text != "") && this.Say(text, Orders.good, picture)
	No(text) => this.Say(text, Orders.bad)
	Say(text, color, picture := 0) => this.host.Answer(Map("embeds", [this.Card("", text, color)]), picture)
	Card(title, text, color := 0, fields := 0) {
		card := Map("color", color || Orders.good)
		if (title != "")
			card["title"] := title
		if (text != "")
			card["description"] := SubStr(text, 1, 4000)
		if fields
			card["fields"] := fields
		return card
	}
	static Row(name, value, beside := true) => Map("name", name, "value", (value = "") ? "none" : SubStr(value, 1, 1000), "inline", beside ? JSON.true : JSON.false)
	First(&words) {
		at := RegExMatch(words, "\s"), word := at ? SubStr(words, 1, at - 1) : words, words := at ? Trim(SubStr(words, at)) : ""
		return word
	}
	static Joined(list) {
		text := ""
		for one in list
			text .= (A_Index > 1 ? ", " : "") one
		return text
	}
	static Slot(word, most := 3) {
		if !(word ~= "^[1-9]$" && word <= most)
			throw ValueError("Say which place you mean, 1 to " most ".")
		return Integer(word)
	}
	Help(words) {
		sign := this.sign, rows := []
		if (words ~= "i)^s(et)?$") {
			cards := []
			for part, names in SettingRules.All()
				cards.Push(this.Card(part, Orders.Joined(names)))
			for card in cards
				this.host.Answer(Map("embeds", [card]), 0)
			return
		}
		if (words ~= "i)^a(d(v(anced?)?)?)?$") {
			for row in [["set [setting] [value]", "Changes a setting. ``" sign "help set`` lists them"], ["get [setting]", "Shows a setting"], ["PC send [keys]", "Presses keys, as AutoHotkey's Send does"]
				, ["PC click [options]", "Clicks, as AutoHotkey's Click does"], ["PC upload [path]", "Sends you a file or folder"], ["PC download [folder]", "Saves the attached file there"]
				, ["PC activate [window]", "Brings a window to the front"], ["PC minimize [window]", "Minimises a window"], ["PC close [window]", "Closes a window, e.g. Roblox"]
				, ["PC restart", "Restarts your computer"], ["PC debug", "Sends a report about the macro and the computer"], ["shiftlock [on/off]", "Switches Shift Lock in the game"]
				, ["finditem [item]", "Looks for an item in your inventory and sends a picture"], ["shrine", "The next donations. ``shrine ready [n]``, ``shrine clear [n]``"]
				, ["blender", "What the blender makes. ``blender ready [n]``, ``blender clear [n]``"], ["mm", "Memory Match games, what they want first and what they leave out"]]
				rows.Push(Orders.Row(sign row[1], row[2]))
			return this.host.Answer(Map("embeds", [this.Card("More commands", "", , rows)]), 0)
		}
		if (words = "priority")
			return this.Yes("**Order of the tasks**`n" this.TaskNames() "`nChange it with ``" sign "set PriorityListNumeric 21345678``: each number is a task of this list, the first one comes first. ``default`` puts it back. It is now ``" this.host.Get("PriorityListNumeric") "``.")
		for row in [["status", "What the macro does now, with a picture"], ["queue", "The next tasks with their times"], ["quests", "Your quests and how far they are"]
			, ["quest [NPC]", "What the quest of an NPC asks for, e.g. ``" sign "quest black bear``"], ["[NPC] [number]", "The place of a quest in the priority list, e.g. ``" sign "black bear 1``. ``" sign "priority`` shows the list, ``" sign "priority enable`` and ``disable`` switch it"]
			, ["field (1-3) [name]", "The field to gather in, e.g. ``" sign "field pine tree``"], ["on/off [feature]", "Switches a feature, e.g. ``" sign "off mantis``. Without a name: shows all"]
			, ["start", "Starts the macro (F1)"], ["pause / " sign "resume", "Pauses the macro and goes on (F2)"], ["stop", "Stops the macro (F3)"], ["restart", "Starts the macro's program again, not your computer"]
			, ["rejoin (seconds)", "Closes the game and joins again, after a while if you like"], ["screenshot", "A picture of all screens. ``screenshot mode all/window/screen``"], ["keep / " sign "replace", "Keeps or replaces the amulet that is asked about"]
			, ["planters", "The planters and how to change their times"], ["timers", "The timers and how to change them"], ["log", "Sends the log file"], ["prefix [sign]", "The sign in front of commands, e.g. ``" sign "prefix +``"]
			, ["PC close [window]", "Closes a window, e.g. ``" sign "PC close Roblox``"], ["help advanced", "The other commands"]]
			rows.Push(Orders.Row(sign row[1], row[2]))
		this.host.Answer(Map("embeds", [this.Card("Commands", "", , rows)]), 0)
	}
	Look(words) {
		if (this.First(&words) != "mode")
			return this.host.Answer(Map(), this.host.Screen(this.screen))
		if !(words ~= "i)^(all|window|screen)$")
			throw ValueError("The mode must be ``all``, ``window`` or ``screen``.")
		this.screen := StrLower(words), this.Yes("Screenshots now show: " this.screen ".")
	}
	Main(action, value := 0) {
		if ((answer := this.host.Main(action, value)) = "")
			throw Error("The macro doesn't answer. It may be closed or still starting.")
		return answer
	}
	Stop(*) => (this.Main("stop"), this.Yes("Stopping the macro."))
	Start(*) {
		if this.host.playing
			throw Error((this.host.playing = 1) ? "The macro is paused. Send ``" this.sign "resume`` to go on." : "The macro is already running.")
		this.Main("start"), this.Yes("Starting the macro.")
	}
	Pause(*) => this.Hold(2, "Pausing the macro.", "The macro is already paused. Send ``" this.sign "resume`` to go on.")
	Resume(*) => this.Hold(1, "The macro goes on.", "The macro is already running.")
	Hold(from, done, already) {
		if (this.host.playing != from)
			throw Error(this.host.playing ? already : "The macro isn't running.")
		this.Main("pause"), this.Yes(done)
	}
	Restart(*) {
		this.Yes("Restarting the macro. " (this.host.playing ? "It goes on playing after that." : "It wasn't running, so send ``" this.sign "start`` after that.") " To restart your computer, use ``" this.sign "PC restart``.")
		this.host.Main("restart", 0)
	}
	Rejoin(words) {
		if !(words = "" || (words ~= "^\d{1,3}$" && words <= 600))
			throw ValueError("The wait must be a whole number of seconds, 600 at most.")
		this.Main("rejoin", Integer(words || 0)), this.Yes(words ? "Joining again in " words " seconds." : "Joining again.")
	}
	Keep(*) => this.Amulet(1, "Kept the old amulet.")
	Replace(*) => this.Amulet(2, "Replaced the amulet.")
	Amulet(choice, done) {
		answer := this.Main("amulet", choice)
		(answer = 1) ? this.Yes(done) : this.No((answer = 2) ? "The game isn't open." : "No amulet is asked about now.")
	}
	ShiftLock(words) {
		if !(words ~= "i)^(on|off|0|1)$")
			throw ValueError("Say ``on`` or ``off``.")
		on := (words = "on" || words = "1"), answer := this.Main("shift lock", on)
		(answer = 2) ? this.No("The game isn't open.") : this.Yes("Shift Lock is " (on ? "on." : "off."))
	}
	FindItem(words) {
		if (words = "")
			throw ValueError("Say which item: ``" this.sign "finditem royal jelly``.")
		if !(item := Orders.Nearest(InventoryItems(), words))
			throw ValueError("I don't know the item ``" words "``.")
		this.Main("find item", item)
	}
	Log(*) => ((why := this.host.SendLog()) != "") && this.No(why)
	Status(*) => this.Report(1)
	Queue(*) => this.Report(2)
	Quests(*) => this.Report(3)
	Report(what, more := "") {
		if ((text := this.host.Ask(what, more)) = "")
			throw Error("The macro doesn't answer. It may be closed or still starting.")
		this.Yes(text, (what = 1) ? this.host.Screen("game") : 0)
	}
	static Nearest(list, words) {
		wanted := RegExReplace(StrLower(words), "[^a-z0-9]"), best := 0, least := Min(7, StrLen(wanted))
		for one in list {
			name := RegExReplace(StrLower(one), "[^a-z0-9]")
			if (name = wanted)
				return one
			if (away := this.Distance(wanted, name)) < least
				best := one, least := away
		}
		return best
	}
	static Distance(a, b) {
		row := []
		Loop StrLen(b) + 1
			row.Push(A_Index - 1)
		for letter in StrSplit(a) {
			corner := row[1], row[1] := A_Index
			for other in StrSplit(b)
				above := row[A_Index + 1], row[A_Index + 1] := Min(above + 1, row[A_Index] + 1, corner + (letter != other)), corner := above
		}
		return row[row.Length]
	}
	static Givers(name := "") {
		static all := [["Polar Bear", "Polar"], ["Black Bear", "Black"], ["Bucko Bee", "Bucko"], ["Riley Bee", "Riley"], ["Brown Bear", "Brown"], ["Honey Bee", "Honey"], ["Bee Bear", "Bee"], ["Mother Bear", "Mother"]
			, ["Panda Bear", "Panda"], ["Science Bear", "Science"], ["Onett", "Onett"], ["Dapper Bear", "Dapper"], ["Stick Bug", "Stick"], ["Robo Bear", "Robo"], ["Spirit Bear", "Spirit"], ["Gummy Bear", "Gummy"]]
		found := [], letters := RegExReplace(StrLower(name), "[^a-z]"), beesmas := 0
		if (letters ~= "^beesmas(quests?)?$")
			return [{name: "Beesmas", giver: "", beesmas: 1}]
		if (letters ~= "^beesmas|beesmas(quest)?$")
			beesmas := 1, letters := RegExReplace(letters, "^beesmas(quest)?|beesmas(quest)?$")
		for row in all {
			whole := StrLower(StrReplace(row[1], " ")), one := {name: row[1], giver: row[2], beesmas: beesmas}
			if (letters != "" && (letters = whole || letters = StrLower(row[2])))
				return [one]
			if (name = "" || (StrLen(letters) > 2 && InStr(whole, letters) = 1))
				found.Push(one)
		}
		return found
	}
	static Names(givers) {
		names := []
		for one in givers
			names.Push(one.name)
		return this.Joined(names)
	}
	Quest(words) {
		words := Trim(RegExReplace(words, "[“”„«»" Chr(34) "|]"), " '``‘’")
		if (words = "")
			return this.Report(3)
		found := Orders.Givers(words)
		if (found.Length > 1)
			throw ValueError("Which one do you mean: " Orders.Names(found) "?")
		this.Report(5, found.Length ? found[1].name "|" found[1].giver "|" found[1].beesmas : words "|?|0")
	}
	Place(words) {
		words := RegExReplace(words, "[“”„«»‘’``']", '"'), quoted := (SubStr(words, 1, 1) = '"')
		if !(words ~= "[a-zA-Z]")
			return false
		if !RegExMatch(words, '^"?\s*([^"]*[a-zA-Z][^"]*?)\s*"?\s+"?#?(-?\d+)"?$', &part) {
			if !(quoted || Orders.Givers(words).Length)
				return false
			throw ValueError("Send the name and its new place, for example ``" this.sign "black bear 1``. ``" this.sign "priority`` shows the list.")
		}
		found := Orders.Givers(part[1])
		if (!found.Length && !quoted)
			return false
		if (found.Length != 1)
			throw ValueError(found.Length ? "Which one do you mean: " Orders.Names(found) "?" : "I don't know ``" part[1] "``. Choose from " Orders.Names(Orders.Givers()) ", or Beesmas for all Beesmas quests.")
		this.Report(4, found[1].name "|" found[1].giver "|" found[1].beesmas "|" SubStr(part[2], 1, 4))
		return true
	}
	Priority(words) {
		if !(words ~= "i)^(|on|off|enabled?|disabled?)$")
			throw ValueError("Send ``" this.sign "priority enable`` or ``" this.sign "priority disable``. ``" this.sign "priority`` alone shows the list.")
		this.Report(4, (words = "") ? "" : (words ~= "i)^(on|e)") ? "enable" : "disable")
	}
	Field(words) {
		if (words = "") {
			text := "**Fields to gather in**`n"
			Loop 3
				text .= A_Index ". " (this.host.Get("FieldName" A_Index) || "None") "`n"
			return this.Yes(text "`nChange one with ``" this.sign "field pine tree`` or ``" this.sign "field 2 rose``.")
		}
		slot := 1, all := StrSplit(SettingRules.fields, "|")
		if RegExMatch(words, "^([1-3])\s+(.+)$", &part)
			slot := Integer(part[1]), words := part[2]
		if (slot > 1)
			all.Push("None")
		found := Orders.Like(all, words, (one) => one, true)
		if (found.Length != 1)
			throw ValueError(found.Length ? "That could be " Orders.Joined(found) "." : "I don't know the field ``" words "``. Choose from " Orders.Joined(all) ".")
		this.host.Change("FieldName" slot, found[1])
		this.Yes((slot = 1 ? "The main field" : "Field " slot) " is now " found[1] ". This counts from the next trip to a field.")
	}
	static Like(list, words, name, begin := false) {
		letters := RegExReplace(StrLower(words), "[^a-z0-9]"), found := []
		if (letters = "")
			return found
		for one in list {
			own := RegExReplace(StrLower(name(one)), "[^a-z0-9]")
			if (own = letters)
				return [one]
			if (at := InStr(own, letters)) && (at = 1 || !begin)
				found.Push(one)
		}
		return found
	}
	Switches() {
		static names := Map("StingerCheck", "Vicious Bee", "MondoBuffCheck", "Mondo Chick", "ClockCheck", "Wealth Clock", "AntPassBuyCheck", "Buy Ant Pass", "QueueDiscord", "Queue messages"
			, "DiscordHideSmall", "Hide small messages", "StayCheck", "Stay longer", "JoinTrips", "Join trips", "StraightOn", "Straight on", "BlockedCheck", "Blocked walks", "GatherUntilDone", "Gather until complete", "PetalsUntilDone", "Collect petals until complete", "FeastCheck", "Beesmas Feast", "WreathCheck", "Honey Wreath"
			, "GingerbreadCheck", "Gingerbread House", "RBPDelevelCheck", "Robo Bear Party De-level", "BugrunInterruptCheck", "Bugs interrupt", "MemoryMatchInterruptCheck", "Memory Match interrupt"
			, "BeesmasGatherInterruptCheck", "Beesmas interrupt", "QuestBoostCheck", "Boost for quests", "LogQuestCheck", "Other quests", "HandInQuestCheck", "Hand in finished quests", "QuestPriorityCheck", "Quest priority")
		list := []
		for part, keys in SettingRules.All()
			for key in keys {
				if (SettingRules.Allowed(key) != "0|1" || key ~= "i)^(Stinger\w+|Commando)Check$" || !(names.Has(key) || key = "StickerStackCheck" || (key ~= "Check$" && part ~= "^(Collect|Quests|Shrine|Blender)$")))
					continue
				if ((value := this.host.Get(key)) = "")
					continue
				list.Push({key: key, on: value = 1, name: names.Has(key) ? names[key] : RegExReplace(RegExReplace(RegExReplace(key, "^Bugrun|Check$"), "Dis$", "Dispenser"), "([a-z])([A-Z])", "$1 $2")})
			}
		return list
	}
	On(words) => this.Switch(1, words)
	Off(words) => this.Switch(0, words)
	Switch(on, words) {
		all := this.Switches()
		if (words = "") {
			lists := [[], []]
			for one in all
				lists[one.on ? 1 : 2].Push(one.name)
			return this.Yes("**On**`n" (Orders.Joined(lists[1]) || "nothing") "`n`n**Off**`n" (Orders.Joined(lists[2]) || "nothing") "`n`nFor example ``" this.sign "on mantis`` or ``" this.sign "off mantis``. All bugs: ``" this.sign "on bugs``.")
		}
		if (sure := RegExMatch(words, "i)^(.+?)\s+yes$", &part))
			words := part[1]
		found := []
		if (words ~= "i)^(all\s*)?bugs?(\s*run)?$") {
			for one in all
				if (one.key ~= "^Bugrun(Ladybugs|RhinoBeetles|Spider|Mantis|Scorpions|Werewolf)Check$")
					found.Push(one)
		}
		else {
			for one in all
				if (one.key = words || one.key = words "Check")
					found := [one]
			if !found.Length
				found := Orders.Like(all, words, (one) => one.name)
			if (found.Length != 1)
				throw ValueError(found.Length ? "Which one do you mean: " Orders.Names(found) "?" : "I don't know ``" words "``. ``" this.sign "on`` shows everything that can be switched.")
		}
		if (on && !sure)
			for one in found
				if (one.key ~= SettingRules.spending)
					throw Error(one.name " spends items or tickets. To switch it on, send ``" this.sign "on " one.name " yes``.")
		for one in found
			this.host.Change(one.key, on)
		this.Yes(Orders.Names(found) (found.Length = 1 ? " is " : " are ") (on ? "on." : "off."))
	}
	Planters(words) {
		action := StrLower(this.First(&words))
		switch action {
			case "": return this.PlanterCards()
			case "harvest", "release":
				slot := this.Planted(words), this.host.Change("PlanterHarvestNow" slot, 1), this.host.Change("PlanterHarvestTime" slot, nowUnix() - 1)
				return this.Yes("Planter " slot " will be harvested.")
			case "smoking":
				slot := this.Planted(words)
				if (this.host.Get("MPlanterHold" slot) != 1 || this.host.Get("PlanterMode") != 1)
					throw Error("Planter " slot " isn't being held.")
				return (this.host.Change("MPlanterSmoking" slot, 1), this.Yes("Planter " slot " is set to smoking."))
			case "screenshot", "ss":
				return (this.host.Change("PlanterSS" (slot := this.Planted(words)), 1), this.Yes("A picture of planter " slot " will come."))
			case "clear":
				slot := Orders.Slot(words)
				for name, value in Map("PlanterName", "None", "PlanterField", "None", "PlanterNectar", "None", "PlanterHarvestFull", "", "PlanterHarvestTime", 2147483647, "PlanterEstPercent", 0, "PlanterGlitter", 0, "PlanterGlitterC", 0)
					this.host.Change(name slot, value)
				return this.Yes("Place " slot " is empty now.")
			case "add", "sub", "subtract":
				time := this.First(&words), slot := this.Planted(words), change := Countdown.Seconds(time), now := nowUnix(), old := this.host.Get("PlanterHarvestTime" slot)
				ready := (action = "add") ? Max(now, old) + change : Max(now, old - change)
				this.host.Change("PlanterHarvestTime" slot, ready)
				return this.Yes(((action = "add") ? "Added " : "Took off ") Countdown.Text(change) ". Planter " slot ": " Countdown.Text(ready - now) ".")
		}
		throw ValueError("I don't know ``planter " action "``. ``" this.sign "planters`` shows what is possible.")
	}
	Planted(word) {
		if ((name := this.host.Get("PlanterName" (slot := Orders.Slot(word)))) = "" || name = "None")
			throw Error("There is no planter in place " slot ".")
		return slot
	}
	PlanterCards() {
		static colors := Map("PaperPlanter", 0xF2C94C, "TicketPlanter", 0xE0D060, "PlasticPlanter", 0xE5C8A0, "CandyPlanter", 0xC4648C, "BlueClayPlanter", 0x5272CC, "RedClayPlanter", 0xE83C3C, "TackyPlanter", 0xB4CC6C
			, "PesticidePlanter", 0x1CA060, "HeatTreatedPlanter", 0x9C3A2E, "HydroponicPlanter", 0x96B8C0, "PetalPlanter", 0xF0F0F0, "PlanterOfPlenty", 0xF0A030)
		sign := this.sign, rows := []
		for row in [["harvest [n]", "Harvests planter ``n`` now, even if it isn't ready"], ["add [h:m:s] [n]", "Lets it grow longer"], ["sub [h:m:s] [n]", "Lets it be ready sooner"], ["clear [n]", "Forgets planter ``n``"]
			, ["smoking [n]", "Sets a held planter to smoking"], ["screenshot [n]", "Sends a picture of it at the next visit"]]
			rows.Push(Orders.Row(sign "planter " row[1], row[2]))
		cards := [this.Card("Planters", "", , rows)]
		Loop 3 {
			name := this.host.Get("PlanterName" A_Index)
			if (name = "" || name = "None")
				continue
			nectar := this.host.Get("PlanterNectar" A_Index), left := this.host.Get("PlanterHarvestTime" A_Index) - nowUnix(), manual := (this.host.Get("PlanterMode") = 1)
			time := (left <= 0 && manual && this.host.Get("MPlanterSmoking" A_Index) = 1) ? "Smoking" : (left <= 0 && manual && this.host.Get("MPlanterHold" A_Index) = 1) ? "Held" : Countdown.Text(left)
			cards.Push(this.Card(A_Index ". " RegExReplace(StrReplace(name, "Of", " Of"), "([a-z])([A-Z])", "$1 $2"), "", colors.Get(name, 0), [Orders.Row("Field", this.host.Get("PlanterField" A_Index) (nectar = "None" || nectar = "" ? "" : " (" nectar ")"))
				, Orders.Row("Ready in", time), Orders.Row("Glitter", this.host.Get("PlanterGlitter" A_Index) = 1 ? "Yes" : "No")]))
		}
		this.host.Answer(Map("embeds", cards), 0)
	}
	Timers(words) {
		action := StrLower(this.First(&words))
		if (action = "")
			return this.TimerCards()
		if !(action ~= "^(reset|ready|add|sub|subtract)$")
			throw ValueError("I don't know ``timer " action "``. ``" this.sign "timers`` shows what is possible.")
		change := (action ~= "^(add|sub)") ? Countdown.Seconds(this.First(&words)) : 0
		found := Countdown.Fitting(Countdown.All((name) => this.host.Get(name)), words)
		if (found.Length != 1)
			throw ValueError(found.Length ? "Which one do you mean: " Orders.Names(found) "?" : "I don't know the timer ``" words "``. ``" this.sign "timers`` shows them.")
		one := found[1], now := nowUnix()
		if !one.on
			throw Error(one.name " is switched off. Send ``" this.sign "on " StrLower(one.name) "`` first.")
		last := Number(this.host.Get(one.key) || 0)
		switch action {
			case "reset": last := now
			case "ready": last := 1
			case "add": last := Max(now - one.seconds, last) + change
			default: last := Max(now - one.seconds, last - change)
		}
		this.host.Change(one.key, last), this.Yes(one.name ": " StrLower(Countdown.Text(last + one.seconds - now)) ".")
	}
	TimerCards() {
		sign := this.sign, now := nowUnix(), groups := Map()
		for one in Countdown.All((name) => this.host.Get(name))
			if one.on {
				if !groups.Has(one.group)
					groups[one.group] := []
				groups[one.group].Push(Orders.Row(one.name, Countdown.Text(Number(this.host.Get(one.key) || 0) + one.seconds - now)))
			}
		cards := [this.Card("Timers", "``" sign "timer reset king beetle`` starts one again, ``" sign "timer ready king beetle`` makes it ready, ``" sign "timer add 1:00:00 king beetle`` and ``sub`` change the time.")]
		for group in ["Mobs", "Machines", "Beesmas"]
			if groups.Has(group)
				cards.Push(this.Card(group, "", [0x8B1A1A, 0xF5C518, 0x1F8A4C][A_Index], groups[group]))
		this.host.Answer(Map("embeds", cards), 0)
	}
	Shrine(words) {
		action := StrLower(this.First(&words))
		if (action = "") {
			now := this.host.Get("ShrineRot"), now := (now = 2) ? 2 : 1
			return this.host.Answer(Map("embeds", [this.Card("Wind Shrine", "", , [Orders.Row("Now", this.host.Get("ShrineItem" now)), Orders.Row("After that", this.host.Get("ShrineItem" 3 - now))
				, Orders.Row("Next donation in", Countdown.Text(Number(this.host.Get("LastShrine") || 0) + 3600 - nowUnix()))])]), 0)
		}
		slot := Orders.Slot(words, 2)
		if (action = "ready")
			return (this.host.Change("LastShrine", 0), this.host.Change("ShrineRot", slot), this.Yes("Place " slot " is next at the shrine."))
		if (action != "clear")
			throw ValueError("Use ``shrine``, ``shrine ready [n]`` or ``shrine clear [n]``.")
		this.host.Change("ShrineItem" slot, "None"), this.host.Change("ShrineAmount" slot, 0), this.host.Change("ShrineIndex" slot, 1), this.host.Change("LastShrine", 0)
		this.Yes("Place " slot " of the shrine is empty now.")
	}
	Blender(words) {
		action := StrLower(this.First(&words))
		if (action = "") {
			cards := [this.Card("Blender", "What the blender makes, one after the other.")]
			Loop 3 {
				item := this.host.Get("BlenderItem" A_Index), times := this.host.Get("BlenderIndex" A_Index)
				if (item = "None" || item = "" || !(times = "Infinite" || times > 0))
					continue
				cards.Push(this.Card(A_Index ". " RegExReplace(item, "([a-z])([A-Z])", "$1 $2"), "", , [Orders.Row("How many", this.host.Get("BlenderAmount" A_Index)), Orders.Row("Times", (times = "Infinite") ? "endlessly" : times)
					, Orders.Row("Ready in", Countdown.Text(Number(this.host.Get("BlenderTime" A_Index) || 0) - nowUnix()))]))
			}
			return this.host.Answer(Map("embeds", cards), 0)
		}
		slot := Orders.Slot(words)
		if !(action = "ready" || action = "clear")
			throw ValueError("Use ``blender``, ``blender ready [n]`` or ``blender clear [n]``.")
		this.host.Change("BlenderCount" slot, 0), this.host.Change("BlenderTime" slot, 0), this.host.Change("BlenderRot", slot)
		if (action = "ready")
			return (this.host.Change("BlenderEnd", 1), this.Yes("Place " slot " is next in the blender."))
		this.host.Change("BlenderItem" slot, "None"), this.host.Change("BlenderAmount" slot, 0), this.host.Change("BlenderIndex" slot, 1)
		this.Yes("Place " slot " of the blender is empty now.")
	}
	Memory(words) {
		static games := ["Normal", "Mega", "Night", "Extreme", "Winter"]
		action := StrLower(this.First(&words)), sign := this.sign, get := (name) => this.host.Get(name)
		if (action = "") {
			cards := [this.Card("Memory Match", "", , [Orders.Row(sign "mm enable [game]", "Plays this game"), Orders.Row(sign "mm disable [game]", "Leaves it out"), Orders.Row(sign "mm ignore [item] (game)", "Leaves an item out, or takes it again"), Orders.Row(sign "mm first [item] [game]", "Puts an item at the top of the list")])]
			for game in games {
				if (this.host.Get(game "MemoryMatchCheck") != 1)
					continue
				left := [], wanted := [], off := MemoryWishes.Off(game, get)
				for key in MemoryWishes.Order(game, get)
					off.Has(key) ? left.Push(MemoryWishes.Name(key)) : wanted.Length < 6 ? wanted.Push(MemoryWishes.Name(key)) : 0
				cards.Push(this.Card(game " Memory Match", "", , [Orders.Row("Ready in", Countdown.Text(Number(this.host.Get("Last" game "MemoryMatch") || 0) + MemoryGames()[game].wait - nowUnix())), Orders.Row("Wants first", Orders.Joined(wanted)), Orders.Row("Leaves out", Orders.Joined(left))]))
			}
			return this.host.Answer(Map("embeds", cards), 0)
		}
		if (action = "enable" || action = "disable") {
			game := Orders.Game(games, words)
			return (this.host.Change(game "MemoryMatchCheck", on := (action = "enable")), this.Yes(game " Memory Match is " (on ? "on." : "off.")))
		}
		if !(action = "ignore" || action = "first")
			throw ValueError("Use ``mm enable``, ``mm disable``, ``mm ignore`` or ``mm first``.")
		game := ""
		for one in games
			if RegExMatch(words, "i)^(.+)\s+" one "$", &part)
				game := one, words := part[1]
		keys := []
		for key in MemoryPrizes()
			keys.Push(key)
		found := Orders.Like(keys, words, (key) => key, true)
		if !found.Length
			found := Orders.Like(keys, words, (key) => MemoryPrizes()[key].name, true)
		if (found.Length != 1)
			throw ValueError(found.Length ? "Which one do you mean: " Orders.Joined(found) "?" : "I don't know the item ``" words "``. Write it like ``royaljelly``.")
		key := found[1], prize := MemoryPrizes()[key], all := [], out := 1
		for one in games
			if (prize.games & MemoryGames()[one].bit && (game = "" || game = one))
				all.Push(one), out := out && !MemoryWishes.Off(one, get).Has(key)
		if !all.Length
			throw ValueError(prize.name " can't be won in the " game " game.")
		if (action = "first") {
			for one in all
				this.host.Change("MemoryOrder" one, MemoryWishes.Moved(one, get, key, "")), this.host.Change("MemoryOff" one, MemoryWishes.Ticked(one, get, key, 1))
			return this.Yes(prize.name " come first in " (game ? "the " game " game." : "all games."))
		}
		for one in all
			this.host.Change("MemoryOff" one, MemoryWishes.Ticked(one, get, key, !out))
		this.Yes(prize.name (out ? " are left out in " : " are taken again in ") (game ? "the " game " game." : "all games."))
	}
	static Game(games, word) {
		for game in games
			if (game = word)
				return game
		throw ValueError("The game must be one of: " this.Joined(games) ".")
	}
	Prefix(words) {
		if (words = "" || words ~= "\s")
			throw ValueError("Send the new sign, one to three letters without a space.")
		this.host.Change("commandPrefix", SubStr(words, 1, 3)), this.Yes("Commands now begin with ``" SubStr(words, 1, 3) "``.")
	}
	TaskNames() {
		static tasks := ["Night", "Mondo Chick", "Planters", "Bugs", "Collecting", "Quests", "Boosts", "Gathering"]
		text := ""
		for number in StrSplit(this.host.Get("PriorityListNumeric") ~= "^[1-8]{8}$" ? this.host.Get("PriorityListNumeric") : "12345678")
			text .= A_Index ". " tasks[number] " (" number ")`n"
		return text
	}
	Set(words) {
		name := this.First(&words)
		if (name = "")
			throw ValueError("Send the setting and its value, for example ``" this.sign "set FieldName1 Rose``. ``" this.sign "help set`` lists them.")
		if (name = "bugrun")
			return this.Switch((words = "on" || words = "1") ? 1 : (words = "off" || words = "0") ? 0 : Fail("Say ``on`` or ``off``."), "bugs")
		if (order := name ~= "i)^priority(List(Numeric)?)?$")
			name := "PriorityListNumeric", words := (words = "default") ? "12345678" : words
		if (name ~= SettingRules.spending && words != "0" && words != "")
			throw Error("``" name "`` spends items or tickets. Use ``" this.sign "on " RegExReplace(name, "i)Check$") " yes`` if you want that.")
		new := SettingRules.Check(name, words), this.host.Change(new.name, new.value)
		this.Yes(order ? "**New order of the tasks**`n" this.TaskNames() : "``" new.name "`` is now ``" (new.value = "" ? "<blank>" : new.value) "``."
			. ((new.name ~= "^Field(Pattern|Until|Return|Sprinkler|Rotate|Drift)" && !this.host.Get("AdvancedGather")) ? " It isn't used now: every field has its best settings. ``" this.sign "set AdvancedGather 1`` uses your own." : ""))
		Fail(why) {
			throw ValueError(why)
		}
	}
	Get(words) {
		words := StrReplace(words, " ")
		if (words ~= "i)^priority(List(Numeric)?)?$")
			return this.Yes("**Order of the tasks**`n" this.TaskNames())
		if (words ~= "i)^(bottoken|\w*webhook)$")
			throw Error("This one is secret, so it isn't shown here.")
		if !(found := SettingRules.Find(words))
			throw ValueError("There is no setting ``" words "``.")
		this.host.Answer(Map("embeds", [this.Card("", "", , [Orders.Row(found.name, (value := this.host.Get(found.name)) = "" ? "<blank>" : value, false)])]), 0)
	}
}
