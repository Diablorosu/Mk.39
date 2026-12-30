class BagBar {
	static left := 59, width := 220
	static row := 5
	static Read(shot, middle, top) {
		start := this.Mix(shot, middle + this.left + 3, top)
		if (Max(start*) - Min(start*) < 60)
			return 0
		length := gap := 0
		Loop this.width {
			color := this.Mix(shot, middle + this.left + A_Index - 1, top)
			if (Abs(color[1] - start[1]) < 40 && Abs(color[2] - start[2]) < 40 && Abs(color[3] - start[3]) < 40)
				length := A_Index, gap := 0
			else if (A_Index > 4 && ++gap > 2)
				break
		}
		part := length / this.width, due := this.ColorAt(part)
		if (Abs(start[1] - due[1]) > 35 || Abs(start[2] - due[2]) > 35)
			return 0
		return (part > 0.985) ? 100 : Floor(part * 20 + 0.1) * 5
	}
	static ColorAt(part) => [62 + 185 * part ** 2, 255 * (1 - part ** 2.2)]
	static Mix(shot, x, top) {
		a := shot.Color(x, top + this.row), b := shot.Color(x, top + this.row + 1), c := shot.Color(x, top + this.row + 2), out := []
		for shift in [16, 8, 0] {
			one := (a >> shift) & 255, two := (b >> shift) & 255, three := (c >> shift) & 255
			out.Push(Max(Min(one, two), Min(Max(one, two), three)))
		}
		return out
	}
}
