#Include "%A_LineFile%\..\FindPicture.ahk"

; A picture in memory that can be loaded, drawn on, searched and saved. Windows' GDI+ does the drawing.
;	Picture(width, height)          an empty, transparent one
;	Picture.Load("some file.png")   from a file; Picture.Decode("iVBOR...") from base64 text
; Colours are 0xAARRGGBB: AA is how solid it is, FF for fully. Places are counted from 0.
class Picture {
	__New(width, height) {
		Picture.Begin()
		this.width := width, this.height := height
		this.memory := Buffer(width * height * 4, 0), this.pixels := this.memory.Ptr
		Picture.Ask("GdipCreateBitmapFromScan0", "Int", width, "Int", height, "Int", width * 4, "Int", 0x26200A, "Ptr", this.pixels, "Ptr*", &bitmap := 0)
		this.bitmap := bitmap
		Picture.Ask("GdipGetImageGraphicsContext", "Ptr", bitmap, "Ptr*", &pencil := 0)
		this.pencil := pencil
		this.Smooth(true)
	}

	__Delete() {
		if this.HasOwnProp("pencil")
			DllCall("gdiplus\GdipDeleteGraphics", "Ptr", this.pencil)
		if this.HasOwnProp("bitmap")
			DllCall("gdiplus\GdipDisposeImage", "Ptr", this.bitmap)
	}

	; ---- loading and saving ----

	static Load(path) => this.Adopt((made) => DllCall("gdiplus\GdipCreateBitmapFromFile", "Str", path, "Ptr*", made), path)

	static Decode(text) {
		DllCall("crypt32\CryptStringToBinary", "Str", text, "UInt", 0, "UInt", 1, "Ptr", 0, "UInt*", &size := 0, "Ptr", 0, "Ptr", 0)
		bytes := Buffer(size)
		DllCall("crypt32\CryptStringToBinary", "Str", text, "UInt", 0, "UInt", 1, "Ptr", bytes, "UInt*", &size, "Ptr", 0, "Ptr", 0)
		stream := DllCall("shlwapi\SHCreateMemStream", "Ptr", bytes, "UInt", size, "Ptr")
		try return this.Adopt((made) => DllCall("gdiplus\GdipCreateBitmapFromStream", "Ptr", stream, "Ptr*", made), "stored picture")
		finally ObjRelease(stream)
	}

	; copies what GDI+ opened into a picture of our own, pixel for pixel
	static Adopt(open, what) {
		this.Begin()
		opened := 0
		if (open(&opened) || !opened)
			throw Error("The picture could not be read", -2, what)
		DllCall("gdiplus\GdipGetImageWidth", "Ptr", opened, "UInt*", &width := 0)
		DllCall("gdiplus\GdipGetImageHeight", "Ptr", opened, "UInt*", &height := 0)
		copy := Picture(width, height), full := Buffer(16, 0), NumPut("Int", width, "Int", height, full, 8)
		lock := Buffer(32, 0) ; "write into the memory I give you": width, height, bytes a row, format, address
		NumPut("UInt", width, "UInt", height, "Int", width * 4, "Int", 0x26200A, "Ptr", copy.pixels, lock)
		failed := DllCall("gdiplus\GdipBitmapLockBits", "Ptr", opened, "Ptr", full, "UInt", 5, "Int", 0x26200A, "Ptr", lock)
		if !failed
			DllCall("gdiplus\GdipBitmapUnlockBits", "Ptr", opened, "Ptr", lock)
		DllCall("gdiplus\GdipDisposeImage", "Ptr", opened)
		if failed
			throw Error("The picture could not be copied", -2, what)
		return copy
	}

	; the ending of the path decides the kind: png, jpg, bmp or gif. quality is for jpg
	Save(path, quality := 85) {
		SplitPath(path, , , &ending)
		return !DllCall("gdiplus\GdipSaveImageToFile", "Ptr", this.bitmap, "Str", path, "Ptr", Picture.Encoder(ending), "Ptr", Picture.Quality(ending, quality))
	}

	; the same as Save, but gives the bytes, for sending
	Bytes(ending := "png", quality := 85) {
		stream := DllCall("shlwapi\SHCreateMemStream", "Ptr", 0, "UInt", 0, "Ptr")
		Picture.Ask("GdipSaveImageToStream", "Ptr", this.bitmap, "Ptr", stream, "Ptr", Picture.Encoder(ending), "Ptr", Picture.Quality(ending, quality))
		DllCall("shlwapi\IStream_Size", "Ptr", stream, "UInt64*", &size := 0)
		DllCall("shlwapi\IStream_Reset", "Ptr", stream)
		out := Buffer(size)
		DllCall("shlwapi\IStream_Read", "Ptr", stream, "Ptr", out, "UInt", size)
		ObjRelease(stream)
		return out
	}

