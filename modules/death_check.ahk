/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

dm_bugDeathCheck(){
	global objective, TotalBugKills, SessionBugKills, LastBugrunLadybugs, LastBugrunRhinoBeetles, LastBugrunSpider, LastBugrunMantis, LastBugrunScorpions, LastBugrunWerewolf, BugDeathCheckLockout, BugrunLadybugsCheck, BugrunRhinoBeetlesCheck, BugrunMantisCheck, BugrunWerewolfCheck
	if(BugDeathCheckLockout && (nowUnix() - BugDeathCheckLockout)>20)
		BugDeathCheckLockout:=0
	if(BugDeathCheckLockout)
		return
	;ladybugs
	if(InStr(objective,"strawberry") || InStr(objective,"mushroom") || InStr(objective,"clover")) {
		searchRet := dm_imgSearch("ladybug.png",30,"lowright")
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunLadybugs:=nowUnix()
			IniWrite LastBugrunLadybugs, "settings\dm_config.ini", "Collect", "LastBugrunLadybugs"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
	}
	;rhino beetles
	else if(InStr(objective,"blue flower") || InStr(objective,"bamboo")) {
		searchRet := dm_imgSearch("rhino.png",30,"lowright")
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunRhinoBeetles:=nowUnix()
			IniWrite LastBugrunRhinoBeetles, "settings\dm_config.ini", "Collect", "LastBugrunRhinoBeetles"
			if(InStr(objective,"bamboo")) {
				TotalBugKills:=TotalBugKills+2
				SessionBugKills:=SessionBugKills+2
				PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
			} else {
				TotalBugKills:=TotalBugKills+1
				SessionBugKills:=SessionBugKills+1
				PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			}
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
	}
	;spider
	else if(InStr(objective,"spider")) {
		searchRet := dm_imgSearch("spider.png",30,"lowright")
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunSpider:=nowUnix()
			IniWrite LastBugrunSpider, "settings\dm_config.ini", "Collect", "LastBugrunSpider"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
	}
	;mantis/rhino beetle
	else if(InStr(objective,"pineapple")) {
		GetRobloxClientPos(), view := dm_Picture(windowX + windowWidth//2, windowY + windowHeight//2, windowWidth - windowWidth//2 + 1, windowHeight - windowHeight//2 + 1) ; one picture for both
		searchRet := dm_imgSearch("mantis.png",30,"lowright", , view)
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunMantis:=nowUnix()
			IniWrite LastBugrunMantis, "settings\dm_config.ini", "Collect", "LastBugrunMantis"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
		searchRet := dm_imgSearch("rhino.png",30,"lowright", , view)
		If (searchRet[1] = 0) {
			if(!BugrunMantisCheck)
				BugDeathCheckLockout:=nowUnix()
			LastBugrunRhinoBeetles:=nowUnix()
			IniWrite LastBugrunRhinoBeetles, "settings\dm_config.ini", "Collect", "LastBugrunRhinoBeetles"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
	}
	;mantis/werewolf
	else if(InStr(objective,"pine tree")) {
		GetRobloxClientPos(), view := dm_Picture(windowX + windowWidth//2, windowY + windowHeight//2, windowWidth - windowWidth//2 + 1, windowHeight - windowHeight//2 + 1) ; one picture for both
		searchRet := dm_imgSearch("mantis.png",30,"lowright", , view)
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunMantis:=nowUnix()
			IniWrite LastBugrunMantis, "settings\dm_config.ini", "Collect", "LastBugrunMantis"
			TotalBugKills:=TotalBugKills+2
			SessionBugKills:=SessionBugKills+2
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 2)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
		searchRet := dm_imgSearch("werewolf.png",30,"lowright", , view)
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunWerewolf:=nowUnix()
			IniWrite LastBugrunWerewolf, "settings\dm_config.ini", "Collect", "LastBugrunWerewolf"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
	}
	;werewolf
	else if(InStr(objective,"pumpkin") || InStr(objective,"cactus")) {
		searchRet := dm_imgSearch("werewolf.png",30,"lowright")
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunWerewolf:=nowUnix()
			IniWrite LastBugrunWerewolf, "settings\dm_config.ini", "Collect", "LastBugrunWerewolf"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
	}
	;scorpions
	else if(InStr(objective,"rose")) {
		searchRet := dm_imgSearch("scorpion.png",30,"lowright")
		If (searchRet[1] = 0) {
			BugDeathCheckLockout:=nowUnix()
			LastBugrunScorpions:=nowUnix()
			IniWrite LastBugrunScorpions, "settings\dm_config.ini", "Collect", "LastBugrunScorpions"
			TotalBugKills:=TotalBugKills+1
			SessionBugKills:=SessionBugKills+1
			PostSubmacroMessage("StatMonitor", 0x5555, 3, 1)
			IniWrite TotalBugKills, "settings\dm_config.ini", "Status", "TotalBugKills"
			IniWrite SessionBugKills, "settings\dm_config.ini", "Status", "SessionBugKills"
		}
	}
}

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
