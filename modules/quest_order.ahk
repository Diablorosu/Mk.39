/*
Diablo Macro - the order of the quests: the Priority page, and the turn of the quests in the main loop
Written for Diablo Macro on 2026-12-26. Licensed under GPL-3.0, see LICENSE.md.

QuestOrder is a list of keys: "Polar", "Bucko" ... for the quests that never end, and "Beesmas Panda" for the Beesmas quest of Panda Bear.
"Log pianterpractice" is any other quest of the quest log, by the letters of its title. "Beesmas" alone is the place where a new Beesmas quest goes when there is none yet. The key names the giver and not the quest, so a place
is kept when a giver has a new quest.
*/

; ---- the page ----
dm_AddPriorityPage()
{
	global
	local c
	TabCtrl.UseTab("Priority")
	dm_QuestSegments("Priority")
	MainGui.SetFont("w700")
	QuestCard := MainGui.Add("GroupBox", "x5 y43 w305 h215", "Quest Priority")
	MainGui.Add("GroupBox", "x315 y43 w180 h127", "Order")
	MainGui.Add("GroupBox", "x315 y174 w180 h84", "Pinned Quests")
	MainGui.SetFont("s8 cDefault Norm", "Tahoma")
	QuestList := UiOrder(MainGui.Add("Text", "x11 y58 w293 h192"), dm_QuestMoved, dm_QuestTicked)

	(c := MainGui.Add("CheckBox", "x322 y60 w165 vQuestPriorityCheck Checked" QuestPriorityCheck, "Use the quest priority")).Section := "Quests", c.OnEvent("Click", (ctrl, *) => (dm_saveConfig(ctrl), dm_QuestOrderShow()))
	(c := MainGui.Add("CheckBox", "x322 y76 w165 vLogQuestCheck Disabled Checked" LogQuestCheck, "Other quests of the quest log")).Section := "Quests", c.OnEvent("Click", (ctrl, *) => (dm_saveConfig(ctrl), dm_QuestOrderShow()))
	MainGui.Add("Text", "x322 y94 w166 h50 +BackgroundTrans cMuted", "Tick the quests to do and drag them into order. The macro does the highest one that it can work on.")
	MainGui.Add("Button", "x322 y146 w80 h18 vQuestOrderReset", "Reset Order").OnEvent("Click", dm_QuestOrderReset)
	MainGui.Add("Button", "x408 y146 w80 h18 vQuestStepsShow", "Objectives").OnEvent("Click", dm_BeesmasList)

	(c := MainGui.Add("CheckBox", "x322 y191 w165 vQuestPinCheck Disabled Checked" QuestPinCheck, "Pin the quests in the game")).Section := "Quests", c.OnEvent("Click", dm_saveConfig)
	MainGui.Add("Text", "x322 y209 w166 h44 +BackgroundTrans cMuted", "Pins the first two quests of the list and unpins all others. Without the priority the pins are left alone.")
	TabCtrl.UseTab()
	dm_QuestOrderShow()
}
; the two buttons above the pages Quests and Priority
dm_QuestSegments(page)
{
	for i, item in [["Quests", "Quests"], ["Priority", "Priority"]]
	{
		c := MainGui.Add("Button", "x" (i = 1 ? 4 : 250) " y21 w246 h18" (item[2] = page ? " Disabled" : ""), item[1])
		c.UiLook := "segment", c.OnEvent("Click", Go.Bind(item[2]))
	}
	Go(to, *)
	{
		if (to = "Priority")
			dm_QuestOrderShow()
		dm_ShowPage(to)
	}
}
dm_QuestOrderShow()
{
	try
	{
		QuestCard.GetPos(, &y, , &h), QuestList.c.GetPos(, &top), QuestList.c.Move(, , , y+h-top-14) ; down to the end of its box
		rows := dm_QuestRows()
		if !QuestPriorityCheck ; dimmed, but it can still be put in order
			for row in rows
				row.on := 0
		QuestList.Set(rows)
	}
}
; a row was dragged to the place under the row "after", or to the top
dm_QuestMoved(key, after)
{
	global QuestOrder
	keys := dm_QuestKeys(), at := 1
	for i, k in keys
		if (k = key)
		{
			keys.RemoveAt(i)
			break
		}
	for i, k in keys
		if (after != "" && k = after)
			at := i+1
	keys.InsertAt(at, key), dm_QuestOrderSave(keys)
}
dm_QuestOrderSave(keys)
{
	global QuestOrder
	text := ""
	for k in keys
		text .= (A_Index > 1 ? "," : "") k
	QuestOrder := text
	IniWrite QuestOrder, "settings\dm_config.ini", "Quests", "QuestOrder"
}
dm_QuestOrderReset(*)
{
	global QuestOrder := ""
	dm_QuestOrderSave(dm_QuestKeys()), dm_QuestOrderShow()
}

