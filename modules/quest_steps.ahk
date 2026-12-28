/*
Diablo Macro - what the steps of a quest ask for, and the machines they need
Written for Diablo Macro on 2026-12-27. Licensed under GPL-3.0, see LICENSE.md.

Every quest in the quest log is done by the same rules, whoever has given it (beesmas_quests.ahk; Polar Bear, Black Bear, Bucko Bee, Riley Bee,
Brown Bear and Honey Hunt keep their own, quests.ahk). A step is one of these:
	gather   pollen, goo or tokens that need a certain field or colour
	bug      mobs that the macro defeats
	machine  something that is used at a machine: Wind Shrine, Blender, field boosters, dispensers, Ant Challenge, Red Portal, cannons ...
	wait     counts by itself while the macro does other things: tokens, nectar, petals, honey ...
	you      left out: stickers, hive combos, tools, badges, and items that are used by hand
The kinds of steps are from the quest pages of https://bee-swarm-simulator.fandom.com and from real quest logs.
*/

; ---- steps ----
; what the macro can do for a step: {do, what, note, fields: the fields that are as good, item, count}
dm_BeesmasStep(text)
{
	static items := Map("Sunflower Seed", "Sunflower", "Strawberr", "Strawberry", "Pineapple", "Pineapple", "Blueberr", "Pine Tree") ; dropped in these fields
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

	; the Ant Challenge: ants of all kinds, its score, and pollen from its field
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
		if !(item := dm_ShrineItem(letters)) ; no picture of it: found by its name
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
		return {do: "you", what: "", note: "needs you"} ; an item, used by hand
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
	if Has("nectar")
		return {do: "wait", what: "", from: "nectar", note: "counts with the planters and while gathering"}
	return {do: "wait", what: "", note: Has("poiien", "goo", "honey", "token", "petai", "snowfiake") ? "counts while gathering" : "counts when it happens"}
}
; where a colour is gathered, the best field first
dm_ColourFields(colour)
{
	switch colour
	{
		case "red": return HiveBees >= 35 ? ["Pepper", "Rose", "Strawberry"] : HiveBees >= 15 ? ["Rose", "Strawberry", "Mushroom"] : HiveBees >= 5 ? ["Strawberry", "Mushroom"] : ["Mushroom"]
		case "biue": return HiveBees >= 15 ? ["Pine Tree", "Stump", "Bamboo", "Blue Flower"] : HiveBees >= 5 ? ["Bamboo", "Blue Flower"] : ["Blue Flower"]
	}
	return HiveBees >= 15 ? ["Pineapple", "Pumpkin", "Spider", "Sunflower"] : HiveBees >= 10 ? ["Pineapple", "Spider", "Sunflower"] : HiveBees >= 5 ? ["Spider", "Sunflower"] : ["Sunflower"]
}
; Of fields that are equally good for a step: the one where other steps get on as well. A planter grows faster while the macro gathers
; beside it, so that is a field with a planter whose nectar or tokens a quest asks for. The choice is kept for 20 minutes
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
		if (score && wants.Has("|" field)) ; another step asks for this very field
			score++
		if (score > most)
			best := field, most := score
	}
	choice[key] := {field: best, at: nowUnix()}
	return best
}
; what the open steps that count by themselves ask for: the names of nectars, "planter", and "|Field"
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
; a number as Windows reads it: "1.OOO" -> 1000, "l" -> 1
dm_StepNumber(text) => (n := RegExReplace(RegExReplace(RegExReplace(text, "[Oo]", "0"), "[Il|]", "1"), "\D")) = "" ? 0 : Integer(SubStr(n, 1, 15))
; how many a step still needs, at least 1: "Craft 27 Ingredients with the Blender. 1/27" -> 26
dm_StepLeft(text)
{
	number := "[\dIlOo][\dIlOo.,]*"
	if (RegExMatch(text, "(?<![\w.,])(" number ")\s?/\s?(" number ")", &m) && (all := dm_StepNumber(m[2])) > (have := dm_StepNumber(m[1])))
		return all - have
	return Max(1, RegExMatch(text, "(?<!\w)(\d[\dOo.,]*)(?!\w)", &m) ? dm_StepNumber(m[1]) : 1)
}
; the item of a donation, as the Wind Shrine's pictures are called. "" when there is no picture of it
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
; "Use the Red Field Booster 5 Times" -> its machine, 0 when the macro doesn't know it. The Coconut Dispenser is left out: a boss lives beside it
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

