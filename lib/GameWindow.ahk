; The window of the game: finding it, its place on the screen, and how far down its own bars begin.
#Include "%A_LineFile%\..\Shot.ahk"

class GameWindow {
	static desktop := "Roblox ahk_exe RobloxPlayerBeta.exe", store := "Roblox ahk_exe ApplicationFrameHost.exe"

	; the window's handle, or 0. For a second after a search, it is only checked that the same window is still there
	static Handle() {
		static known := 0, searched := 0
		if (known && A_TickCount - searched < 1000 && WinExist("ahk_id " known))
			return known
		searched := A_TickCount
		if (known := WinExist(this.desktop))
			return known
		if !(frame := WinExist(this.store)) ; the version from the Microsoft Store draws inside a frame
			return 0
		try return ControlGetHwnd("ApplicationFrameInputSinkWindow1", "ahk_id " frame)
		return 0
	}

	; the part of the screen where the game draws: {x, y, w, h}, all 0 without a window
	static Area(handle := this.Handle()) {
		try {
			WinGetClientPos(&x, &y, &w, &h, "ahk_id " handle)
			return {x: x, y: y, w: w, h: h}
		}
		return {x: 0, y: 0, w: 0, h: 0}
	}

	; brings the game to the front. quick: skip the pause after it when the game is there already. Returns 1, or 0 without a window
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

	; how many pixels lower than usual the game's own bars are. found: whether they could be seen. Remembered for each window
	static TopOffset(handle := this.Handle(), &found := false) {
		static known := 0, offset := 0
		found := (handle && handle = known)
		if (found || !handle || !WinExist("ahk_id " handle))
			return found ? offset : 0
		this.Focus()
		area := this.Area(handle), strip := Shot(60, 100)
		Loop 20 { ; a hit colours the edge of the picture red for a moment
			if ((row := PollenLabel.Find(strip.Take(area.x + area.w // 2, area.y))) >= 0) {
				found := true, known := handle
				return offset := row - PollenLabel.usualRow
			}
			Sleep(50)
		}
		return 0
	}
}

; The word "Pollen" on the bar at the top, dark letters on a light bar the world shines through
class PollenLabel {
	; how it looked in four pictures of our own game: # was dark in all of them, . was light in all of them, ? differed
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
	static left := 7 ; where these columns begin, counted from the middle of the game
	static usualRow := 12 ; the row where it begins when the bars are at their usual height

	; the row where the word begins in a picture that starts at the middle of the game, or -1
	static Find(shot) {
		static points := this.Points()
		Loop shot.height - this.look.Length {
			row := A_Index - 1
			; one light and two dark points first: most rows end here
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
				else if (A_LoopField = "." && Mod(A_Index + y, 3) = 0) ; a third of the light ones is plenty
					points.light.Push({x: A_Index - 1, y: y - 1})
		return points
	}
}
