/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; PLANTERS TAB
; ------------------------
ba_planterSwitch(*){
	global
	static PlantersPlusControls := ["N1Priority","N2Priority","N3Priority","N4Priority","N5Priority"
		,"N1MinPercent","N2MinPercent","N3MinPercent","N4MinPercent","N5MinPercent"
		,"N1MinPercentUpDown","N2MinPercentUpDown","N3MinPercentUpDown","N4MinPercentUpDown","N5MinPercentUpDown"
		,"DandelionFieldCheck","SunflowerFieldCheck","MushroomFieldCheck","BlueFlowerFieldCheck","CloverFieldCheck","SpiderFieldCheck","StrawberryFieldCheck","BambooFieldCheck"
		,"PineappleFieldCheck","StumpFieldCheck","PumpkinFieldCheck","PineTreeFieldCheck","RoseFieldCheck","MountainTopFieldCheck","CactusFieldCheck","CoconutFieldCheck","PepperFieldCheck"
		,"Text1","Text2","Text3","Text4","Text5"
		,"TextLine2"
		,"TextZone1","TextZone2","TextZone3","TextZone4","TextZone5","TextZone6"
		,"NPreset","TextPresets","TextNp","TextMin"
		,"PlasticPlanterCheck","CandyPlanterCheck","BlueClayPlanterCheck","RedClayPlanterCheck","TackyPlanterCheck","PesticidePlanterCheck"
		,"HeatTreatedPlanterCheck","HydroponicPlanterCheck","PetalPlanterCheck","PlanterOfPlentyCheck","PaperPlanterCheck","TicketPlanterCheck"
		,"TextHarvest","HarvestFullGrown","gotoPlanterField","gatherFieldSipping","TextHours","TextMax","MaxAllowedPlanters","MaxAllowedPlantersText"
		,"TextAllowedPlanters","TextAllowedFields","TimersButton","AutomaticHarvestInterval","NectarAutoHelp","ConvertFullBagHarvest","GatherPlanterLoot"
		,"NPLeft","NPRight","NP1Left","NP1Right","NP2Left","NP2Right","NP3Left","NP3Right","NP4Left","NP4Right","NP5Left","NP5Right"]
	, ManualPlantersControls := ["MHeader1Text","MHeader2Text","MHeader3Text"
		,"MSlot1PlanterText","MSlot1FieldText","MSlot1SettingsText","MSlot1SeparatorLine"
		,"MSlot2PlanterText","MSlot2FieldText","MSlot2SettingsText","MSlot2SeparatorLine"
		,"MSlot3PlanterText","MSlot3FieldText","MSlot3SettingsText"
		,"MSectionSeparatorLine"
		,"MSlot1CycleText","MSlot1CycleNo","MSlot1Left","MSlot1Right","MSlot2CycleText","MSlot2CycleNo","MSlot2Left","MSlot2Right","MSlot3CycleText","MSlot3CycleNo","MSlot3Left","MSlot3Right"
		,"MCurrentCycle","MHarvestText","MHarvestInterval","MHarvestSeparatorLine","MPageLeft","MPageNumberText","MPageRight"
		,"MPuffModeHelp","MPuffModeText","MPuffModeA","MPuffMode1","MPuffMode2","MPuffMode3"
		,"MGatherSeparatorLine","MPlanterGatherHelp","MPlanterGatherText","MPlanterGatherA","MPlanterGather1","MPlanterGather2","MPlanterGather3","MConvertFullBagHarvest","MGatherPlanterLoot"
		,"MHILeft","MHIRight"]
	, ManualPlantersOptions := ["Planter","Field","Glitter","AutoFull"]
	local i, c, k, v

	MainGui.Veil()
	PlanterMode := MainGui["PlanterMode"].Value
	MainGui["PlanterMode"].Enabled := 0

	for i,c in [0,1] ; hide first, then show
	{
		if (((i = 1) && (PlanterMode != 2)) || ((i = 2) && (PlanterMode = 2))) ; hide/show all planters+ controls
		{
			for k,v in PlantersPlusControls
				MainGui[v].Visible := c
			MainGui[HarvestFullGrown ? "FullText" : AutomaticHarvestInterval ? "AutoText" : "HarvestInterval"].Visible := c
		}

		if (((i = 1) && (PlanterMode != 1)) || ((i = 2) && (PlanterMode = 1))) ; hide/show all manual planters controls
		{
			for k,v in ManualPlantersControls
				MainGui[v].Visible := c
			Loop 3
			{
				i := A_Index
				for k,v in ManualPlantersOptions
					Loop 3
						MainGui["MSlot" A_Index "Cycle" (3 * (MPageIndex - 1) + i) v].Visible := c
			}
		}
	}

	; handle MaxAllowedPlanters
	MaxAllowedPlanters := MainGui["MaxAllowedPlanters"].Value
	if ((PlanterMode = 2) && (MaxAllowedPlanters = 0)) {
		MaxAllowedPlanters:=3
		IniWrite MaxAllowedPlanters, "settings\dm_config.ini", "Planters", "MaxAllowedPlanters"
		MainGui["MaxAllowedPlanters"].Value := 3
	}

	; handle PlanterTimers window
	if (PlanterMode = 0)
	{
		DetectHiddenWindows 1
		if WinExist("PlanterTimersDiablo.ahk ahk_class AutoHotkey")
			WinClose
		DetectHiddenWindows 0
	}

	IniWrite PlanterMode, "settings\dm_config.ini", "Planters", "PlanterMode"
	MainGui["PlanterMode"].Enabled := 1
	MainGui.Refresh(1)
}
ba_showPlanterTimers(*){
	global TimerGuiTransparency, TimerX, TimerY
	DetectHiddenWindows 1
	if WinExist("PlanterTimersDiablo.ahk ahk_class AutoHotkey")
		WinClose
	else
		Run '"' exe_path32 '" /script "' A_WorkingDir '\submacros\PlanterTimersDiablo.ahk"'
	DetectHiddenWindows 0
}
;Manual Planters
mp_UpdatePage(GuiCtrl?, *)
{
	Static ManualPlantersOptions := ["Planter","Field","Glitter","AutoFull"], LastPageIndex := 1

	Global MPageIndex += IsSet(GuiCtrl) ? ((GuiCtrl.Name = "MPageLeft") ? -1 : 1) : 0

	MainGui["MPageLeft"].Enabled := (MPageIndex != 1)
	MainGui["MPageRight"].Enabled := (MPageIndex != 3)

	If IsSet(GuiCtrl) {
		MainGui.Veil()
		MainGui["MPageNumberText"].Text := "Page " MPageIndex

		Loop 3 {
			MainGui["MHeader" A_Index "Text"].Text := "Cycle #" ((MPageIndex - 1) * 3 + A_Index)
			i := A_Index
			for v in ManualPlantersOptions {
				Loop 3 {
					MainGui["MSlot" A_Index "Cycle" (3 * (LastPageIndex - 1) + i) v].Visible := 0
					MainGui["MSlot" A_Index "Cycle" (3 * (MPageIndex - 1) + i) v].Visible := 1
				}
			}
		}

		LastPageIndex := MPageIndex
		MainGui.Refresh(1)
	}
}

