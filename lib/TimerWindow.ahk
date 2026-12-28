; The window of PlanterTimersDiablo.ahk.
class TimerWindow {
	static wide := 128, gap := 8 ; of one place
	static fields := StrSplit(SettingRules.fields, "|"), planters := StrSplit(SettingRules.planters, "|"), mixes := StrSplit(SettingRules.mixes, "|")

	__New() {
		this.shown := Map(), this.adding := 0
		this.window := UiGui("+AlwaysOnTop +E0x08040000 -MinimizeBox", "Timers") ; clicking it doesn't take the keys away from the game
		this.window.OnEvent("Close", (*) => ExitApp())
		page := this.page := Form(this.window, 10, UiGui.Cap + 8, true), step := TimerWindow.wide + TimerWindow.gap
		Loop 3
			this.Place("Planter", A_Index, (A_Index - 1) * step, 0), this.Place("Blender", A_Index, (A_Index - 1) * step, 152)
		Loop 2
			this.Place("Shrine", A_Index, (A_Index + 2) * step, 152)
		this.Facts(3 * step, step * 2 - TimerWindow.gap)
		page.x := page.y := 0, see := page.Put("Slider", 5 * step - 138, 306, 130, 20, "Range0-70 NoTicks", LiveSettings.Get("TimerGuiTransparency", 0))
		page.Label("Fade", 5 * step - 184, 306, 40, "cMuted")
		see.OnEvent("Change", (*) => (LiveSettings.Change("TimerGuiTransparency", see.Value), this.Clear(see.Value)))
		this.daylight := page.Label("", 0, 306, 120, "cMuted"), this.doing := page.Label("", 126, 306, 5 * step - 360)
		at := this.Where(LiveSettings.Get("TimerX", 0), LiveSettings.Get("TimerY", 0))
		this.window.Show(at " w" 5 * step + 12 " h" UiGui.Cap + 338 " NoActivate"), this.Clear(LiveSettings.Get("TimerGuiTransparency", 0))
	}

	; ---- building ----

	; one planter, or one item of the blender or the shrine
	Place(kind, slot, x, y) {
		w := TimerWindow.wide, page := this.page, page.Card(kind " " slot, x, y, w, 144), half := (w - 24) // 2, name := kind slot
		this.shown[name] := {time: page.Label("", 8, 26, w - 16, "Center"), what: page.Label("", 8, 48, w - 16, "Center"), more: page.Label("", 2, 68, w - 4, "Center cMuted")}
		page.Button("Ready" name, "Ready", 8, 92, half, 20, () => this.Ready(kind, slot))
		this.shown[name].button := page.Button("Clear" name, "Clear", 16 + half, 92, half, 20, () => this.Press(kind, slot))
		page.Button("Less" name, (kind = "Planter") ? "- 1 h" : "- 1", 8, 116, half, 20, () => this.More(kind, slot, -1))
		page.Button("More" name, (kind = "Planter") ? "+ 1 h" : "+ 1", 16 + half, 116, half, 20, () => this.More(kind, slot, 1))
	}
	Facts(x, w) {
		page := this.page, page.Card("Next", x, 0, w - 108, 144)
		for at, name in ["King Beetle", "Tunnel Bear", "Werewolf", "Reconnect"]
			page.Label(["King", "Bear", "Wolf", "Server"][at], 8, at * 28 - 4, 50, "cMuted"), this.shown[name] := page.Label("", 58, at * 28 - 4, w - 168)
		page.Card("Honey", x + w - 100, 0, 100, 144)
		page.Label("An hour", 8, 26, 86, "cMuted"), this.shown["HoneyAverage"] := page.Label("", 8, 46, 86)
		page.Label("Session", 8, 78, 86, "cMuted"), this.shown["SessionTotalHoney"] := page.Label("", 8, 98, 86)
	}
	; the place of last time, if that is still on a screen
	Where(x, y) {
		if (x || y)
			Loop MonitorGetCount() {
				MonitorGetWorkArea(A_Index, &left, &top, &right, &bottom)
				if (x >= left && x < right - 40 && y >= top && y < bottom - 40)
					return "x" x " y" y
			}
		return "Center"
	}
	Clear(part) => WinSetTransparent(255 - Round(part * 2.55), this.window)
	Sky(value) => this.Write(this.daylight, "It is " (value = 1 ? "night" : value = 2 ? "dusk" : "day"))
	Remember() {
		try {
			this.window.GetPos(&x, &y)
			if (x > -30000) ; minimised windows are far away
				LiveSettings.Change("TimerX", x), LiveSettings.Change("TimerY", y)
		}
	}
	Write(label, text) => (label.Text != text) ? label.Text := text : 0

	; ---- every second ----

