#Include "%A_LineFile%\..\Form.ahk"
class QuestsPage {
	__New(window, left, top, beesmasList := (*) => 0) {
		this.window := window
		page := this.form := Form(window, left, top)
		petals := (on) => on ? this.AboutPetals() : 0
		this.Giver("Polar", "Polar Bear", 0, 0, 158, true, petals)
		this.Giver("Honey", "Honey Bee", 0, 168, 68)
		this.Giver("Black", "Black Bear", 287, 0, 186, false, (on) => on ? this.AboutBlack() : 0)
		this.Giver("Brown", "Brown Bear", 287, 196, 176)
		this.Giver("Bucko", "Bucko Bee", 574, 0, 186, true, (on) => on ? (this.NeedPasses("Bucko"), petals(on)) : 0)
		this.Giver("Riley", "Riley Bee", 574, 196, 176, true, (on) => on ? (this.NeedPasses("Riley"), petals(on)) : 0)
		page.Card("For every quest", 0, 246, 276, 126)
		page.Label("Gather at most", 10, 26, 112), page.Count("QuestGatherMins", 1, 999, 122, 26, 58), page.Label("minutes", 184, 26, 70)
		page.Label("Go home by", 10, 47, 92), page.Turn("QuestGatherReturnBy", ["Walk", "Reset", "Auto"], 112, 47, 110)
		page.Check("QuestBoostCheck", "Use the Boost page too", 10, 66, 220)
		page.Check("HandInQuestCheck", "Hand in all but Honey Bee's", 10, 84, 262)
		page.Check("BeesmasQuestCheck", "Beesmas quests", 10, 103, 150), page.Button("BeesmasQuestList", "List", 200, 101, 64, 24, () => beesmasList())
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
	NeedPasses(name) {
		if Form.Value("AntPassCheck")
			return
		Form.SetAnywhere("AntPassCheck", 1), Form.SetAnywhere("AntPassAction", "Pass")
		MsgBox("Ant Passes are now collected too, as you can see on the Collect page. " name " Bee's Picnic quest needs them.", name " Bee", 0x40000 " Owner" this.window.Hwnd)
	}
	AboutBlack() => MsgBox("This works for the quests that Black Bear gives again and again. Finish the quests of the main story first.", "Black Bear", 0x40000 " Owner" this.window.Hwnd)
	AboutPetals() => MsgBox("Quests for petals take long, most of all when you have done many quests for this bee already. The macro gathers in the field of the quest, or in a field with many of those petals.", "Petals", 0x40000 " Owner" this.window.Hwnd)
}
