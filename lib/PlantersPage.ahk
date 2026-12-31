#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\GameFacts.ahk"
class PlantersPage {
	static Nectars := ["Comforting", "Refreshing", "Satisfying", "Motivating", "Invigorating"]
	static Planters := ["Plastic", "Candy", "Blue Clay", "Red Clay", "Tacky", "Pesticide", "Heat Treated", "Hydroponic", "Petal", "Planter of Plenty", "Paper", "Ticket"]
	static Waits := ["30 mins", "1 hour", "2 hours", "3 hours", "4 hours", "5 hours", "6 hours"]
	static Presets := Map("Blue", [["Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating"], "Dandelion, Pine Tree, Spider, Rose, Sunflower, Pineapple, Blue Flower, Strawberry, Clover, Cactus, Pepper"]
		, "Red", [["Invigorating", "Refreshing", "Motivating", "Satisfying", "Comforting"], "Cactus, Pepper, Blue Flower, Strawberry, Spider, Rose, Sunflower, Pineapple, Pumpkin, Dandelion, Bamboo, Pine Tree"]
		, "White", [["Satisfying", "Motivating", "Refreshing", "Comforting", "Invigorating"], "Sunflower, Pineapple, Spider, Rose, Blue Flower, Strawberry, Dandelion, Bamboo, Pine Tree, Clover, Cactus, Pepper"])
	static PresetPercents := [70, 80, 80, 80, 40]
	__New(window, left, top, timers := (*) => 0, stopped := (*) => 0) {
		this.window := window, this.stopped := stopped, this.sheet := 1, this.tabs := []
		part := window.ui.part
		window.ui.part := "top", page := this.top := Form(window, left, top)
		for at, name in ["Off", "By hand", "Automatic"] {
			tab := page.Put("Button", (at - 1) * 150, 0, 150, 28, "vPlanterMode" at - 1, name), tab.UiLook := "segment"
			tab.OnEvent("Click", ((mode, *) => this.Mode(mode)).Bind(at - 1)), this.tabs.Push(tab)
			page.rules.Push({ctrl: tab, when: ((mode) => () => Form.Value("PlanterMode") != mode)(at - 1)})
		}
		page.views["PlanterMode"] := (mode) => this.Turn(mode)
		page.Always(page.Button("TimersButton", "Times (" Form.Value("TimersHotkey") ")", 710, 0, 140, 28, () => timers(), () => Form.Value("PlanterMode")))
		window.ui.part := "none", this.none := Form(window, left, top + 36), this.none.Card("Planters", 0, 0, 850, 76), this.none.Label("The macro leaves planters alone.", 12, 38, 400)
		window.ui.part := "manual", this.BuildManual(left, top + 36)
		window.ui.part := "plus", this.BuildAuto(left, top + 36)
		window.ui.part := part
		this.Turn(Form.Value("PlanterMode"))
	}
	Mode(mode) {
		if (mode = 2 && !Form.Value("MaxAllowedPlanters"))
			this.auto.Set("MaxAllowedPlanters", 3)
		Form.Keep("PlanterMode", mode), this.Turn(mode)
		if !mode
			this.stopped.Call()
	}
	Turn(mode) => (Form.Swap(this.window, [this.none, this.manual, this.auto], [this.none, this.manual, this.auto][mode + 1]), this.top.Refresh())
	BuildAuto(left, top) {
		page := this.auto := Form(window := this.window, left, top), own := (*) => this.auto.Set("nPreset", "Custom")
		page.Card("Nectar", 0, 0, 250, 214)
		page.Label("Preset", 12, 34, 56), page.Turn("nPreset", ["Custom", "Blue", "Red", "White"], 76, 34, 110, (name) => this.UsePreset(name))
		page.Head("at least %", 158, 58, 88)
		page.Rank(names := ["n1priority", "n2priority", "n3priority", "n4priority", "n5priority"], PlantersPage.Nectars, (place) => [12, 80 + (place - 1) * 26, 146], own)
		for place, name in names
			page.Scale("n" place "minPercent", [10, 20, 30, 40, 50, 60, 70, 80, 90], 180, 80 + (place - 1) * 26, 56, own, (place = 1) ? 0 : ((before) => () => Form.Value(before) != "None")(names[place - 1]))
		page.Card("Harvest", 0, 224, 250, 132)
		page.Check("HarvestFullGrown", "Full-grown", 12, 32, 104, (on) => on ? this.auto.Set("AutomaticHarvestInterval", 0) : 0)
		page.Check("AutomaticHarvestInterval", "As needed", 118, 32, 100, (on) => on ? this.auto.Set("HarvestFullGrown", 0) : 0)
		page.Help("NectarAutoHelp", "As needed", "Keeps as many nectars going as it can:`n`n- The next planter is for the nectar that runs out first. When several have run out, the order above decides.`n- One planter for each nectar at a time, in the allowed field where it gives the most nectar an hour.`n- Planters are collected after about 2 hours. That costs nothing: a planter gives what it has grown until then.`n- 'At least %' is not used.`n`nA nectar runs down all the time, and a planter gives back about as many hours as it grew. Three planters for five nectars is just enough, so allow the best fields. Every nectar needs an allowed field and a place in the order.", 222, 32)
		page.Only(() => !Form.Value("HarvestFullGrown") && !Form.Value("AutomaticHarvestInterval"), () => (page.Label("every", 12, 58, 42), page.Digits("HarvestInterval", 2, 58, 56, 36, , , , 1), page.Label("hours", 100, 58, 60)))
		page.Check("GotoPlanterField", "Gather only at planters", 12, 82, 230, page.Ask("GotoPlanterField", "Gather only at planters", "The macro then forgets the fields of the Gather page and gathers in fields with a planter. That gives nectar much faster, but less pollen and honey.`n`nIs that what you want?"))
		page.Check("GatherFieldSipping", "Plant where I gather", 12, 106, 230, page.Ask("GatherFieldSipping", "Plant where I gather", "When you need the nectar of the field you gather in, a planter is always put there, also when that field isn't allowed here. Your bees then sip from it, which gives much more nectar.`n`nSwitch it on?"))
		page.Card("Planters to use", 260, 0, 190, 356)
		for at, name in PlantersPage.Planters
			page.Check((name = "Planter of Plenty") ? "PlanterOfPlentyCheck" : StrReplace(name, " ") "PlanterCheck", name, 12, 32 + (at - 1) * 24, 170)
		page.Label("At most at once", 12, 326, 118), page.Count("MaxAllowedPlanters", 0, 3, 130, 326, 50, (most) => most ? 0 : this.Mode(1))
		page.Card("Fields to use", 460, 0, 390, 356)
		for column, nectars in [["Comforting", "Satisfying", "Refreshing"], ["Motivating", "Invigorating"]] {
			y := 34, x := (column - 1) * 190 + 12
			for nectar in nectars {
				page.Label(nectar, x, y, 160, "cMuted"), y += 22
				for field, gives in FieldNectar()
					if (gives = nectar)
						page.Check(StrReplace(field, " ") "FieldCheck", field, x, y, 170), y += 24
				y += 6
			}
		}
		page.Check("GatherPlanterLoot", "Pick up the loot", 202, 298, 176)
		page.Check("ConvertFullBagHarvest", "Empty a full bag first", 202, 324, 180)
	}
	UsePreset(name) {
		if !PlantersPage.Presets.Has(name)
			return
		preset := PlantersPage.Presets[name]
		for place, nectar in preset[1]
			this.auto.Set("n" place "priority", nectar), this.auto.Set("n" place "minPercent", PlantersPage.PresetPercents[place])
		for field in FieldNectar()
			this.auto.Set(StrReplace(field, " ") "FieldCheck", !!InStr(", " preset[2] ", ", ", " field ", "))
	}
	BuildManual(left, top) {
		page := this.manual := Form(this.window, left, top), fields := [""], planters := [""]
		for field in Settings.standard
			fields.Push(field)
		planters.Push(PlantersPage.Planters*)
		page.Card("Slots", 0, 0, 620, 356)
		page.Always(page.Button("MPageLeft", "<", 8, 30, 22, 22, () => this.Sheet_(-1), () => this.sheet > 1)), page.Always(page.Button("MPageRight", ">", 44, 30, 22, 22, () => this.Sheet_(1), () => this.sheet < 3))
		Loop 3
			page.Only(Seen.Bind(at := A_Index), () => (Loop3((column) => page.Head("Cycle " (at - 1) * 3 + column, 76 + (column - 1) * 181, 32, 172))))
		Loop 3 {
			slot := A_Index, y := 56 + (slot - 1) * 100, now := "PlanterManualCycle" slot
			page.Label("Slot " slot, 10, y + 2, 60), page.Label("now at", 10, y + 28, 60, "cMuted")
			shown := page.Label("", 26, y + 52, 26, "Center v" now), page.Bind(now, shown, ((shown, value) => shown.Text := value).Bind(shown))
			page.Button(now "Left", "<", 4, y + 50, 22, 24, this.Move.Bind(this, slot, -1), ((name) => () => Form.Value(name) > 1)(now))
			page.Button(now "Right", ">", 52, y + 50, 22, 24, this.Move.Bind(this, slot, 1), ((slot) => () => Form.Value("PlanterManualCycle" slot) < this.Cycles(slot))(slot))
			Loop 9
				page.Only(Seen.Bind((A_Index + 2) // 3), this.Cycle.Bind(this, slot, A_Index, 76 + Mod(A_Index - 1, 3) * 181, y, planters, fields))
		}
		Seen(sheet) => this.sheet = sheet
		Loop3(make) {
			Loop 3
				make(A_Index)
		}
		page.Card("Harvest", 630, 0, 220, 118)
		page.Label("Timed: after", 12, 34, 90), page.Turn("MHarvestInterval", PlantersPage.Waits, 100, 34, 114)
		page.Check("MGatherPlanterLoot", "Pick up the loot", 12, 62, 190)
		page.Check("MConvertFullBagHarvest", "Empty a full bag first", 12, 88, 190)
		page.Card("Do not harvest", 630, 128, 220, 108)
		page.Check("MPuffModeA", "Leave them standing", 12, 34, 176, page.Ask("MPuffModeA", "Do not harvest", "The macro then leaves full-grown planters standing until you harvest them yourself or tell it to. That is meant for smoking planters and puffshrooms.`n`nThe ? explains how it works. Switch it on?"))
		page.Help("MPuffModeHelp", "Do not harvest", "For growing smoking planters. The planters of the slots you tick are not harvested, so that you can look first whether they smoke.`n`nFor a message and a picture when one is full-grown, switch on the messages about planters in the Discord settings on the Status page.`n`nThen either harvest it yourself, clear it in the window with the times and step to the next cycle here, or leave it.`n`nIn Discord: ?planter shows how they are, ?planter smoking 1 marks the first as smoking, ?planter harvest 1 lets it be harvested.`n`nWhen you switch this off, or choose Automatic, planters that were kept are harvested.", 192, 34)
		page.Card("Gather only at planters", 630, 246, 220, 110)
		page.Check("MPlanterGatherA", "Gather there", 12, 34, 176, page.Ask("MPlanterGatherA", "Gather only at planters", "The macro then forgets the fields of the Gather page and gathers in the fields of the slots you tick. Planters can grow faster that way, but you get less pollen and honey.`n`nIs that what you want?"))
		page.Help("MPlanterGatherHelp", "Gather only at planters", "Gathers where the planters of the ticked slots stand, in turn when there are more. With no planter to go to, the fields of the Gather page are used.", 192, 34)
		for kind, y in Map("MPuffMode", 128, "MPlanterGather", 246) {
			page.y := y
			Loop 3
				page.Check(kind A_Index, "slot " A_Index, 12 + (A_Index - 1) * 68, 68, 68, , ((all) => () => Form.Value(all))(kind "A"))
		}
	}
	Cycle(slot, cycle, x, y, planters, fields) {
		page := this.manual, name := "MSlot" slot "Cycle" cycle, tidy := (*) => this.Tidy()
		page.Pick(name "Planter", planters, x, y - 2, 172, tidy, () => this.Allowed(slot, cycle))
		page.Pick(name "Field", fields, x, y + 26, 172, tidy, () => Form.Value(name "Planter") != "")
		page.Check(name "Glitter", "Glitter", x, y + 58, 76, , () => Form.Value(name "Field") != "")
		page.Turn(name "AutoFull", ["Timed", "Full"], x + 76, y + 58, 96, , () => Form.Value(name "Field") != "")
	}
	Allowed(slot, cycle) => (slot = 1 && cycle = 1) || Form.Value((cycle > 1) ? "MSlot" slot "Cycle" cycle - 1 "Field" : "MSlot" slot - 1 "Cycle1Field") != ""
	Tidy() {
		Loop 27 {
			slot := (A_Index + 8) // 9, cycle := Mod(A_Index - 1, 9) + 1, name := "MSlot" slot "Cycle" cycle
			if !this.Allowed(slot, cycle)
				Clear(name "Planter", "")
			if (Form.Value(name "Planter") = "")
				Clear(name "Field", "")
			if (Form.Value(name "Field") = "")
				Clear(name "Glitter", 0), Clear(name "AutoFull", "Timed")
		}
		Loop 3
			this.Move(A_Index, 0)
		Clear(name, empty) => (Form.Value(name) != empty) ? this.manual.Set(name, empty) : 0
	}
	Cycles(slot) {
		Loop 9
			if (Form.Value("MSlot" slot "Cycle" A_Index "Field") = "")
				return Max(A_Index - 1, 1)
		return 9
	}
	Move(slot, by) {
		name := "PlanterManualCycle" slot, next := Min(Max(Form.Value(name) + by, 1), this.Cycles(slot))
		if (next != Form.Value(name))
			this.manual.Set(name, next)
		this.manual.Refresh()
	}
	Sheet_(by) => (this.sheet += by, Form.Swap(this.window, [], this.manual))
}