; a tick box was clicked
dm_QuestTicked(key, on)
{
	global
	local kind, name, other, list := "", off := Map()
	if (key ~= "^(Polar|Black|Bucko|Riley|Brown|Honey|Beesmas)$")
	{
		name := key "QuestCheck", %name% := on
		IniWrite on, "settings\dm_config.ini", "Quests", name
		try MainGui[name].Value := on
		return dm_QuestOrderShow()
	}
	Loop Parse QuestOff, ","
		if (A_LoopField != "")
			off[A_LoopField] := 1
	kind := (InStr(key, "Beesmas") = 1) ? "Beesmas" : "Log", name := kind "QuestCheck"
	if on
	{
		if !%name% ; all quests of its kind were off: only this one goes on
		{
			for other in dm_QuestKeys()
				if (InStr(other, kind " ") = 1)
					off[other] := 1
			%name% := 1
			IniWrite 1, "settings\dm_config.ini", "Quests", name
			try MainGui[name].Value := 1
		}
		if off.Has(key)
			off.Delete(key)
	}
	else
		off[key] := 1
	for other in off
		list .= (list = "" ? "" : ",") other
	QuestOff := list
	IniWrite QuestOff, "settings\dm_config.ini", "Quests", "QuestOff"
	dm_QuestOrderShow()
}
; is this quest one that is done by the rules for the whole log?
dm_IsLogQuest(quest) => quest.beesmas || (quest.letters != "" && InStr(dm_QuestKey(quest), "Log ") = 1)
; is it switched on? quest = a quest, or its key
dm_LogOn(quest)
{
	key := IsObject(quest) ? dm_BeesmasKey(quest) : quest
	return ((InStr(key, "Beesmas") = 1) ? BeesmasQuestCheck : LogQuestCheck) && !InStr("," QuestOff ",", "," key ",")
}

; switches the priority on or off, from Discord
dm_QuestPrioritySet(on)
{
	global QuestPriorityCheck := on
	IniWrite on, "settings\dm_config.ini", "Quests", "QuestPriorityCheck"
	try MainGui["QuestPriorityCheck"].Value := on
	dm_QuestOrderShow()
}

