/*
Diablo Macro - Trips page
Written for Diablo Macro on 2026-12-24. Licensed under GPL-3.0, see LICENSE.md.
*/

global QuestShare, BloomMode ; only named in texts otherwise, and a setting can only be read into a variable that exists

dm_AddTripsPage()
{
	global
	local c
	TabCtrl.UseTab("Trips")
	MainGui.SetFont("w700")
	MainGui.Add("GroupBox", "x5 y25 w242 h120", "Going home")
	MainGui.Add("GroupBox", "x5 y150 w242 h105", "Machines")
	MainGui.Add("GroupBox", "x252 y25 w243 h120", "Quests")
	MainGui.Add("GroupBox", "x252 y150 w243 h105", "Blooms, tokens and the local AI")
	MainGui.SetFont("s8 cDefault Norm", "Tahoma")

	MainGui.Add("Text", "x12 y42 w165 +BackgroundTrans", "Auto: reset when the bag is under")
	MainGui.Add("Text", "x180 y41 w36 h16 0x201 +Center")
	(c := MainGui.Add("UpDown", "Range1-50 vAutoResetPack Disabled", AutoResetPack)).Section := "Trips", c.OnEvent("Change", dm_saveConfig)
	MainGui.Add("Text", "x220 y42 +BackgroundTrans", "%")
	(c := MainGui.Add("CheckBox", "x12 y62 w225 vStayCheck Disabled Checked" StayCheck, "Stay for another round when nothing is ready")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)
	MainGui.Add("Text", "x26 y80 w151 +BackgroundTrans", "and the bag is under")
	MainGui.Add("Text", "x180 y79 w36 h16 0x201 +Center")
	(c := MainGui.Add("UpDown", "Range1-95 vStayPack Disabled", StayPack)).Section := "Trips", c.OnEvent("Change", dm_saveConfig)
	MainGui.Add("Text", "x220 y80 +BackgroundTrans", "%")
	(c := MainGui.Add("CheckBox", "x12 y98 w225 vBlockedCheck Disabled Checked" BlockedCheck, "Step aside when the walk home is blocked")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)
	MainGui.Add("Text", "x12 y118 w228 h24 +BackgroundTrans cMuted", "Choose Auto at To Hive By, on the Gather and Quests pages.")

	(c := MainGui.Add("CheckBox", "x12 y168 w225 vJoinTrips Disabled Checked" JoinTrips, "Go to a neighbour that is ready too")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)
	MainGui.Add("Text", "x12 y188 w228 h42 +BackgroundTrans cMuted", "Clock to Blueberry to Strawberry Dispenser`nTreat Dispenser to Normal Memory Match`nHoney Dispenser to Ant Pass")
	(c := MainGui.Add("CheckBox", "x12 y232 w225 vStraightOn Disabled Checked" StraightOn, "Quests: straight on from field to field")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)

	MainGui.Add("Text", "x259 y42 w95 +BackgroundTrans", "Gather for quests:")
	dm_AddChoice("QuestShare", 370, 42, 100, ["Always", "Every 2nd", "Not petals"])
	MainGui.Add("Text", "x259 y62 w165 +BackgroundTrans", "Put aside for an hour after")
	MainGui.Add("Text", "x427 y61 w36 h16 0x201 +Center")
	(c := MainGui.Add("UpDown", "Range0-60 vQuestStuckMins Disabled", QuestStuckMins)).Section := "Trips", c.OnEvent("Change", dm_saveConfig)
	MainGui.Add("Text", "x259 y80 w228 h40 +BackgroundTrans cMuted", "minutes of gathering without progress. 0 means never. The next quest in the list or your main field takes its place.")

	MainGui.Add("Text", "x259 y168 w95 +BackgroundTrans", "Go to blooms:")
	dm_AddChoice("BloomMode", 370, 168, 100, ["Petal quests", "Always", "Never"])
	MainGui.Add("Text", "x259 y188 w100 +BackgroundTrans", "AI goes to tokens:")
	dm_AddChoice("TokenAI", 370, 188, 100, ["With path", "Without path", "Compare", "Off"])
	(c := MainGui.Add("CheckBox", "x259 y209 w112 vPetalAI Disabled Checked" PetalAI, "AI: falling petals")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)
	(c := MainGui.Add("CheckBox", "x374 y209 w115 vStarAI Disabled Checked" StarAI, "AI: star spots")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)
	(c := MainGui.Add("CheckBox", "x259 y231 w112 vSpikeAI Disabled Checked" SpikeAI, "AI: dodge spikes")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)
	(c := MainGui.Add("CheckBox", "x374 y231 w115 vAiPictures Disabled Checked" AiPictures, "Save its pictures")).Section := "Trips", c.OnEvent("Click", dm_saveConfig)
	TabCtrl.UseTab()
}
; < text > between two buttons, kept in the Trips section
dm_AddChoice(name, x, y, w, list)
{
	global
	MainGui.Add("Text", "x" x+12 " y" y " w" w-24 " +Center +BackgroundTrans v" name, %name%)
	MainGui.Add("Button", "x" x " y" y-1 " w12 h16 Disabled v" name "Left", "<").OnEvent("Click", Step.Bind(-1))
	MainGui.Add("Button", "x" x+w-12 " y" y-1 " w12 h16 Disabled v" name "Right", ">").OnEvent("Click", Step.Bind(1))
	Step(by, *)
	{
		global
		local i := 1, n, item
		for n, item in list
			if (item = %name%)
				i := n
		SetChoice(list[Mod(i - 1 + by + list.Length, list.Length) + 1])
	}
	SetChoice(value)
	{
		global
		MainGui[name].Text := %name% := value
		IniWrite value, "settings\dm_config.ini", "Trips", name
	}
}
dm_TabTripsLock() => dm_TripsEnabled(0)
dm_TabTripsUnLock() => dm_TripsEnabled(1)
dm_TripsEnabled(on)
{
	for name in ["AutoResetPack", "StayCheck", "StayPack", "JoinTrips", "StraightOn", "BlockedCheck", "QuestShareLeft", "QuestShareRight", "QuestStuckMins", "BloomModeLeft", "BloomModeRight", "TokenAILeft", "TokenAIRight", "PetalAI", "StarAI", "SpikeAI", "AiPictures"]
		MainGui[name].Enabled := on
}
