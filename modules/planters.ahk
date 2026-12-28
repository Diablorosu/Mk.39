/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

ba_planter(){
	global planternames
	global nectarnames
	global CurrentField
	global PlanterName1
	global PlanterName2
	global PlanterName3
	global PlanterField1
	global PlanterField2
	global PlanterField3
	global PlanterHarvestTime1
	global PlanterHarvestTime2
	global PlanterHarvestTime3
	global PlanterNectar1
	global PlanterNectar2
	global PlanterNectar3
	global PlanterEstPercent1
	global PlanterEstPercent2
	global PlanterEstPercent3
	global ComfortingFields, MotivatingFields, SatisfyingFields, RefreshingFields, InvigoratingFields
	global LastComfortingField, LastMotivatingField, LastSatisfyingField, LastRefreshingField, LastInvigoratingField
	global MaxAllowedPlanters
	global GotoPlanterField
	global GatherFieldSipping
	global LostPlanters
	global GatherFieldBoostedStart, LastGlitter
	global PlanterMode
	global HarvestInterval
	global HarvestFullGrown
	global n1priority
	global n2priority
	global n3priority
	global n4priority
	global n5priority
	global n1minPercent
	global n2minPercent
	global n3minPercent
	global n4minPercent
	global n5minPercent
	global PlasticPlanterCheck
	global CandyPlanterCheck
	global BlueClayPlanterCheck
	global RedClayPlanterCheck
	global TackyPlanterCheck
	global PesticidePlanterCheck
	global HeatTreatedPlanterCheck
	global HydroponicPlanterCheck
	global PetalPlanterCheck
	global PaperPlanterCheck
	global TicketPlanterCheck
	global PlanterOfPlentyCheck
	global BambooFieldCheck
	global BlueFlowerFieldCheck
	global CactusFieldCheck
	global CloverFieldCheck
	global CoconutFieldCheck
	global DandelionFieldCheck
	global MountainTopFieldCheck
	global MushroomFieldCheck
	global PepperFieldCheck
	global PineTreeFieldCheck
	global PineappleFieldCheck
	global PumpkinFieldCheck
	global RoseFieldCheck
	global SpiderFieldCheck
	global StrawberryFieldCheck
	global StumpFieldCheck
	global SunflowerFieldCheck
	global PlanterSS1, PlanterSS2, PlanterSS3
	global MPlanterHold1, MPlanterHold2, MPlanterHold3
	global MPlanterSmoking1, MPlanterSmoking2, MPlanterSmoking3
	Loop 3 {
		;reset manual planter disable auto harvest variables to 0
		if (PlanterMode = 2) {
			MPlanterHold%A_Index% := 0
			IniWrite MPlanterHold%A_Index%, "settings\dm_config.ini", "Planters", "MPlanterHold" A_Index
			MPlanterSmoking%A_Index% := 0
			IniWrite MPlanterSmoking%A_Index%, "settings\dm_config.ini", "Planters", "MPlanterSmoking" A_Index
		}
	}
	;skip over planters in this critical timeframe if AFB is active.  It helps avoid the loss of 4x field boost.
	global AFBrollingDice, AFBuseGlitter, AFBuseBooster, AutoFieldBoostActive, FieldLastBoosted, FieldLastBoostedBy, FieldBoostStacks, AutoFieldBoostRefresh, AFBFieldEnable, AFBDiceEnable, AFBGlitterEnable
	if(AutoFieldBoostActive && (FieldLastBoostedBy="dice") && (nowUnix()-FieldLastBoosted)>360 && (nowUnix()-FieldLastBoosted)<900) {
		return
	}
	if (PlanterMode != 2)
		return
	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt())
		return

	; if enabled, take any/all planter screenshots before further planter actions
	If (PlanterSS1 || PlanterSS2 || PlanterSS3)
		dm_planterSS()

	dm_PlanterAdopt()
	nectars:=["n1", "n2", "n3", "n4", "n5"]
	if AutomaticHarvestInterval
		dm_NectarRelease()
	;get current field nectar
	currentFieldNectar:="None"
	for i, val in nectarnames {
		for j, k in %val%Fields {
			if(CurrentField=k) {
				currentFieldNectar:=val
				break
			}
		}
	}
	Loop 2 {
		;re-optimize planters
		for key, value in nectars {
			;--- get nectar priority --
			varstring:=(value . "priority")
			currentNectar:=%varstring%
			if (currentNectar!="none") {
				estimatedNectarPercent:=0
				Loop 3 { ;3 max positions
					planterNectar:=PlanterNectar%A_Index%
					if (PlanterNectar=currentNectar) {
						estimatedNectarPercent:=estimatedNectarPercent+PlanterEstPercent%A_Index%
					}
				}
				nectarPercent:=ba_GetNectarPercent(currentnectar)
				;recover planters that are collecting same nectar as currentField AND are not placed in currentField
				if(currentNectar=currentFieldNectar && not HarvestFullGrown && GatherFieldSipping) {
					Loop 3 { ;3 max positions
						if(currentField!=PlanterField%A_Index% && currentFieldNectar=PlanterNectar%A_Index%) {
							temp1:=PlanterField%A_Index%
							PlanterHarvestTime%A_Index% := nowUnix()-1
							IniWrite PlanterHarvestTime%A_Index%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" A_Index
						}
					}
				}
				;recover planters that will overfill nectars
				if (AutomaticHarvestInterval && ((nectarPercent>99)||(nectarPercent>90 && (nectarPercent+estimatedNectarPercent)>110)||(nectarPercent+estimatedNectarPercent)>120)){
					Loop 3 { ;3 max positions
						planterNectar:=PlanterNectar%A_Index%
						if (PlanterNectar=currentNectar) {
							PlanterHarvestTime%A_Index% := nowUnix()-1
							IniWrite PlanterHarvestTime%A_Index%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" A_Index
						}
					}
				}
			} else {
				break
			}
		}
		;recover placed planters here
		Loop 3 {
			if((PlanterHarvestTime%A_Index% < nowUnix()) && (PlanterName%A_Index%!="None") && (PlanterField%A_Index%!="None")){
				i := A_Index
				Loop 5 {
					if (ba_harvestPlanter(i) = 1)
						break
					if (A_Index = 5) {
						dm_setStatus("Error", "Failed to harvest " PlanterName%i% " in " PlanterField%i% "!")
						;clear planter
						PlanterName%i% := "None"
						PlanterField%i% := "None"
						PlanterNectar%i% := "None"
						PlanterHarvestTime%i% := 2147483647
						PlanterEstPercent%i% := 0
						;write values to ini
						IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterName" i
						IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterField" i
						IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterNectar" i
						IniWrite 2147483647, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" i
						IniWrite 0, "settings\dm_config.ini", "Planters", "PlanterEstPercent" i
						break
					}
				}
			}
		}
	}
	;re-place planters here
	;--- determine max number of planters ---
	maxplanters:=0
	for key, value in planternames {
		maxplanters := maxplanters + %value%Check
	}
	maxplanters := min(MaxAllowedPlanters, maxplanters)
	if (maxplanters=0)
		return
	;determine number of placed planters
	plantersplaced:=0
	planterSlots:=[]
	Loop 3 {
		if(PlanterName%A_Index%="none")
			planterSlots.push(A_Index)
	}
	plantersplaced:=3-planterSlots.Length
	;temp1:=planterSlots[1]
	;temp2:=planterSlots[2]
	;temp3:=planterSlots[3]
	;temp4:=planterSlots.Length
	if(not planterSlots.Length)
		return
	;--- determine max number of nectars ---
	maxnectars:=0

	for key, value in nectars {
		if(%value%priority != "none")
			maxnectars:=maxnectars+1
	}
	if (maxnectars=0)
		return

	;//////// Auto: keep every nectar active ///////////////
	if AutomaticHarvestInterval {
		dm_NectarKeepAll(currentFieldNectar)
		dm_OpenMenu()
		return
	}

	;//////// STAGE 1: Fill nectars to thresholds ///////////////
	;---- fill in priority order until all thresholds have been met
	for key, value in nectars {
		;--- get nectar priority --
		varstring:=(value . "priority")
		currentNectar:=%varstring%
		if (currentNectar = "None")
			continue
		nextPlanter:=[]
		;get maxNectarPlanters
		maxNectarPlanters:=0
		for ind, field in %currentNectar%Fields
		{
			tempfieldname := StrReplace(field, " ", "")
			if(%tempfieldname%FieldCheck)
				maxNectarPlanters:=maxNectarPlanters+1
		}
		;get nectarPlantersPlaced
		nectarPlantersPlaced:=0
		Loop 3{
			if(PlanterNectar%A_Index%=currentNectar)
				nectarPlantersPlaced:=nectarPlantersPlaced+1
		}
		if (currentNectar!="none") {
			planterSlots:=[]
			Loop 3 {
				if(PlanterName%A_Index%="none")
					planterSlots.push(A_Index)
			}
			for i, planterNum in planterSlots {
			;Loop 3 { ;3 max planters
			;temp1:=planterSlots[1]
			;temp2:=planterSlots[2]
			;temp3:=planterSlots[3]
			;temp4:=planterSlots.Length
				;--- determine max number of planters ---
				maxplanters:=0
				for x, y in planternames {
					maxplanters := maxplanters + %y%Check
				}

				maxplanters := min(MaxAllowedPlanters, maxplanters)
				;determine last and next fields
				if(currentNectar=currentFieldNectar && not GotoPlanterField && GatherFieldSipping){ ;always place planter in field you are collecting from
					lastnextfield:=ba_getlastfield(currentNectar)
					lastField:=lastNextField[1]
					nextField:=CurrentField
					maxNectarPlanters:=1
				} else {
					lastnextfield:=ba_getlastfield(currentNectar)
					lastField:=lastNextField[1]
					nextField:=lastNextField[2]
				}
				LostPlanters:=""
				nextPlanter:=ba_getNextPlanter(nextField)
				;there is an allowed field for this nectar and an available planter
				;temp1:=nextPlanter[1]
				if(nextField!="none" && nextPlanter[1]!="none" && plantersplaced<maxplanters && plantersplaced<MaxAllowedPlanters && nectarPlantersPlaced<maxNectarPlanters){
					;determine current nectar percent
					nectarPercent:=ba_GetNectarPercent(currentnectar)
					nectarMinPercent:=%value%minPercent
					estimatedNectarPercent:=0
					Loop 3 { ;3 max positions
						planterNectar:=PlanterNectar%A_Index%
						if (PlanterNectar=currentNectar) {
							estimatedNectarPercent:=estimatedNectarPercent+PlanterEstPercent%A_Index%
						}
					}
					;temp1:=nectarPercent + estimatedNectarPercent
					if(currentNectar=currentFieldNectar && estimatedNectarPercent>0){
						break
					}
					if (((nectarPercent + estimatedNectarPercent) < nectarMinPercent)){
						success:=-1, atField:=0
						while (success!=1 && nextField!="none" && nextPlanter[1]!="none") {
							success := ba_placePlanter(nextField, nextPlanter, planterNum, atField)
							switch success {
								case 1: ;planter placed successfully, break loop
								plantersplaced++
								nectarPlantersPlaced++
								ba_SavePlacedPlanter(nextField, nextPlanter, planterNum, currentNectar)
								break

								case 2: ;already a planter in this field, change field and try
								lastnextfield:=ba_getlastfield(currentNectar)
								lastField:=lastNextField[1]
								nextField:=lastNextField[2]
								nextPlanter:=ba_getNextPlanter(nextField)
								atField:=0
								LostPlanters:=""
								Last%currentnectar%Field := nextField
								IniWrite Last%currentnectar%Field, "settings\dm_config.ini", "Planters", "Last" currentnectar "Field"

								case 3: ;3 planters have been placed already, return
								dm_OpenMenu()
								return

								case 4: ;not in a field, try again
								atField:=0

								default: ;cannot find planter, try alternative planter in this field
								nextPlanter:=ba_getNextPlanter(nextField)
								if (nextPlanter[1]="none")
								{
									dm_endWalk()
									break
								}
								else
									atField:=1
							}
							if (A_Index = 10) {
								dm_setStatus("Error", "Failed to place planter in 10 tries!`nMaxAllowedPlanters has been reduced.")
								MaxAllowedPlanters:=max(0, MaxAllowedPlanters-1)
								MainGui["MaxAllowedPlanters"].Value := MaxAllowedPlanters
								IniWrite MaxAllowedPlanters, "settings\dm_config.ini", "Planters", "MaxAllowedPlanters"
								break
							}
						}
					} else {
						break
					}
				} else {
					break
				}
				;maximum planters have been placed. leave function
				if(plantersplaced=maxplanters || plantersplaced>=MaxAllowedPlanters) {
					dm_OpenMenu()
					return
				}
			}
		} else {
			break
		}
	}
	;//////// STAGE 2: All Nectars are at or will be above thresholds after harvested ///////////////
	;---- fill from lowest to highest nectar percent
	tempArray:=[]
	lowToHigh:=[] ;nectarname list
	sortstring:=""
	;create sort list
	for key, value in nectars {
		varstring:=(value . "priority")
		currentNectar:=%varstring%
		estimatedNectarPercent:=0
		Loop 3 {
			planterNectar:=PlanterNectar%A_Index%
			if (PlanterNectar=currentNectar) {
				estimatedNectarPercent:=estimatedNectarPercent+PlanterEstPercent%A_Index%
			}
		}
		if (currentNectar!="none") {
			nectarPercent:=ba_GetNectarPercent(currentnectar)+estimatedNectarPercent
			if(key>1)
				sortstring:=(sortstring . ";")
			sortstring:=(sortstring . nectarPercent . "," . value . "," . currentNectar)
		} else {
			break
		}
	}
	;sort list and re-extract nectars in low to high percent order
	sortstring := Sort(sortstring, "D;")
	tempArray := StrSplit(sortstring , ";")
	for i, val in tempArray {
		tempstring:=tempArray[A_Index]
		lowToHigh.InsertAt(A_Index, StrSplit(tempArray[A_Index], ","))
	}
	;temp1:=lowToHigh[1][3]
	;temp2:=lowToHigh[2][3]
	;temp3:=lowToHigh[3][3]
	;temp4:=lowToHigh[4][3]
	;temp5:=lowToHigh[5][3]
	for key, value in lowToHigh {
		currentNectar:=lowToHigh[key][3]
		if (currentNectar = "None")
			continue
		nextPlanter:=[]
		planterSlots:=[]
		;get maxNectarPlanters
		maxNectarPlanters:=0
		for ind, field in %currentNectar%Fields
		{
			tempfieldname := StrReplace(field, " ", "")
			if(%tempfieldname%FieldCheck)
				maxNectarPlanters:=maxNectarPlanters+1
		}
		;get nectarPlantersPlaced
		nectarPlantersPlaced:=0
		Loop 3{
			if(PlanterNectar%A_Index%=currentNectar)
				nectarPlantersPlaced:=nectarPlantersPlaced+1
		}
		Loop 3 {
			if(PlanterName%A_Index%="none")
				planterSlots.push(A_Index)
		}
		for i, planterNum in planterSlots {
		;Loop 3 {
			;--- determine max number of planters ---
			maxplanters:=0
			for x, y in planternames {
				maxplanters := maxplanters + %y%Check
			}
			maxplanters := min(MaxAllowedPlanters, maxplanters)
			;determine last and next fields
			if(currentNectar=currentFieldNectar && not GotoPlanterField && GatherFieldSipping){
				lastnextfield:=ba_getlastfield(currentNectar)
				lastField:=lastNextField[1]
				nextField:=CurrentField
				maxNectarPlanters:=1
			} else {
				lastnextfield:=ba_getlastfield(currentNectar)
				lastField:=lastNextField[1]
				nextField:=lastNextField[2]
			}
			LostPlanters:=""
			nextPlanter:=ba_getNextPlanter(nextField)
			;there is an allowed field for this nectar and an available planter
			if(nextField!="none" && nextPlanter[1]!="none" && plantersplaced<maxplanters && plantersplaced<MaxAllowedPlanters && nectarPlantersPlaced<maxNectarPlanters){
				;determine current nectar percent
				nectarPercent:=ba_GetNectarPercent(currentnectar)
				estimatedNectarPercent:=0
				Loop 3 {
					planterNectar:=PlanterNectar%A_Index%
					if (PlanterNectar=currentNectar) {
						estimatedNectarPercent:=estimatedNectarPercent+PlanterEstPercent%A_Index%
					}
				}
				;is the last element in the array
				if (key=lowToHigh.Length){
					success:=-1, atField:=0
					while (success!=1 && nextField!="none" && nextPlanter[1]!="none") {
						success := ba_placePlanter(nextField, nextPlanter, planterNum, atField)
						switch success {
							case 1: ;planter placed successfully, break loop
							plantersplaced++
							nectarPlantersPlaced++
							ba_SavePlacedPlanter(nextField, nextPlanter, planterNum, currentNectar)
							break

							case 2: ;already a planter in this field, change field and try
							lastnextfield:=ba_getlastfield(currentNectar)
							lastField:=lastNextField[1]
							nextField:=lastNextField[2]
							nextPlanter:=ba_getNextPlanter(nextField)
							atField:=0
							LostPlanters:=""
							Last%currentnectar%Field := nextField
							IniWrite Last%currentnectar%Field, "settings\dm_config.ini", "Planters", "Last" currentnectar "Field"

							case 3: ;3 planters have been placed already, return
							dm_OpenMenu()
							return

							case 4: ;not in a field, try again
							atField:=0

							default: ;cannot find planter, try alternative planter in this field
							nextPlanter:=ba_getNextPlanter(nextField)
							if (nextPlanter[1]="none")
							{
								dm_endWalk()
								break
							}
							else
								atField:=1
						}
						if (A_Index = 10) {
							dm_setStatus("Error", "Failed to place planter in 10 tries!`nMaxAllowedPlanters has been reduced.")
							MaxAllowedPlanters:=max(0, MaxAllowedPlanters-1)
							MainGui["MaxAllowedPlanters"].Value := MaxAllowedPlanters
							IniWrite MaxAllowedPlanters, "settings\dm_config.ini", "Planters", "MaxAllowedPlanters"
							break
						}
					}
				} else { ;is not the last element in the array
					temp:=lowToHigh[key+1][1]
					if ((nectarPercent + estimatedNectarPercent) <= lowToHigh[key+1][1]){
						success:=-1, atField:=0
						while (success!=1 && nextField!="none" && nextPlanter[1]!="none") {
							success := ba_placePlanter(nextField, nextPlanter, planterNum, atField)
							switch success {
								case 1: ;planter placed successfully, break loop
								plantersplaced++
								nectarPlantersPlaced++
								ba_SavePlacedPlanter(nextField, nextPlanter, planterNum, currentNectar)
								break

								case 2: ;already a planter in this field, change field and try
								lastnextfield:=ba_getlastfield(currentNectar)
								lastField:=lastNextField[1]
								nextField:=lastNextField[2]
								nextPlanter:=ba_getNextPlanter(nextField)
								atField:=0
								LostPlanters:=""
								Last%currentnectar%Field := nextField
								IniWrite Last%currentnectar%Field, "settings\dm_config.ini", "Planters", "Last" currentnectar "Field"

								case 3: ;3 planters have been placed already, return
								dm_OpenMenu()
								return

								case 4: ;not in a field, try again
								atField:=0

								default: ;cannot find planter, try alternative planter in this field
								nextPlanter:=ba_getNextPlanter(nextField)
								if (nextPlanter[1]="none")
								{
									dm_endWalk()
									break
								}
								else
									atField:=1
							}
							if (A_Index = 10) {
								dm_setStatus("Error", "Failed to place planter in 10 tries!`nMaxAllowedPlanters has been reduced.")
								MaxAllowedPlanters:=max(0, MaxAllowedPlanters-1)
								MainGui["MaxAllowedPlanters"].Value := MaxAllowedPlanters
								IniWrite MaxAllowedPlanters, "settings\dm_config.ini", "Planters", "MaxAllowedPlanters"
								break
							}
						}
					} else {
						break
					}
				}
			} else {
				break
			}
			;maximum planters have been placed. leave function
			if(plantersplaced=maxplanters || plantersplaced>=MaxAllowedPlanters) {
				dm_OpenMenu()
				return
			}
		}
	}
	;//////// STAGE 3: All Nectars are full? ///////////////
	;just place planters in priority order (this is a failsafe stage)
	for key, value in nectars {
		;--- get nectar priority --
		varstring:=(value . "priority")
		currentNectar:=%varstring%
		if (currentNectar = "None")
			continue
		nextPlanter:=[]
		;get maxNectarPlanters
		maxNectarPlanters:=0
		for ind, field in %currentNectar%Fields
		{
			tempfieldname := StrReplace(field, " ", "")
			if(%tempfieldname%FieldCheck)
				maxNectarPlanters:=maxNectarPlanters+1
		}
		;get nectarPlantersPlaced
		nectarPlantersPlaced:=0
		Loop 3{
			if(PlanterNectar%A_Index%=currentNectar)
				nectarPlantersPlaced:=nectarPlantersPlaced+1
		}
		if (currentNectar!="none") {
			planterSlots:=[]
			Loop 3 {
				if(PlanterName%A_Index%="none")
					planterSlots.push(A_Index)
			}
					for i, planterNum in planterSlots {
			;Loop 3 {
				;--- determine max number of planters ---
				maxplanters:=0
				for x, y in planternames {
					maxplanters := maxplanters + %y%Check
				}
				maxplanters := min(MaxAllowedPlanters, maxplanters)
				;determine last and next fields
				if(currentNectar=currentFieldNectar && not GotoPlanterField && GatherFieldSipping){
					lastnextfield:=ba_getlastfield(currentNectar)
					lastField:=lastNextField[1]
					nextField:=CurrentField
					maxNectarPlanters:=1
				} else {
					lastnextfield:=ba_getlastfield(currentNectar)
					lastField:=lastNextField[1]
					nextField:=lastNextField[2]
				}
				LostPlanters:=""
				nextPlanter:=ba_getNextPlanter(nextField)
				;there is an allowed field for this nectar and an available planter
				if(nextField!="none" && nextPlanter[1]!="none" && plantersplaced<maxplanters && plantersplaced<MaxAllowedPlanters && nectarPlantersPlaced<maxNectarPlanters){
					;determine current nectar percent
					nectarPercent:=ba_GetNectarPercent(currentnectar)
					estimatedNectarPercent:=0
					Loop 3 {
						planterNectar:=PlanterNectar%A_Index%
						if (PlanterNectar=currentNectar) {
							estimatedNectarPercent:=estimatedNectarPercent+PlanterEstPercent%A_Index%

						}
					}
					success:=-1, atField:=0
					while (success!=1 && nextField!="none" && nextPlanter[1]!="none") {
						success := ba_placePlanter(nextField, nextPlanter, planterNum, atField)
						switch success {
							case 1: ;planter placed successfully, break loop
							plantersplaced++
							nectarPlantersPlaced++
							ba_SavePlacedPlanter(nextField, nextPlanter, planterNum, currentNectar)
							break

							case 2: ;already a planter in this field, change field and try
							lastnextfield:=ba_getlastfield(currentNectar)
							lastField:=lastNextField[1]
							nextField:=lastNextField[2]
							nextPlanter:=ba_getNextPlanter(nextField)
							atField:=0
							LostPlanters:=""
							Last%currentnectar%Field := nextField
							IniWrite Last%currentnectar%Field, "settings\dm_config.ini", "Planters", "Last" currentnectar "Field"

							case 3: ;3 planters have been placed already, return
							dm_OpenMenu()
							return

							case 4: ;not in a field, try again
							atField:=0

							default: ;cannot find planter, try alternative planter in this field
							nextPlanter:=ba_getNextPlanter(nextField)
							if (nextPlanter[1]="none")
							{
								dm_endWalk()
								break
							}
							else
								atField:=1
						}
						if (A_Index = 10) {
							dm_setStatus("Error", "Failed to place planter in 10 tries!`nMaxAllowedPlanters has been reduced.")
							MaxAllowedPlanters:=max(0, MaxAllowedPlanters-1)
							MainGui["MaxAllowedPlanters"].Value := MaxAllowedPlanters
							IniWrite MaxAllowedPlanters, "settings\dm_config.ini", "Planters", "MaxAllowedPlanters"
							break
						}
					}
				} else {
					break
				}
				;maximum planters have been placed. leave function
				if(plantersplaced=maxplanters || plantersplaced>=MaxAllowedPlanters) {
					dm_OpenMenu()
					return
				}
			}
		} else {
			break
		}
	}
	dm_OpenMenu()
}
ba_GetNectarPercent(var){
	global nectarnames, totalCom, totalMot, totalRef, totalSat, totalInv
	static nectarcolors := Map("comforting",0x7E9EB3, "motivating",0x937DB3, "satisfying",0xB398A7, "refreshing",0x78B375, "invigorating",0xB35951)
	for key, value in nectarnames {
		if (var=value){
			nectarColor := nectarcolors[StrLower(var)]
			hwnd := GetRobloxHWND()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			; one picture for the search and the height of the bar. Reading its pixels from the screen one by one took a second
			static dot := Gdip_CreateBitmap(1, 1)
			Gdip_SetPixel(dot, 0, 0, 0xFF000000 | nectarColor)
			view := dm_Picture(windowX, windowY+offsetY+30, 861, 160)
			if (result := (view.bitmap > 0 && Gdip_ImageSearch(view.bitmap, dot, &pos, , , , 121) = 1))
				bx2 := windowX + SubStr(pos, 1, InStr(pos, ",")-1), by2 := view.y + SubStr(pos, InStr(pos, ",")+1)
			If (result = 1) {
				nexty:=by2+1
				pixels:=1
				loop 38 {
					OutputVar := view.Color(bx2, nexty)
					If (OutputVar=nectarColor) {
						nexty:=nexty+1
						pixels:=pixels+1
					} else {
						nectarpercent:=round(pixels/38*100, 0)
						break
					}
				}
			} else {
				nectarpercent:=0
			}
		}
	}
	if (nectarpercent=100)
		nectarpercent:=99.99
	total%SubStr(var, 1, 3)% := nectarpercent
	return nectarpercent
}
ba_getLastField(currentnectar){
	global ComfortingFields, RefreshingFields, SatisfyingFields, MotivatingFields, InvigoratingFields
		, LastComfortingField, LastRefreshingField, LastSatisfyingField, LastMotivatingField, LastInvigoratingField
		, BambooFieldCheck, BlueFlowerFieldCheck, CactusFieldCheck, CloverFieldCheck, CoconutFieldCheck, DandelionFieldCheck, MountainTopFieldCheck, MushroomFieldCheck
		, PepperFieldCheck, PineTreeFieldCheck, PineappleFieldCheck, PumpkinFieldCheck, RoseFieldCheck, SpiderFieldCheck, StrawberryFieldCheck, StumpFieldCheck, SunflowerFieldCheck
		, PlanterField1, PlanterField2, PlanterField3

	(arr := []).Length := 2, arr.Default := ""
	if (currentNectar = "None")
		return arr
	availablefields:=[]
	arr[1] := Last%currentnectar%Field
	;determine allowed fields
	for key, value in %currentnectar%Fields {
		tempfieldname := StrReplace(value, " ", "")
		if(%tempfieldname%FieldCheck && value!=PlanterField1 && value!=PlanterField2 && value!=PlanterField3)
			availablefields.Push(value)
	}
	arraylen:=availablefields.Length
	;no allowed fields exist for this nectar
	if(arraylen=0)
		arr[2] := "None"
	;find index of last nectar field
	for k, v in availablefields {
		;found index of last nectar field in availablefields
		if (v=Last%currentnectar%Field)
		{
			arr[2] := availablefields[Mod(k,arrayLen)+1]
			break
		}
	}
	if !arr[2]
		arr[1] := availablefields[1], arr[2] := availablefields.Has(2) ? availablefields[2] : availablefields[1]
	return arr
}
ba_getNextPlanter(nextfield){
	global BambooPlanters, BlueFlowerPlanters, CactusPlanters, CloverPlanters, CoconutPlanters, DandelionPlanters, MountainTopPlanters, MushroomPlanters, PepperPlanters
		, PineTreePlanters, PineapplePlanters, PumpkinPlanters, RosePlanters, SpiderPlanters, StrawberryPlanters, StumpPlanters, SunflowerPlanters
		, PlasticPlanterCheck, CandyPlanterCheck, BlueClayPlanterCheck, RedClayPlanterCheck, TackyPlanterCheck, PesticidePlanterCheck, HeatTreatedPlanterCheck
		, HydroponicPlanterCheck, PetalPlanterCheck, PaperPlanterCheck, TicketPlanterCheck, PlanterOfPlentyCheck
		, PlanterName1, PlanterName2, PlanterName3
	global LostPlanters
	;determine available planters
	tempFieldName := StrReplace(nextfield, " ", "")
	tempArrayName := (tempfieldname . "Planters")
	arrayLen:=IsSet(%tempfieldname%Planters) ? %tempfieldname%Planters.Length : 0
	nextPlanterName:="none"
	nextPlanterNectarBonus:=0
	nextPlanterGrowBonus:=0
	nextPlanterGrowTime:=0
	Loop arrayLen {
		tempPlanter:=Trim(%tempfieldname%Planters[A_Index][1])
		tempPlanterCheck:=%tempPlanter%Check
		if(tempPlanterCheck && tempPlanter!=PlanterName1 && tempPlanter!=PlanterName2 && tempPlanter!=PlanterName3)
		{
			if (!InStr(LostPlanters, tempPlanter) && !dm_Aside(tempPlanter))
			{
				nextPlanterName:=%tempfieldname%Planters[A_Index][1]
				nextPlanterNectarBonus:=%tempfieldname%Planters[A_Index][2]
				nextPlanterGrowBonus:=%tempfieldname%Planters[A_Index][3]
				nextPlanterGrowTime:=%tempfieldname%Planters[A_Index][4]
				break
			}
		}
	}
	return [nextPlanterName, nextPlanterNectarBonus, nextPlanterGrowBonus, nextPlanterGrowTime]
}
ba_placePlanter(fieldName, planter, planterNum, atField:=0){
	global BambooFieldCheck, BlueFlowerFieldCheck, CactusFieldCheck, CloverFieldCheck, CoconutFieldCheck, DandelionFieldCheck, MountainTopFieldCheck, MushroomFieldCheck, PepperFieldCheck, PineTreeFieldCheck, PineappleFieldCheck, PumpkinFieldCheck, RoseFieldCheck, SpiderFieldCheck, StrawberryFieldCheck, StumpFieldCheck, SunflowerFieldCheck, MaxAllowedPlanters, LostPlanters, bitmaps, ZoomOut

	dm_updateAction("Planters")

	dm_setShiftLock(0)

	planterName := planter[1]
	if (atField = 0)
	{
		dm_Reset()
		dm_OpenMenu("itemmenu")
		dm_setStatus("Traveling", (planterName . " (" . fieldName . ")"))
		dm_gotoPlanter(fieldName, 0)
	}

	planterPos := dm_InventorySearch(planterName, "up", 4)
	if (planterPos = 0)
	{
		; when the camera got too close, the wheel zooms instead of moving the list: zoom out and look once more
		dm_setStatus("Searching", planterName " in the inventory, second look")
		KeyWait "F14", "T120 L"
		Loop 5
		{
			dm_SendInput "{" ZoomOut "}"
			Sleep 100
		}
		planterPos := dm_InventorySearch(planterName, "up", 4)
	}

	if (planterPos = 0) ; planter not in inventory
	{
		dm_setStatus("Missing", planterName)
		LostPlanters.=planterName
		dm_Aside(planterName, 1)
		if dm_PlanterBack(planterName, planterNum)
			return 3
		ba_saveConfig_()
		return 0
	}
	else
	{
		GetRobloxClientPos()
		MouseMove windowX+planterPos[1], windowY+planterPos[2]
	}

	KeyWait "F14", "T120 L" ; wait for gotoPlanter finish
	dm_endWalk()

	dm_setStatus("Placing", planterName)
	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	Loop 10
	{
		GetRobloxClientPos(hwnd)
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|" windowWidth//2 "|" Max(480, windowHeight-offsetY-150))

		if (A_Index = 1)
		{
			; wait for red vignette effect to disappear
			Loop 40
			{
				if (Gdip_ImageSearch(pBMScreen, bitmaps["item"], , , , 6, , 2) = 1)
					break
				else
				{
					if (A_Index = 40)
					{
						Gdip_DisposeImage(pBMScreen)
						dm_setStatus("Missing", planterName)
						LostPlanters.=planterName
						ba_saveConfig_()
						return 0
					}
					else
					{
						Sleep 50
						Gdip_DisposeImage(pBMScreen)
						pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|" windowWidth//2 "|" Max(480, windowHeight-offsetY-150))
					}
				}
			}
		}

		if ((Gdip_ImageSearch(pBMScreen, bitmaps[planterName], &planterPos, , , 306, , 10, , 5) != 1) || (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], , windowWidth//2-250, , , , 2, , 2) = 1)) {
			Gdip_DisposeImage(pBMScreen)
			break
		}
		Gdip_DisposeImage(pBMScreen)

		dm_Drag(windowX+30, windowY+SubStr(planterPos, InStr(planterPos, ",")+1)+190, windowX+windowWidth//2, windowY+windowHeight//2, 5)
		Sleep 200
	}
	Loop 50
	{
		GetRobloxClientPos(hwnd)
		loop 3 {
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
			if (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], &pos, , , , , 2, , 2) = 1) {
				MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1), windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
				Sleep 150
				IniWrite planterName "|" fieldName "|" nowUnix(), "settings\dm_config.ini", "Planters", "PlanterPending"
				Click
				sleep 100
				Gdip_DisposeImage(pBMScreen)
				MouseMove windowX+350, windowY+offsetY+100
				break 2
			}
			Gdip_DisposeImage(pBMScreen)
			Sleep 50 ; delay in case of lag
		}

		if (A_Index = 50) {
			dm_setStatus("Missing", planterName)
			LostPlanters.=planterName
			ba_saveConfig_()
			return 0
		}

		Sleep 100
	}

	Loop 10
	{
		Sleep 100
		imgPos := dm_imgSearch("3Planters.png",30,"lowright")
		If (imgPos[1] = 0){
			MaxAllowedPlanters:=max(0, MaxAllowedPlanters-1)
			MainGui["MaxAllowedPlanters"].Value := MaxAllowedPlanters
			dm_setStatus("Error", "3 Planters already placed!`nMaxAllowedPlanters has been reduced.")
			ba_saveConfig_()
			Sleep 500
			IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
			return 3
		}
		imgPos := dm_imgSearch("planteralready.png",30,"lowright")
		If (imgPos[1] = 0){
			IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
			return 2
		}
		imgPos := dm_imgSearch("standing.png",30,"lowright")
		If (imgPos[1] = 0){
			IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
			return 4
		}
	}
	return 1
}
ba_harvestPlanter(planterNum){
	global PlanterName1, PlanterName2, PlanterName3, PlanterField1, PlanterField2, PlanterField3, PlanterHarvestTime1, PlanterHarvestTime2, PlanterHarvestTime3, PlanterNectar1, PlanterNectar2, PlanterNectar3, PlanterEstPercent1, PlanterEstPercent2, PlanterEstPercent3, PlanterGlitterC1, PlanterGlitterC2, PlanterGlitterC3, PlanterGlitter1, PlanterGlitter2, PlanterGlitter3, BackKey, RightKey, objective, TotalPlantersCollected, SessionPlantersCollected, HarvestFullGrown, ConvertFullBagHarvest, GatherPlanterLoot, BackpackPercent, bitmaps, SC_E, HiveBees, PlanterHarvestNow1, PlanterHarvestNow2, PlanterHarvestNow3

	dm_updateAction("Planters")

	planterName:=PlanterName%planterNum%
	fieldName:=PlanterField%planterNum%
	dm_setShiftLock(0)
	dm_Reset(1, ((GatherPlanterLoot = 1) && ((fieldname = "Rose") || (fieldname = "Pine Tree") || (fieldname = "Pumpkin") || (fieldname = "Cactus") || (fieldname = "Spider"))) ? min(20000, (60-HiveBees)*1000) : 0)
	dm_setStatus("Traveling", planterName . " (" . fieldName . ")")
	dm_gotoPlanter(fieldName)
	dm_setStatus("Collecting", (planterName . " (" . fieldName . ")"))
	while ((A_Index <= 5) && !(findPlanter := (dm_imgSearch("e_button.png",10)[1] = 0)))
		Sleep 200
	if (findPlanter = 0) {
		dm_setStatus("Searching", (planterName . " (" . fieldName . ")"))
		findPlanter := dm_searchForE()
	}
	if (findPlanter = 0) {
		;check for phantom planter
		dm_setStatus("Checking", "Phantom Planter: " . planterName)
		ActivateRoblox()
		GetRobloxClientPos()

		dm_OpenMenu("itemmenu")
		planterPos := dm_InventorySearch(planterName, "up", 4)

		if (planterPos != 0) { ; found planter in inventory planter is a phantom
			dm_setStatus("Found", planterName . ". Clearing Data.")
			;reset values
			PlanterName%planterNum% := "None"
			PlanterField%planterNum% := "None"
			PlanterNectar%planterNum% := "None"
			PlanterHarvestTime%planterNum% := 2147483647
			PlanterEstPercent%planterNum% := 0
			PlanterGlitterC%planterNum% := 0
			PlanterGlitter%planterNum% := 0
			;write values to ini
			IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterName" planterNum
			IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterField" planterNum
			IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterNectar" planterNum
			IniWrite 2147483647, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" planterNum
			IniWrite 0, "settings\dm_config.ini", "Planters", "PlanterEstPercent" planterNum
			IniWrite PlanterGlitter%planterNum%, "settings\dm_config.ini", "Planters", "PlanterGlitter" planterNum
			IniWrite PlanterGlitterC%planterNum%, "settings\dm_config.ini", "Planters", "PlanterGlitterC" planterNum
			return 1
		}
		else
			return 0
	}
	else {
		dm_SendInput "{" SC_E " down}"
		Sleep 100
		dm_SendInput "{" SC_E " up}"

		hwnd := GetRobloxHWND()
		offsetY := GetYOffset(hwnd)
		Loop 50
		{
			GetRobloxClientPos(hwnd)
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY+36 "|200|120")
			if (Gdip_ImageSearch(pBMScreen, bitmaps["e_button"], , , , , , 2, , 6) = 0) {
				Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMScreen)

			Sleep 100

			if (A_Index = 50)
				return 0
		}

		Sleep 50 ; wait for game to update frame
		GetRobloxClientPos(hwnd)
		if ((HarvestFullGrown = 1) && !PlanterHarvestNow%planterNum%) {
			loop 3 {
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["no"], &pos, , , , , 2, , 3) = 1) {
					MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1), windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
					Sleep 150
					Click
					sleep 100
					MouseMove windowX+350, windowY+offsetY+100
					Gdip_DisposeImage(pBMScreen)
					dm_PlanterTimeUpdate(FieldName)
					return 1
				}
				Gdip_DisposeImage(pBMScreen)
			}
		}
		else {
			; a planter that is far from grown always asks yes or no first. When that isn't seen, the planter is still in the field
			grown := 0, answered := 0, closed := 0
			for row in %StrReplace(fieldName, " ")%Planters
				if (row[1] = planterName)
					grown := row[4]*3600
			early := (nowUnix() - IniRead("settings\dm_config.ini", "Planters", "PlanterPlaced" planterNum, 0) < 0.6*grown)
			; also when it should be over 60% grown: the question can come late, and without an answer the planter stays where it is
			ripe := (nowUnix() - IniRead("settings\dm_config.ini", "Planters", "PlanterPlaced" planterNum, 0) >= 1.05*grown)
			while (A_Index <= ((early || answered) ? 40 : ripe ? 3 : 25)) {
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], &pos, , , , , 2, , 2) = 1) {
					MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1), windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
					Sleep 150
					Click
					sleep 100
					MouseMove windowX+350, windowY+offsetY+100
					Gdip_DisposeImage(pBMScreen)
					If PlanterHarvestNow%planterNum%
						IniWrite 0, "settings\dm_config.ini", "Planters", "PlanterHarvestNow" planterNum
					answered := 1
					continue ; look again: a click is dropped when another window lies over the game
				}
				Gdip_DisposeImage(pBMScreen)
				if (closed := answered)
					break
				Sleep 50 ; delay in case of lag
			}
			if ((early || answered) && !closed) {
				dm_setStatus("Warning", planterName " (" fieldName "): the question whether to harvest it " (answered ? "stays open" : "wasn't seen") ", trying again")
				return 0
			}
		}


		;reset values
		PlanterName%planterNum% := "None"
		PlanterField%planterNum% := "None"
		PlanterNectar%planterNum% := "None"
		PlanterHarvestTime%planterNum% := 2147483647
		PlanterEstPercent%planterNum% := 0
		PlanterGlitterC%planterNum% := 0
		PlanterGlitter%planterNum% := 0
		;write values to ini
		IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterName" planterNum
		IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterField" planterNum
		IniWrite "None", "settings\dm_config.ini", "Planters", "PlanterNectar" planterNum
		IniWrite 2147483647, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" planterNum
		IniWrite 0, "settings\dm_config.ini", "Planters", "PlanterEstPercent" planterNum
		IniWrite PlanterGlitter%planterNum%, "settings\dm_config.ini", "Planters", "PlanterGlitter" planterNum
		IniWrite PlanterGlitterC%planterNum%, "settings\dm_config.ini", "Planters", "PlanterGlitterC" planterNum
		TotalPlantersCollected:=TotalPlantersCollected+1
		SessionPlantersCollected:=SessionPlantersCollected+1
		PostSubmacroMessage("StatMonitor", 0x5555, 4, 1)
		IniWrite TotalPlantersCollected, "settings\dm_config.ini", "Status", "TotalPlantersCollected"
		IniWrite SessionPlantersCollected, "settings\dm_config.ini", "Status", "SessionPlantersCollected"
		;gather loot
		if (GatherPlanterLoot = 1)
		{
			dm_setStatus("Looting", planterName . " Loot")
			Sleep 1000
			movement := dm_Walk(7, BackKey, RightKey)
			dm_createWalk(movement)
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T20 L"
			dm_endWalk()
			dm_loot(9, 5, "left")
		}
		if ((ConvertFullBagHarvest = 1) && (BackpackPercent >= 95))
		{
			; loot path end location for some fields prevents successful return to hive
			If (GatherPlanterLoot = 1) {
				If (fieldname = "Cactus") || (fieldname = "Sunflower") {
					sleep 200
					dm_Move(1500*round(18/MoveSpeedNum, 8), RightKey)
					sleep 200
				}
			}
			blocked := !dm_walkFrom(fieldName)
			DisconnectCheck()
			if !blocked
				dm_findHiveSlot()
		}
		return 1
	}
}
ba_SavePlacedPlanter(fieldName, planter, planterNum, nectar){
	global PlanterName1, PlanterName2, PlanterName3
		, PlanterField1, PlanterField2, PlanterField3
		, PlanterHarvestTime1, PlanterHarvestTime2, PlanterHarvestTime3
		, PlanterNectar1, PlanterNectar2, PlanterNectar3
		, PlanterEstPercent1, PlanterEstPercent2, PlanterEstPercent3
		, LastComfortingField, LastMotivatingField, LastSatisfyingField, LastRefreshingField, LastInvigoratingField, HarvestInterval
	global PlasticPlanterCheck, CandyPlanterCheck, BlueClayPlanterCheck, RedClayPlanterCheck, TackyPlanterCheck, PesticidePlanterCheck, HeatTreatedPlanterCheck
		, HydroponicPlanterCheck, PetalPlanterCheck, PaperPlanterCheck, TicketPlanterCheck, PlanterOfPlentyCheck
		, n1minPercent, n2minPercent, n3minPercent, n4minPercent, n5minPercent, AutomaticHarvestInterval, HarvestFullGrown
	;temp1:=planter[1]
	;temp2:=planter[2]
	;temp3:=planter[3]
	;temp4:=planter[4]
	;save placed planter to ini
	PlanterName%planterNum%:=planter[1]
	PlanterField%planterNum%:=fieldName
	PlanterNectar%planterNum%:=nectar
	PlanterNameN:=PlanterName%planterNum%
	PlanterFieldN:=PlanterField%planterNum%
	PlanterNectarN:=PlanterNectar%planterNum%
	Last%nectar%Field:=fieldname
	;calculate harvest time
	estimatedNectarPercent:=0
	Loop 3 { ;3 max positions
		planterNectar:=PlanterNectar%A_Index%
		if (PlanterNectar=nectar) {
			estimatedNectarPercent:=estimatedNectarPercent+PlanterEstPercent%A_Index%
		}
	}
	estimatedNectarPercent:=estimatedNectarPercent+ba_GetNectarPercent(nectar) ;projected nectar percent
	minPercent:=estimatedNectarPercent
	Loop 5{ ;5 nectar priorities
		if(n%A_Index%priority=nectar && minPercent<=n%A_Index%minPercent)
			minPercent:=n%A_Index%minPercent ; minPercent > estimatedNectarPercent
	}
	temp1:=minPercent-estimatedNectarPercent
	;timeToCap:=(max(0,(100-estimatedNectarPercent))*.24)/planter[2] ;hours
	timeToCap:=max(0.25,((max(0,(100-estimatedNectarPercent)/planter[2]))*.24)/planter[3]) ;hours
	if(planter[2]*planter[3]<1.2){ ;less than 20% overall bonus
		autoInterval:=min(timeToCap, 0.5)
	}
	;if((minPercent > estimatedNectarPercent) && ((minPercent-estimatedNectarPercent)>=5) && ((estimatedNectarPercent)<=100)){
	else if((minPercent > estimatedNectarPercent) && ((estimatedNectarPercent)<=90)){
		;autoInterval:=((minPercent-estimatedNectarPercent)*.24)/planter[2] ;hours
		if (estimatedNectarPercent>0) {
			bonusTime:=(100/estimatedNectarPercent)*planter[2]*planter[3]
			autoInterval:=(((minPercent-estimatedNectarPercent+bonusTime)/planter[2])*.24)/planter[3] ;hours
		} else {
			autoInterval:=planter[4] ;hours
		}

	} else { ;minPercent <= estimatedNectarPercent
		autoInterval:=timeToCap
	}
	;nec=planter[2]
	;gro=planter[3]
	if(AutomaticHarvestInterval) {
		planterHarvestInterval:=floor(dm_NectarHarvestAfter(planter, dm_NectarHours(nectar), timeToCap)*60*60)
		PlanterHarvestTime%planterNum%:=nowUnix()+planterHarvestInterval
	} else if(HarvestFullGrown) {
		planterHarvestInterval:=floor(planter[4]*60*60)
		PlanterHarvestTime%planterNum%:=nowUnix()+planterHarvestInterval
	} else {
		;planterHarvestInterval:=floor(min(planter[4], HarvestInterval, (timeToCap+timeToCap/(planter[2]*planter[3])))*60*60)
		;planterHarvestInterval:=floor(min(planter[4], HarvestInterval)*60*60)
		;temp1:=planter[4]
		planterHarvestInterval:=floor(min(planter[4], HarvestInterval)*60*60)
		smallestHarvestInterval:=nowUnix()+planterHarvestInterval
		Loop 3 {
			if(PlanterHarvestTime%A_Index%>nowUnix() && PlanterHarvestTime%A_Index%<smallestHarvestInterval)
				smallestHarvestInterval:=PlanterHarvestTime%A_Index%
		}
		PlanterHarvestTime%planterNum%:=min(smallestHarvestInterval, nowUnix()+planterHarvestInterval)
		temp:=PlanterHarvestTime%planterNum%
	}
	;PlanterHarvestTime%planterNum%:=toUnix_()+planterHarvestInterval
	PlanterHarvestTimeN:=PlanterHarvestTime%planterNum%
	;PlanterEstPercent%planterNum%:=round((floor(min(planter[3], HarvestInterval)*60*60)*planter[2]-floor(min(planter[3], HarvestInterval)*60*60))/864, 1)
	PlanterEstPercent%planterNum%:=round((floor(planterHarvestInterval)*planter[2])/864, 1)
	PlanterEstPercentN:=PlanterEstPercent%planterNum%
	;save changes
	IniWrite PlanterNameN, "settings\dm_config.ini", "Planters", "PlanterName" planterNum
	IniWrite PlanterFieldN, "settings\dm_config.ini", "Planters", "PlanterField" planterNum
	IniWrite PlanterNectarN, "settings\dm_config.ini", "Planters", "PlanterNectar" planterNum

	;make all harvest times equal
	Loop 3 {
		if(not HarvestFullGrown && PlanterHarvestTime%A_Index% > PlanterHarvestTimeN && PlanterHarvestTime%A_Index% < PlanterHarvestTimeN + 600)
			IniWrite PlanterHarvestTimeN, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" A_Index
		else if(A_Index=planterNum)
			IniWrite PlanterHarvestTimeN, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" planterNum
	}

	IniWrite PlanterEstPercentN, "settings\dm_config.ini", "Planters", "PlanterEstPercent" planterNum
	IniWrite fieldname, "settings\dm_config.ini", "Planters", "Last" nectar "Field"
	IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
	IniWrite nowUnix(), "settings\dm_config.ini", "Planters", "PlanterPlaced" planterNum
	if !(PlanterNameN ~= "^(Paper|Ticket)Planter$") ; those are used up when harvested
		IniWrite fieldName ":" nectar ":" nowUnix(), "settings\dm_config.ini", "Planters", "Where" PlanterNameN
}

mp_Planter() { ;//todo: merge these manual planter functions as much as possible with Planters+ functions, lots of code duplication here!
	Global
	Local TimeElapsed, GlitterPos, field, i, k, v
	Global PlanterGlitter1, PlanterGlitter2, PlanterGlitter3, PlanterGlitterC1, PlanterGlitterC2, PlanterGlitterC3, PlanterHarvestFull1, PlanterHarvestFull2, PlanterHarvestFull3, PlanterSS1, PlanterSS2, PlanterSS3

	If (PlanterMode != 1)
		Return
	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt())
		return

	; if enabled, take any/all planter screenshots before further planter actions
	If (PlanterSS1 || PlanterSS2 || PlanterSS3)
		dm_planterSS()

	Loop 2 {
		Loop 3 {
			If (!MSlot%A_Index%Cycle1Field)
				Continue
			; reset Release variable to 0 if planter slot empty
			If (PlanterField%A_Index% = "None") {
				PlanterHarvestNow%A_Index% := 0
				IniWrite PlanterHarvestNow%A_Index%, "settings\dm_config.ini", "Planters", "PlanterHarvestNow" A_Index
			}
			; reset Hold and Smoking variables to 0 if planter slot empty, disable auto harvest no longer selected, or user has set to Harvest Now with remote control
			If ((!MPuffModeA) || (!MPuffMode%A_Index%) || (PlanterField%A_Index% = "None")  || (PlanterHarvestNow%A_Index%)) {
				MPlanterHold%A_Index% := 0
				IniWrite MPlanterHold%A_Index%, "settings\dm_config.ini", "Planters", "MPlanterHold" A_Index
				MPlanterSmoking%A_Index% := 0
				IniWrite MPlanterSmoking%A_Index%, "settings\dm_config.ini", "Planters", "MPlanterSmoking" A_Index
			}
			If (PlanterHarvestTime%A_Index% > 2147483646 ) {
				mp_PlantPlanter(A_Index)
			} Else if (!MPlanterHold%A_Index% && (PlanterName%A_Index%!="None") && (PlanterField%A_Index%!="None")) {
				If (nowUnix() >= PlanterHarvestTime%A_Index%)
					mp_HarvestPlanter(A_Index)
				If (PlanterHarvestFull%A_Index% == "Full" && (nowUnix() - LastGlitter >= 900) && PlanterGlitterC%A_Index% && !PlanterGlitter%A_Index%) {
					i := A_Index, field := StrReplace(PlanterField%A_Index%, " ")
					for k,v in %field%Planters {
						if (v[1] = PlanterName%i%) {
							PlanterGrowTime := v[4]
							break
						}
					}
					If ((PlanterHarvestTime%A_Index% - nowUnix()) >= Round(3600 * PlanterGrowTime * 0.5)) {
						mp_UseGlitter(A_Index)
					}
				}
			}
		}
	}
}

