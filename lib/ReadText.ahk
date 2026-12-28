; Diablo Macro - reads text on the screen with the text recognition that is built into Windows 10 and 11
; Copyright (C) 2026 D. Licensed under the GNU GPL v3 or later, see LICENSE.md. The calls to Windows follow the ocr() function by
; malcev and teadrinker that Natro Macro uses in its mutation tool.
class dm_Ocr
{
	static Engine := 0, Error := "", Statics := Map()

	; is there a language that Windows can read? The reason is in Error when there isn't
	static Ready()
	{
		if (this.Engine || this.Error)
			return !!this.Engine
		try
		{
			this.Statics["decoder"] := this.Class("Windows.Graphics.Imaging.BitmapDecoder", "{438CCB26-BCEF-4E95-BAD6-23A822E58D01}")
			ocr := this.Class("Windows.Media.Ocr.OcrEngine", "{5BFFA85A-3384-3540-9940-699120D428A8}")
			languages := this.Class("Windows.Globalization.Language", "{9B0252AC-0C27-44F8-B792-9793FB66C63E}")
			ComCall(6, ocr, "UInt*", &size := 0), this.MaxSize := size
			for name in ["en-US", "en-GB"] ; the game is in English
			{
				h := this.HString(name), ComCall(6, languages, "Ptr", h, "Ptr*", &language := 0), DllCall("Combase\WindowsDeleteString", "Ptr", h)
				ComCall(8, ocr, "Ptr", language, "Int*", &known := 0)
				if known
					ComCall(9, ocr, "Ptr", language, "Ptr*", &engine := 0), this.Engine := engine
				ObjRelease(language)
				if this.Engine
					return 1
			}
			ComCall(10, ocr, "Ptr*", &engine := 0), this.Engine := engine ; the languages of this Windows account
			if !this.Engine
				this.Error := "Windows has no language for text recognition"
		}
		catch as e
			this.Error := e.Message
		return !!this.Engine
	}

	; the lines of text in a picture: an array of {text, x, y, w, h} in pixels of that picture. zoom makes small letters easier to read
	static Lines(pBitmap, zoom := 2)
	{
		lines := []
		if !this.Ready()
			return lines
		Gdip_GetImageDimensions(pBitmap, &w, &h)
		if !(w && h) ; no picture, such as while the game's window is gone
			return lines
		zoom := Min(zoom, this.MaxSize / w, this.MaxSize / h)
		pBig := Gdip_CreateBitmap(Round(w*zoom), Round(h*zoom)), g := Gdip_GraphicsFromImage(pBig), Gdip_SetInterpolationMode(g, 7)
		Gdip_DrawImage(g, pBitmap, 0, 0, Round(w*zoom), Round(h*zoom), 0, 0, w, h), Gdip_DeleteGraphics(g)
		stream := this.Stream(pBig), Gdip_DisposeImage(pBig)
		decoder := picture := result := list := 0
		try
		{
			ComCall(14, this.Statics["decoder"], "Ptr", stream, "Ptr*", &decoder := 0), decoder := this.Wait(decoder)
			frame := ComObjQuery(decoder, "{FE287C9A-420C-4963-87AD-691436E08383}")
			ComCall(6, frame, "Ptr*", &picture := 0), picture := this.Wait(picture)
			ComCall(6, this.Engine, "Ptr", picture, "Ptr*", &result := 0), result := this.Wait(result)
			ComCall(6, result, "Ptr*", &list := 0), ComCall(7, list, "Int*", &count := 0)
			Loop count
			{
				ComCall(6, list, "Int", A_Index-1, "Ptr*", &line := 0)
				ComCall(7, line, "Ptr*", &h := 0)
				text := StrGet(DllCall("Combase\WindowsGetStringRawBuffer", "Ptr", h, "UInt*", &length := 0, "Ptr"), "UTF-16")
				DllCall("Combase\WindowsDeleteString", "Ptr", h)
				ComCall(6, line, "Ptr*", &words := 0), ComCall(7, words, "Int*", &n := 0)
				x1 := y1 := 1e9, x2 := y2 := 0
				Loop n
				{
					ComCall(6, words, "Int", A_Index-1, "Ptr*", &word := 0)
					ComCall(6, word, "Ptr", rect := Buffer(16)), ObjRelease(word)
					x1 := Min(x1, l := NumGet(rect, 0, "Float")), y1 := Min(y1, t := NumGet(rect, 4, "Float"))
					x2 := Max(x2, l + NumGet(rect, 8, "Float")), y2 := Max(y2, t + NumGet(rect, 12, "Float"))
				}
				ObjRelease(words), ObjRelease(line)
				lines.Push({text: text, x: Round(x1/zoom), y: Round(y1/zoom), w: Round((x2-x1)/zoom), h: Round((y2-y1)/zoom)})
			}
		}
		catch as e
			this.LastError := e.Message
		if picture
			try ComCall(6, ComObjQuery(picture, "{30D5A829-7FA4-4026-83BB-D75BAE4EA99E}")) ; Close
		for p in [list, result, picture, decoder, stream]
			if p
				ObjRelease(p)
		return lines
	}
	; all of it on one line
	static Text(pBitmap, zoom := 2)
	{
		text := ""
		for line in this.Lines(pBitmap, zoom)
			text .= (text = "" ? "" : " ") line.text
		return text
	}
	static LastError := "", MaxSize := 2600

