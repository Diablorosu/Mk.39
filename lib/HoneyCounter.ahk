#Include "%A_LineFile%\..\Shot.ahk"
class HoneyCounter {
	static wide := 6, high := 9
	static digits := ["038720385583761175850167850168850167671175385682038730", "137820499820126820005820005820005820005820457964899998", "259730664682110295000394000682005940059500599544899998"
		, "269731464693010294013682038951012484100287764694369731", "002882006982028582174382481382797897677897000382000382", "399994496442582000596531355695000288200287854794379730"
		, "026962277463582010761210876973783377671058385585037841", "899999444696000382001840004820006710028600028500038400", "048841485583671175386372179971562485850168674586148841"
		, "159720585672860185860177586697146376000284354771269620"]
	static Read(shot, middle, top) {
		w := 140, h := 30, left := middle - 240, up := top + 6, light := [], count := 0, first := 0
		if (left < 0 || middle > shot.width || up + h > shot.height)
			return 0
		Loop h {
			row := [], sum := 0, y := up + A_Index - 1
			Loop w
				row.Push(value := this.Light(shot.Color(left + A_Index - 1, y))), sum += (value > 0.5)
			if (sum >= 10)
				light.Push(row)
			else if light.Length
				break
		}
		if (light.Length < 8 || light.Length > 24)
			return 0
		number := "", x := w, place := 0
		while (x >= 1) {
			if !this.Column(light, x) {
				x--
				continue
			}
			last := x
			while (x >= 1 && this.Column(light, x))
				x--
			if (Mod(++place, 4) = 0) {
				if (last - x > light.Length // 2)
					return 0
			}
			else if (last - x > light.Length || (digit := this.Digit(light, x + 1, last)) < 0)
				return 0
			else
				number := digit number
		}
		return (place && Mod(place, 4)) ? Integer(number) : 0
	}
	static Light(color) {
		red := color >> 16, green := color >> 8 & 255, blue := color & 255
		return (blue >= red + 10) ? 0 : Max(0, Min(1, (red * 0.3 + green * 0.6 + blue * 0.1 - 120) / 90))
	}
	static Column(light, x) {
		sum := 0
		for row in light
			sum += row[x]
		return sum > 0.6
	}
	static Digit(light, from, last) {
		seen := [], w := (last - from + 1) / this.wide, h := light.Length / this.high
		Loop this.high {
			y := (A_Index - 1) * h
			Loop this.wide
				seen.Push(this.Mean(light, from - 1 + (A_Index - 1) * w, y, w, h))
		}
		best := -1, least := 9
		for number, look in this.digits {
			away := 0
			for value in seen
				away += (value - SubStr(look, A_Index, 1) / 9) ** 2
			if (away < least)
				best := number - 1, least := away
		}
		return (least < 3.5) ? best : -1
	}
	static Mean(light, x, y, w, h) {
		sum := 0, row := Floor(y)
		while (row < y + h - 0.0001) {
			tall := Min(row + 1, y + h) - Max(row, y), column := Floor(x)
			while (column < x + w - 0.0001)
				sum += light[row + 1][column + 1] * tall * (Min(column + 1, x + w) - Max(column, x)), column++
			row++
		}
		return sum / (w * h)
	}
}
