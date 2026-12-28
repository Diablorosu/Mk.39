; Diablo Macro - finds the box that asks how much food a bee gets. Used by the macro (dm_Feed) and the Bitterberry Auto-Feeder
; Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.
; the box "How many ... will you feed to ... Bee?" in the middle of the game: x is the left side of its green Feed button and y the middle, on the screen.
; By its colours, because Roblox now draws the word Feed too differently from bitmaps["feed"]
dm_FeedBox(&x, &y)
{
	if !GetRobloxClientPos()
		return 0
	left := windowX+windowWidth//2-300, top := windowY+windowHeight//2-250
	pBMScreen := Gdip_BitmapFromScreen(left "|" top "|600|500")
	if (found := dm_FeedBoxIn(pBMScreen, &x, &y))
		x += left, y += top
	Gdip_DisposeImage(pBMScreen)
	return found
}
; a green button with a red one (Cancel) below it, both on light blue
dm_FeedBoxIn(pBitmap, &x, &y)
{
	x := y := 0, Gdip_GetImageDimensions(pBitmap, &w, &h)
	if Gdip_LockBits(pBitmap, 0, 0, w, h, &stride, &scan, &data, 1)
		return 0
	Loop w//6
	{
		col := 6*(A_Index-1), green := red := gap := 0
		Loop h//3
		{
			row := 3*(A_Index-1), c := Color(col, row)
			if (c = "green")
				(gap || red) ? (green := 1, gap := red := 0) : green++, last := gap ? last : row
			else if (green < 7)
				green := 0
			else if (c = "red")
				red++
			else if red
				green := red := gap := 0
			else if (++gap > 15)
				green := gap := 0
			if (red >= 7)
			{
				Loop 10 ; the light blue to the left of the button
					if ((col >= 3*A_Index) && (Color(col-3*A_Index, last) = "blue"))
					{
						x := col, y := last-3*(green-1)//2
						break 3
					}
				break
			}
		}
	}
	Gdip_UnlockBits(pBitmap, &data)
	return x ? 1 : 0

	Color(px, py)
	{
		c := NumGet(scan, py*stride + 4*px, "UInt"), r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
		return (g > 90 && g < 160 && r < 70 && b < 80) ? "green" : (r > 160 && g < 75 && b < 75) ? "red" : (b > 215 && g > 95 && g < 165 && r < 95) ? "blue" : ""
	}
}
