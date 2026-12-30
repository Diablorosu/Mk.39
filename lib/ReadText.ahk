class WinPart {
	__New(pointer := 0) => this.Ptr := pointer
	__Delete() => this.Ptr ? ObjRelease(this.Ptr) : 0
	Get(nr, arguments*) => WinPart(this.Out(nr, arguments, "Ptr"))
	Number(nr, arguments*) => this.Out(nr, arguments, "UInt")
	Out(nr, arguments, kind) {
		room := Buffer(8, 0), arguments.Push("Ptr", room), ComCall(nr, this, arguments*)
		return NumGet(room, kind)
	}
	Words(nr) {
		ComCall(nr, this, "Ptr*", &text := 0)
		words := StrGet(DllCall("combase\WindowsGetStringRawBuffer", "Ptr", text, "Ptr", 0, "Ptr"), "UTF-16"), DllCall("combase\WindowsDeleteString", "Ptr", text)
		return words
	}
	Each() {
		all := []
		Loop this.Number(7)
			all.Push(this.Get(6, "UInt", A_Index - 1))
		return all
	}
	Finished() {
		state := ComObjQuery(this, "{00000036-0000-0000-C000-000000000046}"), limit := A_TickCount + 5000
		while (ComCall(7, state, "Int*", &how := 0), how = 0) {
			if (A_TickCount > limit)
				throw TimeoutError("Windows takes too long to read the text")
			Sleep 10
		}
		if (how != 1)
			throw Error("Windows couldn't read the text (" how ")")
		return this.Get(8)
	}
	static Named(name, id) {
		key := Buffer(16), DllCall("ole32\IIDFromString", "Str", id, "Ptr", key, "HRESULT"), text := this.Text(name)
		try DllCall("combase\RoGetActivationFactory", "Ptr", text, "Ptr", key, "Ptr*", &made := 0, "HRESULT")
		finally DllCall("combase\WindowsDeleteString", "Ptr", text)
		return WinPart(made)
	}
	static Text(words) => (DllCall("combase\WindowsCreateString", "Str", words, "UInt", StrLen(words), "Ptr*", &made := 0, "HRESULT"), made)
}
class dm_Ocr {
	static reader := 0, Error := "", LastError := "", largest := 2600
	static Ready() {
		if (!this.reader && this.Error = "")
			try this.Begin()
			catch as e
				this.Error := e.Message
		return !!this.reader
	}
	static Begin() {
		this.bytes := WinPart.Named("Windows.Security.Cryptography.CryptographicBuffer", "{320B7E22-3CB0-4CDF-8663-1D28910065EB}")
		this.pictures := WinPart.Named("Windows.Graphics.Imaging.SoftwareBitmap", "{DF0385DB-672F-4A9D-806E-C2442F343E86}")
		readers := WinPart.Named("Windows.Media.Ocr.OcrEngine", "{5BFFA85A-3384-3540-9940-699120D428A8}"), this.largest := readers.Number(6)
		languages := WinPart.Named("Windows.Globalization.Language", "{9B0252AC-0C27-44F8-B792-9793FB66C63E}")
		made := 0
		for name in ["en-US", "en-GB", "en"] {
			text := WinPart.Text(name), language := languages.Get(6, "Ptr", text), DllCall("combase\WindowsDeleteString", "Ptr", text)
			if (readers.Number(8, "Ptr", language) & 255) && (made := readers.Get(9, "Ptr", language)).Ptr
				break
		}
		if !(made && made.Ptr)
			made := readers.Get(10)
		if !made.Ptr
			throw Error("Windows has no language for reading text")
		this.reader := made
	}
	static Lines(view, zoom := 2) {
		found := []
		if (!this.Ready() || view <= 0)
			return found
		Gdip_GetImageDimensions(view, &w, &h)
		if (w < 1 || h < 1)
			return found
		zoom := Min(zoom, this.largest / w, this.largest / h)
		try {
			result := this.reader.Get(6, "Ptr", this.Hand(view, w, h, Max(1, Round(w * zoom)), Max(1, Round(h * zoom)))).Finished()
			for line in result.Get(6).Each() {
				left := up := 1e6, right := down := 0, place := Buffer(16)
				for word in line.Get(6).Each() {
					ComCall(6, word, "Ptr", place)
					x := NumGet(place, "Float"), y := NumGet(place, 4, "Float"), left := Min(left, x), up := Min(up, y)
					right := Max(right, x + NumGet(place, 8, "Float")), down := Max(down, y + NumGet(place, 12, "Float"))
				}
				found.Push({text: line.Words(7), x: Round(left / zoom), y: Round(up / zoom), w: Round((right - left) / zoom), h: Round((down - up) / zoom)})
			}
		}
		catch as e
			this.LastError := e.Message
		return found
	}
	static Text(view, zoom := 2) {
		all := ""
		for line in this.Lines(view, zoom)
			all .= " " line.text
		return SubStr(all, 2)
	}
	static Hand(view, w, h, wide, tall) {
		large := Gdip_CreateBitmap(wide, tall), pen := Gdip_GraphicsFromImage(large), Gdip_SetInterpolationMode(pen, 7)
		Gdip_GraphicsClear(pen, 0xFF000000), Gdip_DrawImage(pen, view, 0, 0, wide, tall, 0, 0, w, h), Gdip_DeleteGraphics(pen)
		dots := LockedPicture(large)
		try return this.pictures.Get(9, "Ptr", this.bytes.Get(9, "UInt", wide * tall * 4, "Ptr", dots.pixels), "Int", 87, "Int", wide, "Int", tall)
		finally {
			dots := 0
			Gdip_DisposeImage(large)
		}
	}
}
dm_Letters(text) {
	text := StrLower(text)
	for wrong, right in Map("0", "o", "1", "i", "l", "i")
		text := StrReplace(text, wrong, right)
	return RegExReplace(text, "[^a-z]")
}
