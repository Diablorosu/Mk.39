GatherPatterns.Load()
Settings.Open(patternlist)
dm_SettingsInUse()
dm_LoadWays()
dm_SettingsInUse() {
	global
	local file, part, values, name, value
	for file in [Settings.main, Settings.planters]
		for part, values in file.parts
			for name, value in values
				%name% := value
}
StandardFieldDefault := Settings.standard, FieldDefault := Settings.fields.parts
defaultPriorityList := ["Night", "Mondo", "Planter", "Bugrun", "Collect", "QuestRotate", "Boost", "GoGather"], priorityList := []
for PriorityDigit in StrSplit(priorityListNumeric)
	priorityList.Push(defaultPriorityList[PriorityDigit])
fieldnamelist := []
for FieldOfList in Settings.standard
	fieldnamelist.Push(FieldOfList)
QuestBarSize := 50, QuestBarGapSize := 10, QuestBarInset := 9
dm_FieldPlanters(field) {
	rows := []
	for one in FieldPlanters()[field]
		rows.Push([one.name, one.nectar, one.speed, one.hours])
	return rows
}
drawing := Gdip_Startup(), pToken := drawing
currentWalk := {pid: "", name: ""}
MacroState := 0
state := "Startup", objective := "UI", PauseState := PauseObjective := "", PreviousAction := "None", CurrentAction := "Startup"
ForceStart := RemoteStart := 0
MacroStartTime := MacroReloadTime := resetTime := nowUnix(), PausedRuntime := GatherStartTime := ConvertStartTime := 0
LastProgress := A_TickCount
ReconnectDelay := GameFrozenCounter := 0
youDied := HiveConfirmed := ShiftLockEnabled := BeesAsleep := 0, BackpackPercent := BackpackPercentFiltered := 0
OwnHive := 0
AntPassNum := 2, RoboPassNum := 1
FieldAt := TripFrom := AmuletOpen := "", StayEnded := "", BalloonTried := BloomTrips := 0
CurrentField := FieldName%CurrentFieldNum%
CheckNight := FieldGuidDetected := HasPopStar := PopStarActive := 0, LostPlanters := "", LastCollected := ""
AFBrollingDice := AFBuseGlitter := AFBuseBooster := 0
QuestFields := RotateQuest := LastGatherReason := fieldOverrideReason := "", QuestAnt := QuestBlueBoost := QuestRedBoost := 0
QuestLog := "", QuestLogRead := 0, QuestLogFor := 45000, QuestLogOld := QuestLogSince := Outings := 0, QuestLogFill := Map()
BeesmasQuests := [], BeesmasQuest := "", BeesmasQuestComplete := LogQuestComplete := 1, PolarQuestComplete := BlackQuestComplete := BrownQuestComplete := BuckoQuestComplete := RileyQuestComplete := HoneyQuestComplete := 1, BeesmasScanned := 0, beesmasActive := 0
PolarQuest := BlackQuest := BrownQuest := BuckoQuest := RileyQuest := HoneyQuest := ""
QuestList := QuestCard := 0
QueueGroup := "", QueueGatherEnd := 0
PMondoGuid := PMondoGuidComplete := PFieldBoosted := PFieldGuidExtend := PFieldGuidExtendMins := PFieldBoostExtend := PPopStarExtend := 0
#Include "*i %A_ScriptDir%\..\settings\personal.ahk"
dm_RunStatus() => Run('"' exe_path64 '" /script "' A_WorkingDir '\submacros\StatusDiablo.ahk" 1')
Mailbox.Open()
dm_RunStatus()
