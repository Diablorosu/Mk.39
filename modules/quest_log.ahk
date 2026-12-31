dm_ColorNear(c, d) => Abs((c >> 16 & 255)-(d >> 16 & 255)) < 6 && Abs((c >> 8 & 255)-(d >> 8 & 255)) < 6 && Abs((c & 255)-(d & 255)) < 6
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
		if (y-top < 27 || y-top > 33 || y >= h)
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
		Loop 12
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
	for quest in quests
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
				if (line.x + line.w > 60)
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
		quest.title := RegExReplace(quest.title, "(\s+\W?[O0oD]?\W?|\W+)$"), quest.letters := dm_Letters(quest.title)
		for step in quest.steps
			if (RegExMatch(step.text, "i)(complete!|complete[.,l1]?(\s*11)?$|complete\W? talk)") && !RegExMatch(step.text, "\d\s?/\s?\d"))
				step.done := 1, step.color := 0x88DD77
	}
	return quests
}
dm_LogPage(&pBM := 0)
{
	dm_GamePlace(hwnd := dm_Game()), offsetY := dm_GameTop(hwnd)
	pBM := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+140 "|306|" windowHeight-offsetY-140)
	return dm_LogRead(pBM)
}
dm_LogTop()
{
	dm_GamePlace(hwnd := dm_Game()), offsetY := dm_GameTop(hwnd), last := 0
	Loop 12
	{
		MouseMove windowX+30, windowY+offsetY+200, 5
		Loop 25
		{
			dm_SendInput "{WheelUp}"
			Sleep 15
		}
		Sleep 350
		pBM := Gdip_BitmapFromScreen(windowX+30 "|" windowY+offsetY+180 "|200|400")
		same := last && dm_Seen(pBM, last, , , , , , 20) = 1
		if last
			Gdip_DisposeImage(last)
		last := pBM
		if same
			break
	}
	Gdip_DisposeImage(last)
}
dm_LogFresh() => QuestLogRead > QuestLogSince && IsObject(QuestLog) && A_TickCount-QuestLogRead < QuestLogFor
; the log is open at the end of a quest trip: what it shows there counts, so that it stays shut at the hive
dm_LogAfterTrip(reason)
{
	if !(fieldOverrideReason = "Quest" && TopTabs.open = "questlog" && reason != "Mondo" && dm_Ocr.Ready())
		return
	if (!QuestLogRead || A_TickCount-QuestLogRead > 3600000)
		return dm_LogScan()
	list := dm_LogPage(&pBM), Gdip_DisposeImage(pBM), dm_LogSeen(list), dm_LogKeep()
}
dm_LogSeen(list)
{
	if !IsObject(QuestLog)
		return
	for quest in list
		for i, known in QuestLog
			if (quest.letters != "" && known.beesmas = quest.beesmas && known.letters = quest.letters && known.steps.Length = quest.steps.Length)
				quest.page := known.page, quest.title := known.title, QuestLog[i] := quest
}
; looks at some quests again, without reading the whole log
dm_LogRenew(quests)
{
	global QuestLogSince
	if !(quests.Length && QuestLogRead && dm_Ocr.Ready())
		return
	dm_setShiftLock(0), dm_OpenMenu("questlog"), QuestLogSince := A_TickCount
	for quest in quests
		Look(quest)
	QuestLogSince := 0, dm_LogKeep()
	Look(wanted) => dm_LogFind((q) => q.beesmas = wanted.beesmas && q.letters = wanted.letters, 0)
}
; the ticked quests that something else than gathering can move on
dm_LogMoving()
{
	list := []
	for quest in QuestLog
		if ((key := dm_QuestKey(quest)) ~= "^(Polar|Black|Bucko|Riley|Brown|Honey)$" ? %key%QuestCheck : dm_LogOn(quest))
			for step in quest.steps
				if (!step.done && ((plan := dm_BeesmasStep(step.text)).do ~= "^(bug|machine)$" || plan.HasOwnProp("from")))
				{
					list.Push(quest)
					break
				}
	return list
}
dm_LogScan()
{
	global QuestLog, QuestLogRead
	dm_setShiftLock(0), dm_OpenMenu("questlog"), dm_GameFront()
	dm_GamePlace(hwnd := dm_Game()), offsetY := dm_GameTop(hwnd)
	dm_LogTop()
	log := [], last := 0, page := 1, below := 0, gone := 0, start := A_TickCount, noTitle := 0
	Loop 100
	{
		list := dm_LogPage(&pBM), same := 0
		titles := 0
		for quest in list
			titles += (quest.letters != "")
		noTitle := titles ? 0 : noTitle + 1
		if (noTitle >= 6 || A_TickCount - start > 75000)
		{
			Gdip_DisposeImage(pBM), page -= gone
			break
		}
		if last
			pPart := Gdip_CloneBitmapArea(last, 30, 40, 200, 400), same := (dm_Seen(pBM, pPart, , 30, 40, 230, 440, 20) = 1), Gdip_DisposeImage(pPart), Gdip_DisposeImage(last)
		last := pBM
		if same
		{
			page -= gone
			break
		}
		if below
		{
			at := 0
			for quest in list
				if (quest.beesmas = below.beesmas && quest.letters != "" && below.letters != "" && (InStr(quest.letters, below.letters) || InStr(below.letters, quest.letters)))
					at := quest
			if at
				page += Round((below.top-at.top)/100) - gone
			else if (gone > 1)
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
				if (known.beesmas = quest.beesmas && ((quest.letters != "" && known.letters = quest.letters) || first = dm_Letters(known.steps[1].text)))
				{
					title := (StrLen(known.title) > StrLen(quest.title)) ? known : quest
					if (quest.steps.Length > known.steps.Length)
						log[i] := quest
					log[i].title := title.title, log[i].letters := title.letters, log[i].pin := quest.pin
					continue 2
				}
			log.Push(quest)
		}
		below := list.Length ? list[list.Length] : 0, gone := below ? Max(1, (below.top-10)//100) : 1
		Loop gone
		{
			MouseMove windowX+30, windowY+offsetY+200, 5
			dm_SendInput "{WheelDown}"
			Sleep 30
		}
		page += gone
		Sleep 350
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
dm_LogScrollTo(quest)
{
	global QuestLog
	if !(quest.page && QuestLog.HasOwnProp("last") && quest.page < QuestLog.last)
		return
	dm_GamePlace(hwnd := dm_Game()), offsetY := dm_GameTop(hwnd)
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
dm_LogFind(test, scan := 1)
{
	global QuestLog, QuestLogRead
	if !dm_Ocr.Ready()
		return ""
	fresh := dm_LogFresh()
	Loop 4
	{
		list := dm_LogPage(&pBM), Gdip_DisposeImage(pBM), dm_LogSeen(list)
		for quest in list
			if (test(quest) && quest.steps.Length && !Short(quest))
				return quest
		if (list.Length || fresh)
			break
		Sleep 400
	}
	if (!fresh && QuestLogRead && IsObject(QuestLog) && QuestLog.Length
		&& (!HiveConfirmed || A_TickCount-QuestLogRead < 3600000))
	{
		known := 0
		for i, quest in QuestLog
			if (test(quest) && (!known || quest.steps.Length > QuestLog[known].steps.Length))
				known := i
		if (known && (quest := Again(known)))
			return (test(quest), quest)
	}
	if (!fresh && !scan)
		return 0
	if !fresh
		dm_LogScan()
	best := 0
	for quest in QuestLog
		if (test(quest) && (!best || quest.steps.Length > best.steps.Length))
			best := quest
	if best
		return (test(best), dm_LogScrollTo(best), best)
	return QuestLog.Length ? 0 : ""
	Again(i)
	{
		was := QuestLog[i]
		if !was.page
			return 0
		dm_setShiftLock(0), dm_OpenMenu("questlog"), dm_GameFront()
		dm_GamePlace(hwnd := dm_Game()), offsetY := dm_GameTop(hwnd)
		if (QuestLog.HasOwnProp("last") && (quest := Look(was.page, QuestLog.last)))
			return quest
		dm_LogTop(), at := 1
		for to in [was.page, was.page-2, was.page+2]
		{
			if (quest := Look(to := Max(1, to), at))
				return quest
			at := to
		}
		return 0
		Look(to, at)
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
	Short(quest)
	{
		if !IsObject(QuestLog)
			return 1
		for known in QuestLog
			if (known.beesmas = quest.beesmas && dm_NearlySame(known.letters, quest.letters))
				return quest.steps.Length < known.steps.Length
		return 1
	}
}
dm_LogQuest(giver, quests := "", known := 0)
{
	global QuestLogFill
	static who := Map("Polar", "Polar Bear", "Bucko", "Bucko Bee", "Riley", "Riley Bee", "Black", "Black Bear", "Brown", "Brown Bear", "Honey", "Honey Hunt")
	letters := dm_Letters(who[giver]), found := ""
	if !dm_Ocr.Ready()
		return (QuestLogFill[giver] := [], "")
	if (known && dm_LogFresh() && QuestLog.Length)
	{
		quest := 0
		for entry in QuestLog
			if (Mine(entry) && (!quest || entry.steps.Length > quest.steps.Length))
				quest := entry
		IsObject(quest) && Mine(quest)
	}
	else
		dm_setShiftLock(0), dm_OpenMenu("questlog"), quest := dm_LogFind(Mine)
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
		for name in quests
			if (InStr(quest.letters, dm_Letters(name), , InStr(quest.letters, letters)+StrLen(letters)) && StrLen(name) > StrLen(found))
				found := name
		return found != ""
	}
}
dm_LogColor(quest, slot) => quest.steps.Has(slot) ? quest.steps[slot].color : 0x96C3DE
