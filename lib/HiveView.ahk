class HiveView {
	static tilted := 0
	static Face(eighths, pause := 250) {
		if this.tilted
			Send "{" RotDown "}"
		looks := 16 // eighths
		Loop looks {
			Sleep pause
			if this.Behind() {
				Send "{" RotRight " 4}" (this.tilted ? "{" RotUp "}" : "")
				Send "{" ZoomOut " 5}"
				return 1
			}
			Send "{" RotRight " " eighths "}"
			if (A_Index = looks // 2)
				this.tilted := !this.tilted, Send("{" (this.tilted ? RotDown : RotUp) "}")
		}
		if this.tilted
			Send "{" RotUp "}"
		return 0
	}
	static Behind() => dm_GamePlace() && windowWidth > 100 && this.Honey(windowX, windowY + 3 * windowHeight // 4, windowWidth, windowHeight // 4) > 0.2
	static Honey(x, y, w, h) {
		view := Gdip_BitmapFromScreen(x "|" y "|" w "|" h), points := honey := 0
		if !Gdip_LockBits(view, 0, 0, w, h, &stride, &pixels, &data, 1) {
			Loop h // 16 {
				row := pixels + (A_Index * 16 - 8) * stride
				Loop w // 16
					points++, honey += this.IsHoney(NumGet(row + (A_Index * 16 - 8) * 4, "UInt"))
			}
			Gdip_UnlockBits(view, &data)
		}
		Gdip_DisposeImage(view)
		return points ? honey / points : 0
	}
	static IsHoney(color) {
		r := color >> 16 & 255, g := color >> 8 & 255, b := color & 255
		return r > 75 && r - b > 0.72 * r && (hue := 60 * (g - b) / (r - b)) >= 36 && hue <= 46
	}
}