mp_UpdateControls() {
	global
	local i, j

	Loop 3 {
		i := A_Index
		Loop 9 {
			MainGui["MSlot" i "Cycle" A_Index "Planter"].Text := (MSlot%i%Cycle%A_Index%Planter ? MSlot%i%Cycle%A_Index%Planter : "")
			MainGui["MSlot" i "Cycle" A_Index "Field"].Text := (MSlot%i%Cycle%A_Index%Field ? MSlot%i%Cycle%A_Index%Field : "")
			MainGui["MSlot" i "Cycle" A_Index "Glitter"].Value := MSlot%i%Cycle%A_Index%Glitter
			MainGui["MSlot" i "Cycle" A_Index "AutoFull"].Text := MSlot%i%Cycle%A_Index%AutoFull
		}
	}

	Loop 3 {
		i := A_Index
		Loop 9 {
			j := A_Index - 1
			If (A_Index != 1)
				MainGui["MSlot" i "Cycle" A_Index "Planter"].Enabled := (MSlot%i%Cycle%j%Field ? 1 : 0)
			MainGui["MSlot" i "Cycle" A_Index "Field"].Enabled := (MSlot%i%Cycle%A_Index%Planter ? 1 : 0)
			MainGui["MSlot" i "Cycle" A_Index "Glitter"].Enabled := (MSlot%i%Cycle%A_Index%Field ? 1 : 0)
			MainGui["MSlot" i "Cycle" A_Index "AutoFull"].Enabled := (MSlot%i%Cycle%A_Index%Field ? 1 : 0)
		}
		j := A_Index - 1
		If (i > 1)
			MainGui["MSlot" i "Cycle1Planter"].Enabled := (MSlot%j%Cycle1Field ? 1 : 0)
	}

	MainGui["MPlanterGather1"].Enabled := (MPlanterGatherA ? 1 : 0)
	MainGui["MPlanterGather2"].Enabled := (MPlanterGatherA ? 1 : 0)
	MainGui["MPlanterGather3"].Enabled := (MPlanterGatherA ? 1 : 0)

	MainGui["MPuffMode1"].Enabled := (MPuffModeA ? 1 : 0)
	MainGui["MPuffMode2"].Enabled := (MPuffModeA ? 1 : 0)
	MainGui["MPuffMode3"].Enabled := (MPuffModeA ? 1 : 0)

	mp_UpdateCycles()

}