; ---- machines ----
; Uses one machine that a quest asks for, if one is ready. The quests are looked at in the order of the list. A machine that was used twice
; without its step moving is left alone for six hours
dm_QuestMachine()
{
	global BeesmasScanned, QuestLogRead
	static used := Map(), rests := Map()
	for quest in dm_LogActive()
		for step in quest.steps
		{
			if (step.done || (plan := dm_BeesmasStep(step.text)).do != "machine")
				continue
			key := quest.letters "|" plan.what, fill := dm_StepFill(step)
			if (rests.Has(key) && nowUnix() < rests[key])
				continue
			if (used.Has(key) && plan.what != "Blender") ; the Blender counts later, it looks after itself
			{
				if (fill > used[key].fill)
					used.Delete(key)
				else if (used[key].times >= 2)
				{
					used.Delete(key), rests[key] := nowUnix()+21600
					dm_setStatus("Skipping", quest.title "`n" plan.note ": used twice without progress, again in 6 hours")
					continue
				}
			}
			if !dm_QuestMachineReady(plan)
				continue
			dm_setStatus("Quest", quest.title "`n" RegExReplace(dm_QuestStepText({text: step.text, done: 0, part: ""}), " \(\)$"))
			times := used.Has(key) ? used[key].times : 0, used[key] := {fill: fill, times: times+1}
			if !(done := dm_QuestMachineUse(plan)) ; it couldn't be reached or used
				rests[key] := nowUnix()+3600
			dm_AppendFile("settings\diagnostics\quests\machines.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") "  " quest.title "  " plan.what (plan.HasOwnProp("item") ? " " plan.item " x" plan.count : "") (done ? "  used" : "  not used") "`n")
			BeesmasScanned := 0, QuestLogRead := 0 ; look what it has brought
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
		case "Blender": return !BlenderCheck && nowUnix() > QuestBlendUntil ; the player's own recipes count as well
		case "Ant": return AntPassNum > 0 || dm_ClaimReady("AntPass")
		case "Portal", "YellowCannon", "BlueCannon": return 1
	}
	if (plan.what ~= "Boost$")
		return dm_ClaimReady(plan.what)
	return !%plan.what%Check && dm_ClaimReady(plan.what) ; when it is switched on, it is used anyway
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
			before := AntPassCheck, AntPassCheck := 1, QuestAnt := 1 ; also fetches the free pass
			try dm_Ant()
			finally AntPassCheck := before, QuestAnt := 0
			return 1
		case "RedBoost", "BlueBoost", "MountainBoost":
			dm_updateAction("Booster"), dm_toBooster(StrLower(StrReplace(name, "Boost")))
			return dm_ClaimResult(name) = "claimed"
	}
	; switched on for this one visit
	before := %name%Check, %name%Check := 1
	try (name = "NormalMemoryMatch") ? dm_MemoryMatch("Normal") : dm_%name%()
	finally %name%Check := before
	return dm_ClaimResult(name) = "claimed"
}
; does the window of the Wind Shrine show the item with this name? The name stands left of its picture
dm_ShrineShows(name)
{
	GetRobloxClientPos()
	pBM := Gdip_BitmapFromScreen(windowX+Floor(0.515*windowWidth)-205 "|" windowY+Floor(0.535*windowHeight)-75 "|180|60")
	text := dm_Ocr.Text(pBM, 3), Gdip_DisposeImage(pBM)
	return dm_SameItem(text, name)
}
; does the window of the Blender show this item? By its name above the ingredients: "- Moon Charm -"
dm_BlenderShows(name, &last := "")
{
	GetRobloxClientPos()
	pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2-90 "|" windowY+Floor(0.48*windowHeight)-155 "|340|46")
	text := dm_Ocr.Text(pBM, 2), Gdip_DisposeImage(pBM), last := text
	return dm_SameItem(text, name)
}
; "Moon Charm" and "MoonCharms", "Sunflower Seed" and "Sunflower"
dm_SameItem(text, name)
{
	a := Plain(text), b := Plain(name)
	return a != "" && b != "" && (InStr(a, b) = 1 || dm_NearlySame(a, b))
	Plain(t) => StrReplace(StrReplace(RegExReplace(dm_Letters(t), "s$"), "d", "p"), "v", "y") ; read in the game: "GumdroDs", "Star Jellv"
}
; donates an item at the Wind Shrine, with the shrine's own settings put back afterwards
dm_QuestDonate(item, count)
{
	global ShrineCheck, ShrineItem1, ShrineItem2, ShrineAmount1, ShrineIndex1, ShrineRot
	keep := [ShrineCheck, ShrineItem1, ShrineItem2, ShrineAmount1, ShrineIndex1, ShrineRot], shown := MainGui["ShrineData1"].Text
	ShrineItem1 := item, ShrineItem2 := "None", ShrineAmount1 := count, ShrineIndex1 := 2, ShrineRot := 1, ShrineCheck := 1 ; one of two, so the shrine isn't switched off
	try dm_shrine()
	done := (ShrineIndex1 = 1)
	ShrineCheck := keep[1], ShrineItem1 := keep[2], ShrineItem2 := keep[3], ShrineAmount1 := keep[4], ShrineIndex1 := keep[5], ShrineRot := keep[6]
	for name in ["ShrineCheck", "ShrineIndex1", "ShrineRot"]
		IniWrite %name%, "settings\dm_config.ini", "Shrine", name
	MainGui["ShrineData1"].Text := shown
	return done
}
; the Blender for a quest: fetches what is finished, else starts gumdrops, which cost the least
dm_QuestBlend(count)
{
	global QuestBlendUntil, QuestBlendCount
	read := ""
	Loop 2
	{
		dm_updateAction("Collect"), dm_Reset(), GetRobloxClientPos(hwnd := GetRobloxHWND())
		dm_setStatus("Traveling", "Blender" ((A_Index > 1) ? " (Attempt 2)" : ""))
		dm_gotoCollect("Blender")
		if (dm_imgSearch("e_button.png", 30, "high")[1] != 0)
			continue
		Press(500), x := windowX+windowWidth//2, y := windowY+Floor(0.48*windowHeight), fetched := 0
		if Sees("CancelCraft", 2, 7)
			Hit(230, 130), Sleep(500)
		if Sees("EndCraftR", 3, 6) ; still busy
		{
			Hit(-250, -200), QuestBlendUntil := nowUnix()+1800, Save()
			dm_setStatus("Confirmed", "Blender is still busy")
			return 1
		}
		if Sees("EndCraftG", 4, 6)
			Hit(-120, 120), Sleep(1500), fetched := 1
		if (fetched && QuestBlendCount) ; first look at the quest whether it counts, so that nothing is blended for nothing
		{
			Hit(-250, -200), QuestBlendUntil := 0, QuestBlendCount := 0, Save()
			dm_setStatus("Collected", "Blender")
			return 1
		}
		Loop 60
		{
			if (Sees("GumdropsB", 2, 4, 170, 245) || dm_BlenderShows("Gumdrops", &shown := ""))
			{
				Sleep 200
				if Sees("NoItems", 2, 1, 553)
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
		dm_SendInput "{" SC_E " down}"
		Sleep 100
		dm_SendInput "{" SC_E " up}"
		Sleep wait
	}
	Hit(dx, dy)
	{
		MouseMove x+dx, y+dy
		Sleep 150
		Click
	}
	Sees(name, variation, way, w := 550, h := 400)
	{
		pBM := Gdip_BitmapFromScreen(x-275 "|" y-220 "|" w "|" h)
		found := Gdip_ImageSearch(pBM, bitmaps[name], , , , , , variation, , way) > 0
		Gdip_DisposeImage(pBM)
		return found
	}
	Save()
	{
		IniWrite QuestBlendUntil, "settings\dm_config.ini", "Quests", "QuestBlendUntil"
		IniWrite QuestBlendCount, "settings\dm_config.ini", "Quests", "QuestBlendCount"
	}
}
; the Red Portal, the Yellow or the Blue Cannon: once in a visit, they all lead far away and don't lead back
dm_QuestRide(place, name)
{
	Loop 2
	{
		dm_updateAction("Quest"), dm_Reset()
		dm_setStatus("Traveling", name ((A_Index > 1) ? " (Attempt 2)" : ""))
		dm_gotoCollect(place)
		if (dm_imgSearch("e_button.png", 30, "high")[1] = 0)
		{
			dm_SendInput "{" SC_E " down}"
			Sleep 100
			dm_SendInput "{" SC_E " up}"
			Sleep 3000
			dm_setStatus("Collected", name)
			return 1
		}
	}
	dm_setStatus("Failed", name ": not found")
	return 0
}
