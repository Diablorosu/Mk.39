dm_AmuletBox(pBitmap, &x, &y, &xReplace)
{
	x := y := xReplace := 0, Gdip_GetImageDimensions(pBitmap, &w, &h)
	if Gdip_LockBits(pBitmap, 0, 0, w, h, &stride, &scan, &data, 1)
		return 0
	first := 0
	Loop h//3
	{
		row := 3*(A_Index-1), red := yellow := green := 0
		Loop w//4
		{
			col := 4*(A_Index-1), c := Color(col, row)
			if (c = "red")
				(yellow || green) ? (red := 1, yellow := green := 0) : red++
			else if (c = "green" && red >= 20 && yellow)
				green++
			else if (green >= 18)
				break
			else if (red >= 20 && !green && yellow < 14 && (c = "yellow" || c = ""))
				yellow += (c = "yellow") ? 1 : 0.1
			else
				red := yellow := green := 0
		}
		if (green >= 18 && yellow >= 2)
		{
			if !first
				first := row, xReplace := col - 2*green, x := col - 4*Round(green + yellow + red/2) - 4
			last := row
		}
		else if (first && row - last > 60)
			break
	}
	Gdip_UnlockBits(pBitmap, &data)
	if (!first || last - first < 12 || last - first > 100)
		return x := y := xReplace := 0
	y := (first + last)//2
	return 1
	Color(px, py)
	{
		c := NumGet(scan, py*stride + 4*px, "UInt"), r := (c >> 16) & 0xFF, g := (c >> 8) & 0xFF, b := c & 0xFF
		return (r > 160 && g < 90 && b < 80) ? "red" : (g > 90 && g < 160 && r < 80 && b < 90) ? "green" : (r > 225 && g > 190 && b < 160) ? "yellow" : ""
	}
}
