/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; GATHER TAB
; ------------------------
dm_FieldSelect1(GuiCtrl?, *){
	global FieldName1, CurrentFieldNum, CurrentField
	if IsSet(GuiCtrl) {
		FieldName1 := MainGui["FieldName1"].Text
		dm_FieldDefaults(1)
		IniWrite FieldName1, "settings\dm_config.ini", "Gather", "FieldName1"
	}
	CurrentFieldNum:=1
	IniWrite CurrentFieldNum, "settings\dm_config.ini", "Gather", "CurrentFieldNum"
	MainGui["CurrentField"].Text := FieldName1
	CurrentField:=FieldName1
	dm_WebhookEasterEgg()
}
dm_FieldSelect2(GuiCtrl?, *){
	global
	if IsSet(GuiCtrl)
		FieldName2 := MainGui["FieldName2"].Text
	if(FieldName2!="none"){
		MainGui["FieldName3"].Enabled := 1
		MainGui["FieldPattern2"].Enabled := 1
		MainGui["FieldPatternSize2UpDown"].Enabled := 1
		MainGui["FieldPatternReps2"].Enabled := 1
		MainGui["FieldPatternShift2"].Enabled := 1
		MainGui["FieldPatternInvertFB2"].Enabled := 1
		MainGui["FieldPatternInvertLR2"].Enabled := 1
		MainGui["FieldUntilMins2"].Enabled := 1
		MainGui["FieldUntilPack2UpDown"].Enabled := 1
		MainGui["FieldSprinklerDist2"].Enabled := 1
		MainGui["FieldRotateTimes2"].Enabled := 1
		MainGui["FieldDriftCheck2"].Enabled := 1
		MainGui["FRD2Left"].Enabled := 1
		MainGui["FRD2Right"].Enabled := 1
		MainGui["FRT2Left"].Enabled := 1
		MainGui["FRT2Right"].Enabled := 1
		MainGui["FSL2Left"].Enabled := 1
		MainGui["FSL2Right"].Enabled := 1
		MainGui["FDCHelp2"].Enabled := 1
		MainGui["CopyGather2"].Enabled := 1
		MainGui["PasteGather3"].Enabled := 1
		MainGui["SaveFieldDefault2"].Enabled := 1
	} else {
		FieldName1 := MainGui["FieldName1"].Text
		CurrentFieldNum:=1
		IniWrite CurrentFieldNum, "settings\dm_config.ini", "Gather", "CurrentFieldNum"
		MainGui["CurrentField"].Text := FieldName1
		CurrentField:=FieldName1
		MainGui["FieldPattern2"].Enabled := 0
		MainGui["FieldPatternSize2UpDown"].Enabled := 0
		MainGui["FieldPatternReps2"].Enabled := 0
		MainGui["FieldPatternShift2"].Enabled := 0
		MainGui["FieldPatternInvertFB2"].Enabled := 0
		MainGui["FieldPatternInvertLR2"].Enabled := 0
		MainGui["FieldUntilMins2"].Enabled := 0
		MainGui["FieldUntilPack2UpDown"].Enabled := 0
		MainGui["FieldSprinklerDist2"].Enabled := 0
		MainGui["FieldRotateTimes2"].Enabled := 0
		MainGui["FieldDriftCheck2"].Enabled := 0
		MainGui["FRD2Left"].Enabled := 0
		MainGui["FRD2Right"].Enabled := 0
		MainGui["FRT2Left"].Enabled := 0
		MainGui["FRT2Right"].Enabled := 0
		MainGui["FSL2Left"].Enabled := 0
		MainGui["FSL2Right"].Enabled := 0
		MainGui["FDCHelp2"].Enabled := 0
		MainGui["CopyGather2"].Enabled := 0
		MainGui["PasteGather3"].Enabled := 0
		MainGui["SaveFieldDefault2"].Enabled := 0
		MainGui["FieldName3"].Text := "None"
		MainGui["FieldName3"].Enabled := 0
		dm_fieldSelect3(1)
	}
	if IsSet(GuiCtrl) {
		dm_FieldDefaults(2)
		IniWrite FieldName2, "settings\dm_config.ini", "Gather", "FieldName2"
	}
	dm_WebhookEasterEgg()
}
dm_FieldSelect3(GuiCtrl?, *){
	global
	if IsSet(GuiCtrl)
		FieldName3 := MainGui["FieldName3"].Text
	if(FieldName3!="none"){
		MainGui["FieldPattern3"].Enabled := 1
		MainGui["FieldPatternSize3UpDown"].Enabled := 1
		MainGui["FieldPatternReps3"].Enabled := 1
		MainGui["FieldPatternShift3"].Enabled := 1
		MainGui["FieldPatternInvertFB3"].Enabled := 1
		MainGui["FieldPatternInvertLR3"].Enabled := 1
		MainGui["FieldUntilMins3"].Enabled := 1
		MainGui["FieldUntilPack3UpDown"].Enabled := 1
		MainGui["FieldSprinklerDist3"].Enabled := 1
		MainGui["FieldRotateTimes3"].Enabled := 1
		MainGui["FieldDriftCheck3"].Enabled := 1
		MainGui["FRD3Left"].Enabled := 1
		MainGui["FRD3Right"].Enabled := 1
		MainGui["FRT3Left"].Enabled := 1
		MainGui["FRT3Right"].Enabled := 1
		MainGui["FSL3Left"].Enabled := 1
		MainGui["FSL3Right"].Enabled := 1
		MainGui["FDCHelp3"].Enabled := 1
		MainGui["CopyGather3"].Enabled := 1
		MainGui["SaveFieldDefault3"].Enabled := 1
	} else {
		FieldName1 := MainGui["FieldName1"].Text
		CurrentFieldNum:=1
		IniWrite CurrentFieldNum, "settings\dm_config.ini", "Gather", "CurrentFieldNum"
		MainGui["CurrentField"].Text := FieldName1
		CurrentField:=FieldName1
		MainGui["FieldPattern3"].Enabled := 0
		MainGui["FieldPatternSize3UpDown"].Enabled := 0
		MainGui["FieldPatternReps3"].Enabled := 0
		MainGui["FieldPatternShift3"].Enabled := 0
		MainGui["FieldPatternInvertFB3"].Enabled := 0
		MainGui["FieldPatternInvertLR3"].Enabled := 0
		MainGui["FieldUntilMins3"].Enabled := 0
		MainGui["FieldUntilPack3UpDown"].Enabled := 0
		MainGui["FieldSprinklerDist3"].Enabled := 0
		MainGui["FieldRotateTimes3"].Enabled := 0
		MainGui["FieldDriftCheck3"].Enabled := 0
		MainGui["FRD3Left"].Enabled := 0
		MainGui["FRD3Right"].Enabled := 0
		MainGui["FRT3Left"].Enabled := 0
		MainGui["FRT3Right"].Enabled := 0
		MainGui["FSL3Left"].Enabled := 0
		MainGui["FSL3Right"].Enabled := 0
		MainGui["FDCHelp3"].Enabled := 0
		MainGui["CopyGather3"].Enabled := 0
		MainGui["SaveFieldDefault3"].Enabled := 0
	}
	if IsSet(GuiCtrl) {
		dm_FieldDefaults(3)
		IniWrite FieldName3, "settings\dm_config.ini", "Gather", "FieldName3"
	}
	dm_WebhookEasterEgg()
}
dm_FieldDefaults(num){
	global FieldDefault, FieldPatternSizeArr
		, FieldName1, FieldName2, FieldName3
		, FieldPattern1, FieldPattern2, FieldPattern3
		, FieldPatternSize1, FieldPatternSize2, FieldPatternSize3
		, FieldPatternReps1, FieldPatternReps2, FieldPatternReps3
		, FieldPatternShift1, FieldPatternShift2, FieldPatternShift3
		, FieldPatternInvertFB1, FieldPatternInvertFB2, FieldPatternInvertFB3
		, FieldPatternInvertLR1, FieldPatternInvertLR2, FieldPatternInvertLR3
		, FieldUntilMins1, FieldUntilMins2, FieldUntilMins3
		, FieldUntilPack1, FieldUntilPack2, FieldUntilPack3
		, FieldReturnType1, FieldReturnType2, FieldReturnType3
		, FieldSprinklerLoc1, FieldSprinklerLoc2, FieldSprinklerLoc3
		, FieldSprinklerDist1, FieldSprinklerDist2, FieldSprinklerDist3
		, FieldRotateDirection1, FieldRotateDirection2, FieldRotateDirection3
		, FieldRotateTimes1, FieldRotateTimes2, FieldRotateTimes3
		, FieldDriftCheck1, FieldDriftCheck2, FieldDriftCheck3
		, patternlist, disableSave:=1

	FieldName%num% := MainGui["FieldName" num].Text
	if(FieldName%num%="none") {
		FieldPattern%num%:="Lines"
		FieldPatternSize%num%:="M"
		FieldPatternReps%num%:=3
		FieldPatternShift%num%:=0
		FieldPatternInvertFB%num%:=0
		FieldPatternInvertLR%num%:=0
		FieldUntilMins%num%:=15
		FieldUntilPack%num%:=95
		FieldReturnType%num%:="Walk"
		FieldSprinklerLoc%num%:="Center"
		FieldSprinklerDist%num%:=10
		FieldRotateDirection%num%:="None"
		FieldRotateTimes%num%:=1
		FieldDriftCheck%num%:=1
	} else {
		FieldPattern%num%:=FieldDefault[FieldName%num%]["pattern"]
		FieldPatternSize%num%:=FieldDefault[FieldName%num%]["size"]
		FieldPatternReps%num%:=FieldDefault[FieldName%num%]["width"]
		FieldPatternShift%num%:=FieldDefault[FieldName%num%]["shiftlock"]
		FieldPatternInvertFB%num%:=FieldDefault[FieldName%num%]["invertFB"]
		FieldPatternInvertLR%num%:=FieldDefault[FieldName%num%]["invertLR"]
		FieldUntilMins%num%:=FieldDefault[FieldName%num%]["gathertime"]
		FieldUntilPack%num%:=FieldDefault[FieldName%num%]["percent"]
		FieldReturnType%num%:=FieldDefault[FieldName%num%]["convert"]
		FieldSprinklerLoc%num%:=FieldDefault[FieldName%num%]["sprinkler"]
		FieldSprinklerDist%num%:=FieldDefault[FieldName%num%]["distance"]
		FieldRotateDirection%num%:=FieldDefault[FieldName%num%]["camera"]
		FieldRotateTimes%num%:=FieldDefault[FieldName%num%]["turns"]
		FieldDriftCheck%num%:=FieldDefault[FieldName%num%]["drift"]
	}
	MainGui["FieldPattern" num].Text := FieldPattern%num%
	MainGui["FieldPatternSize" num].Text := FieldPatternSize%num%
	MainGui["FieldPatternSize" num "UpDown"].Value := FieldPatternSizeArr[FieldPatternSize%num%]
	MainGui["FieldPatternReps" num].Value := FieldPatternReps%num%
	MainGui["FieldPatternShift" num].Value := FieldPatternShift%num%
	MainGui["FieldPatternInvertFB" num].Value := FieldPatternInvertFB%num%
	MainGui["FieldPatternInvertLR" num].Value := FieldPatternInvertLR%num%
	MainGui["FieldUntilMins" num].Value := FieldUntilMins%num%
	MainGui["FieldUntilPack" num].Text := FieldUntilPack%num%
	MainGui["FieldUntilPack" num "UpDown"].Value := FieldUntilPack%num%//5
	MainGui["FieldReturnType" num].Text := FieldReturnType%num%
	MainGui["FieldSprinklerLoc" num].Text := FieldSprinklerLoc%num%
	MainGui["FieldSprinklerDist" num].Value := FieldSprinklerDist%num%
	MainGui["FieldRotateDirection" num].Text := FieldRotateDirection%num%
	MainGui["FieldRotateTimes" num].Value := FieldRotateTimes%num%
	MainGui["FieldDriftCheck" num].Value := FieldDriftCheck%num%
	IniWrite FieldPattern%num%, "settings\dm_config.ini", "Gather", "FieldPattern" num
	IniWrite FieldPatternSize%num%, "settings\dm_config.ini", "Gather", "FieldPatternSize" num
	IniWrite FieldPatternReps%num%, "settings\dm_config.ini", "Gather", "FieldPatternReps" num
	IniWrite FieldPatternShift%num%, "settings\dm_config.ini", "Gather", "FieldPatternShift" num
	IniWrite FieldPatternInvertFB%num%, "settings\dm_config.ini", "Gather", "FieldPatternInvertFB" num
	IniWrite FieldPatternInvertLR%num%, "settings\dm_config.ini", "Gather", "FieldPatternInvertLR" num
	IniWrite FieldUntilMins%num%, "settings\dm_config.ini", "Gather", "FieldUntilMins" num
	IniWrite FieldUntilPack%num%, "settings\dm_config.ini", "Gather", "FieldUntilPack" num
	IniWrite FieldReturnType%num%, "settings\dm_config.ini", "Gather", "FieldReturnType" num
	IniWrite FieldSprinklerLoc%num%, "settings\dm_config.ini", "Gather", "FieldSprinklerLoc" num
	IniWrite FieldSprinklerDist%num%, "settings\dm_config.ini", "Gather", "FieldSprinklerDist" num
	IniWrite FieldRotateDirection%num%, "settings\dm_config.ini", "Gather", "FieldRotateDirection" num
	IniWrite FieldRotateTimes%num%, "settings\dm_config.ini", "Gather", "FieldRotateTimes" num
	IniWrite FieldDriftCheck%num%, "settings\dm_config.ini", "Gather", "FieldDriftCheck" num
	disableSave:=0
}
dm_FDCHelp(*){
	MsgBox "
	(
	DESCRIPTION:
	Field Drift Compensation is a way to stop what we call field drift (AKA falling/running out of the field.)
	Enabling this checkbox will re-align you to your saturator every so often by searching for the neon blue pixel and moving towards it.

	Note that this feature requires The Supreme Saturator, otherwise you will drift more. If you would like more info, join our Discord.
	)", "Field Drift Compensation", 0x40000
}
dm_FieldPatternSize(GuiCtrl, *){
	global
	static arr := ["XS","S","M","L","XL"]
	local k
	MainGui[k := StrReplace(GuiCtrl.Name, "UpDown")].Text := %k% := arr[GuiCtrl.Value]
	IniWrite %k%, "settings\dm_config.ini", "Gather", k
}
dm_FieldRotateDirection(GuiCtrl, *){
	global
	static val := ["None", "Left", "Right"], l := val.Length
	local i, index

	switch GuiCtrl.Name, 0
	{
		case "FRD1Left", "FRD1Right":
		index := 1
		case "FRD2Left", "FRD2Right":
		index := 2
		case "FRD3Left", "FRD3Right":
		index := 3
	}

	i := (FieldRotateDirection%index% = "None") ? 1 : (FieldRotateDirection%index% = "Left") ? 2 : 3

	MainGui["FieldRotateDirection" index].Text := FieldRotateDirection%index% := val[(GuiCtrl.Name = "FRD" index "Right") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite FieldRotateDirection%index%, "settings\dm_config.ini", "Gather", "FieldRotateDirection" index
}
dm_FieldUntilPack(GuiCtrl, *){
	global
	local k
	MainGui[k := StrReplace(GuiCtrl.Name, "UpDown")].Text := %k% := GuiCtrl.Value * 5
	IniWrite %k%, "settings\dm_config.ini", "Gather", k
}
dm_FieldReturnType(GuiCtrl, *){
	global
	static val := ["Walk", "Reset", "Auto"], l := val.Length
	local i, index

	switch GuiCtrl.Name, 0
	{
		case "FRT1Left", "FRT1Right":
		index := 1
		case "FRT2Left", "FRT2Right":
		index := 2
		case "FRT3Left", "FRT3Right":
		index := 3
	}

	i := (FieldReturnType%index% = "Walk") ? 1 : (FieldReturnType%index% = "Reset") ? 2 : 3

	MainGui["FieldReturnType" index].Text := FieldReturnType%index% := val[(GuiCtrl.Name = "FRT" index "Right") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite FieldReturnType%index%, "settings\dm_config.ini", "Gather", "FieldReturnType" index
}
dm_FieldSprinklerLoc(GuiCtrl, *){
	global
	static val := ["Center", "Upper Left", "Upper", "Upper Right", "Right", "Lower Right", "Lower", "Lower Left", "Left"], l := val.Length
	local i, index

	switch GuiCtrl.Name, 0
	{
		case "FSL1Left", "FSL1Right":
		index := 1
		case "FSL2Left", "FSL2Right":
		index := 2
		case "FSL3Left", "FSL3Right":
		index := 3
	}

	switch FieldSprinklerLoc%index%, 0
	{
		case "Center":
		i := 1
		case "Upper Left":
		i := 2
		case "Upper":
		i := 3
		case "Upper Right":
		i := 4
		case "Right":
		i := 5
		case "Lower Right":
		i := 6
		case "Lower":
		i := 7
		case "Lower Left":
		i := 8
		default:
		i := 9
	}

	MainGui["FieldSprinklerLoc" index].Text := FieldSprinklerLoc%index% := val[(GuiCtrl.Name = "FSL" index "Right") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite FieldSprinklerLoc%index%, "settings\dm_config.ini", "Gather", "FieldSprinklerLoc" index
}
dm_SaveFieldDefault(GuiCtrl, *){
	global
	local i,k,v
	i := SubStr(GuiCtrl.Name, -1)
	if (FieldName%i% != "None")
	{
		if (MsgBox("Update " FieldName%i% " default settings with the currently selected settings? These will become the default settings when you change to this field.`n`n"
			. "The macro will use the updated settings when gathering for Quests/Planters.", "Change Field Defaults", 0x40044 " Owner" MainGui.Hwnd) = "Yes")
		{
			FieldDefault[FieldName%i%]["pattern"]:=FieldPattern%i%
			FieldDefault[FieldName%i%]["size"]:=FieldPatternSize%i%
			FieldDefault[FieldName%i%]["width"]:=FieldPatternReps%i%
			FieldDefault[FieldName%i%]["shiftlock"]:=FieldPatternShift%i%
			FieldDefault[FieldName%i%]["invertFB"]:=FieldPatternInvertFB%i%
			FieldDefault[FieldName%i%]["invertLR"]:=FieldPatternInvertLR%i%
			FieldDefault[FieldName%i%]["gathertime"]:=FieldUntilMins%i%
			FieldDefault[FieldName%i%]["percent"]:=FieldUntilPack%i%
			FieldDefault[FieldName%i%]["convert"]:=FieldReturnType%i%
			FieldDefault[FieldName%i%]["sprinkler"]:=FieldSprinklerLoc%i%
			FieldDefault[FieldName%i%]["distance"]:=FieldSprinklerDist%i%
			FieldDefault[FieldName%i%]["camera"]:=FieldRotateDirection%i%
			FieldDefault[FieldName%i%]["turns"]:=FieldRotateTimes%i%
			FieldDefault[FieldName%i%]["drift"]:=FieldDriftCheck%i%
			for k,v in FieldDefault[FieldName%i%]
				IniWrite v, "settings\field_config.ini", FieldName%i%, k
		}
	}
}
dm_CopyGatherSettings(GuiCtrl, *){
	static q := Chr(34), ob := Chr(123), cb := Chr(125)
	local i := SubStr(GuiCtrl.Name, -1)
	A_Clipboard := ob q "Name" q ":" q FieldName%i% q ","
		. q "Pattern" q ":" q FieldPattern%i% q ","
		. q "DriftCheck" q ":" FieldDriftCheck%i% ","
		. q "PatternInvertFB" q ":" FieldPatternInvertFB%i% ","
		. q "PatternInvertLR" q ":" FieldPatternInvertLR%i% ","
		. q "PatternReps" q ":" FieldPatternReps%i% ","
		. q "PatternShift" q ":" FieldPatternShift%i% ","
		. q "PatternSize" q ":" q FieldPatternSize%i% q ","
		. q "ReturnType" q ":" q FieldReturnType%i% q ","
		. q "RotateDirection" q ":" q FieldRotateDirection%i% q ","
		. q "RotateTimes" q ":" FieldRotateTimes%i% ","
		. q "SprinklerDist" q ":" FieldSprinklerDist%i% ","
		. q "SprinklerLoc" q ":" q FieldSprinklerLoc%i% q ","
		. q "UntilMins" q ":" FieldUntilMins%i% ","
		. q "UntilPack" q ":" FieldUntilPack%i% cb
}
dm_PasteGatherSettings(GuiCtrl, *){
	global
	static validation := Map("DriftCheck", "^(0|1)$"
		, "PatternInvertFB", "^(0|1)$"
		, "PatternInvertLR", "^(0|1)$"
		, "PatternReps", "^[1-9]$"
		, "PatternShift", "^(0|1)$"
		, "PatternSize", "i)^(XS|S|M|L|XL)$"
		, "ReturnType", "i)^(Walk|Reset)$"
		, "RotateDirection", "i)^(None|Left|Right)$"
		, "RotateTimes", "^[1-4]$"
		, "SprinklerDist", "^([1-9]|10)$"
		, "SprinklerLoc", "i)^(Center|Upper Left|Upper|Upper Right|Right|Lower Right|Lower|Lower Left|Left)$"
		, "UntilMins", "^\d{1,4}$"
		, "UntilPack", "^(5|10|15|20|25|30|35|40|45|50|55|60|65|70|75|80|85|90|95|100)$"), q := Chr(34)
	local i := SubStr(GuiCtrl.Name, -1), obj, ctrl

	If (!RegExMatch(A_Clipboard, "^\s*\{.*\}\s*$")){
		MsgBox "Your String Format is incorrect!`nMake sure you also copy the " q "{" q " and the " q "}" q, "WARNING!!", 0x1030 " T60"
		Return
	}
	obj := json.parse(A_Clipboard)
	if obj.Has("Name") {
		if ObjHasValue(fieldnamelist, obj["Name"]) {
			FieldName%i% := obj["Name"]
			IniWrite obj["Name"], "settings\dm_config.ini", "Gather", "FieldName" i
			MainGui["FieldName" i].Text := FieldName%i%
		} else
			MsgBox "The Field Name you tried to import is NOT valid!`nMake sure you copied the string correctly.`nSpecific: " obj["Name"], "WARNING!!", 0x1030 " T60"
	}
	if obj.Has("Pattern") {
		if ObjHasValue(patternlist, obj["Pattern"]) {
			FieldPattern%i% := obj["Pattern"]
			IniWrite obj["Pattern"], "settings\dm_config.ini", "Gather", "FieldPattern" i
			MainGui["FieldPattern" i].Text := FieldPattern%i%
		} else
			MsgBox "The Pattern you tried to import is NOT valid!`nMake sure you copied the string correctly and have the pattern installed.`nSpecific: " obj["Pattern"], "WARNING!!", 0x1030 " T60"
	}
	for k,v in validation {
		if obj.Has(k) {
			if (obj[k] ~= v) {
				Field%k%%i% := obj[k]
				IniWrite obj[k], "settings\dm_config.ini", "Gather", "Field" k i
				ctrl := MainGui["Field" k i]
				switch ctrl.Type, 0 {
					case "DDL", "Text":
					ctrl.Text := obj[k]
					default:
					ctrl.Value := obj[k]
				}
			} else
				MsgBox "The item you tried to import is NOT valid!`nMake sure you copied the string correctly.`nSpecific: " k ":" obj[k], "WARNING!!", 0x1030 " T60"
		}
	}
	dm_FieldSelect%i%()
}
dm_WebhookEasterEgg(){
	global WebhookEasterEgg
	FieldName1 := MainGui["FieldName1"].Text
	FieldName2 := MainGui["FieldName2"].Text
	FieldName3 := MainGui["FieldName3"].Text
	if ((FieldName1 = FieldName2) && (FieldName2 = FieldName3))
	{
		If(MsgBox("You found an easter egg!`nEnable Rainbow Webhook?", , 0x1024 " Owner" MainGui.Hwnd) = "Yes")
			WebhookEasterEgg := 1
		else
			WebhookEasterEgg := 0
		IniWrite WebhookEasterEgg, "settings\dm_config.ini", "Status", "WebhookEasterEgg"
		PostSubmacroMessage("Status", 0x5552, 5, WebhookEasterEgg)
	}
}
