/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_Bugrun(){
	global youDied, MoveMethod, MoveSpeedNum, currentWalk, objective, HiveBees, MonsterRespawnTime, DisableToolUse
		, QuestLadybugs, QuestRhinoBeetles, QuestSpider, QuestMantis, QuestScorpions, QuestWerewolf
		, BuckoRhinoBeetles, BuckoMantis, RileyLadybugs, RileyScorpions, RileyAll
		, GatherFieldBoostedStart, LastGlitter
		, MondoBuffCheck, PMondoGuid, LastGuid, MondoAction, LastMondoBuff
		, BugrunSpiderCheck, BugrunSpiderLoot, LastBugrunSpider
		, BugrunLadybugsCheck, BugrunLadybugsLoot, LastBugrunLadybugs
		, BugrunRhinoBeetlesCheck, BugrunRhinoBeetlesLoot, LastBugrunRhinoBeetles
		, BugrunMantisCheck, BugrunMantisLoot, LastBugrunMantis
		, BugrunWerewolfCheck, BugrunWerewolfLoot, LastBugrunWerewolf
		, BugrunScorpionsCheck, BugrunScorpionsLoot, LastBugrunScorpions
		, intialHealthCheck
		, StumpSnailCheck, LastStumpSnail
		, CommandoCheck, LastCommando
		, TunnelBearCheck, TunnelBearBabyCheck
		, KingBeetleCheck, KingBeetleBabyCheck
		, LastTunnelBear, LastKingBeetle
		, InputSnailHealth, SnailTime
		, InputChickHealth, ChickTime
		, SprinklerType
		, TotalBossKills, SessionBossKills, TotalBugKills, SessionBugKills
		, KingBeetleAmuletMode, ShellAmuletMode

	;interrupts
	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt() || dm_BeesmasInterrupt() || dm_MemoryMatchInterrupt())
		return

	dm_setShiftLock(0)
	bypass:=0
	MoveSpeedFactor := round(18/MoveSpeedNum, 2)
	if(((BugrunSpiderCheck || QuestSpider || RileyAll) && (nowUnix()-LastBugrunSpider)>floor(1830*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) && HiveBees>=5){ ;30 minutes
		dm_updateAction("Bugrun")
		loop 1 {
			if dm_NightInterrupt()
				return
			;spider
			BugRunField:="Spider"
			success:=0
			while (not success){
				if(A_Index>=3)
					break
				wait:=min(20000, (50-HiveBees)*1000)
				dm_Reset(1, wait)
				dm_setStatus("Traveling", "Spider")
				dm_gotoField(BugRunField)
				found:=0
				Loop 20
				{
					spiderBug:=dm_HealthDetection()
					if(spiderBug.Length > 0)
					{
						found:= 1
						break
					}
					Sleep 150
				}
				full := Round(1800*(1-(MonsterRespawnTime ? MonsterRespawnTime : 0)*0.01))
				if (!found && (left := dm_MobBack("Spider", full)) && left >= full-20) ; the bees defeated it on the way in
					success := 1
				else if (!found && left) ; not back yet: no second try, and the next one when it is
				{
					LastBugrunSpider := nowUnix() + left - full
					IniWrite LastBugrunSpider, "settings\dm_config.ini", "Collect", "LastBugrunSpider"
					break 2
				}
				if (found)
				{
					dm_setStatus("Attacking", "Spider")
					;Send "{" SC_1 "}"
					dm_SendInput "{" RotUp " 4}"
					if(!DisableToolUse)
						Click "Down"
					success := dm_FightMobs(40)
					dm_SendInput "{" RotDown " 4}"
					Sleep 500
					Click "Up"
					if (!success && dm_NightInterrupt()) ; after a win the time is noted first
						return
				}
			}
			LastBugrunSpider:=nowUnix()
			IniWrite LastBugrunSpider, "settings\dm_config.ini", "Collect", "LastBugrunSpider"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
			if(BugrunSpiderLoot){
				if(!DisableToolUse)
					Click "Down"
				dm_setStatus("Looting", "Spider")
				movement :=
				(
				dm_Walk(3, RightKey) "
				loop 3 {
					" dm_Walk(9, FwdKey) "
					" dm_Walk(1.5, LeftKey) "
					" dm_Walk(9, BackKey) "
					" dm_Walk(1.5, LeftKey) "
				}
				" dm_Walk(6, BackKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()
				Click "Up"
			}
			if dm_NightInterrupt()
				return
			;head to ladybugs?
			if((BugrunLadybugsCheck || QuestLadybugs || RileyLadybugs || RileyAll) && (nowUnix()-LastBugrunLadybugs)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))) {
				bypass:=1
				dm_setStatus("Traveling", "Ladybugs (Strawberry)")
				movement :=
				(
				((BugrunSpiderLoot=0) ? (dm_Walk(4.5, BackKey) "`r`n" dm_Walk(4.5, LeftKey)) : "") "
				" dm_Walk(30, LeftKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()
				dm_SendInput "{" RotLeft " 2}"
			} else {
				bypass:=0
			}
		}
	}
	;Ladybugs
	if((BugrunLadybugsCheck || QuestLadybugs || RileyLadybugs || RileyAll)  && (nowUnix()-LastBugrunLadybugs)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;5 minutes
		loop 1 {
			if dm_NightInterrupt()
				return
			if(HiveBees>=5) {
				;strawberry
				BugRunField:="strawberry"
				success:=0
				while (not success){
					if(A_Index>=3)
						break
					if(not bypass){
						wait:=min(5000, (50-HiveBees)*1000)
						dm_Reset(1,wait)
						dm_setStatus("Traveling", "Ladybugs (Strawberry)")
						dm_gotoField(BugRunField)
						Sleep 1000
					}
					bypass:=0
					;(+) new detection
					found:=0
					loop 20
					{
						strawBug:=dm_HealthDetection()
						if(strawBug.Length > 0)
						{
							found:= 1
							break
						}
						Sleep 150
					}
					if (!found && (dm_MobBack("Ladybug", 300) || !youDied)) ; defeated on the way in, or not back yet: no second try. The time in the back of the field is often too small to read
						success := 1
					if (found)
					{
						dm_setStatus("Attacking", "Ladybugs (Strawberry)")
						dm_SendInput "{" RotUp " 4}"
						;Send "{" SC_1 "}"
						if(!DisableToolUse)
							Click "Down"
						success := dm_FightMobs(20)
						dm_SendInput "{" RotDown " 4}"
						Sleep 500
						Click "Up"
						if dm_NightInterrupt()
							return
					}
				}
				TotalBugKills:=TotalBugKills+2
				SessionBugKills:=SessionBugKills+2
				PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
				IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
				IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
				if(BugrunLadybugsLoot){
					if(!DisableToolUse)
						Click "Down"
					dm_setStatus("Looting", "Ladybugs (Strawberry)")
					movement :=
					(
					dm_Walk(2, BackKey) "
					" dm_Walk(8, RightKey, BackKey) "
					loop 2 {
						" dm_Walk(14, FwdKey) "
						" dm_Walk(1.5, LeftKey) "
						" dm_Walk(14, BackKey) "
						" dm_Walk(1.5, LeftKey) "
					}
					" dm_Walk(14, FwdKey)
					)
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T60 L"
					dm_endWalk()
					Click "Up"
				}
				if dm_NightInterrupt()
					return
				;mushroom
				BugRunField:="mushroom"
				success:=0
				bypass:=1
				dm_setStatus("Traveling", "Ladybugs (Mushroom)")
				movement :=
				(
				dm_Walk(12, LeftKey) "
				" dm_Walk(16, BackKey) "
				" dm_Walk(16, BackKey, LeftKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()
			} else { ;HiveBees<5
				success:=0
				bypass:=0
			}
			BugRunField:="mushroom"
			while (not success){
				if(A_Index>=3)
					break
				if(not bypass){
					wait:=min(5000, (50-HiveBees)*1000)
					dm_Reset(1, wait)
					dm_setStatus("Traveling", "Ladybugs (Mushroom)")
					dm_gotoField(BugRunField)
					dm_SendInput "{" RotLeft " 2}"
				}
				bypass:=0
				found:=0
				loop 20
				{
					mushBug:=dm_HealthDetection()
					if(mushBug.Length > 0)
					{
						found:= 1
						break
					}
					Sleep 150
				}
				if(found)
				{
					dm_setStatus("Attacking", "Ladybugs (Mushroom)")
					;Send "{" SC_1 "}"
					dm_SendInput "{" RotUp " 4}"
					if(!DisableToolUse)
						Click "Down"
					success := dm_FightMobs(20)
					dm_SendInput "{" RotDown " 4}"
					Sleep 500
					Click "Up"
					if dm_NightInterrupt()
						return
				}
				if (!found && dm_MobBack("Ladybug", 300)) ; defeated on the way in, or not back yet: no second try
					break
			}
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
			if(BugrunLadybugsLoot){
				if(!DisableToolUse)
					Click "Down"
				dm_setStatus("Looting", "Ladybugs (Mushroom)")
				movement :=
				(
				dm_Walk(5, RightKey, BackKey) "
				" dm_Walk(2, RightKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T20 L"
				dm_endWalk()
				dm_loot(9, 4, "left", 1)
				Click "Up"
			}
		}
	}
	if dm_NightInterrupt()
		return
	dm_Mondo()
	;Ladybugs and/or Rhino Beetles
	if(((BugrunLadybugsCheck || QuestLadybugs || RileyLadybugs || RileyAll) && (nowUnix()-LastBugrunLadybugs)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))
		|| ((BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)  && (nowUnix()-LastBugrunRhinoBeetles)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))){ ;5 minutes
		loop 1 {
			if dm_NightInterrupt()
				return
			;clover
			success:=0
			bypass:=0
			BugRunField:="clover"
			while (not success){
				if(A_Index>=3)
					break
				if(not bypass){
					wait:=min(10000, (50-HiveBees)*1000)
					dm_Reset(1, wait)
					if((BugrunLadybugsCheck || QuestLadybugs || RileyLadybugs || RileyAll) && not (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles)){
						dm_setStatus("Traveling", "Ladybugs (Clover)")
					}
					else if(not (BugrunLadybugsCheck || QuestLadybugs || RileyLadybugs) && (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)){
						dm_setStatus("Traveling", "Rhino Beetles (Clover)")
					}
					else if((BugrunLadybugsCheck || QuestLadybugs || RileyLadybugs || RileyAll) && (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)){
						dm_setStatus("Traveling", "Ladybugs / Rhino Beetles (Clover)")
					}
					dm_gotoField(BugRunField)
				}
				bypass:=0
				found:=0
				loop 20
				{
					cloverBug:=dm_HealthDetection()
					if(cloverBug.Length > 0)
					{
						found:= 1
						break
					}
					Sleep 150
				}
				if (!found && (dm_MobBack("Ladybug|Rhino Beetle", 300) || !youDied)) ; defeated on the way in, or not back yet: no second try. The time in the back of the field is often too small to read
					success := 1
				if (found)
				{
					dm_setStatus("Attacking")
					;Send "{" SC_1 "}"
					dm_SendInput "{" RotUp " 4}"
					if(!DisableToolUse)
						Click "Down"
					success := dm_FightMobs(25, 0)
					dm_SendInput "{" RotDown " 4}"
					click "up"
					if (!success && dm_NightInterrupt()) ; after a win the time is noted first
						return
				}

			}
			;done with ladybugs
			LastBugrunLadybugs:=nowUnix()
			IniWrite LastBugrunLadybugs, "settings\dm_config.ini", "Collect", "LastBugrunLadybugs"
			TotalBugKills:=TotalBugKills+2
			SessionBugKills:=SessionBugKills+2
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
			;loot
			if(((BugrunLadybugsCheck || QuestLadybugs || RileyLadybugs || RileyAll) && BugrunLadybugsLoot) || ((BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll) && BugrunRhinoBeetlesLoot)){
				if(!DisableToolUse)
					Click "Down"
				dm_setStatus("Looting")
				movement :=
				(
				dm_Walk(4, RightKey) "
				" dm_Walk(8, FwdKey) "
				" dm_Walk(1.5, LeftKey) "
				" dm_Walk(8, BackKey) "
				" dm_Walk(1.5, LeftKey) "
				" dm_Walk(8, FwdKey) "
				" dm_Walk(1.5, LeftKey) "
				" dm_Walk(16, BackKey) "
				loop 2 {
					" dm_Walk(1.5, LeftKey) "
					" dm_Walk(8, FwdKey) "
					" dm_Walk(1.5, LeftKey) "
					" dm_Walk(8, BackKey) "
				}"
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()
				Click "Up"
			}
		}
	}
	if dm_NightInterrupt()
		Return
	;Rhino Beetles
	if((BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll) && (nowUnix()-LastBugrunRhinoBeetles)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;5 minutes
		loop 1 {
			if dm_NightInterrupt()
				return
			;blue flower
			success:=0
			if (BugRunField="clover") {
				Sleep 5000
				BugRunField:="blue flower"
				dm_setStatus("Traveling", "Rhino Beetles (Blue Flower)")
				movement :=
				(
				dm_Walk(22, BackKey) '
				send "{' RotLeft ' 2}"
				' dm_Walk(10, BackKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T30 L"
				dm_endWalk()
			}
			else {
				BugRunField:="blue flower"
				wait:=min(5000, (50-HiveBees)*1000)
				dm_Reset(1,wait)
				dm_setStatus("Traveling", "Rhino Beetles (Blue Flower)")
				dm_gotoField(BugRunField)
			}
			while (not success){
				if(A_Index>=3)
					break
				found:=0
				loop 20
				{
					blufBug:=dm_HealthDetection()
					if(blufBug.Length > 0)
					{
						found:= 1
						break
					}
					Sleep 150
				}
				if (!found && dm_MobBack("Rhino Beetle", 300)) ; defeated on the way in, or not back yet: no second try
					success := 1
				if (found)
				{
					dm_setStatus("Attacking")
					;Send "{" SC_1 "}"
					dm_SendInput "{" RotUp " 4}"
					if(!DisableToolUse)
						Click "Down"
					success := dm_FightMobs(30)
					dm_SendInput "{" RotDown " 4}"
					Sleep 500
					Click "Up"
					if dm_NightInterrupt()
						return
				}
			}
			;done with Rhino Beetles if Hive has less than 5 bees
			if(HiveBees<5){
				LastBugrunRhinoBeetles:=nowUnix()
				IniWrite LastBugrunRhinoBeetles, "settings\dm_config.ini", "Collect", "LastBugrunRhinoBeetles"
			}
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
			;loot
			if(BugrunRhinoBeetlesLoot){
				if(!DisableToolUse)
					Click "Down"
				dm_setStatus("Looting")
				movement :=
				(
				dm_Walk(2, BackKey) "
				" dm_Walk(5, RightKey, BackKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T30 L"
				dm_endWalk()
				dm_loot(8, 3, "left", 1)
				Click "Up"
			}
			if(HiveBees>=5) {
				;bamboo
				BugRunField:="bamboo"
				success:=0
				bypass:=0
				while (not success){
					if(A_Index>=3)
						break
					if(not bypass){
						wait:=min(10000, (50-HiveBees)*1000)
						dm_Reset(1, wait)
						dm_setStatus("Traveling", "Rhino Beetles (Bamboo)")
						dm_gotoField(BugRunField)
					}
					bypass:=0
					found:=0
					loop 20
					{
						bambBug:=dm_HealthDetection()
						if(bambBug.Length > 0)
						{
							found:= 1
							break
						}
						Sleep 150
					}
					if (!found && dm_MobBack("Rhino Beetle", 300)) ; defeated on the way in, or not back yet: no second try
						success := 1
					if (found)
					{
						dm_setStatus("Attacking")
						;Send "{" SC_1 "}"
						dm_SendInput "{" RotUp " 4}"
						if(!DisableToolUse)
							Click "Down"
						success := dm_FightMobs(30)
						dm_SendInput "{" RotDown " 4}"
						Sleep 500
						Click "Up"
						if dm_NightInterrupt()
							return
					}
				}
				;done with Rhino Beetles if Hive has less than 10 bees
				if(HiveBees<10){
					LastBugrunRhinoBeetles:=nowUnix()
					IniWrite LastBugrunRhinoBeetles, "settings\dm_config.ini", "Collect", "LastBugrunRhinoBeetles"
				}
				TotalBugKills:=TotalBugKills+2
				SessionBugKills:=SessionBugKills+2
				PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
				IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
				IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
				;loot
				if(BugrunRhinoBeetlesLoot){
					if(!DisableToolUse)
						Click "Down"
					dm_setStatus("Looting")
					movement :=
					(
					dm_Walk(9, BackKey) "
					" dm_Walk(1.5, RightKey) "
					loop 2 {
						" dm_Walk(18, FwdKey) "
						" dm_Walk(1.5, LeftKey) "
						" dm_Walk(18, BackKey) "
						" dm_Walk(1.5, LeftKey) "
					}
					" dm_Walk(18, FwdKey)
					)
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T60 L"
					dm_endWalk()
					Click "Up"
				}
			}
		}
	}
	if dm_NightInterrupt()
		Return
	;Rhino Beetles and/or Mantis
	if(((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && (nowUnix()-LastBugrunMantis)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))
		|| ((BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)  && (nowUnix()-LastBugrunRhinoBeetles)>floor(330*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)))){ ;5 min Rhino 20min Mantis
		if(HiveBees>=10) {
			;pineapple
			BugRunField:="pineapple"
			if((BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll) && MoveMethod="walk") {
				success:=0
				bypass:=1
				;walk from bamboo to pineapple
				if((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && not (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles)){
					dm_setStatus("Traveling", "Mantis (Pineapple)")
				}
				else if(not (BugrunMantisCheck || QuestMantis || BuckoMantis) && (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)){
					dm_setStatus("Traveling", "Rhino Beetles (Pineapple)")
				}
				else if((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)){
					dm_setStatus("Traveling", "Rhino Beetles / Mantis (Pineapple)")
				}
				if(BugrunRhinoBeetlesLoot){
					dm_Move(1000*MoveSpeedFactor, FwdKey, RightKey)
					dm_Move(8500*MoveSpeedFactor, FwdKey)
					dm_Move(2500*MoveSpeedFactor, LeftKey)
					dm_Move(5500*MoveSpeedFactor, RightKey)
				} else {
					dm_Move(8000*MoveSpeedFactor, FwdKey)
					dm_Move(4000*MoveSpeedFactor, RightKey)
				}
				PrevKeyDelay := A_KeyDelay
				SetKeyDelay 5
				Send "{" FwdKey " down}"
				DllCall("Sleep","UInt",200)
				Send "{" SC_Space " down}"
				DllCall("Sleep","UInt",100)
				Send "{" SC_Space " up}"
				DllCall("Sleep","UInt",800)
				Send "{" FwdKey " up}"
				dm_SendInput "{" RotLeft " 2}"
				SetKeyDelay PrevKeyDelay
				dm_Move(14000*MoveSpeedFactor, FwdKey)
			} else {
				success:=0
				bypass:=0
			}
			;start pineapple
			while (not success){
				if(A_Index>=3)
					break
				if(not bypass){
					wait:=min(20000, (50-HiveBees)*1000)
					dm_Reset(1, wait)
					if((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && not (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles)){
						dm_setStatus("Traveling", "Mantis (Pineapple)")
					}
					else if(not (BugrunMantisCheck || QuestMantis || BuckoMantis) && (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)){
						dm_setStatus("Traveling", "Rhino Beetles (Pineapple)")
					}
					else if((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && (BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles || RileyAll)){
						dm_setStatus("Traveling", "Rhino Beetles / Mantis (Pineapple)")
					}
					dm_gotoField(BugRunField)
				}
				bypass:=0
				found:=0
				loop 20
				{
					pineappleBug:=dm_HealthDetection()
					if(pineappleBug.Length > 0)
					{
						found:= 1
						break
					}
					Sleep 150
				}
				if (!found && dm_MobBack("Mantis|Rhino Beetle", 1200))
					success := 1
				if (found)
				{
					dm_setStatus("Attacking")
					;Send "{" SC_1 "}"
					dm_SendInput "{" RotUp " 4}"
					if(!DisableToolUse)
						Click "Down"
					;disableDayOrNight:=1
					success := dm_FightMobs(60, , 1)
					dm_SendInput "{" RotDown " 4}"
					Sleep 500
					Click "Up"
					;disableDayOrNight:=0
					if (!success && dm_NightInterrupt()) ; after a win the time is noted first
						return
				}
			}
			;done with Rhino Beetles
			LastBugrunRhinoBeetles:=nowUnix()
			IniWrite LastBugrunRhinoBeetles, "settings\dm_config.ini", "Collect", "LastBugrunRhinoBeetles"
			;done with Mantis if Hive is smaller than 15 bees
			if((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && HiveBees<15){
				LastBugrunMantis:=nowUnix()
				IniWrite LastBugrunMantis, "settings\dm_config.ini", "Collect", "LastBugrunMantis"
			}
			TotalBugKills:=TotalBugKills+2
			SessionBugKills:=SessionBugKills+2
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
			;loot
			if(((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && BugrunMantisLoot) || ((BugrunRhinoBeetlesCheck || QuestRhinoBeetles || BuckoRhinoBeetles) && BugrunRhinoBeetlesLoot || RileyAll)){
				if(!DisableToolUse)
					Click "Down"
				dm_setStatus("Looting")
				dm_Move(1000*MoveSpeedFactor, BackKey, RightKey)
				dm_loot(13.5, 5, "left")
				Click "Up"
			}
		}
	}
	if dm_NightInterrupt()
		Return
	if(HiveBees>=15) {
		dm_Mondo()
		;werewolf
		if((BugrunWerewolfCheck || QuestWerewolf || RileyAll)  && (nowUnix()-LastBugrunWerewolf)>floor(3630*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;60 minutes
			loop 1 {
				if dm_NightInterrupt()
					return
				;pumpkin
				BugRunField:="pumpkin"
				success:=0
				bypass:=0
				i:=0
				while (not success){
					if(A_Index>=3)
						break
					wait:=min(20000, (50-HiveBees)*1000)
					dm_Reset(1, wait)
					dm_setStatus("Traveling", "Werewolf (Pumpkin)")
					dm_gotoField(BugRunField)
					found:=0
					loop 20
					{
						wereBug:=dm_HealthDetection()
						if(wereBug.Length > 0)
						{
							found:= 1
							break
						}
						Sleep 150
					}
					full := Round(3600*(1-(MonsterRespawnTime ? MonsterRespawnTime : 0)*0.01))
					if (!found && (left := dm_MobBack("Werewolf", full)) && left >= full-20) ; the bees defeated it on the way in
						success := 1
					else if (!found && left) ; not back yet: no second try, and the next one when it is
					{
						LastBugrunWerewolf := nowUnix() + left - full
						IniWrite LastBugrunWerewolf, "settings\dm_config.ini", "Collect", "LastBugrunWerewolf"
						break 2
					}
					if (!found && !left) ; it comes from its cave, which can take ten seconds
						loop 40
						{
							if (dm_HealthDetection().Length > 0)
							{
								found:= 1
								break
							}
							Sleep 150
						}
					if (found)
					{
						dm_setStatus("Attacking", "Werewolf (Pumpkin)")
						;Send "{" SC_1 "}"
						dm_SendInput "{" RotUp " 4}"
						if(!DisableToolUse)
							Click "Down"
						loop 25 { ;wait to kill
							i:=A_Index
							if(mod(A_Index,4)=1){
								dm_Move(1500*MoveSpeedFactor, FwdKey)
								loop 5
								{
									wereDead:=dm_HealthDetection()
									if(wereDead.Length > 0)
									{
										Break
									}
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									dm_SendInput "{" ZoomOut "}"
									Sleep 250
								}
							} else if(mod(A_Index,4)=2){
								dm_Move(1500*MoveSpeedFactor, LeftKey)
								loop 5
								{
									wereDead:=dm_HealthDetection()
									if(wereDead.Length > 0)
									{
										Break
									}
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									dm_SendInput "{" ZoomOut "}"
									Sleep 250
								}
							} else if(mod(A_Index,4)=3){
								dm_Move(1500*MoveSpeedFactor, BackKey)
								loop 5
								{
									wereDead:=dm_HealthDetection()
									if(wereDead.Length > 0)
									{
										Break
									}
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									dm_SendInput "{" ZoomOut "}"
									Sleep 250
								}
							} else if(mod(A_Index,4)=0){
								dm_Move(1500*MoveSpeedFactor, RightKey)
								loop 5
								{
									wereDead:=dm_HealthDetection()
									if(wereDead.Length > 0)
									{
										Break
									}
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									dm_SendInput "{" ZoomOut "}"
									Sleep 250
								}
							}
							if(A_Index=25)
								success:=1
							if(youDied)
								break
						}
						dm_SendInput "{" RotDown " 4}"
						Sleep 500
						Click "Up"
						if (!success && dm_NightInterrupt()) ; after a win the time is noted first
							return
					}
				}
				LastBugrunWerewolf:=nowUnix()
				IniWrite LastBugrunWerewolf, "settings\dm_config.ini", "Collect", "LastBugrunWerewolf"
				TotalBugKills:=TotalBugKills+1
				SessionBugKills:=SessionBugKills+1
				PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
				IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
				IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
				if(BugrunWerewolfLoot){
					if(!DisableToolUse)
						Click "Down"
					dm_setStatus("Looting", "Werewolf (Pumpkin)")
					movement :=
					(
					(((Mod(i, 4) = 1) || (Mod(i, 4) = 2)) ? dm_Walk(4.5, BackKey) : dm_Walk(4.5, FwdKey)) "
					" (((Mod(i, 4) = 0) || (Mod(i, 4) = 1)) ? dm_Walk(4.5, LeftKey) : dm_Walk(4.5, RightKey)) "
					" dm_Walk(4, BackKey) "
					" dm_Walk(6, BackKey, LeftKey) "
					loop 4 {
						" dm_Walk(14, FwdKey) "
						" dm_Walk(1.5, RightKey) "
						" dm_Walk(14, BackKey) "
						" dm_Walk(1.5, RightKey) "
					}
					" dm_Walk(14, FwdKey)
					)
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T60 L"
					dm_endWalk()
					Click "Up"
				}
			}
		}
		if dm_NightInterrupt()
			Return
		;mantis
		if((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && (nowUnix()-LastBugrunMantis)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;20 minutes
			loop 1 {
				if dm_NightInterrupt()
					return
				;pine tree
				BugRunField:="pine tree"
				;walk to pine tree from pumpkin if just killed werewolf
				if((BugrunWerewolfCheck || QuestWerewolf || RileyAll) && (nowUnix()-LastBugrunWerewolf)>floor(3630*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){
					success:=0
					bypass:=1
					dm_setStatus("Traveling", "Mantis (Pine Tree)")
					dm_Move(1500*MoveSpeedFactor, FwdKey, LeftKey)
					dm_Move(6000*MoveSpeedFactor, LeftKey)
				} else {
					success:=0
					bypass:=0
				}
				while (not success){
					if(A_Index>=3)
						break
					if(not bypass){
						wait:=min(20000, (60-HiveBees)*1000)
						dm_Reset(1, wait)
						dm_setStatus("Traveling", "Mantis (Pine Tree)")
						dm_gotoField(BugRunField)
					}
					bypass:=0
					found:=0
					loop 20
					{
						pineBug:=dm_HealthDetection()
						if(pineBug.Length > 0)
						{
							found:= 1
							break
						}
						Sleep 200
					}
					full := Round(1200*(1-(MonsterRespawnTime ? MonsterRespawnTime : 0)*0.01))
					if (!found && (left := dm_MobBack("Mantis", full)) && left >= full-20) ; the bees defeated it on the way in
						success := 1
					else if (!found && left) ; not back yet: no second try, and the next one when it is
					{
						LastBugrunMantis := nowUnix() + left - full
						IniWrite LastBugrunMantis, "settings\dm_config.ini", "Collect", "LastBugrunMantis"
						break 2
					}
					if (found)
					{
						dm_setStatus("Attacking")
						;Send "{" SC_1 "}"
						dm_SendInput "{" RotUp " 4}"
						if(!DisableToolUse)
							Click "Down"
						success := dm_FightMobs(60, , 2) ; the field lies to the right of the place where the path ends
						dm_SendInput "{" RotDown " 4}"
						Sleep 500
						Click "Up"
						if (!success && dm_NightInterrupt()) ; after a win the time is noted first
							return
					}
				}
				;done with Mantis
				LastBugrunMantis:=nowUnix()
				IniWrite LastBugrunMantis, "settings\dm_config.ini", "Collect", "LastBugrunMantis"
				TotalBugKills:=TotalBugKills+2
				SessionBugKills:=SessionBugKills+2
				PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
				IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
				IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
				;loot
				if(BugrunMantisLoot){
					if(!DisableToolUse)
						Click "Down"
					dm_setStatus("Looting")
					movement :=
					(
					dm_Walk(10, BackKey) "
					" dm_Walk(1.5, LeftKey) "
					loop 3 {
						" dm_Walk(10, FwdKey) "
						" dm_Walk(1.5, LeftKey) "
						" dm_Walk(10, BackKey) "
						" dm_Walk(1.5, LeftKey) "
					}
					" dm_Walk(20, FwdKey) "
					" dm_Walk(1.5, RightKey) "
					" dm_Walk(10, BackKey) "
					loop 3 {
						" dm_Walk(1.5, RightKey) "
						" dm_Walk(10, FwdKey) "
						" dm_Walk(1.5, RightKey) "
						" dm_Walk(10, BackKey) "
					}"
					)
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T90 L"
					dm_endWalk()
					Click "Up"
				}
			}
		}
		if dm_NightInterrupt()
			return
		;scorpions
		if((BugrunScorpionsCheck || QuestScorpions || RileyScorpions || RileyAll)  && (nowUnix()-LastBugrunScorpions)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;20 minutes
			loop 1 {
				if dm_NightInterrupt()
					return
				;rose
				BugRunField:="rose"
				;walk to rose from pine tree if just killed mantis
				if((BugrunMantisCheck || QuestMantis || BuckoMantis || RileyAll) && (nowUnix()-LastBugrunMantis)>floor(1230*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01)) && MoveMethod="walk"){
					success:=0
					bypass:=1
					dm_setStatus("Traveling", "Scorpions (Rose)")
					loop 4 {
						Send "{" RotLeft "}"
					}
					dm_Move(4000*MoveSpeedFactor, RightKey)
					dm_Move(2000*MoveSpeedFactor, LeftKey)
					dm_Move(17500*MoveSpeedFactor, FwdKey)
					loop 2 {
						Send "{" RotRight "}"
					}
				} else {
					success:=0
					bypass:=0
				}
				i:=0
				while (not success){
					if(A_Index>=3)
						break
					if(not bypass){
						wait:=min(20000, (60-HiveBees)*1000)
						dm_Reset(1, wait)
						dm_setStatus("Traveling", "Scorpions (Rose)")
						dm_gotoField(BugRunField)
						dm_Move(1000*MoveSpeedFactor, BackKey)
						dm_Move(1500*MoveSpeedFactor, RightKey)
					}
					bypass:=0
					found:=0
					loop 20
					{
						roseBug:=dm_HealthDetection()
						if(roseBug.Length > 0)
						{
							found:= 1
							break
						}
						Sleep 150
					}
					full := Round(1200*(1-(MonsterRespawnTime ? MonsterRespawnTime : 0)*0.01))
					if (!found && (left := dm_MobBack("Scorpion", full)) && left >= full-20) ; the bees defeated it on the way in
						success := 1
					else if (!found && left) ; not back yet: no second try, and the next one when it is
					{
						LastBugrunScorpions := nowUnix() + left - full
						IniWrite LastBugrunScorpions, "settings\dm_config.ini", "Collect", "LastBugrunScorpions"
						break 2
					}
					if (found)
					{
						dm_setStatus("Attacking")
						dm_SendInput "{" RotUp " 4}"
						dm_SendInput "{" RotLeft " 4}"
						;Send "{" SC_1 "}"
						if(!DisableToolUse)
							Click "Down"
						loop 17 { ;wait to kill
							i:=A_Index
							if(mod(A_Index,4)=1){
								dm_Move(1500*MoveSpeedFactor, BackKey)
								loop 5
								{
									roseDead:=dm_HealthDetection()
									if(roseDead.Length > 0)
									{
										Break
									}
									dm_SendInput "{" ZoomOut "}"
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									Sleep 250
								}
							} else if(mod(A_Index,4)=2){
								dm_Move(1500*MoveSpeedFactor, RightKey)
								loop 5
								{
									roseDead:=dm_HealthDetection()
									if(roseDead.Length > 0)
									{
										Break
									}
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									Sleep 250
								}
							} else if(mod(A_Index,4)=3){
								dm_Move(1500*MoveSpeedFactor, FwdKey)
								loop 5
								{
									roseDead:=dm_HealthDetection()
									if(roseDead.Length > 0)
									{
										Break
									}
									dm_SendInput "{" ZoomOut "}"
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									Sleep 250
								}
							} else if(mod(A_Index,4)=0){
								dm_Move(1500*MoveSpeedFactor, LeftKey)
								loop 5
								{
									roseDead:=dm_HealthDetection()
									if(roseDead.Length > 0)
									{
										Break
									}
									dm_SendInput "{" ZoomOut "}"
									if (A_Index=5)
									{
										Success:=1
										Break 2
									}
									Sleep 250
								}
							}
							if(A_Index=17)
								success:=1
							if(youDied)
								break
						}
						dm_SendInput "{" RotDown " 4}"
						Sleep 500
						Click "Up"
						if (!success && dm_NightInterrupt()) ; after a win the time is noted first
							return
					}
				}
				;done with Scorpions
				LastBugrunScorpions:=nowUnix()
				IniWrite LastBugrunScorpions, "settings\dm_config.ini", "Collect", "LastBugrunScorpions"
				TotalBugKills:=TotalBugKills+2
				SessionBugKills:=SessionBugKills+2
				PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
				IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
				IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
				;loot
				if(BugrunScorpionsLoot){
					if(!DisableToolUse)
						Click "Down"
					dm_setStatus("Looting")
					movement :=
					(
					(((Mod(i, 4) = 1) || (Mod(i, 4) = 2)) ? dm_Walk(4.5, FwdKey) : dm_Walk(4.5, BackKey)) "
					" (((Mod(i, 4) = 0) || (Mod(i, 4) = 1)) ? dm_Walk(4.5, RightKey) : dm_Walk(4.5, LeftKey)) "
					" dm_Walk(2, FwdKey) "
					" dm_Walk(10, FwdKey, LeftKey) "
					loop 4 {
						" dm_Walk(16, BackKey) "
						" dm_Walk(1.5, RightKey) "
						" dm_Walk(16, FwdKey) "
						" dm_Walk(1.5, RightKey) "
					}
					" dm_Walk(16, BackKey) "
					" dm_Walk(6, FwdKey, LeftKey)
					)
					dm_createWalk(movement)
					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T90 L"
					dm_endWalk()
					Click "Up"
				} else {
					sleep 4000
				}
			}
		}
		if dm_NightInterrupt()
			return
		;tunnel bear
		if((TunnelBearCheck)  && (nowUnix()-LastTunnelBear)>floor(172800*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;48 hours
			loop 2 {
				wait:=min(20000, (50-HiveBees)*1000)
				dm_Reset(1, wait)
				dm_setStatus("Traveling", "Tunnel Bear")
				dm_WaitForBees()
				dm_gotoRamp()
				if (MoveMethod = "walk") {
					dm_gotoramp()
	
					movement := 
					(
					dm_Walk(67.5, BackKey, LeftKey) "
					send '{" RotRight " 4}'
					" dm_Walk(23.5, FwdKey) "
					" dm_Walk(31.5, FwdKey, RightKey) "
					" dm_Walk(10, RightKey) "
					send '{" RotRight " 2}' 
					" dm_Walk(28, FwdKey) "
					" dm_Walk(13, LeftKey) "
					" dm_Walk(25, RightKey) "
					send '{" SC_Space " down}{" FwdKey " down}'
					Walk(12)
					send '{" SC_Space " up}{" FwdKey " up}{" RotLeft " 2}'
					" dm_Walk(35, FwdKey) "
					" dm_Walk(25, RightKey) "
					" dm_Walk(12, FwdKey) "
					" dm_Walk(3.5, RightKey) "
					send '{" RotRight " 4}'
					" dm_Walk(37, Fwdkey) "
					" dm_Walk(10, FwdKey, LeftKey) "
					" dm_Walk(5, Backkey) "
					" dm_Walk(15, RightKey) "
					" dm_Walk(10, BackKey) "
					Sleep(3000) 
					send '{" RotRight " 4}{" RotUp " 3}' "
					)
				} else {
					dm_gotoramp()
					dm_gotocannon()
	
					movement := 
					(
					" send '{" SC_E " down}'
					sleep 100
					send '{" SC_E " up}'
					HyperSleep(1000)
					send '{" LeftKey " down}'
					HyperSleep(100)
					send '{" SC_space " 2}'
					HyperSleep(900)
					send '{" LeftKey " up}'
					HyperSleep(6000)
					" dm_Walk(10, FwdKey, LeftKey) "
					" dm_Walk(5, Backkey) "
					" dm_Walk(15, RightKey) "
					" dm_Walk(10, BackKey) "
					Sleep(3000) 
					send '{" RotRight " 4}{" RotUp " 3}' "
					)
				}
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T90 L"
				dm_endWalk()
				;confirm tunnel
				GetRobloxClientPos()
				pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight//2)
				for , value in bitmaps["tunnelbearconfirm"] {
					if (Gdip_ImageSearch(pBM, value, , , , , , 15) = 1)
						break
					if A_Index = bitmaps["tunnelbearconfirm"].Count {
						Gdip_DisposeImage(pBM)
						continue 2 ;retry
					}
				}
				Gdip_DisposeImage(pBM)
				Send "{" RotLeft " 2}{" RotDown " 3}"
				;wait for baby love
				DllCall("Sleep","UInt",2000)
				if (TunnelBearBabyCheck){
					dm_setStatus("Waiting", "BabyLove Buff")
					DllCall("Sleep","UInt",1500)
					loop 30{
						if (dm_imgSearch("blove.png",25,"buff")[1] = 0){
							break
						}
						DllCall("Sleep","UInt",1000)
					}
				}
				;search for tunnel bear
				dm_setStatus("Searching", "Tunnel Bear")
				dm_Move(6000*MoveSpeedFactor, BackKey)
				dm_Move(550*MoveSpeedFactor, LeftKey)
				found:=0
				;(+) new detection here
				loop 20
				{
					tBear:= dm_HealthDetection()
					if(tBear.Length > 0)
					{
						found:=1
						break
					}
					DllCall("Sleep","UInt",250)
				}
				;attack tunnel bear
				TBdead:=0
				if(found) {
					dm_SendInput "{" RotUp " 3}"
					dm_setStatus("Attacking", "Tunnel Bear")
					loop 120 {
						loop 15 {
							if (dm_imgSearch("tunnelbear.png",5,"high")[1] = 0)
								dm_Move(200*MoveSpeedFactor, BackKey)
							else
								break
						}
						if(dm_imgSearch("tunnelbeardead.png",25,"lowright")[1] = 0){
							TBdead:=1
							dm_SendInput "{" RotDown " 3}"
							break
						}
						if(youDied)
							break
						Sleep 1000
					}
				} else { ;No TunnelBear here...try again in 2 hours
					LastTunnelBear:=nowUnix()-floor(172800*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))+7200
					IniWrite LastTunnelBear, "settings\dm_config.ini", "Collect", "LastTunnelBear"
					if !youDied ; the tunnel was confirmed, so it really isn't there: no second walk
						break
				}
				;loot
				if(TBdead) {
					TotalBossKills:=TotalBossKills+1
					SessionBossKills:=SessionBossKills+1
					PostSubmacroMessage("StatMonitor", 0x5555, 1, 1)
					IniWrite TotalBossKills, "settings\dm_config.ini", "Status", "TotalBossKills"
					IniWrite SessionBossKills, "settings\dm_config.ini", "Status", "SessionBossKills"
					dm_setStatus("Looting")
					dm_Move(12000*MoveSpeedFactor, FwdKey)
					dm_Move(18000*MoveSpeedFactor, BackKey)
					LastTunnelBear:=nowUnix()
					IniWrite LastTunnelBear, "settings\dm_config.ini", "Collect", "LastTunnelBear"
					break
				}
			}
		}
		if dm_NightInterrupt()
			return
		;king beetle
		if((KingBeetleCheck) && (nowUnix()-LastKingBeetle)>floor(86400*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;24 hours
			loop 2 {
				wait:=min(20000, (50-HiveBees)*1000)
				dm_Reset(1, wait)
				dm_setStatus("Traveling", "King Beetle")
				dm_gotoField("Blue Flower")
				dm_Move(5000*MoveSpeedFactor, RightKey, FwdKey)
				dm_Move(4000*MoveSpeedFactor, FwdKey)
				Send "{" RotRight " 2}"
				;wait for baby love
				DllCall("Sleep","UInt",1000)
				if (KingBeetleBabyCheck){
					dm_setStatus("Waiting", "BabyLove Buff")
					dm_Move(2000*MoveSpeedFactor, BackKey)
					DllCall("Sleep","UInt",1500)
					loop 30{
						if (dm_imgSearch("blove.png",25,"buff")[1] = 0){
							break
						}
						DllCall("Sleep","UInt",1000)
					}
					dm_Move(1500*MoveSpeedFactor, FwdKey)
					dm_Move(1500*MoveSpeedFactor, LeftKey)
				}
				lairConfirmed:=0
				;Go inside
				movement :=
				(
				dm_Walk(5, RightKey) '
				Send "{' SC_Space ' down}"
				Sleep 200
				Send "{' SC_Space ' up}"
				' dm_Walk(3, RightKey) '
				' dm_Walk(5, RightKey, FwdKey)
				)
				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T30 L"
				dm_endWalk()
				loop 2 {
					Send "{" RotLeft "}"
				}
				loop 5 {
					if (dm_imgSearch("kingfloor.png",10,"low")[1] = 0){
						lairConfirmed:=1
						break
					}
					sleep 200
				}
				if(!lairConfirmed)
					continue
				;search for king beetle
				dm_setStatus("Searching", "King Beetle")
				found:=0
				;(+) new detection here
				;(+) Update health detection
				loop 20
				{
					kBeetle:= dm_HealthDetection(1)
					if(kBeetle.Length > 0)
					{
						found:=1
						break
					}
					Sleep 250
				}
				if(!found) { ;No King Beetle here...try again in 2 hours
					if(A_Index=2){
						LastKingBeetle:=nowUnix()-floor(79200*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))+7200
						IniWrite LastKingBeetle, "settings\dm_config.ini", "Collect", "LastKingBeetle"
					}
					continue
				}
				dm_setStatus("Attacking", "King Beetle")
				kingdead:=0
				Sleep 2000
				loop 1 {
					if(dm_imgSearch("king.png",25,"lowright")[1] = 0){
						kingdead:=1
						dm_Move(1000*MoveSpeedFactor, BackKey, RightKey)
						dm_Move(2500*MoveSpeedFactor, BackKey)
						dm_Move(500*MoveSpeedFactor, RightKey)
						break
					}
					dm_Move(2000*MoveSpeedFactor, BackKey)
					Sleep 1000
					if(dm_imgSearch("king.png",25,"lowright")[1] = 0){
						kingdead:=1
						dm_Move(1000*MoveSpeedFactor, BackKey, RightKey)
						dm_Move(1000*MoveSpeedFactor, BackKey)
						dm_Move(500*MoveSpeedFactor, RightKey)
						break
					}
					dm_Move(2000*MoveSpeedFactor, RightKey)
					Sleep 100
					if(dm_imgSearch("king.png",25,"lowright")[1] = 0){
						kingdead:=1
						dm_Move(1500*MoveSpeedFactor, BackKey)
						dm_Move(1000*MoveSpeedFactor, LeftKey)
						break
					}
					dm_Move(2000*MoveSpeedFactor, BackKey)
					Sleep 1000
					if(dm_imgSearch("king.png",25,"lowright")[1] = 0){
						kingdead:=1
						dm_Move(1250*MoveSpeedFactor, FwdKey)
						dm_Move(1000*MoveSpeedFactor, LeftKey)
						break
					}
					dm_Move(2000*MoveSpeedFactor, RightKey)
					Sleep 1000
					if(dm_imgSearch("king.png",25,"lowright")[1] = 0){
						kingdead:=1
						dm_Move(1250*MoveSpeedFactor, FwdKey)
						dm_Move(2000*MoveSpeedFactor, LeftKey)
						break
					}
					loop 2 {
						dm_Move(2000*MoveSpeedFactor, BackKey, RightKey)
						if(dm_imgSearch("king.png",25,"lowright")[1] = 0){
							kingdead:=1
							dm_Move(2500*MoveSpeedFactor, FwdKey, LeftKey)
							dm_Move(2500*MoveSpeedFactor, LeftKey)
							break
						}
					}
					if(kingdead)
						break
					Sleep 500
					Send "{" RotLeft "}"
					loop 300 {
						if(dm_imgSearch("king.png",25,"lowright")[1] = 0){
							kingdead:=1
							Send "{" RotRight "}"
							dm_Move(3500*MoveSpeedFactor, FwdKey, LeftKey)
							dm_Move(2500*MoveSpeedFactor, LeftKey)
							break
						}
						sleep 1000
					}
				}
				if(kingdead) {
					;check for amulet
					if !dm_AmuletPrompt(((KingBeetleAmuletMode = 1) ? 1 : 3), "King Beetle")
						dm_setStatus("Looting", "King Beetle"), dm_loot(13.5, 7, "right", 1)							
					TotalBossKills:=TotalBossKills+1
					SessionBossKills:=SessionBossKills+1
					PostSubmacroMessage("StatMonitor", 0x5555, 1, 1)
					IniWrite TotalBossKills, "settings\dm_config.ini", "Status", "TotalBossKills"
					IniWrite SessionBossKills, "settings\dm_config.ini", "Status", "SessionBossKills"
					LastKingBeetle:=nowUnix()
					IniWrite LastKingBeetle, "settings\dm_config.ini", "Collect", "LastKingBeetle"
					break
				}
			}
		}
		if dm_NightInterrupt()
			return
		;Snail
		if((StumpSnailCheck) && (nowUnix()-LastStumpSnail)>floor(345600*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;4 days
			loop 2 {
				wait:=min(20000, (50-HiveBees)*1000)
				dm_Reset(1, wait)
				dm_setStatus("Traveling", "Stump Snail")
				dm_gotoField("stump")

				;search for Stump snail
				dm_setStatus("Searching", "Stump Snail")
				found:=0
				loop 20
				{
					sSnail:= dm_HealthDetection()
					if(sSnail.Length > 0)
					{
						found:=1
						break
					}
					Sleep 150
				}
				;attack Snail
				movement := dm_Walk(1, FwdKey)
				dm_createWalk(movement, "snailWalk")
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T60 L"
				dm_endWalk()

				movement :=
				(
				dm_Walk(2.5, RightKey) "
				" dm_Walk(2.5, FwdKey) "
				" dm_Walk(2.5, Leftkey) "
				" dm_Walk(5, BackKey) "
				" dm_Walk(2.5, Leftkey) "
				" dm_Walk(2.5, FwdKey) "
				" dm_Walk(5, RightKey) "
				" dm_Walk(2.5, BackKey) "
				" dm_Walk(2.5, Leftkey) "
				" dm_Walk(5, FwdKey) "
				" dm_Walk(2.5, Leftkey) "
				" dm_Walk(2.5, BackKey) "
				" dm_Walk(2.5, Rightkey)
				)

				Ssdead:=0
				timeUp:=0
				if(found) {
					dm_setStatus("Attacking", "Stump Snail")
					DllCall("GetSystemTimeAsFileTime", "int64p", &SnailStartTime:=0)
					KillCheck := SnailStartTime
					UpdateTimer := SnailStartTime
					Send "{" SC_1 "}"
					loop 2
					{
						Send "{" RotUp "}"
					}
					inactiveHoney:=0
					loop ;Custom Stump timer to keep blessings, Will rehunt in an hour
					{
						if (SprinklerType = "Supreme")
						{
							if (currentWalk.name != "snail")
							{
								dm_createWalk(movement, "snail") ; create cycled walk script for this snail session
							}
							else
							{
								Send "{F13}" ; start new cycle
							}
							KeyWait "F14", "D T5 L" ; wait for pattern start
						}
						Click "Down"
						Loop 600
						{
							Sleep 50
							If ((dm_AmuletPrompt(((ShellAmuletMode = 1) ? 1 : 3), "Shell")) = 1)
							{
								Ssdead := 1
								Send "{" RotDown " 2}"
								break 2
							}
							if((Mod(A_Index, 10) = 0) && (not dm_activeHoney())){
								inactiveHoney++
								if (inactiveHoney>=10)
									break 2
							}
							if(Mod(A_Index, 20) = 0){
								if (disconnectCheck())
									break
								if dm_MondoInterrupt()
									break
							}
							if(youDied)
								break 2
							if dm_NightInterrupt() {
								dm_endWalk()
								Click "Up"
								return
							}
							if (SprinklerType = "Supreme")
							{
								if (!GetKeyState("F14") || A_Index = 600)
								{
									dm_fieldDriftCompensation()
									Break
								}
							}
						}
						Click "Up"
						;(+) New detection system for snail
						DllCall("GetSystemTimeAsFileTime", "int64p", &currentTime:=0)
						ElaspedSnailTime :=  (currentTime - SnailStartTime)//10000
						LastHealthCheck := (currentTime - KillCheck)//10000
						LastUpdate := (currentTime - UpdateTimer)//10000
						If(SnailTime != "Kill" && ElaspedSnailTime > SnailTime*60000)
						{
							dm_setStatus("Time Limit", "Stump Snail")
							timeUp := 1
							LastStumpSnail:=nowUnix()-floor(345600*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))+1800
							break
						}
						if (LastUpdate > 60000)
						{
							if (dm_KillTimeEstimation("Snail", LastHealthCheck) != 0)
							{
								KillCheck := currentTime
							}
							UpdateTimer := currentTime
						}
					}
					dm_endWalk()
				}
				else { ;No Stump Snail try again in 2 hours
					LastStumpSnail:=nowUnix()-floor(345600*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))+7200
					IniWrite LastStumpSnail, "settings\dm_config.ini", "Collect", "LastStumpSnail"
					dm_setStatus("Missing", "Stump Snail")
				}

				;loot
				if(SSdead) {
					TotalBossKills:=TotalBossKills+1
					SessionBossKills:=SessionBossKills+1
					PostSubmacroMessage("StatMonitor", 0x5555, 1, 1)
					IniWrite TotalBossKills, "settings\dm_config.ini", "Status", "TotalBossKills"
					IniWrite SessionBossKills, "settings\dm_config.ini", "Status", "SessionBossKills"
					LastStumpSnail:=nowUnix()
					IniWrite LastStumpSnail, "settings\dm_config.ini", "Collect", "LastStumpSnail"
					InputSnailHealth := 100.00
					IniWrite InputSnailHealth, "settings\dm_config.ini", "Collect", "InputSnailHealth"
					intialHealthCheck:=0
					break
				}
				else if (timeUp || (found && A_Index = 2)){ ;stump snail not dead, come again in 30 mins
					LastStumpSnail:=nowUnix()-floor(345600*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))+1800
					IniWrite LastStumpSnail, "settings\dm_config.ini", "Collect", "LastStumpSnail"
					break
				}
			}
		}
		if dm_NightInterrupt()
			return

		;Commando
		if((CommandoCheck) && (nowUnix()-LastCommando)>floor(1800*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))){ ;30 minutes
			Loop 2 {
				dm_Reset()
				;Go to Commando tunnel
				dm_setStatus("Traveling", "Commando")
				dm_WaitForBees()
				dm_gotoRamp()
				if (MoveMethod = "Walk")
				{
					movement :=
					(
					dm_Walk(44.75, BackKey, LeftKey) '
					' dm_Walk(42.5, LeftKey) '
					' dm_Walk(8.5, BackKey) '
					' dm_Walk(22.5, LeftKey) '
					send "{' RotLeft ' 2}"
					' dm_Walk(27, FwdKey) '
					' dm_Walk(12, LeftKey, FwdKey) '
					' dm_Walk(11, FwdKey)
					)
				}
				else
				{
					dm_gotoCannon()
					movement :=
					(
					'
					send "{' SC_E ' down}"
					HyperSleep(100)
					send "{' SC_E ' up}"
					HyperSleep(400)
					send "{' LeftKey ' down}{' FwdKey ' down}"
					HyperSleep(1050)
					send "{' SC_Space ' 2}"
					HyperSleep(5850)
					send "{' FwdKey ' up}"
					HyperSleep(750)
					send "{' SC_Space '}{' RotLeft ' 2}"
					HyperSleep(1500)
					send "{' LeftKey ' up}"
					' dm_Walk(4, BackKey) '
					' dm_Walk(4.5, LeftKey)
					)
				}

				if (MoveSpeedNum < 34)
				{
					movement .=
					(
					'
					' dm_Walk(10, LeftKey) '
					HyperSleep(50)
					' dm_Walk(6, RightKey) '
					HyperSleep(50)
					' dm_Walk(2, LeftKey) '
					HyperSleep(50)
					' dm_Walk(7, FwdKey) '
					HyperSleep(750)
					send "{' SC_Space ' down}"
					HyperSleep(50)
					send "{' SC_Space ' up}"
					' dm_Walk(5.5, FwdKey) '
					HyperSleep(750)
					Loop 3
					{
						send "{' SC_Space ' down}"
						HyperSleep(50)
						send "{' SC_Space ' up}"
						' dm_Walk(6, FwdKey) '
						HyperSleep(750)
					}
					' dm_Walk(1, FwdKey) '
					send "{' SC_Space ' down}"
					HyperSleep(50)
					send "{' SC_Space ' up}"
					' dm_Walk(6, FwdKey) '
					HyperSleep(750)
					' dm_Walk(5, FwdKey) '
					HyperSleep(50)
					' dm_Walk(9, BackKey) '
					Sleep 4000
					send "{' SC_Space ' down}"
					HyperSleep(50)
					send "{' SC_Space ' up}"
					' dm_Walk(0.5, BackKey) '
					HyperSleep(1500)'
					)
				}
				else
				{
					movement .=
					(
					'
					' dm_Walk(10, LeftKey) '
					HyperSleep(50)
					' dm_Walk(6, RightKey) '
					HyperSleep(50)
					' dm_Walk(2, LeftKey) '
					HyperSleep(50)
					' dm_Walk(7, FwdKey) '
					HyperSleep(750)
					send "{' SC_Space ' down}"
					HyperSleep(50)
					send "{' SC_Space ' up}"
					' dm_Walk(4.5, FwdKey) '
					HyperSleep(750)
					Loop 3
					{
						send "{' SC_Space ' down}"
						HyperSleep(50)
						send "{' SC_Space ' up}"
						' dm_Walk(5, FwdKey) '
						HyperSleep(750)
					}
					' dm_Walk(1, FwdKey) '
					send "{' SC_Space ' down}"
					HyperSleep(50)
					send "{' SC_Space ' up}"
					' dm_Walk(6, FwdKey) '
					HyperSleep(750)
					' dm_Walk(5, FwdKey) '
					HyperSleep(50)
					' dm_Walk(9, BackKey) '
					Sleep 4000
					send "{' SC_Space ' down}"
					HyperSleep(50)
					send "{' SC_Space ' up}"
					' dm_Walk(0.5, BackKey) '
					HyperSleep(1500)'
					)
				}

				dm_createWalk(movement)
				KeyWait "F14", "D T5 L"
				KeyWait "F14", "T90 L"
				dm_endWalk()

				if (youDied)
					continue

				while (dm_imgSearch("ChickFled.png",50,"lowright")[1] = 0)
				{
					if (A_Index = 5)
					{
						dm_endWalk()
						continue 2
					}
					if ((A_Index = 1) || (currentWalk.name != "commando"))
					{
						movement :=
						(
						dm_Walk(5, FwdKey) '
						HyperSleep(50)
						' dm_Walk(9, BackKey) '
						Sleep 4000
						send "{' SC_Space ' down}"
						HyperSleep(50)
						send "{' SC_Space ' up}"
						' dm_Walk(0.5, BackKey) '
						HyperSleep(1500)'
						)
						dm_createWalk(movement, "commando")
					}
					else
						Send "{F13}"

					KeyWait "F14", "D T5 L"
					KeyWait "F14", "T20 L"
				}
				dm_endWalk()

				dm_setStatus("Searching", "Commando Chick")
				found:=0, Ccdead:=0
				if(dm_imgSearch("ChickDead.png",50,"lowright")[1] = 0) ; a low level chick can be gone before the character lands
					Ccdead:=1
				loop 4 {
					Send "{" ZoomIn "}"
				}
				;(+) Update health detection
				loop 20
				{
					if(Ccdead || (dm_imgSearch("ChickDead.png",50,"lowright")[1] = 0)) {
						Ccdead:=1
						break
					}
					cChick:= dm_HealthDetection()
					if(cChick.Length > 0)
					{
						found:=1
						break
					}
					Sleep 250
				}
				Global ChickStartTime
				Global ElaspedChickTime
				if(found) {
					dm_setStatus("Attacking", "Commando Chick")

					DllCall("GetSystemTimeAsFileTime", "int64p", &ChickStartTime:=0)
					KillCheck := ChickStartTime
					UpdateTimer := ChickStartTime
					chickStrikes := 0
					timeUp := 0
					loop { ;10 minute chick timer to keep blessings, Will rehunt in an hour
						click
						sleep 100
						;do later
						if(dm_imgSearch("ChickDead.png",50,"lowright")[1] = 0){
							CCdead:=1
							break
						}
						if(youDied)
							break
						if (Mod(A_Index, 20) = 0){
							if (disconnectCheck())
								break
							if dm_MondoInterrupt()
								break
						}
						;(+) New detection system for Chick
						DllCall("GetSystemTimeAsFileTime", "int64p", &currentTime:=0)
						LastHealthCheck := (currentTime - KillCheck)//10000
						ElaspedChickTime := (currentTime-ChickStartTime)//10000
						LastUpdate := (currentTime - UpdateTimer)//10000
						If(ChickTime != "Kill" && ElaspedChickTime > ChickTime*60000)
						{
							dm_setStatus("Time Limit", "Commando Chick")
							timeUp := 1
							LastCommando:=nowUnix()-floor(1800*(1-(MonsterRespawnTime?MonsterRespawnTime:0)*0.01))+1800
							Break
						}
						if (LastUpdate > 60000)
						{
							if (dm_KillTimeEstimation("Chick", LastHealthCheck) != 0)
							{
								KillCheck := currentTime
							}
							UpdateTimer := currentTime
						}
						loop 20
						{
							comChick:= dm_HealthDetection()
							if(comChick.Length > 0)
								break
							if(A_Index=20)
							{
								if (chickStrikes <= 10)
								{
									chickStrikes += 1
								}
								else
								{
									CCdead:=1
									break 2
								}
							}
							if(dm_imgSearch("ChickDead.png",50,"lowright")[1] = 0){
								CCdead:=1
								break 2
							}
							Sleep 250
						}
					}
				}
				else if !Ccdead { ;No Commando chick try again in 30 mins
					LastCommando:=nowUnix()
					IniWrite LastCommando, "settings\dm_config.ini", "Collect", "LastCommando"
					dm_setStatus("Missing", "Commando Chick")
				}

				;loot
				if(CCdead) {
					dm_setStatus("Looting", "Commando Chick")
					dm_loot(9, 4, "left")
					dm_setStatus("Defeated", "Commando Chick")
					TotalBossKills:=TotalBossKills+1
					SessionBossKills:=SessionBossKills+1
					PostSubmacroMessage("StatMonitor", 0x5555, 1, 1)
					IniWrite TotalBossKills, "settings\dm_config.ini", "Status", "TotalBossKills"
					IniWrite SessionBossKills, "settings\dm_config.ini", "Status", "SessionBossKills"
					LastCommando:=nowUnix()
					IniWrite LastCommando, "settings\dm_config.ini", "Collect", "LastCommando"
					InputChickHealth:=100.00
					IniWrite InputChickHealth, "settings\dm_config.ini", "Collect", "InputChickHealth"
					intialHealthCheck:=0
					break
				}
				else if (found && timeUp) {
					IniWrite LastCommando, "settings\dm_config.ini", "Collect", "LastCommando"
					break
				}
			}
		}
		if dm_NightInterrupt()
			return
	}
}
dm_Mondo(){
	global youDied
	;mondo buff
	global MondoBuffCheck, PMondoGuid, LastGuid, MondoAction, LastMondoBuff, PMondoGuidComplete, GatherFieldBoostedStart, LastGlitter
	if dm_NightInterrupt()
		return
	if dm_MondoInterrupt(){
		mondobuff := dm_imgSearch("mondobuff.png",50,"buff")
		If (mondobuff[1] = 0) {
			LastMondoBuff:=nowUnix()
			IniWrite LastMondoBuff, "settings\dm_config.ini", "Collect", "LastMondoBuff"
			return
		}
		repeat:=1
		global FwdKey, LeftKey, BackKey, RightKey, RotLeft, RotRight, SC_E, DisableToolUse
		global KeyDelay
		global MoveMethod
		global MoveSpeedNum
		global AFBrollingDice
		global AFBuseGlitter
		global AFBuseBooster
		global CurrentField
		global MondoSecs, MondoLootDirection
		dm_updateAction("Mondo")
		MoveSpeedFactor:=round(18/MoveSpeedNum, 2)
		while(repeat){
			if (A_Index > 1 && FormatTime(A_NowUTC, "m") > 14) ; it is over. A planter there looks like it, and would bring the character back for ever
				break
			dm_Reset(0, 2000, 0)
			dm_setStatus("Traveling", ("Mondo (" . MondoAction . ")"))
			dm_gotoPlanter("mountain top")
			dm_createWalk(dm_Walk(14, RightKey) "`nsend '{" RotLeft "}'")
			KeyWait "F14", "D T5 L"
			KeyWait "F14", "T30 L"
			dm_endWalk()
			;;; (+) new conditions probably
			found := 0
			mondoChick := 0
			loop 20
			{
				mChick:= dm_HealthDetection()
				if(mChick.Length > 0)
				{
					found:=1
					break
				}
				Sleep 250
			}
			if (found)
			{
				dm_setStatus("Found", "Mondo")
				for index, value in mChick ;Mondo is already dmging itself before we get there
				{
					if (value = 100.00) ;Planter detected since mondo will already have taken dmg by the time you come up
					{
						continue
					}
					else
					{
						mondoChick:=1
					}
				}
				if (mondoChick)
				{
					dm_setStatus("Attacking", "Mondo")
					if(MondoAction="Buff"){
						repeat:=0
						loop MondoSecs { ;2 mins
							dm_autoFieldBoost(CurrentField)
							if(youDied || AFBrollingDice || AFBuseGlitter || AFBuseBooster)
								break
							Sleep 1000
						}
					}
					else if(MondoAction="Tag"){
						repeat:=0
						;zaappiix5
						dm_Move(2000*MoveSpeedFactor, LeftKey)
						dm_Move(2000*MoveSpeedFactor, BackKey)
						dm_Move(1000*MoveSpeedFactor, LeftKey)
						dm_Move(3500*MoveSpeedFactor, FwdKey)
						loop 25 { ;25 sec
							if(youDied)
								break
							Sleep 1000
						}
					}
					else if(MondoAction="Guid" && PMondoGuid=1 && PMondoGuidComplete=0){
						repeat:=0
						PMondoGuidComplete:=1
						while ((nowUnix()-LastGuid)<=210 && utc_min<15 && A_Index<210) { ;3.5 mins since guid
							if(youDied)
								break
							;check for mondo death here
							mondo := dm_imgSearch("mondo3.png",50,"lowright")
							If (mondo[1] = 0) {
								break
							}
							Sleep 1000
							utc_min := FormatTime(A_NowUTC, "m")
						}
					} else if(MondoAction="Kill"){
						repeat:=1
						success:=count:=0
						loop 3600 { ;15 mins
							mondoDead:=dm_HealthDetection()
							if ((mondoDead.Length = 0) || (mondoDead.Length = 1 && mondoDead[1] = 100.00)) {
								if (++count >= 60) { ; Changed from 5 seconds to 15 seconds for when mondo goes off screen
									success := 1
									break
								}
							}
							else ; one health bar < 100 or multiple health bars (assumed Mondo is one of them)
								count := 0
							if(Mod(A_Index, 4)=0) { ; 1 second
								dm_autoFieldBoost(CurrentField)
								if(dm_NightInterrupt() || AFBrollingDice || AFBuseGlitter || AFBuseBooster) {
									return
								}
								if(youDied)
									break
								if(FormatTime(A_NowUTC, "m")>14) {
									repeat:=0
									break
								}
								If (dm_imgSearch("mondo3.png",50,"lowright")[1] = 0) { ;check for mondo death here
									success := 1
									break
								}
							}
							if(Mod(A_Index, 40)=0) ; 10 seconds
								dm_OpenMenu()
							if(Mod(A_Index, 240)=0) ; 1 minute
								click
							if(A_Index=3600) {
								repeat:=0
								break
							}
							sleep 250
						}
						if (success = 1) {
							dm_setStatus("Defeated", "Mondo")
							repeat := 0
							if !(MondoLootDirection = "Ignore") {
								;loot mondo after death
								if (MondoLootDirection = "Random")
									dir := Random(0, 1)
								else
									dir := (MondoLootDirection = "Right")

								if (dir = 0)
									tc := "left", afc := "right"
								else
									tc := "right", afc := "left"

								dm_setStatus("Looting", "Mondo")
								movement :=
								(
								"send '{" RotLeft "}'
								" dm_Walk(7.5, FwdKey, RightKey) "
								" dm_Walk(7.5, %tc%Key)
								)
								dm_createWalk(movement)
								KeyWait "F14", "D T5 L"
								KeyWait "F14", "T30 L"
								dm_endWalk()

								if(!DisableToolUse)
									click "down"
								DllCall("GetSystemTimeAsFileTime","int64p",&s:=0)
								n := s, f := s+450000000 ; 45 seconds loot timeout
								while ((n < f) && (A_Index <= 12)) {
									dm_loot(16, 5, Mod(A_Index, 2) = 1 ? afc : tc)
									DllCall("GetSystemTimeAsFileTime","int64p",&n)
								}
								click "up"
							}
						}
					}
				}
			}
			else
			{
				Break
			}

		}
		LastMondoBuff:=nowUnix()
		IniWrite LastMondoBuff, "settings\dm_config.ini", "Collect", "LastMondoBuff"
	}
}
; the game shows when a defeated mob comes back, in white letters in the field: "Mantis:" and below it "5:59", or "52s" in the last minute, and for a moment "Defeated Mantis" at the bottom right.
; returns these seconds, full (the time a mob needs to come back) when it was only just defeated, 0 when nothing is shown
dm_MobBack(names, full)
{
	if (youDied || !dm_Ocr.Ready())
		return 0
	named := "", turned := 0
	GetRobloxClientPos()
	Loop 10 ; flowers, bees and numbers fly past the letters: look again, and closer
	{
		look := A_Index
		if (look = 7)
		{
			if named
				break
			Turn(-1) ; a wall or a plant can stand in front of the letters: look from the left, then from the right
		}
		else if (look = 9)
			Turn(1)
		else if (look > 1)
			Sleep 400
		if (look = 3) ; far away at the back of the field the letters are small
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth*3//10 "|" windowY+windowHeight*3//20 "|" windowWidth*2//5 "|" windowHeight//4), zoom := 3.3, above := windowHeight*3//20
		else if (look = 6) ; the spider's time stands deep in its cave
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth*7//20 "|" windowY+windowHeight//5 "|" windowWidth*3//10 "|" windowHeight//5), zoom := 5, above := windowHeight//5
		else if Mod(look, 2)
			pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+150 "|" windowWidth "|" windowHeight-150), zoom := 1.3, above := 150
		else
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//4 "|" windowY+windowHeight//6 "|" windowWidth*3//4 "|" windowHeight*3//5), zoom := 1.8, above := windowHeight//6
		if (look = 2 || look = 5 || look = 8 || look = 10) ; in front of flowers and trees, white letters are easier to read as black ones on white
			pSeen := pBMScreen, pBMScreen := dm_WhiteToBlack(pSeen), Gdip_DisposeImage(pSeen), zoom := 1.8
		lines := dm_Ocr.Lines(pBMScreen, zoom), Gdip_DisposeImage(pBMScreen)
		dm_JoinName(lines)
		for line in lines
		{
			left := 0
			if RegExMatch(line.text, "i)Defeated\W+(" names ")", &m)
				left := full
			else if (above + line.y < windowHeight*17//20 && line.text ~= "i)^\W?(\d{1,2}\s?:\s?\d\d|\d{1,2}\s?s)\W?$") ; its name is too small to read. Nothing else in a field has a time like this, only the icons above the hotbar do
				left := dm_MobTime(line.text), m := ["The enemy"]
			else if RegExMatch(line.text, "i)^\W*(" names ")s?\W{0,3}(.*)$", &m)
			{
				if (m[2] = "")
					named := m[1]
				if !(left := dm_MobTime(m[2]))
					for other in lines
						if (Abs(other.x+other.w/2 - line.x-line.w/2) < line.w && other.y > line.y && other.y - line.y < 3*line.h && (left := dm_MobTime(other.text)))
							break
			}
			else if (!named && (part := dm_PartOfName(line.text, names)))
				named := part
			if (left && left <= full+5)
			{
				Turn(0)
				dm_setStatus("Detected", m[1] (left >= full-20 ? " was defeated on arrival" : " is back in " left//60 ":" Format("{:02}", Mod(left, 60))))
				return left
			}
		}
	}
	Turn(0)
	if named ; the time is hidden, but the name without a health bar says enough
		return (dm_setStatus("Detected", named " isn't back yet"), Min(300, full))
	dm_SaveDiagnostics("mob-time-not-read") ; to see why
	return 0

	; turns the camera to this place: -1 left, 0 where it was, 1 right
	Turn(place)
	{
		if (place != turned)
			dm_SendInput("{" (place < turned ? RotLeft : RotRight) " " Abs(place - turned) "}"), turned := place, Sleep(300)
	}
}
; the seconds in "5:59" or "52s". The reader may take the s for a 5: "525". A number with a plus is pollen. 0 when it is no time
dm_MobTime(text)
{
	if RegExMatch(text, "^\W*(\d{1,2})\s?[:.;]\s?(\d\d)\b", &t)
		return t[1]*60 + t[2]
	return RegExMatch(text, "i)^[^\w+]*(?|(\d{1,2})\s?s|([1-5]\d)5)\W*$", &t) ? Integer(t[1]) : 0
}
; is this the beginning of one of these names, with the rest behind a wall? The reader may take the last letter for another one
dm_PartOfName(text, names)
{
	letters := dm_Letters(text)
	for name in StrSplit(names, "|")
		if (StrLen(letters) >= 5 && StrLen(letters) < StrLen(whole := dm_Letters(name)) + 1 && SubStr(letters, 1, same := Max(5, StrLen(letters) - 1)) = SubStr(whole, 1, same))
			return name
	return ""
}

; a picture with white letters as black ones on white
dm_WhiteToBlack(pBM)
{
	Gdip_GetImageDimensions(pBM, &w, &h), pNew := Gdip_CreateBitmap(w, h), G := Gdip_GraphicsFromImage(pNew)
	Gdip_DrawImage(G, pBM, 0, 0, w, h, 0, 0, w, h, "-2|-2|-2|0|0|-2|-2|-2|0|0|-2|-2|-2|0|0|0|0|0|1|0|5.2|5.2|5.2|0|1"), Gdip_DeleteGraphics(G)
	return pNew
}

; close by, "Rhino Beetle: 4:01" is written on three lines: put the name back together, on the line that has "Beetle"
dm_JoinName(lines)
{
	for line in lines
		if RegExMatch(line.text, "i)^\W*Rhino\W*$")
			for other in lines
				if (RegExMatch(other.text, "i)^\W*(Beetles?\b.*)$", &m) && Abs(other.x+other.w/2 - line.x-line.w/2) < Max(line.w, other.w) && other.y > line.y && other.y - line.y < 3*line.h)
				{
					other.text := "Rhino " m[1]
					break
				}
}

; stay in the field until no living enemy's health bar is in view for clearMs, looking the other way once in between
; pace: keep walking in a square, for enemies that hit hard: a mantis or scorpion strikes at the place where it sees you.
; 1 = the second side of the square goes to the left, 2 = to the right. Ends where it started
; returns 0 if the character died, so that the caller tries again
dm_FightMobs(maxSec, turn := 1, pace := 0, clearMs := 1500){
	global youDied
	turned := 0, steps := 0, start := lastSeen := A_TickCount
	keys := (pace = 2) ? [FwdKey, RightKey, BackKey, LeftKey] : [FwdKey, LeftKey, BackKey, RightKey], stepMs := Round(16000 / MoveSpeedNum) ; 4 tiles
	Loop
	{
		alive := 0
		for percent in dm_HealthDetection()
			if (percent > 0)
			{
				alive := 1
				break
			}
		if alive
			lastSeen := A_TickCount
		else
		{
			if (A_TickCount - lastSeen > clearMs)
				break
			if (turn && !turned && (A_TickCount - lastSeen > clearMs // 2))
				back(), dm_SendInput("{" RotLeft " 2}"), turned := 1
			dm_SendInput("{" ZoomOut "}")
		}
		if (youDied || (A_TickCount - start > maxSec * 1000))
			break
		if (pace && alive)
			dm_Move(stepMs, keys[Mod(steps++, 4) + 1])
		else
			Sleep 100
	}
	back()
	if turned
		dm_SendInput("{" RotRight " 2}")
	return !youDied

	; to where the square began
	back()
	{
		if !youDied
			switch Mod(steps, 4)
			{
				case 1: dm_Move(stepMs, keys[3])
				case 2: dm_Move(stepMs, keys[3], keys[4])
				case 3: dm_Move(stepMs, keys[4])
			}
		steps := 0
	}
}
