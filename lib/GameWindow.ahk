#Include "%A_LineFile%\..\Shot.ahk"
class GameWindow {
	static desktop := "Roblox ahk_exe RobloxPlayerBeta.exe", store := "Roblox ahk_exe ApplicationFrameHost.exe"
	static Handle() {
		static known := 0, searched := 0
		if (known && A_TickCount - searched < 1000 && WinExist("ahk_id " known))
			return known
		searched := A_TickCount
		if (known := WinExist(this.desktop))
			return known
		if !(frame := WinExist(this.store))
			return 0
		try return ControlGetHwnd("ApplicationFrameInputSinkWindow1", "ahk_id " frame)
		return 0
	}
	static Area(handle := this.Handle()) {
		try {
			WinGetClientPos(&x, &y, &w, &h, "ahk_id " handle)
			return {x: x, y: y, w: w, h: h}
		}
		return {x: 0, y: 0, w: 0, h: 0}
	}
	static Focus(quick := false) {
		handle := WinExist(this.desktop) || WinExist(this.store)
		if !handle
			return 0
		if (quick && DllCall("GetForegroundWindow", "Ptr") = handle && !DllCall("IsIconic", "Ptr", handle))
			return 1
		try WinActivate("ahk_id " handle)
		catch
			return 0
		return 1
	}
	static Bars(handle := this.Handle()) {
		if !(area := this.Area(handle)).w
			return false
		strip := Shot(60, 100)
		Loop 20 {
			if (PollenLabel.Find(strip.Take(area.x + area.w // 2, area.y)) >= 0)
				return true
			Sleep(50)
		}
		return false
	}
	static TopOffset(handle := this.Handle(), &found := false) {
		static known := 0, offset := 0
		found := (handle && handle = known)
		if (found || !handle || !WinExist("ahk_id " handle))
			return found ? offset : 0
		this.Focus()
		area := this.Area(handle), strip := Shot(60, 100)
		Loop 20 {
			if ((row := PollenLabel.Find(strip.Take(area.x + area.w // 2, area.y))) >= 0) {
				found := true, known := handle
				return offset := row - PollenLabel.usualRow
			}
			Sleep(50)
		}
		return 0
	}
}
class PollenLabel {
	static look := [
		".............................................",
		"...................##?.?##...................",
		".######?...........##?.?##...................",
		".#######?..........##?.?##...................",
		".##?..###...###?...##?.?##...?###...##??##?..",
		".##?..?##.?######..##?.?##..?#####..#######..",
		".##?..###.##?..##..##?.?##..##..?#?.###..##..",
		".#######..##...##?.##?.?##.?######?.##?..##?.",
		".#####?...##...##?.##?.?##.?##????..##?..##?.",
		".##?......##?..##..##?.?##..##......##?..##?.",
		".##?......?######..###..##?.?#####..##?..##?.",
		".##?........###?....##..###..?###?..##?..##?.",
		".............................................",
		"............................................."
	]
	static left := 7
	static usualRow := 12
	static Find(shot) {
		static points := this.Points()
		Loop shot.height - this.look.Length {
			row := A_Index - 1
			if (this.Red(shot, 3, row + 7) + 40 > this.Red(shot, 0, row + 7) || this.Red(shot, 19, row + 7) + 40 > this.Red(shot, 0, row + 7))
				continue
			dark := light := 0
			for p in points.dark
				dark += this.Red(shot, p.x, row + p.y)
			for p in points.light
				light += this.Red(shot, p.x, row + p.y)
			dark /= points.dark.Length, light /= points.light.Length
			if (light - dark < 60)
				continue
			middle := (light + dark) / 2, wrong := 0
			for p in points.dark
				wrong += (this.Red(shot, p.x, row + p.y) > middle)
			for p in points.light
				wrong += (this.Red(shot, p.x, row + p.y) < middle)
			if (wrong <= (points.dark.Length + points.light.Length) * 0.04)
				return row
		}
		return -1
	}
	static Red(shot, x, y) => shot.Color(this.left + x, y) >> 16
	static Points() {
		points := {dark: [], light: []}
		for y, line in this.look
			Loop Parse line
				if (A_LoopField = "#")
					points.dark.Push({x: A_Index - 1, y: y - 1})
				else if (A_LoopField = "." && Mod(A_Index + y, 3) = 0)
					points.light.Push({x: A_Index - 1, y: y - 1})
		return points
	}
}