	; a Windows bitmap for a control or a window. Whoever asks for it deletes it (DeleteObject)
	Handle(behind := 0) {
		Picture.Ask("GdipCreateHBITMAPFromBitmap", "Ptr", this.bitmap, "Ptr*", &handle := 0, "UInt", behind)
		return handle
	}

	; another picture with a part of this one, or with all of it in another size
	Cut(x, y, width, height) => (part := Picture(width, height), part.Put(this, 0, 0, width, height, x, y, width, height), part)
	Resize(width, height) => (other := Picture(width, height), other.Put(this, 0, 0, width, height), other)

	; ---- pixels ----

	Color(x, y) => NumGet(this.pixels, (y * this.width + x) * 4, "UInt")
	Dot(x, y, color) => NumPut("UInt", color, this.pixels, (y * this.width + x) * 4)
	Find(small, &x := 0, &y := 0, options := {}) => FindPicture(this, small, &x, &y, options)

	; ---- drawing ----
	; paint is a colour, or what Fade() gives. A line needs a colour and a thickness

	Clear(color := 0) => Picture.Ask("GdipGraphicsClear", "Ptr", this.pencil, "UInt", color)
	Smooth(on) => (Picture.Ask("GdipSetSmoothingMode", "Ptr", this.pencil, "Int", on ? 4 : 3), Picture.Ask("GdipSetInterpolationMode", "Ptr", this.pencil, "Int", on ? 7 : 5)
		, Picture.Ask("GdipSetPixelOffsetMode", "Ptr", this.pencil, "Int", on ? 2 : 4))

