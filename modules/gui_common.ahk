/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; GUI FUNCTIONS
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;buttons
; Space or Enter pressed while a button happens to have the focus doesn't count, a click by mouse or by a screen reader does
dm_ButtonMeant() => !(GetKeyState("Space", "P") || GetKeyState("Enter", "P"))
dm_StartButton(GuiCtrl, *){
	if dm_ButtonMeant()
		SetTimer start, -50
}
dm_PauseButton(GuiCtrl, *){
	if dm_ButtonMeant()
		return dm_pause()
}
dm_StopButton(GuiCtrl, *){
	if dm_ButtonMeant()
		return stop()
}

;save GUI position (on exit)
dm_saveGUIPos(){
	global GuiX, GuiY
	wp := Buffer(44)
	DllCall("GetWindowPlacement", "UInt", MainGui.Hwnd, "Ptr", wp)
	x := NumGet(wp, 28, "Int"), y := NumGet(wp, 32, "Int")
	if (x > 0)
		try IniWrite x, "settings\dm_config.ini", "Settings", "GuiX"
	if (y > 0)
		try IniWrite y, "settings\dm_config.ini", "Settings", "GuiY"
}

;tab (un)lock
dm_LockTabs(lock:=1){
	static repaint := ObjBindMethod(MainGui, "Upkeep")
	MainGui.Soon(400)
	SetTimer(repaint, lock ? 1000 : 0) ; while the macro runs, boxes drawn at a busy moment get their colours back
	static tabs := ["Gather","Collect","Boost","Quests","Planters","Status","Settings","Misc","Trips"]
	global bitmaps

	;controls outside tabs
	if (lock = 1)
	{
		MainGui["CurrentFieldUp"].Enabled := 0
		MainGui["CurrentFieldDown"].Enabled := 0
		c := "Lock"
	}
	else
	{
		MainGui["CurrentFieldUp"].Enabled := 1
		MainGui["CurrentFieldDown"].Enabled := 1
		c := "UnLock"
	}

	for i,tab in tabs
		dm_Tab%tab%%c%()
}
dm_TabGatherLock(){
	global
	MainGui["FieldName1"].Enabled := 0
	MainGui["FieldPattern1"].Enabled := 0
	MainGui["FieldPatternSize1UpDown"].Enabled := 0
	MainGui["FieldPatternReps1"].Enabled := 0
	MainGui["FieldPatternShift1"].Enabled := 0
	MainGui["FieldPatternInvertFB1"].Enabled := 0
	MainGui["FieldPatternInvertLR1"].Enabled := 0
	MainGui["FieldUntilMins1"].Enabled := 0
	MainGui["FieldUntilPack1UpDown"].Enabled := 0
	MainGui["FieldSprinklerDist1"].Enabled := 0
	MainGui["FieldRotateTimes1"].Enabled := 0
	MainGui["FieldDriftCheck1"].Enabled := 0
	MainGui["FRD1Left"].Enabled := 0
	MainGui["FRD1Right"].Enabled := 0
	MainGui["FRT1Left"].Enabled := 0
	MainGui["FRT1Right"].Enabled := 0
	MainGui["FSL1Left"].Enabled := 0
	MainGui["FSL1Right"].Enabled := 0
	MainGui["FDCHelp1"].Enabled := 0
	MainGui["CopyGather1"].Enabled := 0
	MainGui["PasteGather1"].Enabled := 0
	MainGui["SaveFieldDefault1"].Enabled := 0
	MainGui["FieldName2"].Enabled := 0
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
	MainGui["PasteGather2"].Enabled := 0
	MainGui["SaveFieldDefault2"].Enabled := 0
	MainGui["FieldName3"].Enabled := 0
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
	MainGui["PasteGather3"].Enabled := 0
	MainGui["SaveFieldDefault3"].Enabled := 0
}
dm_TabGatherUnLock(){
	global
	MainGui["FieldName1"].Enabled := 1
	MainGui["FieldName2"].Enabled := 1
	MainGui["FieldPattern1"].Enabled := 1
	MainGui["FieldPatternSize1UpDown"].Enabled := 1
	MainGui["FieldPatternReps1"].Enabled := 1
	MainGui["FieldPatternShift1"].Enabled := 1
	MainGui["FieldPatternInvertFB1"].Enabled := 1
	MainGui["FieldPatternInvertLR1"].Enabled := 1
	MainGui["FieldUntilMins1"].Enabled := 1
	MainGui["FieldUntilPack1UpDown"].Enabled := 1
	MainGui["FieldSprinklerDist1"].Enabled := 1
	MainGui["FieldRotateTimes1"].Enabled := 1
	MainGui["FieldDriftCheck1"].Enabled := 1
	MainGui["FRD1Left"].Enabled := 1
	MainGui["FRD1Right"].Enabled := 1
	MainGui["FRT1Left"].Enabled := 1
	MainGui["FRT1Right"].Enabled := 1
	MainGui["FSL1Left"].Enabled := 1
	MainGui["FSL1Right"].Enabled := 1
	MainGui["FDCHelp1"].Enabled := 1
	MainGui["CopyGather1"].Enabled := 1
	MainGui["PasteGather1"].Enabled := 1
	MainGui["PasteGather2"].Enabled := 1
	MainGui["SaveFieldDefault1"].Enabled := 1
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
	}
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
	}
}
dm_TabCollectLock(){
	global
	;collect
	MainGui["BlenderAddSlot"].Enabled := 0
	MainGui["BlenderAdd1"].Enabled := 0
	MainGui["BlenderAdd2"].Enabled := 0
	MainGui["BlenderAdd3"].Enabled := 0
	MainGui["BlenderAmount"].Enabled := 0
	MainGui["BlenderIndex"].Enabled := 0
	MainGui["BlenderIndexOption"].Enabled := 0
	MainGui["BlenderLeft"].Enabled := 0
	MainGui["BlenderRight"].Enabled := 0
	MainGui["ClockCheck"].Enabled := 0
	MainGui["MondoBuffCheck"].Enabled := 0
	MainGui["MondoSecs"].Enabled := 0
	MainGui["MLDLeft"].Enabled := 0
	MainGui["MLDRight"].Enabled := 0
	MainGui["MALeft"].Enabled := 0
	MainGui["MARight"].Enabled := 0
	MainGui["RoboPassCheck"].Enabled := 0
	MainGui["HoneystormCheck"].Enabled := 0
	MainGui["AntPassCheck"].Enabled := 0
	MainGui["AntPassBuyCheck"].Enabled := 0
	MainGui["APALeft"].Enabled := 0
	MainGui["APARight"].Enabled := 0
	MainGui["HoneyDisCheck"].Enabled := 0
	MainGui["TreatDisCheck"].Enabled := 0
	MainGui["BlueberryDisCheck"].Enabled := 0
	MainGui["StrawberryDisCheck"].Enabled := 0
	MainGui["CoconutDisCheck"].Enabled := 0
	MainGui["RoyalJellyDisCheck"].Enabled := 0
	MainGui["GlueDisCheck"].Enabled := 0
	MainGui["BeesmasGatherInterruptCheck"].Enabled := 0
	MainGui["StockingsCheck"].Enabled := 0
	MainGui["WreathCheck"].Enabled := 0
	MainGui["FeastCheck"].Enabled := 0
	MainGui["RBPDelevelCheck"].Enabled := 0
	MainGui["GingerbreadCheck"].Enabled := 0
	MainGui["SnowMachineCheck"].Enabled := 0
	MainGui["CandlesCheck"].Enabled := 0
	MainGui["WinterMemoryMatchCheck"].Enabled := 0
	MainGui["SamovarCheck"].Enabled := 0
	MainGui["LidArtCheck"].Enabled := 0
	MainGui["GummyBeaconCheck"].Enabled := 0
	MainGui["NormalMemoryMatchCheck"].Enabled := 0
	MainGui["MegaMemoryMatchCheck"].Enabled := 0
	MainGui["NightMemoryMatchCheck"].Enabled := 0
	MainGui["ExtremeMemoryMatchCheck"].Enabled := 0
	MainGui["MemoryMatchOptions"].Enabled := 0
	;kill
	MainGui["BugRunCheck"].Enabled := 0
	MainGui["MonsterRespawnTime"].Enabled := 0
	MainGui["MonsterRespawnTimeHelp"].Enabled := 0
	MainGui["BugrunInterruptCheck"].Enabled := 0
	MainGui["BugrunLadybugsCheck"].Enabled := 0
	MainGui["BugrunRhinoBeetlesCheck"].Enabled := 0
	MainGui["BugrunSpiderCheck"].Enabled := 0
	MainGui["BugrunMantisCheck"].Enabled := 0
	MainGui["BugrunScorpionsCheck"].Enabled := 0
	MainGui["BugrunWerewolfCheck"].Enabled := 0
	MainGui["BugrunLadybugsLoot"].Enabled := 0
	MainGui["BugrunRhinoBeetlesLoot"].Enabled := 0
	MainGui["BugrunSpiderLoot"].Enabled := 0
	MainGui["BugrunMantisLoot"].Enabled := 0
	MainGui["BugrunScorpionsLoot"].Enabled := 0
	MainGui["BugrunWerewolfLoot"].Enabled := 0
	MainGui["StingerCheck"].Enabled := 0
	MainGui["StingerDailyBonusCheck"].Enabled := 0
	MainGui["StingerCloverCheck"].Enabled := 0
	MainGui["StingerSpiderCheck"].Enabled := 0
	MainGui["StingerCactusCheck"].Enabled := 0
	MainGui["StingerRoseCheck"].Enabled := 0
	MainGui["StingerMountainTopCheck"].Enabled := 0
	MainGui["StingerPepperCheck"].Enabled := 0
	MainGui["TunnelBearCheck"].Enabled := 0
	MainGui["TunnelBearBabyCheck"].Enabled := 0
	MainGui["KingBeetleCheck"].Enabled := 0
	MainGui["KingBeetleBabyCheck"].Enabled := 0
	MainGui["KingBeetleAmuletMode"].Enabled := 0
	MainGui["StumpSnailCheck"].Enabled := 0
	MainGui["ShellAmuletMode"].Enabled := 0
	MainGui["SnailHealthEdit"].Enabled := 0
	MainGui["SnailTimeUpDown"].Enabled := 0
	MainGui["CommandoCheck"].Enabled := 0
	MainGui["ChickLevel"].Enabled := 0
	MainGui["ChickHealthEdit"].Enabled := 0
	MainGui["ChickTimeUpDown"].Enabled := 0
	MainGui["BossConfigHelp"].Enabled := 0
}
dm_TabCollectUnLock(){
	global
	;collect
	MainGui["BlenderAddSlot"].Enabled := 1
	MainGui["BlenderAdd1"].Enabled := 1
	MainGui["BlenderAdd2"].Enabled := 1
	MainGui["BlenderAdd3"].Enabled := 1
	MainGui["BlenderAmount"].Enabled := 1
	MainGui["BlenderIndexOption"].Enabled := 1
	MainGui["BlenderIndex"].Enabled := 1
	MainGui["BlenderLeft"].Enabled := 1
	MainGui["BlenderRight"].Enabled := 1
	MainGui["ClockCheck"].Enabled := 1
	MainGui["MondoBuffCheck"].Enabled := 1
	MainGui["MondoSecs"].Enabled := 1
	MainGui["MLDLeft"].Enabled := 1
	MainGui["MLDRight"].Enabled := 1
	MainGui["MALeft"].Enabled := 1
	MainGui["MARight"].Enabled := 1
	MainGui["RoboPassCheck"].Enabled := 1
	MainGui["HoneystormCheck"].Enabled := 1
	MainGui["AntPassCheck"].Enabled := 1
	MainGui["AntPassBuyCheck"].Enabled := 1
	MainGui["APALeft"].Enabled := 1
	MainGui["APARight"].Enabled := 1
	MainGui["HoneyDisCheck"].Enabled := 1
	MainGui["TreatDisCheck"].Enabled := 1
	MainGui["BlueberryDisCheck"].Enabled := 1
	MainGui["StrawberryDisCheck"].Enabled := 1
	MainGui["CoconutDisCheck"].Enabled := 1
	MainGui["RoyalJellyDisCheck"].Enabled := 1
	MainGui["GlueDisCheck"].Enabled := 1
	if (beesmasActive = 1)
	{
		MainGui["BeesmasGatherInterruptCheck"].Enabled := 1
		MainGui["StockingsCheck"].Enabled := 1
		MainGui["WreathCheck"].Enabled := 1
		MainGui["FeastCheck"].Enabled := 1
		MainGui["RBPDelevelCheck"].Enabled := 1
		MainGui["GingerbreadCheck"].Enabled := 1
		MainGui["SnowMachineCheck"].Enabled := 1
		MainGui["CandlesCheck"].Enabled := 1
		MainGui["WinterMemoryMatchCheck"].Enabled := 1
		MainGui["SamovarCheck"].Enabled := 1
		MainGui["LidArtCheck"].Enabled := 1
		MainGui["GummyBeaconCheck"].Enabled := 1
	}
	MainGui["NormalMemoryMatchCheck"].Enabled := 1
	MainGui["MegaMemoryMatchCheck"].Enabled := 1
	MainGui["NightMemoryMatchCheck"].Enabled := 1
	MainGui["ExtremeMemoryMatchCheck"].Enabled := 1
	MainGui["MemoryMatchOptions"].Enabled := 1
	;kill
	MainGui["BugRunCheck"].Enabled := 1
	MainGui["MonsterRespawnTime"].Enabled := 1
	MainGui["MonsterRespawnTimeHelp"].Enabled := 1
	MainGui["BugrunInterruptCheck"].Enabled := 1
	MainGui["BugrunLadybugsCheck"].Enabled := 1
	MainGui["BugrunRhinoBeetlesCheck"].Enabled := 1
	MainGui["BugrunSpiderCheck"].Enabled := 1
	MainGui["BugrunMantisCheck"].Enabled := 1
	MainGui["BugrunScorpionsCheck"].Enabled := 1
	MainGui["BugrunWerewolfCheck"].Enabled := 1
	MainGui["BugrunLadybugsLoot"].Enabled := 1
	MainGui["BugrunRhinoBeetlesLoot"].Enabled := 1
	MainGui["BugrunSpiderLoot"].Enabled := 1
	MainGui["BugrunMantisLoot"].Enabled := 1
	MainGui["BugrunScorpionsLoot"].Enabled := 1
	MainGui["BugrunWerewolfLoot"].Enabled := 1
	MainGui["StingerCheck"].Enabled := 1
	if (StingerCheck = 1)
	{
		MainGui["StingerDailyBonusCheck"].Enabled := 1
		MainGui["StingerCloverCheck"].Enabled := 1
		MainGui["StingerSpiderCheck"].Enabled := 1
		MainGui["StingerCactusCheck"].Enabled := 1
		MainGui["StingerRoseCheck"].Enabled := 1
		MainGui["StingerMountainTopCheck"].Enabled := 1
		MainGui["StingerPepperCheck"].Enabled := 1
	}
	MainGui["TunnelBearCheck"].Enabled := 1
	MainGui["TunnelBearBabyCheck"].Enabled := 1
	MainGui["KingBeetleCheck"].Enabled := 1
	MainGui["KingBeetleBabyCheck"].Enabled := 1
	MainGui["KingBeetleAmuletMode"].Enabled := 1
	MainGui["StumpSnailCheck"].Enabled := 1
	MainGui["ShellAmuletMode"].Enabled := 1
	MainGui["SnailHealthEdit"].Enabled := 1
	MainGui["SnailTimeUpDown"].Enabled := 1
	MainGui["CommandoCheck"].Enabled := 1
	MainGui["ChickLevel"].Enabled := 1
	MainGui["ChickHealthEdit"].Enabled := 1
	MainGui["ChickTimeUpDown"].Enabled := 1
	MainGui["BossConfigHelp"].Enabled := 1
}
dm_TabBoostLock(){
	global
	MainGui["ShrineAddSlot"].Enabled := 0
	MainGui["ShrineAdd1"].Enabled := 0
	MainGui["ShrineAdd2"].Enabled := 0
	MainGui["ShrineAmount"].Enabled := 0
	MainGui["ShrineIndex"].Enabled := 0
	MainGui["ShrineIndexOption"].Enabled := 0
	MainGui["ShrineLeft"].Enabled := 0
	MainGui["ShrineRight"].Enabled := 0
	MainGui["FB1Left"].Enabled := 0
	MainGui["FB1Right"].Enabled := 0
	MainGui["FB2Left"].Enabled := 0
	MainGui["FB2Right"].Enabled := 0
	MainGui["FB3Left"].Enabled := 0
	MainGui["FB3Right"].Enabled := 0
	MainGui["FieldBoosterMinsUpDown"].Enabled := 0
	MainGui["BoostChaserCheck"].Enabled := 0
	MainGui["AutoFieldBoostButton"].Enabled := 0
	MainGui["BoostedFieldSelectButton"].Enabled := 0
	MainGui["HotbarWhile2"].Enabled := 0
	MainGui["HotbarWhile3"].Enabled := 0
	MainGui["HotbarWhile4"].Enabled := 0
	MainGui["HotbarWhile5"].Enabled := 0
	MainGui["HotbarWhile6"].Enabled := 0
	MainGui["HotbarWhile7"].Enabled := 0
	MainGui["HotbarTime2"].Enabled := 0
	MainGui["HotbarTime3"].Enabled := 0
	MainGui["HotbarTime4"].Enabled := 0
	MainGui["HotbarTime5"].Enabled := 0
	MainGui["HotbarTime6"].Enabled := 0
	MainGui["HotbarTime7"].Enabled := 0
	MainGui["HotbarMax2"].Enabled := 0
	MainGui["HotbarMax3"].Enabled := 0
	MainGui["HotbarMax4"].Enabled := 0
	MainGui["HotbarMax5"].Enabled := 0
	MainGui["HotbarMax6"].Enabled := 0
	MainGui["HotbarMax7"].Enabled := 0
	MainGui["StickerStackCheck"].Enabled := 0
	MainGui["SSILeft"].Enabled := 0
	MainGui["SSIRight"].Enabled := 0
	MainGui["SSMLeft"].Enabled := 0
	MainGui["SSMRight"].Enabled := 0
	MainGui["StickerStackTimer"].Enabled := 0
	MainGui["StickerStackItemHelp"].Enabled := 0
	MainGui["StickerStackModeHelp"].Enabled := 0
	MainGui["StickerStackHive"].Enabled := 0
	MainGui["StickerStackCub"].Enabled := 0
	MainGui["StickerStackVoucher"].Enabled := 0
	MainGui["StickerStackSkinsHelp"].Enabled := 0
	MainGui["StickerPrinterCheck"].Enabled := 0
	MainGui["SPELeft"].Enabled := 0
	MainGui["SPERight"].Enabled := 0
}
dm_TabBoostUnLock(){
	global
	MainGui["ShrineAddSlot"].Enabled := 1
	MainGui["ShrineAdd1"].Enabled := 1
	MainGui["ShrineAdd2"].Enabled := 1
	MainGui["ShrineAmount"].Enabled := 1
	MainGui["ShrineIndexOption"].Enabled := 1
	MainGui["ShrineIndex"].Enabled := 1
	MainGui["ShrineLeft"].Enabled := 1
	MainGui["ShrineRight"].Enabled := 1
	MainGui["FB1Left"].Enabled := 1
	MainGui["FB1Right"].Enabled := 1
	dm_FieldBooster()
	MainGui["FieldBoosterMinsUpDown"].Enabled := 1
	MainGui["BoostChaserCheck"].Enabled := 1
	MainGui["AutoFieldBoostButton"].Enabled := 1
	MainGui["BoostedFieldSelectButton"].Enabled := 1
	MainGui["HotbarWhile2"].Enabled := 1
	MainGui["HotbarWhile3"].Enabled := 1
	MainGui["HotbarWhile4"].Enabled := 1
	MainGui["HotbarWhile5"].Enabled := 1
	MainGui["HotbarWhile6"].Enabled := 1
	MainGui["HotbarWhile7"].Enabled := 1
	MainGui["HotbarTime2"].Enabled := 1
	MainGui["HotbarTime3"].Enabled := 1
	MainGui["HotbarTime4"].Enabled := 1
	MainGui["HotbarTime5"].Enabled := 1
	MainGui["HotbarTime6"].Enabled := 1
	MainGui["HotbarTime7"].Enabled := 1
	MainGui["HotbarMax2"].Enabled := 1
	MainGui["HotbarMax3"].Enabled := 1
	MainGui["HotbarMax4"].Enabled := 1
	MainGui["HotbarMax5"].Enabled := 1
	MainGui["HotbarMax6"].Enabled := 1
	MainGui["HotbarMax7"].Enabled := 1
	MainGui["StickerStackCheck"].Enabled := 1
	if (StickerStackCheck = 1) {
		MainGui["SSILeft"].Enabled := 1
		MainGui["SSIRight"].Enabled := 1
		MainGui["SSMLeft"].Enabled := 1
		MainGui["SSMRight"].Enabled := 1
		MainGui["StickerStackTimer"].Enabled := 1
		MainGui["StickerStackItemHelp"].Enabled := 1
		MainGui["StickerStackModeHelp"].Enabled := 1
		MainGui["StickerStackSkinsHelp"].Enabled := 1
		if InStr(StickerStackItem, "Sticker") {
			MainGui["StickerStackHive"].Enabled := 1
			MainGui["StickerStackCub"].Enabled := 1
			MainGui["StickerStackVoucher"].Enabled := 1
		}
	}
	MainGui["StickerPrinterCheck"].Enabled := 1
	if (StickerPrinterCheck = 1) {
		MainGui["SPELeft"].Enabled := 1
		MainGui["SPERight"].Enabled := 1
	}
}
dm_TabQuestsLock(){
	global
	MainGui["PolarQuestCheck"].Enabled := 0
	MainGui["PolarQuestGatherInterruptCheck"].Enabled := 0
	MainGui["BuckoQuestCheck"].Enabled := 0
	MainGui["BuckoQuestGatherInterruptCheck"].Enabled := 0
	MainGui["RileyQuestCheck"].Enabled := 0
	MainGui["RileyQuestGatherInterruptCheck"].Enabled := 0
	MainGui["HoneyQuestCheck"].Enabled := 0
	MainGui["BlackQuestCheck"].Enabled := 0
	MainGui["BrownQuestCheck"].Enabled := 0
	MainGui["BeesmasQuestCheck"].Enabled := 0
	MainGui["LogQuestCheck"].Enabled := 0
	MainGui["QuestGatherMins"].Enabled := 0
	MainGui["QuestBoostCheck"].Enabled := 0
	MainGui["QGRBLeft"].Enabled := 0
	MainGui["QGRBRight"].Enabled := 0
	MainGui["QuestPinCheck"].Enabled := 0
}
dm_TabQuestsUnLock(){
	global
	MainGui["PolarQuestCheck"].Enabled := 1
	MainGui["PolarQuestGatherInterruptCheck"].Enabled := 1
	MainGui["BuckoQuestCheck"].Enabled := 1
	MainGui["BuckoQuestGatherInterruptCheck"].Enabled := 1
	MainGui["RileyQuestCheck"].Enabled := 1
	MainGui["RileyQuestGatherInterruptCheck"].Enabled := 1
	MainGui["HoneyQuestCheck"].Enabled := 1
	MainGui["BlackQuestCheck"].Enabled := 1
	MainGui["BrownQuestCheck"].Enabled := 1
	MainGui["BeesmasQuestCheck"].Enabled := 1
	MainGui["LogQuestCheck"].Enabled := 1
	MainGui["QuestGatherMins"].Enabled := 1
	MainGui["QuestBoostCheck"].Enabled := 1
	MainGui["QGRBLeft"].Enabled := 1
	MainGui["QGRBRight"].Enabled := 1
	MainGui["QuestPinCheck"].Enabled := 1
}
dm_TabPlantersLock(){
	global
	MainGui["PlanterMode"].Enabled := 0
	;planters+
	MainGui["TimersButton"].Enabled := 0
	MainGui["NPLeft"].Enabled := 0
	MainGui["NPRight"].Enabled := 0
	Loop 5 {
		MainGui["NP" A_Index "Left"].Enabled := 0
		MainGui["NP" A_Index "Right"].Enabled := 0
	}
	MainGui["N1MinPercentUpDown"].Enabled := 0
	MainGui["N2MinPercentUpDown"].Enabled := 0
	MainGui["N3MinPercentUpDown"].Enabled := 0
	MainGui["N4MinPercentUpDown"].Enabled := 0
	MainGui["N5MinPercentUpDown"].Enabled := 0
	MainGui["MaxAllowedPlanters"].Enabled := 0
	MainGui["AutomaticHarvestInterval"].Enabled := 0
	MainGui["NectarAutoHelp"].Enabled := 0
	MainGui["HarvestFullGrown"].Enabled := 0
	MainGui["gotoPlanterField"].Enabled := 0
	MainGui["gatherFieldSipping"].Enabled := 0
	MainGui["ConvertFullBagHarvest"].Enabled := 0
	MainGui["GatherPlanterLoot"].Enabled := 0
	MainGui["HarvestInterval"].Enabled := 0
	MainGui["PlasticPlanterCheck"].Enabled := 0
	MainGui["CandyPlanterCheck"].Enabled := 0
	MainGui["BlueClayPlanterCheck"].Enabled := 0
	MainGui["RedClayPlanterCheck"].Enabled := 0
	MainGui["TackyPlanterCheck"].Enabled := 0
	MainGui["PesticidePlanterCheck"].Enabled := 0
	MainGui["HeatTreatedPlanterCheck"].Enabled := 0
	MainGui["HydroponicPlanterCheck"].Enabled := 0
	MainGui["PetalPlanterCheck"].Enabled := 0
	MainGui["PlanterOfPlentyCheck"].Enabled := 0
	MainGui["PaperPlanterCheck"].Enabled := 0
	MainGui["TicketPlanterCheck"].Enabled := 0
	MainGui["DandelionFieldCheck"].Enabled := 0
	MainGui["SunflowerFieldCheck"].Enabled := 0
	MainGui["MushroomFieldCheck"].Enabled := 0
	MainGui["BlueFlowerFieldCheck"].Enabled := 0
	MainGui["CloverFieldCheck"].Enabled := 0
	MainGui["SpiderFieldCheck"].Enabled := 0
	MainGui["StrawberryFieldCheck"].Enabled := 0
	MainGui["BambooFieldCheck"].Enabled := 0
	MainGui["PineappleFieldCheck"].Enabled := 0
	MainGui["StumpFieldCheck"].Enabled := 0
	MainGui["CactusFieldCheck"].Enabled := 0
	MainGui["PumpkinFieldCheck"].Enabled := 0
	MainGui["PineTreeFieldCheck"].Enabled := 0
	MainGui["RoseFieldCheck"].Enabled := 0
	MainGui["MountainTopFieldCheck"].Enabled := 0
	MainGui["CoconutFieldCheck"].Enabled := 0
	MainGui["PepperFieldCheck"].Enabled := 0
	;manual
	MainGui["MHILeft"].Enabled := 0
	MainGui["MHIRight"].Enabled := 0
	Static ManualPlantersControls := ["MPageLeft", "MPageRight", "MSlot1Left", "MSlot1Right", "MSlot2Left", "MSlot2Right", "MSlot3Left", "MSlot3Right"
	, "MPuffModeA", "MPuffMode1", "MPuffMode2", "MPuffMode3", "MPuffModeHelp", "MPlanterGatherA", "MPlanterGather1", "MPlanterGather2", "MPlanterGather3", "MPlanterGatherHelp", "MConvertFullBagHarvest", "MGatherPlanterLoot"
	, "MSlot1Cycle1Planter", "MSlot1Cycle2Planter", "MSlot1Cycle3Planter", "MSlot1Cycle4Planter", "MSlot1Cycle5Planter", "MSlot1Cycle6Planter", "MSlot1Cycle7Planter", "MSlot1Cycle8Planter", "MSlot1Cycle9Planter"
	, "MSlot1Cycle1Field", "MSlot1Cycle2Field", "MSlot1Cycle3Field", "MSlot1Cycle4Field", "MSlot1Cycle5Field", "MSlot1Cycle6Field", "MSlot1Cycle7Field", "MSlot1Cycle8Field", "MSlot1Cycle9Field"
	, "MSlot1Cycle1Glitter", "MSlot1Cycle2Glitter", "MSlot1Cycle3Glitter", "MSlot1Cycle4Glitter", "MSlot1Cycle5Glitter", "MSlot1Cycle6Glitter", "MSlot1Cycle7Glitter", "MSlot1Cycle8Glitter", "MSlot1Cycle9Glitter"
	, "MSlot1Cycle1AutoFull", "MSlot1Cycle2AutoFull", "MSlot1Cycle3AutoFull", "MSlot1Cycle4AutoFull", "MSlot1Cycle5AutoFull", "MSlot1Cycle6AutoFull", "MSlot1Cycle7AutoFull", "MSlot1Cycle8AutoFull", "MSlot1Cycle9AutoFull"
	, "MSlot2Cycle1Planter", "MSlot2Cycle2Planter", "MSlot2Cycle3Planter", "MSlot2Cycle4Planter", "MSlot2Cycle5Planter", "MSlot2Cycle6Planter", "MSlot2Cycle7Planter", "MSlot2Cycle8Planter", "MSlot2Cycle9Planter"
	, "MSlot2Cycle1Field", "MSlot2Cycle2Field", "MSlot2Cycle3Field", "MSlot2Cycle4Field", "MSlot2Cycle5Field", "MSlot2Cycle6Field", "MSlot2Cycle7Field", "MSlot2Cycle8Field", "MSlot2Cycle9Field"
	, "MSlot2Cycle1Glitter", "MSlot2Cycle2Glitter", "MSlot2Cycle3Glitter", "MSlot2Cycle4Glitter", "MSlot2Cycle5Glitter", "MSlot2Cycle6Glitter", "MSlot2Cycle7Glitter", "MSlot2Cycle8Glitter", "MSlot2Cycle9Glitter"
	, "MSlot2Cycle1AutoFull", "MSlot2Cycle2AutoFull", "MSlot2Cycle3AutoFull", "MSlot2Cycle4AutoFull", "MSlot2Cycle5AutoFull", "MSlot2Cycle6AutoFull", "MSlot2Cycle7AutoFull", "MSlot2Cycle8AutoFull", "MSlot2Cycle9AutoFull"
	, "MSlot3Cycle1Planter", "MSlot3Cycle2Planter", "MSlot3Cycle3Planter", "MSlot3Cycle4Planter", "MSlot3Cycle5Planter", "MSlot3Cycle6Planter", "MSlot3Cycle7Planter", "MSlot3Cycle8Planter", "MSlot3Cycle9Planter"
	, "MSlot3Cycle1Field", "MSlot3Cycle2Field", "MSlot3Cycle3Field", "MSlot3Cycle4Field", "MSlot3Cycle5Field", "MSlot3Cycle6Field", "MSlot3Cycle7Field", "MSlot3Cycle8Field", "MSlot3Cycle9Field"
	, "MSlot3Cycle1Glitter", "MSlot3Cycle2Glitter", "MSlot3Cycle3Glitter", "MSlot3Cycle4Glitter", "MSlot3Cycle5Glitter", "MSlot3Cycle6Glitter", "MSlot3Cycle7Glitter", "MSlot3Cycle8Glitter", "MSlot3Cycle9Glitter"
	, "MSlot3Cycle1AutoFull", "MSlot3Cycle2AutoFull", "MSlot3Cycle3AutoFull", "MSlot3Cycle4AutoFull", "MSlot3Cycle5AutoFull", "MSlot3Cycle6AutoFull", "MSlot3Cycle7AutoFull", "MSlot3Cycle8AutoFull", "MSlot3Cycle9AutoFull"]
	For v in ManualPlantersControls
		MainGui[v].Enabled := 0
}
dm_TabPlantersUnLock(){
	global
	MainGui["PlanterMode"].Enabled := 1
	;planters+
	MainGui["TimersButton"].Enabled := 1
	MainGui["NPLeft"].Enabled := 1
	MainGui["NPRight"].Enabled := 1
	MainGui["NP1Left"].Enabled := 1
	MainGui["NP1Right"].Enabled := 1
	dm_NectarPriority()
	MainGui["N1MinPercentUpDown"].Enabled := 1
	MainGui["N2MinPercentUpDown"].Enabled := 1
	MainGui["N3MinPercentUpDown"].Enabled := 1
	MainGui["N4MinPercentUpDown"].Enabled := 1
	MainGui["N5MinPercentUpDown"].Enabled := 1
	MainGui["MaxAllowedPlanters"].Enabled := 1
	MainGui["AutomaticHarvestInterval"].Enabled := 1
	MainGui["NectarAutoHelp"].Enabled := 1
	MainGui["HarvestFullGrown"].Enabled := 1
	MainGui["gotoPlanterField"].Enabled := 1
	MainGui["gatherFieldSipping"].Enabled := 1
	MainGui["ConvertFullBagHarvest"].Enabled := 1
	MainGui["GatherPlanterLoot"].Enabled := 1
	MainGui["HarvestInterval"].Enabled := 1
	MainGui["PlasticPlanterCheck"].Enabled := 1
	MainGui["CandyPlanterCheck"].Enabled := 1
	MainGui["BlueClayPlanterCheck"].Enabled := 1
	MainGui["RedClayPlanterCheck"].Enabled := 1
	MainGui["TackyPlanterCheck"].Enabled := 1
	MainGui["PesticidePlanterCheck"].Enabled := 1
	MainGui["HeatTreatedPlanterCheck"].Enabled := 1
	MainGui["HydroponicPlanterCheck"].Enabled := 1
	MainGui["PetalPlanterCheck"].Enabled := 1
	MainGui["PlanterOfPlentyCheck"].Enabled := 1
	MainGui["PaperPlanterCheck"].Enabled := 1
	MainGui["TicketPlanterCheck"].Enabled := 1
	MainGui["DandelionFieldCheck"].Enabled := 1
	MainGui["SunflowerFieldCheck"].Enabled := 1
	MainGui["MushroomFieldCheck"].Enabled := 1
	MainGui["BlueFlowerFieldCheck"].Enabled := 1
	MainGui["CloverFieldCheck"].Enabled := 1
	MainGui["SpiderFieldCheck"].Enabled := 1
	MainGui["StrawberryFieldCheck"].Enabled := 1
	MainGui["BambooFieldCheck"].Enabled := 1
	MainGui["PineappleFieldCheck"].Enabled := 1
	MainGui["StumpFieldCheck"].Enabled := 1
	MainGui["CactusFieldCheck"].Enabled := 1
	MainGui["PumpkinFieldCheck"].Enabled := 1
	MainGui["PineTreeFieldCheck"].Enabled := 1
	MainGui["RoseFieldCheck"].Enabled := 1
	MainGui["MountainTopFieldCheck"].Enabled := 1
	MainGui["CoconutFieldCheck"].Enabled := 1
	MainGui["PepperFieldCheck"].Enabled := 1
	;manual
	MainGui["MHILeft"].Enabled := 1
	MainGui["MHIRight"].Enabled := 1
	MainGui["MSlot1Cycle1Planter"].Enabled := 1
	MainGui["MPuffModeA"].Enabled := 1
	MainGui["MPuffModeHelp"].Enabled := 1
	MainGui["MPlanterGatherA"].Enabled := 1
	MainGui["MPlanterGatherHelp"].Enabled := 1
	MainGui["MConvertFullBagHarvest"].Enabled := 1
	MainGui["MGatherPlanterLoot"].Enabled := 1
	mp_UpdatePage()
	mp_UpdateControls()
}
dm_TabStatusLock(){
	MainGui["StatusLogReverse"].Enabled := 0
	MainGui["QueueDiscord"].Enabled := 0
	MainGui["ResetTotalStats"].Enabled := 0
	MainGui["WebhookGUI"].Enabled := 0
}
dm_TabStatusUnLock(){
	MainGui["StatusLogReverse"].Enabled := 1
	MainGui["QueueDiscord"].Enabled := 1
	MainGui["DiscordHideSmall"].Enabled := 1 ; stays usable while the macro runs
	MainGui["ResetTotalStats"].Enabled := 1
	MainGui["WebhookGUI"].Enabled := 1
}
dm_TabSettingsLock(){
	global
	MainGui["GuiTransparencyUpDown"].Enabled := 0
	MainGui["AlwaysOnTop"].Enabled := 0
	MainGui["KeyDelay"].Enabled := 0
	MainGui["MoveSpeedNum"].Enabled := 0
	MainGui["RMLeft"].Enabled := 0
	MainGui["RMRight"].Enabled := 0
	MainGui["MMLeft"].Enabled := 0
	MainGui["MMRight"].Enabled := 0
	MainGui["STLeft"].Enabled := 0
	MainGui["STRight"].Enabled := 0
	MainGui["CBLeft"].Enabled := 0
	MainGui["CBRight"].Enabled := 0
	MainGui["CMLeft"].Enabled := 0
	MainGui["CMRight"].Enabled := 0
	MainGui["ConvertMins"].Enabled := 0
	MainGui["DisableToolUse"].Enabled := 0
	try MainGui["AnnounceGuidingStar"].Enabled := 0
	try MainGui["HideErrors"].Enabled := 0
	MainGui["NewWalk"].Enabled := 0
	MainGui["HiveSlot"].Enabled := 0
	MainGui["HiveBees"].Enabled := 0
	MainGui["HiveBeesHelp"].Enabled := 0
	MainGui["PrivServer"].Enabled := 0
	MainGui["PublicFallback"].Enabled := 0
	MainGui["ResetFieldDefaultsButton"].Enabled := 0
	MainGui["ResetAllButton"].Enabled := 0
	MainGui["TestReconnectButton"].Enabled := 0
	MainGui["ReconnectMethodHelp"].Enabled := 0
	MainGui["ReconnectInterval"].Enabled := 0
	MainGui["ReconnectHour"].Enabled := 0
	MainGui["ReconnectMin"].Enabled := 0
	MainGui["ReconnectTimeHelp"].Enabled := 0
	MainGui["PublicFallbackHelp"].Enabled := 0
	MainGui["FixRobloxSettings"].Enabled := 0
	MainGui["FixRobloxHelp"].Enabled := 0
	MainGui["DetectedApplicationHelp"].Enabled := 0
	MainGui["NewWalkHelp"].Enabled := 0
	MainGui["ClaimMethodHelp"].Enabled := 0
	MainGui["ImportButton"].Enabled := MainGui["ExportButton"].Enabled := 0
}
dm_TabSettingsUnLock(){
	global
	MainGui["GuiTransparencyUpDown"].Enabled := 1
	MainGui["AlwaysOnTop"].Enabled := 1
	MainGui["KeyDelay"].Enabled := 1
	MainGui["MoveSpeedNum"].Enabled := 1
	MainGui["RMLeft"].Enabled := 1
	MainGui["RMRight"].Enabled := 1
	MainGui["MMLeft"].Enabled := 1
	MainGui["MMRight"].Enabled := 1
	MainGui["STLeft"].Enabled := 1
	MainGui["STRight"].Enabled := 1
	MainGui["CBLeft"].Enabled := 1
	MainGui["CBRight"].Enabled := 1
	MainGui["CMLeft"].Enabled := 1
	MainGui["CMRight"].Enabled := 1
	if (ConvertBalloon="every")
		MainGui["ConvertMins"].Enabled := 1
	MainGui["DisableToolUse"].Enabled := 1
	try MainGui["AnnounceGuidingStar"].Enabled := 1
	try MainGui["HideErrors"].Enabled := 1
	MainGui["NewWalk"].Enabled := 1
	MainGui["HiveSlot"].Enabled := 1
	MainGui["HiveBees"].Enabled := 1
	MainGui["HiveBeesHelp"].Enabled := 1
	MainGui["PrivServer"].Enabled := 1
	MainGui["PublicFallback"].Enabled := 1
	MainGui["ResetFieldDefaultsButton"].Enabled := 1
	MainGui["ResetAllButton"].Enabled := 1
	MainGui["TestReconnectButton"].Enabled := 1
	MainGui["ReconnectMethodHelp"].Enabled := 1
	MainGui["ReconnectInterval"].Enabled := 1
	MainGui["ReconnectHour"].Enabled := 1
	MainGui["ReconnectMin"].Enabled := 1
	MainGui["ReconnectTimeHelp"].Enabled := 1
	MainGui["PublicFallbackHelp"].Enabled := 1
	MainGui["FixRobloxSettings"].Enabled := 1
	MainGui["FixRobloxHelp"].Enabled := 1
	MainGui["DetectedApplicationHelp"].Enabled := 1
	MainGui["NewWalkHelp"].Enabled := 1
	MainGui["ClaimMethodHelp"].Enabled := 1
	MainGui["ImportButton"].Enabled := MainGui["ExportButton"].Enabled := 1
}
dm_TabMiscLock(){
	MainGui["BasicEggHatcherButton"].Enabled := 0
	MainGui["BitterberryFeederButton"].Enabled := 0
	MainGui["GenerateBeeListButton"].Enabled := 0
	MainGui["BSSCalculatorsButton"].Enabled := 0
	MainGui["AutoClickerGUI"].Enabled := 0
	MainGui["RobloxFPSButton"].Enabled := 0
	MainGui["HotkeyGUI"].Enabled := 0
	MainGui["DebugLogGUI"].Enabled := 0
	MainGui["AutoStartManagerGUI"].Enabled := 0
	MainGui["NightAnnouncementGUI"].Enabled := 0
	MainGui["DetectionCheckButton"].Enabled := 0
	MainGui["DiagnosticsFolderButton"].Enabled := 0
	MainGui["AutoMutatorButton"].Enabled := 0
}
dm_TabMiscUnLock(){
	MainGui["BasicEggHatcherButton"].Enabled := 1
	MainGui["BitterberryFeederButton"].Enabled := 1
	MainGui["GenerateBeeListButton"].Enabled := 1
	MainGui["BSSCalculatorsButton"].Enabled := 1
	MainGui["AutoClickerGUI"].Enabled := 1
	MainGui["RobloxFPSButton"].Enabled := 1
	MainGui["HotkeyGUI"].Enabled := 1
	MainGui["DebugLogGUI"].Enabled := 1
	MainGui["AutoStartManagerGUI"].Enabled := 1
	MainGui["NightAnnouncementGUI"].Enabled := 1
	MainGui["DetectionCheckButton"].Enabled := 1
	MainGui["DiagnosticsFolderButton"].Enabled := 1
	MainGui["AutoMutatorButton"].Enabled := 1
}