; from Discord: "Black Bear|Black|0|1" = name, giver, only the Beesmas quest, new place. "enable", "disable". "" = only show the list
dm_QuestPriorityAsk(ask)
{
	global QuestOrder := IniRead("settings\dm_config.ini", "Quests", "QuestOrder", QuestOrder)
	text := "", rows := dm_QuestRows()
	if (ask = "enable" || ask = "disable")
	{
		dm_QuestPrioritySet(ask = "enable")
		text := (QuestPriorityCheck ? "The quest priority is on. From its next look at the quests the macro follows this list." : "The quest priority is off. From its next look at the quests the macro does them in its usual order and leaves the pins alone. Your list is kept.") "`n`n"
	}
	else if (ask != "")
	{
		part := StrSplit(ask, "|"), place := Integer(part[4]), own := [], rest := [], off := 1
		for row in rows
			if IsOwn(row.key)
				own.Push(row), off := off && !row.on
		if !own.Length
			text := part[1] (part[3] ? " has no Beesmas quest" : " has no quest") " in the list now, so nothing was moved."
		else if (place < 1)
			text := "Choose a place from 1 to " rows.Length "."
		else
		{
			if !off ; a quest that is switched off doesn't take the place of one that is on
				Loop own.Length
					if !own[own.Length-A_Index+1].on
						own.RemoveAt(own.Length-A_Index+1)
			for row in rows
			{
				for o in own
					if (o = row)
						continue 2
				rest.Push(row.key)
			}
			place := Min(place, rest.Length+1), after := (place > 1) ? rest[place-1] : ""
			for o in own
				dm_QuestMoved(o.key, after), after := o.key
			dm_QuestOrderShow(), rows := dm_QuestRows()
			text := part[1] " is now at place " place (own.Length > 1 ? " to " place+own.Length-1 : "") "." (off ? " Its quests are switched off, so it isn't done yet." : QuestPriorityCheck ? " This counts from the next look at the quests." : " The quest priority is off, so this counts once it is switched on.")
		}
		text .= "`n`n"
	}
	text .= "**Quest priority**" (QuestPriorityCheck ? "" : " (off)")
	for row in rows
		text .= "`n" A_Index ". " row.text (row.note = "" ? "" : " (" row.note ")") (row.tick ? "" : " (off)")
	return text

	IsOwn(key) => (part[2] = "") ? InStr(key, "Beesmas") = 1 : (key = "Beesmas " part[2] || (!part[3] && (key = part[2] || (InStr(key, "Log ") = 1 && Giver(key) = part[2]))))
	Giver(key)
	{
		for quest in dm_BeesmasKnown()
			if (!quest.beesmas && dm_BeesmasKey(quest) = key)
				return dm_QuestGiver(quest)
		return ""
	}
}

