/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; QUESTS TAB
; ------------------------
dm_BlackQuestCheck(*){
	global
	IniWrite (BlackQuestCheck := MainGui["BlackQuestCheck"].Value), "settings\dm_config.ini", "Quests", "BlackQuestCheck"
	if (BlackQuestCheck = 1)
		MsgBox "This option only works for the repeatable quests. You must first complete the main questline before this option will work properly.", "Black Bear Quest", "Owner" MainGui.Hwnd
}
dm_BuckoQuestCheck(*){
	global
	IniWrite (BuckoQuestCheck := MainGui["BuckoQuestCheck"].Value), "settings\dm_config.ini", "Quests", "BuckoQuestCheck"
	IniWrite (BuckoQuestGatherInterruptCheck := MainGui["BuckoQuestGatherInterruptCheck"].Value), "settings\dm_config.ini", "Quests", "BuckoQuestGatherInterruptCheck"
	if ((BuckoQuestCheck = 1) && (AntPassCheck = 0)) {
		IniWrite (MainGui["AntPassCheck"].Value := AntPassCheck := 1), "settings\dm_config.ini", "Collect", "AntPassCheck"
		IniWrite (MainGui["AntPassAction"].Text := AntPassAction := "Pass"), "settings\dm_config.ini", "Collect", "AntPassAction"
		MsgBox 'Ant Pass collection has been automatically enabled so the passes can be stockpiled for the "Picnic" quest.', "Bucko Bee Quest", "Owner" MainGui.Hwnd
	}
	if BuckoQuestCheck
		petalQuestDisclaimer()
}
dm_RileyQuestCheck(*){
	global
	IniWrite (RileyQuestCheck := MainGui["RileyQuestCheck"].Value), "settings\dm_config.ini", "Quests", "RileyQuestCheck"
	IniWrite (RileyQuestGatherInterruptCheck := MainGui["RileyQuestGatherInterruptCheck"].Value), "settings\dm_config.ini", "Quests", "RileyQuestGatherInterruptCheck"
	if ((RileyQuestCheck = 1) && (AntPassCheck = 0)) {
		IniWrite (MainGui["AntPassCheck"].Value := AntPassCheck := 1), "settings\dm_config.ini", "Collect", "AntPassCheck"
		IniWrite (MainGui["AntPassAction"].Text := AntPassAction := "Pass"), "settings\dm_config.ini", "Collect", "AntPassAction"
		MsgBox 'Ant Pass collection has been automatically enabled so the passes can be stockpiled for the "Picnic" quest.', "Riley Bee Quest", "Owner" MainGui.Hwnd
	}
	if RileyQuestCheck
		petalQuestDisclaimer()
}
dm_PolarQuestCheck(*){
	global
	IniWrite (PolarQuestCheck := MainGui["PolarQuestCheck"].Value), "settings\dm_config.ini", "Quests", "PolarQuestCheck"
	if (PolarQuestCheck = 1)
		petalQuestDisclaimer()
}
dm_QuestGatherReturnBy(GuiCtrl, *){
	global QuestGatherReturnBy
	static val := ["Walk", "Reset", "Auto"], l := val.Length

	i := (QuestGatherReturnBy = "Walk") ? 1 : (QuestGatherReturnBy = "Reset") ? 2 : 3

	MainGui["QuestGatherReturnBy"].Text := QuestGatherReturnBy := val[(GuiCtrl.Name = "QGRBRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite QuestGatherReturnBy, "settings\dm_config.ini", "Quests", "QuestGatherReturnBy"
}
