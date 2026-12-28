/*
Diablo Macro - feature test
Written for Diablo Macro on 2026-12-23. Licensed under GPL-3.0, see LICENSE.md.

If settings\test_plan.txt exists when the macro is started, the macro carries out that list instead of its normal loop:
goes to each place in turn, notes whether it was found and saves a picture. Finished lines are taken off the list, so a
stopped test carries on where it was. Results: settings\test_results.txt and settings\diagnostics\test.

One step per line:
	reset						return to the hive and check it is recognised
	field|Pine Tree				travel to a field
	planter|Pine Tree			travel to a planter spot
	plant|PlasticPlanter|Clover	place a planter from the inventory and take it back again straight away
	hive|Pine Tree				travel to a field, walk back to the hive and convert
	hive|Mushroom|settings\walk.ahk	the same with another walk home, from a file
	collect|clock				travel to a machine, dispenser or event spot and look for its E prompt (doesn't press it)
	booster|blue				the same for a field booster
	giver|black					the same for a quest giver
	path|gtc-clock				walk a route from the paths folder, read again from disk, and look for the E prompt
	here|gtc-clock				the same from where the character stands, without going to the hive first
	set|ClockCheck|1			change a setting, until the list ends
	look						save pictures in eight directions, 45 degrees apart
	keys|{o 5}					press keys in the game
	call|dm_Clock				run one feature as it runs in the main loop (more fields are passed on as arguments)
	pause|10					do nothing for this many seconds
	night|20					wait up to this many minutes for night in the game
	wait|10						wait up to this many minutes for more steps to be added to the list
	loop						end the list here and go on with the normal loop
*/

dm_FeatureTest(){
	static plan := "settings\test_plan.txt", sets := "settings\test_sets.txt"
	if !FileExist(plan)
		return
	dm_setStatus("Begin", "Feature test")
	if FileExist(sets) ; after a restart in the middle of the list
		for line in StrSplit(FileRead(sets, "UTF-8"), "`n", "`r")
			if (line != "")
				RunStep(StrSplit(line, "|", " `t"))
	Loop
	{
		if dm_NightInterrupt() ; as in the main loop, night comes first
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
	global HiveConfirmed := 0 ; the last step may have ended anywhere: the first trip after the test starts with a reset
	dm_setStatus("End", "Feature test") ; an empty list goes on with the normal loop as well
	return

	; take the first line off the list, or only look at it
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
				static background := Map("StingerCheck", 4, "NightMemoryMatchCheck", 7) ; the watcher script keeps its own copy of these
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
				dm_createPath(dm_NatroNames(FileRead("paths\" step[2] ".ahk")))
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T120 L"
				dm_endWalk()
				Sleep 700
				return "walked"

			case "walk": ; walk|direction the camera faces|route, see routes.ahk
				dm_setStatus("Traveling", "Test: " step[3])
				dm_WalkRoute(step[3], step[2])
				Sleep 700
				return "walked, " ((dm_imgSearch("e_button.png", 30, "high")[1] = 0) ? "E prompt" : "no E prompt")

			case "on": ; on|from|to[|route]: from one field straight to another
				HiveConfirmed := 0, dm_Reset(0, 0, 0)
				dm_setStatus("Traveling", "Test: " step[2] " to " step[3])
				dm_gotoField(step[2])
				dm_setSprinkler(step[2], FieldDefault[step[2]]["sprinkler"], FieldDefault[step[2]]["distance"])
				Report(line, "at the start", 0), begin := A_TickCount
				dm_WalkRoute(step.Has(4) ? step[4] : dm_FieldRoute(step[2], step[3]), dm_FieldFace(step[2]), dm_FieldFace(step[3]))
				begin := Round((A_TickCount - begin)/1000, 1)
				Sleep 700
				return "walked in " begin " s, see picture"

			case "plant":
				global PlanterName1, PlanterField1, PlanterHarvestNow1
				placed := dm_PlacePlanter(step[2], step[3], 1)
				Report(line, "placing returned " placed ", last status: " state ": " StrReplace(objective, "`n", " "), Round((A_TickCount - start) / 1000))
				if (placed != "placed")
					return ""
				PlanterName1 := step[2], PlanterField1 := step[3], PlanterHarvestNow1 := 1
				return "harvesting returned " dm_FetchPlanter(1) ", last status: " state ": " StrReplace(objective, "`n", " ")

			case "reset":
				HiveConfirmed := 0
				dm_Reset(0, 0, 0)
				return HiveConfirmed ? "FOUND hive" : "NOT FOUND"
		}
		HiveConfirmed := 0, dm_Reset(0, 0, 0)
		global BeesAsleep := 0 ; a walk doesn't need the bees
		dm_setStatus("Traveling", "Test: " step[1] " " step[2])
		switch step[1], 0
		{
			case "field": dm_gotoField(step[2])
			case "planter": dm_gotoPlanter(step[2])
			case "collect": dm_gotoCollect(step[2])
			case "booster": dm_gotoBooster(step[2])
			case "hive":
				dm_gotoField(step[2])
				if !dm_walkFrom(step[2], (step.Length > 2) ? FileRead(step[3]) : "")
					return "BLOCKED, reset"
				return dm_findHiveSlot() ? "FOUND hive" : "NOT FOUND"
			case "giver", "path":
				dm_createPath((step[1] = "path") ? dm_NatroNames(FileRead("paths\" step[2] ".ahk")) : paths["gtq"][step[2]])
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
		return (dm_imgSearch("e_button.png", 30, "high")[1] = 0) ? "FOUND E prompt" : "NOT FOUND"
	}

	SetGlobal(name, value)
	{
		global
		%name% := value
	}

	Report(line, result, seconds)
	{
		static n := 0, folder := "settings\diagnostics\test"
		DirCreate folder
		picture := FormatTime(, "HHmmss") "-" RegExReplace(line, "[^\w-]+", "-") ".jpg"
		GetRobloxClientPos()
		if (windowWidth > 0)
			pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight), Gdip_SaveBitmapToFile(pBM, folder "\" picture, 80), Gdip_DisposeImage(pBM)
		dm_AppendFile("settings\test_results.txt", FormatTime(, "HH:mm:ss") "`t" line "`t" result "`t" seconds "s`t" picture "`r`n")
	}
}
