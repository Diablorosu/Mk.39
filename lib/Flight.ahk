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
	; near enough to walk from the ramp: where to, and where the camera looks afterwards
	static OnFoot := Map(
		"Dandelion", [-41.5, -27.5, 6],
		"Mushroom", [-25.5, -57, 4],
		"Sunflower", [5, -43, 2])

	; Where a planter stands: beside two walls of the field, out of the way of the gathering. How far the character walks to the side and ahead
	; until the walls stop it, as the camera looks then; below 0 is to the left and back. 0: there is no wall on that side
	static Corners := Map(
		"Bamboo", [-26, 28],
		"Blue Flower", [-24, 0],
		"Cactus", [-30, 28],
		"Clover", [-24, 24],
		"Pine Tree", [22, 22],
		"Pineapple", [-22, 24],
		"Pumpkin", [30, 34],
		"Rose", [32, -18],
		"Spider", [-22, 28],
		"Strawberry", [26, 26],
		"Dandelion", [10, 30],
		"Mushroom", [24, 18],
		"Sunflower", [0, 20],
		"Mountain Top", [0, 0]) ; no walls there: where the cannon ends
	static StepOut := 4

	; the way to the planter of a field, "" when the macro doesn't know a corner there
	static PlanterWay(field) {
		if (!this.Corners.Has(field) || (way := this.Way(field)) = "")
			return ""
		side := this.Corners[field][1], ahead := this.Corners[field][2]
		for step in [[side, "RightKey", "LeftKey"], [ahead, "FwdKey", "BackKey"]]
			if step[1]
				way .= "dm_Walk(" Abs(step[1]) ", " (step[1] > 0 ? step[2] : step[3]) ")`n"
		; something small may have stopped the first part too early, so once more to the side, then out of the corner
		if side
			way .= "dm_Walk(8, " (side > 0 ? "RightKey" : "LeftKey") ")`ndm_Walk(" this.StepOut ", " (side > 0 ? "LeftKey" : "RightKey") ")`n"
		return ahead ? way "dm_Walk(" this.StepOut ", " (ahead > 0 ? "BackKey" : "FwdKey") ")`n" : way
	}

	; the way there from the hive as code for a walk, "" for a place that isn't on the map
	static Way(place) {
		if this.OnFoot.Has(place)
			return this.Steps(this.OnFoot[place]*)
		if (place = "Mountain Top") ; straight ahead of the cannon: it throws the character all the way up
			return 'dm_gotoRamp()`ndm_gotoCannon()`nSend "{" SC_E " down}"`nHyperSleep(100)`nSend "{" SC_E " up}"`nHyperSleep(2900)`n'
		if !this.Places.Has(place)
			return ""
		return this.Fly(this.Places[place]*)
	}
	static Fly(x, y, eighths, atLeast) => "dm_gotoRamp()`ndm_gotoCannon()`n" this.Code(this.Plan(x, y, atLeast)) this.Turn(eighths)

	; on foot from the ramp: first the diagonal part, then the rest straight. A diagonal of 10 tiles goes 7 to the side and 7 ahead
	static Steps(x, y, eighths) {
		side := x < 0 ? "LeftKey" : "RightKey", on := y < 0 ? "BackKey" : "FwdKey", both := Min(Abs(x), Abs(y)), rest := Abs(Abs(x) - Abs(y))
		return "dm_gotoRamp()`ndm_Walk(" Round(both * Sqrt(2), 1) ", " on ", " side ")`ndm_Walk(" Round(rest, 1) ", " (Abs(x) > Abs(y) ? side : on) ")`n" this.Turn(eighths)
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
		if ((MoveMethod != "Cannon" && !Flight.OnFoot.Has(field)) || (way := Flight.Way(field)) = "")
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
		if ((number := this.Count(this.Way)) <= 3)
			this.Picture(this.Field " " this.Way " " number)
	}
	static Picture(name) {
		if !GetRobloxClientPos()
			return
		folder := "settings\diagnostics\landings"
		try {
			DirCreate(folder), view := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
			Gdip_SaveBitmapToFile(view, folder "\" name ".jpg", 80), Gdip_DisposeImage(view)
		}
	}
	; it wasn't in the field
	static Missed() {
		if (this.Way != "")
			this.Add(this.Way " missed"), this.Way := ""
	}
}

; The same for the ways to the planters. The way is chosen when a planter is placed, and noted, since it has to be fetched from the same corner.
; Counted when it is fetched: three planters that stood within reach settle it, two that didn't turn the own way off for that field
class PlanterTry extends TryOut {
	static Choose(field, placing) {
		this.Field := field " planter", this.Way := ""
		if ((MoveMethod != "Cannon" && !Flight.OnFoot.Has(field)) || (way := Flight.PlanterWay(field)) = "")
			return ""
		if placing {
			own := this.Count("own"), older := this.Count("older")
			IniWrite((this.Count("own missed") < 2 && (own <= older || older >= 3)) ? "own" : "older", this.File, this.Field, "placed")
		}
		this.Way := IniRead(this.File, this.Field, "placed", "older")
		return this.Way = "own" ? way : ""
	}
	; the character stands where the planter should be. seen: it is within reach
	static Arrived(seen) {
		if (this.Way = "")
			return
		this.Add(this.Way)
		if ((number := this.Count(this.Way)) <= 3)
			this.Picture(this.Field " " this.Way " " number (seen ? "" : " not in reach"))
		if !seen
			this.Missed()
		this.Way := ""
	}
}
