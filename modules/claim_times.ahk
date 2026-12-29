/*
Diablo Macro - claim times
Written for Diablo Macro on 2026-12-26. Licensed under GPL-3.0, see LICENSE.md.

When each dispenser and machine was claimed, and when it can be claimed again.
	- Last<name> (settings\dm_config.ini) is the time of the claim. It is only set when the machine was really used, or when its sign
	  in the game shows how long it still takes.
	- A visit that didn't reach the machine leaves that time alone. The next try is noted in settings\claim_times.ini.
Both files outlast a restart of the macro. The macro only goes to a machine when these times say that it is ready.
*/

; name: [what it is called, cooldown in seconds (Bee Swarm Simulator Wiki), first wait after a visit that failed]
dm_Claims()
{
	static list := Map("Clock", ["Wealth Clock", 3600], "AntPass", ["Ant Pass", 7200], "RoboPass", ["Robo Pass", 79200]
		, "HoneyDis", ["Honey Dispenser", 3600], "TreatDis", ["Treat Dispenser", 3600]
		, "BlueberryDis", ["Blueberry Dispenser", 14400], "StrawberryDis", ["Strawberry Dispenser", 14400]
		, "CoconutDis", ["Coconut Dispenser", 14400, 7200], "GlueDis", ["Glue Dispenser", 79200, 3600] ; the crab is on the way, and each try costs a gumdrop
		, "RoyalJellyDis", ["Royal Jelly Dispenser", 79200]
		, "Wreath", ["Honey Wreath", 1800], "Stockings", ["Stockings", 3600], "Feast", ["Beesmas Feast", 5400]
		, "Gingerbread", ["Gingerbread House", 7200], "SnowMachine", ["Snow Machine", 7200], "Candles", ["Candles", 14400]
		, "Samovar", ["Samovar", 21600], "LidArt", ["Lid Art", 28800], "GummyBeacon", ["Gummy Beacon", 28800]
		, "RBPDelevel", ["Robo Bear Party De-level", 10800]
		, "NormalMemoryMatch", ["Normal Memory Match", 7200], "MegaMemoryMatch", ["Mega Memory Match", 14400]
		, "ExtremeMemoryMatch", ["Extreme Memory Match", 28800], "NightMemoryMatch", ["Night Memory Match", 28800]
		, "WinterMemoryMatch", ["Winter Memory Match", 14400]
		, "Honeystorm", ["Honeystorm", 14400], "StickerPrinter", ["Sticker Printer", 3600]
		, "BlueBoost", ["Blue Field Booster", 2700], "RedBoost", ["Red Field Booster", 2700], "MountainBoost", ["Mountain Top Booster", 2700])
	return list
}
; what isn't a claim: name -> [don't go before, the claim time this belongs to, failed visits in a row]
dm_ClaimWaits()
{
	static waits := 0
	if waits
		return waits
	waits := Map()
	try Loop Parse IniRead("settings\claim_times.ini", "Wait"), "`n", "`r"
		if (RegExMatch(A_LoopField, "^(\w+)=(\d+)\|(\d+)\|(\d+)$", &m) && dm_Claims().Has(m[1]))
			waits[m[1]] := [Integer(m[2]), Integer(m[3]), Integer(m[4])]
	return waits
}
dm_ClaimWaitSet(name, retryAt, misses := 0)
{
	waits := dm_ClaimWaits(), waits[name] := [retryAt, dm_ClaimLast(name), misses]
	try IniWrite retryAt "|" waits[name][2] "|" misses, "settings\claim_times.ini", "Wait", name
}
dm_ClaimWaitClear(name)
{
	if dm_ClaimWaits().Has(name)
	{
		dm_ClaimWaits().Delete(name)
		try IniDelete "settings\claim_times.ini", "Wait", name
	}
}
; the time of the last claim. A time in the future can't be right (the clock of the computer was changed)
dm_ClaimLast(name)
{
	try last := Last%name%
	return (IsSet(last) && IsInteger(last) && last <= nowUnix()+60) ? last : 1
}
dm_ClaimSave(name, time)
{
	global
	Last%name% := time
	IniWrite time, "settings\dm_config.ini", "Collect", "Last" name
	dm_ClaimWaitClear(name)
}
; when it can be claimed again
dm_ClaimAt(name)
{
	at := (last := dm_ClaimLast(name)) + dm_Claims()[name][2]
	; a wait belongs to the claim time it was noted for: when that was changed since, by hand or from Discord, the new time counts
	if (dm_ClaimWaits().Has(name) && (wait := dm_ClaimWaits()[name])[2] = last && wait[1] < nowUnix()+172800)
		at := Max(at, wait[1])
	; ready shortly before the machine that it can be reached from in a few steps: it waits for that one, and both take one trip
	if ((first := dm_ClaimAfter(name)) && (lead := dm_ClaimAt(first[1])) > at && lead - at <= first[2])
		return lead
	return at
}
; the machine from which the macro walks straight on to this one, and how many seconds it is worth waiting for it, or 0
dm_ClaimAfter(name)
{
	switch name
	{
		case "Stockings": first := ["Clock", 1800] ; 14 s from there, 34 s with a reset and its own way
		case "NormalMemoryMatch": first := ["TreatDis", 900] ; 5 s, 34 s
		case "StrawberryDis": first := ["BlueberryDis", 1800] ; 14 s, 30 s
		case "AntPass": first := (AntPassAction = "challenge" || QuestAnt) ? 0 : ["HoneyDis", 900] ; 19 s, 41 s
		case "BlueberryDis": first := (beesmasActive && StockingsCheck) ? 0 : ["Clock", 900] ; from there it goes on to the Stockings
		default: return 0
	}
	return (first && (JoinTrips || name = "Stockings") && %first[1]%Check) ? first : 0
}
dm_ClaimReady(name, early := 0) => nowUnix() > dm_ClaimAt(name) - early
; switched on and ready?
dm_ClaimDue(name, early := 0) => %name%Check && dm_ClaimReady(name, early)