; ---- the order ----
; the quests of the log apart from the repeatable ones: as read, or before that as they were read last time
dm_BeesmasKnown()
{
	if BeesmasQuests.Length
		return BeesmasQuests
	list := []
	for beesmas, known in Map(1, BeesmasQuestProgress, 0, LogQuestProgress)
	{
		if (known = "" || known = "Unknown")
			continue
		Loop Parse known, "|"
			if (SubStr(A_LoopField, 1, 4) != "    ")
				list.Push({title: A_LoopField, letters: dm_Letters(A_LoopField), beesmas: beesmas, page: 0, steps: []})
			else if list.Length
				list[list.Length].steps.Push({text: RegExReplace(RegExReplace(A_LoopField, "^\s*(Done|\d+%): "), "  \([^()]*\)$"), done: InStr(A_LoopField, "    Done: ") = 1})
	}
	return list
}
dm_BeesmasKey(quest) => !quest.beesmas ? dm_LogKey(quest) : "Beesmas " ((giver := dm_BeesmasGiver(quest)) ? giver : SubStr(quest.letters, 1, 30))
; "Log " and the letters of the title. Windows can read a letter in another way next time, so a key that is known already and differs in one
; letter is the same quest
dm_LogKey(quest)
{
	static same := Map()
	letters := SubStr(quest.letters, 1, 40)
	if (letters = "")
		return ""
	if same.Has(letters)
		return same[letters]
	Loop Parse QuestOrder "," QuestOff, ","
		if (InStr(A_LoopField, "Log ") = 1 && dm_NearlySame(SubStr(A_LoopField, 5), letters))
			return same[letters] := A_LoopField
	return same[letters] := "Log " letters
}
dm_NearlySame(a, b)
{
	if (a = b)
		return 1
	if (Min(StrLen(a), StrLen(b)) < 9 || Abs(StrLen(a)-StrLen(b)) > 1)
		return 0
	start := end := 0, short := Min(StrLen(a), StrLen(b))
	while (start < short && SubStr(a, start+1, 1) = SubStr(b, start+1, 1))
		start++
	while (end < short-start && SubStr(a, -1-end, 1) = SubStr(b, -1-end, 1))
		end++
	return start+end >= Max(StrLen(a), StrLen(b))-2 ; "m" can be read as "rn"
}
; all keys in the order of the player. New Beesmas quests go below the ones that stand together, new other quests to the end
dm_QuestKeys()
{
	keys := [], known := Map(), last := 0
	Loop Parse QuestOrder, ","
		if (A_LoopField != "" && !known.Has(A_LoopField))
			keys.Push(A_LoopField), known[A_LoopField] := 1
	for k in ["Beesmas", "Polar", "Black", "Bucko", "Riley", "Brown", "Honey"]
		if !known.Has(k)
			keys.Push(k), known[k] := 1
	for i, k in keys ; the end of the Beesmas quests that stand together
		if (k = "Beesmas" || (last = i-1 && InStr(k, "Beesmas") = 1))
			last := i
	for quest in dm_BeesmasKnown()
		if (!known.Has(k := dm_BeesmasKey(quest)) && k != "")
		{
			if quest.beesmas
				keys.InsertAt(++last, k)
			else
				keys.Push(k)
			known[k] := 1
		}
	return keys
}
; the rows of the list: what is in the order and exists now
dm_QuestRows()
{
	static names := Map("Polar", "Polar Bear", "Black", "Black Bear", "Bucko", "Bucko Bee", "Riley", "Riley Bee", "Brown", "Brown Bear", "Honey", "Honey Bee")
	quests := Map(), rows := []
	for quest in dm_BeesmasKnown()
		quests[dm_BeesmasKey(quest)] := quest
	pinned := Map()
	if IsObject(QuestLog)
		for quest in QuestLog
			if quest.pin
				pinned[dm_QuestKey(quest)] := 1
	for k in dm_QuestKeys()
	{
		note := "", on := dm_LogOn(k)
		if quests.Has(k)
		{
			quest := quests[k], done := can := 0, text := (quest.title = "") ? SubStr(k, 9) "'s Beesmas quest" : StrReplace(quest.title, "•", " ")
			for step in quest.steps
				done += step.done ? 1 : 0, can := can || (!step.done && dm_BeesmasStep(step.text).do != "you")
			note := done " of " quest.steps.Length
			if (!can && done < quest.steps.Length)
				note .= ", needs you"
		}
		else if (k = "Beesmas")
		{
			for other in quests
				if (InStr(other, "Beesmas ") = 1)
					continue 2
			text := "Beesmas quests"
		}
		else if names.Has(k)
		{
			on := %k%QuestCheck, lines := StrSplit(%k%QuestProgress, "|"), text := names[k]
			if (k = "Honey")
				text .= ": Honey Hunt"
			else if (lines.Length > 1)
			{
				text .= ": " lines[1], done := 0
				for line in lines
					done += (line ~= ": Complete$") ? 1 : 0
				note := done " of " lines.Length-1
			}
		}
		else
			continue ; a giver without a quest now
		if (on && pinned.Has(k))
			note := "Pinned" (note = "" ? "" : ", " note)
		if (on && (again := dm_QuestAside(k)))
			note := "No progress, again at " FormatTime(DateAdd(A_Now, again-nowUnix(), "S"), "HH:mm")
		rows.Push({key: k, text: text, note: note, on: on, tick: on})
	}
	return rows
}
; the Beesmas quests in the order of the player
dm_BeesmasSorted()
{
	if !QuestPriorityCheck
		return BeesmasQuests
	sorted := []
	for k in dm_QuestKeys()
		for quest in BeesmasQuests
			if (dm_BeesmasKey(quest) = k)
				sorted.Push(quest)
	return sorted
}

; after a trip for a quest, before the log is read again: the next trip starts at the hive, and the bees sleep while the log is read
dm_QuestHome()
{
	if (!HiveConfirmed && FieldAt = "" && !dm_NightInterrupt())
		dm_Reset()
}