dm_planterSS(){
	Global

	Loop 3 {
		If (PlanterSS%A_Index%) {
			dm_setShiftLock(0)
			dm_Reset(dm_Reset(1, ((PlanterField%A_Index% = "Rose") || (PlanterField%A_Index% = "Pine Tree") || (PlanterField%A_Index% = "Pumpkin") || (PlanterField%A_Index% = "Cactus") || (PlanterField%A_Index% = "Spider")) ? min(20000, (60-HiveBees)*1000) : 0))
			dm_setStatus("Traveling", PlanterName%A_Index% " (" PlanterField%A_Index% ")")
			dm_gotoPlanter(PlanterField%A_Index%, 1)

			dm_SendInput "{" ZoomIn " 2}"

			; fields where the view is initially obstructed
			If ((PlanterField%A_Index% = "Rose") || (PlanterField%A_Index% = "Mountain Top")) {
				sleep 200
				dm_SendInput "{" RotRight " 3}"
			}
			If ((PlanterField%A_Index% = "Bamboo") || (PlanterField%A_Index% = "Rose") || (PlanterField%A_Index% = "Cactus") || (PlanterField%A_Index% = "Mountain Top")) {
				loop 3 {
					sleep 200
					dm_SendInput "{" ZoomOut " 2}"
				}
			}

			Sleep 2000
			dm_setStatus("Screenshot", (PlanterName%A_Index% . " (" . PlanterField%A_Index% . ")"))
			Sleep 2000

			PlanterSS%A_Index%:=0
			IniWrite 0, "settings\dm_config.ini", "Planters", "PlanterSS" A_Index
		}
	}
}

