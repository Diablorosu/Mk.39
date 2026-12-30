dm_VisitNote(shown, attempt) => dm_setStatus("Traveling", shown (attempt > 1 ? " (Attempt " attempt ")" : ""))
dm_WrongSign(moved := 0) {
	static wrongAt := -9999
	if moved
		return wrongAt := -9999
	if (A_TickCount - wrongAt < 5000)
		return 1
	if !dm_Ocr.Ready()
		return 0
	good := 0
	Loop 3 {
		for look in [[3, 1], [2, 0], [2, 1], [3, 0]] {
			if dm_SignCosts(text := dm_SignText(, look*))
				return (wrongAt := A_TickCount, dm_setStatus("Detected", "This is another sign: " text), 1)
			if (text ~= "i)[a-z]{3,}\W+(.*\W)?[a-z]{3,}" && ++good = 2)
				return 0
		}
		Sleep 300
	}
	dm_KeepPicture("sign not read"), dm_setStatus("Detected", "The sign can't be read, so E isn't pressed" (text = "" ? "" : ": " text))
	return (wrongAt := A_TickCount, 1)
}
dm_SignCosts(text) => text ~= "i)open\s?sh[o0]p|trade\s?req|make\s?h[o0]ney|generate|amu[l1i]et|purchase|\bbuy\b|t[il1]ck[eoc]t|talk\s?t[o0]" || (text ~= "i)sp[eaoc0]nd" && !(text ~= "i)mem[o0]ry|match"))
dm_PickUp(area, turn := 0) {
	if turn
		dm_SendInput "{" (turn < 0 ? RotLeft : RotRight) " " Abs(turn) "}"
	left := area[1], right := area[2], back := area[3], ahead := area[4], deep := ahead + back, lanes := Ceil((left + right) / 1.5)
	way := (ahead > 0 ? "f" ahead " " : "") (right > 0 ? "r" right : "")
	if (deep <= 0)
		way .= " l" (left + right)
	else {
		Loop lanes
			way .= (Mod(A_Index, 2) ? " b" : " f") deep " l" Round((left + right) / lanes, 2)
		way .= (Mod(lanes, 2) ? " f" : " b") deep
	}
	dm_WalkAll(Legs(way), 60)
}
dm_Collect() {
	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt())
		return
	Visits.Go("Clock"), dm_Blender(), dm_RoboPass()
	Visits.Go("HoneyDis"), dm_Ant()
	for name in ["TreatDis", "BlueberryDis", "StrawberryDis", "CoconutDis"]
		Visits.Go(name)
	dm_GlueDis(), Visits.Go("RoyalJellyDis")
	if beesmasActive {
		dm_Stockings(), Visits.Go("Feast"), Visits.Go("Gingerbread"), dm_SnowMachine()
		for name in ["Candles", "Samovar", "LidArt", "GummyBeacon", "RBPDelevel"]
			Visits.Go(name)
		dm_MemoryMatch("Winter")
		if dm_ClaimDue("Wreath")
			dm_Reset(), dm_Wreath()
	}
	for game in ["Normal", "Mega", "Extreme"]
		dm_MemoryMatch(game)
	dm_Honeystorm(), dm_HoneyLB(), dm_StickerPrinter()
}
dm_Clock() => Visits.Go("Clock")
dm_BlueberryDis() => Visits.Go("BlueberryDis")
dm_StrawberryDis() => Visits.Go("StrawberryDis")
dm_Feast() => Visits.Go("Feast")
dm_GingerbreadHouse() => Visits.Go("Gingerbread")
dm_Candles() => Visits.Go("Candles")
dm_Samovar() => Visits.Go("Samovar")
dm_LidArt() => Visits.Go("LidArt")
dm_GummyBeacon() => Visits.Go("GummyBeacon")
dm_RBPDelevel() => Visits.Go("RBPDelevel")
dm_AfterClock() {
	if (beesmasActive && dm_ClaimResult("Clock") != "" && dm_ClaimDue("Stockings", 20))
		dm_Stockings(1)
	else if (dm_ClaimResult("Clock") = "claimed")
		dm_TripNext("clock")
}
dm_AlongTheHives() {
	for keys in [[LeftKey], [FwdKey, RightKey]] {
		if (dm_imgSearch("e_button.png", 30, "high")[1] = 0 || dm_OnCooldown(0, 1))
			return
		for key in keys
			dm_SendInput "{" key " down}"
		until_ := A_TickCount + 1200
		while (A_TickCount < until_ && dm_imgSearch("e_button.png", 30, "high")[1] && !dm_OnCooldown(0, 1))
			Sleep 10
		for key in keys
			dm_SendInput "{" key " up}"
		Sleep 300
	}
}
dm_GlueDis() {
	if !dm_ClaimStart("GlueDis")
		return
	Loop 2 {
		dm_updateAction("Collect"), dm_Reset(), dm_OpenMenu("itemmenu"), dm_VisitNote("Glue Dispenser", A_Index)
		dm_gotoCollect("gluedis", 0)
		if !(drop := dm_InventorySearch("gumdrops")) {
			dm_endWalk(), dm_OpenMenu()
			continue
		}
		MouseMove windowX + drop[1], windowY + drop[2]
		KeyWait "F14", "T120 L"
		dm_endWalk()
		dm_Drag(windowX + drop[1], windowY + drop[2], windowX + windowWidth // 2, windowY + windowHeight // 2, 5), dm_OpenMenu()
		Sleep 500
		dm_WalkAll(Legs("f6"), 20)
		Sleep 500
		if ((state := Visits.Claim("GlueDis")) = "claimed") {
			Sleep 1000
			dm_setStatus("Collected", "Glue Dispenser")
		}
		if (state != "")
			break
	}
	dm_ClaimEnd("GlueDis")
}
dm_Wreath() {
	global HiveConfirmed
	if !dm_ClaimStart("Wreath")
		return
	dm_VisitNote("Honey Wreath", 1), dm_gotoCollect("wreath")
	if (Visits.Claim("Wreath") = "claimed") {
		Sleep 4000
		dm_PickUp([4, 3.5, 4, 2]), dm_setStatus("Collected", "Honey Wreath")
	}
	dm_ClaimEnd("Wreath"), HiveConfirmed := 0
}
dm_Stockings(fromClock := 0) {
	if !dm_ClaimStart("Stockings", fromClock ? 20 : 0)
		return
	Loop 2 {
		dm_updateAction("Collect")
		if (fromClock && A_Index = 1) {
			Sleep 500
			dm_setStatus("Traveling", "Stockings (Clock)"), dm_PartWay("clock-stockings")
		} else
			dm_Reset(), dm_VisitNote("Stockings", A_Index), dm_gotoCollect("stockings")
		if ((state := Visits.Claim("Stockings")) = "claimed") {
			Sleep 500
			hop := key => 'Send "{' SC_Space ' down}"`nHyperSleep(400)`nSend "{' SC_Space ' up}"`n' dm_Walk(3, key) "`nHyperSleep(450)`n"
			dm_WalkAll(Legs("f8 b2.5 r3") hop(RightKey) Legs("l9") hop(LeftKey) Legs("r6"), 60)
			dm_setStatus("Collected", "Stockings")
		}
		if (state != "")
			break
	}
	dm_ClaimEnd("Stockings")
}
dm_SnowMachine() {
	if !dm_ClaimStart("SnowMachine")
		return
	Loop 2 {
		dm_updateAction("Collect"), dm_Reset(), dm_VisitNote("Snow Machine", A_Index), dm_gotoCollect("snowmachine")
		state := Visits.Claim("SnowMachine")
		if (state = "claimed")
			return (dm_setStatus("Collected", "Snow Machine"), dm_Honeystorm(1))
		if (state != "")
			break
	}
	dm_ClaimEnd("SnowMachine")
}
dm_Honeystorm(fromSnow := 0) {
	due := dm_ClaimStart("Honeystorm")
	if !(due || fromSnow)
		return
	Loop 2 {
		dm_updateAction("Collect")
		if (fromSnow && A_Index = 1)
			dm_PartWay("snowmachine-honeystorm", 30)
		else
			dm_Reset(), dm_VisitNote("Honeystorm", A_Index), dm_gotoCollect("honeystorm")
		state := due ? Visits.Claim("Honeystorm") : ""
		if (state = "claimed")
			dm_setStatus("Collected", "Honeystorm")
		if (state = "claimed" || (fromSnow && A_Index = 1))
			dm_StormTokens()
		if (!due || state != "")
			break
	}
	if due
		dm_ClaimEnd("Honeystorm")
}
dm_StormTokens() {
	if !DisableToolUse
		Click "Down"
	dm_WalkAll(Legs("f11 2x(l20 f3 r20 f3 l20 f3 r20 f3 l20 f3 r20 f3 l20 b3 r20 b3 l20 b3 r20 b3 l20 b3 r20 b3)"), 35)
	Click "Up"
}
dm_HoneyLB() {
	static last := 0
	if (!HoneySSCheck || Integer(FormatTime(A_NowUTC, "H")) != 4 || nowUnix() - last <= 3600)
		return
	dm_Reset(), dm_VisitNote("Daily Honey LB", 1), dm_gotoCollect("honeylb")
	dm_setStatus("Reporting", "Daily Honey LB`nDate: " FormatTime(, "LongDate")), last := nowUnix()
}
dm_PartWay(name, limit := 60) => dm_WalkAll(Machines.Way(name), limit)
dm_SignRed() => dm_OnCooldown(0, 1, 1)
dm_OnCooldown(blue := 0, quiet := 0, sure := 0) {
	dm_GamePlace()
	if !(windowWidth && windowHeight)
		return 0
	view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 182 "|" windowY + 60 "|364|70"), there := boxRows := 0
	at := (x, y) => (c := Gdip_GetPixel(view, x, y), {r: c >> 16 & 255, g: c >> 8 & 255, b: c & 255})
	isRed := c => c.r > 135 && c.r < 230 && c.g < 105 && c.b < 110 && c.r - c.g > 55 && c.r - c.b > 50
	isBlue := c => c.r < 90 && Abs(c.g - 127) < 22 && Abs(c.b - 215) < 25
	differ := (a, b) => Abs(a.r - b.r) + Abs(a.g - b.g) + Abs(a.b - b.b) > 40
	for y in [5, 15, 25, 35, 45, 55, 65] {
		reds := blues := 0
		for x in [12, 18, 345, 351]
			c := at(x, y), reds += isRed(c), blues += isBlue(c)
		row := (reds = 4 && (differ(at(2, y), at(12, y)) || differ(at(361, y), at(351, y)))) || (blue && blues = 4)
		if (y = 15 || y = 25)
			boxRows += row
		if (row && (!sure || boxRows = 2)) {
			there := 1
			break
		}
	}
	Gdip_DisposeImage(view)
	if (there && !quiet)
		dm_setStatus("Detected", "Not ready yet, see the time in the game")
	return there
}
