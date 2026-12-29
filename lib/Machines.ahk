; The ways to machines, dispensers, boosters and other things of the game that are used with E. Each says where the character gets near it, and
; what stands around there: a corner or a wall to run into, so that small differences of the landing are gone, and how far the thing is from it.
;	fly: a place on the map, see Flight.ahk: x, y, where the camera looks afterwards, the least time in the cannon
;	throw: the cannon alone, for so many seconds;	glide: [seconds in the cannon, direction, seconds with the glider], until a wall ends it
;	foot: a place near the ramp to walk to: x, y, where the camera looks;	from: "ramp" or "hive", for the rest
; Then, as the camera looks at that moment: Cfl = into the corner ahead on the left, >r = to the right until a wall, @5,-24 = to the place 5 tiles
; to the right and 24 back, f8 = 8 tiles ahead, t2 or t-2 = turn the camera by so many eighths, w0.5 = wait,
; g:f1.3 = jump, open the glider and go 1.3 seconds, over19 = over the wooden step beside the hives

class Machines {
	static Places := Map(
		"stockings", {fly: [-106, -22, 0, 1.1], then: "w0.3"},
		"treatdis", {fly: [-94.5, -116.5, 4, 1.8], then: ""},
		"royaljellydis", {fly: [-84, 0, 0, 0.8], then: ">f"},
		"stickerprinter", {throw: 4, then: "@-31,-3"},
		"honeydis", {from: "hive", then: ""}, ; how far depends on the hive
		"wreath", {from: "ramp", then: "over19 @-1.8,-1.8"},
		"gingerbread", {foot: [4, -60.5, 4], then: "r3.3 f2"},
		"mountain booster", {throw: 3, then: "@40,0"})
	static Wall := 26 ; how far it runs to a wall

	; the way there as code for a walk, "" when it isn't known here
	static Way(place) {
		if !this.Places.Has(place)
			return ""
		it := this.Places[place], ms := s => Round(s * 1000), press := 'Send "{" SC_E " down}"`nHyperSleep(100)`nSend "{" SC_E " up}"`n'
		if it.HasOwnProp("fly")
			way := Flight.Fly(it.fly*)
		else if it.HasOwnProp("throw")
			way := "dm_gotoRamp()`ndm_gotoCannon()`n" press "HyperSleep(" ms(it.throw) - 100 ")`n"
		else if it.HasOwnProp("glide")
			way := "dm_gotoRamp()`ndm_gotoCannon()`n" press "HyperSleep(" ms(it.glide[1]) - 100 ')`nSend "' this.Keys(it.glide[2], "down") '{" SC_Space " 2}"`nHyperSleep('
				. ms(it.glide[3]) ')`nSend "' this.Keys(it.glide[2], "up") '"`n'
		else if it.HasOwnProp("foot")
			way := Flight.Steps(it.foot*)
		else
			way := "dm_gotoRamp()`n"
		if (place = "honeydis") ; beside the last hive, 8.6 tiles further to the left. First away from the own hive
			return "dm_Walk(3, BackKey, LeftKey)`ndm_Walk(9.2 * (7 - HiveSlot) + 6.5, LeftKey)`n"
		return way this.Steps(it.then)
	}

	static Names := Map("f", "FwdKey", "b", "BackKey", "l", "LeftKey", "r", "RightKey")
	; "{" FwdKey " down}..." for one or two letters, as the inside of a text
	static Keys(letters, move) {
		text := ""
		for letter in StrSplit(letters)
			text .= '{" ' this.Names[letter] ' " ' move "}"
		return text
	}
	; straight to a place: ahead or back first, which leads away from the wall, then to the side
	static Go(side, ahead) => (ahead ? "dm_Walk(" Abs(ahead) ", " (ahead > 0 ? "FwdKey" : "BackKey") ")`n" : "") (side ? "dm_Walk(" Abs(side) ", " (side > 0 ? "RightKey" : "LeftKey") ")`n" : "")
	static Steps(line) {
		code := ""
		for step in StrSplit(line, " ") {
			if (step = "")
				continue
			if RegExMatch(step, "^([fblr]{1,2})([\d.]+)$", &m)
				code .= "dm_Walk(" m[2] ", " this.Names[SubStr(m[1], 1, 1)] (StrLen(m[1]) > 1 ? ", " this.Names[SubStr(m[1], 2)] : "") ")`n"
			else if RegExMatch(step, "^t(-?\d)$", &m)
				code .= 'Send "{" ' (m[1] < 0 ? "RotLeft" : "RotRight") ' " ' Abs(m[1]) '}"`nHyperSleep(100)`n'
			else if RegExMatch(step, "^w([\d.]+)$", &m)
				code .= "HyperSleep(" Round(m[1] * 1000) ")`n"
			else if RegExMatch(step, "^over([\d.]+)$", &m)
				code .= 'dm_overStep(' m[1] ')`nSend "{" RightKey " up}"`n'
			else if RegExMatch(step, "^>([fblr])$", &m)
				code .= "dm_Walk(" this.Wall ", " this.Names[m[1]] ")`n"
			else if RegExMatch(step, "^C([fb])([lr])$", &m)
				code .= this.Steps(m[1] m[2] "14 " m[1] "5 " m[2] "5")
			else if RegExMatch(step, "^@(-?[\d.]+),(-?[\d.]+)$", &m)
				code .= this.Go(Number(m[1]), Number(m[2]))
			else if RegExMatch(step, "^g:([fblr]{1,2})([\d.]+)$", &m)
				code .= 'Send "' this.Keys(m[1], "down") '{" SC_Space " down}"`nHyperSleep(300)`nSend "{" SC_Space " up}"`nHyperSleep(50)`nSend "{" SC_Space "}"`nHyperSleep(' Round(m[2] * 1000) ')`nSend "' this.Keys(m[1], "up") '"`n'
			else
				throw ValueError("This isn't a step of a way", , step)
		}
		return code
	}
}

; Tries them out like the ways to the fields: in turns with the older way, until both have arrived three times. The macro has arrived when the
; game shows the sign with the E, or the red one of a machine that isn't ready yet
class MachineTry extends TryOut {
	static Choose(place) {
		this.Field := place, this.Way := ""
		if ((MoveMethod != "Cannon" && !(Machines.Places.Has(place) && (Machines.Places[place].HasOwnProp("from") || Machines.Places[place].HasOwnProp("foot")))) || (way := Machines.Way(place)) = "")
			return ""
		own := this.Count("own"), older := this.Count("older")
		this.Way := (this.Count("own missed") < 2 && (own <= older || older >= 3)) ? "own" : "older"
		return this.Way = "own" ? way : ""
	}
	static Arrived() {
		if (this.Way = "")
			return
		seen := 0
		Loop 5
			if (seen := (dm_imgSearch("e_button.png", 30, "high")[1] = 0 || dm_SignRed()))
				break
			else
				Sleep 200
		this.Add(this.Way)
		if ((number := this.Count(this.Way)) <= 3)
			this.Picture(this.Field " " this.Way " " number (seen ? "" : " not in reach"))
		if !seen
			this.Missed()
		this.Way := ""
	}
}
