/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; IMPORT PATTERNS AND PATHS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; assign scan codes to key variables
TCFBKey:=FwdKey:="sc011" ; w
TCLRKey:=LeftKey:="sc01e" ; a
AFCFBKey:=BackKey:="sc01f" ; s
AFCLRKey:=RightKey:="sc020" ; d
RotLeft:="sc033" ; ,
RotRight:="sc034" ; .
RotUp:="sc149" ; PgUp
RotDown:="sc151" ; PgDn
ZoomIn:="sc017" ; i
ZoomOut:="sc018" ; o
SC_E:="sc012" ; e
SC_R:="sc013" ; r
SC_L:="sc026" ; l
SC_Esc:="sc001" ; Esc
SC_Enter:="sc01c" ; Enter
SC_LShift:="sc02a" ; LShift
SC_Space:="sc039" ; Space
SC_1:="sc002" ; 1
SC_Slash  := "sc035" ; /

; import patterns and syntax check
dm_importPatterns()
{
	global patterns := Map()
	patterns.CaseSense := 0
	global patternlist := []

	installedPatternHashes := []



	if FileExist("settings\imported\patterns.ahk")
		file := FileOpen("settings\imported\patterns.ahk", "r"), imported := file.Read(), file.Close()
	else
		imported := ""

	if FileExist("settings\imported\patternHashes.ahk")
		getHashes()
	else
		hashDefaults()

	import := ""
	Loop Files A_WorkingDir "\patterns\*.ahk"
	{
		if Trails.Has(RegExReplace(A_LoopFileName, "i)\.ahk$")) ; an older version of a pattern that is in lib\Trails.ahk now
			continue
		bypassWarning := 0
		file := FileOpen(A_LoopFilePath, "r"), pattern := dm_NatroNames(file.Read()), file.Close()
		if RegexMatch(pattern, "im)patterns\[")
			MsgBox
			(
			"Pattern '" A_LoopFileName "' seems to be deprecated!
			This means the pattern will NOT work!
			Check for an updated version of the pattern
			or ask the creator to update it"
			), "Error", 0x40010 " T60"
		if !InStr(imported, imported_pattern := '("' (pattern_name := StrReplace(A_LoopFileName, "." A_LoopFileExt)) '")`r`n' pattern '`r`n`r`n') 
		{
			patternhash := FileFingerprint(A_LoopFilePath)
			for hash in installedPatternHashes {
				if patternhash = hash {
					bypassWarning := 1
				}
			}
			if !bypassWarning {
				MsgBox(
					(
						'IMPORTANT!! READ THIS WHOLE MESSAGE

						Pattern files can execute any AutoHotkey code, including potentially malicious code.
						You should only run patterns from sources you trust.

						We provide a few sources for trusted pattern downloads, including:
						
						- Our discord server, in the #patterns channel
						- https://github.com/NatroTeam/Paths-Patterns, a collection of verified patterns

						We review every pattern or path submitted to these sources, so you can be sure that they are 100% safe.

						HOWEVER, you should not download a pattern from a stranger telling you to test out their pattern.
						If all else fails, just download it from the sources above.


						IMPORTANT!! READ THIS WHOLE MESSAGE
						'
					), "Pattern Import Warning", 0x40030
				)
				if (MsgBox("Do you FULLY trust the pattern " pattern_name " and want to import it?", "Pattern Import Confirmation", 0x40004 " T60") != "Yes")
					continue
			}
			script :=
			(
			'
			#NoTrayIcon
			#SingleInstance Off
			#Warn All, StdOut

			' dm_KeyVars() '

			size:=1, reps:=1, facingcorner:=0
			FieldName:=FieldPattern:=FieldPatternSize:=FieldReturnType:=FieldSprinklerLoc:=FieldRotateDirection:=""
			FieldUntilPack:=FieldPatternReps:=FieldPatternShift:=FieldSprinklerDist:=FieldRotateTimes:=FieldDriftCheck:=FieldPatternInvertFB:=FieldPatternInvertLR:=FieldUntilMins:=0

			Walk(param1, param2?) => ""
			HyperSleep(param1) => ""
			dm_Walk(param1, param2, param3?, param4?) => ""
			Gdip_ImageSearch(*) => ""
			Gdip_BitmapFromBase64(*) => ""
			dm_CameraRotation(param1, param2) => ""

			' pattern '

			'
			)

			exec := ComObject("WScript.Shell").Exec('"' exe_path64 '" /script /Validate /ErrorStdOut *'), exec.StdIn.Write(script), exec.StdIn.Close()
			if (stdout := exec.StdOut.ReadAll())
			{
				MsgBox
				(
				"Unable to import '" pattern_name "' pattern!
				Click 'OK' to continue loading the macro without this pattern installed, otherwise fix the error and reload the macro.

				The error found on loading is stated below:
				" stdout
				), "Unable to Import Pattern!", 0x40010 " T60"
				continue
			}
		}

		import .= imported_pattern
		patternlist.Push(pattern_name)
		patterns[pattern_name] := pattern
	}

	for name in Trails.Names()
		patterns[name] := Trails.Code(name), patternlist.Push(name)
	names := ""
	for name in patternlist
		names .= name "`n"
	patternlist := StrSplit(Sort(RTrim(names, "`n")), "`n")

	if (import != imported)
		file := FileOpen(A_WorkingDir "\settings\imported\patterns.ahk", "w-d"), file.Write(import), file.Close()


	hashDefaults(){
		hashes := []

		output := FileOpen(A_WorkingDir "\settings\imported\patternHashes.ahk", "w-d")

		loop files "patterns/*.ahk" {
			fileHash := FileFingerprint(A_LoopFileFullPath)
			hashes.push(fileHash)
		}

		output.Write(JSON.stringify(hashes))
		output.Close()
		installedPatternHashes := hashes
	}
	getHashes() => (installedPatternHashes := JSON.parse(FileRead("settings\imported\patternHashes.ahk")))
}
dm_importPatterns()

