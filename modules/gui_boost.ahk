/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; BOOST TAB
; ------------------------
dm_FieldBooster(GuiCtrl?, *){
	global
	static val := ["None", "Blue", "Red", "Mountain"]
	local i, l, index, n, j, arr := []

	switch IsSet(GuiCtrl) ? GuiCtrl.Name : "", 0
	{
		case "FB2Left", "FB2Right":
		index := 2
		case "FB3Left", "FB3Right":
		index := 3
		default:
		index := 1
	}

	for k,v in val
	{
		if (k > 1)
			Loop (index - 1)
				if (v = FieldBooster%A_Index%)
					continue 2
		arr.Push(v)
	}
	l := arr.Length

	switch FieldBooster%index%, 0
	{
		case arr[1]:
		i := 1
		case arr[2]:
		i := 2
		case arr[3]:
		i := 3
		default:
		i := l
	}

	MainGui["FieldBooster" index].Text := (FieldBooster%index% := arr[IsSet(GuiCtrl) ? ((GuiCtrl.Name = "FB" index "Right") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)) : i])

	Loop 3 {
		n := A_Index
		Loop (n - 1) {
			if (FieldBooster%n% = FieldBooster%A_Index%) {
				MainGui["FieldBooster" n].Text := FieldBooster%n% := "None"
				if IsSet(GuiCtrl)
					IniWrite FieldBooster%n%, "settings\dm_config.ini", "Boost", "FieldBooster" n
			}
		}
		if (FieldBooster%n% = "None") {
			Loop (3 - n) {
				j := n + A_Index
				MainGui["FB" j "Left"].Enabled := 0
				MainGui["FB" j "Right"].Enabled := 0
				if (FieldBooster%j% != "None") {
					MainGui["FieldBooster" j].Text := FieldBooster%j% := "None"
					if IsSet(GuiCtrl)
						IniWrite FieldBooster%j%, "settings\dm_config.ini", "Boost", "FieldBooster" j
				}
			}
			break
		} else if (n < 3) {
			j := n + 1
			MainGui["FB" j "Left"].Enabled := 1
			MainGui["FB" j "Right"].Enabled := 1
		}
	}

	if IsSet(GuiCtrl)
		IniWrite FieldBooster%index%, "settings\dm_config.ini", "Boost", "FieldBooster" index
}
dm_FieldBoosterMins(*){
	global FieldBoosterMins
	MainGui["FieldBoosterMins"].Text := FieldBoosterMins := MainGui["FieldBoosterMinsUpDown"].Value * 5
	IniWrite FieldBoosterMins, "settings\dm_config.ini", "Boost", "FieldBoosterMins"
}
dm_HotbarWhile(GuiCtrl?, *){
	global HotbarWhile2, HotbarWhile3, HotbarWhile4, HotbarWhile5, HotbarWhile6, HotbarWhile7
		, HotbarTime2, HotbarTime3, HotbarTime4, HotbarTime5, HotbarTime6, HotbarTime7
		, HotbarMax2, HotbarMax3, HotbarMax4, HotbarMax5, HotbarMax6, HotbarMax7
		, hHB2, hHB3, hHB4, hHB5, hHB6, hHB7
		, PFieldBoosted, hotbarwhilelist, beesmasActive, MainGui

	Loop 6 {
		i := A_Index + 1
		if (!IsSet(GuiCtrl) || (GuiCtrl.Name = "HotbarWhile" i)) {
			HotbarWhile%i% := MainGui["HotbarWhile" i].Text
			switch HotbarWhile%i%, 0
			{
				case "microconverter":
				MainGui["HBText" i].Text := PFieldBoosted ? "@ Boosted" : "@ Full Pack"
				MainGui["HotbarTime" i].Visible := 0
				MainGui["HBTimeText" i].Visible := 0
				MainGui["HBConditionText" i].Visible := 0
				MainGui["HotbarMax" i].Visible := 0
				MainGui["HBText" i].Visible := 1

				case "whirligig":
				MainGui["HBText" i].Text := PFieldBoosted ? "@ Boosted" : "@ Hive Return"
				MainGui["HotbarTime" i].Visible := 0
				MainGui["HBTimeText" i].Visible := 0
				MainGui["HBConditionText" i].Visible := 0
				MainGui["HotbarMax" i].Visible := 0
				MainGui["HBText" i].Visible := 1

				case "enzymes":
				MainGui["HBText" i].Text := PFieldBoosted ? "@ Boosted" : "@ Converting Balloon"
				MainGui["HotbarTime" i].Visible := 0
				MainGui["HBTimeText" i].Visible := 0
				MainGui["HBConditionText" i].Visible := 0
				MainGui["HotbarMax" i].Visible := 0
				MainGui["HBText" i].Visible := 1

				case "glitter":
				MainGui["HBText" i].Text := "@ Boosted"
				MainGui["HotbarTime" i].Visible := 0
				MainGui["HBTimeText" i].Visible := 0
				MainGui["HBConditionText" i].Visible := 0
				MainGui["HotbarMax" i].Visible := 0
				MainGui["HBText" i].Visible := 1

				case "snowflake":
				if (beesmasActive = 0)
				{
					if IsSet(GuiCtrl)
					{
						MsgBox "This option is only available during Beesmas!", "Snowflake", 0x1030
						HotbarWhile%i% := "Never"
						MainGui["HotbarWhile" i].Text := "Never"
						MainGui["HotbarTime" i].Visible := 0
						MainGui["HBTimeText" i].Visible := 0
						MainGui["HBConditionText" i].Visible := 0
						MainGui["HotbarMax" i].Visible := 0
						MainGui["HBText" i].Visible := 0
					}
				}
				else
				{
					HotbarMax%i% := MainGui["HotbarMax" i].Value
					HotbarTime%i% := MainGui["HotbarTime" i].Value
					MainGui["HBConditionText" i].Text := "Until: " HotbarMax%i% "%"
					MainGui["HBTimeText" i].Text := hmsFromSeconds(HotbarTime%i%)
					MainGui["HBText" i].Visible := 0
					MainGui["HotbarTime" i].Visible := 1
					MainGui["HBTimeText" i].Visible := 1
					MainGui["HBConditionText" i].Visible := 1
					MainGui["HotbarMax" i].Visible := 1
				}

				case "never":
				MainGui["HotbarTime" i].Visible := 0
				MainGui["HBTimeText" i].Visible := 0
				MainGui["HBConditionText" i].Visible := 0
				MainGui["HotbarMax" i].Visible := 0
				MainGui["HBText" i].Visible := 0

				default:
				HotbarTime%i% := MainGui["HotbarTime" i].Value
				MainGui["HBTimeText" i].Text := hmsFromSeconds(HotbarTime%i%)
				MainGui["HBConditionText" i].Visible := 0
				MainGui["HotbarMax" i].Visible := 0
				MainGui["HBText" i].Visible := 0
				MainGui["HotbarTime" i].Visible := 1
				MainGui["HBTimeText" i].Visible := 1
			}
			IniWrite HotbarWhile%i%, "settings\dm_config.ini", "Boost", "HotbarWhile" i
		}
	}
}
dm_HotbarTimeUpDown(GuiCtrl, *){
	global
	local i := SubStr(GuiCtrl.Name, -1)
	HotbarTime%i% := MainGui["HotbarTime" i].Value
	MainGui["HBTimeText" i].Text := hmsFromSeconds(HotbarTime%i%)
	IniWrite HotbarTime%i%, "settings\dm_config.ini", "Boost", "HotbarTime" i
}
dm_HotbarEditTime(GuiCtrl, *){
	global HotbarTime2, HotbarTime3, HotbarTime4, HotbarTime5, HotbarTime6, HotbarTime7
	MainGui.Opt("+OwnDialogs")
	i := SubStr(GuiCtrl.Name, -1)
	time := InputBox("Enter the number of seconds (1-99999) to wait between each use of Hotbar " i ":", "Hotbar Slot Time", "T30").Value
	if (time ~= "i)^\d{1,5}$")
	{
		MainGui["HotbarTime" i].Value := HotbarTime%i% := time
		MainGui["HBTimeText" i].Text := hmsFromSeconds(HotbarTime%i%)
		IniWrite HotbarTime%i%, "settings\dm_config.ini", "Boost", "HotbarTime" i
	}
	else if (time != "")
		MsgBox "You must enter a valid number of seconds between 1 and 99999!", "Hotbar Slot Time", 0x40030 " T20"
}
dm_hotbarMaxUpDown(GuiCtrl, *){
	global
	local i := SubStr(GuiCtrl.Name, -1)
	MainGui["HBConditionText" i].Text := "Until: " GuiCtrl.Value "%"
	IniWrite (HotbarMax%i% := GuiCtrl.Value), "settings\dm_config.ini", "Boost", "HotbarMax" i
}
dm_ShrineIndexOption(*) {
	global ShrineIndexOption, ShrineIndex
	ShrineIndexOption := MainGui["ShrineIndexOption"].Value
	if(ShrineIndexOption)
		MainGui["ShrineIndex"].Enabled := 0
	else
		MainGui["ShrineIndex"].Enabled := 1
}
ba_setShrineData(GuiCtrl, *){
	global
	local i := SubStr(GuiCtrl.Name, -1)
	static uiList := ["ShrineItem", "ShrineLeft", "ShrineRight", "ShrineAddSlot", "ShrineAmountText", "ShrineAmount"
		, "ShrineAmountNum", "ShrineRepeatText", "ShrineIndexOption", "ShrineIndexNum", "ShrineIndex"
		, "shrineline1", "shrinetitle1", "shrineline2", "shrineline3", "shrineline4"]

	if (ShrineItem%i% = "None") {
		ShrineaddIndex := i, ShrineAdd := i
		loop 2 {
			MainGui["ShrineAdd" A_Index].Visible := 0
			MainGui["ShrineData" A_Index].Visible := 0
			MainGui["ShrineItem" A_Index "Picture"].Visible := 0
		}

		MainGui["ShrineAmount"].Value := ShrineAmount%i%
		MainGui["ShrineIndex"].Value := ((ShrineIndex%i% != "Infinite" && ShrineIndex%i% != "∞") ? ShrineIndex%i% : 1)
		ba_AddShrineItemButton()
		MainGui["ShrineIndexOption"].Value := 0
		MainGui["ShrineIndex"].Enabled := 1
		MainGui["ShrineAddSlot"].Text := "Add to Slot " shrineaddIndex

		For ui in uiList
			MainGui[ui].Visible := 1
	} else {
		ShrineItem%i% := "None", ShrineAmount%i% := 0, ShrineIndex%i% := 1

		IniWrite "None", "settings\dm_config.ini", "Shrine", "ShrineItem" i
		IniWrite 0, "settings\dm_config.ini", "Shrine", "ShrineAmount" i
		IniWrite 1, "settings\dm_config.ini", "Shrine", "ShrineIndex" i

		MainGui["ShrineAdd" i].Text := ((ShrineItem%i% = "None" || ShrineItem%i% = "") ? "Add" : "Clear")
		MainGui["ShrineData" i].Text := "(" ShrineAmount%i% ") [" ((ShrineIndex%i% = "Infinite") ? "∞" : ShrineIndex%i%) "]"

		MainGui["ShrineItem" i "Picture"].Value := ""
	}
}
ba_AddShrineItemButton(GuiCtrl?, *){
	global AddShrineItem, ShrineAdd, hBitmapsSB
	static items := ["RedExtract", "BlueExtract", "BlueBerry", "Pineapple", "StrawBerry"
		, "Sunflower", "Enzymes", "Oil", "Glue", "TropicalDrink", "Gumdrops", "MoonCharms"
		, "Glitter", "StarJelly", "PurplePotion", "CloudVial", "AntPass", "SoftWax"
		, "HardWax", "SwirledWax", "CausticWax", "FieldDice", "SmoothDice", "LoadedDice", "Turpentine"], i := 0, h := 0

	if (h != ShrineAdd)
		i := 0, h := ShrineAdd
	i := Mod(items.Length + i + (IsSet(GuiCtrl) ? ((GuiCtrl.Name = "ShrineLeft") ? -1 : 1) : 0), items.Length), AddShrineItem := items[i+1]
	SetImage(MainGui["ShrineItem"].Hwnd, hBitmapsSB[AddShrineItem])
}
ba_AddShrineItem(*){
	global
	local ShrineIndex, ShrineAmount, ShrineIndexOption, ShrineIndex
	static uiList := ["ShrineItem", "ShrineLeft", "ShrineRight", "ShrineAddSlot", "ShrineAmountText", "ShrineAmount"
		, "ShrineAmountNum", "ShrineRepeatText", "ShrineIndex", "ShrineIndexOption", "ShrineIndexNum", "ShrineIndex"
		, "shrineline1", "shrinetitle1", "shrineline2", "shrineline3", "shrineline4"]

	ShrineIndex := MainGui["ShrineIndex"].Value
	ShrineAmount := MainGui["ShrineAmount"].Value
	ShrineIndexOption := MainGui["ShrineIndexOption"].Value
	ShrineIndex := ((ShrineIndexOption) ? "Infinite" : ShrineIndex)

	IniWrite (ShrineItem%ShrineaddIndex% := AddShrineItem), "settings\dm_config.ini", "Shrine", "ShrineItem" ShrineaddIndex
	IniWrite (ShrineIndex%ShrineaddIndex% := ShrineIndex), "settings\dm_config.ini", "Shrine", "ShrineIndex" ShrineaddIndex
	IniWrite (ShrineAmount%ShrineaddIndex% := ShrineAmount), "settings\dm_config.ini", "Shrine", "ShrineAmount" ShrineaddIndex

	MainGui["ShrineItem" ShrineaddIndex "Picture"].Value := hBitmapsSB[ShrineItem%ShrineaddIndex%] ? ("HBITMAP:*" hBitmapsSB[ShrineItem%ShrineaddIndex%]) : ""
	MainGui["ShrineData" ShrineaddIndex].Text := "(" ShrineAmount%ShrineaddIndex% ") [" ((ShrineIndex%ShrineaddIndex% = "Infinite") ? "∞" : ShrineIndex%ShrineaddIndex%) "]"
	MainGui["ShrineAdd" ShrineaddIndex].Text := ((AddShrineItem = "None" || AddShrineItem = "") ? "Add" : "Clear")

	For ui in uiList
		MainGui[ui].Visible := 0
	loop 2 {
		MainGui["ShrineAdd" A_Index].Visible := 1
		MainGui["ShrineData" A_Index].Visible := 1
		MainGui["ShrineItem" A_Index "Picture"].Visible := 1
	}
	ShrineAdd := 0
}
dm_StickerStackCheck(*){
	global
	local c
	StickerStackCheck := MainGui["StickerStackCheck"].Value
	c := (StickerStackCheck = 1)
	MainGui["SSILeft"].Enabled := c
	MainGui["SSIRight"].Enabled := c
	MainGui["SSMLeft"].Enabled := c
	MainGui["SSMRight"].Enabled := c
	MainGui["StickerStackTimer"].Enabled := c
	MainGui["StickerStackItemHelp"].Enabled := c
	MainGui["StickerStackModeHelp"].Enabled := c
	MainGui["StickerStackSkinsHelp"].Enabled := c
	if (((c = 1) && InStr(StickerStackItem, "Sticker")) || (c = 0)) {
		MainGui["StickerStackHive"].Enabled := c
		MainGui["StickerStackCub"].Enabled := c
		MainGui["StickerStackVoucher"].Enabled := c
	}
	IniWrite StickerStackCheck, "settings\dm_config.ini", "Boost", "StickerStackCheck"
}
dm_StickerStackItem(GuiCtrl, *){
	global StickerStackItem
	static val := ["Tickets", "Sticker", "Sticker+Tickets"], l := val.Length

	if (StickerStackItem = "Tickets")
	{
		if (msgbox("Consider trading all of your valuable stickers to alternative account, to ensure that you do not lose any valuable stickers. Are you sure you want to use Stickers?", "Sticker Stack", 0x1034 " T60 Owner" MainGui.Hwnd) = "Yes")
			i := 1
		else
			return
	}
	else
		i := (StickerStackItem = "Sticker") ? 2 : 3

	MainGui["StickerStackItem"].Text := StickerStackItem := val[(GuiCtrl.Name = "SSIRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	MainGui["StickerStackHive"].Enabled := MainGui["StickerStackCub"].Enabled := MainGui["StickerStackVoucher"].Enabled := (InStr(StickerStackItem, "Sticker") > 0)
	IniWrite StickerStackItem, "settings\dm_config.ini", "Boost", "StickerStackItem"
}
dm_StickerStackMode(GuiCtrl?, *){
	global StickerStackMode

	if IsSet(GuiCtrl)
		StickerStackMode := (StickerStackMode != 1)

	if (StickerStackMode = 0) {
		MainGui["StickerStackModeText"].Move(, , 85*UiGui.S), MainGui["StickerStackModeText"].Redraw(), MainGui["StickerStackModeText"].Text := "Detect"
		MainGui["StickerStackTimer"].Visible := 0
	} else {
		MainGui["StickerStackModeText"].Move(, , 68*UiGui.S), MainGui["StickerStackModeText"].Redraw(), MainGui["StickerStackModeText"].Text := hmsFromSeconds(StickerStackTimer)
		MainGui["StickerStackTimer"].Visible := 1
	}

	IniWrite StickerStackMode, "settings\dm_config.ini", "Boost", "StickerStackMode"
}
dm_StickerStackTimer(*){
	global StickerStackTimer
	StickerStackTimer := MainGui["StickerStackTimer"].Value
	MainGui["StickerStackModeText"].Opt("-Redraw"), MainGui["StickerStackModeText"].Text := hmsFromSeconds(StickerStackTimer), MainGui["StickerStackModeText"].Opt("+Redraw")
	IniWrite StickerStackTimer, "settings\dm_config.ini", "Boost", "StickerStackTimer"
}
dm_StickerStackModeText(*){
	global StickerStackMode, StickerStackTimer
	if (StickerStackMode = 1) {
		if IsInteger(time := InputBox("Enter the number of seconds (900-86400) to wait between each use of the Sticker Stack:", "Sticker Stack Timer", "T60").Value)
		{
			if ((time >= 900) && (time <= 86400)) {
				MainGui["StickerStackTimer"].Value := StickerStackTimer := time
				MainGui["StickerStackModeText"].Text := hmsFromSeconds(StickerStackTimer)
				IniWrite StickerStackTimer, "settings\dm_config.ini", "Boost", "StickerStackTimer"
			} else {
				msgbox "You must enter an integer between 900 and 86400!", "Sticker Stack Timer", 0x40030 " T20"
			}
		} else {
			msgbox "You must enter an integer!", "Sticker Stack Timer", 0x40030 " T20"
		}
	}
}
dm_StickerStackSkins(GuiCtrl, *){
	global
	%GuiCtrl.Name% := GuiCtrl.Value
	if (%GuiCtrl.Name% = 1) {
		%GuiCtrl.Name% := GuiCtrl.Value := 0
		if (msgbox("You have enabled the use of " StrReplace(GuiCtrl.Name, "StickerStack") . (GuiCtrl.Name != "StickerStackVoucher" ? " Skins":"s") " on the Sticker Stack!`nAre you sure you want to enable this?", "WARNING!!", 0x40034 " T60") = "Yes")
			%GuiCtrl.Name% := GuiCtrl.Value := 1
	}
	IniWrite GuiCtrl.Value, "settings\dm_config.ini", "Boost", GuiCtrl.Name
}
dm_StickerStackItemHelp(*){
	msgbox "
	(
	Choose the item you prefer to use for activating the Sticker Stack!

	'Tickets' is the default option: it will use the 25 Tickets option to activate the boost.

	'Sticker' is an option if you want to stack your Stickers. It will always use your first Sticker if there is one, otherwise it will stop using the Sticker Stack.

	'Sticker+Tickets' is an option that uses all of your Stickers first, then uses your Tickets once you have run out of Stickers.
	)", "Sticker Stack Item", 0x40000 " T60"
}
dm_StickerStackModeHelp(*){
	msgbox "
	(
	Choose how long you want to wait between each Sticker Stack boost!

	'Detect' is the default option: it will detect the time each boost lasts and will go back to activate the Sticker Stack when it's over.

	The other option is a custom timer, you can set it to any value between 15 minutes and 24 hours, the macro will activate Sticker Stack at this time interval.

	NOTE: If you change from a custom timer to 'Detect', the macro will still use your custom timer for the time until your next visit to the Sticker Stack.
	)", "Sticker Stack Timer", 0x40000 " T60"
}
dm_StickerStackSkinsHelp(*){
	msgbox "
	(
	Choose which Stickers you want to stack on the Sticker Stack.

	If 'Hive' is checked, the macro will donate Hive Skins to the Sticker Stack after all normal Stickers have been used up. Otherwise, these will not be used.

	If 'Cub' is checked, the macro will donate Cub Skins to the Sticker Stack after all normal Stickers and Hive Skins (if enabled) have been used up. Otherwise, these will not be used.

	If 'Voucher' is checked, the macro will donate Vouchers to the Sticker Stack after all normal Stickers, Hive Skins, and Cubs (if enabled) have been used up. Otherwise, these will not be used.

	)", "Sticker Stack Skins", 0x40000 " T60"
}
dm_StickerPrinterCheck(*){
	global
	StickerPrinterCheck := MainGui["StickerPrinterCheck"].Value
	MainGui["SPELeft"].Enabled := MainGui["SPERight"].Enabled := (StickerPrinterCheck = 1)
	IniWrite StickerPrinterCheck, "settings\dm_config.ini", "Collect", "StickerPrinterCheck"
}
dm_StickerPrinterEgg(GuiCtrl, *){
	global StickerPrinterEgg
	static val := ["Basic", "Silver", "Gold", "Diamond", "Mythic"], l := val.Length

	switch StickerPrinterEgg, 0
	{
		case "Basic":
		i := 1
		case "Silver":
		i := 2
		case "Gold":
		i := 3
		case "Diamond":
		i := 4
		default:
		i := 5
	}

	MainGui["StickerPrinterEgg"].Text := StickerPrinterEgg := val[(GuiCtrl.Name = "SPERight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite StickerPrinterEgg, "settings\dm_config.ini", "Collect", "StickerPrinterEgg"
}
dm_BoostChaserCheck(*){
	global BoostChaserCheck, AutoFieldBoostActive
	IniWrite (BoostChaserCheck := MainGui["BoostChaserCheck"].Value), "settings\dm_config.ini", "Boost", "BoostChaserCheck"
	;disable AutoFieldBoost (mutually exclusive features)
	if (BoostChaserCheck = 1) {
		(IsSet(AFBGui) && IsObject(AFBGui)) && (AFBGui["AutoFieldBoostActive"].Value := AutoFieldBoostActive := 0)
		IniWrite 0, "settings\dm_config.ini", "Boost", "AutoFieldBoostActive"
		MainGui["AutoFieldBoostButton"].Text := "Auto Field Boost`n[OFF]"
	}
}
dm_BoostedFieldSelectButton(*){
	global
	local GuiCtrl
	GuiClose(*){
		if (IsSet(BoostedFieldSelectGui) && IsObject(BoostedFieldSelectGui))
			BoostedFieldSelectGui.Destroy(), BoostedFieldSelectGui := ""
	}
	GuiClose()
	BoostedFieldSelectGui := UiGui("+AlwaysOnTop -MinimizeBox +Owner" MainGui.Hwnd, "Select boosted gather fields")
	BoostedFieldSelectGui.OnEvent("Close", GuiClose)
	BoostedFieldSelectGui.Add("Text", "x9 y10", "
	(
	This option allows you to select which fields to gather in, if boosted.
	If the free field booster boosts a field that is not selected here,
	the macro will ignore it and continue with other tasks.
	)")
	BoostedFieldSelectGui.SetFont("Norm")
	BoostedFieldSelectGui.Add("Text", "x10 y54", "Blue")
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp-2 yp+18 vBlueFlowerBoosterCheck Checked" BlueFlowerBoosterCheck, "Blue Flower")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vBambooBoosterCheck Checked" BambooBoosterCheck, "Bamboo")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vPineTreeBoosterCheck Checked" PineTreeBoosterCheck, "Pine Tree")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vStumpBoosterCheck Checked" StumpBoosterCheck, "Stump")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)

	BoostedFieldSelectGui.Add("Text", "x10 y138", "Other")
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp-2 yp+18 vCoconutBoosterCheck Checked" CoconutBoosterCheck, "Coconut")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_coconutBoosterCheck)

	BoostedFieldSelectGui.Add("Text", "x134 y54", "Mountain top")
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp-2 yp+18 vDandelionBoosterCheck Checked" DandelionBoosterCheck, "Dandelion")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vSunflowerBoosterCheck Checked" SunflowerBoosterCheck, "Sunflower")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vCloverBoosterCheck Checked" CloverBoosterCheck, "Clover")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vSpiderBoosterCheck Checked" SpiderBoosterCheck, "Spider")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vPineappleBoosterCheck Checked" PineappleBoosterCheck, "Pineapple")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vCactusBoosterCheck Checked" CactusBoosterCheck, "Cactus")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vPumpkinBoosterCheck Checked" PumpkinBoosterCheck, "Pumpkin")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)

	BoostedFieldSelectGui.Add("Text", "x256 y54", "Red")
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp-2 yp+18 vMushroomBoosterCheck Checked" MushroomBoosterCheck, "Mushroom")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vStrawberryBoosterCheck Checked" StrawberryBoosterCheck, "Strawberry")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vRoseBoosterCheck Checked" RoseBoosterCheck, "Rose")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	(GuiCtrl := BoostedFieldSelectGui.Add("CheckBox", "xp yp+14 vPepperBoosterCheck Checked" PepperBoosterCheck, "Pepper")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	BoostedFieldSelectGui.Show("w335 h175")
}
dm_coconutBoosterCheck(*){
	global CoconutBoosterCheck, CoconutDisCheck, BoostChaserCheck
	BoostedFieldSelectGui.Opt("+OwnDialogs")
	IniWrite (CoconutBoosterCheck := BoostedFieldSelectGui["CoconutBoosterCheck"].Value), "settings\dm_config.ini", "Boost", "CoconutBoosterCheck"
	if(BoostChaserCheck && CoconutBoosterCheck) {
		MainGui["CoconutDisCheck"].Value := CoconutDisCheck := 1
		IniWrite 1, "settings\dm_config.ini", "Collect", "CoconutDisCheck"
		msgbox "Coconut Dispenser collection has been automatically enabled in the Collect Tab. This will allow the macro to boost and gather in coconut field every four hours.", "Coconut Dispenser Enabled!"
	}
}
dm_autoFieldBoostGui(*){
	global
	local GuiCtrl
	GuiClose(*){
		if (IsSet(AFBGui) && IsObject(AFBGui))
			AFBGui.Destroy(), AFBGui := ""
	}
	GuiClose()
	AFBGui := UiGui("+AlwaysOnTop -MinimizeBox +Owner" MainGui.Hwnd, "Auto Field Boost Settings")
	AFBGui.OnEvent("Close", GuiClose)
	AFBGui.SetFont("s8 cDefault Norm", "Tahoma")
	AFBGui.Add("CheckBox", "x5 y5 vAutoFieldBoostActive Checked" AutoFieldBoostActive, "Activate Automatic Field Boost for Gathering Field:").OnEvent("Click", dm_autoFieldBoostCheck)
	AFBGui.SetFont("w800 cBlue")
	AFBGui.Add("Text", "x270 y5 left vAFBcurrentField", currentField)
	AFBGui.SetFont("s8 cDefault Norm", "Tahoma")
	AFBGui.Add("Button", "x20 y22 w120 h15", "What does this do?").OnEvent("Click", dm_AFBHelpButton)
	AFBGui.Add("Text", "x5 y42 w355 h1 0x7")
	AFBGui.Add("Text", "x20 y48", "Re-Buff Field Boost Every:")
	(GuiCtrl := AFBGui.Add("DropDownList", "x147 y46 w45 h150 vAutoFieldBoostRefresh", [8,8.5,9,9.5,10,10.5,11,11.5,12,12.5,13,13.5,14,14.5,15])).Text := AutoFieldBoostRefresh
	GuiCtrl.Section := "Boost", GuiCtrl.OnEvent("Change", dm_saveConfig)
	AFBGui.Add("Text", "x195 y48", "Minutes")
	AFBGui.Add("Button", "x5 y48 w10 h15", "?").OnEvent("Click", dm_AFBRebuffHelpButton)
	AFBGui.Add("Text", "x20 y70 +BackgroundTrans", "Use")
	AFBGui.Add("Text", "x5 y86 w355 h1 0x7")
	AFBGui.SetFont("s10")
	AFBGui.Add("Button", "x5 y90 w10 h15", "?").OnEvent("Click", dm_AFBDiceEnableHelpButton)
	AFBGui.Add("CheckBox", "x20 y90 vAFBDiceEnable Checked" AFBDiceEnable, "Dice:").OnEvent("Click", dm_AFBDiceEnableCheck)
	AFBGui.Add("Button", "x5 y113 w10 h15", "?").OnEvent("Click", dm_AFBGlitterEnableHelpButton)
	AFBGui.Add("CheckBox", "x20 y113 vAFBGlitterEnable Checked" AFBGlitterEnable, "Glitter:").OnEvent("Click", dm_AFBGlitterEnableCheck)
	AFBGui.Add("Button", "x5 y136 w10 h15", "?").OnEvent("Click", dm_AFBFieldEnableHelpButton)
	(GuiCtrl := AFBGui.Add("CheckBox", "x20 y136 vAFBFieldEnable Checked" AFBFieldEnable, "Free Field Boosters")).Section := "Boost", GuiCtrl.OnEvent("Click", dm_saveConfig)
	AFBGui.SetFont("s8 cDefault Norm", "Tahoma")
	AFBGui.Add("Text", "x80 y70 +BackgroundTrans", "Hotbar Slot")
	(GuiCtrl := AFBGui.Add("DropDownList", "x80 y88 w50 h120 vAFBDiceHotbar Disabled" (!AFBDiceEnable), ["None",2,3,4,5,6,7])).Text := AFBDiceHotbar, GuiCtrl.Section := "Boost", GuiCtrl.OnEvent("Change", dm_saveConfig)
	(GuiCtrl := AFBGui.Add("DropDownList", "x80 y110 w50 h120 vAFBGlitterHotbar Disabled" (!AFBGlitterEnable), ["None",2,3,4,5,6,7])).Text := AFBGlitterHotbar, GuiCtrl.Section := "Boost", GuiCtrl.OnEvent("Change", dm_saveConfig)
	AFBGui.Add("Text", "x160 y73 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y83 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y93 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y103 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y113 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y123 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y133 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y143 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y153 +BackgroundTrans", "|")
	AFBGui.Add("Text", "x160 y163 +BackgroundTrans", "|")
	AFBGui.Add("Button", "x170 y70 w10 h15", "?").OnEvent("Click", dm_AFBDeactivationLimitsHelpButton)
	AFBGui.Add("Text", "x185 y70 cRED +BackgroundTrans", "DEACTIVATION LIMITS:")
	AFBGui.Add("Text", "x298 y42 +BackgroundTrans", "Reset Used:")
	AFBGui.Add("Button", "x318 y55 w40 h15", "Dice").OnEvent("Click", dm_resetUsedDice)
	AFBGui.Add("Button", "x318 y70 w40 h15", "Glitter").OnEvent("Click", dm_resetUsedGlitter)
	;AFBGui.Add("Text", "x155 y40 +BackgroundTrans", "Set Limits")
	AFBGui.Add("Button", "x170 y90 w10 h15", "?").OnEvent("Click", dm_AFBDiceLimitEnableHelpButton)
	(GuiCtrl := AFBGui.Add("DropDownList", "x185 y88 w50 h120 vAFBDiceLimitEnableSel Disabled" (!AFBDiceEnable), ["Limit", "None"])).Text := AFBDiceLimitEnable ? "Limit" : "None", GuiCtrl.OnEvent("Change", dm_AFBDiceLimitEnable)
	AFBGui.Add("Button", "x170 y113 w10 h15", "?").OnEvent("Click", dm_AFBGlitterLimitEnableHelpButton)
	(GuiCtrl := AFBGui.Add("DropDownList", "x185 y110 w50 h120 vAFBGlitterLimitEnableSel Disabled" (!AFBGlitterEnable), ["Limit", "None"])).Text := AFBGlitterLimitEnable ? "Limit" : "None", GuiCtrl.OnEvent("Change", dm_AFBGlitterLimitEnable)
	AFBGui.Add("Button", "x170 y156 w10 h15", "?").OnEvent("Click", dm_AFBHoursLimitEnableHelpButton)
	(GuiCtrl := AFBGui.Add("DropDownList", "x185 y152 w50 h120 vAFBHoursLimitEnableSel", ["Limit", "None"])).Text := AFBHoursLimitEnable ? "Limit" : "None", GuiCtrl.OnEvent("Change", dm_AFBHoursLimitEnable)
	AFBGui.Add("Text", "x240 y90 +BackgroundTrans", "to")
	AFBGui.Add("Text", "x305 y90 +BackgroundTrans", "Dice Used")
	AFBGui.Add("Text", "x240 y113 +BackgroundTrans", "to")
	AFBGui.Add("Text", "x305 y113 +BackgroundTrans", "Glitter Used")
	AFBGui.Add("Text", "x240 y156 +BackgroundTrans", "to")
	AFBGui.Add("Text", "x305 y156 +BackgroundTrans", "Hours")
	(GuiCtrl := AFBGui.Add("Edit", "x255 y88 w45 h20 limit6 number vAFBDiceLimit Disabled" (!AFBDiceLimitEnable || !AFBDiceEnable), AFBDiceLimit)).Section := "Boost", GuiCtrl.OnEvent("Change", dm_saveConfig)
	(GuiCtrl := AFBGui.Add("Edit", "x255 y110 w45 h20 limit6 number vAFBGlitterLimit Disabled" (!AFBGlitterLimitEnable || !AFBGlitterEnable), AFBGlitterLimit)).Section := "Boost", GuiCtrl.OnEvent("Change", dm_saveConfig)
	AFBGui.Add("Text", "x185 y136 +BackgroundTrans", "Deactivate Field Boosting After:")
	(GuiCtrl := AFBGui.Add("Edit", "x255 y152 w45 h20 limit6 Number vAFBHoursLimit Disabled" (!AFBHoursLimitEnable), AFBHoursLimit)).Section := "Boost", GuiCtrl.OnEvent("Change", dm_saveConfig)
	;AFBGui.Add("Text", "x5 y123 +BackgroundTrans", "________________________________________________________")
	AFBGui.Show("w360 h170")
}
dm_AFBHelpButton(*){
	MsgBox "
	(
	PURPOSE:
	This option will use the selected Dice, Glitter, and Field Boosters automatically to build and maintain a field boost for your current gathering field (as defined in the Main tab).

	THIS DOES NOT:
	* quickly build your boost multiplier up to x4.  If this is what you want then it is best to manually do this before using this feature.
	* use items from your inventory.  You must include the Dice and Glitter on your hotbar and make sure the slots match the settings.

	HOW IT WORKS:
	This field boost will be Re-buffed at the interval defined in the settings.
	It will use the items that are selected in the following priority:
	1) Free Field Booster, 2) Dice, 3) Glitter.
	The Dice and Glitter item uses will be alternated so it can stack field boosts.
	If there are any deactivation limits set, this option will disable itself once both the Dice and Glitter or the Hours limits have been reached.

	RECOMMENDATIONS:
	It is highly recommended to disable all other macro options except your gathering field.
	This will ensure you are actually benefiting from the use of your materials!

	Please reference the various "?" buttons for additional information.
	)", "Auto Field Boost Description"
}
dm_AFBRebuffHelpButton(*){
	MsgBox "This setting defines the time interval between each Field Boost buff.", "Re-Buff Field Boost"
}
dm_AFBDiceEnableHelpButton(*){
	MsgBox "
	(
	This setting indicates if you would like to use Field Dice (NOT Smooth or Loaded) to boost your current gathering field.
	The Hotbar Slot indicates which slot on your hotbar contains these dice.

	These Dice will be re-rolled until your your gathering field is boosted.
	If Glitter is also selected the macro will alternate between using Dice and Glitter so it will stack Field Boost multipliers.

	CAUTION!!
	This can use up a lot of dice quickly!
	If you would like to limit the number of dice used for this, then make sure to set a limit for them in the DEACTIVATION LIMITS.
	)", "Enable Dice Use"
}
dm_AFBGlitterEnableHelpButton(*){
	MsgBox "
	(
	This setting indicates if you would like to use Glitter to boost your current gathering field.
	The Hotbar Slot indicates which slot on your hotbar contains these dice.

	The macro will only attempt to use Glitter if you are currently in the field.
	If Dice is also selected the macro will alternate between using Dice and Glitter so it will stack Field Boost multipliers.
	)", "Enable Glitter Use"
}
dm_AFBFieldEnableHelpButton(*){
	MsgBox "
	(
	This setting indicates if you would like to use the Free Field Boosters (Blue, Red, or Mountain Top) to boost your current gathering field.

	The macro will determine which Field Booster applies for your current gathering field and will use the Free Field Booster first if it available.
	If this does not boost your gathering field, the macro will use Dice or Glitter instead (if enabled in settings).
	)", "Enable Free Field Booster Use"
}
dm_AFBDeactivationLimitsHelpButton(*){
	MsgBox "
	(
	These settings are limits that you can set to deactivate (turn off) Auto Field Boost.

	If any of the limits defined are met, then Auto Field Boost will be deactivated.
	)", "Deactivation Limits"
}
dm_AFBDiceLimitEnableHelpButton(*){
	MsgBox "
	(
	The setting of "Limit" will cause Auto Field Boost to become deactivated (turned off) after the specified total number of dice are used.

	The setting of "None" indicates that there is no Dice use limit.
	The macro will continue to use Dice for as long as Auto Field Boost is enabled.

	NOTE:
	The counter for the used Dice is reset each time you activate Auto Field Boost, enable Dice, or press the Reset Used: 'Dice' button.
	)", "Dice Limit Deactivation"
}
dm_AFBGlitterLimitEnableHelpButton(*){
	MsgBox "
	(
	The setting of "Limit" will cause Auto Field Boost to become deactivated (turned off) after the specified total number of Glitter are used.

	The setting of "None" indicates that there is no Glitter use limit.
	The macro will continue to use Glitter for as long as Auto Field Boost is enabled.

	NOTE:
	The counter for the used Glitter is reset each time you activate Auto Field Boost, enable Glitter, or press the Reset Used: 'Glitter' button.
	)", "Glitter Limit Deactivation"
}
dm_AFBHoursLimitEnableHelpButton(*){
	MsgBox "
	(
	The setting of "Limit" will cause Auto Field Boost to become deactivated (turned off) after the specified total number of Hours have elapsed since starting the macro.

	The setting of "None" indicates that there is no Hours limit.
	The macro will continue use Dice and/or Glitter (if enabled in settings) for as long as Auto Field Boost is enabled.

	NOTE:
	The counter for the elapsed Hours is reset each time you stop the macro (F3).
	)", "Hours Limit Deactivation"
}
dm_resetUsedDice(*){
	global AFBdiceUsed:=0
	IniWrite AFBdiceUsed, "settings\dm_config.ini", "Boost", "AFBdiceUsed"
}
dm_resetUsedGlitter(*){
	global AFBglitterUsed:=0
	IniWrite 0, "settings\dm_config.ini", "Boost", "AFBglitterUsed"
}
dm_autoFieldBoostCheck(*){
	global
	if ((AutoFieldBoostActive := AFBGui["AutoFieldBoostActive"].Value) = 1) {
		if (MsgBox("
		(
		You have selected to "Activate Automatic Field Boost".

		If no DEACTIVATION LIMITS are set then this option will continue to use the selected items until they are completely gone.

		Please make ABSOLUTELY SURE that the settings you have selected are correct!
		)", "WARNING!!", 1) = "Ok")
		{
			AFBGui["AutoFieldBoostActive"].Value := AutoFieldBoostActive := 1
			IniWrite AFBdiceUsed:=0, "settings\dm_config.ini", "Boost", "AFBdiceUsed"
			IniWrite AFBglitterUsed:=0, "settings\dm_config.ini", "Boost", "AFBglitterUsed"
			MainGui["BoostChaserCheck"].Value := BoostChaserCheck := 0
			IniWrite 0, "settings\dm_config.ini", "Boost", "BoostChaserCheck"
		} else {
			AFBGui["AutoFieldBoostActive"].Value := AutoFieldBoostActive := 0
			MainGui["AutoFieldBoostButton"].Text := "Auto Field Boost`n[OFF]"
		}
	}
	IniWrite AutoFieldBoostActive, "settings\dm_config.ini", "Boost", "AutoFieldBoostActive"
	MainGui["AutoFieldBoostButton"].Text := AutoFieldBoostActive ? "Auto Field Boost`n[ON]" : "Auto Field Boost`n[OFF]"
}
dm_AFBDiceEnableCheck(*){
	global
	AFBDiceEnable := AFBGui["AFBDiceEnable"].Value
	AFBDiceLimitEnableSel := AFBGui["AFBDiceLimitEnableSel"].Text
	if(not AFBDiceEnable){
		AFBGui["AFBDiceHotbar"].Enabled := 0
		AFBGui["AFBDiceLimitEnableSel"].Enabled := 0
		AFBGui["AFBDiceLimit"].Enabled := 0
	} else {
		AFBGui["AFBDiceHotbar"].Enabled := 1
		AFBGui["AFBDiceLimitEnableSel"].Enabled := 1
		AFBGui["AFBDiceLimit"].Enabled := (AFBDiceLimitEnableSel="Limit")
		IniWrite AFBdiceUsed:=0, "settings\dm_config.ini", "Boost", "AFBdiceUsed"
	}
	IniWrite AFBDiceEnable, "settings\dm_config.ini", "Boost", "AFBDiceEnable"
}
dm_AFBGlitterEnableCheck(*){
	global
	AFBGlitterEnable := AFBGui["AFBGlitterEnable"].Value
	AFBGlitterLimitEnableSel := AFBGui["AFBGlitterLimitEnableSel"].Text
	if(not AFBGlitterEnable){
		AFBGui["AFBGlitterHotbar"].Enabled := 0
		AFBGui["AFBGlitterLimitEnableSel"].Enabled := 0
		AFBGui["AFBGlitterLimit"].Enabled := 0
	} else {
		AFBGui["AFBGlitterHotbar"].Enabled := 1
		AFBGui["AFBGlitterLimitEnableSel"].Enabled := 1
		AFBGui["AFBGlitterLimit"].Enabled := (AFBGlitterLimitEnableSel="Limit")
		IniWrite AFBglitterUsed:=0, "settings\dm_config.ini", "Boost", "AFBGlitterUsed"
	}
	IniWrite AFBGlitterEnable, "settings\dm_config.ini", "Boost", "AFBGlitterEnable"
}
dm_AFBDiceLimitEnable(*){
	global
	AFBDiceLimitEnableSel := AFBGui["AFBDiceLimitEnableSel"].Text
	IniWrite (AFBGui["AFBDiceLimit"].Enabled := (AFBDiceLimitEnableSel="Limit")), "settings\dm_config.ini", "Boost", "AFBDiceLimitEnable"
}
dm_AFBGlitterLimitEnable(*){
	global
	AFBGlitterLimitEnableSel := AFBGui["AFBGlitterLimitEnableSel"].Text
	IniWrite (AFBGui["AFBGlitterLimit"].Enabled := (AFBGlitterLimitEnableSel="Limit")), "settings\dm_config.ini", "Boost", "AFBGlitterLimitEnable"
}
dm_AFBHoursLimitEnable(*){
	global
	AFBHoursLimitEnableSel := AFBGui["AFBHoursLimitEnableSel"].Text
	IniWrite (AFBGui["AFBHoursLimit"].Enabled := (AFBHoursLimitEnableSel="Limit")), "settings\dm_config.ini", "Boost", "AFBHoursLimitEnable"
}