	static Class(name, interface)
	{
		h := this.HString(name), DllCall("ole32\CLSIDFromString", "WStr", interface, "Ptr", id := Buffer(16))
		result := DllCall("Combase\RoGetActivationFactory", "Ptr", h, "Ptr", id, "Ptr*", &p := 0, "UInt")
		DllCall("Combase\WindowsDeleteString", "Ptr", h)
		if result
			throw OSError(result)
		return p
	}
	static HString(text) => (DllCall("Combase\WindowsCreateString", "WStr", text, "UInt", StrLen(text), "Ptr*", &h := 0), h)
	static Stream(pBitmap)
	{
		static id := 0
		if !id
			DllCall("ole32\CLSIDFromString", "WStr", "{905A0FE1-BC53-11DF-8C49-001E4FC686DA}", "Ptr", id := Buffer(16)) ; IRandomAccessStream
		DllCall("ole32\CreateStreamOnHGlobal", "Ptr", 0, "Int", 1, "Ptr*", &memory := 0)
		DllCall("ole32\CLSIDFromString", "WStr", "{557CF406-1A04-11D3-9A73-0000F81EF32E}", "Ptr", png := Buffer(16)) ; png
		DllCall("gdiplus\GdipSaveImageToStream", "Ptr", pBitmap, "Ptr", memory, "Ptr", png, "Ptr", 0)
		DllCall("ShCore\CreateRandomAccessStreamOverStream", "Ptr", memory, "UInt", 0, "Ptr", id, "Ptr*", &stream := 0)
		ObjRelease(memory)
		return stream
	}
	; the result of something Windows does in the background, 0 if it takes more than 5 seconds
	static Wait(p)
	{
		info := ComObjQuery(p, "{00000036-0000-0000-C000-000000000046}"), start := A_TickCount
		Loop
		{
			ComCall(7, info, "UInt*", &status := 0)
			if (status = 1)
				break
			if (status || A_TickCount - start > 5000)
			{
				ObjRelease(p)
				throw Error("Text recognition failed, status " status)
			}
			Sleep 10
		}
		ComCall(8, p, "Ptr*", &result := 0), ObjRelease(p)
		return result
	}
}
; only the letters, so that spaces, accents and signs that were read wrong don't matter. 0 and O look the same, and so do 1, l and I
dm_Letters(text) => RegExReplace(StrReplace(StrReplace(StrReplace(StrLower(text), "0", "o"), "1", "i"), "l", "i"), "[^a-z]")