mp_PlantPlanter(PlanterIndex) {
	Global
	Local CycleIndex, MFieldName, MPlanterName, planterPos, pBMScreen, imgPos, field, k, v, hwnd
	Static MHarvestIntervalValue := Map("30 mins", 0.5
		, "1 hour", 1
		, "2 hours", 2
		, "3 hours", 3
		, "4 hours", 4
		, "5 hours", 5
		, "6 hours", 6)
	, MFieldNectars := Map("Dandelion", "Comforting"
		, "Bamboo", "Comforting"
		, "Pine Tree", "Comforting"
		, "Coconut", "Refreshing"
		, "Strawberry", "Refreshing"
		, "Blue Flower", "Refreshing"
		, "Pineapple", "Satisfying"
		, "Sunflower", "Satisfying"
		, "Pumpkin", "Satisfying"
		, "Stump", "Motivating"
		, "Spider", "Motivating"
		, "Mushroom", "Motivating"
		, "Rose", "Motivating"
		, "Pepper", "Invigorating"
		, "Mountain Top", "Invigorating"
		, "Clover", "Invigorating"
		, "Cactus", "Invigorating")

	dm_updateAction("Planters")

	Loop MSlot%PlanterIndex%MaxCycle {
		CycleIndex := PlanterManualCycle%PlanterIndex%
		MFieldName := MSlot%PlanterIndex%Cycle%CycleIndex%Field
		MPlanterName := (StrReplace(MSlot%PlanterIndex%Cycle%CycleIndex%Planter, " ") (MSlot%PlanterIndex%Cycle%CycleIndex%Planter = "Planter Of Plenty" ? "" : "Planter"))
		If (PlanterField1 = MFieldName || PlanterField2 = MFieldName || PlanterField3 = MFieldName || PlanterName1 = MPlanterName || PlanterName2 = MPlanterName || PlanterName3 = MPlanterName) {
			PlanterManualCycle%PlanterIndex% := Mod(PlanterManualCycle%PlanterIndex%, MSlot%PlanterIndex%MaxCycle) + 1
			mp_UpdateCycles()
		} Else
			Break
		If (A_Index = MSlot%PlanterIndex%MaxCycle)
			Return
	}

	dm_setShiftLock(0)

	dm_Reset()
	dm_OpenMenu("itemmenu")
	dm_setStatus("Traveling", MPlanterName " (" MFieldName ")")
	dm_gotoPlanter(MFieldName, 0)

	ActivateRoblox()
	GetRobloxClientPos()

	planterPos := dm_InventorySearch(MPlanterName, "up", 4) ;~ new function

	if (planterPos = 0) ; planter not in inventory
	{
		dm_setStatus("Missing", MPlanterName)
		return 0
	}
	else
		MouseMove windowX+planterPos[1], windowY+planterPos[2]

	KeyWait "F14", "T120 L" ; wait for gotoPlanter finish
	dm_endWalk()

	dm_setStatus("Placing", MPlanterName)
	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	Loop 10
	{
		GetRobloxClientPos(hwnd)
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|" windowWidth//2 "|" Max(480, windowHeight-offsetY-150))

		if (A_Index = 1)
		{
			; wait for red vignette effect to disappear
			Loop 40
			{
				if (Gdip_ImageSearch(pBMScreen, bitmaps["item"], , , , 6, , 2) = 1)
					break
				else
				{
					if (A_Index = 40)
					{
						Gdip_DisposeImage(pBMScreen)
						dm_setStatus("Missing", MPlanterName)
						return 0
					}
					else
					{
						Sleep 50
						Gdip_DisposeImage(pBMScreen)
						pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|" windowWidth//2 "|" Max(480, windowHeight-offsetY-150))
					}
				}
			}
		}

		if ((Gdip_ImageSearch(pBMScreen, bitmaps[MPlanterName], &planterPos, , , 306, , 10, , 5) != 1) || (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], , windowWidth//2-250, , , , 2, , 2) = 1)) {
			Gdip_DisposeImage(pBMScreen)
			break
		}
		Gdip_DisposeImage(pBMScreen)

		dm_Drag(windowX+30, windowY+SubStr(planterPos, InStr(planterPos, ",")+1)+190, windowX+windowWidth//2, windowY+windowHeight//2, 5)
		Sleep 200
	}
	Loop 50
	{
		GetRobloxClientPos(hwnd)
		loop 3 {
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
			if (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], &pos, , , , , 2, , 2) = 1) {
				MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1), windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
				Sleep 150
				Click
				sleep 100
				Gdip_DisposeImage(pBMScreen)
				MouseMove windowX+350, windowY+offsetY+100
				break 2
			}
			Gdip_DisposeImage(pBMScreen)
			Sleep 50 ; delay in case of lag
		}

		if (A_Index = 50) {
			dm_setStatus("Missing", MPlanterName)
			return 0
		}

		Sleep 100
	}

	Loop 10
	{
		Sleep 100
		imgPos := dm_imgSearch("3Planters.png",30,"lowright")
		If (imgPos[1] = 0){
			dm_setStatus("Error", "3 Planters already placed!")
			Sleep 500
			return 3
		}
		imgPos := dm_imgSearch("planteralready.png",30,"lowright")
		If (imgPos[1] = 0){
			return 2
		}
		imgPos := dm_imgSearch("standing.png",30,"lowright")
		If (imgPos[1] = 0){
			return 4
		}
	}

	PlanterName%PlanterIndex% := MPlanterName
	PlanterField%PlanterIndex% := MFieldName
	PlanterNectar%PlanterIndex% := MFieldNectars[StrTitle(MFieldName)]
	PlanterGlitterC%PlanterIndex% := MSlot%PlanterIndex%Cycle%CycleIndex%Glitter
	PlanterGlitter%PlanterIndex% := 0
	if ((PlanterHarvestFull%PlanterIndex% := MSlot%PlanterIndex%Cycle%CycleIndex%AutoFull) = "Full") {
		field := StrReplace(PlanterField%PlanterIndex%, " ")
		for k,v in %field%Planters {
			if (v[1] = PlanterName%PlanterIndex%) {
				PlanterHarvestTime%PlanterIndex% := nowUnix() + Round(v[4] * 3600)
				break
			}
		}
	} else {
		PlanterHarvestTime%PlanterIndex% := nowUnix() + Integer(3600 * MHarvestIntervalValue[MHarvestInterval])
		Loop 3
			If (PlanterHarvestTime%A_Index% < PlanterHarvestTime%PlanterIndex% && PlanterHarvestTime%A_Index% > PlanterHarvestTime%PlanterIndex% - 300)
				PlanterHarvestTime%PlanterIndex% := PlanterHarvestTime%A_Index%
	}

	IniWrite PlanterName%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterName" PlanterIndex
	IniWrite PlanterField%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterField" PlanterIndex
	IniWrite PlanterNectar%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterNectar" PlanterIndex
	IniWrite PlanterGlitter%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterGlitter" PlanterIndex
	IniWrite PlanterGlitterC%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterGlitterC" PlanterIndex
	IniWrite PlanterHarvestFull%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestFull" PlanterIndex
	IniWrite PlanterHarvestTime%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" PlanterIndex

	If (nowUnix() - LastGlitter >= 900 && PlanterGlitterC%PlanterIndex% && !PlanterGlitter%PlanterIndex%)
		mp_UseGlitter(PlanterIndex, 1)

	return 1
}

