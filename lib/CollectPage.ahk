#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\ItemSlots.ahk"
#Include "%A_LineFile%\..\SideWindow.ahk"
#Include "%A_LineFile%\..\GameFacts.ahk"
#Include "%A_LineFile%\..\MemoryWishes.ahk"
#Include "%A_LineFile%\..\GamePictures.ahk"
class CollectPage {
	static BlenderItems := ["RedExtract", "BlueExtract", "Enzymes", "Oil", "Glue", "TropicalDrink", "Gumdrops", "MoonCharms", "Glitter", "StarJelly", "PurplePotion"
		, "SoftWax", "HardWax", "SwirledWax", "CausticWax", "FieldDice", "SmoothDice", "LoadedDice", "SuperSmoothie", "Turpentine"]
	static Bugs := Map("Ladybugs", "Ladybugs", "RhinoBeetles", "Rhino Beetles", "Spider", "Spider", "Mantis", "Mantis", "Scorpions", "Scorpions", "Werewolf", "Werewolf")
	static StingerFields := [["Clover", "Clover", 0], ["Spider", "Spider", 5], ["Cactus", "Cactus", 15], ["Rose", "Rose", 15], ["MountainTop", "Mountain Top", 25], ["Pepper", "Pepper", 35]]
	static SnailHealth := 30000000
	static Winter := [["Stockings", "Stockings"], ["Wreath", "Honey Wreath"], ["Feast", "Feast"], ["Gingerbread", "Gingerbread"], ["SnowMachine", "Snow Machine"], ["Candles", "Candles"]
		, ["Samovar", "Samovar"], ["LidArt", "Lid Art"], ["GummyBeacon", "Gummy Beacon"], ["WinterMemoryMatch", "Winter Memory Match"], ["RBPDelevel", "Robo Party De-level"]]
	__New(window, left, top, icon := (*) => 0, beesmas := (*) => 0, sprouts := (*) => 0) {
		this.window := window, this.beesmasOn := false, this.side := 1
		this.collect := Form(window, left, top + 34), this.kill := Form(window, left, top + 34), this.tabs := []
		for at, name in ["Collect", "Kill"] {
			window.ui.S := (scale := window.ui.S, 1), before := [window.ui.OX, window.ui.OY, window.ui.Y0], window.ui.OX := left, window.ui.OY := top, window.ui.Y0 := 0
			tab := window.Add("Button", "x" (at - 1) * 425 " y0 w425 h28 v" name "SubTab", name), tab.UiLook := "segment"
			window.ui.S := scale, window.ui.OX := before[1], window.ui.OY := before[2], window.ui.Y0 := before[3]
			tab.OnEvent("Click", ((side, *) => this.Turn(side)).Bind(at)), this.tabs.Push(tab)
		}
		part := window.ui.part
		window.ui.part := "Collect", this.BuildCollect(icon, beesmas, sprouts)
		window.ui.part := "Kill", this.BuildKill()
		window.ui.part := part
		this.Turn(1)
	}
	Turn(side) {
		this.side := side
		this.tabs[1].Enabled := side = 2, this.tabs[2].Enabled := side = 1
		Form.Swap(this.window, [this.collect, this.kill], (side = 1) ? this.collect : this.kill)
	}
	BuildCollect(icon, beesmas, sprouts) {
		page := this.collect
		page.Card("Machines", 0, 0, 276, 186)
		page.Check("ClockCheck", "Wealth Clock (tickets)", 12, 34, 230)
		page.Check("MondoBuffCheck", "Mondo", 12, 62, 84)
		page.Turn("MondoAction", ["Buff", "Kill"], 150, 64, 114)
		page.Only(() => Form.Value("MondoAction") = "Buff", () => (page.Label("stay for", 36, 92, 60), page.Digits("MondoSecs", 3, 150, 90, 44), page.Label("seconds", 200, 92, 64)))
		page.Only(() => Form.Value("MondoAction") = "Kill", () => (page.Label("loot to the", 36, 92, 84), page.Turn("MondoLootDirection", ["Left", "Right", "Random", "Ignore"], 150, 92, 114)))
		page.Check("AntPassCheck", "Ant", 12, 120, 60)
		page.Turn("AntPassAction", ["Pass", "Challenge"], 134, 122, 130)
		page.Check("AntPassBuyCheck", "use tickets", 134, 150, 132, (on) => on ? this.AboutTickets() : 0)
		page.Check("HoneystormCheck", "Honeystorm", 12, 150, 116)
		page.Card("Dispensers", 286, 0, 276, 186)
		for at, one in [["HoneyDis", "Honey"], ["TreatDis", "Treat"], ["BlueberryDis", "Blueberry"], ["StrawberryDis", "Strawberry"], ["CoconutDis", "Coconut"], ["RoyalJellyDis", "Royal Jelly"], ["GlueDis", "Glue"], ["RoboPass", "Robo Pass"]]
			page.Check(one[1] "Check", one[2], (at < 6) ? 12 : 144, 34 + Mod(at - 1, 5) * 29, 120)
		page.Check("SproutCheck", "Sprouts", 144, 121, 120), page.Always(page.Button("SproutsOpen", "Types", 144, 148, 110, 26, () => sprouts(), , "primary"))
		page.Card("Blender", 572, 0, 278, 186)
		this.blender := ItemSlots(page, "Blender", 3, 278, CollectPage.BlenderItems, icon, (slot) => Form.Keep("BlenderTime" slot, 0))
		page.Card("Memory Match", 0, 196, 276, 176)
		for at, name in ["Normal", "Mega", "Night", "Extreme"]
			page.Check(name "MemoryMatchCheck", name, Mod(at, 2) ? 12 : 144, 34 + (at - 1) // 2 * 30, 120, (name = "Night") ? (on) => on ? this.AboutNight() : 0 : 0)
		page.Button("MemoryMatchOptions", "Choose the prizes", 12, 128, 252, 30, () => MemoryOptions.Open(this.window))
		this.card := page.Card("Beesmas (not now)", 286, 196, 564, 176)
		usable := () => this.beesmasOn
		for at, one in CollectPage.Winter
			page.Check(one[1] "Check", one[2], 12 + (at - 1) // 4 * 170, 34 + Mod(at - 1, 4) * 28, (at > 8) ? 204 : 164, , usable)
		page.Check("BeesmasGatherInterruptCheck", "Stop gathering for these", 12, 148, 220, , usable)
		page.Button("BeesmasSwitch", "It is Beesmas now", 380, 142, 172, 28, () => beesmas(), () => !this.beesmasOn)
	}
	SetBeesmas(on) {
		this.beesmasOn := !!on
		this.card.Text := on ? "Beesmas (now)" : "Beesmas (not now)"
		this.collect.Refresh()
	}
	AboutTickets() => MsgBox("The macro then buys an Ant Pass with tickets, but only when all of this is true:`n`n- you have no Ant Pass left`n- the free one isn't ready yet`n- a quest asks you to defeat ants", "Ant Pass", "Owner" this.window.Hwnd)
	AboutNight() => MsgBox("The way to the Night Memory Match has nothing on it to check the position by, so lag and haste make it miss more easily. It goes best at a normal speed without haste. Switch it off when it keeps failing.", "Night Memory Match", 0x1030 " T120 Owner" this.window.Hwnd)
	BuildKill() {
		page := this.kill
		page.Card("Bug Run", 0, 0, 276, 372)
		page.Button("BugRunAll", "All on", 12, 34, 120, 26, () => this.AllBugs(1)), page.Button("BugRunNone", "All off", 144, 34, 120, 26, () => this.AllBugs(0))
		page.Label("Respawn time minus", 12, 74, 170)
		page.Digits("MonsterRespawnTime", 2, 196, 72, 30, , , 40), page.Label("%", 230, 74, 14)
		page.Help("MonsterRespawnTimeHelp", "Monsters come back faster", "Add up everything that lowers the respawn time of monsters:`n`n- a gifted Vicious Bee: 15`n- a Stick Bug Amulet: up to 10`n- each Icicles beequip: 1 to 5`n`nWith a gifted Vicious Bee, an amulet of 8% and two Icicles of 2% you fill in 27.", 246, 72)
		page.Check("BugrunInterruptCheck", "Stop gathering for them", 12, 104, 220)
		page.Head("Defeat", 12, 140, 60), page.Head("Pick up loot", 160, 140, 100)
		at := 0
		for bug, name in CollectPage.Bugs {
			page.Check("Bugrun" bug "Check", name, 12, 166 + at * 32, 140)
			page.Check("Bugrun" bug "Loot", "", 200, 166 + at++ * 32, 24)
		}
		page.Card("Vicious Bee", 286, 0, 564, 126)
		page.Check("StingerCheck", "Look for the Vicious Bee at night", 12, 34, 260)
		hunting := () => Form.Value("StingerCheck")
		page.Check("StingerDailyBonusCheck", "Only for the daily bonus", 300, 34, 220, , hunting)
		for at, one in CollectPage.StingerFields
			page.Check("Stinger" one[1] "Check", one[2], 12 + (at - 1) // 2 * 184, 64 + Mod(at - 1, 2) * 28, 170, this.AskBees.Bind(this, one), hunting)
		page.Card("Bosses", 286, 136, 564, 236)
		page.Help("BossConfigHelp", "Bosses", "Wait for Baby Love: waits a while for that token first, for more luck with the loot. For the King Beetle and the Tunnel Bear.`n`nKeep old: answers the question about the new amulet with your old one, so that a good one isn't lost. Do nothing: leaves the question open for you to answer. With neither ticked, the macro also leaves it open; it never takes the new amulet by itself.`n`nHealth: what the boss still has, as a number without points. It is counted down from there.`n`nMinutes: how long to attack each time. Kill goes on until the boss or you are defeated.`n`nCoconut Crab: the AI dodges the red spots and the claws and picks up tokens. It learned in a simulated fight; your bees should be level 12 or higher, because lower ones often miss.", 536, 32)
		page.Check("KingBeetleCheck", "King Beetle", 12, 34, 120), page.Check("KingBeetleBabyCheck", "Wait for Baby Love", 150, 34, 160), page.Either("KingBeetleAmuletMode", [["Keep old", 1, 330, 90], ["Do nothing", 0, 430, 110]], 2, 34)
		page.Check("TunnelBearCheck", "Tunnel Bear", 12, 64, 120), page.Check("TunnelBearBabyCheck", "Wait for Baby Love", 150, 64, 160)
		page.Head("Health", 236, 100, 90), page.Head("Left", 334, 100, 60), page.Head("Minutes", 430, 100, 70)
		page.Check("StumpSnailCheck", "Stump Snail", 12, 126, 120)
		page.Either("ShellAmuletMode", [["Keep old", 1, 12, 90], ["Do nothing", 0, 112, 110]], 2, 154)
		page.Check("CoconutCrabCheck", "Coconut Crab (AI)", 12, 190, 180)
		most := () => CollectPage.SnailHealth, box := page.Number("SnailHealthEdit", 8, 236, 124, 90, this.Health.Bind(this, "Snail", most), most)
		page.rules.Push({ctrl: box, when: 0})
		left := page.Label("", 334, 126, 60, "Center vSnailHealthText")
		page.views["InputSnailHealth"] := this.ShowHealth.Bind(this, box, left, most)
		this.ShowHealth(box, left, most, Form.Value("InputSnailHealth"))
		page.Scale("SnailTime", [5, 10, 15, "Kill"], 430, 126, 70)
	}
	AllBugs(on) {
		for bug in CollectPage.Bugs
			this.kill.Set("Bugrun" bug "Check", on), this.kill.Set("Bugrun" bug "Loot", on)
		this.kill.Set("BugrunInterruptCheck", on)
	}
	AskBees(field, on) {
		if (on && Form.Value("HiveBees") < field[3] && MsgBox(field[2] " asks for " field[3] " bees, and you have " Form.Value("HiveBees") " according to the Settings page.`n`nSwitch it on all the same?", "Not enough bees", 0x1034 " Owner" this.window.Hwnd) != "Yes")
			this.kill.Set("Stinger" field[1] "Check", 0)
	}
	Health(boss, most, value) {
		Form.Keep("Input" boss "Health", part := Round(Min(100, value / most() * 100), 2))
		this.Colour(this.window[boss "HealthText"], part)
	}
	ShowHealth(box, left, most, part) => (box.Value := Round(most() * part / 100), this.Colour(left, part))
	Colour(text, part) => (text.SetFont("c" ((part > 66) ? "2E7D32" : (part > 33) ? "B26A00" : "C62828")), text.Text := Round(part, 1) "%")
}
class MemoryOptions extends SideWindow {
	static game := "Mega"
	static Open(owner) {
		page := this.Make(owner, "Memory Match prizes")
		for at, game in MemoryWishes.games
			page.Button("MemoryTab" game, game, (at - 1) * 82, 0, 78, 28, this.Turn.Bind(this, game), ((name) => this.game != name).Bind(game))
		page.Label("Tick the prizes you want and drag them into order. When it can't take them all, the macro takes the highest ones.", 0, 38, 406, "h42 cMuted")
		this.list := UiOrder(page.Put("Text", 0, 84, 406, UiOrder.Row * 11, "vMemoryList"), (key, after) => this.Keep("Order", MemoryWishes.Moved(this.game, this.Get, key, after))
			, (key, on) => this.Keep("Off", MemoryWishes.Ticked(this.game, this.Get, key, on)))
		y := 92 + UiOrder.Row * 11
		page.Button("MemoryAsItCame", "As it came", 0, y, 130, 28, () => (this.Keep("Order", ""), this.Keep("Off", "")))
		page.Button("MemoryAll", "Tick all", 138, y, 130, 28, () => this.Keep("Off", "")), page.Button("MemoryNone", "Tick none", 276, y, 130, 28, () => this.Keep("Off", MemoryWishes.Text(MemoryWishes.Order(this.game, this.Get)*)))
		page.Check("MemoryMatchInterruptCheck", "Stop gathering when a match is ready", 0, y + 38, 406)
		this.Turn(this.game), this.Fit(426, UiGui.Cap + y + 76)
	}
	static Get := (name) => Form.Value(name)
	static Keep(what, text) => (Form.Keep("Memory" what this.game, text), this.Show())
	static Turn(game) {
		this.game := game
		this.page.Refresh(), this.list.goal := this.list.top := 0.0, this.Show()
	}
	static Show() {
		rows := [], off := MemoryWishes.Off(this.game, this.Get)
		for key in MemoryWishes.Order(this.game, this.Get)
			rows.Push({key: key, text: MemoryWishes.Name(key), note: (key = "Other" || GamePictures.HasPrize(key)) ? "" : "not recognised yet", on: !off.Has(key), tick: !off.Has(key)})
		this.list.Set(rows)
	}
}
class SproutsPage {
	__New(window, left, top, do) {
		page := this.form := Form(window, left, top)
		page.Card("Sprout types", 0, 0, 530, 372), page.Always(page.Button("SproutsBack", "Back to Collect", 364, 3, 160, 23, () => do.Back(), , "primary"))
		this.list := UiOrder(page.Put("Text", 10, 38, 510, 324, "vSproutList"), (key, after) => this.Keep("SproutOrder", Sprouts.Moved("", 0, key, after)), (key, on) => this.Keep("SproutOff", Sprouts.Ticked("", 0, key, on)))
		this.list.Shut := (*) => Form.Locked
		page.Card("Order", 540, 0, 310, 172)
		page.Label("Tick the sprouts to collect and drag them into order. When there is more than one, the macro goes to the highest first.", 12, 34, 286, "h84 cMuted")
		page.Button("SproutOrderReset", "Reset order", 12, 126, 138, 30, () => this.Keep("SproutOrder", ""))
		page.Card("Where they come from", 540, 182, 310, 190)
		page.Label("The macro uses the sprout summoner near the Red HQ when it is ready, every 16 hours. The game allows that with all eight legendary bee types.", 12, 34, 286, "h84 cMuted")
		page.Check("SproutWildCheck", "Also other sprouts on the map", 12, 122, 286)
		page.Label("The game announces them in its chat. Then the macro leaves its field.", 12, 146, 286, "h40 cMuted")
		page.Refresh()
	}
	Keep(name, value) => (Form.Keep(name, value), this.Show())
	Show() => this.list.Set(Sprouts.Rows())
}
