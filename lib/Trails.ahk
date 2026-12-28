; The gathering patterns, written as strokes. A stroke is a direction and a length in tiles:
;   F away from the camera, B back, L to the side the character should lean to, R to the other side, and two letters for a slant.
;   The length may use size (0.25 to 2), reps (the chosen width), n (which repetition this is) and corner (1 when it stands in a corner).
; "FL 5" walks five tiles on the slant; "FL ~5" walks on until it is five tiles further both ways.
; Every pattern ends exactly where it began, so that the character stays in its field.
class Trails {
	; a list of parts: a text is walked once, a text in brackets reps times
	static list := Map(
		  "Lines", [["F 11*size, L 1, B 11*size, L 1"], ["F 11*size, R 1, B 11*size, R 1"]]
		, "Snake", [["L 11*size, F 1, R 11*size, F 1"], ["L 11*size, B 1, R 11*size, B 1"]]
		, "Squares", [["F 5*size+n, L 5*size+n, B 5*size+n, R 5*size+n"]]
		, "Diamonds", [["FL 5*size+n, FR 5*size+n, BR 5*size+n, BL 5*size+n"]]
		, "Slimline", ["L 4*size, R 8*size, L 4*size"]
		, "Stationary", ["wait 10000"]
		; a cross, and rows between its ends
		, "XSnake", [["FL ~4*size, BR ~8*size, L 8*size, F 2*size, R 8*size, F 2*size, L 8*size, F 2*size, R 8*size, F 2*size, L 8*size, R 8*size, BL ~8*size, FR ~4*size"]]
		; the same near a corner. In the middle it walks against both walls, which puts it back in its place every time; the walls take what is too long
		, "CornerXSnake", ["FL ~4*size, BR ~8*size, L 8*size, F 2*size, R 8*size, F 2*size, L 8*size, F 2*size, R 8*size, F 8+2*size, R 6+reps, FR 3"
			, "L 2+reps, B 5, L 8*size, B 2*size, R 8*size, B 2*size, L 8*size, B size, R 4*size"]
		; narrow rows from the far end of one side back to the start
		, "Fork", ["BL ~1.5, L 3*reps, F 5.5*size", ["R 1.5, B 5.5*size, R 1.5, F 5.5*size"], "R 1.5, B 5.5*size, F 1.5"]
		, "SuperCat", [["L 1.25*size, F 7*size, L 1.25*size, B 7*size, L 1.25*size, F 7*size, L 1.25*size, B 7*size"]
			, ["R 1.25*size, F 7*size, R 1.25*size, B 7*size, R 1.25*size, F 7*size, R 1.25*size, B 7*size"]]
		, "e_lol", ["L 2.4*reps+1.2, B 5*size", ["R 1.2, F 5*size, R 1.2, B 5*size"], "R 1.2, F 5*size", ["B 5*size, L 1.2, F 5*size, L 1.2"], "R 2.4*reps"]
		; for Pine Tree, always the same size: the same three rows in four directions, one after the other, so the bees stay on one place and every flower in it has its turn
		, "Kettle", [Trails.Rows("F", "B", "L", "R"), Trails.Rows("FR", "BL", "FL", "BR"), Trails.Rows("R", "L", "F", "B"), Trails.Rows("FL", "BR", "BL", "FR")]
		; two loops side by side and a ring around the middle, then all of it mirrored. Every repetition is larger
		, "Auryn", [[Trails.Eight("L", "R") ", " Trails.Eight("R", "L")]])

	; three rows of six tiles, three apart. ahead and back: across the rows; left and right: along them
	static Rows(ahead, back, left, right) => ahead " 3, " left " 3, " right " 6, " back " 3, " left " 6, " back " 3, " right " 6, " ahead " 3, " left " 3"
	static Eight(a, b) {
		text := "Fa ~1.4u, a 0.6u, Ba ~1.4u, Bb ~1.4u, b 0.6u, Fb ~1.4u, Fb ~1.4u, b 0.6u, Bb ~1.4u, Ba ~1.4u, a 0.6u, Fa ~1.4u"
			. ", F 3.2u, a 1.3u, Ba ~1.9u, B 2.6u, Bb ~1.9u, b 2.6u, Fb ~1.9u, F 2.6u, Fa ~1.9u, a 1.3u, B 3.2u"
		return StrReplace(StrReplace(StrReplace(text, "a", a, true), "b", b, true), "u", "*size*n", true)
	}
	static Has(name) => this.list.Has(name)
	static Names() {
		names := []
		for name in this.list
			names.Push(name)
		return names
	}

	; the pattern as code for the script that walks. A key that the next stroke needs too stays down, so the character never stops between two strokes
	static Code(name) {
		static keys := Map("F", "TCFBKey", "B", "AFCFBKey", "L", "TCLRKey", "R", "AFCLRKey")
		code := "", held := ""
		for part in this.list[name] {
			again := IsObject(part), strokes := again ? part[1] : part
			if again
				code .= Turn(held, "") "loop reps {`n", held := ""
			Loop Parse strokes, ",", " " {
				if !RegExMatch(A_LoopField, "^(wait|[FBLR]{1,2}) (~?)(.+)$", &stroke)
					throw ValueError("This stroke of the pattern " name " can't be read", , A_LoopField)
				length := RegExReplace(StrReplace(stroke[3], "corner", "facingcorner"), "\bn\b", "A_Index")
				if (stroke[1] = "wait") {
					code .= "Sleep(" length ")`n"
					continue
				}
				code .= Turn(held, stroke[1]) "Walk(" (stroke[2] ? "1.41421*(" length ")" : length) ")`n", held := stroke[1]
			}
			if again
				code .= Turn(held, "") "}`n", held := ""
		}
		return code Turn(held, "")

		Turn(old, new) {
			text := ""
			Loop Parse old
				if !InStr(new, A_LoopField)
					text .= '{" ' keys[A_LoopField] ' " up}'
			Loop Parse new
				if !InStr(old, A_LoopField)
					text .= '{" ' keys[A_LoopField] ' " down}'
			return (text = "") ? "" : 'send "' text '"`n'
		}
	}
}
