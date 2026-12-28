; Diablo Macro - reads the boost time, such as (18:40), at the end of the first line of the Sticker Stack window
; Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.
; The letters are drawn a little differently than in the older pictures of the digits, so the closest digit is taken instead of
; an exact match. pBitmap: the window from the list of stickers on, 550 x 220. digits: Map of 0-9 to pictures. Returns seconds or 0
StackTime(pBitmap, digits)
{
	Gdip_GetImageDimensions(pBitmap, &w, &h)
	if (w < 540 || h < 45 || Gdip_LockBits(pBitmap, 0, 0, w, h, &stride, &scan, &data, 1))
		return 0
	Light(x, y) => NumGet(scan, y*stride + x*4, "UInt") >> 16 & 255 ; blue background, white letters: the red part tells them apart

	; first line of text in the right half
	top := bottom := 0, y := 15
	while (y < 45)
	{
		n := 0, x := 290
		while (x < 535)
			n += (Light(x, y) > 140), x++
		if n
			top := top || y, bottom := y
		else if top
			break
		y++
	}

	; its letters, from left to right
	letters := [], x := 290, start := 0
	while (top && x < 535)
	{
		ink := 0, y := top
		while (y <= bottom && !ink)
			ink := (Light(x, y) > 110), y++
		if (ink && !start)
			start := x
		else if (!ink && start)
			letters.Push([start, x - 1]), start := 0
		x++
	}

	; the last seven are ( 1 8 : 4 0 )
	text := "", n := letters.Length
	if (n >= 7 && letters[n-3][2] - letters[n-3][1] < 4)
		for i in [n-5, n-4, n-2, n-1]
		{
			low := 70, digit := "", middle := (letters[i][1] + letters[i][2] + 1)/2
			for name, picture in digits
			{
				if !IsInteger(name)
					continue
				Gdip_GetImageDimensions(picture, &pw, &ph)
				if Gdip_LockBits(picture, 0, 0, pw, ph, &pstride, &pscan, &pdata, 1)
					continue
				Loop 4
				{
					oy := top + A_Index - 2
					Loop 5
					{
						ox := Round(middle - pw/2) + A_Index - 3, sum := 0, y := 0
						while (y < ph)
						{
							x := 0
							while (x < pw)
								sum += Abs(Light(ox + x, oy + y) - (NumGet(pscan, y*pstride + x*4, "UInt") >> 16 & 255)), x++
							y++
						}
						if (sum/(pw*ph) < low)
							low := sum/(pw*ph), digit := name
					}
				}
				Gdip_UnlockBits(picture, &pdata)
			}
			text .= digit
		}
	Gdip_UnlockBits(pBitmap, &data)
	return (StrLen(text) = 4 && SubStr(text, 3) < 60) ? 60*SubStr(text, 1, 2) + SubStr(text, 3) : 0
}
