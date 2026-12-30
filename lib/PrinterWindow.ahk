class PrinterWindow {
	static Eggs := ["basic", "silver", "gold", "diamond", "mythic"]
	static Print() {
		if (this.Button() = "resting")
			return this.Later(900, "Detected", "Sticker Printer on Cooldown")
		for index, egg in this.Eggs
			if (egg = StickerPrinterEgg)
				this.Click(-95 + 55 * (index - 1), -20)
		Sleep 200
		if (this.Button() != "ready")
			return this.Later(21600, "Error", "No " StickerPrinterEgg " Eggs left in inventory!`nThe Sticker Printer is tried again in 6 hours.")
		this.Click(225, 195)
		this.Agree(), dm_ClaimDone("StickerPrinter")
		Sleep 8000
		dm_setStatus("Collected", "Sticker Printer (" StickerPrinterEgg " Egg)")
	}
	static Later(seconds, kind, words) {
		dm_ClaimResult("StickerPrinter", "wait"), dm_ClaimWaitSet("StickerPrinter", nowUnix() + seconds), dm_setStatus(kind, words)
		Sleep 500
		dm_PressE()
	}
	static Click(x, y) {
		dm_GamePlace()
		MouseMove windowX + windowWidth // 2 + x, windowY + 4 * windowHeight // 10 + y
		Sleep 200
		Click
	}
	static Button() {
		static area := Shot(100, 60)
		dm_GamePlace(), area.Take(windowX + windowWidth // 2 + 150, windowY + 4 * windowHeight // 10 + 160), bright := dark := 0
		Loop 60 {
			y := A_Index - 1
			Loop 100 {
				color := area.Color(A_Index - 1, y), r := color >> 16, g := color >> 8 & 255, b := color & 255
				if (r > 130 && g * 100 > r * 72 && g < r && b * 5 < r)
					(r > 235) ? bright++ : (r > 150 && r < 225) ? dark++ : 0
			}
		}
		return (bright > 150) ? "ready" : (dark > 150) ? "resting" : ""
	}
	static Agree() {
		asked := 0
		Loop 16 {
			Sleep 250
			x := windowX + windowWidth // 2 - 250, y := windowY + windowHeight // 2 - 52, view := Gdip_BitmapFromScreen(x "|" y "|500|150")
			there := dm_Seen(view, bitmaps["yes"], &place, , , , , 2, , 2) = 1, Gdip_DisposeImage(view)
			if there {
				at := StrSplit(place, ",")
				MouseMove x + at[1] - 50, y + at[2]
				Sleep 150
				Click
				Sleep 100
				asked := 1
			} else if asked
				return
		}
	}
}
