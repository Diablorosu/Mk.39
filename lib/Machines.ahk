class Machines {
	static Places := Map(
		"stockings", {fly: [-106, -22, 0, 1.1], then: "w0.3"},
		"treatdis", {fly: [-94.5, -116.5, 4, 1.8], then: ""},
		"royaljellydis", {fly: [-90, 10, 0, 0.8], then: "b4 l14 r7 f7"},
		"stickerprinter", {throw: 4, then: "@-31,-3"},
		"honeydis", {from: "hive", then: ""},
		"wreath", {from: "ramp", then: "over19 @-1.8,-1.8"},
		"gingerbread", {fly: [4, -60.5, 4, 0.8], then: "r3.3 f2"},
		"feast", {fly: [-20, -110, 0, 1.2], then: ""},
		"polar", {fly: [-20, -98, 0, 0.8], then: ""},
		"snowmachine", {fly: [-120, -55, 0, 1.2], then: ""},
		"blueberrydis", {fly: [-100, -55, 0, 0.8], then: "b7 l11 hop l14 f8 l3 f4 l4 b3"},
		"clock", {fly: [-133, -34, 0, 1.2], then: ""},
		"honey", {fly: [53, -115, 0, 1.2], then: "b19"},
		"onett", {fly: [-60, -175, 0, 1.2], then: "b26 hop b30 r16 b5"},
		"crib", {fly: [-60, -175, 0, 1.2], then: "b26 hop b34 r5 hop b5"},
		"candles", {fly: [80, 15, 0, 0.8], then: "l4 b5"},
		"sproutsummoner", {fly: [18.3, -20, 0, 0.8], then: "hop f6 b2"},
		"robo", {fly: [62, -60, 0, 0.8], then: ""},
		"black", {from: "ramp", then: "b14 r15"},
		"riley", {fly: [40, -38, 0, 0.8], then: "hop f5 r3"},
		"brown", {fly: [-127, -24, 0, 1.2], then: "r6 f4"},
		"normalmm", {fly: [-90, -112, 0, 1.2], then: "f6 r9"},
		"honeylb", {fly: [20, 45, 0, 0.8], then: "r6 b1"},
		"wintermm", {fly: [53, -115, 0, 1.2], then: "b19 r6 hop r5 hop f5 r2 hop f3 r4 hop f8 hop l4 hop r9 b4 r4 b7 l4"},
		"stickerstack", {fly: [53, -115, 0, 1.2], then: "b19 r6 hop r5 hop f5 r2 hop f3 r4 hop f8 hop l4 hop r9 b4 r4 b7 l6 f4 hop f3 l6 f6"},
		"robopass", {fly: [-60, -175, 0, 1.2], then: "r6 hop r22 f1 r7"},
		"megamm", {fly: [38, -112, 0, 1.2], then: "f6 r14 l3 f13 r15"},
		"blender", {fly: [38, -112, 0, 1.2], then: "f6 r14 l3 f13 r8 f26 r3"},
		"extrememm", {fly: [50, 25, 0, 0.8], then: "b2 r17 f16 r10 w0.3 hop r5 w0.3 hop f8 r4 l16 f3 w0.3 hop l6 r3 w0.4 hop f6 r9 w0.5 hop f8 w0.5 hop f8 f2"},
		"windshrine", {fly: [50, 25, 0, 0.8], then: "b2 r17 f16 r10 w0.3 hop r5 w0.3 hop f8 r4 l16 f3 w0.3 hop l6 r3 w0.4 hop f6 r9 w0.5 hop f8 w0.5 hop f8 r12 w0.4 hop r10 b30 w1 climb"},
		"antpass", {fly: [-75, 40, 0, 0.8], then: "f28 l30 b12 r11 b10"},
		"rbpdelevel", {fly: [62, -60, 0, 0.8], then: "f14 l13 b5 hop l5 w0.3 r3 hop r5 b5 w0.3 hop l7"},
		"honeystorm", {fly: [-122, -31, 0, 1.2], then: "r13 b4"},
		"red booster", {fly: [31.5, -58, 0, 0.8], then: "l30 f95 br22 r8 f25 b4 l25 f8 l10"},
		"strawberrydis", {fly: [80, 15, 0, 0.8], then: "l4 b5 l19"},
		"samovar", {fly: [-175, -165, 0, 1.2], then: "r8 b20 hop b4 w0.4 hop b6 r8 b14 w0.3 hop b5 w0.3 hop l8 f4 w0.3 hop l8"},
		"gluedis", {fly: [-62, 47, 0, 0.8], then: "f5 l5 w1.2 f3 w0.3 hop l2 w0.3 hop l3 b1 r1 f2 l1 w0.4 f2 hop f4"},
		"nightmm", {fly: [-60, -175, 0, 1.2], then: "l27"},
		"blue booster", {fly: [-100, -55, 0, 0.8], then: "b7 l11 hop l14 b6 l40 f30 r20 b10 w0.3 hop b14 r4 w0.4 hop b12 r2"},
		"bucko", {fly: [-100, -55, 0, 0.8], then: "b7 l11 hop l14 b6 l40 f30 r20 b10 w0.3 hop b14 r4 w0.4 hop b8 w0.4 l8 w0.3 hop l5"},
		"spirit", {fly: [50, 25, 0, 0.8], then: Flight.Climb},
		"lidart", {fly: [-60, -175, 0, 1.2], then: "b26 hop b34 r5 hop b5"},
		"dapper", {fly: [-175, -165, 0, 1.2], then: "r8 b20 hop b4 w0.4 hop b6 r8 b14 w0.3 hop b5 w0.3 hop l8"},
		"science", {fly: [-115, -85, 0, 1.2], then: "f12 l4"},
		"gummybeacon", {fly: [-70, -5, 0, 0.8], then: "r5"},
		"commando", {fly: [-133, -34, 0, 1.2], then: "l8 b10 f12 l3 b6"},
		"tunnelbear", {fly: [-114, -99, 0, 1.2], then: "f12 r10 f8 b9 l4.5 f7 w0.3 hop f3 w0.4 l6 w0.3 hop w0.25 l3 w0.5 l1 w0.2 t4"},
		"yellowcannon", {fly: [-115, -85, 0, 1.2], then: ""},
		"redportal", {fly: [31.5, -58, 0, 0.8], then: "l30 f95 br22 r11 b4"},
		"bluecannon", {fly: [20, -85, 0, 0.8], then: "f7 r2"},
		"panda", {fly: [-72, -76, 0, 0.8], then: ""},
		"coconutdis", {fly: [50, 25, 0, 0.8], then: Flight.Climb "l45"},
		"bee", {from: "ramp", then: "b8 l41 b6.5"},
		"mother", {from: "ramp", then: "b9 br6.75 t2 r45 b8 r5"},
		"clock-blueberrydis", {on: 1, then: "r25 b45 f8 t-2 f17 r16 l5 f8 t1"},
		"clock-stockings", {on: 1, then: "f6.5 hop f6.5 r24.5 f3"},
		"snowmachine-honeystorm", {on: 1, then: "l18 r7 f11 l2 w1"},
		"antpass-challenge", {on: 1, then: "fr12 f4"},
		"challenge-passshop", {on: 1, then: "l6 bl10"},
		"passshop-challenge", {on: 1, then: "fr10 r6"},
		"challenge-fight", {on: 1, then: "b9 fr3 f1"},
		"mountain booster", {throw: 3, then: "@40,0"})
	static Wall := 26
	static Way(place) {
		if !this.Places.Has(place := StrLower(place))
			return ""
		it := this.Places[place], ms := s => Round(s * 1000), press := 'Send "{" SC_E " down}"`nHyperSleep(100)`nSend "{" SC_E " up}"`n'
		if it.HasOwnProp("on")
			way := ""
		else if it.HasOwnProp("fly")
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
		if (place = "honeydis")
			return "dm_Walk(3, BackKey, LeftKey)`ndm_Walk(9.2 * (7 - HiveSlot) + 6.5, LeftKey)`n"
		return way this.Steps(it.then)
	}
	static Names := Map("f", "FwdKey", "b", "BackKey", "l", "LeftKey", "r", "RightKey")
	static Keys(letters, move) {
		text := ""
		for letter in StrSplit(letters)
			text .= '{" ' this.Names[letter] ' " ' move "}"
		return text
	}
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
			else if (step = "calm")
				code .= "Calm()`n"
			else if (step = "climb")
				code .= "Climb()`n"
			else if (step = "hop")
				code .= "Hop()`n"
			else if RegExMatch(step, "^w([\d.]+)$", &m)
				code .= "HyperSleep(" Round(m[1] * 1000) ")`n"
			else if RegExMatch(step, "^cannon([\d.]+)$", &m) ; into the cannon in front, then forward on the glider for that many seconds
				code .= 'Send "{" SC_E " down}"`nHyperSleep(100)`nSend "{" SC_E " up}"`nHyperSleep(600)`nSend "{" FwdKey " down}{" SC_Space " 2}"`nHyperSleep(' Round(m[1] * 1000) ')`nSend "{" FwdKey " up}{" SC_Space "}"`nHyperSleep(1500)`n'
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
