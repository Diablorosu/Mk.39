#Include "BuffNumber.ahk"

pToken := Gdip_Startup()

; bitmaps for buff identification
(bitmaps := Map()).CaseSense := 0
bitmaps["pBMHastePlus"] := Gdip_CreateBitmap(20,1)
pGraphics := Gdip_GraphicsFromImage(bitmaps["pBMHastePlus"]), Gdip_GraphicsClear(pGraphics, 0xffeddb4c), Gdip_DeleteGraphics(pGraphics)
bitmaps["pBMOil"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABQAAAABBAMAAAAsvJMWAAAALVBMVEVKRDlNRjlXTTpgVDtwXjhzXzV5ZDaDaziefjutiT3Gm0LWp0XsuEv8xE/+xlCsCySdAAAAFklEQVR4AQELAPT/AO7bl1MQACRorO4cdQTqnFFEXAAAAABJRU5ErkJggg==")
bitmaps["pBMSmoothie"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABgAAAABBAMAAAA2gHOYAAAAMFBMVEVKRDlKRTlYTjpjVjtvXjh1YDV2YTV5YzeNcjmkgzywiz3PokTotUr0vk36w0/+xlDRVtQJAAAAGElEQVR4AQENAPL/AP7JcxAAAAACRWir3x4xBISoIvpcAAAAAElFTkSuQmCC")
bitmaps["pBMBearBrown"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAAwAAAABBAMAAAAYxVIKAAAAD1BMVEUwLi1STEihfVWzpZbQvKTt7OCuAAAAEklEQVR4AQEHAPj/ACJDEAE0IgLvAM1oKEJeAAAAAElFTkSuQmCC")
bitmaps["pBMBearBlack"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAFVBMVEUwLi1TTD9lbHNmbXN5enW5oXHQuYJDhTsuAAAAE0lEQVR4AQEIAPf/ACNGUQAVZDIFbwFmjB55HwAAAABJRU5ErkJggg==")
bitmaps["pBMBearPanda"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABAAAAABBAMAAAAlVzNsAAAAGFBMVEUwLi1VU1G9u7m/vLXAvbbPzcXg3dfq6OXkYMPeAAAAFElEQVR4AQEJAPb/AENWchABJ2U0CO4B3TmcTKkAAAAASUVORK5CYII=")
bitmaps["pBMBearPolar"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAElBMVEUwLi1JSUqOlZy0vMbY2dnc3NtuftTJAAAAE0lEQVR4AQEIAPf/AFVDIQASNFUFhQFVdZ1AegAAAABJRU5ErkJggg==")
bitmaps["pBMBearGummy"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAFVBMVEWYprGDrKWisd+hst+ctNtFyJ4xz5uqDngAAAAAE0lEQVR4AQEIAPf/ACNAFWZRBDIFqwFmOuySwwAAAABJRU5ErkJggg==")
bitmaps["pBMBearScience"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAAA4AAAABBAMAAAAcMII3AAAAFVBMVEUwLi1TTD+zjUy0jky8l1W5oXHevny+g95vAAAAE0lEQVR4AQEIAPf/ACNGUQAVZDIFbwFmjB55HwAAAABJRU5ErkJggg==")
bitmaps["pBMBearMother"] := Gdip_BitmapFromBase64("iVBORw0KGgoAAAANSUhEUgAAABAAAAABBAMAAAAlVzNsAAAAJFBMVEVBNRlDNxtTRid8b0avoG69r22+sG7Qw4PRw4Te0Jbk153m2Z5VNHxxAAAAFElEQVR4AQEJAPb/AFVouTECSnZVDPsCv+2QpmwAAAAASUVORK5CYII=")

offsetY := 0
LookTime := AwayTime := 0 ; seconds that AiWalk.ahk spent looking during a walk (the keys stay down), and away from the path to fetch a token

Walk(n, hasteCap:=0, watch:=0)
{
	;hasteCap values > 0 will cause all haste values lower than it to be treated as no haste but haste values above it will be treated as the cap value.
	;In otherwords, no haste compensation up to the cap and then 100% compensation after that.
	;watch: a function that is given the tiles done so far and returns 1 to stop
	static freq := 0, init := DllCall("QueryPerformanceFrequency", "Int64*", &freq) ; obtain frequency on first execution

	global LookTime, AwayTime
	d := freq // 8, l := n * freq * 4, LookTime := AwayTime := 0 ; 4 studs in a tile

	d += (v := DetectMovespeed(&s, &f, hasteCap)) * Max(0, f - s - AwayTime * freq), last := f, AwayTime := 0
	while (d < l)
	{
		; rest between readings instead of reading the screen without a break. The last 30 ms are read continuously, to stop on the spot
		if ((left := (l - d) / v * 1000 / freq) > 30)
		{
			; how long this takes is measured anyway, so it needn't be exact to the microsecond, which would keep the processor busy
			DllCall("Winmm.dll\timeBeginPeriod", "UInt", 1), DllCall("Sleep", "UInt", Ceil(Min(10, left - 30))), DllCall("Winmm.dll\timeEndPeriod", "UInt", 1)
		}
		prev := v, v := DetectMovespeed(&s, &f, hasteCap)
		; a token can be fetched at any moment, also in the middle of the reading: that time is taken off exactly
		time := Max(0, f - last - AwayTime * freq), last := f
		if (time > freq // 10 + LookTime * freq) ; the walk was paused, or the PC stalled: only count the reading itself
			time := Max(0, Min(time, f - s - AwayTime * freq)) + LookTime * freq ; and the look for tokens, as the keys were down meanwhile
		LookTime := AwayTime := 0
		d += (prev + v) / 2 * time
		if (watch && watch(d / freq / 4))
			return
	}
}

DetectMovespeed(&s, &f, hasteCap:=0)
{
	DllCall("QueryPerformanceCounter", "Int64*", &s := 0)
	
	global hasty_guard, gifted_hasty, base_movespeed, bitmaps, offsetY
	
	; check roblox window exists
	GetRobloxClientPos()
	if (windowWidth = 0)
		return (DllCall("QueryPerformanceCounter", "Int64*", &f := 0), 10000000) ; large number to break walk loop
	
	; get screen bitmap of buff area from client window. The picture is kept and drawn over each time, and GDI+ reads it in place
	static width := 0, chdc := 0, hbm := 0, obm := 0, pBMArea := 0, bits := 0
	if (windowWidth != width)
	{
		if width
			Gdip_DisposeImage(pBMArea), SelectObject(chdc, obm), DeleteObject(hbm), DeleteDC(chdc)
		width := windowWidth, chdc := CreateCompatibleDC()
		info := Buffer(40, 0), NumPut("UInt", 40, "Int", width, "Int", -30, "UShort", 1, "UShort", 32, info) ; negative height: top row first
		hbm := DllCall("CreateDIBSection", "Ptr", chdc, "Ptr", info, "UInt", 0, "Ptr*", &bits, "Ptr", 0, "UInt", 0, "Ptr"), obm := SelectObject(chdc, hbm)
		DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", width, "Int", 30, "Int", width * 4, "Int", 0x22009, "Ptr", bits, "Ptr*", &pBMArea := 0)
	}
	hhdc := GetDC()
	BitBlt(chdc, 0, 0, windowWidth, 30, hhdc, windowX, windowY+offsetY+48)
	ReleaseDC(hhdc)
	DllCall("GdiFlush") ; the drawing must be finished before the pixels are read
	
	haste := ReadHaste(bits, windowWidth, &coconut_haste)
	
	; find other movespeed affecting buffs (haste+, bear, oil, super smoothie)
	haste_plus := (Gdip_ImageSearch(pBMArea, bitmaps["pBMHastePlus"], , , 25, , 27, , , 2) = 1) ; SearchDirection 2 is faster for on/off
	oil := (Gdip_ImageSearch(pBMArea, bitmaps["pBMOil"], , , 25, , 27, 4, , 2) = 1)
	smoothie := (Gdip_ImageSearch(pBMArea, bitmaps["pBMSmoothie"], , , 25, , 27, 4, , 2) = 1)
	bear := 0
	for v in ["Brown","Black","Panda","Polar","Gummy","Science","Mother"]
	{
		if (Gdip_ImageSearch(pBMArea, bitmaps["pBMBear" v], , , 25, , 27, 8, , 2) = 1)
		{
			bear := 1
			break
		}
	}
	; use movespeed formula on obtained values
	v := ((base_movespeed + (coconut_haste ? 10 : 0) + (bear ? 4 : 0)) * (hasty_guard ? 1.1 : 1) * (gifted_hasty ? 1.15 : 1) * (1 + max(0, haste-hasteCap)*0.1) * (haste_plus ? 2 : 1) * (oil ? 1.2 : 1) * (smoothie ? 1.25 : 1))
	
	return (DllCall("QueryPerformanceCounter", "Int64*", &f := 0), v)
}

/*
Reads how many times Haste is active from the row of buff icons. Returns 0 (no Haste) to 10; coconut: 1 if Coconut Haste is active as well.
	bits: the picture of the buff row, 30 rows of 32-bit pixels, from the top; width: pixels per row

The icons are 38 pixels wide. The lower part of the Haste icon is filled with 0xF0F0F0 for the time that is left, so its bottom row is
always one line of that colour. The Melody icon has the same background, but a black note where the running figure is grey.
Written for Diablo Macro on 2026-12-24.
*/
ReadHaste(bits, width, &coconut)
{
	static last := 0, seen := 0

	coconut := 0, x := 0, icon := 0
	Loop 2
	{
		if !(next := FindIcon(&x, &bottom))
			break
		if icon
			coconut := 1
		else
			icon := 1, haste := Stack(x, bottom)
		x += 38
	}
	if !icon ; an icon that grows for a moment, as a new one does, isn't recognised: go on with the last reading
		return (A_TickCount - seen < 500) ? last : (last := 0)
	seen := A_TickCount
	return last := haste

	Bright(x, y) => (p := NumGet(bits, (y*width + x)*4, "UInt"), ((p>>16 & 255) + (p>>8 & 255) + (p & 255)) // 3)

	; the next Haste icon from x on; bottom: its last row
	FindIcon(&x, &bottom)
	{
		at := x + 16
		while (at < width - 38)
		{
			Loop 9
			{
				y := 30 - A_Index
				if ((NumGet(bits, (y*width + at)*4, "UInt") & 0xFFFFFF) != 0xF0F0F0)
					continue
				left := at, right := at
				while (left > x && (NumGet(bits, (y*width + left - 1)*4, "UInt") & 0xFFFFFF) = 0xF0F0F0)
					left--
				while (right < width - 1 && right - left < 37 && (NumGet(bits, (y*width + right + 1)*4, "UInt") & 0xFFFFFF) = 0xF0F0F0)
					right++
				if (right - left < 37)
					continue
				figure := (Bright(left + 8, y - 10) + Bright(left + 9, y - 10) + Bright(left + 10, y - 10) + Bright(left + 11, y - 10)) // 4
				if (figure > 75 && figure < 170)
					return (x := left, bottom := y, 1)
				x := left + 38, at := x ; Melody: look on behind it
				break
			}
			at += 16
		}
		return 0
	}

	Stack(x, bottom)
	{
		number := [], dark := 0
		Loop 14
		{
			y := bottom - 16 + A_Index
			Loop 10
				number.Push(v := Bright(x + 25 + A_Index, y)), dark += (v < 60)
		}
		if (last > 1 && MatchBuffDigit(number, last) > 0.97)
			return last
		return FindBuffDigit(number) || ((dark < 10 || !last) ? 1 : last) ; no number: once
	}
}