mp_SaveConfig(*) {
	global
	local i, j
	global MSlot1Cycle1Planter, MSlot1Cycle2Planter, MSlot1Cycle3Planter, MSlot1Cycle4Planter, MSlot1Cycle5Planter, MSlot1Cycle6Planter, MSlot1Cycle7Planter, MSlot1Cycle8Planter, MSlot1Cycle9Planter
	, MSlot1Cycle1Field, MSlot1Cycle2Field, MSlot1Cycle3Field, MSlot1Cycle4Field, MSlot1Cycle5Field, MSlot1Cycle6Field, MSlot1Cycle7Field, MSlot1Cycle8Field, MSlot1Cycle9Field
	, MSlot1Cycle1Glitter, MSlot1Cycle2Glitter, MSlot1Cycle3Glitter, MSlot1Cycle4Glitter, MSlot1Cycle5Glitter, MSlot1Cycle6Glitter, MSlot1Cycle7Glitter, MSlot1Cycle8Glitter, MSlot1Cycle9Glitter
	, MSlot1Cycle1AutoFull, MSlot1Cycle2AutoFull, MSlot1Cycle3AutoFull, MSlot1Cycle4AutoFull, MSlot1Cycle5AutoFull, MSlot1Cycle6AutoFull, MSlot1Cycle7AutoFull, MSlot1Cycle8AutoFull, MSlot1Cycle9AutoFull
	, MSlot2Cycle1Planter, MSlot2Cycle2Planter, MSlot2Cycle3Planter, MSlot2Cycle4Planter, MSlot2Cycle5Planter, MSlot2Cycle6Planter, MSlot2Cycle7Planter, MSlot2Cycle8Planter, MSlot2Cycle9Planter
	, MSlot2Cycle1Field, MSlot2Cycle2Field, MSlot2Cycle3Field, MSlot2Cycle4Field, MSlot2Cycle5Field, MSlot2Cycle6Field, MSlot2Cycle7Field, MSlot2Cycle8Field, MSlot2Cycle9Field
	, MSlot2Cycle1Glitter, MSlot2Cycle2Glitter, MSlot2Cycle3Glitter, MSlot2Cycle4Glitter, MSlot2Cycle5Glitter, MSlot2Cycle6Glitter, MSlot2Cycle7Glitter, MSlot2Cycle8Glitter, MSlot2Cycle9Glitter
	, MSlot2Cycle1AutoFull, MSlot2Cycle2AutoFull, MSlot2Cycle3AutoFull, MSlot2Cycle4AutoFull, MSlot2Cycle5AutoFull, MSlot2Cycle6AutoFull, MSlot2Cycle7AutoFull, MSlot2Cycle8AutoFull, MSlot2Cycle9AutoFull
	, MSlot3Cycle1Planter, MSlot3Cycle2Planter, MSlot3Cycle3Planter, MSlot3Cycle4Planter, MSlot3Cycle5Planter, MSlot3Cycle6Planter, MSlot3Cycle7Planter, MSlot3Cycle8Planter, MSlot3Cycle9Planter
	, MSlot3Cycle1Field, MSlot3Cycle2Field, MSlot3Cycle3Field, MSlot3Cycle4Field, MSlot3Cycle5Field, MSlot3Cycle6Field, MSlot3Cycle7Field, MSlot3Cycle8Field, MSlot3Cycle9Field
	, MSlot3Cycle1Glitter, MSlot3Cycle2Glitter, MSlot3Cycle3Glitter, MSlot3Cycle4Glitter, MSlot3Cycle5Glitter, MSlot3Cycle6Glitter, MSlot3Cycle7Glitter, MSlot3Cycle8Glitter, MSlot3Cycle9Glitter
	, MSlot3Cycle1AutoFull, MSlot3Cycle2AutoFull, MSlot3Cycle3AutoFull, MSlot3Cycle4AutoFull, MSlot3Cycle5AutoFull, MSlot3Cycle6AutoFull, MSlot3Cycle7AutoFull, MSlot3Cycle8AutoFull, MSlot3Cycle9AutoFull

	Loop 3 {
		i := A_Index
		Loop 9 {
			MSlot%i%Cycle%A_Index%Planter := MainGui["MSlot" i "Cycle" A_Index "Planter"].Text
			MSlot%i%Cycle%A_Index%Field := MainGui["MSlot" i "Cycle" A_Index "Field"].Text
			MSlot%i%Cycle%A_Index%Glitter := MainGui["MSlot" i "Cycle" A_Index "Glitter"].Value
			MSlot%i%Cycle%A_Index%AutoFull := MainGui["MSlot" i "Cycle" A_Index "AutoFull"].Text
		}
	}

	MPuffModeA := MainGui["MPuffModeA"].Value
	MPuffMode1 := MainGui["MPuffMode1"].Value
	MPuffMode2 := MainGui["MPuffMode2"].Value
	MPuffMode3 := MainGui["MPuffMode3"].Value

	MPlanterGatherA := MainGui["MPlanterGatherA"].Value
	MPlanterGather1 := MainGui["MPlanterGather1"].Value
	MPlanterGather2 := MainGui["MPlanterGather2"].Value
	MPlanterGather3 := MainGui["MPlanterGather3"].Value

	MConvertFullBagHarvest := MainGui["MConvertFullBagHarvest"].Value
	MGatherPlanterLoot := MainGui["MGatherPlanterLoot"].Value

	Loop 3 {
		i := A_Index
		Loop 9 {
			j := A_Index - 1
			If (A_Index != 1)
				MSlot%i%Cycle%A_Index%Planter := MSlot%i%Cycle%j%Field ? MSlot%i%Cycle%A_Index%Planter : ""
			MSlot%i%Cycle%A_Index%Field := MSlot%i%Cycle%A_Index%Planter ? MSlot%i%Cycle%A_Index%Field : ""
			MSlot%i%Cycle%A_Index%Glitter := MSlot%i%Cycle%A_Index%Field ? MSlot%i%Cycle%A_Index%Glitter : 0
			MSlot%i%Cycle%A_Index%AutoFull := MSlot%i%Cycle%A_Index%Field ? MSlot%i%Cycle%A_Index%AutoFull : "Timed"
		}
		j := A_Index + 1
		If (i < 3)
			MSlot%j%Cycle1Planter := MSlot%i%Cycle1Field ? MSlot%j%Cycle1Planter : ""
	}

	Loop 3 {
		i := A_Index
		Loop 9 {
			IniWrite MSlot%i%Cycle%A_Index%Planter, "settings\manual_planters.ini", "Slot " i, "MSlot" i "Cycle" A_Index "Planter"
			IniWrite MSlot%i%Cycle%A_Index%Field, "settings\manual_planters.ini", "Slot " i, "MSlot" i "Cycle" A_Index "Field"
			IniWrite MSlot%i%Cycle%A_Index%Glitter, "settings\manual_planters.ini", "Slot " i, "MSlot" i "Cycle" A_Index "Glitter"
			IniWrite MSlot%i%Cycle%A_Index%AutoFull, "settings\manual_planters.ini", "Slot " i, "MSlot" i "Cycle" A_Index "AutoFull"
		}
	}

	IniWrite MPuffModeA, "settings\dm_config.ini", "Planters", "MPuffModeA"
	IniWrite MPuffMode1, "settings\dm_config.ini", "Planters", "MPuffMode1"
	IniWrite MPuffMode2, "settings\dm_config.ini", "Planters", "MPuffMode2"
	IniWrite MPuffMode3, "settings\dm_config.ini", "Planters", "MPuffMode3"
	IniWrite MPlanterGatherA, "settings\dm_config.ini", "Planters", "MPlanterGatherA"
	IniWrite MPlanterGather1, "settings\dm_config.ini", "Planters", "MPlanterGather1"
	IniWrite MPlanterGather2, "settings\dm_config.ini", "Planters", "MPlanterGather2"
	IniWrite MPlanterGather3, "settings\dm_config.ini", "Planters", "MPlanterGather3"
	IniWrite MConvertFullBagHarvest, "settings\dm_config.ini", "Planters", "MConvertFullBagHarvest"
	IniWrite MGatherPlanterLoot, "settings\dm_config.ini", "Planters", "MGatherPlanterLoot"

	mp_UpdateControls()

}

