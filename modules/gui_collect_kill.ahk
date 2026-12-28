/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; COLLECT/KILL TAB
; ------------------------
dm_CollectKillButton(GuiCtrl, *){
	global
	static CollectControls := ["CollectGroupBox","DispensersGroupBox","BeesmasGroupBox","BlenderGroupBox","BeesmasFailImage"
		,"ClockCheck","MondoBuffCheck","MondoAction","AntPassCheck","AntPassPointText","AntPassBuyCheck","AntPassAction","RoboPassCheck","HoneystormCheck"
		,"HoneyDisCheck","TreatDisCheck","BlueberryDisCheck","StrawberryDisCheck","CoconutDisCheck","RoyalJellyDisCheck","GlueDisCheck"
		,"MALeft","MARight","APALeft","APARight"
		,"BeesmasGatherInterruptCheck","StockingsCheck","WreathCheck","FeastCheck","RBPDelevelCheck","GingerbreadCheck","SnowMachineCheck","CandlesCheck","WinterMemoryMatchCheck","SamovarCheck","LidArtCheck","GummyBeaconCheck"
		,"MemoryMatchGroupBox","NormalMemoryMatchCheck","MegaMemoryMatchCheck","NightMemoryMatchCheck","ExtremeMemoryMatchCheck","MemoryMatchOptions"]
	, KillControls := ["BugRunGroupBox","BugRunCheck","MonsterRespawnTime","TextMonsterRespawnPercent","TextMonsterRespawn","MonsterRespawnTimeHelp"
		,"BugrunInterruptCheck","TextLoot","TextKill","TextLineBugRun1","TextLineBugRun2"
		,"BugrunLadybugsLoot","BugrunRhinoBeetlesLoot","BugrunSpiderLoot","BugrunMantisLoot","BugrunScorpionsLoot","BugrunWerewolfLoot"
		,"BugrunLadybugsCheck","BugrunRhinoBeetlesCheck","BugrunSpiderCheck","BugrunMantisCheck","BugrunScorpionsCheck","BugrunWerewolfCheck"
		,"StingersGroupBox","StingerCheck","StingerDailyBonusCheck","TextFields","StingerCloverCheck","StingerSpiderCheck","StingerCactusCheck","StingerRoseCheck","StingerMountainTopCheck","StingerPepperCheck"
		,"BossesGroupBox","TunnelBearCheck","KingBeetleCheck","StumpSnailCheck","CommandoCheck","TunnelBearBabyCheck","KingBeetleBabyCheck"
		,"BabyLovePicture1","BabyLovePicture2","KingBeetleAmuletMode","ShellAmuletMode","KingBeetleAmuPicture","ShellAmuPicture","KingBeetleAmuletModeText","ShellAmuletModeText"
		,"ChickLevelTextLabel","ChickLevelText","ChickLevel","SnailHPText","SnailHealthEdit","SnailHealthText","ChickHPText","ChickHealthEdit","ChickHealthText","SnailTimeText","SnailTimeUpDown","ChickTimeText","ChickTimeUpDown"
		,"BossConfigHelp","TextLineBosses1","TextLineBosses2","TextLineBosses3","TextBosses1","TextBosses2","TextBosses3"]
	, BlenderMain := ["BlenderItem1Picture", "BlenderItem2Picture", "BlenderItem3Picture", "BlenderAdd1", "BlenderAdd2", "BlenderAdd3", "BlenderData1", "BlenderData2", "BlenderData3"]
	, BlenderSide := ["BlenderAmount", "BlenderAmountNum", "BlenderAmountText"
		, "BlenderRepeatText", "BlenderIndex", "BlenderIndexNum"
		, "BlenderItem", "BlenderLeft", "BlenderRight", "BlenderAddSlot", "BlenderIndexOption"
		, "blenderline1", "blenderline2", "blenderline3", "blenderline4", "blendertitle1"]
	, MondoKillControls := ["MondoLootText", "MondoLootDirection", "MLDLeft", "MLDRight"]
	, MondoBuffControls := ["MondoSecs", "MondoSecsText"]

	local p, i, c, k, v, arr

	MainGui.Veil()
	p := (GuiCtrl.Name = "KillSubTab")
	MainGui["CollectSubTab"].Enabled := p
	MainGui["KillSubTab"].Enabled := !p

	for i,c in [0,1] ; hide first, then show
	{
		if (((i = 1) && (p = 1)) || ((i = 2) && (p = 0))) ; hide/show all collect controls
		{
			for k,v in CollectControls
				MainGui[v].Visible := c
			if ((MondoAction = "Buff") || (MondoAction = "Kill"))
			{
				MainGui["MondoPointText"].Visible := c
				for k,v in Mondo%MondoAction%Controls
					MainGui[v].Visible := c
			}
			arr := (BlenderAdd > 0) ? "BlenderSide" : "BlenderMain"
			for k,v in %arr%
				MainGui[v].Visible := c
		}

		if (((i = 1) && (p = 0)) || ((i = 2) && (p = 1))) ; hide/show all kill controls
		{
			for k,v in KillControls
				MainGui[v].Visible := c
		}
	}
	MainGui.Refresh(1)
}
dm_MondoAction(GuiCtrl?, *){
	global MondoAction, MondoActionList

	for v in MondoActionList
		if IsSet(v)
			l := A_Index
	switch MondoAction, 0
	{
		case MondoActionList[1]:
		i := 1
		case MondoActionList[2]:
		i := 2
		case MondoActionList[3]:
		i := 3
		default:
		i := 4
	}

	MainGui["MondoAction"].Text := MondoAction := MondoActionList[(GuiCtrl.Name = "MARight") ? (Mod(i, l) + 1) : (GuiCtrl.Name = "MALeft") ? (Mod(l + i - 2, l) + 1) : i]
	MainGui["MondoPointText"].Visible := (MondoAction = "Buff") || (MondoAction = "Kill")
	MainGui["MondoSecs"].Visible := MainGui["MondoSecsText"].Visible := (MondoAction = "Buff")
	MainGui["MondoLootText"].Visible := MainGui["MondoLootDirection"].Visible := MainGui["MLDLeft"].Visible := MainGui["MLDRight"].Visible := (MondoAction = "Kill")
	IniWrite MondoAction, "settings\dm_config.ini", "Collect", "MondoAction"
}
dm_MondoLootDirection(GuiCtrl, *){
	global MondoLootDirection
	static val := ["Left", "Right", "Random", "Ignore"], l := val.Length

	i := (MondoLootDirection = "Left") ? 1 : (MondoLootDirection = "Right") ? 2 : (MondoLootDirection = "Random") ? 3 : 4

	MainGui["MondoLootDirection"].Text := MondoLootDirection := val[(GuiCtrl.Name = "MLDRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite MondoLootDirection, "settings\dm_config.ini", "Collect", "MondoLootDirection"
}
dm_AntPassAction(GuiCtrl, *){
	global AntPassAction
	static val := ["Pass", "Challenge"], l := val.Length

	i := (AntPassAction = "Pass") ? 1 : 2

	MainGui["AntPassAction"].Text := AntPassAction := val[(GuiCtrl.Name = "APARight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite AntPassAction, "settings\dm_config.ini", "Collect", "AntPassAction"
}
dm_AntPassBuyCheck(*){
	global
	AntPassBuyCheck := MainGui["AntPassBuyCheck"].Value
	IniWrite AntPassBuyCheck, "settings\dm_config.ini", "Collect", "AntPassBuyCheck"
	if AntPassBuyCheck
		msgbox "
		(
		This option will make the macro buy Ant Passes with Tickets when:
		 1. You have no Ant Passes in your inventory.
		 2. The Free Ant Pass Dispenser is under cooldown.
		 3. You have a quest that requires you to kill ants.
		)", "Ant Pass", "Owner" MainGui.Hwnd
}
dm_BlenderIndexOption(*) {
	global BlenderIndexOption, BlenderIndex
	BlenderIndexOption := MainGui["BlenderIndexOption"].Value
	if (BlenderIndexOption)
		MainGui["BlenderIndex"].Enabled := 0
	else
		MainGui["BlenderIndex"].Enabled := 1
}
dm_setBlenderData(GuiCtrl, *){
	global
	local i := SubStr(GuiCtrl.Name, -1)
	static uiList := ["BlenderItem", "BlenderLeft", "BlenderRight", "BlenderAddSlot", "BlenderAmountText", "BlenderAmount"
		, "BlenderAmountNum", "BlenderRepeatText", "BlenderIndexOption", "BlenderIndexNum", "BlenderIndex"
		, "blenderline1", "blendertitle1", "blenderline2", "blenderline3", "blenderline4"]

	if (BlenderItem%i% = "None") {
		BlenderaddIndex := i, BlenderAdd := i
		loop 3 {
			MainGui["BlenderAdd" A_Index].Visible := 0
			MainGui["BlenderData" A_Index].Visible := 0
			MainGui["BlenderItem" A_Index "Picture"].Visible := 0
		}

		MainGui["BlenderAmount"].Value := BlenderAmount%i%
		MainGui["BlenderIndex"].Value := ((BlenderIndex%i% != "Infinite" && BlenderIndex%i% != "∞") ? BlenderIndex%i% : 1)
		ba_AddBlenderItemButton()
		MainGui["BlenderIndexOption"].Value := 0
		MainGui["BlenderIndex"].Enabled := 1
		MainGui["BlenderAddSlot"].Text := "Add to Slot " BlenderaddIndex

		For ui in uiList
			MainGui[ui].Visible := 1
	} else {
		BlenderItem%i% := "None", BlenderAmount%i% := 0, BlenderIndex%i% := 1, BlenderTime%i% := 0

		IniWrite "None", "settings\dm_config.ini", "Blender", "BlenderItem" i
		IniWrite 0, "settings\dm_config.ini", "Blender", "BlenderAmount" i
		IniWrite 1, "settings\dm_config.ini", "Blender", "BlenderIndex" i
		IniWrite 0, "settings\dm_config.ini", "Blender", "BlenderTime" i

		MainGui["BlenderAdd" i].Text := ((BlenderItem%i% = "None" || BlenderItem%i% = "") ? "Add" : "Clear")
		MainGui["BlenderData" i].Text := "(" BlenderAmount%i% ") [" ((BlenderIndex%i% = "Infinite") ? "∞" : BlenderIndex%i%) "]"

		MainGui["BlenderItem" i "Picture"].Value := ""
	}
}
ba_AddBlenderItemButton(GuiCtrl?, *){
	global AddBlenderItem, BlenderAdd, hBitmapsSB
	static items := ["RedExtract", "BlueExtract", "Enzymes", "Oil", "Glue", "TropicalDrink", "Gumdrops"
		, "MoonCharms", "Glitter", "StarJelly", "PurplePotion", "SoftWax", "HardWax", "SwirledWax"
		, "CausticWax", "FieldDice", "SmoothDice", "LoadedDice", "SuperSmoothie", "Turpentine"], i := 0, h := 0

	if (h != BlenderAdd)
		i := 0, h := BlenderAdd
	i := Mod(items.Length + i + (IsSet(GuiCtrl) ? ((GuiCtrl.Name = "BlenderLeft") ? -1 : 1) : 0), items.Length), AddBlenderItem := items[i+1]
	SetImage(MainGui["BlenderItem"].Hwnd, hBitmapsSB[AddBlenderItem])
}
ba_AddBlenderItem(*){
	global
	local BlenderIndex, BlenderAmount, BlenderIndexOption, BlenderIndex
	static uiList := ["BlenderItem", "BlenderLeft", "BlenderRight", "BlenderAddSlot", "BlenderAmountText", "BlenderAmount"
		, "BlenderAmountNum", "BlenderRepeatText", "BlenderIndexOption", "BlenderIndex", "BlenderIndexNum"
		, "blenderline1", "blenderline2", "blenderline3", "blenderline4", "blendertitle1"]

	BlenderIndex := MainGui["BlenderIndex"].Value
	BlenderAmount := MainGui["BlenderAmount"].Value
	BlenderIndexOption := MainGui["BlenderIndexOption"].Value
	BlenderIndex := ((BlenderIndexOption) ? "Infinite" : BlenderIndex)

	IniWrite (BlenderItem%BlenderaddIndex% := AddBlenderItem), "settings\dm_config.ini", "Blender", "BlenderItem" BlenderaddIndex
	IniWrite (BlenderIndex%BlenderaddIndex% := BlenderIndex), "settings\dm_config.ini", "Blender", "BlenderIndex" BlenderaddIndex
	IniWrite (BlenderAmount%BlenderaddIndex% := BlenderAmount), "settings\dm_config.ini", "Blender", "BlenderAmount" BlenderaddIndex

	MainGui["BlenderItem" BlenderaddIndex "Picture"].Value := hBitmapsSB[BlenderItem%BlenderaddIndex%] ? ("HBITMAP:*" hBitmapsSB[BlenderItem%BlenderaddIndex%]) : ""
	MainGui["BlenderData" BlenderaddIndex].Text := "(" BlenderAmount%BlenderaddIndex% ") [" ((BlenderIndex%BlenderaddIndex% = "Infinite") ? "∞" : BlenderIndex%BlenderaddIndex%) "]"
	MainGui["BlenderAdd" BlenderaddIndex].Text := ((AddBlenderItem = "None" || AddBlenderItem = "") ? "Add" : "Clear")

	For ui in uiList
		MainGui[ui].Visible := 0
	loop 3 {
		MainGui["BlenderAdd" A_Index].Visible := 1
		MainGui["BlenderData" A_Index].Visible := 1
		MainGui["BlenderItem" A_Index "Picture"].Visible := 1
	}
	BlenderAdd := 0
}
; is it Beesmas? Natro Macro keeps the answer in a file on the internet: "1" or "0". Without that file the macro has to know by itself:
; it goes by the last answer for three weeks, and after that by the time of the year. When it is wrong nothing is lost but a few walks to
; machines that aren't there, less and less often (claim_times.ahk)
dm_BeesmasAsk()
{
	if (EnableBeesmasTime > nowUnix()) ; switched on by hand, or a Beesmas quest was handed in lately
		return dm_EnableBeesmas(1)
	try AsyncHttpRequest("GET", "https://raw.githubusercontent.com/NatroTeam/.github/main/data/beesmas.txt?" nowUnix()//3600, dm_BeesmasHandler
		, Map("accept", "application/vnd.github.v3.raw", "X-GitHub-Api-Version", "2022-11-28"))
	catch
		dm_EnableBeesmas(dm_BeesmasGuess())
}
dm_BeesmasHandler(req, *)
{
	global BeesmasAnswer, BeesmasAnswerTime
	if (req.readyState != 4)
		return
	answer := ""
	try (req.status = 200) && answer := Trim(req.responseText, " `t`r`n")
	if (answer = "0" || answer = "1")
	{
		BeesmasAnswer := Integer(answer), BeesmasAnswerTime := nowUnix()
		IniWrite BeesmasAnswer, "settings\dm_config.ini", "Settings", "BeesmasAnswer"
		IniWrite BeesmasAnswerTime, "settings\dm_config.ini", "Settings", "BeesmasAnswerTime"
		dm_EnableBeesmas(BeesmasAnswer)
	}
	else
		dm_EnableBeesmas(dm_BeesmasGuess())
}
dm_BeesmasGuess() => (nowUnix() - BeesmasAnswerTime < 21*86400) ? BeesmasAnswer : (A_MM = 12 && A_DD >= 15) || A_MM = 1
BeesmasActiveFail(*){
	if MsgBox('
		(
		Could not fetch Beesmas data from GitHub!
		To enable Beesmas features automatically, make sure you have a working internet connection and then reload the macro!
		
		If you would like to enable Beesmas manually, select "Yes". This will open a menu where you can specifiy the amount of days you would like to manually enable beesmas for.
		)', "Error", 0x1134 " Owner" MainGui.Hwnd) != "Yes"
			return
	loop {
		input := InputBox("How many days would you like to enable beesmas for?`r`n1 = 1 day`r`n7 = 1 week`r`n14 = 2 weeks`r`n...`r`nMake sure to round the days up.", "Manual Beesmas Enable", "T30")
		if (input.Result != "OK")
			return
		if (input.Value > 0 && input.Value < 90){
			global EnableBeesmasTime := nowUnix()+Round(input.Value)*86400
			IniWrite EnableBeesmasTime, "settings\dm_config.ini", "Settings", "EnableBeesmasTime" ; divied by seconds in a day (result is now unix in days)
			dm_EnableBeesmas(1)
			return Msgbox("Success! Beesmas is manually enabled for " Round(input.Value) " days.", "Manual Beesmas Enable", "Iconi")
		}
		if (input.Value > 90) {
			if MsgBox("You set the value to be higher than 90, which could be unnecessary. Make sure to set the value according to the beesmas timer on the right of the screen.",  "Manual Beesmas Enable", "IconX 0x5") == "Cancel"
				return
		}
		else if MsgBox("That input doesn't seem right, make sure you're entering a number between 1 and 90.",  "Manual Beesmas Enable", "IconX 0x5") == "Cancel"
			return
	}
}
dm_EnableBeesmas(toggle){
	global beesmasActive
	static controls := ["BeesmasGatherInterruptCheck","StockingsCheck","WreathCheck","FeastCheck","RBPDelevelCheck","GingerbreadCheck","SnowMachineCheck","CandlesCheck","WinterMemoryMatchCheck","SamovarCheck","LidArtCheck","GummyBeaconCheck"]
	MainGui["BeesmasFailImage"].Value := ""
	if (!!toggle = beesmasActive)
		return
	if toggle {
		beesmasActive := 1

		MainGui["BeesmasGroupBox"].Text := "Beesmas (Active)"

		for ctrl in controls
			MainGui[ctrl].Enabled := MacroState ? 0 : 1, MainGui[ctrl].Value := %ctrl%

		sprinklerImages.Push("saturatorWS")
	}
	else {
		beesmasActive := 0
		MainGui["BeesmasGroupBox"].Text := "Beesmas (Inactive)"
		for ctrl in controls
			MainGui[ctrl].Enabled := 0
	}
}
dm_NightMemoryMatchCheck(*){
	global NightMemoryMatchCheck
	PostSubmacroMessage("background", 0x5554, 7, NightMemoryMatchCheck := MainGui["NightMemoryMatchCheck"].Value)
	IniWrite NightMemoryMatchCheck, "settings\dm_config.ini", "Collect", "NightMemoryMatchCheck"
	if (NightMemoryMatchCheck = 1)
		MsgBox "The night memory match path is heavily affected by lag and haste! This is because there are no good anchor points to align to. It works best at standard movespeeds and without haste. If it doesn't work for you, we recommend disabling it.", "Night Memory Match", 0x1030 " Owner" MainGui.Hwnd
}
dm_MemoryMatchOptions(*){
	global MMGui, MicroConverterMatchIgnore, SunflowerSeedMatchIgnore, JellyBeanMatchIgnore, RoyalJellyMatchIgnore, TicketMatchIgnore
		, CyanTrimMatchIgnore, OilMatchIgnore, StrawberryMatchIgnore, CoconutMatchIgnore, TropicalDrinkMatchIgnore, RedExtractMatchIgnore
		, MagicBeanMatchIgnore, PineappleMatchIgnore, StarJellyMatchIgnore, EnzymeMatchIgnore, BlueExtractMatchIgnore, GumdropMatchIgnore
		, FieldDiceMatchIgnore, MoonCharmMatchIgnore, BlueberryMatchIgnore, GlitterMatchIgnore, StingerMatchIgnore, TreatMatchIgnore, GlueMatchIgnore
		, CloudVialMatchIgnore, SoftWaxMatchIgnore, HardWaxMatchIgnore, SwirledWaxMatchIgnore, NightBellMatchIgnore, HoneysuckleMatchIgnore
		, SuperSmoothieMatchIgnore, SmoothDiceMatchIgnore, NeonberryMatchIgnore, GingerbreadMatchIgnore
		, SilverEggMatchIgnore, GoldEggMatchIgnore, DiamondEggMatchIgnore
	local MatchIgnoreGui := ""

	GuiClose(*){
		if (IsSet(MMGui) && IsObject(MMGui))
			MMGui.Destroy(), MMGui := ""
	}
	GuiClose()

	MMGui := UiGui("+AlwaysOnTop -MinimizeBox +Owner" MainGui.Hwnd, "Memory Match Options")
	MMGui.OnEvent("Close", GuiClose)
	MMGui.SetFont("s8 cDefault Norm", "Tahoma")
	MMGui.Add("Text", "x6 y6 w360 Center Section", "
	(
	Enable the option below to stop gathering when a Memory Match is ready.
	Night Memory Match will always interrupt gathering, even if this option is disabled, so that it jumps on the Moons during nighttime.
	)")
	(GuiCtrl := MMGui.Add("CheckBox", "x122 y+3 vMemoryMatchInterruptCheck Checked" MemoryMatchInterruptCheck, "Allow Gather Interrupt")).Section := "Collect", GuiCtrl.OnEvent("Click", dm_saveConfig)
	TextCtrl := MMGui.Add("Text", "x6 y+8 w360 Center Section", "
	(
	Pick the items you do NOT want to match in Memory Match games below!
	The macro will IGNORE these items and look for every other item.
	Rare items like Mythic Egg that aren't on this list will always be looked for.
	Click on the item names to configure settings for each Memory Match!
	)")
	for item, data in MemoryMatch {
		MMGui.Add("CheckBox", "xs+" 8+(A_Index-1)//13*120 " ys+" 57+Mod(A_Index-1,13)*16 " w13 h13 v" item " Check3 Checked" ((%item%MatchIgnore = 0) ? 0 : (%item%MatchIgnore = data.games) ? 1 : -1)).OnEvent("Click", MatchIgnoreCheck)
		MMGui.Add("Button", "x+2 yp-1 w" Round(TextExtent(data.name, TextCtrl)/UiGui.S)+10 " h15 v" item "Button", data.name).OnEvent("Click", MatchIgnoreButton)
	}
	MMGui.Show("w360 h330")

	MatchIgnoreCheck(GuiCtrl, *) {
		item := GuiCtrl.Name, %item%MatchIgnore := (GuiCtrl.Value := (%item%MatchIgnore = 0)) ? MemoryMatch[item].games : 0
		if (IsObject(MatchIgnoreGui) && (MatchIgnoreGui.Item = item))
			for ctrl in MatchIgnoreGui
				if (ctrl.Type = "CheckBox")
					ctrl.Value := (%item%MatchIgnore & MemoryMatchGames[ctrl.Name].bit > 0)
		IniWrite %item%MatchIgnore, "settings\dm_config.ini", "Collect", item "MatchIgnore"
	}

	MatchIgnoreButton(GuiCtrl, *) {
		item := StrReplace(GuiCtrl.Name, "Button")
		if IsObject(MatchIgnoreGui) {
			prevItem := MatchIgnoreGui.Item
			MatchIgnoreGui.Destroy(), MatchIgnoreGui := ""
			if (item = prevItem)
				return
		}

		(MatchIgnoreGui := UiGui("+AlwaysOnTop -MinimizeBox +Owner" MMGui.Hwnd, "Ignore " MemoryMatch[item].name)).Item := item
		MatchIgnoreGui.OnEvent("Close", (*) => (MatchIgnoreGui.Destroy(), MatchIgnoreGui := ""))
		MatchIgnoreGui.SetFont("s8 cDefault Norm", "Tahoma")
		for game in ["Normal", "Mega", "Night", "Extreme", "Winter"]
			bit := MemoryMatchGames[game].bit, MatchIgnoreGui.Add("CheckBox", "x+1 y36 v" game " Disabled" (MemoryMatch[item].games & bit = 0) " Checked" (%item%MatchIgnore & bit > 0), game).OnEvent("Click", MatchIgnoreGameCheck)
		MatchIgnoreGui.Add("Text", "x6 y4 w275 Center", "Choose the Memory Match games you want to ignore " MemoryMatch[item].name " for:")
		WinGetPos(&x, &y, , , GuiCtrl)
		MatchIgnoreGui.Show("x" x-112 " y" y-82 " w275 h44")

		MatchIgnoreGameCheck(GuiCtrl, *) {
			bit := MemoryMatchGames[GuiCtrl.Name].bit, %item%MatchIgnore := (GuiCtrl.Value = 0) ? (%item%MatchIgnore & ~bit) : (%item%MatchIgnore | bit)
			MMGui[item].Value := (%item%MatchIgnore = 0) ? 0 : (%item%MatchIgnore = MemoryMatch[item].games) ? 1 : -1
			IniWrite %item%MatchIgnore, "settings\dm_config.ini", "Collect", item "MatchIgnore"
		}
	}
}
;kill
dm_BugrunCheck(*){
	global
	local ctrl
	static ctrlList := ["BugrunInterruptCheck", "BugrunLadybugsCheck", "BugrunRhinoBeetlesCheck", "BugrunSpiderCheck", "BugrunMantisCheck", "BugrunScorpionsCheck", "BugrunWerewolfCheck"
		, "BugrunLadybugsLoot", "BugrunRhinoBeetlesLoot", "BugrunSpiderLoot", "BugrunMantisLoot", "BugrunScorpionsLoot", "BugrunWerewolfLoot"]

	for ctrl in ctrlList {
		MainGui[ctrl].Value := %ctrl% := MainGui["BugrunCheck"].Value
		IniWrite %ctrl%, "settings\dm_config.ini", "Collect", ctrl
	}
}
dm_MonsterRespawnTime(GuiCtrl, *){
	global MonsterRespawnTime
	p := EditGetCurrentCol(GuiCtrl)
	NewMonsterRespawnTime := GuiCtrl.Value

	if (IsInteger(NewMonsterRespawnTime) && (NewMonsterRespawnTime > 40)) ; integer and more than 40
	{
		GuiCtrl.Value := MonsterRespawnTime
		SendMessage 0xB1, p-2, p-2, GuiCtrl
		dm_ShowErrorBalloonTip(GuiCtrl, "Unacceptable Number", "You cannot enter a number above 40!")
	}
	else
	{
		MonsterRespawnTime := NewMonsterRespawnTime
		IniWrite MonsterRespawnTime, "settings\dm_config.ini", "Collect", "MonsterRespawnTime"
	}
}
dm_MonsterRespawnTimeHelp(*){ ; monster respawn time information
	MsgBox "
	(
	DESCRIPTION:
	Enter the sum of all of your Monster Respawn Time buffs here. These can come from:
	- Gifted Vicious Bee (-15%)
	- Stick Bug Amulet (up to -10%)
	- Icicles Beequip (-1% to -5%)

	EXAMPLE:
	I have a Gifted Vicious Bee (-15%), a Stick Bug Amulet with -8% Monster Respawn Time, and 2 Icicles Beequips with -2% Monster Respawn Time each.
	I will enter '27' in the input box.
	)", "Monster Respawn Time", 0x40000
}
dm_saveStingers(*){
	global
	static fields := ["Pepper","MountainTop","Rose","Cactus","Spider","Clover"]
	local field
	IniWrite (StingerCheck := MainGui["StingerCheck"].Value), "settings\dm_config.ini", "Collect", "StingerCheck"
	for field in fields
		MainGui["Stinger" field "Check"].Enabled := StingerCheck
	MainGui["StingerDailyBonusCheck"].Enabled := StingerCheck
}
dm_BossConfigHelp(*){ ; monster respawn time information
	MsgBox "
	(
	DESCRIPTION:
	The Bosses menu allows for you to customize whether to wait for baby love, to keep your old amulet or keep it on the screen for manual input and to configure the health and time interval for Snail and chick.

	Baby Love:
	The baby love option will allow for the macro to wait a certain amount of time to try to get a baby love token to increase loot luck. This option is only for king beetle and tunnel bear.

	Boss Amulet options:
	Enabling the checkbox will allow for the macro to automatically keep your old amulet so that you don't lose your perfect amulet.
	Unchecking this box will allow for the amulet prompt to stay on screen for manual input whether to keep or replace.
	The only bosses with this feature are Stump Snail and King beetle

	Boss health/time settings:
	Enter the boss's health in the text box.
	The health needs to be written in without commas separating the health and it will automatically be converted into a percentage.
	As for the time, the time options are in 5,10,15 minutes with another option being the kill option.
	The Kill option will basically attack the boss until the boss dies or if you die.
	The only bosses with this feature are Stump Snail and Commando Chick.
	)", "Boss configuration", 0x40000
}
dm_saveAmulet(GuiCtrl, *){
	global
	MainGui[GuiCtrl.Name "Text"].Text := ((%GuiCtrl.Name% := GuiCtrl.Value) = 1) ? " Keep Old" : "Do Nothing"
	IniWrite GuiCtrl.Value, "settings\dm_config.ini", "Collect", GuiCtrl.Name
}
dm_setSnailHealth(GuiCtrl, *)
{
	global InputSnailHealth
	p := EditGetCurrentCol(GuiCtrl)
	inputHP := MainGui["SnailHealthEdit"].Value

	if (IsInteger(inputHP) && (inputHP > 30000000)) ; invalid HP
	{
		MainGui["SnailHealthEdit"].Value := Round(30000000*InputSnailHealth/100)
		SendMessage 0xB1, p-2, p-2, GuiCtrl
		dm_ShowErrorBalloonTip(GuiCtrl, "Unacceptable Number", "You cannot enter a number above 30M!")
	}
	else
	{
		InputSnailHealth := Round(((inputHP || 0) / 30000000) * 100, 2)
		MainGui["SnailHealthText"].Opt("+c" Format("0x{1:02x}{2:02x}{3:02x}", Round(Min(3*(100-InputSnailHealth), 150)), Round(Min(3*InputSnailHealth, 150)), 0) " +Redraw")
		MainGui["SnailHealthText"].Text := InputSnailHealth "%"
		IniWrite InputSnailHealth, "settings\dm_config.ini", "Collect", "InputSnailHealth"
	}
}
dm_setChickHealth(GuiCtrl, *)
{
	global InputChickHealth, CommandoChickHealth

	inputHP := MainGui["ChickHealthEdit"].Value
	ChickLevel := MainGui["ChickLevel"].Value
	MaxHealth := CommandoChickHealth.Has(ChickLevel) ? CommandoChickHealth[ChickLevel] : 10000000

	if (GuiCtrl.Name = "ChickHealthEdit")
	{
		if (IsInteger(inputHP) && (inputHP > MaxHealth))
		{
			p := EditGetCurrentCol(GuiCtrl)
			GuiCtrl.Value := MaxHealth
			SendMessage 0xB1, p-2, p-2, GuiCtrl
			dm_ShowErrorBalloonTip(GuiCtrl, "Unacceptable Number", "You cannot enter a number above " MaxHealth " for this level!")
		}
	}
	else if (inputHP > MaxHealth)
		MainGui["ChickHealthEdit"].Value := (inputHP := MaxHealth)
	MainGui["ChickLevelText"].Text := ChickLevel

	InputChickHealth := Round(Min(100, ((inputHP || 0) / (CommandoChickHealth.Has(ChickLevel) ? CommandoChickHealth[ChickLevel] : 10000000)) * 100), 2)
	MainGui["ChickHealthText"].Opt("+c" Format("0x{1:02x}{2:02x}{3:02x}", Round(Min(3*(100-InputChickHealth), 150)), Round(Min(3*InputChickHealth, 150)), 0) " +Redraw")
	MainGui["ChickHealthText"].Text := InputChickHealth "%"
	IniWrite ChickLevel, "settings\dm_config.ini", "Collect", "ChickLevel"
	IniWrite InputChickHealth, "settings\dm_config.ini", "Collect", "InputChickHealth"
}
dm_SnailTime(*){
	global SnailTime
	static arr := [5,10,15,"Kill"]
	SnailTimeUpDown := MainGui["SnailTimeUpDown"].Value
	MainGui["SnailTimeText"].Text := ((SnailTime := arr[SnailTimeUpDown]) = "Kill") ? SnailTime : SnailTime "m"
	IniWrite SnailTime, "settings\dm_config.ini", "Collect", "SnailTime"
}
dm_ChickTime(*){
	global ChickTime
	static arr := [5,10,15,"Kill"]
	ChickTimeUpDown := MainGui["ChickTimeUpDown"].Value
	MainGui["ChickTimeText"].Text := ((ChickTime := arr[ChickTimeUpDown]) = "Kill") ? ChickTime : ChickTime "m"
	IniWrite ChickTime, "settings\dm_config.ini", "Collect", "ChickTime"
}
