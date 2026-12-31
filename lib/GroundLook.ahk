; the part of the ground check that needs only a picture: the walk scripts use it too
class GroundLook {
	; where a place, in tiles to the right and ahead of the character, is in the picture
	static Spot(right, ahead, w, h) {
		down := ATan(6.41 / Max(0.5, ahead + 12.4)), f := 0.714 * h, size := f / (6.41 / Sin(down) * Cos(down - 0.401426))
		return {x: w / 2 + right * size, y: h / 2 + f * Tan(down - 0.401426), size: size}
	}
	; does something lie on plain ground, beside the field? Looks at four places around it
	static Beyond(view, right, ahead) {
		bare := 0
		for way in [[1.3, 0], [-1.3, 0], [0, 1.3], [0, -1.3]] {
			spot := this.Spot(right + way[1], ahead + way[2], view.width, view.height)
			if (spot.x > spot.size && spot.x < view.width - spot.size && spot.y > 0.12 * view.height && spot.y < 0.88 * view.height)
				bare += this.Kind(view, spot) = -1
		}
		return bare > 2
	}
	; how far to go, in tiles, to keep the edge of the field at least 3 tiles away: plain ground on one side and field on the other
	static Edge(view, &right, &ahead) {
		right := ahead := 0
		for way in [[1, 0], [-1, 0], [0, 1], [0, -1]] {
			seen := []
			Loop 5
				seen.Push(this.Row(view, way, A_Index - 0.2)), seen[A_Index].back := this.Row(view, way, 0.2 - A_Index)
			if !(seen[1].back.field + seen[2].back.field + seen[3].back.field)
				continue
			Loop 4
				if (seen[A_Index].bare + seen[A_Index + 1].bare > 2 && !(seen[A_Index].field + seen[A_Index + 1].field)) {
					right -= way[1] * Min(3, 5 - A_Index), ahead -= way[2] * Min(3, 5 - A_Index)
					break
				}
		}
		return right || ahead
	}
	static Row(view, way, far) {
		row := {field: 0, bare: 0}
		Loop 3
			aside := (A_Index - 2) * 1.5, kind := this.Kind(view, this.Spot(way[1] * far + way[2] * aside, way[2] * far + way[1] * aside, view.width, view.height))
				, row.field += kind = 1, row.bare += kind = -1
		return row
	}
	; 1 field, -1 plain ground, 0 can't tell
	static Kind(view, place) {
		green := flower := sum := squares := reds := greens := blues := 0, dots := view.pixels, wide := view.width
		Loop 6 {
			row := dots + Integer(place.y + (A_Index - 3.5) / 12 * place.size) * wide * 4
			Loop 6 {
				dot := NumGet(row, Integer(place.x + (A_Index - 3.5) / 6 * place.size) * 4, "UInt"), r := dot >> 16 & 255, g := dot >> 8 & 255, b := dot & 255
				most := Max(r, g, b), sum += most, squares += most * most, reds += r, greens += g, blues += b
				if (g > r * 1.35 && g > b * 1.15 && g > 25)
					green++
				else if (b > r * 1.2 && b > g * 1.25 && b > 60 || most > 70 && Min(r, g, b) > 0.75 * most || r > g * 1.5 && r > 60 || r > b * 1.6 && g > b * 1.4 && r > 80)
					flower++
			}
		}
		if (green >= 7 && green < 36 && flower >= 2)
			return 1
		even := squares / 36 - (sum / 36) ** 2 < 49
		if (green = 36)
			return even ? -1 : 0
		; blue-green and pink are what bees leave on a field
		return (even && sum > 900 && !(blues > reds * 1.15 && greens > reds * 1.1) && !(reds > greens * 1.12 && blues > greens * 1.12)) ? -1 : 0
	}
}