mp_UseGlitter(PlanterIndex, atField:=0) {
	Global
	Local pBMScreen, glitterPos

	dm_setShiftLock(0)

	if (atField = 0) {
		dm_Reset()
		dm_OpenMenu("itemmenu")
		dm_setStatus("Traveling", "Glitter: " PlanterName%PlanterIndex% " (" PlanterField%PlanterIndex% ")")
		dm_gotoPlanter(PlanterField%PlanterIndex%, 0)
	}

	glitterPos := dm_InventorySearch("glitter")

	if (glitterPos = 0) ; glitter not in inventory
	{
		dm_setStatus("Missing", "Glitter")
		return 0
	}
	else
	{
		GetRobloxClientPos()
		MouseMove windowX+glitterPos[1], windowY+glitterPos[2]
	}

	KeyWait "F14", "T120 L" ; wait for gotoPlanter finish
	dm_endWalk()

	hwnd := GetRobloxHWND()
	offsetY := GetYOffset(hwnd)
	Loop 10
	{
		GetRobloxClientPos(hwnd)
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|" windowWidth//2 "|" Max(480, windowHeight-offsetY-150))

		if (A_Index = 1)
		{
			; wait for red vignette effect to disappear
			Loop 40
			{
				if (Gdip_ImageSearch(pBMScreen, bitmaps["item"], , , , 6, , 2) = 1)
					break
				else
				{
					if (A_Index = 40)
					{
						Gdip_DisposeImage(pBMScreen)
						dm_setStatus("Missing", "Glitter")
						return 0
					}
					else
					{
						Sleep 50
						Gdip_DisposeImage(pBMScreen)
						pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" Max(480, windowHeight-offsetY-150))
					}
				}
			}
		}

		if ((Gdip_ImageSearch(pBMScreen, bitmaps["glitter"], &glitterPos, , , 306, , 10, , 5) != 1)) {
			Gdip_DisposeImage(pBMScreen)
			break
		}
		Gdip_DisposeImage(pBMScreen)

		dm_Drag(windowX+30, windowY+SubStr(glitterPos, InStr(glitterPos, ",")+1)+190, windowX+windowWidth//2, windowY+windowHeight//2, 5)
		Sleep 200
	}

	dm_setStatus("Boosted", "Glitter: " PlanterName%PlanterIndex%)
	LastGlitter:=nowUnix()
	IniWrite LastGlitter, "settings\dm_config.ini", "Boost", "LastGlitter"
	PlanterGlitter%PlanterIndex% := LastGlitter
	PlanterHarvestTime%PlanterIndex% := nowUnix() + Integer((PlanterHarvestTime%PlanterIndex% - nowUnix()) * 0.75)
	IniWrite PlanterGlitter%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterGlitter" PlanterIndex
	IniWrite PlanterHarvestTime%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" PlanterIndex
}

mp_HarvestPlanter(PlanterIndex) {
	Global
	Local CycleIndex, MPlanterName, MFieldName, findPlanter, planterPos, pBMScreen, hwnd

	dm_updateAction("Planters")

	MPlanterName := PlanterName%PlanterIndex%
	MFieldName := PlanterField%PlanterIndex%

	dm_setShiftLock(0)
	dm_Reset(dm_Reset(1, ((MFieldName = "Rose") || (MFieldName = "Pine Tree") || (MFieldName = "Pumpkin") || (MFieldName = "Cactus") || (MFieldName = "Spider")) ? min(20000, (60-HiveBees)*1000) : 0))

	dm_setStatus("Traveling", MPlanterName . " (" . MFieldName . ")")
	dm_gotoPlanter(MFieldName)
	if ((!MPuffModeA) || (!MPuffMode%PlanterIndex%) || (PlanterHarvestNow%PlanterIndex%))
		dm_setStatus("Collecting", (MPlanterName . " (" . MFieldName . ")"))
	else
		dm_setStatus("Checking", (MPlanterName . " (" . MFieldName . ")"))
	while ((A_Index <= 5) && !(findPlanter := (dm_imgSearch("e_button.png",10)[1] = 0)))
		Sleep 200
	if (findPlanter = 0) {
		dm_setStatus("Searching", (MPlanterName . " (" . MFieldName . ")"))
		findPlanter := dm_searchForE()
	}
	if (findPlanter = 0) {
		;check for phantom planter
		dm_setStatus("Checking", "Phantom Planter: " . MPlanterName)

		planterPos := dm_InventorySearch(MPlanterName, "up", 4) ;~ new function

		if (planterPos != 0) { ; found planter in inventory planter is a phantom
			dm_setStatus("Found", MPlanterName . ". Clearing Data.")

			;reset disable auto harvest values if phantom planter
			PlanterHarvestNow%PlanterIndex% := 0
			IniWrite PlanterHarvestNow%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestNow" PlanterIndex
			MPlanterSmoking%PlanterIndex% := 0
			IniWrite MPlanterSmoking%PlanterIndex%, "settings\dm_config.ini", "Planters", "MPlanterSmoking" PlanterIndex

			;reset values
			CycleIndex := PlanterManualCycle%PlanterIndex%
			if ((MPlanterName = (StrReplace(MSlot%PlanterIndex%Cycle%CycleIndex%Planter, " ") (MSlot%PlanterIndex%Cycle%CycleIndex%Planter = "Planter Of Plenty" ? "" : "Planter"))) && (MFieldName = MSlot%PlanterIndex%Cycle%CycleIndex%Field)) {
				PlanterManualCycle%PlanterIndex% := Mod(PlanterManualCycle%PlanterIndex%, MSlot%PlanterIndex%MaxCycle) + 1
				mp_UpdateCycles()
			}

			PlanterName%PlanterIndex% := "None"
			PlanterField%PlanterIndex% := "None"
			PlanterNectar%PlanterIndex% := "None"
			PlanterGlitterC%PlanterIndex% := 0
			PlanterGlitter%PlanterIndex% := 0
			PlanterHarvestFull%PlanterIndex% := ""
			PlanterHarvestTime%PlanterIndex% := 2147483647

			IniWrite PlanterName%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterName" PlanterIndex
			IniWrite PlanterField%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterField" PlanterIndex
			IniWrite PlanterNectar%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterNectar" PlanterIndex
			IniWrite PlanterGlitter%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterGlitter" PlanterIndex
			IniWrite PlanterGlitterC%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterGlitterC" PlanterIndex
			IniWrite PlanterHarvestFull%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestFull" PlanterIndex
			IniWrite PlanterHarvestTime%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" PlanterIndex
		}

		return 1
	}
	else if ((MPuffModeA = 1) && (MPuffMode%PlanterIndex% = 1) && (PlanterHarvestNow%PlanterIndex% != 1)) {
		; screenshot and set to hold instead of harvest, if auto harvest is disabled for the slot, and the user hasn't selected to release it by remote control
		Sleep 200 ; wait for game to update frame
		dm_PlanterTimeUpdate(MFieldName)
		sleep 1000
		If (nowUnix() >= PlanterHarvestTime%PlanterIndex%) {
			dm_setStatus("Holding", (MPlanterName . " (" . MFieldName . ")"))
			Sleep 2000
			MPlanterHold%PlanterIndex% := 1
			IniWrite MPlanterHold%PlanterIndex%, "settings\dm_config.ini", "Planters", "MPlanterHold" PlanterIndex
		}
		return 1
	}
	else {
		dm_SendInput "{" SC_E " down}"
		Sleep 100
		dm_SendInput "{" SC_E " up}"

		hwnd := GetRobloxHWND()
		offsetY := GetYOffset(hwnd)
		Loop 50
		{
			GetRobloxClientPos(hwnd)
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-200 "|" windowY+offsetY+36 "|200|120")
			if (Gdip_ImageSearch(pBMScreen, bitmaps["e_button"], , , , , , 2, , 6) = 0) {
				Gdip_DisposeImage(pBMScreen)
				break
			}
			Gdip_DisposeImage(pBMScreen)

			Sleep 100

			if (A_Index = 50)
				return 0
		}

		Sleep 50 ; wait for game to update frame
		GetRobloxClientPos(hwnd)
		if ((PlanterHarvestFull%PlanterIndex% == "Full") && !PlanterHarvestNow%PlanterIndex%) {
			loop 3 {
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["no"], &pos, , , , , 2, , 3) = 1) {
					MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1), windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
					Sleep 150
					Click
					sleep 100
					MouseMove windowX+350, windowY+offsetY+100
					If PlanterHarvestNow%PlanterIndex%
						IniWrite 0, "settings\dm_config.ini", "Planters", "PlanterHarvestNow" PlanterIndex
					Gdip_DisposeImage(pBMScreen)
					dm_PlanterTimeUpdate(MFieldName)
					return 2
				}
				Gdip_DisposeImage(pBMScreen)
				Sleep 50 ; delay in case of lag
			}
		}
		else {
			loop 3 {
				pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2-250 "|" windowY+windowHeight//2-52 "|500|150")
				if (Gdip_ImageSearch(pBMScreen, bitmaps["yes"], &pos, , , , , 2, , 2) = 1) {
					MouseMove windowX+windowWidth//2-250+SubStr(pos, 1, InStr(pos, ",")-1), windowY+windowHeight//2-52+SubStr(pos, InStr(pos, ",")+1)
					Sleep 150
					Click
					sleep 100
					Gdip_DisposeImage(pBMScreen)
					MouseMove windowX+350, windowY+offsetY+100
					break
				}
				Gdip_DisposeImage(pBMScreen)
				Sleep 50 ; delay in case of lag
			}
		}

		PlanterHarvestNow%PlanterIndex% := 0
		IniWrite PlanterHarvestNow%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestNow" PlanterIndex
		MPlanterSmoking%PlanterIndex% := 0
		IniWrite MPlanterSmoking%PlanterIndex%, "settings\dm_config.ini", "Planters", "MPlanterSmoking" PlanterIndex

		;reset values
		CycleIndex := PlanterManualCycle%PlanterIndex%
		if ((MPlanterName = (StrReplace(MSlot%PlanterIndex%Cycle%CycleIndex%Planter, " ") (MSlot%PlanterIndex%Cycle%CycleIndex%Planter = "Planter Of Plenty" ? "" : "Planter"))) && (MFieldName = MSlot%PlanterIndex%Cycle%CycleIndex%Field)) {
			PlanterManualCycle%PlanterIndex% := Mod(PlanterManualCycle%PlanterIndex%, MSlot%PlanterIndex%MaxCycle) + 1
			mp_UpdateCycles()
		}

		PlanterName%PlanterIndex% := "None"
		PlanterField%PlanterIndex% := "None"
		PlanterNectar%PlanterIndex% := "None"
		PlanterGlitterC%PlanterIndex% := 0
		PlanterGlitter%PlanterIndex% := 0
		PlanterHarvestFull%PlanterIndex% := ""
		PlanterHarvestTime%PlanterIndex% := 2147483647

		IniWrite PlanterName%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterName" PlanterIndex
		IniWrite PlanterField%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterField" PlanterIndex
		IniWrite PlanterNectar%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterNectar" PlanterIndex
		IniWrite PlanterGlitter%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterGlitter" PlanterIndex
		IniWrite PlanterGlitterC%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterGlitterC" PlanterIndex
		IniWrite PlanterHarvestFull%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestFull" PlanterIndex
		IniWrite PlanterHarvestTime%PlanterIndex%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" PlanterIndex

		TotalPlantersCollected:=TotalPlantersCollected+1
		SessionPlantersCollected:=SessionPlantersCollected+1
		PostSubmacroMessage("StatMonitor", 0x5555, 4, 1)
		IniWrite TotalPlantersCollected, "settings\dm_config.ini", "Status", "TotalPlantersCollected"
		IniWrite SessionPlantersCollected, "settings\dm_config.ini", "Status", "SessionPlantersCollected"
		;gather loot
		if (MGatherPlanterLoot = 1)
			{
				dm_setStatus("Looting", MPlanterName . " Loot")
				Sleep 1000
				dm_Move(1500*round(18/MoveSpeedNum, 2), BackKey, RightKey)
				dm_loot(9, 5, "left")
			}
		if ((MConvertFullBagHarvest = 1) && (BackpackPercent >= 95))
		{
			; loot path end location for some fields prevents successful return to hive
			If (MGatherPlanterLoot = 1) {
				If (MFieldName = "Cactus") || (MFieldName = "Sunflower") {
					sleep 200
					dm_Move(1500*round(18/MoveSpeedNum, 6), RightKey)
					sleep 200
				}
			}
			;dm_setStatus("Holding", "Inside if MConvertFullBagHarvest=1 && BackpackPercent>=95 " (MPlanterName . " (" . MFieldName . ")")) ; //testing
			blocked := !dm_walkFrom(MFieldName)
			DisconnectCheck()
			if !blocked
				dm_findHiveSlot()
		}
		return 1
	}
}

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;; Auto: keep every nectar active
; A nectar lasts 24 hours at most and always runs down, a planter gives about its growing time back. So the next planter goes to the
; nectar that runs out first, one planter per nectar, and is harvested before it does.
dm_NectarHours(nectar) => ba_GetNectarPercent(nectar)*0.24
dm_NectarHarvestAfter(planter, hoursLeft, timeToCap) => Max(0.5, Min(planter[4], timeToCap, Max(2, hoursLeft-0.25)))
; the nectars without a planter, the one that runs out first in front. Equal ones (all that are inactive) stay in the order of priority
dm_NectarOrder()
{
	global
	local order := [], nectar, field, hours, i, allowed
	Loop 5
	{
		nectar := n%A_Index%priority
		if (nectar = "None" || nectar = PlanterNectar1 || nectar = PlanterNectar2 || nectar = PlanterNectar3)
			continue
		allowed := 0
		for field in %nectar%Fields
			if (%StrReplace(field, " ")%FieldCheck && !dm_Aside(field))
				allowed := 1
		if !allowed
			continue
		hours := dm_NectarHours(nectar), i := 1
		while (i <= order.Length && order[i].hours <= hours)
			i++
		order.InsertAt(i, {name: nectar, hours: hours})
	}
	return order
}
; is there an allowed planter that isn't placed?
dm_PlanterFree()
{
	global
	local name
	for name in planternames
		if (%name%Check && name != PlanterName1 && name != PlanterName2 && name != PlanterName3 && !dm_Aside(name))
			return 1
	return 0
}
; an inactive nectar that waits for a planter gets the one whose nectar lasts longest: that one is harvested now, after an hour at least
dm_NectarRelease()
{
	global
	local order, hours, best := 0, bestHours := 3, placed := 0
	Loop 3
		placed += (PlanterName%A_Index% != "None")
	if (placed < MaxAllowedPlanters && dm_PlanterFree())
		return
	order := dm_NectarOrder()
	if (!order.Length || order[1].hours > 0)
		return
	Loop 3
		if (PlanterName%A_Index% != "None" && (hours := dm_NectarHours(PlanterNectar%A_Index%)) >= bestHours
			&& nowUnix() - IniRead("settings\dm_config.ini", "Planters", "PlanterPlaced" A_Index, 0) > 3600)
			best := A_Index, bestHours := hours
	if (best && PlanterHarvestTime%best% > nowUnix())
	{
		dm_setStatus("Nectar", order[1].name " is inactive, so " PlanterName%best% " (" PlanterField%best% ") is harvested early")
		PlanterHarvestTime%best% := nowUnix()-1
		IniWrite PlanterHarvestTime%best%, "settings\dm_config.ini", "Planters", "PlanterHarvestTime" best
	}
}
; Which nectars get the free planters, and which planter goes to which field? What a planter gives per hour is its nectar bonus times its
; growing speed in that field, so harvesting early costs nothing, but the wrong field does. All combinations are compared: much nectar
; counts, and more so for a nectar that runs out soon. Of equal fields the one that wasn't used last is taken, so fields can recover.
; Returns the chosen ones, the nectar that runs out first in front
dm_NectarPick(slots, skip)
{
	global
	local waiting := [], free := [], name, item, field, row, rate, ways, key, best := {score: -1, list: []}
	for name in planternames
		if (%name%Check && name != PlanterName1 && name != PlanterName2 && name != PlanterName3 && !dm_Aside(name) && !InStr(LostPlanters, name))
			free.Push(name)
	for item in dm_NectarOrder()
	{
		if skip.Has(item.name)
			continue
		ways := Map()
		for field in %item.name%Fields
		{
			key := StrReplace(field, " ")
			if (!%key%FieldCheck || dm_Aside(field) || field = PlanterField1 || field = PlanterField2 || field = PlanterField3)
				continue
			for row in %key%Planters
			{
				; Paper and Ticket Planters are used up when harvested, so they only come when nothing else is free
				rate := ((row[1] ~= "^(Paper|Ticket)Planter$") ? 0.1 : row[2] * row[3]) + ((field != Last%item.name%Field) ? 0.01 : 0)
				if (!ways.Has(row[1]) || rate > ways[row[1]].rate)
					ways[row[1]] := {name: item.name, hours: item.hours, field: field, planter: row, rate: rate, score: rate * Exp(-item.hours / 5)}
			}
		}
		waiting.Push(ways)
	}
	Try_(1, slots, 0, [])
	return best.list

	Try_(i, left, score, list)
	{
		local planter, k, longer
		if (score > best.score + 0.000001)
			best := {score: score, list: list}
		if (i > waiting.Length || !left)
			return
		for k, planter in free
		{
			if (planter = "" || !waiting[i].Has(planter))
				continue
			longer := list.Clone(), longer.Push(waiting[i][planter])
			free[k] := ""
			Try_(i + 1, left - 1, score + waiting[i][planter].score, longer)
			free[k] := planter
		}
		Try_(i + 1, left, score, list)
	}
}
dm_NectarKeepAll(currentFieldNectar)
{
	global
	local item, slot, placed, field, planter, result, atField, list, skip := Map()
	Loop 8
	{
		slot := 0, placed := 0, LostPlanters := ""
		Loop 3
			if (PlanterName%A_Index% != "None")
				placed++
			else if !slot
				slot := A_Index
		if (!slot || placed >= MaxAllowedPlanters || !(list := dm_NectarPick(MaxAllowedPlanters - placed, skip)).Length)
			return
		item := list[1], field := item.field, planter := item.planter, atField := 0
		; "Gather Field Nectar Sipping": the field you gather in, when it has this nectar
		if (GatherFieldSipping && !GotoPlanterField && item.name = currentFieldNectar && !dm_Aside(CurrentField))
			field := CurrentField, planter := ba_getNextPlanter(field)
		skip[item.name] := 1 ; one try per nectar
		dm_setStatus("Nectar", item.name " runs out first (" Round(item.hours, 1) " hours left)")
		Loop 6
		{
			if (planter[1] = "none")
				break
			result := ba_placePlanter(field, planter, slot, atField)
			if (result = 1)
			{
				ba_SavePlacedPlanter(field, planter, slot, item.name)
				break
			}
			if (result = 3)
				return
			if (result = 2) ; a planter that the macro doesn't know is in this field: another field for this nectar
			{
				dm_Aside(field, 1), Last%item.name%Field := field
				skip.Delete(item.name)
				break
			}
			if (atField := (result = 0)) ; missing: the next planter in the same field
				planter := ba_getNextPlanter(field)
		}
		dm_endWalk()
	}
}
; a planter that isn't in the inventory, or a field with an unknown planter, is left out for an hour instead of walking there again and again
dm_Aside(name, set := 0)
{
	static asideTo := Map()
	if set
		asideTo[name] := nowUnix() + 3600
	return asideTo.Has(name) && asideTo[name] > nowUnix()
}
; a planter that is neither in a slot nor in the inventory may still stand where it was placed last, because a harvest didn't work. Puts it
; back in this slot, once, so that it is harvested next. Returns 1 when it did
dm_PlanterBack(name, i)
{
	global
	local part := StrSplit(IniRead("settings\dm_config.ini", "Planters", "Where" name, ""), ":"), key
	if (part.Length != 3)
		return 0
	IniWrite "", "settings\dm_config.ini", "Planters", "Where" name
	Loop 3
		if (PlanterName%A_Index% = name || PlanterField%A_Index% = part[1])
			return 0
	dm_setStatus("Checking", name " may still be in " part[1] ", going back for it")
	PlanterName%i% := name, PlanterField%i% := part[1], PlanterNectar%i% := part[2], PlanterHarvestTime%i% := nowUnix()-1, PlanterEstPercent%i% := 0
	for key in ["Name", "Field", "Nectar", "HarvestTime", "EstPercent"]
		IniWrite Planter%key%%i%, "settings\dm_config.ini", "Planters", "Planter" key i
	IniWrite part[3], "settings\dm_config.ini", "Planters", "PlanterPlaced" i
	return 1
}
; the macro was closed between placing a planter and noting it: note it now
dm_PlanterAdopt()
{
	global
	local part := StrSplit(IniRead("settings\dm_config.ini", "Planters", "PlanterPending", ""), "|"), nectar := "", name, field, i := 0
	if (part.Length != 3)
		return
	IniWrite "", "settings\dm_config.ini", "Planters", "PlanterPending"
	for name in nectarnames
		for field in %name%Fields
			if (field = part[2])
				nectar := name
	Loop 3
		if (PlanterName%A_Index% = part[1] || PlanterField%A_Index% = part[2])
			return
		else if (!i && PlanterName%A_Index% = "None")
			i := A_Index
	if (!i || !nectar)
		return
	dm_setStatus("Found", part[1] " (" part[2] "), placed before the macro was closed")
	PlanterName%i% := part[1], PlanterField%i% := part[2], PlanterNectar%i% := nectar, PlanterHarvestTime%i% := part[3] + 7200, PlanterEstPercent%i% := 8.3
	for name in ["Name", "Field", "Nectar", "HarvestTime", "EstPercent"]
		IniWrite Planter%name%%i%, "settings\dm_config.ini", "Planters", "Planter" name i
	IniWrite part[3], "settings\dm_config.ini", "Planters", "PlanterPlaced" i
}