mp_UpdateCycles() {
	global
	local i
	global MSlot1MaxCycle, MSlot2MaxCycle, MSlot3MaxCycle

	Loop 3 {
		i := A_Index, MSlot%A_Index%MaxCycle := 9
		Loop 9 {
			If (!MSlot%i%Cycle%A_Index%Field) {
				MSlot%i%MaxCycle := Max(A_Index - 1, 1)
				break
			}
		}

		PlanterManualCycle%i% := Min(MSlot%i%MaxCycle, PlanterManualCycle%i%)
		IniWrite PlanterManualCycle%i%, "settings\dm_config.ini", "Planters", "PlanterManualCycle" i

		MainGui["MSlot" i "Left"].Enabled := (PlanterManualCycle%i% != 1)
		MainGui["MSlot" i "Right"].Enabled := (PlanterManualCycle%i% < MSlot%i%MaxCycle)
		MainGui["MSlot" i "CycleNo"].Text := PlanterManualCycle%i%
	}
}

mp_Slot1ChangeLeft(*) {
	Global PlanterManualCycle1 -= 1
	mp_UpdateCycles()
}

mp_Slot1ChangeRight(*) {
	Global PlanterManualCycle1 += 1
	mp_UpdateCycles()
}

mp_Slot2ChangeLeft(*) {
	Global PlanterManualCycle2 -= 1
	mp_UpdateCycles()
}

mp_Slot2ChangeRight(*) {
	Global PlanterManualCycle2 += 1
	mp_UpdateCycles()
}

mp_Slot3ChangeLeft(*) {
	Global PlanterManualCycle3 -= 1
	mp_UpdateCycles()
}

