class OwnHealth {
	static Empty() {
		if (!dm_GamePlace() || windowWidth < 300)
			return 0
		view := Gdip_BitmapFromScreen(windowX + windowWidth - 150 "|" windowY "|150|50")
		empty := !Gdip_LockBits(view, 0, 0, 150, 50, &stride, &pixels, &data, 1) && this.In(pixels, stride)
		try Gdip_UnlockBits(view, &data)
		Gdip_DisposeImage(view)
		return empty
	}
	static In(pixels, stride) {
		good := 0
		Loop 9 {
			x := 14 + A_Index * 13, middle := Bright(x, 20, &green)
			if green
				return 0
			good += Darkest(x, 6) < middle - 12 && Darkest(x, 25) < middle - 12
		}
		return good >= 7
		Bright(x, y, &green := 0) {
			c := NumGet(pixels + y * stride + x * 4, "UInt"), r := c >> 16 & 255, g := c >> 8 & 255, b := c & 255
			green := g > r + 40 && g > b + 40
			return Max(r, g, b) - Min(r, g, b) > 45 ? 0 : (r + g + b) / 3
		}
		Darkest(x, from) {
			least := 255
			Loop 9
				least := Min(least, Bright(x, from + A_Index - 1))
			return least
		}
	}
}
