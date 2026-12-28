/*
Diablo Macro - reads the quest log: its quests, their steps and how far they are
Written for Diablo Macro on 2026-12-25. Licensed under GPL-3.0, see LICENSE.md.

One look at the log answers for every quest giver. Before, every giver scrolled through the log and searched it for pictures, and
since the Beesmas 2026 update those pictures don't match any more. It needs the text recognition of Windows (lib\ReadText.ahk);
without it the quests are searched for the old way.
A quest is {title, letters, beesmas, page, steps, pin}, pin being 1 when its box at the right is ticked. A step is {text, color, fill, done}: color is that of its bar at the left,
fill the length of the green part in pixels, and done is 1 when the bar is neither red nor partly green.
*/

dm_ColorNear(c, d) => Abs((c >> 16 & 255)-(d >> 16 & 255)) < 6 && Abs((c >> 8 & 255)-(d >> 8 & 255)) < 6 && Abs((c & 255)-(d & 255)) < 6

; the quests in a picture of the log, whose left side has to be the left side of the log. Steps that are cut off at the bottom are left out
dm_LogRead(pBM)
{
	static width := 306
	Gdip_GetImageDimensions(pBM, &w, &h)
	quests := [], y := 0
	while (y < h-40)
	{
		c := Gdip_GetPixel(pBM, 2, y) & 0xFFFFFF, beesmas := dm_ColorNear(c, 0x3BB058)
		if !(beesmas || dm_ColorNear(c, 0xE5F0F7))
		{
			y++
			continue
		}
		top := y
		while (y < h && dm_ColorNear(Gdip_GetPixel(pBM, 2, y) & 0xFFFFFF, c))
			y++
		if (y-top < 27 || y-top > 33 || y >= h) ; cut off, or something else of this colour
			continue
		body := beesmas ? 0xD02F1D : 0x96C3DE, first := y
		if !dm_ColorNear(Gdip_GetPixel(pBM, 2, y+2) & 0xFFFFFF, body)
			continue
		while (y < h && (dm_ColorNear(Gdip_GetPixel(pBM, 2, y) & 0xFFFFFF, body) || y < first+2))
			y++
		quest := {title: "", letters: "", beesmas: beesmas, page: 0, steps: [], top: top, first: first, pin: 0}
		Loop (y-first+2) // 50
		{
			at := first + 10 + 50*(A_Index-1), c := Gdip_GetPixel(pBM, 26, at+5) & 0xFFFFFF, fill := 0
			if (c = 0x6EFF60)
				while (fill < 288 && (Gdip_GetPixel(pBM, 9+fill, at+5) & 0xFFFFFF) != 0xF46C55)
					fill++
			quest.steps.Push({text: "", color: c, fill: fill, done: (c != 0x6EFF60 && c != 0xF46C55), y: at})
		}
		Loop 12 ; the box: a white tick on grey
		{
			x := 284 + A_Index
			Loop 12
				if ((Gdip_GetPixel(pBM, x, top+8+A_Index) & 0xFF00) > 0xBE00)
					quest.pin++
		}
		quest.pin := quest.pin > 8
		quests.Push(quest)
	}
	if !quests.Length
		return quests
	pLog := Gdip_CreateBitmap(width, h), g := Gdip_GraphicsFromImage(pLog)
	Gdip_DrawImage(g, pBM, 0, 0, width, h, 0, 0, width, h)
	for quest in quests ; the face and the box beside a title are read as letters otherwise
		for part in [[0, 42], [276, width-276]]
			b := Gdip_BrushCreateSolid(quest.beesmas ? 0xFF3BB058 : 0xFFE5F0F7), Gdip_FillRectangle(g, b, part[1], quest.top, part[2], quest.first-quest.top), Gdip_DeleteBrush(b)
	Gdip_DeleteGraphics(g)
	for line in dm_Ocr.Lines(pLog)
	{
		middle := line.y + line.h/2
		for quest in quests
		{
			if (middle > quest.top && middle < quest.first)
			{
				if (line.x + line.w > 60) ; the face at the left is read as a letter sometimes
					quest.title .= (quest.title = "" ? "" : " ") line.text
				break
			}
			for step in quest.steps
				if (middle > step.y && middle < step.y+40)
				{
					step.text .= (step.text = "" ? "" : " ") line.text
					break 2
				}
		}
	}
	Gdip_DisposeImage(pLog)
	for quest in quests
	{
		quest.title := RegExReplace(quest.title, "(\s+\W?[O0oD]?\W?|\W+)$"), quest.letters := dm_Letters(quest.title) ; the box at the right is read as an O or a bracket
		for step in quest.steps
			if (RegExMatch(step.text, "i)(complete!|complete[.,l1]?(\s*11)?$|complete\W? talk)") && !RegExMatch(step.text, "\d\s?/\s?\d")) ; not "Complete 99,999 Honey Conversion Links. 13/99,999"
				step.done := 1, step.color := 0x88DD77
	}
	return quests
}
; what is on the screen now
dm_LogPage(&pBM := 0)
{
	GetRobloxClientPos(hwnd := GetRobloxHWND()), offsetY := GetYOffset(hwnd)
	pBM := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+140 "|306|" windowHeight-offsetY-140)
	return dm_LogRead(pBM)
}
; scrolls to the top of the log: up until nothing moves any more, because with many quests it is longer than 60 notches
dm_LogTop()
{
	GetRobloxClientPos(hwnd := GetRobloxHWND()), offsetY := GetYOffset(hwnd), last := 0
	Loop 12
	{
		MouseMove windowX+30, windowY+offsetY+200, 5
		Loop 25 ; quickly: when the game misses a notch, the next round makes up for it
		{
			dm_SendInput "{WheelUp}"
			Sleep 15
		}
		Sleep 350
		pBM := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|200|400")
		same := last && Gdip_ImageSearch(pBM, last, , , , , , 20) = 1
		if last
			Gdip_DisposeImage(last)
		last := pBM
		if same
			break
	}
	Gdip_DisposeImage(last)
}
; reads the whole log, from the top to the bottom
dm_LogScan()
{
	global QuestLog, QuestLogRead
	dm_setShiftLock(0), dm_OpenMenu("questlog"), ActivateRoblox()
	GetRobloxClientPos(hwnd := GetRobloxHWND()), offsetY := GetYOffset(hwnd)
	dm_LogTop()
	log := [], last := 0, page := 1, below := 0, gone := 0, start := A_TickCount, noTitle := 0
	Loop 100
	{
		list := dm_LogPage(&pBM), same := 0
		; without titles this isn't the log (the game hangs, or something else is on the screen), and it can't take longer than this
		titles := 0
		for quest in list
			titles += (quest.letters != "")
		noTitle := titles ? 0 : noTitle + 1
		if (noTitle >= 6 || A_TickCount - start > 75000)
		{
			Gdip_DisposeImage(pBM), page -= gone
			break
		}
		if last ; the same as before: the end of the log
			pPart := Gdip_CloneBitmapArea(last, 30, 40, 200, 400), same := (Gdip_ImageSearch(pBM, pPart, , 30, 40, 230, 440, 20) = 1), Gdip_DisposeImage(pPart), Gdip_DisposeImage(last)
		last := pBM
		if same
		{
			page -= gone
			break
		}
		if below ; the quest that was at the bottom: it says how far the log has really moved
		{
			at := 0
			for quest in list
				if (quest.beesmas = below.beesmas && quest.letters != "" && below.letters != "" && (InStr(quest.letters, below.letters) || InStr(below.letters, quest.letters)))
					at := quest
			if at
				page += Round((below.top-at.top)/100) - gone
			else if (gone > 1) ; it went past the top
			{
				MouseMove windowX+30, windowY+offsetY+200, 5
				dm_SendInput "{WheelUp}"
				page--, gone--
				Sleep 350
				continue
			}
		}
		for quest in list
		{
			if !quest.steps.Length
				continue
			quest.page := page, first := dm_Letters(quest.steps[1].text)
			for i, known in log
				if (known.beesmas = quest.beesmas && ((quest.letters != "" && known.letters = quest.letters) || first = dm_Letters(known.steps[1].text))) ; a title isn't always read in the same way
				{
					title := (StrLen(known.title) > StrLen(quest.title)) ? known : quest
					if (quest.steps.Length > known.steps.Length)
						log[i] := quest
					log[i].title := title.title, log[i].letters := title.letters, log[i].pin := quest.pin
					continue 2
				}
			log.Push(quest)
		}
		; everything above the last title is read, so that one goes to the top: a notch of the wheel is 100 pixels
		below := list.Length ? list[list.Length] : 0, gone := below ? Max(1, (below.top-10)//100) : 1
		Loop gone
		{
			MouseMove windowX+30, windowY+offsetY+200, 5
			dm_SendInput "{WheelDown}"
			Sleep 30
		}
		page += gone
		Sleep 350 ; until it has stopped moving
	}
	if last
		Gdip_DisposeImage(last)
	QuestLog := log, QuestLogRead := A_TickCount
	dm_LogKeep()
	log.last := page, text := ""
	for quest in log
	{
		text .= "[" quest.page "] " quest.title (quest.beesmas ? " (Beesmas)" : "") "`n"
		for step in quest.steps
			text .= "    " (step.done ? "done  " : Format("{:3}%  ", step.fill*100//288)) step.text "`n"
	}
	try DirCreate("settings\diagnostics\quests"), FileOpen("settings\diagnostics\quests\quest log.txt", "w", "UTF-8").Write(FormatTime(, "yyyy-MM-dd HH:mm:ss") "`n" text)
	MouseMove windowX+350, windowY+offsetY+100
	return log
}
; scrolls the log to a quest, so that the next look finds it at once
dm_LogScrollTo(quest)
{
	global QuestLog
	if !(quest.page && QuestLog.HasOwnProp("last") && quest.page < QuestLog.last)
		return
	GetRobloxClientPos(hwnd := GetRobloxHWND()), offsetY := GetYOffset(hwnd)
	Loop QuestLog.last - quest.page
	{
		MouseMove windowX+30, windowY+offsetY+200, 5
		dm_SendInput "{WheelUp}"
		Sleep 50
	}
	QuestLog.last := quest.page
	MouseMove windowX+350, windowY+offsetY+100
	Sleep 200
}
; the quest of a giver: "" = the log can't be read (search the old way), 0 = not in the log
; test(quest) says whether it is the one
dm_LogFind(test)
{
	global QuestLog, QuestLogRead
	if !dm_Ocr.Ready()
		return ""
	fresh := (QuestLogRead && A_TickCount-QuestLogRead < 45000)
	Loop 4 ; it can still be opening
	{
		list := dm_LogPage(&pBM), Gdip_DisposeImage(pBM)
		for quest in list
			if (test(quest) && quest.steps.Length && !Short(quest))
				return quest
		if (list.Length || fresh)
			break
		Sleep 400
	}
	; the whole log takes 15 to 30 seconds, one quest in it 2 to 5. Right after a reset the bees sleep meanwhile, so then the whole log is read when
	; it is 10 minutes old, and otherwise at the hive when it is 30 minutes old. In a field the character would only stand still for it
	if (!fresh && QuestLogRead && IsObject(QuestLog) && QuestLog.Length
		&& (!HiveConfirmed || A_TickCount-QuestLogRead < (nowUnix()-resetTime < 20 ? 600000 : 1800000)))
	{
		known := 0
		for i, quest in QuestLog
			if (test(quest) && (!known || quest.steps.Length > QuestLog[known].steps.Length))
				known := i
		if (known && (quest := Again(known))) ; when it isn't there, its title may only have been misread: read the whole log again
			return (test(quest), quest)
	}
	if !fresh
		dm_LogScan()
	best := 0
	for quest in QuestLog ; a title that was read in two ways is in it twice
		if (test(quest) && (!best || quest.steps.Length > best.steps.Length))
			best := quest
	if best
		return (test(best), dm_LogScrollTo(best), best)
	return QuestLog.Length ? 0 : ""

	; goes straight to the place where this quest was, and reads it there. 0 = not there any more
	Again(i)
	{
		was := QuestLog[i]
		if !was.page
			return 0
		dm_setShiftLock(0), dm_OpenMenu("questlog"), ActivateRoblox()
		GetRobloxClientPos(hwnd := GetRobloxHWND()), offsetY := GetYOffset(hwnd)
		; the log is still where it was left: straight from there, and only when the quest isn't found by way of the top
		if (QuestLog.HasOwnProp("last") && (quest := Look(was.page, QuestLog.last)))
			return quest
		dm_LogTop(), at := 1
		for to in [was.page, was.page-2, was.page+2] ; a finished step makes a quest above it shorter or longer
		{
			if (quest := Look(to := Max(1, to), at))
				return quest
			at := to
		}
		return 0

		Look(to, at) ; scrolls from page "at" to page "to" and reads what is there
		{
			Loop Abs(to-at)
			{
				MouseMove windowX+30, windowY+offsetY+200, 5
				dm_SendInput "{Wheel" ((to > at) ? "Down" : "Up") "}"
				Sleep 30
			}
			QuestLog.last := to
			Sleep 350
			for quest in (list := dm_LogPage(&pBM), Gdip_DisposeImage(pBM), list)
				if (test(quest) && quest.steps.Length >= was.steps.Length)
				{
					quest.page := to, QuestLog[i] := quest
					MouseMove windowX+350, windowY+offsetY+100
					return quest
				}
			return 0
		}
	}
	; is a part of it out of sight?
	Short(quest)
	{
		if !IsObject(QuestLog)
			return 1
		for known in QuestLog
			if (known.beesmas = quest.beesmas && dm_NearlySame(known.letters, quest.letters)) ; a letter is read in another way now and then
				return quest.steps.Length < known.steps.Length
		return 1
	}
}
; the quest of a giver of the macro ("Polar", "Bucko" ...) with .name from the list of this giver's quests
dm_LogQuest(giver, quests := "")
{
	global QuestLogFill
	static who := Map("Polar", "Polar Bear", "Bucko", "Bucko Bee", "Riley", "Riley Bee", "Black", "Black Bear", "Brown", "Brown Bear", "Honey", "Honey Hunt")
	letters := dm_Letters(who[giver]), found := ""
	quest := dm_LogFind(Mine)
	QuestLogFill[giver] := fills := []
	if !IsObject(quest)
		return quest
	quest.name := found
	for step in quest.steps
		fills.Push(dm_StepFill(step))
	return quest

	Mine(quest)
	{
		if (quest.beesmas || !InStr(quest.letters, letters))
			return 0
		found := ""
		if !quests
			return 1
		for name in quests ; the longest that fits, "Pine Trees" before "Pine"
			if (InStr(quest.letters, dm_Letters(name), , InStr(quest.letters, letters)+StrLen(letters)) && StrLen(name) > StrLen(found))
				found := name
		return found != ""
	}
}
dm_LogColor(quest, slot) => quest.steps.Has(slot) ? quest.steps[slot].color : 0x96C3DE
