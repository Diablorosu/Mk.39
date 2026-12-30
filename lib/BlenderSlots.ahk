class BlenderSlots {
	static Save(name) {
		IniWrite %name%, "settings\dm_config.ini", "Blender", name
	}
	static Ready(slot) => BlenderItem%slot% != "None" && BlenderItem%slot% != "" && (BlenderIndex%slot% = "Infinite" || BlenderIndex%slot% > 0)
	static Next() {
		global BlenderRot, BlenderCheck
		Loop 3 {
			if this.Ready(BlenderRot) {
				if !BlenderCheck
					BlenderCheck := 1, this.Save("BlenderCheck")
				return (this.Save("BlenderRot"), BlenderRot)
			}
			BlenderRot := Mod(BlenderRot, 3) + 1
		}
		if BlenderCheck
			BlenderCheck := 0, this.Save("BlenderCheck"), dm_setStatus("Confirmed", "No more items to rotate through. Turning blender off")
		return 0
	}
	static Craft() {
		global BlenderRot, LastBlenderRot, TimerInterval, BlenderIndex1, BlenderIndex2, BlenderIndex3
		Loop 3 {
			if !this.Next()
				return 0
			slot := BlenderRot
			if !BlenderWindow.Find(BlenderItem%slot%)
				return 0
			Sleep 200
			if BlenderWindow.Lacks() {
				this.Empty(slot)
				continue
			}
			BlenderWindow.Make(BlenderAmount%slot%), dm_setStatus("Collected", "Blender")
			this.Times(slot), LastBlenderRot := slot, this.Save("LastBlenderRot"), TimerInterval := BlenderAmount%slot% * 300, this.Save("TimerInterval")
			IniWrite 0, "settings\dm_config.ini", "Blender", "BlenderCount" slot
			if (BlenderIndex%slot% != "Infinite")
				BlenderIndex%slot%--, this.Save("BlenderIndex" slot), this.Show(slot)
			BlenderRot := Mod(slot, 3) + 1, this.Save("BlenderRot")
			return 1
		}
		return 0
	}
	static Times(slot) {
		global BlenderTime1, BlenderTime2, BlenderTime3
		at := nowUnix()
		Loop 3 {
			if this.Ready(slot)
				BlenderTime%slot% := at += BlenderAmount%slot% * 300, this.Save("BlenderTime" slot)
			slot := Mod(slot, 3) + 1
		}
	}
	static Empty(slot) {
		global BlenderItem1, BlenderItem2, BlenderItem3, BlenderAmount1, BlenderAmount2, BlenderAmount3, BlenderIndex1, BlenderIndex2, BlenderIndex3, BlenderTime1, BlenderTime2, BlenderTime3
		BlenderItem%slot% := "None", BlenderAmount%slot% := 0, BlenderIndex%slot% := 1, BlenderTime%slot% := 0
		for name in ["BlenderItem", "BlenderAmount", "BlenderIndex", "BlenderTime"]
			this.Save(name slot)
		this.Show(slot)
	}
	static Show(slot) => Desk.Show("BlenderItem" slot)
}
class BlenderWindow {
	static Middle() => (dm_GamePlace(), {x: windowX + windowWidth // 2, y: windowY + Floor(0.48 * windowHeight)})
	static Click(x, y) {
		at := this.Middle()
		MouseMove at.x + x, at.y + y
		Sleep 150
		Click
	}
	static Close() => this.Click(-250, -200)
	static State() {
		at := this.Middle(), text := this.Read(at.x - 275, at.y + 60, 550, 120)
		if (text ~= "i)cancel")
			return "open"
		if !(text ~= "i)end|craft")
			return ""
		static button := Shot(120, 40)
		button.Take(at.x - 180, at.y + 100), red := green := 0
		Loop 40 {
			y := A_Index - 1
			Loop 60
				color := button.Color(A_Index * 2 - 1, y), r := color >> 16, g := color >> 8 & 255, red += (r > g + 60), green += (g > r + 40)
		}
		return (red > green && red > 200) ? "busy" : (green > 200) ? "done" : ""
	}
	static Lacks() {
		at := this.Middle(), text := this.Read(at.x - 275, at.y - 60, 550, 170)
		if (text ~= "i)not enough|don.?t have")
			return 1
		from := 1
		while (from := RegExMatch(text, "([\d,]+)\s*/\s*([\d,]+)", &m, from)) {
			if (Integer(StrReplace(m[1], ",")) < Integer(StrReplace(m[2], ",")))
				return 1
			from += m.Len
		}
		return 0
	}
	static Read(x, y, w, h) {
		if !dm_Ocr.Ready()
			return ""
		view := Gdip_BitmapFromScreen(x "|" y "|" w "|" h), text := dm_Ocr.Text(view, 2), Gdip_DisposeImage(view)
		return text
	}
	static Find(item) {
		Loop 60 {
			if dm_BlenderShows(item)
				return 1
			Sleep 50
			this.Click(230, 110)
			Sleep 100
		}
		return 0
	}
	static Make(amount) {
		this.Click(0, 130)
		at := this.Middle()
		Sleep 150
		MouseMove at.x - 60, at.y + 140
		Sleep 150
		Loop amount - 1 {
			Click
			Sleep 30
		}
		Sleep 300
		this.Click(70, 130)
		Sleep 100
		this.Close()
	}
}
