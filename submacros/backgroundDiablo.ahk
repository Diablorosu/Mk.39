; Looks at the game once a second and tells the other scripts what it sees: deaths, stars, night, the bag, and when it is time to reconnect.
; What it looks for is in lib\Observer.ahk, how it finds that in one picture of the game is in Eyes below.
#MaxThreads 255
#SingleInstance Force
#NoTrayIcon
#Include "%A_ScriptDir%\..\lib"
#Include "Time.ahk"
#Include "ErrorHandling.ahk"
#Include "GameWindow.ahk"
#Include "Gdip_All.ahk"
#Include "Gdip_ImageSearch.ahk"
#Include "ImageCache.ahk"
#Include "Shot.ahk"
#Include "BagBar.ahk"
#Include "NightSky.ahk"
#Include "Signals.ahk"
#Include "Observer.ahk"
SetWorkingDir(A_ScriptDir "\..")
if !A_Args.Length {
	MsgBox("The macro starts this script by itself.", "Mk.39 Macro")
	ExitApp()
}

CoordMode("Pixel", "Screen"), Gdip_Startup()
watch := Observer(Eyes, Teller, nowUnix())
OnMessage(Signals.setting, (which, value, *) => (which = Signals.settings["MacroState"] && watch.playing := value, 0))
OnMessage(Signals.event, (doing, since, *) => (watch.doing := doing, 0))
OnMessage(Signals.number, Told)
OnMessage(Signals.alive, (*) => (Signals.Post(Signals.guard, Signals.alive, 2), 0))
Loop {
	try {
		ReadSettings()
		if Eyes.Open()
			watch.Look(nowUnix(), dm_NoteError)
	}
	catch as e
		dm_NoteError(e)
	Sleep(1000)
}

Told(which, value, *) {
	if (which = Signals.numbers["resetTime"])
		watch.reset := value
	else if (which = Signals.numbers["LastConvertBalloon"])
		watch.balloon := value
	return 0
}

; from the settings file, whenever it was written
ReadSettings() {
	static read := "", parts := Map("StingerCheck", "Collect", "NightMemoryMatchCheck", "Collect", "AnnounceGuidingStar", "Settings"
		, "EmergencyBalloonPingCheck", "Status", "ConvertBalloon", "Settings", "ReconnectInterval", "Settings", "ReconnectHour", "Settings", "ReconnectMin", "Settings")
	file := "settings\dm_config.ini"
	if (!FileExist(file) || read = (written := FileGetTime(file)))
		return
	fresh := {}
	for name, part in parts
		fresh.%name% := IniRead(file, part, name, Observer.nothing.%name%)
	watch.set := fresh, read := written
}

; finds things in one picture of the game
class Eyes {
	static shot := 0, view := 0, top := 0

	; takes the picture. Returns 0 when there is no game to look at
	static Open() {
		if !(handle := GameWindow.Handle())
			return 0
		area := GameWindow.Area(handle)
		if (area.w < 400 || area.h < 300)
			return 0
		if (!this.shot || this.shot.width != area.w || this.shot.height != area.h) {
			if this.view
				Gdip_DisposeImage(this.view.bitmap)
			this.shot := Shot(area.w, area.h)
			; the same memory once more as a picture for the search, so nothing has to be copied
			DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", area.w, "Int", area.h, "Int", area.w * 4, "Int", 0x22009, "Ptr", this.shot.pixels, "Ptr*", &bitmap := 0)
			this.view := {x: 0, y: 0, w: area.w, h: area.h, bitmap: bitmap}
		}
		this.top := 24 + GameWindow.TopOffset(handle), this.shot.Take(area.x, area.y)
		return 1
	}

	; where each of them can be: parts of the width and height, or pixels from the top
	static Sees(name) {
		w := this.shot.width, h := this.shot.height
		switch name {
			case "you died": return this.Has("died", w // 2, h // 2, w, h)
			case "guiding star": return this.Has("boostguidingstar", 0, this.top + 6, w, this.top + 66)
			case "pop star": return this.Has("popstar_counter", w // 2 - 275, h * 3 // 4, w // 2 + 275, h, 30)
		}
		return 0
	}
	static Has(file, left, top, right, bottom, near := 50) {
		if (this.view.bitmap <= 0)
			return 0
		return dm_ImageSearch(&x, &y, Max(0, left), top, right, bottom, "*" near, file ".png", this.view) = 1
	}
	static Bag() => BagBar.Read(this.shot, this.shot.width // 2, this.top)
	static IsNight() => NightSky.Is(this.shot)

	static lines := Map()
	; the line at the bottom right names the field; it always starts with the star
	static fields := ["PineTree", "Stump", "Bamboo", "BlueFlower", "MountainTop", "Cactus", "Coconut", "Pineapple", "Spider", "Pumpkin", "Dandelion"
		, "Sunflower", "Clover", "Pepper", "Rose", "Strawberry", "Mushroom"]
	static StarField() {
		w := this.shot.width, h := this.shot.height
		if !(this.Has("guiding_star_icon1", w // 2, h // 2, w, h) || this.Has("guiding_star_icon2", w // 2, h // 2, w, h))
			return ""
		; the first 150 dots of the line are the same for every field. They are looked for first, then the field that fits best behind them.
		; the long name of Mountain Top makes the whole line smaller, so it has a beginning of its own
		if !this.lines.Count
			for field in this.fields {
				whole := Gdip_CreateBitmapFromFile("dm_image_assets\guiding_star_" field ".png"), Gdip_GetImageDimensions(whole, &wide, &tall)
				if (A_Index = 1)
					this.lines["same"] := Gdip_CloneBitmapArea(whole, 0, 0, 150, tall)
				if (field = "MountainTop")
					this.lines["small"] := Gdip_CloneBitmapArea(whole, 0, 0, wide, tall)
				this.lines[field] := Gdip_CloneBitmapArea(whole, 150, 0, wide - 150, tall), Gdip_DisposeImage(whole)
			}
		if ((begin := dm_Text.Best(this.view.bitmap, this.lines, ["same", "small"], w // 2, h // 2, w, h, 330, &x, &y)) != "same")
			return begin = "small" ? "MountainTop" : ""
		return dm_Text.Best(this.view.bitmap, this.lines, this.fields, x + 140, y - 4, Min(w, x + 270), y + 20, 400)
	}
}

; passes news on to the other scripts
class Teller {
	static Event(name, value) => Signals.Tell(name, value)
	static Line(text, kind := 0) => Signals.Say(Signals.main, text, kind)
	static Night(state, began) => began ? Signals.Post(Signals.main, Signals.setting, Signals.settings["night"], state)
		: Signals.Post(Signals.planters, Signals.setting, Signals.settings["night for the planter window"], state)
	static Report(name, value) => (name = "bag") ? Signals.Post(Signals.report, Signals.sample, value, 60 * A_Min + A_Sec)
		: Signals.Post(Signals.report, Signals.alive, 1, value)
	static Reconnect() => Signals.Post(Signals.main, Signals.sample, 60)
}
