dm_BeesmasStep(text)
{
	static items := Map("Sunflower Seed", "Sunflower", "Strawberr", "Strawberry", "Pineapple", "Pineapple", "Blueberr", "Pine Tree")
		, bugs := Map("Ladybug", "Ladybugs", "Rhino", "RhinoBeetles", "Mantis", "Mantis", "Scorpion", "Scorpions", "Werewol", "Werewolf", "Spider", "Spider")
	letters := dm_Letters(text), field := ""
	for name in FieldDefault
		if (InStr(letters, dm_Letters(name)) && StrLen(name) > StrLen(field))
			field := name
	Has(words*)
	{
		for word in words
			if InStr(letters, word)
				return 1
		return 0
	}
	if (letters ~= "ants(?![a-z]*(from|bush))|antchaiienge|antfieid" && Has("defeat", "kiii", "chaiienge", "antfieid"))
		return {do: "machine", what: "Ant", note: "does the Ant Challenge"}
	if (Has("defeat", "kiii") || (Has("token") && letters ~= "from(rhino|iadybug|spiders|mantis|scorpion|werewo)"))
	{
		for name, bug in bugs
			if InStr(letters, dm_Letters(name))
				return {do: "bug", what: bug, note: "defeats them"}
		return {do: "wait", what: "", note: "counts when the macro defeats them"}
	}
	if (Has("donate") && Has("windshrine"))
	{
		if !(item := dm_ShrineItem(letters))
			item := RegExMatch(text, "i)Donate\s+(?:[\dIlOo][\dIlOo.,]*|an?)\s+(.+?)\s+to\s+the\s+Wind", &m) ? "=" m[1] : ""
		if (item && (count := dm_StepLeft(text)) <= (item ~= "^(Sunflower|StrawBerry|Pineapple|BlueBerry|Gumdrops|MoonCharms)$" ? 1000 : 25))
			return {do: "machine", what: "Shrine", item: item, count: count, note: "donates it at the Wind Shrine"}
		return {do: "you", what: "", note: item ? "too many to donate by itself, needs you" : "needs you"}
	}
	if Has("obtain", "share", "hivecombo", "sticker", "feed", "purchase", "buy", "badge", "discover", "ievei", "grow", "equip", "robobearschaiienge", "retroswarm")
		return {do: "you", what: "", note: "needs you"}
	if (Has("craft") && Has("ingredient", "biender", "item"))
		return {do: "machine", what: "Blender", count: dm_StepLeft(text), note: "blends gumdrops"}
	if (Has("pair") && Has("memorymatch"))
		return {do: "machine", what: "NormalMemoryMatch", note: "plays the Normal Memory Match"}
	if (letters ~= "^i?.?(use|activate|piay)" && (machine := dm_StepMachine(letters, text)))
		return machine
	if (letters ~= "^i?.?use")
		return {do: "you", what: "", note: "needs you"}
	if (Has("puffshroom"))
		return {do: "wait", what: "", note: "counts when one is there while gathering"}
	if (letters ~= "(poiien|goo)with|withthe|withbomb|biueextract|redextract|craft")
		return {do: "you", what: "", note: "needs you"}
	if Has("pianter", "fromianter", "fromieaves", "sprout")
		return {do: "wait", what: "", from: "planter", near: field, note: Has("pianter", "fromianter") ? "counts when a planter " (field = "" ? "" : "in " field " ") "is harvested" : "counts while gathering"}
	if (field != "" && Has("poiien", "goo", "token", "from"))
		return {do: "gather", what: field, note: "gathers in " field}
	for name, where in items
		if InStr(letters, dm_Letters(name))
			return {do: "gather", what: where, note: "gathers in " where}
	if RegExMatch(letters, "(red|biue|white)(poiien|goo|fiower)", &m)
	{
		fields := dm_ColourFields(m[1]), where := dm_BestField(fields)
		return {do: "gather", what: where, fields: fields, note: "gathers this colour, now in " where}
	}
	if (GatherUntilDone && PetalsUntilDone && RegExMatch(letters, "(coiiect|gather|pick).*petai"))
	{
		where := Has("green") ? "Clover" : Has("pink") ? "Strawberry" : Has("biue") ? dm_BestField(dm_ColourFields("biue")) : "Clover"
		return {do: "gather", what: where, note: "collects petals in " where}
	}
	if Has("nectar")
		return {do: "wait", what: "", from: "nectar", note: "counts with the planters and while gathering"}
	return {do: "wait", what: "", note: Has("poiien", "goo", "honey", "token", "petai", "snowfiake") ? "counts while gathering" : "counts when it happens"}
}
dm_ColourFields(colour)
{
	switch colour
	{
		case "red": return HiveBees >= 35 ? ["Pepper", "Rose", "Strawberry"] : HiveBees >= 15 ? ["Rose", "Strawberry", "Mushroom"] : HiveBees >= 5 ? ["Strawberry", "Mushroom"] : ["Mushroom"]
		case "biue": return HiveBees >= 15 ? ["Pine Tree", "Stump", "Bamboo", "Blue Flower"] : HiveBees >= 5 ? ["Bamboo", "Blue Flower"] : ["Blue Flower"]
	}
	return HiveBees >= 15 ? ["Pineapple", "Pumpkin", "Spider", "Sunflower"] : HiveBees >= 10 ? ["Pineapple", "Spider", "Sunflower"] : HiveBees >= 5 ? ["Spider", "Sunflower"] : ["Sunflower"]
}
dm_BestField(fields)
{
	static choice := Map()
	key := fields[1] fields.Length
	if (choice.Has(key) && nowUnix()-choice[key].at < 1200)
		return choice[key].field
	best := fields[1], most := 0, wants := dm_QuestWants()
	for field in fields
	{
		score := 0
		Loop 3
			try if (PlanterName%A_Index% != "None" && PlanterField%A_Index% = field)
				score += (wants.Has(PlanterNectar%A_Index%) ? 2 : 0) + (wants.Has("planter") ? 1 : 0)
		if (score && wants.Has("|" field))
			score++
		if (score > most)
			best := field, most := score
	}
	choice[key] := {field: best, at: nowUnix()}
	return best
}
dm_QuestWants()
{
	static nectars := ["Comforting", "Refreshing", "Satisfying", "Motivating", "Invigorating"]
	wants := Map()
	for quest in dm_BeesmasKnown()
	{
		if !dm_LogOn(quest)
			continue
		for step in quest.steps
		{
			if step.done
				continue
			letters := dm_Letters(step.text)
			for nectar in nectars
				if (InStr(letters, dm_Letters(nectar)) && InStr(letters, "nectar"))
					wants[nectar] := 1
			if InStr(letters, "pianter")
				wants["planter"] := 1
			for name in FieldDefault
				if (InStr(letters, dm_Letters(name)))
					wants["|" name] := 1
		}
	}
	return wants
}
dm_StepNumber(text) => (n := RegExReplace(RegExReplace(RegExReplace(text, "[Oo]", "0"), "[Il|]", "1"), "\D")) = "" ? 0 : Integer(SubStr(n, 1, 15))
dm_StepLeft(text)
{
	number := "[\dIlOo][\dIlOo.,]*"
	if (RegExMatch(text, "(?<![\w.,])(" number ")\s?/\s?(" number ")", &m) && (all := dm_StepNumber(m[2])) > (have := dm_StepNumber(m[1])))
		return all - have
	return Max(1, RegExMatch(text, "(?<!\w)(\d[\dOo.,]*)(?!\w)", &m) ? dm_StepNumber(m[1]) : 1)
}
dm_ShrineItem(letters)
{
	static items := ["sunfiowerseed", "Sunflower", "strawberr", "StrawBerry", "pineappie", "Pineapple", "biueberr", "BlueBerry", "biueextract", "BlueExtract", "redextract", "RedExtract"
		, "causticwax", "CausticWax", "enzyme", "Enzymes", "fieiddic", "FieldDice", "smoothdic", "SmoothDice", "ioadeddic", "LoadedDice", "giitter", "Glitter", "giue", "Glue", "gumdrop", "Gumdrops"
		, "hardwax", "HardWax", "softwax", "SoftWax", "swiriedwax", "SwirledWax", "mooncharm", "MoonCharms", "donate\w{0,5}oii", "Oil", "purpiepotion", "PurplePotion", "starjeiiy", "StarJelly"
		, "tropicaidrink", "TropicalDrink", "turpentine", "Turpentine", "cioudviai", "CloudVial", "antpass", "AntPass"]
	Loop items.Length//2
		if RegExMatch(letters, items[2*A_Index-1])
			return items[2*A_Index]
	return ""
}
dm_StepMachine(letters, text)
{
	static machines := ["redfieidboost|redboost", "RedBoost", "Red Booster", "biuefieidboost|biueboost", "BlueBoost", "Blue Booster", "fieidboost|mountain", "MountainBoost", "Mountain Top Booster"
		, "redportai", "Portal", "Red Portal", "yeiiowcannon", "YellowCannon", "Yellow Cannon", "biuecannon", "BlueCannon", "Blue Cannon", "biueberrydis", "BlueberryDis", "Blueberry Dispenser", "strawberrydis", "StrawberryDis", "Strawberry Dispenser", "honeydis", "HoneyDis", "Honey Dispenser"
		, "treatdis", "TreatDis", "Treat Dispenser", "giuedis", "GlueDis", "Glue Dispenser", "royaijeiiydis", "RoyalJellyDis", "Royal Jelly Dispenser", "weaithciock", "Clock", "Wealth Clock"
		, "memorymatch", "NormalMemoryMatch", "Normal Memory Match"]
	if InStr(letters, "redcannon")
		return {do: "wait", what: "", note: "counts on the way to the fields"}
	Loop machines.Length//3
		if RegExMatch(letters, machines[3*A_Index-2])
			return {do: "machine", what: machines[3*A_Index-1], count: dm_StepLeft(text), note: "uses the " machines[3*A_Index]}
	return 0
}
dm_QuestMachine()
{
	for quest in dm_LogActive()
		for step in quest.steps
		{
			if (step.done || (plan := dm_BeesmasStep(step.text)).do != "machine")
				continue
			key := quest.letters "|" plan.what, fill := Floor(dm_StepFill(step)*1000), known := dm_Kept("MachineUse", key), times := known//1000000
			if dm_Until("Machine", key)
				continue
			if (known && plan.what != "Blender")
			{
				if (fill > Mod(known, 1000000))
					times := 0
				else if (times >= 2)
				{
					dm_Kept("MachineUse", key, 0), dm_Until("Machine", key, 21600)
					dm_setStatus("Skipping", quest.title "`n" plan.note ": used twice without progress, again in 6 hours")
					continue
				}
			}
			if !dm_QuestMachineReady(plan)
				continue
			dm_setStatus("Quest", quest.title "`n" RegExReplace(dm_QuestStepText({text: step.text, done: 0, part: ""}), " \(\)$"))
			dm_Kept("MachineUse", key, Min(times+1, 9)*1000000 + fill)
			if !(done := dm_QuestMachineUse(plan))
				dm_Until("Machine", key, 3600)
			dm_AppendFile("settings\diagnostics\quests\machines.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") "  " quest.title "  " plan.what (plan.HasOwnProp("item") ? " " plan.item " x" plan.count : "") (done ? "  used" : "  not used") "`n")
			dm_LogRenew([quest])
			return 1
		}
	return 0
}
dm_QuestMachineReady(plan)
{
	global
	switch plan.what
	{
		case "Shrine": return nowUnix()-LastShrine > 3600
		case "Blender": return !BlenderCheck && nowUnix() > QuestBlendUntil
		case "Ant": return AntPassNum > 0 || dm_ClaimReady("AntPass")
		case "Portal", "YellowCannon", "BlueCannon": return 1
	}
	if (plan.what ~= "Boost$")
		return dm_ClaimReady(plan.what)
	return !%plan.what%Check && dm_ClaimReady(plan.what)
}
dm_QuestMachineUse(plan)
{
	global
	local name := plan.what, before
	switch name
	{
		case "Shrine": return dm_QuestDonate(plan.item, plan.count)
		case "Blender": return dm_QuestBlend(plan.count)
		case "Portal": return dm_QuestRide("redportal", "Red Portal")
		case "YellowCannon", "BlueCannon": return dm_QuestRide(name, StrReplace(name, "Cannon", " Cannon"))
		case "Ant":
			before := AntPassCheck, AntPassCheck := 1, QuestAnt := 1
			try dm_Ant()
			finally AntPassCheck := before, QuestAnt := 0
			return 1
		case "RedBoost", "BlueBoost", "MountainBoost":
			dm_toBooster(StrLower(StrReplace(name, "Boost")))
			return dm_ClaimResult(name) = "claimed"
	}
	before := %name%Check, %name%Check := 1
	try (name = "NormalMemoryMatch") ? dm_MemoryMatch("Normal") : Visits.List.Has(name) ? Visits.Go(name) : dm_%name%()
	finally %name%Check := before
	return dm_ClaimResult(name) = "claimed"
}
dm_ShrineShows(name)
{
	dm_GamePlace()
	pBM := Gdip_BitmapFromScreen(windowX+Floor(0.515*windowWidth)-205 "|" windowY+Floor(0.535*windowHeight)-75 "|180|60")
	text := dm_Ocr.Text(pBM, 3), Gdip_DisposeImage(pBM)
	return dm_SameItem(text, name)
}
dm_BlenderShows(name, &last := "")
{
	dm_GamePlace()
	pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2-90 "|" windowY+Floor(0.48*windowHeight)-155 "|340|46")
	text := dm_Ocr.Text(pBM, 2), Gdip_DisposeImage(pBM), last := text
	return dm_SameItem(text, name)
}
dm_SameItem(text, name)
{
	a := Plain(text), b := Plain(name)
	return a != "" && b != "" && (InStr(a, b) = 1 || dm_NearlySame(a, b))
	Plain(t) => StrReplace(StrReplace(RegExReplace(dm_Letters(t), "s$"), "d", "p"), "v", "y")
}
dm_QuestDonate(item, count)
{
	global ShrineCheck, ShrineItem1, ShrineItem2, ShrineAmount1, ShrineIndex1, ShrineRot
	keep := [ShrineCheck, ShrineItem1, ShrineItem2, ShrineAmount1, ShrineIndex1, ShrineRot]
	ShrineItem1 := item, ShrineItem2 := "None", ShrineAmount1 := count, ShrineIndex1 := 2, ShrineRot := 1, ShrineCheck := 1
	try dm_shrine()
	done := (ShrineIndex1 = 1)
	ShrineCheck := keep[1], ShrineItem1 := keep[2], ShrineItem2 := keep[3], ShrineAmount1 := keep[4], ShrineIndex1 := keep[5], ShrineRot := keep[6]
	for name in ["ShrineCheck", "ShrineIndex1", "ShrineRot"]
		IniWrite %name%, "settings\dm_config.ini", "Shrine", name
	Desk.Show("ShrineItem1")
	return done
}
dm_QuestBlend(count)
{
	global QuestBlendUntil, QuestBlendCount
	read := ""
	Loop 2
	{
		dm_Reset(), dm_GamePlace(hwnd := dm_Game())
		dm_setStatus("Traveling", "Blender" ((A_Index > 1) ? " (Attempt 2)" : ""))
		dm_gotoCollect("Blender")
		if (dm_imgSearch("e_button.png", 30, "high")[1] != 0)
			continue
		Press(500), x := windowX+windowWidth//2, y := windowY+Floor(0.48*windowHeight), fetched := 0
		if (BlenderWindow.State() = "open")
			Hit(230, 130), Sleep(500)
		if (BlenderWindow.State() = "busy")
		{
			Hit(-250, -200), QuestBlendUntil := nowUnix()+1800, Save()
			dm_setStatus("Confirmed", "Blender is still busy")
			return 1
		}
		if (BlenderWindow.State() = "done")
			Hit(-120, 120), Sleep(1500), fetched := 1
		if (fetched && QuestBlendCount)
		{
			Hit(-250, -200), QuestBlendUntil := 0, QuestBlendCount := 0, Save()
			dm_setStatus("Collected", "Blender")
			return 1
		}
		Loop 60
		{
			if dm_BlenderShows("Gumdrops", &shown := "")
			{
				Sleep 200
				if BlenderWindow.Lacks()
				{
					Hit(-250, -200)
					dm_setStatus("Failed", "Blender: not enough for gumdrops")
					return 0
				}
				Hit(0, 130), Sleep(150), MouseMove(x-60, y+140), Sleep(150)
				Loop Min(count, 100)-1
				{
					Click
					Sleep 30
				}
				Sleep(200), Hit(70, 130), Sleep(400)
				Hit(-250, -200)
				QuestBlendCount := count, QuestBlendUntil := nowUnix()+Min(count, 100)*300, Save()
				dm_setStatus("Collected", "Blender: started " Min(count, 100) " gumdrops")
				return 1
			}
			(A_Index <= 20) && read .= shown " / ", Hit(230, 110), Sleep(200)
		}
		Hit(-250, -200)
	}
	dm_setStatus("Failed", "Blender")
	(read != "") && dm_AppendFile("settings\diagnostics\quests\machines.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") "  Blender, names read: " read "`n")
	return 0
	Press(wait)
	{
		dm_PressE()
		Sleep wait
	}
	Hit(dx, dy)
	{
		MouseMove x+dx, y+dy
		Sleep 150
		Click
	}
	Save()
	{
		IniWrite QuestBlendUntil, "settings\dm_config.ini", "Quests", "QuestBlendUntil"
		IniWrite QuestBlendCount, "settings\dm_config.ini", "Quests", "QuestBlendCount"
	}
}
dm_QuestRide(place, name)
{
	Loop 2
	{
		dm_Reset()
		dm_setStatus("Traveling", name ((A_Index > 1) ? " (Attempt 2)" : ""))
		dm_gotoCollect(place)
		if (dm_imgSearch("e_button.png", 30, "high")[1] = 0)
		{
			dm_PressE()
			Sleep 3000
			dm_setStatus("Collected", name)
			return 1
		}
	}
	dm_setStatus("Failed", name ": not found")
	return 0
}