; paths and patterns written for Natro work too: use the names these functions have here
dm_NatroNames(code) => RegExReplace(code, "i)\bnm_(?=(Walk|CameraRotation|gotoRamp|gotoCannon|Reset)\()", "dm_")

; import paths
dm_importPaths()
{
	static path_names := Map(
		"gtb", ["blue", "mountain", "red"], ; go to (field) booster
		"gtc", ["clock", "antpass", "robopass", "honeydis", "treatdis", "blueberrydis", "strawberrydis", "coconutdis", "gluedis", "royaljellydis", "blender", "windshrine", ; go to collect (machine)
				"stockings", "wreath", "feast", "gingerbread", "snowmachine", "candles", "samovar", "lidart", "gummybeacon", "rbpdelevel", ; beesmas
				"honeylb", "honeystorm", "stickerstack", "stickerprinter", "normalmm", "megamm", "nightmm", "extrememm", "wintermm", "redportal", "yellowcannon", "bluecannon", ; other
				"treatdis-normalmm", "honeydis-antpass", "clock-blueberrydis", "blueberrydis-strawberrydis"], ; from one machine to the next, see trips.ahk
		"gtf", ["bamboo", "blueflower", "cactus", "clover", "coconut", "dandelion", "mountaintop", "mushroom", "pepper", "pinetree", "pineapple", "pumpkin",
				"rose", "spider", "strawberry", "stump", "sunflower"], ; go to field
		"gtp", ["bamboo", "blueflower", "cactus", "clover", "coconut", "dandelion", "mountaintop", "mushroom", "pepper", "pinetree", "pineapple", "pumpkin",
				"rose", "spider", "strawberry", "stump", "sunflower"], ; go to planter
		"gtq", ["black", "brown", "bucko", "honey", "polar", "riley",
				"bee", "mother", "panda", "science", "onett", "dapper", "stick", "robo", "spirit", "gummy"], ; go to questgiver
		"wf",  ["bamboo", "blueflower", "cactus", "clover", "coconut", "dandelion", "mountaintop", "mushroom", "pepper", "pinetree", "pineapple", "pumpkin",
				"rose", "spider", "strawberry", "stump", "sunflower"]  ; walk from (field to hive)
	)

	global paths := Map()
	paths.CaseSense := 0

	for k, list in path_names
	{
		(paths[k] := Map()).CaseSense := 0
		for v in list
		{
			try {
				file := FileOpen(A_WorkingDir "\paths\" k "-" v ".ahk", "r"), paths[k][v] := dm_NatroNames(file.Read()), file.Close()
				if regexMatch(paths[k][v], "im)paths\[")
					MsgBox
					(
					"Path '" k '-' v "' seems to be deprecated!
					This means the macro will NOT work correctly!
					Check for an updated version of the path or
					restore the default path"
					), "Error", 0x40010 " T60"
			}
			catch
				MsgBox
				(
				"Could not find the '" k '-' v "' path!
				This means the macro will NOT work correctly!
				Make sure the path exists in the 'paths' folder and redownload if it doesn't!"
				), "Error", 0x40010 " T60"
		}
	}
}
dm_importPaths()
