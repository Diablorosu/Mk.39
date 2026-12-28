/*
Diablo Macro
This file is based on Natro Macro v1.1.2 (https://github.com/NatroTeam/NatroMacro), Copyright (C) Natro Team.
Modified for Diablo Macro on 2026-12-23; see CHANGES.md.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License
as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.
It is distributed WITHOUT ANY WARRANTY. See LICENSE.md.
*/

; SETTINGS TAB
; ------------------------
dm_guiTransparencySet(*){
	global GuiTransparency
	MainGui["GuiTransparency"].Text := GuiTransparency := MainGui["GuiTransparencyUpDown"].Value * 5
	IniWrite GuiTransparency, "settings\dm_config.ini", "Settings", "GuiTransparency"
	WinSetTransparent GuiTransparency ? 255-floor(GuiTransparency*2.55) : "Off", MainGui
}
dm_AlwaysOnTop(*){
	global
	IniWrite (AlwaysOnTop := MainGui["AlwaysOnTop"].Value), "settings\dm_config.ini", "Settings", "AlwaysOnTop"
	MainGui.Opt((AlwaysOnTop ? "+" : "-") "AlwaysOnTop")
}
dm_HiveBees(GuiCtrl, *){
	global HiveBees
	p := EditGetCurrentCol(GuiCtrl)
	NewHiveBees := GuiCtrl.Value

	if (IsInteger(NewHiveBees) && (NewHiveBees > 50)) ; contains char other than digit, or more than 50
	{
		GuiCtrl.Value := HiveBees
		SendMessage 0xB1, p-2, p-2, GuiCtrl
		dm_ShowErrorBalloonTip(GuiCtrl, "Unacceptable Number", "You cannot enter a number above 50!")
	}
	else
	{
		HiveBees := NewHiveBees
		IniWrite HiveBees, "settings\dm_config.ini", "Settings", "HiveBees"
	}
}
dm_HiveBeesHelp(*){
	MsgBox "
	(
	DESCRIPTION:
	Enter the number of Bees you have in your Hive.
	This doesn't have to be exactly the same as your in-game amount, but the macro will use this value to determine whether it can travel to the 35 Bee Zone, use the Red Cannon, etc.

	NOTE:
	Lowering this number will increase the time your character waits at hive after converting or before going to battle.
	If you notice that your bees don't finish converting or haven't recovered to fight mobs, reduce this value but keep it above 35 to enable access to all areas in the map.
	)", "Hive Bees", 0x40000
}
dm_AnnounceGuidWarn(GuiCtrl, *){
	global AnnounceGuidingStar
	if GuiCtrl.Value = 0
		IniWrite (AnnounceGuidingStar := 0), "settings\dm_config.ini", "Settings", "AnnounceGuidingStar"
	else {
		if (MsgBox("
		(
		WARNING:
		There have been reports of players getting warned on Roblox for using this feature. It is recommended to only enable when using private servers.
		There is still a chance of being warned, or potentially banned, even in private servers. Use at your own risk.

		DESCRIPTION:
		When enabled, the macro will send a message to the Roblox chat reading <<Guiding Star in (field) until __:mm>> when the "Guiding star in (field)" text is detected on the bottom right of your screen.

		Pressing "Cancel" will disable this feature.
		)", "Announce Guiding Star", 0x40031)="Ok")
			IniWrite (GuiCtrl.Value := AnnounceGuidingStar := 1), "settings\dm_config.ini", "Settings", "AnnounceGuidingStar"
		 else 
			IniWrite (GuiCtrl.Value := AnnounceGuidingStar := 0), "settings\dm_config.ini", "Settings", "AnnounceGuidingStar"
	}
}
dm_HideErrorsWarn(GuiCtrl, *){
	global HideErrors
	if GuiCtrl.Value = 1 {
		IniWrite(1, "settings\dm_config.ini", "Settings", "HideErrors")
		Msgbox("The macro will now restart to apply this change.", "Restarting to apply changes", 0x40040)
	} else {
		if (MsgBox("
		(
		WARNING:
		Disabling this feature will make all errors appear.
		This may cause the macro to freeze or behave unpredictably.

		You should only disable this if you understand what you're doing or if you're instructed to by someone who does.

		DESCRIPTION:
		When this feature is disabled, any error will be shown instead of being automatically hidden and skipped.

		The macro will restart to apply the changes.

		Pressing "Cancel" will leave this feature enabled.
		)", "Hide Errors", 0x40031)="Ok")
			IniWrite(0, "settings\dm_config.ini", "Settings", "HideErrors")
		else {
			GuiCtrl.Value := 1
			return
		}
	}
	stop()
}
dm_ResetConfig(*){
	if (MsgBox("
	(
	Are you sure you want to reset ALL settings?
	This will set all settings (Gather, Planters, Boost, Quests, etc.) to the default AND reset all timers (Collect/Kill, Planters, etc.), as if you freshly started the macro.

	If you want to proceed, click 'Yes'. Backup your 'settings' folder if you're unsure.
	)", "Reset Settings", 0x40034 " Owner" MainGui.Hwnd) = "Yes")
	{
		DirDelete A_WorkingDir "\settings"
		return stop()
	}
}
dm_ResetFieldDefaultGUI(*){
	global
	local x,y,i,k,v,hBM
	GuiClose(*){
		if (IsSet(FieldDefaultGui) && IsObject(FieldDefaultGui))
			FieldDefaultGui.Destroy(), FieldDefaultGui := ""
	}
	GuiClose()
	FieldDefaultGui := UiGui("+AlwaysOnTop -MinimizeBox +Owner" MainGui.Hwnd, "Reset Field Defaults")
	FieldDefaultGui.OnEvent("Close", GuiClose)
	FieldDefaultGui.SetFont("s9 cDefault Norm", "Tahoma")
	i := 0
	for k,v in StandardFieldDefault
	{
		i++
		x := 10+((i-1)//6)*110, y := 6+Mod(i-1, 6)*22
		FieldDefaultGui.Add("Button", "x" x " y" y " w100 h20 vResetFieldDefault" i, k).OnEvent("Click", dm_ResetFieldDefault)
	}
	i++
	x := 10+((i-1)//6)*110, y := 6+Mod(i-1, 6)*22
	hBM := Gdip_CreateHBITMAPFromBitmap(bitmaps["allfields"])
	FieldDefaultGui.Add("Picture", "x" x " y" y " w100 h20", "HBITMAP:*" hBM).OnEvent("Click", dm_ResetAllFieldDefaults)
	DllCall("DeleteObject", "ptr", hBM)
	FieldDefaultGui.Show("w330 h132")
}
dm_ResetFieldDefault(GuiCtrl, *){
	global FieldDefault, StandardFieldDefault
	n := SubStr(GuiCtrl.Name, 18) ; ResetFieldDefault
	for k,v in StandardFieldDefault
	{
		if (A_Index = n)
		{
			if (MsgBox(
			(
			"Reset " k " default settings to these standard settings?

			Pattern Shape: " v["pattern"] "
			Pattern Length: " v["size"] "
			Pattern Width: " v["width"] "
			Pattern Invert F/B: " (v["invertFB"] ? "Enabled" : "Disabled") "
			Pattern Invert L/R: " (v["invertLR"] ? "Enabled" : "Disabled") "
			Shift-Lock: " (v["shiftlock"] ? "Enabled" : "Disabled") "

			Until Mins: " v["gathertime"] "
			Until Pack: " v["percent"] "%
			To Hive By: " v["convert"] "

			Rotate Camera Direction: " v["camera"] "
			Rotate Camera Turns: " v["turns"] "

			Sprinkler Location: " v["sprinkler"] "
			Sprinkler Distance: " v["distance"]
			), "Reset Field Defaults", 0x40034 " Owner" MainGui.Hwnd) = "Yes")
			{
				FieldDefault[k]["pattern"]:=v["pattern"]
				FieldDefault[k]["size"]:=v["size"]
				FieldDefault[k]["width"]:=v["width"]
				FieldDefault[k]["shiftlock"]:=v["shiftlock"]
				FieldDefault[k]["invertFB"]:=v["invertFB"]
				FieldDefault[k]["invertLR"]:=v["invertLR"]
				FieldDefault[k]["gathertime"]:=v["gathertime"]
				FieldDefault[k]["percent"]:=v["percent"]
				FieldDefault[k]["convert"]:=v["convert"]
				FieldDefault[k]["sprinkler"]:=v["sprinkler"]
				FieldDefault[k]["distance"]:=v["distance"]
				FieldDefault[k]["camera"]:=v["camera"]
				FieldDefault[k]["turns"]:=v["turns"]
				FieldDefault[k]["drift"]:=v["drift"]
				for i,j in FieldDefault[k]
					IniWrite j, "settings\field_config.ini", k, i
				MsgBox "Changed " k " field defaults back to their standard settings!", "Reset Field Defaults", 0x40040 " Owner" MainGui.Hwnd
			}

			break
		}
	}
}
dm_ResetAllFieldDefaults(*){
	global FieldDefault, StandardFieldDefault
	if (MsgBox("Are you sure you want to reset all field default settings to their standard settings?", "Reset Field Defaults", 0x40034 " Owner" MainGui.Hwnd) = "Yes")
	{
		if (MsgBox("ARE YOU SUPER DUPER SURE?", "Reset Field Defaults", 0x40034 " Owner" MainGui.Hwnd) = "Yes")
		{
			ini := ""
			for k,v in StandardFieldDefault
			{
				ini .= "[" k "]`r`n"
				for i,j in v
				{
					FieldDefault[k][i] := j
					ini .= i "=" j "`r`n"
				}
				ini .= "`r`n"
			}

			file := FileOpen(A_WorkingDir "\settings\field_config.ini", "w-d"), file.Write(ini), file.Close()

			MsgBox "Changed all field defaults back to their standard settings!", "Reset Field Defaults", 0x40040 " Owner" MainGui.Hwnd
		}
	}
}
dm_testReconnect(*){
	CloseRoblox()
	if (DisconnectCheck(1) = 1)
		MsgBox "Success!", "Reconnect Test", 0x1000
}
/**
 * @see {https://devforum.roblox.com/t/parsing-deeplink-information-from-a-private-server-link-with-the-newer-format/3464724}
 * @see {https://devforum.roblox.com/t/improved-private-server-links/2628225/49}
 */
dm_ServerLink(GuiCtrl, *){
	global PrivServer, FallbackServer1, FallbackServer2, FallbackServer3
	ValidShareCode := link := 0
	p := EditGetCurrentCol(GuiCtrl)
	k := GuiCtrl.Name
	str := Trim(GuiCtrl.Value)
	RegExMatch(str, "i)roblox\.com\/([a-z]{2}\/)?games\/1537690962\/?([^\/]*)\?privateServerLinkCode=(?<code>[a-z0-9]{32})", &NewPrivLink) ; not too sure if LinkCode can have letters but better safe than sorry 
	RegExMatch(str, "i)roblox\.com\/share\?code=(?<code>[a-f0-9]{32})&type=Server", &NewShareCode)

	
	if NewShareCode { ; fetch link
		SetCursor("IDC_APPSTARTING")
		link := "https://www.roblox.com/share?code=" NewShareCode.code "&type=Server"
		wr := ComObject("WinHttp.WinHttpRequest.5.1")
		wr.Open("GET", link, 1)
		wr.Send()

		if !(wr.WaitForResponse(3000)) || wr.Status != 200 || !InStr(wr.ResponseText, "roblox:start_place_id") ; roblox:start_place_id is not present if the link is invalid
			return failed("Failed to fetch link", "The link could not be fetched. Make sure you are using a valid Share Code link and that you copied the entire link.`r`n`r`nIt's also possible that roblox is down.")
		
		if !InStr(wr.ResponseText, 'content="1537690962"') ; All share code links contain a meta tag: <meta name="roblox:start_place_id" content="1537690962">. this is the BSS gameID
			return failed("Invalid Share Code", "Your link is not for Bee Swarm Simulator by Onett.")

		SetCursor()
		success(link)
	} else if NewPrivLink {
		link := "https://www.roblox.com/games/1537690962/?privateServerLinkCode=" NewPrivLink.code
		success(link)
	} else if StrLen(str) = 0 { ; removing link
		success("")
	} else {
		failed("Invalid Private Server Link", "Make sure your link is:`r`n- copied correctly and completely`r`n- for Bee Swarm Simulator by Onett")
	}

	failed(title, reason) {
		SendMessage(0xB1, p-2, p-2, GuiCtrl)
		GuiCtrl.Value := %k%
		dm_ShowErrorBalloonTip(GuiCtrl, title, reason)
	}
	success(newlink) {
		GuiCtrl.Value := %k% := newlink

		IniWrite %k%, "settings\dm_config.ini", "Settings", k

		if (k = "PrivServer") ;night announcement
			PostSubmacroMessage("Status", 0x5553, 10, 6)
	}
}
dm_ReconnectMethod(GuiCtrl, *){
	global ReconnectMethod
	static val := ["Deeplink", "Browser"], l := val.Length

	if (ReconnectMethod = "Deeplink")
	{
		if (MsgBox("
		(
		Setting Join Method to 'Browser' is not recommended!

		Even if you have a problem with the 'Deeplink' method, fixing it is a much better option than using the 'Browser' method.
		Read [?] for more information!

		Are you sure you want to change this?
		)", "Join Method", 0x1034 " T60 Owner" MainGui.Hwnd) = "Yes")
			i := 1
		else
			return
	}
	else
		i := 2

	i := (ReconnectMethod = "Deeplink") ? 1 : 2

	MainGui["ReconnectMethod"].Text := ReconnectMethod := val[(GuiCtrl.Name = "RMRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite ReconnectMethod, "settings\dm_config.ini", "Settings", "ReconnectMethod"
}
dm_ClaimMethod(GuiCtrl, *){
	global ClaimMethod
	static val := ["Detect", "To Slot"], l := val.Length

	if (ClaimMethod = "To Slot")
	{
		if (MsgBox("
		(
		Using 'Detect' might have the possiblity to incorrectly detect hive slots if the red arrows are being blocked by something. The most common example is a tool, such as Tide Popper.

		Are you sure you want to use 'Detect'?
		)", "Claim Hive Method", 0x1034 " T60 Owner" MainGui.Hwnd) = "Yes")
			i := 1
		else
			return
	}
	else
		i := 2

	i := (ClaimMethod = "Detect") ? 1 : 2

	MainGui["ClaimMethod"].Text := ClaimMethod := val[(GuiCtrl.Name = "CMRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite ClaimMethod, "settings\dm_config.ini", "Settings", "ClaimMethod"
}
dm_setReconnectInterval(GuiCtrl, *){
	global ReconnectInterval
	p := EditGetCurrentCol(GuiCtrl)
	NewReconnectInterval := GuiCtrl.Value

	if (IsNumber(NewReconnectInterval) && ((NewReconnectInterval = 0) || ((Mod(24, NewReconnectInterval) != 0) && NewReconnectInterval))) ; not a factor of 24 or 0
	{
		GuiCtrl.Value := ReconnectInterval
		SendMessage 0xB1, p-2, p-2, GuiCtrl
		dm_ShowErrorBalloonTip(GuiCtrl, "Unacceptable Number", "Reconnect Interval must be a factor of 24!`r`nThese are: 1, 2, 3, 4, 6, 8, 12, 24.")
	}
	else
	{
		ReconnectInterval := NewReconnectInterval
		IniWrite ReconnectInterval, "settings\dm_config.ini", "Settings", "ReconnectInterval"
	}
}
dm_setReconnectHour(GuiCtrl, *){
	global ReconnectHour
	p := EditGetCurrentCol(GuiCtrl)
	NewReconnectHour := GuiCtrl.Value

	if (IsNumber(NewReconnectHour) && (NewReconnectHour > 23)) ; not between 00 and 24
	{
		GuiCtrl.Value := ReconnectHour
		SendMessage 0xB1, p-2, p-2, GuiCtrl
		dm_ShowErrorBalloonTip(GuiCtrl, "Unacceptable Number", "Reconnect Hour must be between 00 and 23!")
	}
	else
	{
		ReconnectHour := NewReconnectHour
		IniWrite ReconnectHour, "settings\dm_config.ini", "Settings", "ReconnectHour"
	}
}
dm_setReconnectMin(GuiCtrl, *){
	global ReconnectMin
	p := EditGetCurrentCol(GuiCtrl)
	NewReconnectMin := GuiCtrl.Value

	if (IsNumber(NewReconnectMin) && (NewReconnectMin > 59)) ; not between 00 and 59
	{
		GuiCtrl.Value := ReconnectMin
		SendMessage 0xB1, p-2, p-2, GuiCtrl
		dm_ShowErrorBalloonTip(GuiCtrl, "Unacceptable Number", "Reconnect Minute must be between 00 and 59!")
	}
	else
	{
		ReconnectMin := NewReconnectMin
		IniWrite ReconnectMin, "settings\dm_config.ini", "Settings", "ReconnectMin"
	}
}
dm_ReconnectMethodHelp(*){ ; join method information
	MsgBox "
	(
	DESCRIPTION:
	This option lets you choose between 'Deeplink' and 'Browser' reconnect methods.

	'Deeplink' is the recommended method: it's faster (skips the browser step completely) and works with the Roblox Store app.
	It can also join BSS directly without the need for a redirecting game like BSS Rejoin. You can search "Roblox Developer Deeplinking" online for more info.

	'Browser' should only be used when 'Deeplink' does not work.
	This is the old/legacy method of reconnecting: it can have inconsistencies between browsers (e.g. failure to close tabs, Roblox not logged in)
	and you will not be able to join a public server directly ('Deeplink' is forced when joining public servers).
	)", "Join Method", 0x40000
}
dm_ClaimMethodHelp(*){ ; join method information
	MsgBox "
	(
	DESCRIPTION:
	This option lets you choose between 'Detect' and 'To Slot' Hive Claiming.

	'To Slot' is the more reliable option out of the bunch, this will go straight to the set hive slot without any concern as to if it's claimed or not.
	This is the best choice if you are in a private server.

	'Detect' is only recommended if you are playing in a public server for speed.
	It won't work if the red arrows pointing to unclaimed hive slots are covered, which can happen with tools like Tide Popper or Dark Scythe.
	)", "Claim Method", 0x40000
}
dm_ReconnectTimeHelp(*){
	global ReconnectHour, ReconnectMin, ReconnectInterval
	hhmmUTC := FormatTime(A_NowUTC, "HH:mm")
	hhmmLOC := FormatTime(A_Now, "HH:mm")
	s := DateDiff(A_Now, A_NowUTC, "S")
	o := Buffer(256), DllCall("GetDurationFormatEx"
		, "Ptr", 0
		, "UInt", 0
		, "Ptr", 0
		, "Int64", Abs(s)*10000000
		, "WStr", ((s>=0)?"+":"-") "hh:mm"
		, "Ptr", o.Ptr
		, "Int", 256), o := StrGet(o)

	if((!ReconnectHour && ReconnectHour!=0) || (!ReconnectMin && ReconnectMin!=0) || (Mod(24, ReconnectInterval) != 0)) {
		ReconnectTimeString:="`n<Invalid Time>"
	} else {
		ReconnectTimeString:=""
		Loop 24//ReconnectInterval {
			time := "19700101" SubStr("0" Mod(ReconnectHour+ReconnectInterval*(A_Index-1), 24), -2) SubStr("0" Mod(ReconnectMin, 60), -2) "00"
			hhmmReconnectUTC := FormatTime(time, "HH:mm")
			time := DateAdd(time, s, "S")
			hhmmReconnectLOC := FormatTime(time, "HH:mm")
			ReconnectTimeString.="`n" hhmmReconnectUTC " UTC = Local Time: " hhmmReconnectLOC
		}
	}

	MsgBox
	(
	"DEFINITION:
	UTC is the time standard commonly used across the world.
	The world's timing centers have agreed to keep their time scales closely synchronized - or coordinated - therefore the name Coordinated Universal Time.

	Why use UTC?
	This allows all players on the same server to enter the same time value into the GUI regardless of the local timezone.

	TIME NOW:
	Local Time: " hhmmLOC " (UTC" o " hours) = UTC Time: " hhmmUTC "

	RECONNECT TIMES: " ReconnectTimeString
	), "Coordinated Universal Time (UTC)", 0x40000 " Owner" MainGui.Hwnd
}
dm_PublicFallbackHelp(*){ ; public fallback information
	MsgBox "
	(
	DESCRIPTION:
	When this option is enabled, the macro will revert to attempting to join a Public Server if your Server Link failed three times.
	Otherwise, it will keep trying the Server Link you entered above until it succeeds.
	)", "Public Server Fallback", 0x40000
}
dm_UpdateDetectedApplication(*){	; detected roblox link type
	local robloxtype := dm_DetectRobloxType()
	MainGui["DetectedApplicationText"].Text := robloxtype

	if robloxtype = RobloxTypes.NotFound || robloxtype = RobloxTypes.UWP
		(c := MainGui["DetectedApplicationText"]).UiInk := "Red", c.SetFont("c" UiGui_Hex("Red"))
	else
		(c := MainGui["DetectedApplicationText"]).UiInk := "Link", c.SetFont("c" UiGui_Hex("Link"))
}
dm_DetectedApplicationHelp(*){ ; detected application information
	MsgBox "
	(
	DESCRIPTION:
	This shows if you are using Web or UWP Roblox.
	If you have multiple Roblox versions installed (including bootstrappers such as Bloxstrap), these are added to the 'roblox' link type.

	IMPORTANT:
	Diablo Macro currently does not support UWP Roblox due to a recent update!
	)", "Detected Application", 0x40000
}
dm_FPSUnlockerHelp(*) {
    MsgBox "
    (
    "UWP" or "Web" Roblox refers to the difference between the Microsoft Store version (UWP) and the Roblox Player downloaded from the official website. 
    You must use the web version, as the macro currently does not support UWP version.

To reset your Roblox framerate cap without the macro, follow these steps:

1. Open Roblox and join any game/server
2. Open settings (ESC)
3. Change Maximum Frame Rate to a different value

    The macro is able to do this by interacting with the launcher's XML file (GlobalSettings_*.xml).
    That file does not contain any personal data, and the macro never sends or shares your information externally.
    )", "FPS Unlocker", 0x40000
}
dm_moveSpeed(GuiCtrl, *){
	global MoveSpeedNum
	p := EditGetCurrentCol(GuiCtrl)
	NewMoveSpeed := GuiCtrl.Value
	StrReplace(NewMoveSpeed, ".", , , &n)

	if (NewMoveSpeed ~= "[^\d\.]" || (n > 1)) ; contains char other than digit or dpt, or more than 1 dpt
	{
		GuiCtrl.Value := MoveSpeedNum
		SendMessage 0xB1, p-2, p-2, GuiCtrl
	}
	else
	{
		MoveSpeedNum := NewMoveSpeed
		IniWrite MoveSpeedNum, "settings\dm_config.ini", "Settings", "MoveSpeedNum"
	}
}
dm_NewWalkHelp(*){ ; movespeed correction information
	MsgBox "
	(
	DESCRIPTION:
	When this option is enabled, the macro will detect your Haste, Bear Morph, Coconut Haste, Haste+, Oil and Super Smoothie values real-time.
	Using this information, it will calculate the distance you have moved and use that for more accurate movements.
	If working as intended, this option will dramatically reduce drift and make Traveling anywhere in game much more accurate.

	IMPORTANT:
	If you have this option enabled, make sure your 'Movement Speed' is EXACTLY as shown in BSS Settings menu without haste or other temporary buffs (e.g. write 33.6 as 33.6 without any rounding).
	Also, it is ESSENTIAL that your Display Scale is 100%, otherwise the buffs will not be detected properly.
	)", "MoveSpeed Correction", 0x40000
}
dm_MoveMethod(GuiCtrl, *){
	global MoveMethod
	static val := ["Walk", "Cannon"], l := val.Length

	i := (MoveMethod = "Walk") ? 1 : 2

	MainGui["MoveMethod"].Text := MoveMethod := val[(GuiCtrl.Name = "MMRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite MoveMethod, "settings\dm_config.ini", "Settings", "MoveMethod"
}
dm_SprinklerType(GuiCtrl, *){
	global SprinklerType
	static val := ["None", "Basic", "Silver", "Golden", "Diamond", "Supreme"], l := val.Length

	switch SprinklerType, 0
	{
		case "None":
		i := 1
		case "Basic":
		i := 2
		case "Silver":
		i := 3
		case "Golden":
		i := 4
		case "Diamond":
		i := 5
		default:
		i := 6
	}

	MainGui["SprinklerType"].Text := SprinklerType := val[(GuiCtrl.Name = "STRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	IniWrite SprinklerType, "settings\dm_config.ini", "Settings", "SprinklerType"
}
dm_ConvertBalloon(GuiCtrl, *){
	global ConvertBalloon
	static val := ["Never", "Every", "Always", "Gather"], l := val.Length

	i := (ConvertBalloon = "Never") ? 1 : (ConvertBalloon = "Every") ? 2 : (ConvertBalloon = "Always") ? 3 : 4

	MainGui["ConvertBalloon"].Text := ConvertBalloon := val[(GuiCtrl.Name = "CBRight") ? (Mod(i, l) + 1) : (Mod(l + i - 2, l) + 1)]
	MainGui["ConvertMins"].Enabled := (ConvertBalloon = "Every")
	IniWrite ConvertBalloon, "settings\dm_config.ini", "Settings", "ConvertBalloon"
}