; ---- a visit: dm_ClaimStart, then dm_ClaimPress or dm_ClaimBlocked beside the machine, then dm_ClaimEnd ----
; what came of this visit: "" = nothing yet, "claimed", "wait"
dm_ClaimResult(name, set?)
{
	static results := Map()
	if IsSet(set)
		results[name] := set
	return results.Has(name) ? results[name] : ""
}
; should the macro go there now?
dm_ClaimStart(name, early := 0)
{
	if !dm_ClaimDue(name, early)
		return 0
	dm_ClaimResult(name, "")
	late := nowUnix() - dm_ClaimLast(name) - dm_Claims()[name][2]
	if (late > 3600 && dm_ClaimLast(name) > 1000000000) ; more than an hour late: this visit also checks the noted time
		dm_setStatus("Detected", dm_Claims()[name][1] " check: last claim " dm_ClaimClock(dm_ClaimLast(name)) ", " dm_ClaimSpan(late) " overdue")
	return 1
}
; beside the machine, with its blue "E" sign: uses it. Returns 1 when that worked, which is when the "E" goes away
dm_ClaimPress(name)
{
	Loop 2
	{
		dm_SendInput "{" SC_E " down}"
		Sleep 100
		dm_SendInput "{" SC_E " up}"
		start := A_TickCount
		while (A_TickCount - start < 2500)
		{
			Sleep 100
			if (dm_imgSearch("e_button.png",30,"high")[1] != 0 || dm_SignRed())
				return (dm_ClaimDone(name), 1)
		}
	}
	dm_setStatus("Failed", dm_Claims()[name][1] ": it is still there to claim after pressing E")
	TryOut.Picture(name " not claimed")
	return 0
}
dm_ClaimDone(name) => (dm_ClaimResult(name, "claimed"), dm_ClaimSave(name, nowUnix()))
; is the character at the machine, but its red sign says that it isn't ready? Then the time on the sign is noted
dm_ClaimBlocked(name)
{
	if !dm_OnCooldown(0, 1)
		return 0
	cooldown := dm_Claims()[name][2], label := dm_Claims()[name][1], text := ""
	; as dark letters on white and as it is, then only the end of the second line: Windows often leaves out a time that stands there
	for look in [[3, 1], [2, 1], [4, 1], [3, 0], [1.5, 0], [2, 0], [1.5, 1, 150], [5, 1, 200], [5, 0, 200], [5, 1, 236], [2, 1, 236], [5, 1, 1]]
	{
		if (look.Length > 2 && text ~= "i)p\w{1,2}y\s?t\w{1,2}e\W*$") ; the time isn't at the end of the line
			break
		if ((left := dm_SignTime(dm_SignText(&seen, look*))) > 0 && left <= cooldown+60)
			break
		text := StrLen(seen) > StrLen(text) ? seen : text
	}
	dm_ClaimResult(name, "wait")
	if (left > 0 && left <= cooldown+60)
	{
		dm_ClaimSave(name, nowUnix() + Min(left+2, cooldown) - cooldown)
		dm_setStatus("Detected", label " is ready in " dm_ClaimSpan(left) ", at " FormatTime(DateAdd(A_Now, left, "S"), "HH:mm"))
	}
	else ; the time can't be read
	{
		dm_ClaimWaitSet(name, nowUnix() + (cooldown > 7200 ? 3600 : 900))
		dm_setStatus("Detected", label " is not ready yet, looking again in " (cooldown > 7200 ? "an hour" : "15 minutes") (text = "" ? "" : "`nSign: " text))
	}
	return 1
}
; the character has ten passes, so there is nothing to claim: looks again an hour after the next one would be ready. Still ten passes then: twice
; as long, up to 12 hours (or that first time, when it is longer)
dm_ClaimFull(name)
{
	first := dm_Claims()[name][2] + 3600, times := dm_ClaimMisses(name)
	dm_ClaimResult(name, "wait")
	dm_ClaimWaitSet(name, nowUnix() + Max(first, Min(first * 2**Min(times, 4), 43200)), times + 1)
}
; the visits without a claim since the last one
dm_ClaimMisses(name) => (dm_ClaimWaits().Has(name) && dm_ClaimWaits()[name][2] = dm_ClaimLast(name)) ? dm_ClaimWaits()[name][3] : 0
; the end of a visit. If the machine wasn't reached, the time of the last claim stays and the next try comes sooner than a whole cooldown
dm_ClaimEnd(name)
{
	if (dm_ClaimResult(name) != "")
		return
	claim := dm_Claims()[name], misses := dm_ClaimMisses(name) + 1
	first := claim.Length > 2 ? claim[3] : 600
	wait := misses > 5 ? Max(first, claim[2]) : Min(first*misses, Max(first, claim[2]))
	dm_ClaimWaitSet(name, nowUnix()+wait, misses)
	dm_setStatus("Detected", claim[1] " was not claimed, trying again in " dm_ClaimSpan(wait))
}

