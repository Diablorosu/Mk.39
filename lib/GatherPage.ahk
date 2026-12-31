#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\JsonText.ahk"
class GatherPage {
	static Sizes := ["XS", "S", "M", "L", "XL"], Homes := ["Walk", "Reset", "Auto"], Cameras := ["None", "Left", "Right"]
	static Starts := ["Center", "Upper Left", "Upper", "Upper Right", "Right", "Lower Right", "Lower", "Lower Left", "Left"]
	static Parts := [["Pattern", "pattern", 0], ["PatternSize", "size", this.Sizes], ["PatternReps", "width", [1, 9]], ["PatternShift", "shiftlock", [0, 1]]
		, ["PatternInvertFB", "invertFB", [0, 1]], ["PatternInvertLR", "invertLR", [0, 1]], ["UntilMins", "gathertime", [0, 9999]], ["UntilPack", "percent", [5, 100]]
		, ["ReturnType", "convert", this.Homes], ["SprinklerLoc", "sprinkler", this.Starts], ["SprinklerDist", "distance", [1, 10]]
		, ["RotateDirection", "camera", this.Cameras], ["RotateTimes", "turns", [1, 4]], ["DriftCheck", "drift", [0, 1]]]
	static Unused := Map("pattern", "Lines", "size", "M", "width", 3, "shiftlock", 0, "invertFB", 0, "invertLR", 0, "gathertime", 15, "percent", 95
		, "convert", "Walk", "sprinkler", "Center", "distance", 10, "camera", "None", "turns", 1, "drift", 1)
	__New(window, left, top, patterns, current := (*) => 0, rainbow := (*) => 0) {
		this.window := window, this.patterns := patterns, this.current := current, this.rainbow := rainbow
		this.fields := [], this.best := []
		for name in Settings.standard
			this.fields.Push(name)
		this.form := Form(window, left, top)
		Loop 3
			this.Field(A_Index)
		this.form.views["AdvancedGather"] := (*) => 0, this.form.Refresh()
	}
	Field(slot) {
		page := this.form, key := (part) => "Field" part slot
		used := () => Form.Value("FieldName" slot) != "None"
		page.Card("Field " slot, 0, (slot - 1) * 128, 850, 122)
		choices := this.fields.Clone()
		if (slot > 1)
			choices.InsertAt(1, "None")
		page.Head("Field", 14, 28, 150)
		page.Pick(key("Name"), choices, 14, 46, 150, (name) => this.FieldChosen(slot), () => slot < 3 || Form.Value("FieldName2") != "None")
		page.Only(() => !Form.Value("AdvancedGather"), () => this.best.Push([page.Label("", 186, 40, 650), page.Label("", 186, 62, 650, "cMuted"), page.Label("", 186, 84, 650, "cMuted")]))
		page.Only(() => Form.Value("AdvancedGather"), () => this.Own(slot, page, key, used))
		show := page.views[key("Name")], page.views[key("Name")] := (name) => (show(name), this.ShowBest(slot)), this.ShowBest(slot)
	}
	ShowBest(slot) {
		name := Form.Value("FieldName" slot), lines := ["", "", ""]
		if (name != "None") {
			best := Settings.standard[name], start := StrLower(best["sprinkler"])
			lines := ["Gathers with the best settings for this field.", "Pattern " best["pattern"] ", starting " ((start = "center") ? "in the center" : "at the " start) ", for " best["gathertime"] " minutes or until the bag is " best["percent"] "% full"
				, "To set all this yourself: Settings, Advanced gathering settings"]
		}
		for at, line in lines
			this.best[slot][at].Text := line
	}
	Own(slot, page, key, used) {
		page.Button("CopyGather" slot, "Copy", 640, 4, 58, 22, () => A_Clipboard := this.AsText(slot), used)
		page.Button("PasteGather" slot, "Paste", 702, 4, 58, 22, () => this.Paste(slot, A_Clipboard), () => slot = 1 || Form.Value("FieldName2") != "None")
		page.Button("SaveFieldDefault" slot, "Save", 764, 4, 80, 22, () => this.SaveStandard(slot), used)
		for head in [["Pattern", 176, 170], ["Length", 358, 60], ["Width", 430, 50], ["Minutes", 492, 60], ["Bag %", 564, 60], ["Start in field", 640, 130], ["Distance", 774, 72]]
			page.Head(head[1], head[2], 28, head[3])
		page.Pick(key("Pattern"), this.patterns, 176, 46, 170, , used)
		page.Scale(key("PatternSize"), GatherPage.Sizes, 358, 50, 60, , used)
		page.Count(key("PatternReps"), 1, 9, 430, 50, 50, , used)
		page.Digits(key("UntilMins"), 4, 492, 48, 60, , used)
		page.Scale(key("UntilPack"), GatherPage.Fives(), 564, 50, 60, , used)
		page.Turn(key("SprinklerLoc"), GatherPage.Starts, 640, 50, 130, , used)
		page.Count(key("SprinklerDist"), 1, 10, 782, 50, 54, , used)
		page.Check(key("DriftCheck"), "Stop drifting", 14, 88, 122, , used)
		page.Help("FDCHelp" slot, "Stop drifting", "The character can slowly slide out of the field while it gathers. With this on, it looks for its own sprinkler after every round of the pattern and walks back to it. With this off, it only does that when it is more than about 4 tiles away.`n`nIt needs The Supreme Saturator or the Diamond Drenchers. With another sprinkler nothing happens.", 136, 88)
		page.Check(key("PatternShift"), "Shift lock", 172, 88, 100, , used)
		page.Check(key("PatternInvertFB"), "Mirror F/B", 280, 88, 104, , used)
		page.Check(key("PatternInvertLR"), "L/R", 388, 88, 58, , used)
		page.Label("Camera", 460, 90, 58)
		page.Turn(key("RotateDirection"), GatherPage.Cameras, 520, 90, 92, , used)
		page.Count(key("RotateTimes"), 1, 4, 616, 90, 42, , used)
		page.Label("Go home by", 666, 90, 84)
		page.Turn(key("ReturnType"), GatherPage.Homes, 750, 90, 92, , used)
	}
	static Fives() {
		list := []
		Loop 20
			list.Push(A_Index * 5)
		return list
	}
	FieldChosen(slot) {
		this.UseStandard(slot), this.ShowBest(slot)
		name := Form.Value("FieldName" slot)
		if (slot = 2 && name = "None")
			this.form.Set("FieldName3", "None"), this.UseStandard(3)
		if (slot = 1 || name = "None")
			this.BeginWith(1)
		if (name != "None" && name = Form.Value("FieldName1") && name = Form.Value("FieldName2") && name = Form.Value("FieldName3"))
			this.AskRainbow()
	}
	UseStandard(slot) {
		name := Form.Value("FieldName" slot)
		values := (name = "None") ? GatherPage.Unused : Settings.fields.parts[name]
		for part in GatherPage.Parts
			this.form.Set("Field" part[1] slot, values[part[2]])
	}
	BeginWith(slot) {
		Form.Keep("CurrentFieldNum", slot)
		this.current.Call(Form.Value("FieldName" slot))
	}
	Step(by) {
		slot := Form.Value("CurrentFieldNum")
		Loop 3
			slot := Mod(slot - 1 + by + 3, 3) + 1
		until (slot = 1 || Form.Value("FieldName" slot) != "None")
		this.BeginWith(slot)
	}
	AskRainbow() {
		on := MsgBox("Three times the same field: you found a hidden extra!`n`nShall the messages in Discord get the colours of the rainbow?", "Hidden extra", 0x1024 " Owner" this.window.Hwnd) = "Yes"
		Form.Keep("WebhookEasterEgg", on)
		this.rainbow.Call(on)
	}
	SaveStandard(slot) {
		name := Form.Value("FieldName" slot)
		if (MsgBox("Keep these settings as the standard for " name "?`n`nThey are used when you choose this field again, and when the macro gathers there for a quest or a planter.", "Save as standard", 0x40044 " Owner" this.window.Hwnd) != "Yes")
			return
		for part in GatherPage.Parts {
			Settings.fields.parts[name][part[2]] := Form.Value("Field" part[1] slot)
			IniWrite(Form.Value("Field" part[1] slot), Settings.fields.path, name, part[2])
		}
	}
	AsText(slot) {
		values := Map("Name", Form.Value("FieldName" slot))
		for part in GatherPage.Parts
			values[part[1]] := Form.Value("Field" part[1] slot)
		return JSON.stringify(values)
	}
	Paste(slot, text) {
		wrong := []
		try
			given := JSON.parse(text)
		if !(IsSet(given) && given is Map) {
			this.Tell("This isn't a copied field. Copy it again, from { up to and including }.")
			return wrong
		}
		if given.Has("Name") {
			if (GatherPage.Among(given["Name"], this.fields) || (slot > 1 && given["Name"] = "None"))
				this.form.Set("FieldName" slot, given["Name"])
			else
				wrong.Push("Name")
		}
		for part in GatherPage.Parts
			if given.Has(part[1]) {
				if GatherPage.Fits(given[part[1]], part[3] ? part[3] : this.patterns, part[1] = "UntilPack")
					this.form.Set("Field" part[1] slot, given[part[1]])
				else
					wrong.Push(part[1])
			}
		if (slot = 2 && Form.Value("FieldName2") = "None")
			this.form.Set("FieldName3", "None"), this.UseStandard(3)
		this.BeginWith((slot = 1 || Form.Value("FieldName" slot) = "None") ? 1 : Form.Value("CurrentFieldNum"))
		this.form.Refresh()
		if wrong.Length {
			names := ""
			for name in wrong
				names .= "`n" name ": " (IsObject(given[name]) ? "(a list)" : given[name])
			this.Tell("These parts can't be used here, so they stay as they were:" names "`n`nA pattern has to be in the patterns folder first.")
		}
		return wrong
	}
	Tell(text) => MsgBox(text, "Paste a field", 0x1030 " T60 Owner" this.window.Hwnd)
	static Fits(value, allowed, fives := false) {
		if IsObject(value)
			return false
		if (allowed.Length = 2 && allowed[1] is Integer)
			return IsInteger(value) && value >= allowed[1] && value <= allowed[2] && (!fives || Mod(value, 5) = 0)
		return this.Among(value, allowed)
	}
	static Among(value, list) {
		if !IsObject(value)
			for item in list
				if (item = value)
					return true
		return false
	}
}
