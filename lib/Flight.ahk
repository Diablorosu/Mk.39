; Flying with the red cannon. The macro knows where the places are and how the character flies, and works the keys out from that.
; The map: tiles from the foot of the ramp, x to the right and y ahead for someone who looks at the hives, so most places lie behind (y below 0).
; The numbers of the flight were measured on 28 December 2026 from flights whose landing places are known (test\flight-fit.py):
; the cannon throws 27.6 tiles to the left and 47.4 back in a second, the glider goes 18.4 tiles a second wherever the keys point.

class Flight {
	static From := [-6.4, -25.9], Throw := [-27.6, -47.4], Glide := 18.4
	; where to land, where the camera looks afterwards (0 = at the hives, clockwise in eighths of a turn), and for how many seconds the cannon
	; has to carry the character at least, so that it comes over the cliffs
	static Places := Map(
		"Bamboo", [-85.5, -90, 6, 1.2],
		"Blue Flower", [-88, -62.5, 6, 0.7],
		"Cactus", [-1, -111, 0, 1],
		"Clover", [-89.5, -33, 0, 1.1],
		"Pine Tree", [34, -134, 4, 1],
		"Pineapple", [-113, -139.5, 4, 1.8],
		"Pumpkin", [1, -132, 4, 1],
		"Rose", [31.5, -58, 2, 0.65],
		"Spider", [-39, -88.5, 4, 1.1],
		"Strawberry", [-5.5, -86.5, 2, 0.75],
		"Stump", [-155, -130, 6, 1.8])

	; the way there from the hive as code for a walk, "" for a place that isn't on the map
	static Way(place) {
		if !this.Places.Has(place)
			return ""
		to := this.Places[place], plan := this.Plan(to[1], to[2], to[4])
		return "dm_gotoRamp()`ndm_gotoCannon()`n" this.Code(plan) this.Turn(to[3])
	}

	; The flight that takes the least time: how long the cannon carries the character, then two neighbouring directions and how long each is held
	static Plan(x, y, atLeast) {
		best := {time: 99}
		loop 26 {
			carried := atLeast + (A_Index - 1) * 0.05
			if (carried > 2)
				break
			right := x - this.From[1] - this.Throw[1] * carried, ahead := y - this.From[2] - this.Throw[2] * carried
			; the shorter part of the two is flown diagonally, the rest straight
			both := Min(Abs(right), Abs(ahead)), rest := Abs(Abs(right) - Abs(ahead))
			slant := both * Sqrt(2) / this.Glide, straight := rest / this.Glide
			if (carried + slant + straight < best.time)
				best := {time: carried + slant + straight, carried: carried, slant: slant, straight: straight
					, side: right < 0 ? "LeftKey" : "RightKey", on: ahead < 0 ? "BackKey" : "FwdKey", sideways: Abs(right) > Abs(ahead)}
		}
		return best
	}

	; The straight part comes first: its key stays down for the diagonal part, so the glider is never without one
	static Code(plan) {
		first := plan.sideways ? plan.side : plan.on, second := plan.sideways ? plan.on : plan.side, ms := s => Round(s * 1000)
		return 'Send "{" SC_E " down}"`nHyperSleep(100)`nSend "{" SC_E " up}"`nHyperSleep(' ms(plan.carried) - 100 ')`n'
			. 'Send "{" ' first ' " down}{" SC_Space " 2}"`nHyperSleep(' ms(plan.straight) ')`n'
			. 'Send "{" ' second ' " down}"`nHyperSleep(' ms(plan.slant) ')`n'
			. 'Send "{" ' first ' " up}{" ' second ' " up}{" SC_Space "}"`nHyperSleep(1500)`n' ; the glider away, and down to the ground
	}
	static Turn(eighths) => !eighths ? "" : 'Send "{" ' (eighths > 4 ? 'RotLeft " ' 8 - eighths : 'RotRight " ' eighths) '}"`nHyperSleep(100)`n'
}

; Trying out our own flights on the normal trips to the fields. The older way stays for every second trip until there are three pictures of both
; landings, then the own flight is taken, unless it ended outside the field twice. settings\own_ways.ini counts the trips
class TryOut {
	static File := "settings\own_ways.ini", Way := "", Field := ""
	static Count(what) => Integer(IniRead(this.File, this.Field, what, 0))
	static Add(what) => IniWrite(this.Count(what) + 1, this.File, this.Field, what)

	; the own way when it is its turn, else ""
	static Choose(field) {
		this.Field := field, this.Way := ""
		if (field = "Pine Tree") ; the user has a way of their own there
			return ""
		if (MoveMethod != "Cannon" || (way := Flight.Way(field)) = "")
			return ""
		own := this.Count("own"), older := this.Count("older")
		this.Way := (this.Count("own missed") < 2 && (own <= older || older >= 3)) ? "own" : "older"
		return this.Way = "own" ? way : ""
	}
	; the character has landed: a picture, three of each way
	static Landed() {
		if (this.Way = "")
			return
		this.Add(this.Way)
		if ((number := this.Count(this.Way)) > 3 || !GetRobloxClientPos())
			return
		folder := "settings\diagnostics\landings"
		try {
			DirCreate(folder), view := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
			Gdip_SaveBitmapToFile(view, folder "\" this.Field " " this.Way " " number ".jpg", 80), Gdip_DisposeImage(view)
		}
	}
	; it wasn't in the field
	static Missed() {
		if (this.Way != "")
			this.Add(this.Way " missed"), this.Way := ""
	}
}