; ---- the sign ----
; the words on the sign at the top of the game, such as "Use the Wealth Clock (30:48)"
dm_SignText(&text := "", zoom := 3, plain := 1, from := 0) ; from: only the lower line, right of this point
{
	text := "", GetRobloxClientPos()
	if !(windowWidth && windowHeight)
		return ""
	pBM := Gdip_BitmapFromScreen(windowX + windowWidth//2 - 176 "|" windowY + 60 "|352|64")
	if plain
		pSeen := pBM, pBM := dm_SignPlain(pSeen), Gdip_DisposeImage(pSeen)
	if from
	{
		pSeen := pBM, edge := plain ? 20 : 0, w := 352 - from, pBM := Gdip_CreateBitmap(w + 2*edge, 32 + 2*edge), G := Gdip_GraphicsFromImage(pBM)
		if plain
			Gdip_FillRectangle(G, pBrush := Gdip_BrushCreateSolid(0xFFFFFFFF), 0, 0, w + 2*edge, 32 + 2*edge), Gdip_DeleteBrush(pBrush)
		Gdip_DrawImage(G, pSeen, edge, edge, w, 32, from, 30, w, 32), Gdip_DeleteGraphics(G), Gdip_DisposeImage(pSeen)
	}
	try text := dm_Ocr.Text(pBM, zoom)
	Gdip_DisposeImage(pBM)
	return text
}
; the sign is see-through, and what is behind it can hide words from the text recognition. Its letters are white, and red and blue signs have
; little green: from green and blue together comes a picture with dark letters on white
dm_SignPlain(pBM)
{
	Gdip_GetImageDimensions(pBM, &w, &h), pNew := Gdip_CreateBitmap(w, h), G := Gdip_GraphicsFromImage(pNew)
	Gdip_DrawImage(G, pBM, 0, 0, w, h, 0, 0, w, h, "0|0|0|0|0|-1.1|-1.1|-1.1|0|0|-1.1|-1.1|-1.1|0|0|0|0|0|1|0|2.1|2.1|2.1|0|1")
	Gdip_DeleteGraphics(G)
	return pNew
}
; the seconds in the brackets at the end of the sign: "(30:48)", "(1:05:23)", "(42)" or "(3h 5m)". 0 when there is no time
dm_SignTime(text)
{
	text := RTrim(RegExReplace(text, "i)\W*p\w{1,2}y\s?t\w{1,2}e\W*$"), " .,)]}|") ; "House (1:42:47 Playtime)"
	if RegExMatch(text, "((?:[\dOolI|SBZ]{1,2}(?:\s?[^\w\s()|]{1,3}\s?|\s)){1,2}[\dOolI|SBZ]{2})$", &m)
	{
		seconds := 0
		for part in StrSplit(RegExReplace(m[1], "[^\w|]+", ":"), ":")
			seconds := seconds*60 + Digits(part)
		return seconds
	}
	if RegExMatch(text, "i)[(\[{]\s*((?:\d{1,2}\s?[hms]\w*\s?)+)$", &m)
	{
		seconds := 0, at := 1
		while (at := RegExMatch(m[1], "i)(\d{1,2})\s?([hms])", &p, at))
			seconds += p[1] * Map("h", 3600, "m", 60, "s", 1)[StrLower(p[2])], at += p.Len
		return seconds
	}
	if !RegExMatch(text, "[(\[{]\s*(\d{1,6})$", &m)
		return 0
	n := Integer(m[1]) ; without its colons: 2752 is 27:52
	return n//10000*3600 + Mod(n//100, 100)*60 + Mod(n, 100)

	Digits(part)
	{
		for pair in ["O0", "o0", "l1", "I1", "|1", "S5", "B8", "Z2"]
			part := StrReplace(part, SubStr(pair, 1, 1), SubStr(pair, 2), 1)
		return Integer(RegExReplace(part, "\D"))
	}
}
dm_ClaimSpan(seconds) => seconds >= 3600 ? seconds//3600 " h " Mod(seconds, 3600)//60 " min" : seconds >= 60 ? seconds//60 " min" : seconds " s"
dm_ClaimClock(time) => FormatTime(DateAdd(A_Now, time-nowUnix(), "S"), "dd MMM HH:mm")

; ---- when the signs of the game look different ----
; The macro knows the "E" of a sign and the words at the hive by small pictures of them. After an update of Roblox or the game these pictures may no
; longer fit, and then nothing would work any more. So when such a picture wasn't seen for ten minutes, the macro also goes by the colours of the
; sign, and at the hive by its words. seen: was the picture found just now? Returns whether the sign is there
dm_SignKnown(name, seen)
{
	static last := Map(), times := Map(), told := 0
	if seen
		return (last[name] := A_TickCount, times[name] := 0, 1)
	if !last.Has(name)
		last[name] := A_TickCount - 300000 ; five minutes after the start
	if (A_TickCount - last[name] < 600000)
		return 0
	if (name = "hive")
		dm_SignText(&text), letters := dm_Letters(text), found := InStr(letters, dm_Letters("Make Honey")) || InStr(letters, dm_Letters("Collect Pollen"))
	else
	{
		GetRobloxClientPos()
		if !windowWidth
			return 0
		pBM := Gdip_BitmapFromScreen(windowX + windowWidth//2 - 182 "|" windowY + 50 "|364|80"), found := dm_SignBlue(pBM), Gdip_DisposeImage(pBM)
	}
	if found
		times[name] := times.Get(name, 0) + 1
	if (found && times[name] >= 3 && (!told || A_TickCount - told > 21600000))
	{
		told := A_TickCount
		dm_setStatus("Detected", "The sign " (name = "E" ? 'with the "E"' : "at the hive") " looks different than before. The macro goes by its " (name = "E" ? "colours" : "words") " now")
		dm_SaveDiagnostics("sign-looks-different")
	}
	return !!found
}
; a blue sign with a white box on its left. pBM: 364 x 80 pixels, from 50 pixels below the top of the game
dm_SignBlue(pBM)
{
	rows := letter := 0
	Loop 6
	{
		y := A_Index*8 + 12, white := blue := 0
		Loop 13 ; the letter in the white box
			c := Gdip_GetPixel(pBM, 26 + A_Index*2, y), letter += ((c >> 16 & 255) < 150 && (c >> 8 & 255) < 150 && (c & 255) < 150)
		for x in [14, 20, 26, 60, 66]
			c := Gdip_GetPixel(pBM, x, y), r := c >> 16 & 255, g := c >> 8 & 255, b := c & 255
				, white += (r > 215 && g > 215 && b > 215 && Max(r, g, b) - Min(r, g, b) < 16)
		for x in [84, 345, 351]
			c := Gdip_GetPixel(pBM, x, y), r := c >> 16 & 255, g := c >> 8 & 255, b := c & 255
				, blue += (r < 100 && b > 165 && b - r > 100 && b - g > 50)
		rows += (white = 5 && blue >= 2)
	}
	return rows >= 4 && letter >= 4 && letter < 50
}
