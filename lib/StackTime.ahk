StackTime(picture_) {
	static digits := 0
	if !digits {
		digits := Map()
		Loop 10 {
			one := LockedPicture(made := GamePictures.Word("digit " A_Index - 1)[1])
			digits[A_Index - 1] := Squeeze(one, 0, 0, one.width - 1, one.height - 1), one := 0
		}
	}
	area := LockedPicture(picture_)
	if (!area.pixels || area.width < 540 || area.height < 45)
		return 0
	top := bottom := 0
	Loop 31 {
		y := 14 + A_Index, ink := 0
		Loop 245
			ink += Light(area, 289 + A_Index, y) > 140
		if ink
			top := top || y, bottom := y
		else if top
			break
	}
	if !top
		return 0
	letters := [], start := 0
	Loop 246 {
		x := 289 + A_Index, ink := 0
		if (A_Index < 246)
			Loop bottom - top + 1
				ink := ink || Light(area, x, top + A_Index - 1) > 110
		if (ink && !start)
			start := x
		else if (!ink && start)
			letters.Push([start, x - 1]), start := 0
	}
	n := letters.Length, text := ""
	if (n < 7 || letters[n - 3][2] - letters[n - 3][1] > 3)
		return 0
	for i in [n - 5, n - 4, n - 2, n - 1] {
		high := top, low := bottom
		while (high < low && !Row(high, letters[i]))
			high++
		while (low > high && !Row(low, letters[i]))
			low--
		if (letters[i][2] - letters[i][1] < (low - high + 1) * 0.42) {
			text .= 1
			continue
		}
		seen := Squeeze(area, letters[i][1], high, letters[i][2], low), best := 4200, digit := ""
		for number, look in digits {
			off := 0
			for k, value in look
				off += Abs(value - seen[k])
			if (number != 1 && off < best)
				best := off, digit := number
		}
		text .= digit
	}
	return (StrLen(text) = 4 && SubStr(text, 3) < 60) ? 60 * SubStr(text, 1, 2) + SubStr(text, 3) : 0
	Row(y, letter) {
		Loop letter[2] - letter[1] + 1
			if (Light(area, letter[1] + A_Index - 1, y) > 140)
				return 1
		return 0
	}
	Light(one, x, y) => NumGet(one.pixels, y * one.stride + x * 4, "UInt") >> 16 & 255
	Squeeze(one, left, up, right, down) {
		fields := [], w := right - left + 1, h := down - up + 1
		Loop 9 {
			r := A_Index - 1
			Loop 6 {
				c := A_Index - 1, sum := 0
				for part in [[0.25, 0.25], [0.75, 0.25], [0.25, 0.75], [0.75, 0.75]]
					sum += Light(one, left + Floor((c + part[1]) * w / 6), up + Floor((r + part[2]) * h / 9))
				fields.Push(sum // 4)
			}
		}
		return fields
	}
}
