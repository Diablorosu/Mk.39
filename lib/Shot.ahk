#Include "%A_LineFile%\..\FindPicture.ahk"

; A picture of a piece of the screen, kept in memory so that its pixels can be read directly.
; shot := Shot(width, height), then shot.Take(x, y) as often as needed: the memory is used again each time.
class Shot {
	__New(width, height) {
		this.width := width, this.height := height
		screen := DllCall("GetDC", "Ptr", 0, "Ptr")
		this.canvas := DllCall("CreateCompatibleDC", "Ptr", screen, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", screen)
		header := Buffer(40, 0)
		NumPut("UInt", 40, "Int", width, "Int", -height, "UShort", 1, "UShort", 32, header) ; a negative height puts the top row first
		this.sheet := DllCall("CreateDIBSection", "Ptr", this.canvas, "Ptr", header, "UInt", 0, "Ptr*", &pixels := 0, "Ptr", 0, "UInt", 0, "Ptr")
		if !this.sheet
			throw OSError()
		this.pixels := pixels
		this.before := DllCall("SelectObject", "Ptr", this.canvas, "Ptr", this.sheet, "Ptr")
	}

	; copies the screen from this place on. Returns itself
	Take(x, y) {
		screen := DllCall("GetDC", "Ptr", 0, "Ptr")
		DllCall("BitBlt", "Ptr", this.canvas, "Int", 0, "Int", 0, "Int", this.width, "Int", this.height, "Ptr", screen, "Int", x, "Int", y, "UInt", 0xCC0020)
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", screen)
		DllCall("GdiFlush") ; Windows may still be drawing
		return this
	}

	; the colour as 0xRRGGBB, places counted from 0
	Color(x, y) => NumGet(this.pixels, (y * this.width + x) * 4, "UInt") & 0xFFFFFF

	; looks for a Picture in it, see FindPicture.ahk
	Find(small, &x := 0, &y := 0, options := {}) => FindPicture(this, small, &x, &y, options)

	__Delete() {
		if !this.HasOwnProp("before")
			return
		DllCall("SelectObject", "Ptr", this.canvas, "Ptr", this.before)
		DllCall("DeleteObject", "Ptr", this.sheet)
		DllCall("DeleteDC", "Ptr", this.canvas)
	}
}