;update config
dm_saveConfig(GuiCtrl, *){
	global
	switch GuiCtrl.Type, 0 {
		case "DDL":
		%GuiCtrl.Name% := GuiCtrl.Text
		default: ; "CheckBox", "Edit", "UpDown", "Slider"
		%GuiCtrl.Name% := GuiCtrl.Value
	}
	IniWrite %GuiCtrl.Name%, "settings\dm_config.ini", GuiCtrl.Section, GuiCtrl.Name
}

;link buttons
GitHubRepoLink(*){
	Run "https://github.com/NatroTeam/NatroMacro"
}

;(used to update GUI with info fetched from GitHub)
AsyncHttpRequest(method, url, func?, headers?)
{
	req := ComObject("Msxml2.XMLHTTP")
	req.open(method, url, true)
	if IsSet(headers)
		for h, v in headers
			req.setRequestHeader(h, v)
	IsSet(func) && (req.onreadystatechange := func.Bind(req))
	req.send()
}

;current field up/down
dm_currentFieldUp(*){
	global CurrentField, CurrentFieldNum
	if(CurrentFieldNum=1) { ;wrap around to bottom
		if(FieldName3!="None") {
			CurrentFieldNum:=3
			CurrentField:=FieldName3
		} else if (FieldName2!="None") {
			CurrentFieldNum:=2
			CurrentField:=FieldName2
		} else {
			CurrentFieldNum:=1
			CurrentField:=FieldName1
		}
	} else if(CurrentFieldNum=2) {
		CurrentFieldNum:=1
		CurrentField:=FieldName1
	} else if(CurrentFieldNum=3) {
		CurrentFieldNum:=2
		CurrentField:=FieldName2
	}
	MainGui["CurrentField"].Text := CurrentField
	IniWrite CurrentFieldNum, "settings\dm_config.ini", "Gather", "CurrentFieldNum"
}
dm_currentFieldDown(*){
	global CurrentField, CurrentFieldNum
	if(CurrentFieldNum=1) {
		if(FieldName2!="None") {
			CurrentFieldNum:=2
			CurrentField:=FieldName2
		} else { ;default to 1
			CurrentFieldNum:=1
			CurrentField:=FieldName1
		}
	} else if(CurrentFieldNum=2) {
		if(FieldName3!="None") {
			CurrentFieldNum:=3
			CurrentField:=FieldName3
		} else { ;default to 1
			CurrentFieldNum:=1
			CurrentField:=FieldName1
		}
	} else if(CurrentFieldNum=3) {
		CurrentFieldNum:=1
		CurrentField:=FieldName1
	}
	MainGui["CurrentField"].Text := CurrentField
	IniWrite CurrentFieldNum, "settings\dm_config.ini", "Gather", "CurrentFieldNum"
}

