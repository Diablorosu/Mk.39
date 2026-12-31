dm_FeatureTest(){
	static plan := "settings\test_plan.txt", sets := "settings\test_sets.txt", olds := Map()
	if !FileExist(plan)
		return
	dm_setStatus("Begin", "Feature test")
	if FileExist(sets)
		for line in StrSplit(FileRead(sets, "UTF-8"), "`n", "`r")
			if (line != "")
				RunStep(StrSplit(line, "|", " `t"))
	Loop
	{
		if dm_NightInterrupt()
		{
			start := A_TickCount, dm_Night()
			Report("night between steps", "last status: " state ": " StrReplace(objective, "`n", " "), Round((A_TickCount - start) / 1000))
		}
		if !(line := NextLine())
			break
		step := StrSplit(line, "|", " `t"), start := A_TickCount
		if (step[1] = "loop")
		{
			try FileDelete plan
			try FileDelete sets
			PutBack()
			global HiveConfirmed := 0
			dm_setStatus("End", "Feature test")
			return
		}
		if (step[1] = "wait")
		{
			dm_setStatus("Waiting", "for the next test")
			while (!NextLine(1) && !dm_NightInterrupt() && (A_TickCount - start < step[2] * 60000))
				Sleep 1000
			continue
		}
		if (step[1] = "night")
		{
			dm_setStatus("Waiting", "for night")
			while (CheckNight != 1 && A_TickCount - start < step[2] * 60000)
				Sleep 1000
		}
		if (step[1] = "set")
			FileAppend line "`n", sets, "UTF-8-RAW"
		try result := RunStep(step)
		catch as e
			result := "ERROR " e.Message " (" e.What " line " e.Line " " e.Extra ")"
		if (result != "")
			Report(line, result, Round((A_TickCount - start) / 1000))
	}
	try FileDelete plan
	try FileDelete sets
	PutBack()
	global HiveConfirmed := 0
	dm_setStatus("End", "Feature test")
	return
	NextLine(peek := 0)
	{
		try text := FileRead(plan, "UTF-8")
		catch
			return ""
		text := LTrim(text, "`r`n`t " Chr(0xFEFF))
		if (text = "")
			return ""
		line := Trim((pos := InStr(text, "`n")) ? SubStr(text, 1, pos - 1) : text, "`r`n`t ")
		if !peek
			f := FileOpen(plan, "w", "UTF-8-RAW"), f.Write(pos ? SubStr(text, pos + 1) : ""), f.Close()
		return line
	}
	RunStep(step)
	{
		global HiveConfirmed
		switch step[1], 0
		{
			case "pause":
				Sleep step[2] * 1000
				return ""
			case "night":
				return (CheckNight = 1) ? "FOUND night" : "NOT FOUND"
			case "set":
				SetGlobal(step[2], step[3])
				static background := Map("StingerCheck", 4, "NightMemoryMatchCheck", 7)
				if background.Has(step[2])
					PostSubmacroMessage("background", 0x5554, background[step[2]], step[3])
				return ""
			case "call":
				name := step[2], step.RemoveAt(1, 2)
				value := %name%(step*)
				Sleep 500
				return "done" ((IsSet(value) && !IsObject(value)) ? ", returned " value : "") ", last status: " state ": " StrReplace(objective, "`n", " ")
			case "look":
				Loop 8
				{
					Report("look|" (A_Index - 1) * 45, "picture", 0)
					Send "{" RotRight "}"
					Sleep 700
				}
				return ""
			case "keys":
				Send step[2]
				Sleep 700
				return "sent"
			case "here":
				dm_createPath(dm_OwnNames(FileRead("paths\" step[2] ".ahk")))
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T120 L"
				dm_endWalk()
				Sleep 700
				return "walked"
			case "walk":
				dm_setStatus("Traveling", "Test: " step[3])
				dm_WalkRoute(step[3], step[2])
				Sleep 700
				return "walked, " ((dm_imgSearch("e_button.png", 30, "high")[1] = 0) ? "E prompt" : "no E prompt")
			case "on":
				HiveConfirmed := 0, dm_Reset(0, 0, 0)
				dm_setStatus("Traveling", "Test: " step[2] " to " step[3])
				dm_gotoField(step[2])
				dm_setSprinkler(step[2], FieldPlan.Best(step[2])["sprinkler"], FieldPlan.Best(step[2])["distance"])
				Report(line, "at the start", 0), begin := A_TickCount
				dm_WalkRoute(step.Has(4) ? step[4] : dm_FieldRoute(step[2], step[3]), dm_FieldFace(step[2]), dm_FieldFace(step[3]))
				begin := Round((A_TickCount - begin)/1000, 1)
				Sleep 700
				return "walked in " begin " s, see picture"
			case "plant":
				global PlanterName1, PlanterName2, PlanterName3
				slot := 0
				Loop 3
					if (!slot && PlanterName%A_Index% = "None")
						slot := A_Index
				if !slot
					return "ERROR no free slot"
				placed := dm_PlacePlanter(step[2], step[3], slot)
				Report(line, "placing returned " placed ", last status: " state ": " StrReplace(objective, "`n", " "), Round((A_TickCount - start) / 1000))
				if (placed != "placed")
					return ""
				dm_PlanterFill(slot, step[2], step[3], "None", nowUnix() - 1), dm_PlanterSet("PlanterHarvestNow", slot, 1)
				IniWrite nowUnix(), "settings\dm_config.ini", "Planters", "PlanterPlaced" slot
				IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
				Loop 2
					if (PlanterName%slot% != "None")
						tries := A_Index, dm_FetchPlanter(slot)
				return (PlanterName%slot% = "None" ? "FOUND, fetched at try " tries : "NOT FETCHED") ", last status: " state ": " StrReplace(objective, "`n", " ")
			case "train":
				; the same boss again and again and nothing else, until it is beaten, isn't there three times or the hours are over
				gone := 0, fights := 0, end := A_TickCount + (step.Has(3) ? step[3] : 6) * 3600000
				while (A_TickCount < end && gone < 3) {
					result := RunStep(["boss", step[2]]), Report("train|" step[2] "|" (fights += 1), result, Round((A_TickCount - start) / 1000))
					if (SubStr(result, 1, 3) = "won")
						break
					gone := (InStr(result, "missing") = 1 || InStr(result, "later") = 1) ? gone + 1 : 0
					if (InStr(result, "stop") = 1)
						DisconnectCheck(), Sleep(5000)
				}
				return fights " fights"
			case "boss":
				; one fight, one try, whatever the settings say
				HiveConfirmed := 0, dm_Reset(0, 0, 0)
				if ((fight := Bosses.%step[2]%()) = "won")
					Bosses.Note(step[2]), dm_CountUp("BossKills")
				return (fight || "not won") (youDied ? ", died" : "") ", last status: " state ": " StrReplace(objective, "`n", " ")
			case "reset":
				HiveConfirmed := 0
				dm_Reset(0, 0, 0)
				return HiveConfirmed ? "FOUND hive" : "NOT FOUND"
		}
		HiveConfirmed := 0, dm_Reset(0, 0, 0)
		global BeesAsleep := 0
		dm_setStatus("Traveling", "Test: " step[1] " " step[2])
		switch step[1], 0
		{
			case "field": dm_gotoField(step[2])
			case "planter": dm_gotoPlanter(step[2])
			case "collect": dm_gotoCollect(step[2])
			case "booster": dm_gotoBooster(step[2])
			case "hive", "trip":
				dm_gotoField(step[2])
				if (step[1] = "trip")
					GatherFirst(step[2], step[3]), step := ["hive", step[2]]
				if !dm_walkFrom(step[2], (step.Length > 2) ? FileRead(step[3]) : "")
					return "BLOCKED, reset"
				return dm_findHiveSlot() ? "FOUND hive" : "NOT FOUND"
			case "giver", "path":
				dm_createPath((step[1] = "path") ? dm_OwnNames(FileRead("paths\" step[2] ".ahk")) : (dm_FileWay("gtq", step[2]) || dm_OwnWay("gtq", step[2])))
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T120 L"
				dm_endWalk()
				if (step[1] = "giver")
					dm_FindGiver(step[2])
			default: return "ERROR unknown step"
		}
		Sleep 700
		if (step[1] = "field" || step[1] = "planter")
			return "arrived, see picture"
		return (dm_imgSearch("e_button.png", 30, "high")[1] = 0) ? "FOUND E prompt" : dm_SignRed() ? "FOUND red sign" : "NOT FOUND"
	}
	GatherFirst(field, seconds)
	{
		; gathers first, so that the walk home starts with the Haste and the place a real trip ends with
		global fieldOverrideReason := "Test", FieldUntilMins
		FieldPlan.Take(field), FieldPlan.Begin(), FieldUntilMins := Ceil(seconds / 60)
		dm_setSprinkler(field, FieldSprinklerLoc, FieldSprinklerDist), dm_TurnCamera(1), dm_PatternKeys()
		trip := GatherTrip({there: 0, from: 0, to: 0}), trip.limit := Integer(seconds), trip.Mouse(), trip.Run(), dm_setShiftLock(0), dm_TurnCamera(-1), dm_OpenMenu()
	}
	SetGlobal(name, value)
	{
		if !olds.Has(name)
			try olds[name] := dm_Global(name)
		dm_Global(name, value)
	}
	PutBack()
	{
		for name, value in olds.Clone()
			RunStep(["set", name, value])
	}
	Report(line, result, seconds)
	{
		static n := 0, folder := "settings\diagnostics\test"
		DirCreate folder
		picture := FormatTime(, "HHmmss") "-" RegExReplace(line, "[^\w-]+", "-") ".jpg"
		dm_GamePlace()
		if (windowWidth > 0)
			pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight), Gdip_SaveBitmapToFile(pBM, folder "\" picture, 80), Gdip_DisposeImage(pBM)
		dm_AppendFile("settings\test_results.txt", FormatTime(, "HH:mm:ss") "`t" line "`t" result "`t" seconds "s`t" picture "`r`n")
	}
}
dm_Global(name, value?) {
	global
	if IsSet(value)
		%name% := value
	return %name%
}
dm_PhotographItems() => ItemList.Photograph()