	Update() {
		now := nowUnix(), get := (name) => LiveSettings.Get(name, 0)
		Loop 3
			this.Planter(A_Index, now), this.Item("Blender", A_Index, get("BlenderTime" A_Index) - now)
		Loop 2
			this.Item("Shrine", A_Index, get("LastShrine") + 3600 * A_Index - now)
		this.CountBlender(now)
		for one in Countdown.All(get)
			if this.shown.Has(one.name)
				this.Write(this.shown[one.name], RegExReplace(Countdown.Text(get(one.key) + one.seconds - now), "^(\d+d.*) \d+s$", "$1"))
		this.Write(this.shown["Reconnect"], (left := TimerWindow.Reconnect(get("ReconnectHour"), get("ReconnectMin"), LiveSettings.Get("ReconnectInterval"))) = "" ? "never" : Countdown.Text(left))
		for name in ["HoneyAverage", "SessionTotalHoney"]
			this.Write(this.shown[name], get(name))
		try this.Write(this.doing, StrReplace(ControlGetText("Static1", "Mk.39 Macro ahk_class AutoHotkeyGUI"), "`n", " "))
	}
	Planter(slot, now) {
		get := (name) => LiveSettings.Get(name slot, ""), here := this.shown["Planter" slot], name := get("PlanterName"), left := (get("PlanterHarvestTime") || 0) - now
		if (empty := (name = "" || name = "None"))
			time := "empty"
		else if (left > 0)
			time := Countdown.Text(left)
		else {
			manual := (LiveSettings.Get("PlanterMode") = 1)
			time := (manual && get("MPlanterSmoking") = 1) ? "smoking" : (manual && get("MPlanterHold") = 1) ? "held" : "Ready"
		}
		nectar := get("PlanterNectar")
		this.Write(here.time, time), this.Write(here.what, empty ? "" : RegExReplace(TimerWindow.Words(name), " Planter$|^Planter ")), this.Write(here.more, empty ? "" : get("PlanterField") (nectar = "" || nectar = "None" || StrLen(get("PlanterField")) > 11 ? "" : ", " SubStr(nectar, 1, 3)))
		this.Write(here.button, empty ? "Add" : "Clear")
	}
	Item(kind, slot, left) {
		here := this.shown[kind slot], get := (part) => LiveSettings.Get(kind part slot, ""), item := get("Item"), empty := (item = "" || item = "None"), times := get("Index")
		amount := (kind = "Blender") ? get("Count") " of " get("Amount") : get("Amount") " x"
		this.Write(here.time, empty ? "empty" : Countdown.Text(left)), this.Write(here.what, empty ? "" : TimerWindow.Words(item))
		this.Write(here.more, empty ? "" : amount ", " (times = "Infinite" ? "always" : times " times")), this.Write(here.button, empty ? "Add" : "Clear")
	}
	; how many the blender has made: one every five minutes. The macro reads that number too
	CountBlender(now) {
		slot := LiveSettings.Get("LastBlenderRot", 1), item := LiveSettings.Get("BlenderItem" slot), amount := LiveSettings.Get("BlenderAmount" slot, 0), count := LiveSettings.Get("BlenderCount" slot, 0)
		made := amount - Ceil((LiveSettings.Get("BlenderTime" slot, 0) - now) / 300)
		if (made >= 0 && made <= amount)
			count := made
		if (item = "" || item = "None" || slot = LiveSettings.Get("BlenderRot"))
			count := 0
		if (count != LiveSettings.Get("BlenderCount" slot, 0))
			LiveSettings.Change("BlenderCount" slot, count)
	}
	; seconds until the next planned reconnect, at hour:minute UTC and every so many hours after that. "" when there is none
	static Reconnect(hour, minute, every, time := A_NowUTC) {
		if (every = "" || hour = "" || minute = "")
			return ""
		since := SubStr(time, 9, 2) * 3600 + SubStr(time, 11, 2) * 60 + SubStr(time, 13, 2) - hour * 3600 - minute * 60
		return every * 3600 - Mod(Mod(since, every * 3600) + every * 3600, every * 3600)
	}
	static Words(name) => Trim(RegExReplace(RegExReplace(name, "([a-z])([A-Z])", "$1 $2"), "(?<=Planter)Of", " Of"))

	; ---- the buttons ----

