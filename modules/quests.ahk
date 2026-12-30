dm_PolarQuest() => QuestGivers.Turn("Polar")
dm_BlackQuest() => QuestGivers.Turn("Black")
dm_BuckoQuest() => QuestGivers.Turn("Bucko")
dm_RileyQuest() => QuestGivers.Turn("Riley")
dm_BrownQuest() => QuestGivers.Turn("Brown")
dm_PolarQuestProg() => PolarQuestCheck && QuestGivers.Read("Polar")
dm_BlackQuestProg() => BlackQuestCheck && QuestGivers.Read("Black")
dm_BuckoQuestProg() => BuckoQuestCheck && QuestGivers.Read("Bucko")
dm_RileyQuestProg() => RileyQuestCheck && QuestGivers.Read("Riley")
dm_BrownQuestProg() => BrownQuestCheck && QuestGivers.Read("Brown")
dm_HoneyQuest() {
	global HoneyQuestComplete, HoneyQuestProgress
	if (!HoneyQuestCheck || (quest := dm_LogQuest("Honey", , 1)) = "")
		return
	HoneyQuestComplete := 1
	if IsObject(quest) {
		colour := dm_LogColor(quest, 1), HoneyQuestComplete := colour != 0xF46C55 && colour != 0x6EFF60 && colour != 0x96C3DE
		HoneyQuestProgress := "Honey Tokens: " (HoneyQuestComplete ? "Complete" : colour = 0x96C3DE ? "Unknown" : "Incomplete")
		IniWrite HoneyQuestProgress, "settings\dm_config.ini", "Quests", "HoneyQuestProgress"
		Desk.Show("HoneyQuestProgress")
	}
	if HoneyQuestComplete
		dm_updateAction("Quest"), dm_VisitGiver("Honey"), dm_setStatus("Starting", "Honey Quest: Honey Hunt")
}
dm_VisitGiver(giver) {
	if dm_gotoQuestgiver(giver)
		return 1
	dm_Reset()
	return 0
}
dm_ObjectiveIn(text, words) {
	text := dm_Letters(text)
	for word in words
		if InStr(text, dm_Letters(word))
			return word
	return ""
}
dm_Feed(food) {
	dm_setShiftLock(0), dm_Reset(0, 0, 0, 1), dm_setStatus("Feeding", food)
	if (!dm_InventorySearch(food) || !dm_FoodPlace("item", 40)) {
		dm_setStatus("Missing", food), dm_OpenMenu()
		return 0
	}
	Loop 10 {
		if (dm_FeedBox(&x, &y) || !(at := dm_FoodPlace(food)))
			break
		dm_Drag(windowX + 30, at + 40, windowX + windowWidth // 2, windowY + 41 * windowHeight // 100 - 10 * (A_Index - 1), 5)
		Sleep 500
	}
	fed := 0
	Loop 20 {
		Sleep 100
		if dm_FeedBox(&x, &y) {
			fed := dm_FeedHundred(x, y)
			break
		}
	}
	if (!fed && dm_FeedBox(&x, &y))
		dm_FeedClick(x + 60, y + 66), Sleep(500)
	dm_setStatus(fed ? "Completed" : "Failed", "Feed " food)
	MouseMove windowX + 350, windowY + dm_GameTop() + 100
	dm_OpenMenu()
	return fed
}
dm_FoodPlace(picture, tries := 1) {
	Loop tries {
		dm_GamePlace(hwnd := dm_Game()), top := windowY + dm_GameTop(hwnd) + 150
		view := Gdip_BitmapFromScreen(windowX "|" top "|306|" Max(480, windowHeight - top + windowY))
		there := (picture = "item") ? dm_Seen(view, bitmaps[picture], &place, , , 6, , 2) : dm_Seen(view, bitmaps[picture], &place, , , 306, , 10, , 5)
		Gdip_DisposeImage(view)
		if (there = 1)
			return top + StrSplit(place, ",")[2]
		if (A_Index < tries)
			Sleep 50
	}
	return 0
}
dm_FeedClick(x, y) {
	MouseMove x, y
	Sleep 100
	Click
	Sleep 100
}
dm_FeedHundred(x, y) {
	dm_FeedClick(x + 200, y)
	Send "{Text}100"
	Sleep 1000
	dm_FeedClick(x + 60, y)
	MouseMove x + 60, y - 100
	Loop 20 {
		Sleep 100
		if !dm_FeedBox(&nowX, &nowY)
			return 1
	}
	return 0
}
