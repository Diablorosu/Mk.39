; How full the bag is, read from the bar at the top of the game. The filled part is a solid colour that runs from green to red; behind the
; rest of the bar the world shines through. So the length of the solid part is the answer, and its colour has to agree with that length.
; Measured in 128 pictures of our own game.
class BagBar {
	static left := 59, width := 220 ; where it begins, counted from the middle of the game, and how long it is
	static row := 5 ; the first of three rows above the letters, counted from the top offset

	; shot: anything with Color(x, y); middle and top: the middle of the game and the top offset in it. Returns 0 to 100 in steps of 5
	static Read(shot, middle, top) {
		start := this.Mix(shot, middle + this.left + 3, top)
		if (Max(start*) - Min(start*) < 60) ; grey or white: nothing in it yet
			return 0
		length := gap := 0
		Loop this.width {
			color := this.Mix(shot, middle + this.left + A_Index - 1, top)
			if (Abs(color[1] - start[1]) < 40 && Abs(color[2] - start[2]) < 40 && Abs(color[3] - start[3]) < 40)
				length := A_Index, gap := 0
			else if (A_Index > 4 && ++gap > 2) ; a sparkle may cover two dots
				break
		}
		part := length / this.width, due := this.ColorAt(part)
		if (Abs(start[1] - due[1]) > 35 || Abs(start[2] - due[2]) > 35)
			return 0
		return (part > 0.985) ? 100 : Floor(part * 20 + 0.1) * 5
	}

	; red and green of the filled part when that much is in the bag
	static ColorAt(part) => [62 + 185 * part ** 2, 255 * (1 - part ** 2.2)]

	; the middle one of three rows, for each of red, green and blue
	static Mix(shot, x, top) {
		a := shot.Color(x, top + this.row), b := shot.Color(x, top + this.row + 1), c := shot.Color(x, top + this.row + 2), out := []
		for shift in [16, 8, 0] {
			one := (a >> shift) & 255, two := (b >> shift) & 255, three := (c >> shift) & 255
			out.Push(Max(Min(one, two), Min(Max(one, two), three)))
		}
		return out
	}
}
