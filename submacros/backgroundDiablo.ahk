#MaxThreads 255
#SingleInstance Force
#NoTrayIcon
#Include "%A_ScriptDir%\..\lib"
#Include "Time.ahk"
#Include "ErrorHandling.ahk"
#Include "GameWindow.ahk"
#Include "Drawing.ahk"
#Include "SeePicture.ahk"
#Include "ImageCache.ahk"
#Include "Shot.ahk"
#Include "BagBar.ahk"
#Include "NightSky.ahk"
#Include "BuffBar.ahk"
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
class Eyes {
	static shot := 0, view := 0, top := 0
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
			DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", area.w, "Int", area.h, "Int", area.w * 4, "Int", 0x22009, "Ptr", this.shot.pixels, "Ptr*", &bitmap := 0)
			this.view := {x: 0, y: 0, w: area.w, h: area.h, bitmap: bitmap}
		}
		this.top := 2 + GameWindow.TopOffset(handle), this.shot.Take(area.x, area.y)
		return 1
	}
	static Sees(name) {
		w := this.shot.width, h := this.shot.height
		switch name {
			case "you died": return this.Has("died", w // 2, h // 2, w, h)
			case "guiding star": return BuffBar.Read(this.shot, this.top).Has("guiding")
			case "pop star": return this.Has("popstar_counter", w // 2 - 275, h * 3 // 4, w // 2 + 275, h, 30)
		}
		return 0
	}
	static Has(file, left, top, right, bottom, near := 50) {
		if (this.view.bitmap <= 0)
			return 0
		return dm_ImageSearch(&x, &y, Max(0, left), top, right, bottom, near, file, this.view) = 1
	}
	static Bag() => BagBar.Read(this.shot, this.shot.width // 2, this.top)
	static IsNight() => NightSky.Is(this.shot)
	static fields := ["PineTree", "Stump", "Bamboo", "BlueFlower", "MountainTop", "Cactus", "Coconut", "Pineapple", "Spider", "Pumpkin", "Dandelion"
		, "Sunflower", "Clover", "Pepper", "Rose", "Strawberry", "Mushroom"]
	static StarField() {
		static lines := 0, sizes := [[], []]
		if !lines {
			lines := Map()
			for field in this.fields
				for size, made in GamePictures.Word("star " field)
					lines[size " " field] := made, sizes[size].Push(size " " field)
		}
		w := this.shot.width, h := this.shot.height
		for size, begin in GamePictures.Word("star line")
			if (dm_Seen(this.view.bitmap, begin, &spot, w // 2, h // 2, w, h) = 1) {
				at := StrSplit(spot, ",")
				return SubStr(dm_Text.Best(this.view.bitmap, lines, sizes[size], Max(0, at[1] - 6), Max(0, at[2] - 5), w, Min(h, at[2] + 30), 560), 3)
			}
		return ""
	}
}
class Teller {
	static Event(name, value) => Signals.Tell(name, value)
	static Line(text, kind := 0) => Signals.Say(Signals.main, text, kind)
	static Night(state, began) => began ? Signals.Post(Signals.main, Signals.setting, Signals.settings["night"], state)
		: Signals.Post(Signals.planters, Signals.setting, Signals.settings["night for the planter window"], state)
	static Report(name, value) => (name = "bag") ? Signals.Post(Signals.report, Signals.sample, value, 60 * A_Min + A_Sec)
		: Signals.Post(Signals.report, Signals.alive, 1, value)
	static Reconnect() => Signals.Post(Signals.main, Signals.sample, 60)
}
