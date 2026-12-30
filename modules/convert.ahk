dm_convert() {
	global ConvertStartTime, TotalConvertTime, SessionConvertTime, BalloonTried, ConvertGatherFlag, HiveConfirmed
	if (dm_NightInterrupt() || dm_MondoInterrupt() || !HiveConfirmed || state = "Converting")
		return
	sign := HiveSign()
	if !sign.e {
		BalloonTried := nowUnix()
		return
	}
	sign.Start()
	ConvertStartTime := nowUnix()
	try {
		filled := 0
		if (BackpackPercentFiltered > 0 || dm_BagHasPollen()) && !dm_EmptyBag(&filled)
			return
		since := nowUnix() - LastConvertBalloon
		if !(ConvertBalloon = "Always" || (ConvertBalloon = "Every" && since > ConvertMins * 60) || (ConvertBalloon = "Gather" && (ConvertGatherFlag || since > 2700)))
			return
		ConvertGatherFlag := 0, BalloonTried := nowUnix()
		if (filled || dm_BalloonThere(&filled) && filled)
			dm_BalloonDone()
		else if (filled != "")
			dm_EmptyBalloon()
	} finally {
		spent := nowUnix() - ConvertStartTime, ConvertStartTime := 0
		TotalConvertTime += spent, SessionConvertTime += spent
	}
}
dm_ConvertStop(since, &still) {
	global GameFrozenCounter
	dm_autoFieldBoost(CurrentField)
	if (AFBuseGlitter || AFBuseBooster) {
		dm_setStatus("Interrupted", "AFB")
		return 1
	}
	if DisconnectCheck()
		return 1
	boosted := nowUnix() - GatherFieldBoostedStart
	if (PFieldBoosted && boosted > 780 && boosted < 900 && nowUnix() - LastGlitter > 900 && GlitterKey != "none") {
		dm_setStatus("Interrupted", "Field Boosted")
		return 1
	}
	still := (dm_activeHoney() = 0) ? still + 1 : 0
	if (still > 30 && nowUnix() - since > 60) {
		dm_setStatus("Interrupted", "Inactive Honey"), GameFrozenCounter++
		return 1
	}
	return 0
}
dm_EmptyBag(&balloon) {
	since := nowUnix(), still := gone := 0
	dm_setStatus("Converting", "Backpack")
	while (nowUnix() - since < 300 && (BackpackPercentFiltered > 0 || dm_BagHasPollen())) {
		Sleep 1000
		if dm_ConvertStop(since, &still)
			return 0
		sign := HiveSign(), sign.Start()
		gone := sign.e ? 0 : gone + 1, balloon := balloon || sign.Balloon
		if (gone >= 3 || ((gone || balloon) && !dm_BagHasPollen()))
			break
	}
	dm_setStatus("Converting", "Backpack Emptied`nTime: " DurationFromSeconds(nowUnix() - since, "mm:ss"))
	return 1
}
dm_BalloonThere(&empty) {
	gone := 0, empty := 0
	Loop 50 {
		sign := HiveSign()
		if sign.Balloon
			return empty := 1
		if (!sign.e && ++gone > 5) {
			empty := ""
			return 0
		}
		Sleep 100
	}
	return 1
}
dm_EmptyBalloon() {
	since := nowUnix(), still := 0
	dm_setStatus("Converting", "Balloon")
	while (nowUnix() - since < 600) {
		if dm_ConvertStop(since, &still)
			return
		if (!still && EnzymesKey != "none" && nowUnix() - LastEnzymes > 600 && (!PFieldBoosted || GatherFieldBoosted)) {
			Send "{" EnzymesKey "}"
			dm_Used("LastEnzymes")
		}
		if (Mod(A_Index, 30) = 0) {
			dm_GamePlace()
			MouseMove windowX + windowWidth - 30, windowY + dm_GameTop() + 16
			Click
		}
		sign := HiveSign(), sign.Start()
		if (!sign.e || sign.Balloon)
			return dm_BalloonDone(nowUnix() - since)
		Sleep 1000
	}
}
dm_BalloonDone(seconds?) {
	global LastConvertBalloon := nowUnix()
	dm_setStatus("Converting", "Balloon Refreshed" (IsSet(seconds) ? "`nTime: " DurationFromSeconds(seconds, "mm:ss") : ""))
	IniWrite LastConvertBalloon, "settings\dm_config.ini", "Settings", "LastConvertBalloon"
	PostSubmacroMessage("background", 0x5554, 6, LastConvertBalloon)
}
dm_BagHasPollen() {
	dm_GamePlace()
	x := windowX + windowWidth // 2 + 60, y := windowY + dm_GameTop() + 6, view := dm_Picture(x, y, 2, 1)
	Loop 2 {
		colour := view.Color(x + A_Index - 1, y)
		if (colour >> 16 < 0x80 && (colour >> 8 & 255) > 0xC0 && (colour & 255) < 0xB0)
			return 1
	}
	return 0
}
