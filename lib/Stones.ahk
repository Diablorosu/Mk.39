; the stones over the lava before the Commando Chick. Runs inside a walk.
class Stones {
	static view := 0
	static Look() {
		dm_GamePlace(), w := windowWidth, h := windowHeight
		if (!this.view || this.view.width != w || this.view.height != h)
			this.view := Shot(w, h)
		this.view.Take(windowX, windowY)
	}
	static Olive(x, y) {
		; how bright a stone is there; 0: no stone
		c := this.view.Color(x, y), g := c >> 8 & 255, r := (c >> 16 & 255) / Max(g, 1), b := (c & 255) / Max(g, 1)
		return g > 38 && r > 0.86 && r < 0.97 && b > 0.58 && b < 0.95 ? g : 0
	}
	static Red(x, y) => ((c := this.view.Color(x, y)) >> 16 & 255) > 235 && (c >> 8 & 255) < 75 && (c & 255) < 70
	static Edge(floor := 0) {
		; tiles from the character to the edge on its left. There the picture steps from the dark side of the next stone to the bright top of this one. On the floor in front of them the lava ends there
		this.Look(), w := windowWidth, h := windowHeight, found := [], step := Max(w // 240, 1)
		Loop 28 {
			y := Round(h * (0.4 + 0.016 * A_Index)), side := run := red := edge := 0, x := step
			while (x < w * 5 // 8) {
				run := (g := this.Olive(x, y)) ? run + 1 : 0
				if this.Red(x, y) {
					if (++red > 3)
						edge := x + step
				} else if (red < 4 || floor)
					red := 0
				if (run > 2 && !floor) {
					if (side && g > side * 1.22 || red > 3) {
						found.Push((w / 2 - x + 2 * step) / (y - 0.211 * h) / 0.67)
						break
					}
					side := g
				}
				x += step
			}
			if (floor && edge)
				found.Push((w / 2 - edge) / (y - 0.211 * h) / 0.67)
		}
		; bees hide or feign parts of it, so six rows must say the same
		best := "", most := 5
		for at in found {
			n := sum := 0
			for v in found
				if (Abs(v - at) < 0.25)
					n++, sum += v
			if (n > most)
				most := n, best := sum / n
		}
		return best
	}
	static Tops() {
		; for 60 columns of the picture, how far down the stones begin in each (percent); 99: nowhere
		this.Look(), tops := []
		Loop 60 {
			x := windowWidth * (A_Index + 4) // 80, top := 99
			Loop 68
				if (this.Olive(x, windowHeight * (A_Index + 19) // 100) && this.Olive(x, windowHeight * (A_Index + 21) // 100)) {
					top := A_Index + 19
					break
				}
			tops.Push(top)
		}
		return tops
	}
	static Stands() {
		; on a stone (and not in the chick's room)?
		n := 0
		Loop 8 {
			i := A_Index
			Loop 6
				n += this.Olive(windowWidth * (48 + 3 * i) // 100, windowHeight * (56 + 5 * A_Index) // 100) > 0
		}
		return n > 9
	}
	static Jump(far) {
		; the game ignores some jumps, so nothing moves before the stones have sunk in the picture. Bees hide parts of it: only most of the columns together count
		stood := this.Tops(), all := 0
		for top in stood
			all += top < 99
		if (all < 5)
			return 0
		began := A_TickCount, high := sank := 0
		Send "{" SC_Space " down}"
		while (high < 2 && A_TickCount - began < 350) {
			Sleep 10
			same := moved := 0
			for i, top in this.Tops()
				if (stood[i] < 99)
					same += Abs(top - stood[i]) < 2, moved += top < 99 && top > stood[i] + 2
			sank := sank || moved > all * 0.4, high := sank && same < all / 4 ? high + 1 : 0
		}
		if (high = 2)
			dm_Walk(far, LeftKey)
		Send "{" SC_Space " up}"
		return high = 2
	}
	static Cross() {
		; from the "?" beside the lava: stones 6 tiles apart and 4 wide, the fourth one further. A jump starts 1 tile from the edge, so an error of a tile either way still ends on the next stone
		Send "{" ZoomIn " 8}" ; otherwise the character stands in the picture
		Sleep 400
		at := 2.5
		Loop 6 {
			hop := A_Index
			Loop hop = 1 ? 12 : 6 {
				edge := before := ""
				Loop 12 { ; two looks must agree, a bee's glitter can feign an edge
					edge := this.Edge(hop = 1)
					if (edge != "" && before != "" && Abs(edge - before) < 0.3 && (hop = 1 || Abs(edge - at) < 3.3))
						break
					before := edge, edge := ""
					Sleep 70
				}
				at := edge != "" ? edge : hop = 1 ? 1.7 : at
				if (Abs(at - 1) < 0.35)
					break
				dm_Walk(Min(Abs(at - 1), 3), at > 1 ? LeftKey : RightKey), at := 1
				Sleep 350 ; the game shows a step late
			}
			Loop 8
				if (jumped := this.Jump(hop < 4 ? 4.4 : 5.8))
					break
				else
					Sleep 300
			if !jumped
				break
			at += 1.5
			Sleep 750
			on := 0
			Loop 6 {
				this.Look(), on := this.Stands()
				if on
					break
				Sleep 60
			}
			if !on
				break
		}
		dm_Walk(8, LeftKey)
		Send "{" RotLeft " 2}{" ZoomOut " 8}"
	}
}