;error balloon tip (used to show info on incorrect inputs)
dm_ShowErrorBalloonTip(Ctrl, Title, Text){
	EBT := Buffer(4 * A_PtrSize, 0)
	NumPut("UInt", 4 * A_PtrSize
		, "Ptr", StrPtr(Title)
		, "Ptr", StrPtr(Text)
		, "UInt", 3, EBT)
	DllCall("SendMessage", "UPtr", Ctrl.Hwnd, "UInt", 0x1503, "Ptr", 0, "Ptr", EBT.Ptr, "Ptr")
}

;cursor changing
SetCursor(name:=0){
    global CUSTOM_CURSOR
    static cursor_types := Map(
		"IDC_APPSTARTING", 32650,
		"IDC_ARROW", 32512,
		"IDC_CROSS", 32515,
		"IDC_HAND", 32649,
		"IDC_HELP", 32651,
		"IDC_IBEAM", 32513,
		"IDC_NO", 32648,
		"IDC_SIZEALL", 32646,
		"IDC_SIZENESW", 32643,
		"IDC_SIZENWSE", 32642,
		"IDC_SIZEWE", 32644,
		"IDC_SIZENS", 32645,
		"IDC_UPARROW", 32516,
		"IDC_WAIT", 32514
	)

	if !name {
        CUSTOM_CURSOR := 0
		DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32512, "Ptr")) ; the arrow. With none at all the mouse was invisible over the window until it reached a control
        return
    }
    CUSTOM_CURSOR := 1

    if !cursor_types.Has(name)
        throw Error("Invalid cursor type. see https://learn.microsoft.com/en-us/windows/win32/menurc/about-cursors")
    
	HCURSOR := DllCall("LoadCursor", "Ptr", 0, "uint", cursor_types[name])
	DllCall("SetCursor", "Ptr", HCURSOR)
}

