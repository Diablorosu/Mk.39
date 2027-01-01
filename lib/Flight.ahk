class Flight {
	static From := [-6.4, -25.9], Throw := [-27.6, -47.4], Glide := 18.4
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
	static OnFoot := Map(
		"Dandelion", [-41.5, -27.5, 6],
		"Mushroom", [-25.5, -57, 4],
		"Sunflower", [5, -43, 2])
	static Corners := Map(
		"Bamboo", [-26, 28],
		"Blue Flower", [-24, 0],
		"Cactus", [0, 0],
		"Clover", [0, 0],
		"Pine Tree", [0, 0],
		"Pineapple", [-22, 24],
		"Pumpkin", [0, 0],
		"Rose", [0, 0],
		"Spider", [-22, 28],
		"Strawberry", [26, 26],
		"Dandelion", [0, 0],
		"Mushroom", [24, 18],
		"Sunflower", [0, 0],
		"Pepper", [0, 0], "Coconut", [0, 0], "Stump", [0, 0], "Mountain Top", [0, 0])
	static StepOut := 4
	static PlanterWay(field) {
		if (!this.Corners.Has(field) || (way := this.Way(field)) = "")
			return ""
		side := this.Corners[field][1], ahead := this.Corners[field][2]
		for step in [[side, "RightKey", "LeftKey"], [ahead, "FwdKey", "BackKey"]]
			if step[1]
				way .= "dm_Walk(" Abs(step[1]) ", " (step[1] > 0 ? step[2] : step[3]) ")`n"
		if side
			way .= "dm_Walk(8, " (side > 0 ? "RightKey" : "LeftKey") ")`n"
		if (side || ahead) ; out of the corner in one move
			way .= "dm_Walk(" Round(this.StepOut * (side && ahead ? Sqrt(2) : 1), 2) (side ? ", " (side > 0 ? "LeftKey" : "RightKey") : "") (ahead ? ", " (ahead > 0 ? "BackKey" : "FwdKey") : "") ")`n"
		return way this.Inward(field, Integer(IniRead(this.learned, "Inward", field, 0)))
	}
	static learned := "settings\planter_places.ini"
	static Inward(field, times) {
		if (!times || !this.Corners.Has(field))
			return ""
		side := this.Corners[field][1], ahead := this.Corners[field][2]
		return (side || ahead) ? "dm_Walk(" 5 * times (side ? ", " (side > 0 ? "LeftKey" : "RightKey") : "") (ahead ? ", " (ahead > 0 ? "BackKey" : "FwdKey") : "") ")`n" : ""
	}
	static Climb := "b2 r17 f16 r10 w0.3 hop r5 w0.3 hop f8 r4 l16 f3 w0.3 hop l6 r3 w0.4 hop f6 ", Above := Map("Pepper", ["r9 w0.5 hop f8 w0.5 hop f8 r10 w0.4 hop r20 b7", 2], "Coconut", ["l24", 0])
	static Way(place) {
		if this.Above.Has(place)
			return this.Fly(50, 25, 0, 0.8) Machines.Steps(this.Climb this.Above[place][1]) this.Turn(this.Above[place][2])
		if (place = "Sunflower")
			return "dm_gotoRamp()`n" Machines.Steps("b12 r5 w0.2 hop b8 w0.3 hop b24 l6") this.Turn(2)
		if this.OnFoot.Has(place)
			return this.Steps(this.OnFoot[place]*)
		if (place = "Mountain Top")
			return 'dm_gotoRamp()`ndm_gotoCannon()`nSend "{" SC_E " down}"`nHyperSleep(100)`nSend "{" SC_E " up}"`nHyperSleep(2900)`n'
		if !this.Places.Has(place)
			return ""
		return this.Fly(this.Places[place]*)
	}
	static Fly(x, y, eighths, atLeast) => "dm_gotoRamp()`ndm_gotoCannon()`n" this.Code(this.Plan(x, y, atLeast)) this.Turn(eighths)
	static Steps(x, y, eighths) {
		side := x < 0 ? "LeftKey" : "RightKey", on := y < 0 ? "BackKey" : "FwdKey", both := Min(Abs(x), Abs(y)), rest := Abs(Abs(x) - Abs(y))
		return "dm_gotoRamp()`ndm_Walk(" Round(both * Sqrt(2), 1) ", " on ", " side ")`ndm_Walk(" Round(rest, 1) ", " (Abs(x) > Abs(y) ? side : on) ")`n" this.Turn(eighths)
	}
	static Plan(x, y, atLeast) {
		best := {time: 99}
		loop 26 {
			carried := atLeast + (A_Index - 1) * 0.05
			if (carried > 2)
				break
			right := x - this.From[1] - this.Throw[1] * carried, ahead := y - this.From[2] - this.Throw[2] * carried
			both := Min(Abs(right), Abs(ahead)), rest := Abs(Abs(right) - Abs(ahead))
			slant := both * Sqrt(2) / this.Glide, straight := rest / this.Glide
			if (carried + slant + straight < best.time)
				best := {time: carried + slant + straight, carried: carried, slant: slant, straight: straight
					, side: right < 0 ? "LeftKey" : "RightKey", on: ahead < 0 ? "BackKey" : "FwdKey", sideways: Abs(right) > Abs(ahead)}
		}
		return best
	}
	static Code(plan) {
		first := plan.sideways ? plan.side : plan.on, second := plan.sideways ? plan.on : plan.side, ms := s => Round(s * 1000)
		return 'Send "{" SC_E " down}"`nHyperSleep(100)`nSend "{" SC_E " up}"`nHyperSleep(' ms(plan.carried) - 100 ')`n'
			. 'Send "{" ' first ' " down}{" SC_Space " 2}"`nHyperSleep(' ms(plan.straight) ')`n'
			. 'Send "{" ' second ' " down}"`nHyperSleep(' ms(plan.slant) ')`n'
			. 'Send "{" ' first ' " up}{" ' second ' " up}{" SC_Space "}"`nHyperSleep(1500)`n'
	}
	static Homes := Map("Mushroom", "l25 f70 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Dandelion", "f50 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Blue Flower", "f40 b7 r85 f90 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Rose", "l30 f95 b5 l14 f20 r20 f20 b1 l3 f5 b1 l3 f5 b1 l3 f5 b1 l3 f5 b1 l3 f5 f60 b5 r45", "Sunflower", "r45 f45 b1 l3 f5 b1 l3 f5 b1 l3 f5 b1 l3 f5 b1 l3 f5 f60 b5 r45", "Coconut", "b60 l60 f45 b5 r60", "Pine Tree", "br24 r40 b10 calm f22 l13 f29 sign calm cannon2.9 f30 b5 r45", "Pumpkin", "l10 f6 b0.1 r36 br24 r14 b10 calm f22 l13 f29 sign calm cannon2.9 f30 b5 r45", "Cactus", "l8 f6 b20 r40 br24 r14 b10 calm f22 l13 f29 sign calm cannon2.9 f30 b5 r45", "Strawberry", "r45 l38 f25 b6 l33 f12 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 f90 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Mountain Top", "g:f7 b10 r30 f90 f45 b5 l12 f45 b5 r45 f45 b5 r60", "Clover", "f40 b6 r45 l40 r46 f60 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Bamboo", "f35 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 f90 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Spider", "l38 f35 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 r7 f3 f90 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Pineapple", "l4 f45 b5 l25 f50 b18 r19 f75 b7 r85 f90 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Stump", "b30 r12 f50 r8 b13 r16 f45 b5 l25 f50 b18 r19 f75 b7 r85 f90 b4 r80 f10 b2 r20 l10 f60 b5 r60", "Pepper", "l20 b16 l9 b30 l60 r6 b60 l60 f45 b5 r60 l7 f45 b5 r45 f10 l12 f45 b5 r45")
	static Camera(field) => this.Above.Has(field) ? this.Above[field][2] : (field = "Mountain Top") ? 0 : (this.Places.Has(field) ? this.Places[field] : this.OnFoot[field])[3]
	static Home(field) {
		if !this.Homes.Has(field)
			return ""
		way := StrSplit(this.Homes[field], " sign "), code := this.Turn(Mod(8 - this.Camera(field), 8)) Machines.Steps((InStr(way[1], "calm") ? "" : "calm ") way[1])
		; without the cannon's sign the character is most likely in or on the way to Rose: home from there on foot
		return code (way.Length < 2 ? "" : "if ToSign() {`n" Machines.Steps(way[2]) "} else {`n" Machines.Steps("b4 r10 f40 " this.Homes["Rose"]) "}`n")
	}
	static Turn(eighths) => !eighths ? "" : "Spin(" (eighths > 4 ? "RotLeft, " 8 - eighths : "RotRight, " eighths) ")`n"
}
dm_KeepPicture(name) {
	if !dm_GamePlace()
		return
	folder := "settings\diagnostics\landings"
	try {
		DirCreate(folder), view := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
		Gdip_SaveBitmapToFile(view, folder "\" name ".jpg", 80), Gdip_DisposeImage(view)
	}
}