; ---- the turn of the quests in the main loop ----
; From the top of the list down: the first quest that has something to gather is the one to gather for. The quests below it are
; only looked after: handed in when they are finished, and read again now and then
dm_QuestRotate()
{
	global QuestGatherField, QuestGatherFieldSlot, RotateQuest, QuestOrder, QuestPinCheck, QuestPriorityCheck, QuestOff
		, PolarQuestCheck, BlackQuestCheck, BuckoQuestCheck, RileyQuestCheck, BrownQuestCheck, HoneyQuestCheck, BeesmasQuestCheck, LogQuestCheck
	static beesmasTurn := 0
	if (dm_NightInterrupt() || dm_MondoInterrupt() || dm_GatherBoostInterrupt())
		return
	; the list can be changed in a second window of the macro, in another Windows session
	QuestOrder := IniRead("settings\dm_config.ini", "Quests", "QuestOrder", QuestOrder)
	if IsInteger(value := IniRead("settings\dm_config.ini", "Quests", "QuestPinCheck", QuestPinCheck))
		QuestPinCheck := Integer(value)
	if IsInteger(value := IniRead("settings\dm_config.ini", "Quests", "QuestPriorityCheck", QuestPriorityCheck))
		QuestPriorityCheck := Integer(value)
	QuestOff := IniRead("settings\dm_config.ini", "Quests", "QuestOff", QuestOff)
	for name in ["Polar", "Black", "Bucko", "Riley", "Brown", "Honey", "Beesmas", "Log"]
		if ((value := IniRead("settings\dm_config.ini", "Quests", name "QuestCheck", "")) != "" && IsInteger(value))
			%name%QuestCheck := Integer(value)
	if !(BlackQuestCheck || BrownQuestCheck || BuckoQuestCheck || RileyQuestCheck || HoneyQuestCheck || PolarQuestCheck || BeesmasQuestCheck || LogQuestCheck)
	{
		if (!QuestLogRead && dm_Ocr.Ready()) ; nothing is ticked: the log is read once, so that there is a list to tick quests in
			dm_OpenMenu("questlog"), dm_LogScan(), dm_OpenMenu(), dm_QuestOrderShow()
		return
	}
	; whatever the quests say, the next trip starts at the hive. So go there first: the log takes up to 30 seconds to read, and the bees sleep
	; about as long after a reset. Not when it walked straight on to the field of the next quest step
	if (!HiveConfirmed && FieldAt = "")
	{
		dm_Reset()
		if (dm_NightInterrupt() || dm_MondoInterrupt())
			return
	}
	dm_OpenMenu("questlog")
	if !QuestPriorityCheck
	{
		dm_QuestUsual(), dm_QuestOrderShow()
		return
	}

	best := beesmas := 0
	for row in dm_QuestRows()
	{
		if !row.on
			continue
		if (row.key ~= "^(Beesmas|Log )")
		{
			if !beesmas ; all of them have one turn, at the first of them
			{
				if (best && (beesmasTurn := !beesmasTurn))
					beesmas := {field: "None"}
				else
					dm_BeesmasQuest(), beesmas := Found()
			}
			if (!best && beesmas.field != "None" && (row.key = beesmas.key || row.key = "Beesmas"))
				best := beesmas
		}
		else if (!best || row.key = "Honey")
		{
			dm_%row.key%Quest()
			if (row.key != "Honey" && (now := Found()).field != "None")
				best := now
		}
		else
			dm_QuestLookAfter(row.key)
		if (dm_NightInterrupt() || dm_MondoInterrupt())
			break
	}
	if (!best && beesmas && beesmas.field != "None") ; the quest was new, so it wasn't in the list yet
		best := beesmas
	QuestGatherField := best ? best.field : "None", QuestGatherFieldSlot := best ? best.slot : 0
	if best
		RotateQuest := best.quest
	if !(dm_NightInterrupt() || dm_MondoInterrupt())
		dm_PinQuests()
	dm_QuestOrderShow()

	Found()
	{
		dm_DropQuest() ; a quest that is put aside doesn't keep the others waiting
		f := {field: QuestGatherField, slot: QuestGatherFieldSlot, quest: RotateQuest, key: RotateQuest}
		if (RotateQuest = "Beesmas" || RotateQuest = "Log")
			for quest in BeesmasQuests
				if (quest.letters = BeesmasQuest)
					f.key := dm_BeesmasKey(quest)
		return f
	}
}
; the usual order, without the priority: the Beesmas quests every second time and when the others have nothing to gather, else Polar Bear,
; Black Bear, Bucko Bee, Riley Bee and Brown Bear
dm_QuestUsual()
{
	global QuestGatherField := "None"
	static beesmasTurn := 0
	if ((BeesmasQuestCheck || LogQuestCheck) && (beesmasTurn := !beesmasTurn))
	{
		dm_BeesmasQuest()
		if (!dm_DropQuest() && QuestGatherField != "None")
			return
	}
	dm_PolarQuest(), dm_DropQuest()
	if (QuestGatherField = "None")
	{
		dm_BlackQuest(), dropped := dm_DropQuest()
		if (!BlackQuestCheck || dropped || (BlackQuestComplete && nowUnix()-LastBlackQuest < 3600)) ; finished, but it can't be handed in yet
		{
			dm_BuckoQuest()
			if (!BuckoQuestCheck || BuckoQuestComplete = 2 || dm_DropQuest())
				dm_RileyQuest(), dm_DropQuest()
		}
	}
	if (QuestGatherField = "None")
		dm_BrownQuest(), dm_DropQuest()
	if (QuestGatherField = "None" && (BeesmasQuestCheck || LogQuestCheck) && !beesmasTurn)
		dm_BeesmasQuest(), dm_DropQuest()
	dm_HoneyQuest()
}
; the key of a quest from the log, "" when its title wasn't read
dm_QuestKey(quest)
{
	static names := Map("poiarbear", "Polar", "buckobee", "Bucko", "riieybee", "Riley", "biackbear", "Black", "brownbear", "Brown", "honeyhunt", "Honey")
	if quest.beesmas
		return dm_BeesmasKey(quest)
	for start, key in names
		if InStr(quest.letters, start)
			return key
	return dm_LogKey(quest)
}