;text control positioning functions
CenterText(Text1, Text2, Font, w:=260)
{
	w := Round(w*UiGui.S)
	w1 := TextExtent(Text1.Text, Font), w2 := TextExtent(Text2.Text, Font)
	Text1.Move(x1 := (w - w1 - w2)//2, , w1), Text2.Move(x1 + w1, , w2)
	Text1.Redraw(), Text2.Redraw()
}
TextExtent(text, textCtrl)
{
	hDC := DllCall("GetDC", "Ptr", textCtrl.Hwnd, "Ptr")
	hFold := DllCall("SelectObject", "Ptr", hDC, "Ptr", SendMessage(0x31, , , textCtrl), "Ptr")
	nSize := Buffer(8)
	DllCall("GetTextExtentPoint32", "Ptr", hDC, "Str", text, "Int", StrLen(text), "Ptr", nSize)
	DllCall("SelectObject", "Ptr", hDC, "Ptr", hFold)
	DllCall("ReleaseDC", "Ptr", textCtrl.Hwnd, "Ptr", hDC)
	return NumGet(nSize, 0, "UInt")
}

;miscellaneous functions
ValidateNumber(&var, default := 0) => IsNumber(var) ? var : (var := default)
ValidateInt(&var, default := 0) => IsInteger(var) ? var : (var := default)