	Has(kind, slot) => !((item := LiveSettings.Get(kind (kind = "Planter" ? "Name" : "Item") slot)) = "" || item = "None")
	Put(slot, list) {
		for name, value in list
			LiveSettings.Change(StrReplace(name, "#", slot), value)
		this.Update()
	}
	Ready(kind, slot) {
		if this.Has(kind, slot)
			this.Put(slot, (kind = "Planter") ? Map("PlanterHarvestTime#", nowUnix() - 1) : (kind = "Shrine") ? Map("LastShrine", 0, "ShrineRot", slot)
				: Map("BlenderCount#", 0, "BlenderTime#", 0, "BlenderRot", slot, "BlenderEnd", 1))
	}
	More(kind, slot, by) {
		if !this.Has(kind, slot)
			return
		now := nowUnix()
		if (kind = "Planter") {
			ready := Max(now, Max(now, LiveSettings.Get("PlanterHarvestTime" slot, 0)) + by * 3600)
			return this.Put(slot, Map("PlanterHarvestTime#", ready, "PlanterEstPercent#", Min(100, (ready - now) // 864)))
		}
		amount := Max(1, LiveSettings.Get(kind "Amount" slot, 1) + by), change := Map(kind "Amount#", amount)
		if (kind = "Blender" && LiveSettings.Get("LastBlenderRot") = slot)
			change["TimerInterval"] := amount * 300
		this.Put(slot, change)
	}
	Press(kind, slot) {
		if !this.Has(kind, slot)
			return this.Add(kind, slot)
		if (kind = "Planter")
			this.Put(slot, TimerWindow.NewPlanter("None", "None", "None", 2147483647, 0))
		else if (kind = "Blender")
			this.Put(slot, Map("BlenderItem#", "None", "BlenderAmount#", 0, "BlenderCount#", 0, "BlenderIndex#", 1, "BlenderTime#", 0, "BlenderRot", slot))
		else
			this.Put(slot, Map("ShrineItem#", "None", "ShrineAmount#", 0, "ShrineIndex#", 1, "LastShrine", 0))
	}
	static NewPlanter(name, field, nectar, ready, part) => Map("PlanterName#", name, "PlanterField#", field, "PlanterNectar#", nectar, "PlanterHarvestFull#", "", "PlanterHarvestTime#", ready, "PlanterEstPercent#", part
		, "PlanterGlitter#", 0, "PlanterGlitterC#", 0, "MPlanterHold#", 0, "PlanterHarvestNow#", 0, "MPlanterSmoking#", 0)

	; a window to fill an empty place
	Add(kind, slot) {
		this.Close()
		box := this.adding := UiGui("+AlwaysOnTop -MinimizeBox +Owner" this.window.Hwnd, kind " " slot), box.OnEvent("Close", (*) => this.Close())
		page := Form(box, 12, UiGui.Cap + 10, true), text := []
		if (kind = "Planter") {
			page.Label("Planter", 0, 2, 60), name := page.Put("DropDownList", 64, 0, 150, "", "Choose1", Shown(TimerWindow.planters))
			page.Label("Field", 0, 32, 60), field := page.Put("DropDownList", 64, 30, 150, "", "Choose1", TimerWindow.fields)
			page.Label("Ready in", 0, 62, 60)
			hours := Number_(64, 0, 47, 0), page.Label("h", 120, 62, 14), minutes := Number_(138, 0, 59, 0), page.Label("min", 194, 62, 26)
		} else {
			all := TimerWindow.mixes.Clone()
			(kind = "Blender") ? all.Push("SuperSmoothie") : all.Push("Strawberries", "Sunflowers", "Pineapples", "Blueberries", "AntPass", "CloudVial")
			page.Label("Item", 0, 2, 60), name := page.Put("DropDownList", 64, 0, 150, "", "Choose1", Shown(all))
			page.Label("Amount", 0, 32, 60), hours := Number_(64, 1, 999, 1, 30), page.Label("Times", 0, 62, 60), minutes := Number_(64, 1, 999, 1)
			always := page.Put("CheckBox", 128, 60, 86, 20, "", "Always"), always.OnEvent("Click", (*) => minutes.Enabled := !always.Value)
		}
		page.Button("Keep", "Add", 64, 96, 90, 26, Keep), this.window.GetPos(&x, &y)
		box.Show("x" x + 40 " y" y + 60 " w238 h" UiGui.Cap + 142)

		Number_(x, low, high, value, y := 60) => (page.Put("Text", x, y, 52, 20, "0x201 Center"), arrows := box.Add("UpDown", "Range" low "-" high, value), arrows)
		Shown(list) {
			names := []
			for one in list
				names.Push(TimerWindow.Words(one))
			return names
		}
		Keep() {
			if (kind != "Planter")
				change := Map(kind "Item#", all[name.Value], kind "Amount#", hours.Value, kind "Index#", always.Value ? "Infinite" : minutes.Value)
			else {
				planter := TimerWindow.planters[name.Value], seconds := hours.Value * 3600 + minutes.Value * 60
				Loop 3
					if (LiveSettings.Get("PlanterField" A_Index) = field.Text || LiveSettings.Get("PlanterName" A_Index) = planter)
						return MsgBox("Place " A_Index " has this field or planter already. Clear it first.", "Timers", 0x40030 " Owner" box.Hwnd)
				change := TimerWindow.NewPlanter(planter, field.Text, FieldNectar().Get(field.Text, "None"), nowUnix() + seconds, Min(100, seconds // 864))
			}
			this.Close(), this.Put(slot, change)
		}
	}
	Close() {
		if this.adding
			this.adding.Destroy(), this.adding := 0
	}
}
