; Diablo Macro - how much of a picture has a certain colour
; Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.
; colors: array of 0xRRGGBB; top: the first row that counts. Looks at one pixel in every step x step square. Returns 0-100 (percent)
ColorShare(pBitmap, colors, variation := 4, step := 16, top := 0)
{
	Gdip_GetImageDimensions(pBitmap, &w, &h)
	if (!w || !h || Gdip_LockBits(pBitmap, 0, 0, w, h, &stride, &scan, &data, 1))
		return 0
	total := hits := 0, y := top + step // 2
	while (y < h)
	{
		x := step // 2
		while (x < w)
		{
			c := NumGet(scan, y * stride + x * 4, "UInt"), r := c >> 16 & 255, g := c >> 8 & 255, b := c & 255, total++
			for v in colors
				if (Abs(r - (v >> 16 & 255)) <= variation && Abs(g - (v >> 8 & 255)) <= variation && Abs(b - (v & 255)) <= variation)
				{
					hits++
					break
				}
			x += step
		}
		y += step
	}
	Gdip_UnlockBits(pBitmap, &data)
	return total ? 100 * hits / total : 0
}
