#Include "%A_LineFile%\..\Form.ahk"
class QuestsPage {
	__New(window, left, top, beesmasList := (*) => 0, priority := (*) => 0) {
		this.window := window
		page := this.form := Form(window, left, top)
		petals := (on) => on ? this.AboutPetals() : 0
		this.Giver("Polar", "Polar Bear", 0, 0, 158, true, petals)
		this.Giver("Honey", "Honey Bee", 0, 168, 68)
		this.Giver("Black", "Black Bear", 287, 0, 186, false, (on) => on ? this.AboutBlack() : 0)
		this.Giver("Brown", "Brown Bear", 287, 196, 176)
		this.Giver("Bucko", "Bucko Bee", 574, 0, 186, true, (on) => on ? (this.NeedPasses("Bucko"), petals(on)) : 0)
		this.Giver("Riley", "Riley Bee", 574, 196, 176, true, (on) => on ? (this.NeedPasses("Riley"), petals(on)) : 0)
		page.Card("", 0, 246, 276, 126), page.Button("DoAllQuests", "Do all quests", 6, 3, 116, 23, () => this.All()), page.Always(page.Button("PriorityOpen", "Quest priority", 124, 3, 146, 23, () => priority(), , "primary"))
		page.Label("Gather at most", 10, 26, 112), page.Count("QuestGatherMins", 1, 999, 122, 26, 58), page.Label("minutes", 184, 26, 70)
		page.Label("Go home by", 10, 47, 92), page.Turn("QuestGatherReturnBy", ["Walk", "Reset", "Auto"], 112, 47, 110)
		page.Check("QuestBoostCheck", "Use the Boost page too", 10, 66, 220)
		page.Check("HandInQuestCheck", "Hand in all but Honey Bee's", 10, 84, 262)
		page.Check("BeesmasQuestCheck", "Beesmas quests", 10, 103, 150), page.Always(page.Button("BeesmasQuestList", "List", 200, 101, 64, 24, () => beesmasList()))
		page.Refresh()
	}
	Giver(name, title, x, y, h, stops := false, also := 0) {
		page := this.form
		page.Card(title, x, y, 276, h)
		page.Check(name "QuestCheck", "Do these quests", 10, 30, 160, also)
		if stops
			page.Check(name "QuestGatherInterruptCheck", "Stop gathering for them", 10, 52, 220)
		top := stops ? 76 : 54
		shown := page.Put("Text", 10, top, 258, h - top - 6, "v" name "QuestProgress")
		page.Bind(name "QuestProgress", shown, (value) => shown.Text := StrReplace(value, "|", "`n"))
	}
	All() { ; ticks every quest, those switched off one by one in the priority too
		for name in ["Polar", "Honey", "Black", "Brown", "Bucko", "Riley", "Beesmas", "Log"]
			Form.SetAnywhere(name "QuestCheck", 1)
		Form.SetAnywhere("QuestOff", "")
		if (passes := !Form.Value("AntPassCheck"))
			Form.SetAnywhere("AntPassCheck", 1), Form.SetAnywhere("AntPassAction", "Pass")
		MsgBox("Every quest is ticked now: all six on this page, the Beesmas quests and the other quests of the quest log.`n`nHoney Bee's quest is handed in too. So is Gummy Bear's, which costs a gumdrop each time. Untick them here or under Quest priority if you don't want that. Some quests use up items, such as gumdrops in the Blender or gifts to the Wind Shrine." (passes ? "`n`nAnt Passes are now collected too, for the Picnic quests." : ""), "All quests", 0x40000 " Owner" this.window.Hwnd)
	}
	NeedPasses(name) {
		if Form.Value("AntPassCheck")
			return
		Form.SetAnywhere("AntPassCheck", 1), Form.SetAnywhere("AntPassAction", "Pass")
		MsgBox("Ant Passes are now collected too, as you can see on the Collect page. " name " Bee's Picnic quest needs them.", name " Bee", 0x40000 " Owner" this.window.Hwnd)
	}
	AboutBlack() => MsgBox("This works for the quests that Black Bear gives again and again. Finish the quests of the main story first: the macro does those when `"Other quests of the quest log`" is ticked too, under Quest priority.", "Black Bear", 0x40000 " Owner" this.window.Hwnd)
	AboutPetals() => MsgBox("Quests for petals take long, most of all when you have done many quests for this bee already. The macro gathers in the field of the quest, or in a field with many of those petals.", "Petals", 0x40000 " Owner" this.window.Hwnd)
}
class PriorityPage {
	__New(window, left, top, do) {
		page := this.form := Form(window, left, top), shown := (*) => do.Changed()
		page.Card("Quest priority", 0, 0, 530, 372), page.Always(page.Button("PriorityBack", "Back to Quests", 364, 3, 160, 23, () => do.Back(), , "primary"))
		this.list := UiOrder(page.Put("Text", 10, 38, 510, 324, "vQuestList"), (key, after) => do.Moved(key, after), (key, on) => do.Ticked(key, on)), this.list.Shut := (*) => Form.Locked
		page.Card("Order", 540, 0, 310, 212)
		page.Check("QuestPriorityCheck", "Use the quest priority", 12, 36, 280, shown), page.Check("LogQuestCheck", "Other quests of the quest log", 12, 62, 280, shown)
		page.Label("Tick the quests to do and drag them into order. The macro does the highest one that it can work on.", 12, 92, 286, "h62 cMuted")
		page.Button("QuestOrderReset", "Reset order", 12, 166, 138, 30, () => do.Reset()), page.Always(page.Button("QuestStepsShow", "Objectives", 160, 166, 138, 30, () => do.Steps()))
		page.Card("Pinned quests", 540, 222, 310, 150)
		page.Check("QuestPinCheck", "Pin the quests in the game", 12, 36, 280)
		page.Label("Pins the first two quests of the list and unpins all others. Without the priority the pins are left alone.", 12, 66, 286, "h76 cMuted")
		page.Refresh()
	}
}
