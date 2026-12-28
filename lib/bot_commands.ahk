/*
Diablo Macro - controlling the macro from Discord
Written for Diablo Macro on 2026-12-25. Licensed under GPL-3.0, see LICENSE.md.

Used by StatusDiablo.ahk, which reads the messages in the main channel in bot mode. This file holds the commands added to those of
Natro Macro (status, queue, quests, field, on, off), the limits on commands that could do harm, and the check of the bot's setup.
What only the macro itself knows is asked for with message 0x5561; the answer comes in settings\bot_reply.txt (dm_BotAsk in controls.ahk).
*/

; text that can be put into the JSON of a message
dm_BotText(text)
{
	text := StrReplace(StrReplace(StrReplace(StrReplace(StrReplace(text, "\", "\\"), '"', '\"'), "`r"), "`n", "\n"), "`t", " "), out := ""
	Loop Parse text ; other signs than those of English as \uXXXX, whatever the encoding of the message
		out .= Ord(A_LoopField) > 0xFFFF ? A_LoopField : Ord(A_LoopField) > 126 ? Format("\u{:04x}", Ord(A_LoopField)) : A_LoopField
	return out
}
dm_BotSay(text, id := 0, good := 1, pBM := 0) => discord.SendEmbed(dm_BotText(SubStr(text, 1, 3900)), good ? 5066239 : 16711731, , pBM, , id)

; asks the macro something: 1 = status, 2 = queue, 3 = quests, 4 = quest priority, 5 = the quests of an NPC. "" when it doesn't answer. ask = more words for the question
dm_BotAskMacro(what, ask := "")
{
	static reply := A_ScriptDir "\..\settings\bot_reply.txt", question := A_ScriptDir "\..\settings\bot_ask.txt"
	try FileDelete reply
	try FileDelete question
	if (ask != "")
		FileAppend ask, question, "UTF-8"
	hidden := A_DetectHiddenWindows, answer := ""
	DetectHiddenWindows 1
	if WinExist("diablo_macro ahk_class AutoHotkey")
		try
		{
			SendMessage 0x5561, what, 0, , , , , , 5000
			answer := FileRead(reply, "UTF-8")
		}
	DetectHiddenWindows hidden
	try FileDelete reply
	return answer
}
dm_BotReport(what, id, ask := "")
{
	pBM := 0
	if ((text := dm_BotAskMacro(what, ask)) = "")
		return dm_BotSay("The macro doesn't answer. It may be closed or still starting.", id, 0)
	if (what = 1 && (hwnd := GetRobloxHWND()) && GetRobloxClientPos(hwnd) && windowWidth > 0)
		pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
	dm_BotSay(text, id, 1, pBM > 0 ? pBM : 0)
	if (pBM > 0)
		Gdip_DisposeImage(pBM)
}

; carries out the first command. An error in it is answered in Discord and doesn't end the bot
dm_BotRun()
{
	command := command_buffer[1]
	try dm_command(command)
	catch as e
	{
		if (command_buffer.Length && command_buffer[1] = command)
			command_buffer.RemoveAt(1)
		dm_BotSay("That command failed: " e.Message, command.id, 0)
	}
}

; ---- small messages ----
; 1 for the routine lines that "Hide small messages" keeps out of Discord. Those with a picture or a ping are always sent
dm_BotSmall(state, objective)
{
	static keep := "|Error|Warning|Failed|Missing|Disconnected|You Died|Canceling|Closing|Obtained|Completed|Defeated|Killed|Tested|Reporting|Queue|Paused|Begin|End|"
	if (InStr(keep, "|" state "|") || InStr(state, "You Died"))
		return 0
	if (state = "Detected")
		return !(objective ~= "i)Discord bot|Frozen|No Balloon Convert|Guiding Star")
	if (state = "Resetting") ; every fifth try in a row: it may be stuck
		return !(RegExMatch(objective, "^Character (\d+)", &m) && Mod(m[1], 5) = 0)
	return 1
}

; ---- limits ----
; the commands that reach the computer itself need PC in front, such as "?PC restart", so that none of them is sent by accident
dm_BotOnPC(name) => InStr("|send|click|upload|download|activate|minimise|minimize|close|restartpc|debug|debuglog|", "|" name "|")
; takes the PC off a command that has it. 1 if the command ends here, because the PC is missing or doesn't belong there
dm_BotComputer(params, command, id)
{
	if (params[1] != "pc")
	{
		if !dm_BotOnPC(params[1])
			return 0
		dm_BotSay("Nothing was done. ``" params[1] "`` acts on your computer, so it needs PC in front: ``" commandPrefix "PC " Trim(SubStr(command.content, StrLen(commandPrefix)+1)) "``", id, 0)
		return 1
	}
	if (params[2] = "restart") ; without PC it restarts only the macro
		params[2] := "restartpc"
	if !dm_BotOnPC(params[2])
	{
		dm_BotSay("``" commandPrefix "PC`` goes in front of send, click, upload, download, activate, minimize, close, restart and debug, for example ``" commandPrefix "PC close Roblox``. All other commands work without it.", id, 0)
		return 1
	}
	params.RemoveAt(1), params.Length := 10
	command.content := commandPrefix RegExReplace(SubStr(command.content, StrLen(commandPrefix)+1), "i)^\s*pc\s+")
	return 0
}
; starts the macro's program again. It goes on playing if it was running or paused
dm_BotRestart(id)
{
	SplitPath A_WorkingDir, , &folder
	if !FileExist(folder "\Diablo Macro.exe")
		return dm_BotSay("Diablo Macro.exe isn't in its folder any more, so the macro can't start itself again.", id, 0)
	dm_BotSay("Restarting the macro. " (MacroState ? "It goes on playing after that." : "It wasn't running, so send ``" commandPrefix "start`` after that.") " To restart your computer, use ``" commandPrefix "PC restart``.", id)
	try Run('"' folder "\Diablo Macro.exe" '"' (MacroState ? " 1" : ""))
	catch as e
		dm_BotSay("The restart failed: " e.Message, id, 0)
}
; the newest message is read when the bot starts. An old command, or a restart whose answer didn't arrive, must not be carried out then
dm_BotStale(content, id) => (content ~= "i)^\s*.{0,3}\s*(pc\s+)?restart\b") || DateDiff(A_NowUTC, "19700101000000", "S") - ((Integer(id) >> 22) // 1000 + 1420070400) > 90
; why this command isn't carried out, or "". Whoever can write in the channel could otherwise take over the computer
dm_BotRefuse(params, content)
{
	name := params[1]
	if (!discordUIDCommands && (dm_BotOnPC(name) || (name = "set" && params[2] = "discordUIDCommands")))
		return "For safety, ``" name "`` only works after you have filled in your own Discord user ID for commands, in the Discord settings of the macro."
	if ((name = "get" && InStr(StrReplace(content, " "), "bottoken")) || ((name = "get" || name = "set") && params[2] ~= "i)webhook$"))
		return "This one is secret, so it isn't shown or changed here. Use the Discord settings of the macro."
	if (name = "upload")
	{
		path := RTrim(Trim(SubStr(content, InStr(content, name)+StrLen(name))), "\/ "), full := ""
		Loop Files path, "FD"
			full := A_LoopFileFullPath
		size := DllCall("GetFullPathName", "Str", full ? full : path, "UInt", 0, "Ptr", 0, "Ptr", 0), VarSetStrCapacity(&long, size)
		DllCall("GetFullPathName", "Str", full ? full : path, "UInt", size, "Str", long, "Ptr", 0)
		if (InStr(path, "dm_config") || (InStr(FileExist(path), "D") && InStr(A_WorkingDir "\settings\", RTrim(long, "\") "\") = 1) || InStr(long, "\dm_config.ini"))
			return "The settings hold the key to your bot, so they aren't sent to Discord."
	}
	if (name = "set" && dm_BotSpends(params[2]) && params[3] != "0" && content ~= "i)\d\s*$")
		return "``" params[2] "`` spends items or tickets. Use ``" commandPrefix "on " RegExReplace(params[2], "i)Check$") " yes`` if you want that."
	return ""
}
dm_BotSpends(key) => key ~= "i)^(ShrineCheck|BlenderCheck|StickerStack(Check|Hive|Cub|Voucher)|StickerPrinterCheck|AntPassBuyCheck|HoneystormCheck|PlanterGlitter[1-3])$"

; ---- field ----
; "field", "field pine tree", "field 2 rose", "field 3 none"
dm_BotField(words, id)
{
	static fields := ["Bamboo", "Blue Flower", "Cactus", "Clover", "Coconut", "Dandelion", "Mountain Top", "Mushroom", "Pepper", "Pine Tree", "Pineapple", "Pumpkin", "Rose", "Spider", "Strawberry", "Stump", "Sunflower"]
	if (words = "")
	{
		text := ""
		Loop 3
			text .= A_Index ". " IniRead("settings\dm_config.ini", "Gather", "FieldName" A_Index, "None") "`n"
		return dm_BotSay("**Fields to gather in**`n" text "`nChange one with ``" commandPrefix "field pine tree`` or ``" commandPrefix "field 2 rose``.", id)
	}
	slot := 1
	if RegExMatch(words, "^([1-3])\s+(.+)$", &m)
		slot := m[1], words := m[2]
	letters := RegExReplace(StrLower(words), "[^a-z]"), found := []
	if (letters = "none" && slot > 1)
		found := ["None"]
	else if (letters != "")
		for field in fields
		{
			name := StrLower(StrReplace(field, " "))
			if (name = letters)
			{
				found := [field]
				break
			}
			if (InStr(name, letters) = 1)
				found.Push(field)
		}
	if (found.Length != 1)
		return dm_BotSay((found.Length ? "That could be " dm_BotJoin(found) "." : "I don't know the field ``" words "``. Choose from " dm_BotJoin(fields) (slot > 1 ? ", None" : "") "."), id, 0)
	UpdateStr("FieldName" slot, found[1], "Gather")
	dm_BotSay((slot = 1 ? "The main field" : "Field " slot) " is now " found[1] ". This counts from the next trip to a field.", id)
}
dm_BotJoin(list)
{
	text := ""
	for item in list
		text .= (A_Index > 1 ? ", " : "") item
	return text
}

; ---- quests of an NPC ----
; the NPCs that fit a name, as [name, giver, only the Beesmas quest]. Without a name: all of them
dm_BotNpc(name := "")
{
	static npcs := [["Polar Bear", "Polar"], ["Black Bear", "Black"], ["Bucko Bee", "Bucko"], ["Riley Bee", "Riley"], ["Brown Bear", "Brown"], ["Honey Bee", "Honey"], ["Bee Bear", "Bee"], ["Mother Bear", "Mother"], ["Panda Bear", "Panda"]
		, ["Science Bear", "Science"], ["Onett", "Onett"], ["Dapper Bear", "Dapper"], ["Stick Bug", "Stick"], ["Robo Bear", "Robo"], ["Spirit Bear", "Spirit"], ["Gummy Bear", "Gummy"]]
	if (name = "")
		return npcs
	letters := RegExReplace(StrLower(name), "[^a-z]"), beesmas := 0, list := []
	if (letters ~= "^beesmas(quests?)?$")
		return [["Beesmas", "", 1]]
	if (letters ~= "^beesmas|beesmas(quest)?$")
		beesmas := 1, letters := RegExReplace(letters, "^beesmas(quest)?|beesmas(quest)?$")
	for npc in npcs
	{
		whole := StrLower(StrReplace(npc[1], " "))
		if (letters = whole || letters = StrLower(npc[2]))
			return [[npc[1], npc[2], beesmas]]
		if (StrLen(letters) > 2 && InStr(whole, letters) = 1)
			list.Push([npc[1], npc[2], beesmas])
	}
	return list
}
; "quest black bear": what it asks for and how far it is. A name of a quest works too. "quest" alone: the quests the macro does
dm_BotQuest(words, id)
{
	words := Trim(RegExReplace(words, "[“”„«»" Chr(34) "|]"), " '``‘’")
	if (words = "")
		return dm_BotReport(3, id)
	found := dm_BotNpc(words)
	if (found.Length > 1)
	{
		names := []
		for npc in found
			names.Push(npc[1])
		return dm_BotSay("Which one do you mean: " dm_BotJoin(names) "?", id, 0)
	}
	dm_BotReport(5, id, found.Length ? found[1][1] "|" found[1][2] "|" found[1][3] : words "|?|0")
}

; ---- quest priority ----
; "black bear" 1, black bear 1, polar bear beesmas 2, beesmas 1. Returns 0 when it isn't such a command
dm_BotPriority(words, id)
{
	words := RegExReplace(Trim(words), "[“”„«»‘’``']", '"'), quoted := (SubStr(words, 1, 1) = '"')
	if !(words ~= "[a-zA-Z]")
		return 0
	if !RegExMatch(words, '^"?\s*([^"]*[a-zA-Z][^"]*?)\s*"?\s+"?#?(-?\d+)"?$', &m)
	{
		if (!quoted && !dm_BotNpc(words).Length)
			return 0
		dm_BotSay("Send the name and its new place, for example ``" commandPrefix "black bear 1``. ``" commandPrefix "priority`` shows the list.", id, 0)
		return 1
	}
	found := dm_BotNpc(m[1])
	if (!found.Length && !quoted)
		return 0
	if (found.Length != 1)
	{
		names := []
		for npc in (found.Length ? found : dm_BotNpc())
			names.Push(npc[1])
		dm_BotSay(found.Length ? "Which one do you mean: " dm_BotJoin(names) "?" : "I don't know ``" m[1] "``. Choose from " dm_BotJoin(names) ", or Beesmas for all Beesmas quests.", id, 0)
		return 1
	}
	dm_BotReport(4, id, found[1][1] "|" found[1][2] "|" found[1][3] "|" SubStr(m[2], 1, 4))
	return 1

}

; ---- switching on and off ----
; everything that can be switched: an array of [name to show, name in the settings, section, on]
dm_BotSwitches()
{
	static names := Map("StingerCheck", "Vicious Bee", "MondoBuffCheck", "Mondo Chick", "CommandoCheck", "Commando Chick", "ClockCheck", "Wealth Clock", "AntPassBuyCheck", "Buy Ant Pass"
		, "QueueDiscord", "Queue messages", "DiscordHideSmall", "Hide small messages", "StayCheck", "Stay longer", "JoinTrips", "Join trips", "StraightOn", "Straight on", "BlockedCheck", "Blocked walks", "FeastCheck", "Beesmas Feast"
		, "GingerbreadCheck", "Gingerbread House", "RBPDelevelCheck", "Robo Bear Party De-level", "BugrunInterruptCheck", "Bugs interrupt", "MemoryMatchInterruptCheck", "Memory Match interrupt"
		, "BeesmasGatherInterruptCheck", "Beesmas interrupt", "QuestBoostCheck", "Boost for quests", "LogQuestCheck", "Other quests")
	list := []
	for key, s in settings
	{
		if !(HasProp(s, "regex") && s.type = "int" && s.regex = "i)^(0|1)$")
			continue
		if !(names.Has(key) || (key ~= "Check$" && s.section ~= "^(Collect|Quests|Shrine|Blender)$") || key = "StickerStackCheck")
			continue
		if (key ~= "i)^Stinger\w+Check$" || (value := IniRead("settings\dm_config.ini", s.section, key, "")) = "") ; not in the settings: Natro's old ones
			continue
		name := names.Has(key) ? names[key] : RegExReplace(RegExReplace(RegExReplace(key, "^Bugrun|Check$"), "Dis$", "Dispenser"), "([a-z])([A-Z])", "$1 $2")
		list.Push([name, key, s.section, value = 1])
	}
	return list
}
dm_BotSwitch(on, words, id)
{
	list := dm_BotSwitches()
	if (words = "")
	{
		texts := ["", ""]
		for item in list
			texts[item[4] ? 1 : 2] .= (texts[item[4] ? 1 : 2] = "" ? "" : ", ") item[1]
		return dm_BotSay("**On**`n" (texts[1] ? texts[1] : "nothing") "`n`n**Off**`n" (texts[2] ? texts[2] : "nothing")
			"`n`nFor example ``" commandPrefix "on mantis`` or ``" commandPrefix "off mantis``. All bugs: ``" commandPrefix "on bugs``.", id)
	}
	sure := 0
	if RegExMatch(words, "i)^(.+?)\s+yes$", &m)
		words := m[1], sure := 1
	letters := RegExReplace(StrLower(words), "[^a-z0-9]"), found := []
	if (letters ~= "^(all)?bugs?(run)?$")
	{
		for item in list
			if (item[2] ~= "^Bugrun(Ladybugs|RhinoBeetles|Spider|Mantis|Scorpions|Werewolf)Check$")
				found.Push(item)
	}
	else
	{
		for item in list
		{
			name := RegExReplace(StrLower(item[1]), "[^a-z0-9]")
			if (name = letters || item[2] = letters || item[2] = letters "Check")
			{
				found := [item]
				break
			}
			if (letters != "" && InStr(name, letters))
				found.Push(item)
		}
		if (found.Length != 1)
		{
			options := []
			for item in found
				options.Push(item[1])
			return dm_BotSay(found.Length ? "Which one do you mean: " dm_BotJoin(options) "?" : "I don't know ``" words "``. ``" commandPrefix "on`` shows everything that can be switched.", id, 0)
		}
	}
	if (on && !sure)
		for item in found
			if dm_BotSpends(item[2])
				return dm_BotSay(item[1] " spends items or tickets. To switch it on, send ``" commandPrefix "on " item[1] " yes``.", id, 0)
	changed := []
	for item in found
		UpdateInt(item[2], on, item[3]), changed.Push(item[1])
	dm_BotSay(dm_BotJoin(changed) (changed.Length = 1 ? " is " : " are ") (on ? "on." : "off."), id)
}

; ---- setup ----
; asks Discord for something: [HTTP status (0 = no connection), answer]
dm_BotGet(path)
{
	try
	{
		wr := ComObject("WinHttp.WinHttpRequest.5.1")
		wr.Option[9] := 2720
		wr.Open("GET", discord.baseURL path, 1)
		wr.SetRequestHeader("User-Agent", "DiscordBot (AHK, " A_AhkVersion ")")
		wr.SetRequestHeader("Authorization", "Bot " bottoken)
		wr.Send()
		if !wr.WaitForResponse(20)
			return [0, ""]
		return [wr.Status, wr.ResponseText]
	}
	return [0, ""]
}
; looks what is still missing before commands can work, and says so in the macro's status log. Works 1 = ready
dm_BotCheck()
{
	if (discordMode != 1 || discordCheck != 1)
		return
	problem := ""
	if (bottoken = "")
		problem := "the bot token is missing"
	else if ((app := dm_BotGet("applications/@me"))[1] = 401)
		problem := "Discord doesn't accept the bot token, copy it again"
	else if (app[1] != 200)
		problem := "Discord can't be reached (" app[1] ")"
	else if (RegExMatch(app[2], '"flags":\s*(\d+)', &m) && !(m[1] & 0xC0000))
		problem := "switch on Message Content Intent on the Bot page of the Discord Developer Portal"
	else if (MainChannelCheck != 1 || StrLen(MainChannelID) < 17)
		problem := "tick Main Channel and paste its ID"
	else if ((channel := dm_BotGet("channels/" MainChannelID))[1] != 200)
		problem := "the bot can't see the main channel. Invite it to your server and check the channel ID"
	else if (dm_BotGet("channels/" MainChannelID "/messages?limit=1")[1] != 200)
		problem := "the bot may not read the main channel. Allow it Read Message History"
	if (problem = "")
		dm_BotSay("Ready for commands. Send ``" commandPrefix "help`` to see them." (discordUIDCommands ? "" : "`n`nAnyone who can write here can control the macro. Fill in your own user ID for commands to change that."))
	try
	{
		file := FileOpen(A_ScriptDir "\..\settings\bot_state.txt", "w", "UTF-8")
		file.Write("Discord bot: " (problem ? problem : "ready for commands")), file.Close()
		hidden := A_DetectHiddenWindows
		DetectHiddenWindows 1
		if WinExist("diablo_macro ahk_class AutoHotkey")
			PostMessage 0x5561, 9
		DetectHiddenWindows hidden
	}
}
; the check runs a few seconds after the start and after a change in the Discord settings
dm_BotCheckSoon(var := "")
{
	global BotCheckAt
	if (var = "" || var ~= "i)^(discordMode|discordCheck|bottoken|MainChannelID|MainChannelCheck)$")
		BotCheckAt := A_TickCount + 8000
}