; ---- pins in the game ----
; A ticked quest is shown at the left of the screen while the quest menu is closed. The game puts them in its own order, the newest
; quest at the top, and shows no more than two. So the order can only be kept by choosing which two are ticked
dm_PinWanted()
{
	wanted := []
	for row in dm_QuestRows()
	{
		if (!row.on || wanted.Length >= 2) ; the game shows no more than two (D, 2026-12-26)
			continue
		for quest in QuestLog
			if (dm_QuestKey(quest) = row.key && !dm_BeesmasReady(quest)) ; a finished one is handed in and gone
			{
				wanted.Push(quest)
				break
			}
	}
	return wanted
}
dm_PinQuests()
{
	global QuestLog
	static failed := Map()
	if (!QuestPinCheck || !dm_Ocr.Ready() || !IsObject(QuestLog) || !QuestLog.Length)
		return
	GetRobloxClientPos(GetRobloxHWND())
	wanted := dm_PinWanted(), change := [], known := Map(), note := ""
	for quest in QuestLog
	{
		if known.Has(key := quest.beesmas " " quest.letters) ; read twice, at the end of one page and the start of the next: the first counts
			continue
		known[key] := 1, want := 0
		for w in wanted
			want := want || (w = quest)
		note .= " | " quest.title (quest.pin ? " (pinned)" : "") (want ? " (wanted)" : "")
		if (want != quest.pin && !(failed.Has(quest.letters) && nowUnix()-failed[quest.letters] < 1800))
			change.Push(quest)
	}
	if !change.Length
		return
	dm_setShiftLock(0), dm_OpenMenu("questlog"), ActivateRoblox()
	text := ""
	for quest in change
	{
		want := !quest.pin
		if dm_PinSet(quest, want)
			text .= (text = "" ? "" : "`n") (want ? "Pinned: " : "Unpinned: ") quest.title
		else
			failed[quest.letters] := nowUnix()
	}
	if (text != "")
	{
		dm_AppendFile("settings\diagnostics\quests\pins.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") " " StrReplace(text, "`n", ", ") note "`n") ; to see why
		dm_setStatus("Quests", text)
	}
}
; ticks the box of a quest, or takes the tick away. Returns whether that worked
dm_PinSet(quest, want)
{
	global QuestLog
	hwnd := GetRobloxHWND(), GetRobloxClientPos(hwnd), offsetY := GetYOffset(hwnd)
	dm_LogTop()
	Loop quest.page-1
		Wheel("Down", 50)
	at := quest.page
	Loop 4 ; a finished step makes a quest above it shorter or longer, so it can have moved a little
	{
		Sleep 400
		for seen in dm_LogPage(&pBM)
			if (seen.beesmas = quest.beesmas && (seen.letters = quest.letters || (seen.steps.Length && quest.steps.Length && dm_Letters(seen.steps[1].text) = dm_Letters(quest.steps[1].text))))
			{
				Gdip_DisposeImage(pBM), QuestLog.last := at
				if (seen.pin != want)
				{
					Loop 3 ; the first click after the menu has opened is lost sometimes
					{
						dm_SendEvent "{Click " windowX+291 " " windowY+offsetY+140+seen.top+15 " 0}"
						Sleep 60
						Click
						dm_SendEvent "{Click " windowX+350 " " windowY+offsetY+100 " 0}"
						Sleep 500
						pin := !want
						for again in dm_LogPage(&pBM)
							if (again.beesmas = seen.beesmas && Abs(again.top-seen.top) < 5)
								pin := again.pin
						Gdip_DisposeImage(pBM)
					} until (pin = want)
					if (pin != want)
						return Failed("3 clicks at " seen.top)
				}
				quest.pin := want
				return 1
			}
		Gdip_DisposeImage(pBM)
		if (A_Index = 1)
			Loop Min(3, at-1)
				Wheel("Up", 50), at--
		else
			Loop 3
				Wheel("Down", 50), at++
	}
	QuestLog.last := at
	return Failed("not found")

	Failed(why) ; kept, to see what was in the way
	{
		text := ""
		for seen in dm_LogPage(&pBM)
			text .= " | " seen.title " " seen.top " pin " seen.pin
		Gdip_DisposeImage(pBM)
		dm_AppendFile("settings\diagnostics\quests\pins.txt", FormatTime(, "yyyy-MM-dd HH:mm:ss") " " quest.title " page " quest.page " wanted " want ": " why text "`n")
		dm_SaveQuestLog("Polar")
		return 0
	}

	Wheel(way, pause)
	{
		MouseMove windowX+30, windowY+offsetY+200, 5
		dm_SendInput "{Wheel" way "}"
		Sleep pause
	}
}
; a quest further down the list
dm_QuestLookAfter(giver)
{
	static readAt := Map(), names := Map("Polar", "poiarbear", "Bucko", "buckobee", "Riley", "riieybee", "Black", "biackbear", "Brown", "brownbear")
	ready := 0
	if IsObject(QuestLog)
		for quest in QuestLog ; as it was read last
			if (!quest.beesmas && InStr(quest.letters, names[giver]) && dm_BeesmasReady(quest))
				ready := 1
	if (!ready && readAt.Has(giver) && nowUnix()-readAt[giver] < 900)
		return
	readAt[giver] := nowUnix()
	if !ready
		dm_%giver%QuestProg(), ready := (%giver%QuestComplete = 1)
	if ready
		dm_%giver%Quest()
}