mp_Slot3ChangeRight(*) {
	Global PlanterManualCycle3 += 1
	mp_UpdateCycles()
}
mp_MPuffMode(*){
	global
	MPuffModeA := MainGui["MPuffModeA"].Value
	if(MPuffModeA) {
		MainGui["MPuffModeA"].Value := 0
		if (MsgBox("
		(
		Enabling 'Disable auto harvest' will cause the macro NOT to harvest the planter when ready.

		Instead, it will 'hold' the full-grown planter until you harvest it either manually or through remote control.
		This option is designed for users trying to grow smoking planters for puffshroom runs, and allows you to check before harvesting.
		More information on how to use this feature is available in the 'Disable auto harvest' ? Help button.

		Do you wish to proceed with disabling auto harvest?
		)", "WARNING!", 1) = "Ok")
		{
			MainGui["MPuffModeA"].Value := 1
		} else {
			MainGui["MPuffModeA"].Value := 0
		}
	}
	mp_SaveConfig()
}
mp_MPlanterGatherSwitch_(*){
	global MPlanterGatherA
	MPlanterGatherA := MainGui["MPlanterGatherA"].Value
	if(MPlanterGatherA) {
		MainGui["MPlanterGatherA"].Value := 0
		if (MsgBox("
		(
		You have selected to "Gather only in planter field".

		Seleting this option will cause the macro to IGNORE the gathering fields specified in the Gather tab, and gather ONLY in planter fields for the slots you select using this option instead.

		This option can result in faster planter growth depending on your polar power, but will also result in less pollen/honey collection overall.
		More information on how to use this feature is available in the 'Gather in planter field' ? Help button.

		Do you wish to proceed with gathering in planter field?
		)", "WARNING!", 1) = "Ok")
		{
			MainGui["MPlanterGatherA"].Value := 1
		} else {
			MainGui["MPlanterGatherA"].Value := 0
		}
	}
	mp_SaveConfig()
}
dm_MPuffModeHelp(*){ ; disable auto harvest information for manual planters
	MsgBox "
	(
	DESCRIPTION:
	This option is designed for users trying to grow smoking planters for puffshrooms.
	Enabling it for a planter slot will cause the macro NOT to harvest the planter.
	Instead, it will 'hold' the planter until you harvest and clear it either manually or through remote control.
	This allows you to check whether it is smoking before harvesting.

	To use this feature:
	- Choose which slots to disable auto harvest for, depending on how many planters you wish to use for puffshrooms versus loot or nectar.
	- If you have set up a Discord webhook and would like a ping and screenshot of the planter when full grown, select Planter Progress in the Status tab > Change Discord Settings.
	- When ready, either:
	 - harvest manually in game, clear the planter in the Planter Timers pop-up (F5), and move to next cycle by pressing + in the planter tab
	 - or do nothing if the planter is smoking and you wish to keep holding it.
	- If you turn off 'Disable Auto Harvest' or switch to Planters Plus mode, the macro will harvest any planters marked holding or smoking.

	Advanced options:
	If you have set up remote control, after receiving a ping you can also optionally set your planter to smoking to help you keep track, or release from hold and plant next using these commands:
	- ?planter smoking [1][2][3]
	- ?planter harvest [1][2][3]
	See these planter commands and your planter status using ?planter

	See our Discord server for more details on how to set up and use webhook or remote control!
	)", "Disable auto harvest", 0x40000
}
dm_NectarAutoHelp(*){ ; how Auto uses the planters
	MsgBox "
	(
	With Auto on, the planters keep as many nectars active as they can:
	- The next planter goes to the nectar that runs out first. If more than one is inactive, your Nectar Priority decides.
	- Each nectar gets one planter at a time, so the planters are spread over the nectars.
	- Each planter goes to the allowed field where it gives the most nectar per hour, looking at all free planters together.
	- Planters are collected after about 2 hours, long before they are full grown. That costs no nectar, because a planter gives what it has grown so far.
	Min % is not used with Auto.

	A nectar runs down all the time, and a planter gives back about as many hours as it grew. With 3 planters and 5 nectars it is close, so allow the best fields: planters grow 50% faster in some of them, for example Tacky in Dandelion, Sunflower and Clover, or Candy in Strawberry and Pineapple.

	Every nectar needs an allowed field and a place in Nectar Priority.
	)", "Auto", 0x40000
}
dm_MPlanterGatherHelp(*){ ; gather in planter field information for manual planters
	MsgBox "
	(
	DESCRIPTION:
	Gather in planter field will enable you to gather only in the fields where planters are placed, instead of the fields selected in your gather tab.
	You can choose which planter slots you wish to gather in. If you choose more than one planter slot to gather in, the macro will rotate between each selected slot.
	If there are no slots available for planter gather (none selected, none with planters, or all 'holding' if 'disable auto harvest' mode is also selected), the macro will revert to gathering in the fields specified in the gather tab.
	)", "Gather in planter field", 0x40000
}
dm_MHarvestInterval(GuiCtrl, *){
	global MHarvestInterval
	static val := ["30 mins", "1 hour", "2 hours", "3 hours", "4 hours", "5 hours", "6 hours"], l := val.Length

	switch MHarvestInterval, 0
	{
		case "30 mins":
		i := 1
		case "1 hour":
		i := 2
		default:
		i := 3
		case "3 hours":
		i := 4
		case "4 hours":
		i := 5
		case "5 hours":
		i := 6
		case "6 hours":
		i := 7
	}

	MainGui["MHarvestInterval"].Text := MHarvestInterval := val[(GuiCtrl.Name = "MHIRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite MHarvestInterval, "settings\manual_planters.ini", "General", "MHarvestInterval"
}
;Planters~
dm_NectarPreset(GuiCtrl, *){
	global
	static val := ["Custom", "Blue", "Red", "White"], l := val.Length
	local i

	i := (NPreset = "Custom") ? 1 : (NPreset = "Blue") ? 2 : (NPreset = "Red") ? 3 : 4

	MainGui["NPreset"].Text := NPreset := val[(GuiCtrl.Name = "NPRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite NPreset, "settings\dm_config.ini", "Planters", "NPreset"

	switch NPreset, 0
	{
		case "Blue":
		MainGui["n1Priority"].Text := n1Priority := "Comforting"
		MainGui["n2Priority"].Text := n2Priority := "Motivating"
		MainGui["n3Priority"].Text := n3Priority := "Satisfying"
		MainGui["n4Priority"].Text := n4Priority := "Refreshing"
		MainGui["n5Priority"].Text := n5Priority := "Invigorating"
		dm_NectarPriority()
		MainGui["n1minPercent"].Text := 70, MainGui["n1minPercentUpDown"].Value := 7 ;COM
		MainGui["n2minPercent"].Text := 80, MainGui["n2minPercentUpDown"].Value := 8 ;MOT
		MainGui["n3minPercent"].Text := 80, MainGui["n3minPercentUpDown"].Value := 8 ;SAT
		MainGui["n4minPercent"].Text := 80, MainGui["n4minPercentUpDown"].Value := 8 ;REF
		MainGui["n5minPercent"].Text := 40, MainGui["n5minPercentUpDown"].Value := 4 ;INV
		;COM
		MainGui["DandelionFieldCheck"].Value := 1
		MainGui["BambooFieldCheck"].Value := 0
		MainGui["PineTreeFieldCheck"].Value := 1
		;MOT
		MainGui["MushroomFieldCheck"].Value := 0
		MainGui["SpiderFieldCheck"].Value := 1
		MainGui["RoseFieldCheck"].Value := 1
		MainGui["StumpFieldCheck"].Value := 0
		;SAT
		MainGui["SunflowerFieldCheck"].Value := 1
		MainGui["PineappleFieldCheck"].Value := 1
		MainGui["PumpkinFieldCheck"].Value := 0
		;REF
		MainGui["BlueFlowerFieldCheck"].Value := 1
		MainGui["StrawberryFieldCheck"].Value := 1
		MainGui["CoconutFieldCheck"].Value := 0
		;INV
		MainGui["CloverFieldCheck"].Value := 1
		MainGui["CactusFieldCheck"].Value := 1
		MainGui["MountainTopFieldCheck"].Value := 0
		MainGui["PepperFieldCheck"].Value := 1

		case "Red":
		MainGui["n1Priority"].Text := n1Priority := "Invigorating"
		MainGui["n2Priority"].Text := n2Priority := "Refreshing"
		MainGui["n3Priority"].Text := n3Priority := "Motivating"
		MainGui["n4Priority"].Text := n4Priority := "Satisfying"
		MainGui["n5Priority"].Text := n5Priority := "Comforting"
		dm_NectarPriority()
		MainGui["n1minPercent"].Text := 70, MainGui["n1minPercentUpDown"].Value := 7 ;INV
		MainGui["n2minPercent"].Text := 80, MainGui["n2minPercentUpDown"].Value := 8 ;REF
		MainGui["n3minPercent"].Text := 80, MainGui["n3minPercentUpDown"].Value := 8 ;MOT
		MainGui["n4minPercent"].Text := 80, MainGui["n4minPercentUpDown"].Value := 8 ;SAT
		MainGui["n5minPercent"].Text := 40, MainGui["n5minPercentUpDown"].Value := 4 ;COM
		;INV
		MainGui["CloverFieldCheck"].Value := 0
		MainGui["CactusFieldCheck"].Value := 1
		MainGui["MountainTopFieldCheck"].Value := 0
		MainGui["PepperFieldCheck"].Value := 1
		;REF
		MainGui["BlueFlowerFieldCheck"].Value := 1
		MainGui["StrawberryFieldCheck"].Value := 1
		MainGui["CoconutFieldCheck"].Value := 0
		;MOT
		MainGui["MushroomFieldCheck"].Value := 0
		MainGui["SpiderFieldCheck"].Value := 1
		MainGui["RoseFieldCheck"].Value := 1
		MainGui["StumpFieldCheck"].Value := 0
		;SAT
		MainGui["SunflowerFieldCheck"].Value := 1
		MainGui["PineappleFieldCheck"].Value := 1
		MainGui["PumpkinFieldCheck"].Value := 1
		;COM
		MainGui["DandelionFieldCheck"].Value := 1
		MainGui["BambooFieldCheck"].Value := 1
		MainGui["PineTreeFieldCheck"].Value := 1

		case "White":
		MainGui["n1Priority"].Text := n1Priority := "Satisfying"
		MainGui["n2Priority"].Text := n2Priority := "Motivating"
		MainGui["n3Priority"].Text := n3Priority := "Refreshing"
		MainGui["n4Priority"].Text := n4Priority := "Comforting"
		MainGui["n5Priority"].Text := n5Priority := "Invigorating"
		dm_NectarPriority()
		MainGui["n1minPercent"].Text := 70, MainGui["n1minPercentUpDown"].Value := 7 ;SAT
		MainGui["n2minPercent"].Text := 80, MainGui["n2minPercentUpDown"].Value := 8 ;MOT
		MainGui["n3minPercent"].Text := 80, MainGui["n3minPercentUpDown"].Value := 8 ;REF
		MainGui["n4minPercent"].Text := 80, MainGui["n4minPercentUpDown"].Value := 8 ;COM
		MainGui["n5minPercent"].Text := 40, MainGui["n5minPercentUpDown"].Value := 4 ;INV
		;SAT
		MainGui["SunflowerFieldCheck"].Value := 1
		MainGui["PineappleFieldCheck"].Value := 1
		MainGui["PumpkinFieldCheck"].Value := 0
		;MOT
		MainGui["MushroomFieldCheck"].Value := 0
		MainGui["SpiderFieldCheck"].Value := 1
		MainGui["RoseFieldCheck"].Value := 1
		MainGui["StumpFieldCheck"].Value := 0
		;REF
		MainGui["BlueFlowerFieldCheck"].Value := 1
		MainGui["StrawberryFieldCheck"].Value := 1
		MainGui["CoconutFieldCheck"].Value := 0
		;COM
		MainGui["DandelionFieldCheck"].Value := 1
		MainGui["BambooFieldCheck"].Value := 1
		MainGui["PineTreeFieldCheck"].Value := 1
		;INV
		MainGui["CloverFieldCheck"].Value := 1
		MainGui["CactusFieldCheck"].Value := 1
		MainGui["MountainTopFieldCheck"].Value := 0
		MainGui["PepperFieldCheck"].Value := 1
	}
	ba_saveConfig_()
}
dm_NectarPriority(GuiCtrl?, *){
	global
	static val := ["None", "Comforting", "Refreshing", "Satisfying", "Motivating", "Invigorating"]
	local i, l, index, n, j, arr := []

	switch IsSet(GuiCtrl) ? GuiCtrl.Name : ""
	{
		case "NP2Left", "NP2Right":
		index := 2
		case "NP3Left", "NP3Right":
		index := 3
		case "NP4Left", "NP4Right":
		index := 4
		case "NP5Left", "NP5Right":
		index := 5
		default:
		index := 1
	}

	for k,v in val
	{
		if (k > 1)
			Loop (index - 1)
				if (v = N%A_Index%priority)
					continue 2
		arr.Push(v)
	}
	l := arr.Length

	switch N%index%priority, 0
	{
		case arr[1]:
		i := 1
		case arr[2]:
		i := 2
		case arr[3]:
		i := 3
		case arr[4]:
		i := 4
		case arr[5]:
		i := 5
		default:
		i := l
	}

	MainGui["N" index "priority"].Text := N%index%priority := arr[IsSet(GuiCtrl) ? ((GuiCtrl.Name = "NP" index "Right") ? Mod(i, l) + 1 : Mod(l + i - 2, l) + 1) : i]

	Loop 5 {
		n := A_Index
		Loop (n - 1) {
			if (N%n%priority = N%A_Index%priority) {
				MainGui["N" n "priority"].Text := N%n%priority := "None"
				if IsSet(GuiCtrl)
					IniWrite N%n%priority, "settings\dm_config.ini", "Planters", "N" n "priority"
			}
		}
		if (N%n%priority = "None") {
			Loop (5 - n) {
				j := n + A_Index
				MainGui["NP" j "Left"].Enabled := 0
				MainGui["NP" j "Right"].Enabled := 0
				MainGui["N" j "MinPercentUpDown"].Enabled := 0
				if (N%j%priority != "None") {
					MainGui["N" j "priority"].Text := N%j%priority := "None"
					if IsSet(GuiCtrl)
						IniWrite N%j%priority, "settings\dm_config.ini", "Planters", "N" j "priority"
				}
			}
			break
		} else if (A_Index < 5) {
			j := n + 1
			MainGui["NP" j "Left"].Enabled := 1
			MainGui["NP" j "Right"].Enabled := 1
			MainGui["N" j "MinPercentUpDown"].Enabled := 1
		}
	}

	if IsSet(GuiCtrl) {
		IniWrite N%index%priority, "settings\dm_config.ini", "Planters", "N" index "priority"
		if (NPreset != "Custom") {
			MainGui["NPreset"].Text := (NPreset := "Custom")
			IniWrite NPreset, "settings\dm_config.ini", "Planters", "NPreset"
		}
	}
}
dm_NectarMinPercent(GuiCtrl, *){
	global
	local k
	MainGui[k := StrReplace(GuiCtrl.Name, "UpDown")].Text := %k% := GuiCtrl.Value * 10
	IniWrite %k%, "settings\dm_config.ini", "Planters", k
	if (NPreset != "Custom") {
		MainGui["NPreset"].Text := NPreset := "Custom"
		IniWrite NPreset, "settings\dm_config.ini", "Planters", "NPreset"
	}
}
ba_harvestInterval(*){
	global HarvestInterval
	HarvestInterval := MainGui["HarvestInterval"].Value
	if HarvestInterval is number
	{
		if HarvestInterval>0
		{
			HarvestInterval:=HarvestInterval
			ba_saveConfig_()
		} else {
			MainGui["HarvestInterval"].Value := HarvestInterval
		}
	} else {
		MainGui["HarvestInterval"].Value := HarvestInterval
	}
}
ba_HarvestFullGrownSwitch_(*){
	global HarvestFullGrown
	HarvestFullGrown := MainGui["HarvestFullGrown"].Value
	if(HarvestFullGrown) {
		MainGui["HarvestInterval"].Visible := 0
		MainGui["AutoText"].Visible := 0
		MainGui["FullText"].Visible := 1
		MainGui["AutomaticHarvestInterval"].Value := 0
	} else {
		MainGui["HarvestInterval"].Visible := 1
		MainGui["FullText"].Visible := 0
		MainGui["AutoText"].Visible := 0
	}
	ba_saveConfig_()
}
ba_AutoHarvestSwitch_(*){
	global AutomaticHarvestInterval
	AutomaticHarvestInterval := MainGui["AutomaticHarvestInterval"].Value
	if(AutomaticHarvestInterval) {
		MainGui["HarvestInterval"].Visible := 0
		MainGui["FullText"].Visible := 0
		MainGui["AutoText"].Visible := 1
		MainGui["HarvestFullGrown"].Value := 0
	} else {
		MainGui["HarvestInterval"].Visible := 1
		MainGui["FullText"].Visible := 0
		MainGui["AutoText"].Visible := 0
	}
	ba_saveConfig_()
}
ba_gotoPlanterFieldSwitch_(*){
	global gotoPlanterField
	GotoPlanterField := MainGui["GotoPlanterField"].Value
	if(GotoPlanterField){
		MainGui["GotoPlanterField"].Value := 0
		if (MsgBox("
		(
		You have selected to "Only Gather in Planter Field".

		I understand that by selecting this option will cause the macro to IGNORE the gathering fields specified in the Main tab.

		Enabling this option will make you gather in a field that contains a planter as selected by Planters+ instead.

		I understand that this option will result in gathering Nectar much faster but will also result in less pollen/honey collection overall.
		)", "WARNING!!", 1) = "Ok")
		{
			MainGui["GotoPlanterField"].Value := 1
		} else {
			MainGui["GotoPlanterField"].Value := 0
		}
	}
	ba_saveConfig_()
}
ba_gatherFieldSippingSwitch_(*){
	global GatherFieldSipping
	GatherFieldSipping := MainGui["GatherFieldSipping"].Value
	if(GatherFieldSipping){
		MainGui["GatherFieldSipping"].Value := 0
		if (MsgBox("
		(
		You have selected to "Gather Field Nectar Sipping".

		This option will force planters to always be placed in your current gathering field if you need the nectar type that field provides.
		This is done regardless of the allowed field selections.
		This will allow your bees to sip from the planter and greatly increase the amount of nectar gained.
		)", "INFORMATION", 1) = "Ok")
		{
			MainGui["GatherFieldSipping"].Value := 1
		} else {
			MainGui["GatherFieldSipping"].Value := 0
		}
	}
	ba_saveConfig_()
}
ba_maxAllowedPlantersSwitch(*){
	global
	MaxAllowedPlanters := MainGui["MaxAllowedPlanters"].Value
	if(MaxAllowedPlanters=0){
		MainGui["PlanterMode"].Value := 1
		ba_planterSwitch()
	} else {
		MainGui["PlanterMode"].Value := 2
	}
	ba_saveConfig_()
}
ba_saveConfig_(*){ ;//todo: needs replacing!
	global
	nPreset := MainGui["nPreset"].Text
	n1priority := MainGui["n1priority"].Text
	n2priority := MainGui["n2priority"].Text
	n3priority := MainGui["n3priority"].Text
	n4priority := MainGui["n4priority"].Text
	n5priority := MainGui["n5priority"].Text
	n1minPercent := MainGui["n1minPercent"].Text
	n2minPercent := MainGui["n2minPercent"].Text
	n3minPercent := MainGui["n3minPercent"].Text
	n4minPercent := MainGui["n4minPercent"].Text
	n5minPercent := MainGui["n5minPercent"].Text
	HarvestInterval := MainGui["HarvestInterval"].Value
	AutomaticHarvestInterval := MainGui["AutomaticHarvestInterval"].Value
	HarvestFullGrown := MainGui["HarvestFullGrown"].Value
	GotoPlanterField := MainGui["GotoPlanterField"].Value
	GatherFieldSipping := MainGui["GatherFieldSipping"].Value
	ConvertFullBagHarvest := MainGui["ConvertFullBagHarvest"].Value
	GatherPlanterLoot := MainGui["GatherPlanterLoot"].Value
	PlasticPlanterCheck := MainGui["PlasticPlanterCheck"].Value
	CandyPlanterCheck := MainGui["CandyPlanterCheck"].Value
	BlueClayPlanterCheck := MainGui["BlueClayPlanterCheck"].Value
	RedClayPlanterCheck := MainGui["RedClayPlanterCheck"].Value
	TackyPlanterCheck := MainGui["TackyPlanterCheck"].Value
	PesticidePlanterCheck := MainGui["PesticidePlanterCheck"].Value
	HeatTreatedPlanterCheck := MainGui["HeatTreatedPlanterCheck"].Value
	HydroponicPlanterCheck := MainGui["HydroponicPlanterCheck"].Value
	PetalPlanterCheck := MainGui["PetalPlanterCheck"].Value
	PaperPlanterCheck := MainGui["PaperPlanterCheck"].Value
	TicketPlanterCheck := MainGui["TicketPlanterCheck"].Value
	PlanterOfPlentyCheck := MainGui["PlanterOfPlentyCheck"].Value
	BambooFieldCheck := MainGui["BambooFieldCheck"].Value
	BlueFlowerFieldCheck := MainGui["BlueFlowerFieldCheck"].Value
	CactusFieldCheck := MainGui["CactusFieldCheck"].Value
	CloverFieldCheck := MainGui["CloverFieldCheck"].Value
	CoconutFieldCheck := MainGui["CoconutFieldCheck"].Value
	DandelionFieldCheck := MainGui["DandelionFieldCheck"].Value
	MountainTopFieldCheck := MainGui["MountainTopFieldCheck"].Value
	MushroomFieldCheck := MainGui["MushroomFieldCheck"].Value
	PepperFieldCheck := MainGui["PepperFieldCheck"].Value
	PineTreeFieldCheck := MainGui["PineTreeFieldCheck"].Value
	PineappleFieldCheck := MainGui["PineappleFieldCheck"].Value
	PumpkinFieldCheck := MainGui["PumpkinFieldCheck"].Value
	RoseFieldCheck := MainGui["RoseFieldCheck"].Value
	SpiderFieldCheck := MainGui["SpiderFieldCheck"].Value
	StrawberryFieldCheck := MainGui["StrawberryFieldCheck"].Value
	StumpFieldCheck := MainGui["StumpFieldCheck"].Value
	SunflowerFieldCheck := MainGui["SunflowerFieldCheck"].Value
	PlanterMode := MainGui["PlanterMode"].Value
	MaxAllowedPlanters := MainGui["MaxAllowedPlanters"].Value
	IniWrite nPreset, "settings\dm_config.ini", "Planters", "nPreset"
	IniWrite n1priority, "settings\dm_config.ini", "Planters", "n1priority"
	IniWrite n2priority, "settings\dm_config.ini", "Planters", "n2priority"
	IniWrite n3priority, "settings\dm_config.ini", "Planters", "n3priority"
	IniWrite n4priority, "settings\dm_config.ini", "Planters", "n4priority"
	IniWrite n5priority, "settings\dm_config.ini", "Planters", "n5priority"
	IniWrite n1minPercent, "settings\dm_config.ini", "Planters", "n1minPercent"
	IniWrite n2minPercent, "settings\dm_config.ini", "Planters", "n2minPercent"
	IniWrite n3minPercent, "settings\dm_config.ini", "Planters", "n3minPercent"
	IniWrite n4minPercent, "settings\dm_config.ini", "Planters", "n4minPercent"
	IniWrite n5minPercent, "settings\dm_config.ini", "Planters", "n5minPercent"
	IniWrite PlasticPlanterCheck, "settings\dm_config.ini", "Planters", "PlasticPlanterCheck"
	IniWrite CandyPlanterCheck, "settings\dm_config.ini", "Planters", "CandyPlanterCheck"
	IniWrite BlueClayPlanterCheck, "settings\dm_config.ini", "Planters", "BlueClayPlanterCheck"
	IniWrite RedClayPlanterCheck, "settings\dm_config.ini", "Planters", "RedClayPlanterCheck"
	IniWrite TackyPlanterCheck, "settings\dm_config.ini", "Planters", "TackyPlanterCheck"
	IniWrite PesticidePlanterCheck, "settings\dm_config.ini", "Planters", "PesticidePlanterCheck"
	IniWrite HeatTreatedPlanterCheck, "settings\dm_config.ini", "Planters", "HeatTreatedPlanterCheck"
	IniWrite HydroponicPlanterCheck, "settings\dm_config.ini", "Planters", "HydroponicPlanterCheck"
	IniWrite PetalPlanterCheck, "settings\dm_config.ini", "Planters", "PetalPlanterCheck"
	IniWrite PaperPlanterCheck, "settings\dm_config.ini", "Planters", "PaperPlanterCheck"
	IniWrite TicketPlanterCheck, "settings\dm_config.ini", "Planters", "TicketPlanterCheck"
	IniWrite PlanterOfPlentyCheck, "settings\dm_config.ini", "Planters", "PlanterOfPlentyCheck"
	IniWrite BambooFieldCheck, "settings\dm_config.ini", "Planters", "BambooFieldCheck"
	IniWrite BlueFlowerFieldCheck, "settings\dm_config.ini", "Planters", "BlueFlowerFieldCheck"
	IniWrite CactusFieldCheck, "settings\dm_config.ini", "Planters", "CactusFieldCheck"
	IniWrite CloverFieldCheck, "settings\dm_config.ini", "Planters", "CloverFieldCheck"
	IniWrite CoconutFieldCheck, "settings\dm_config.ini", "Planters", "CoconutFieldCheck"
	IniWrite DandelionFieldCheck, "settings\dm_config.ini", "Planters", "DandelionFieldCheck"
	IniWrite MountainTopFieldCheck, "settings\dm_config.ini", "Planters", "MountainTopFieldCheck"
	IniWrite MushroomFieldCheck, "settings\dm_config.ini", "Planters", "MushroomFieldCheck"
	IniWrite PepperFieldCheck, "settings\dm_config.ini", "Planters", "PepperFieldCheck"
	IniWrite PineTreeFieldCheck, "settings\dm_config.ini", "Planters", "PineTreeFieldCheck"
	IniWrite PineappleFieldCheck, "settings\dm_config.ini", "Planters", "PineappleFieldCheck"
	IniWrite PumpkinFieldCheck, "settings\dm_config.ini", "Planters", "PumpkinFieldCheck"
	IniWrite RoseFieldCheck, "settings\dm_config.ini", "Planters", "RoseFieldCheck"
	IniWrite SpiderFieldCheck, "settings\dm_config.ini", "Planters", "SpiderFieldCheck"
	IniWrite StrawberryFieldCheck, "settings\dm_config.ini", "Planters", "StrawberryFieldCheck"
	IniWrite StumpFieldCheck, "settings\dm_config.ini", "Planters", "StumpFieldCheck"
	IniWrite SunflowerFieldCheck, "settings\dm_config.ini", "Planters", "SunflowerFieldCheck"
	IniWrite PlanterMode, "settings\dm_config.ini", "Planters", "PlanterMode"
	IniWrite MaxAllowedPlanters, "settings\dm_config.ini", "Planters", "MaxAllowedPlanters"
	IniWrite HarvestInterval, "settings\dm_config.ini", "Planters", "HarvestInterval"
	IniWrite AutomaticHarvestInterval, "settings\dm_config.ini", "Planters", "AutomaticHarvestInterval"
	IniWrite HarvestFullGrown, "settings\dm_config.ini", "Planters", "HarvestFullGrown"
	IniWrite GotoPlanterField, "settings\dm_config.ini", "Planters", "GotoPlanterField"
	IniWrite GatherFieldSipping, "settings\dm_config.ini", "Planters", "GatherFieldSipping"
	IniWrite ConvertFullBagHarvest, "settings\dm_config.ini", "Planters", "ConvertFullBagHarvest"
	IniWrite GatherPlanterLoot, "settings\dm_config.ini", "Planters", "GatherPlanterLoot"
}
