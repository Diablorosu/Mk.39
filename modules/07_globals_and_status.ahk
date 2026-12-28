/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; DECLARE GLOBALS AND PREPARE GUI
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
try Hotkey StopHotkey, stop, "On"

pToken := Gdip_Startup()
currentWalk := {pid:"", name:""} ; stores "pid" (script process ID) and "name" (pattern/movement name)

priorityList:=[], defaultPriorityList:=["Night", "Mondo", "Planter", "Bugrun", "Collect", "QuestRotate", "Boost", "GoGather"]
for x in StrSplit(priorityListNumeric)
	priorityList.push(defaultPriorityList[x])

CheckNight:=0
LostPlanters:=""
QuestFields:=""
youDied:=0
GameFrozenCounter:=0
AFBrollingDice:=0
AFBuseGlitter:=0
AFBuseBooster:=0
MacroState:=0 ; 0=stopped, 1=paused, 2=running
BeesAsleep := 0, resetTime := MacroStartTime:=MacroReloadTime:=nowUnix()
PausedRuntime:=0
FieldGuidDetected:=0
HasPopStar:=0
PopStarActive:=0
PreviousAction:="None"
CurrentAction:="Startup"
fieldnamelist := ["Bamboo","Blue Flower","Cactus","Clover","Coconut","Dandelion","Mountain Top","Mushroom","Pepper","Pine Tree","Pineapple","Pumpkin","Rose","Spider","Strawberry","Stump","Sunflower"]
hotbarwhilelist := ["Never","Always","At Hive","Gathering","Attacking","Microconverter","Whirligig","Enzymes","GatherStart","Snowflake"]
sprinklerImages := ["saturator"]
ReconnectDelay:=0
GatherStartTime := ConvertStartTime := 0
QuestAnt := 0
QuestBlueBoost := 0
QuestRedBoost := 0
HiveConfirmed := 0
ShiftLockEnabled := 0
VBStart := 0, VBIgnoreDead := 0
VBResults := {
	; status states
	success: "Killed",
	failed: "Failed",
	retry: "Retrying field",
	notfound: "Not Found",
	; detection states
	found: "Found",
	dead: "Dead"
}
VBReasons := {
	inactiveHoney: "Inactive honey",
	youDied: "You Died",
	otherPlayer: "Killed by other player",
	timeout: "Timeout",
	killed: "Killed"
}
CUSTOM_CURSOR := 1
dm_WM_SETCURSOR(*)
{
	if CUSTOM_CURSOR ; otherwise Windows chooses it, as usual: the arrow again beside a box to type in
		return 1
}

ForceStart := 0
RemoteStart := 0

;ensure Gui will be visible
if (GuiX && GuiY)
{
	Loop (MonitorCount := MonitorGetCount())
	{
		MonitorGetWorkArea A_Index, &MonLeft, &MonTop, &MonRight, &MonBottom
		if(GuiX>MonLeft && GuiX<MonRight && GuiY>MonTop && GuiY<MonBottom)
			break
		if(A_Index=MonitorCount)
			guiX:=guiY:=0
	}
}
else
	guiX:=guiY:=0
BackpackPercent:=BackpackPercentFiltered:=0
LastProgress := A_TickCount ; keep_running.ahk: when the status last changed
RotateQuest:=LastGatherReason:=fieldOverrideReason:=TripFrom:=""
ActiveHotkeys:=[]

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; RUN STATUS HANDLER
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
dm_RunStatus()
dm_RunStatus()
{
	global ; the settings
	Run
(
'"' exe_path64 '" /script "' A_WorkingDir '\submacros\StatusDiablo.ahk" '
'"' discordMode '" "' discordCheck '" "' webhook '" "' bottoken '" "' MainChannelCheck '" "' MainChannelID '" "' ReportChannelCheck '" "' ReportChannelID '" '
'"' WebhookEasterEgg '" "' ssCheck '" "' ssDebugging '" "' CriticalSSCheck '" "' AmuletSSCheck '" "' MachineSSCheck '" "' BalloonSSCheck '" "' ViciousSSCheck '" '
'"' DeathSSCheck '" "' PlanterSSCheck '" "' HoneySSCheck '" "' criticalCheck '" "' discordUID '" "' CriticalErrorPingCheck '" "' DisconnectPingCheck '" "' GameFrozenPingCheck '" '
'"' PhantomPingCheck '" "' UnexpectedDeathPingCheck '" "' EmergencyBalloonPingCheck '" "' commandPrefix '" "' NightAnnouncementCheck '" "' NightAnnouncementName '" '
'"' NightAnnouncementPingID '" "' NightAnnouncementWebhook '" "' PrivServer '" "' DebugLogEnabled '" "' MonsterRespawnTime '" "' HoneyUpdateSSCheck '" "' discordUIDCommands '"'
)
}
; quest_log.ahk: everything in the quest log, when it was read, and the green part of the steps by quest giver
global QuestLog := "", QuestLogRead := 0, QuestLogFill := Map()
; queue.ahk: which part of the main loop is running, and when the field being gathered in is left
global QueueGroup := "", QueueGatherEnd := 0
; beesmas_quests.ahk: the Beesmas quests, the one being done, when the log was read for them, and the last thing that was collected
; quest_order.ahk: the list on the Priority page and its box
global QuestList := 0, QuestCard := 0
global BeesmasQuests := [], BeesmasQuest := "", BeesmasQuestComplete := 1, LogQuestComplete := 1, BeesmasScanned := 0, LastCollected := ""