	Box(paint, x, y, w, h) => this.With(paint, (b) => Picture.Ask("GdipFillRectangle", "Ptr", this.pencil, "Ptr", b, "Float", x, "Float", y, "Float", w, "Float", h))
	Oval(paint, x, y, w, h) => this.With(paint, (b) => Picture.Ask("GdipFillEllipse", "Ptr", this.pencil, "Ptr", b, "Float", x, "Float", y, "Float", w, "Float", h))
	; a slice of an oval; angles in degrees, clockwise from the right
	Slice(paint, x, y, w, h, from, turn) => this.With(paint, (b) => Picture.Ask("GdipFillPie", "Ptr", this.pencil, "Ptr", b
		, "Float", x, "Float", y, "Float", w, "Float", h, "Float", from, "Float", turn))
	Shape(paint, points) => (list := Picture.Points(points), this.With(paint, (b) => Picture.Ask("GdipFillPolygon", "Ptr", this.pencil, "Ptr", b
		, "Ptr", list, "Int", list.Size // 8, "Int", 0)))
	RoundBox(paint, x, y, w, h, corner) => Picture.RoundPath(x, y, w, h, corner, (path) => this.With(paint, (b) => Picture.Ask("GdipFillPath", "Ptr", this.pencil, "Ptr", b, "Ptr", path)))

	BoxLine(color, thick, x, y, w, h) => this.Pen(color, thick, (p) => Picture.Ask("GdipDrawRectangle", "Ptr", this.pencil, "Ptr", p, "Float", x, "Float", y, "Float", w, "Float", h))
	OvalLine(color, thick, x, y, w, h) => this.Pen(color, thick, (p) => Picture.Ask("GdipDrawEllipse", "Ptr", this.pencil, "Ptr", p, "Float", x, "Float", y, "Float", w, "Float", h))
	Bow(color, thick, x, y, w, h, from, turn) => this.Pen(color, thick, (p) => Picture.Ask("GdipDrawArc", "Ptr", this.pencil, "Ptr", p
		, "Float", x, "Float", y, "Float", w, "Float", h, "Float", from, "Float", turn))
	RoundBoxLine(color, thick, x, y, w, h, corner) => Picture.RoundPath(x, y, w, h, corner, (path) => this.Pen(color, thick, (p) => Picture.Ask("GdipDrawPath", "Ptr", this.pencil, "Ptr", p, "Ptr", path)))
	; a line through points: [[x, y], [x, y], ...]. Fade() works as colour here too
	Line(color, thick, points) => (list := Picture.Points(points), this.Pen(color, thick, (p) => Picture.Ask("GdipDrawLines", "Ptr", this.pencil, "Ptr", p, "Ptr", list, "Int", list.Size // 8)))

	; draws another picture, or a part of it, stretched to w and h. solid: 1 for as it is, less to let the background through
	Put(other, x, y, w := other.width, h := other.height, fromX := 0, fromY := 0, fromW := other.width, fromH := other.height, solid := 1) {
		tint := 0
		if (solid < 1) {
			change := Buffer(100, 0) ; five by five numbers that say what becomes of red, green, blue and solidness
			for step, factor in [1, 1, 1, solid, 1]
				NumPut("Float", factor, change, (step - 1) * 24)
			Picture.Ask("GdipCreateImageAttributes", "Ptr*", &tint)
			Picture.Ask("GdipSetImageAttributesColorMatrix", "Ptr", tint, "Int", 0, "Int", 1, "Ptr", change, "Ptr", 0, "Int", 0)
		}
		Picture.Ask("GdipDrawImageRectRect", "Ptr", this.pencil, "Ptr", other.bitmap, "Float", x, "Float", y, "Float", w, "Float", h
			, "Float", fromX, "Float", fromY, "Float", fromW, "Float", fromH, "Int", 2, "Ptr", tint, "Ptr", 0, "Ptr", 0)
		if tint
			DllCall("gdiplus\GdipDisposeImageAttributes", "Ptr", tint)
	}

	; from here on only what falls inside this box is drawn. Without numbers: everything again
	Only(box*) => box.Length ? Picture.Ask("GdipSetClipRect", "Ptr", this.pencil, "Float", box[1], "Float", box[2], "Float", box[3], "Float", box[4], "Int", 0)
		: Picture.Ask("GdipResetClip", "Ptr", this.pencil)

	; writes text and returns its size {w, h}. style: font, size (in pixels), color, bold, italic, across and down ("start", "middle", "end"),
	; w and h (the box to stay in, 0 for no limit), wrap (true to go on at the next line), measure (true to write nothing)
	Text(text, x, y, style := {}) {
		has := (name, otherwise) => style.HasOwnProp(name) ? style.%name% : otherwise
		static sides := Map("start", 0, "middle", 1, "end", 2)
		letter := Picture.Letter(has("font", "Segoe UI"), has("size", 12), has("bold", false) + 2 * has("italic", false))
		Picture.Ask("GdipCreateStringFormat", "Int", has("wrap", false) ? 0x4000 : 0x5000, "UShort", 0, "Ptr*", &layout := 0)
		Picture.Ask("GdipSetStringFormatAlign", "Ptr", layout, "Int", sides[has("across", "start")])
		Picture.Ask("GdipSetStringFormatLineAlign", "Ptr", layout, "Int", sides[has("down", "start")])
		Picture.Ask("GdipSetTextRenderingHint", "Ptr", this.pencil, "Int", 4)
		box := Buffer(16), size := Buffer(16, 0), NumPut("Float", x, "Float", y, "Float", has("w", 0), "Float", has("h", 0), box)
		Picture.Ask("GdipMeasureString", "Ptr", this.pencil, "Str", text, "Int", -1, "Ptr", letter, "Ptr", box, "Ptr", layout, "Ptr", size, "Ptr", 0, "Ptr", 0)
		if !has("measure", false)
			this.With(has("color", 0xFFFFFFFF), (b) => Picture.Ask("GdipDrawString", "Ptr", this.pencil, "Str", text, "Int", -1, "Ptr", letter, "Ptr", box, "Ptr", layout, "Ptr", b))
		DllCall("gdiplus\GdipDeleteStringFormat", "Ptr", layout)
		return {w: NumGet(size, 8, "Float"), h: NumGet(size, 12, "Float")}
	}

	; ---- what the drawing needs ----

	; a paint that runs through colours. stops: [[place from 0 to 1, colour], ...], from the top to the bottom, or from left to right with across
	static Fade(x, y, w, h, stops, across := false) => {area: [x, y, w, h], stops: stops, across: across}

	With(paint, draw) {
		if IsObject(paint) {
			box := Buffer(16), count := paint.stops.Length, colors := Buffer(count * 4), places := Buffer(count * 4)
			NumPut("Float", paint.area[1], "Float", paint.area[2], "Float", paint.area[3], "Float", paint.area[4], box)
			for step, stop in paint.stops
				NumPut("Float", stop[1], places, (step - 1) * 4), NumPut("UInt", stop[2], colors, (step - 1) * 4)
			Picture.Ask("GdipCreateLineBrushFromRect", "Ptr", box, "UInt", 0, "UInt", 0, "Int", paint.across ? 0 : 1, "Int", 0, "Ptr*", &brush := 0)
			Picture.Ask("GdipSetLinePresetBlend", "Ptr", brush, "Ptr", colors, "Ptr", places, "Int", count)
		} else
			Picture.Ask("GdipCreateSolidFill", "UInt", paint, "Ptr*", &brush := 0)
		try draw(brush)
		finally DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush)
	}

	Pen(paint, thick, draw) {
		this.With(paint, Line)

		Line(brush) {
			Picture.Ask("GdipCreatePen2", "Ptr", brush, "Float", thick, "Int", 2, "Ptr*", &pen := 0)
			try draw(pen)
			finally DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
		}
	}

	static Points(points) {
		list := Buffer(points.Length * 8)
		for step, point in points
			NumPut("Float", point[1], "Float", point[2], list, (step - 1) * 8)
		return list
	}

	static RoundPath(x, y, w, h, corner, draw) {
		size := Min(corner * 2, w, h)
		this.Ask("GdipCreatePath", "Int", 0, "Ptr*", &path := 0)
		if size
			for step, at in [[x, y], [x + w - size, y], [x + w - size, y + h - size], [x, y + h - size]]
				this.Ask("GdipAddPathArc", "Ptr", path, "Float", at[1], "Float", at[2], "Float", size, "Float", size, "Float", 90 + 90 * step, "Float", 90)
		else
			this.Ask("GdipAddPathRectangle", "Ptr", path, "Float", x, "Float", y, "Float", w, "Float", h)
		this.Ask("GdipClosePathFigure", "Ptr", path)
		try draw(path)
		finally DllCall("gdiplus\GdipDeletePath", "Ptr", path)
	}

	; fonts are kept, as making one takes long
	static Letter(font, size, look) {
		static made := Map()
		if made.Has(key := font "|" size "|" look)
			return made[key]
		if DllCall("gdiplus\GdipCreateFontFamilyFromName", "Str", font, "Ptr", 0, "Ptr*", &family := 0)
			this.Ask("GdipGetGenericFontFamilySansSerif", "Ptr*", &family)
		this.Ask("GdipCreateFont", "Ptr", family, "Float", size, "Int", look, "Int", 2, "Ptr*", &letter := 0)
		DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", family)
		return made[key] := letter
	}

	static Encoder(ending) {
		static ids := Map("bmp", 0, "jpg", 1, "jpeg", 1, "gif", 2, "png", 6), kept := Map()
		if !ids.Has(ending := StrLower(ending))
			throw ValueError("Unknown kind of picture", -2, ending)
		if !kept.Has(ending)
			DllCall("ole32\CLSIDFromString", "Str", "{557CF40" ids[ending] "-1A04-11D3-9A73-0000F81EF32E}", "Ptr", kept[ending] := Buffer(16))
		return kept[ending]
	}

	static Quality(ending, quality) {
		static value := Buffer(4), list := 0
		if !(ending ~= "i)^jpe?g$")
			return 0
		if !list {
			list := Buffer(A_PtrSize + 24 + A_PtrSize, 0)
			NumPut("UInt", 1, list)
			DllCall("ole32\CLSIDFromString", "Str", "{1D5BE4B5-FA4A-452D-9CDD-5DB35105E7EB}", "Ptr", list.Ptr + A_PtrSize)
			NumPut("UInt", 1, "UInt", 4, "Ptr", value.Ptr, list, A_PtrSize + 16)
		}
		NumPut("UInt", quality, value)
		return list
	}

	; starts GDI+ the first time; it ends with the script
	static Begin() {
		static running := 0
		if running
			return
		DllCall("LoadLibrary", "Str", "gdiplus")
		start := Buffer(24, 0), NumPut("UInt", 1, start)
		if DllCall("gdiplus\GdiplusStartup", "UPtr*", &running, "Ptr", start, "Ptr", 0)
			throw Error("GDI+ did not start")
	}

	static Ask(name, rest*) {
		if (code := DllCall("gdiplus\" name, rest*))
			throw Error("Drawing failed: " name, -2, code)
	}
}
