#SingleInstance Force
#NoTrayIcon
#Include "%A_ScriptDir%\..\lib"
#Include "ErrorHandling.ahk"
#Include "GameWindow.ahk"
#Include "HoneyCounter.ahk"
#Include "BuffBar.ahk"
#Include "HourReport.ahk"
#Include "LiveSettings.ahk"
#Include "DiscordLink.ahk"
SetWorkingDir(A_ScriptDir "\..")
LiveSettings.Read()
facts := HourFacts(nowUnix()), views := Map(), mark := A_Args.Length ? A_Args[1] : ""
OnMessage(Signals.number, (state, second, *) => (facts.AddLater(facts.state, HourFacts.Moment(nowUnix(), second), state), 0), 255)
OnMessage(Signals.event, (which, more, *) => (facts.Count(which, more), 0), 255)
OnMessage(Signals.alive, (which, value, *) => (which = 1 && facts.AddBuff("popstar", nowUnix(), value), 0), 255)
OnMessage(Signals.sample, (percent, second, *) => (facts.AddLater(facts.bag, HourFacts.Moment(nowUnix(), second), percent), 0), 255)
Try_(Hello)
lastHoney := 0, lastHour := A_Hour
Loop {
	Sleep(6100 - Mod(A_Sec * 1000 + A_MSec, 6000))
	Try_(Buffs)
	if (nowUnix() - lastHoney >= 58)
		Try_(Honey)
	if (A_Hour != lastHour)
		lastHour := A_Hour, Try_(Report)
}
Try_(part) {
	try part()
	catch as e
		dm_NoteError(e)
}
View(name, x, y, w, h) {
	if (!views.Has(name) || views[name].width != w)
		views[name] := Shot(w, h)
	return views[name].Take(x, y)
}
Game() {
	area := GameWindow.Area(handle := GameWindow.Handle())
	return (area.w > 620 && area.h > 400) ? {x: area.x, y: area.y + 2 + GameWindow.TopOffset(handle), w: area.w} : 0
}
Buffs() {
	now := nowUnix(), seen := (game_ := Game()) ? BuffBar.Read(View("buffs", game_.x, game_.y, game_.w, 90), 0) : Map()
	for name in BuffBar.drawings || Map()
		facts.AddBuff(name, now, (name ~= "^(comforting|refreshing|satisfying|motivating|invigorating)$") ? Middle(name, seen.Get(name, 0)) : seen.Get(name, 0))
}
Middle(name, value) {
	static last := Map()
	if !last.Has(name)
		last[name] := []
	(five := last[name]).Push(value)
	if (five.Length > 5)
		five.RemoveAt(1)
	text := ""
	for one in five
		text .= one "`n"
	return Number(StrSplit(Sort(RTrim(text, "`n"), "N"), "`n")[(five.Length + 1) // 2])
}
Honey() {
	if !(game_ := Game())
		return
	view_ := View("honey", game_.x + game_.w // 2 - 240, game_.y, 240, 40)
	if !(value := HoneyCounter.Read(view_, 240, 0))
		return
	global lastHoney := nowUnix()
	facts.AddHoney(lastHoney, value), LiveSettings.Read(), sum := facts.Sum(lastHoney)
	for name, text in Map("SessionTotalHoney", HourFacts.Short(sum.session), "HoneyAverage", HourFacts.Short(sum.average))
		IniWrite(text, LiveSettings.file, "Status", name)
}
Link() {
	LiveSettings.Read(), get := (name) => LiveSettings.Get(name)
	DiscordLink.bot := (get("discordMode") = 1), DiscordLink.webhook := get("webhook"), DiscordLink.token := get("bottoken")
	DiscordLink.channel := (StrLen(get("ReportChannelID")) > 16) ? get("ReportChannelID") : get("MainChannelID")
	return get("discordCheck") = 1
}
Report() {
	now := nowUnix(), sum := facts.Sum(now), planters := []
	if !Link()
		return facts.Next(now, sum)
	Loop 3 {
		name := LiveSettings.Get("PlanterName" A_Index)
		if (name = "" || name = "None")
			continue
		left := LiveSettings.Get("PlanterHarvestTime" A_Index, 0) - now
		planters.Push({name: Trim(StrReplace(RegExReplace(name, "([a-z])([A-Z])", "$1 $2"), "Planter")), field: LiveSettings.Get("PlanterField" A_Index), left: left, nectar: LiveSettings.Get("PlanterNectar" A_Index)
			, gives: Max(0, LiveSettings.Get("PlanterEstPercent" A_Index, 0) - Max(0, left) / 864)})
	}
	drawn := HourReport(facts, sum, {planters: planters, lines: ["Mk.39 Macro" (mark = "" ? "" : ", " mark), FormatTime(, "d MMMM yyyy"), DebugWindows()]})
	message := Map("embeds", [Map("title", "[" A_Hour ":" A_Min "] Hourly report", "color", 0xF7B733, "image", Map("url", "attachment://report.png"))])
	DiscordLink.Send(message, [{name: "report.png", bytes: drawn.p.Bytes("png")}])
	if DiscordLink.unreached
		dm_NoteError(Error("The hourly report couldn't be sent: Discord can't be reached"))
	facts.Next(now, sum)
}
DebugWindows() => "Windows " (VerCompare(A_OSVersion, "10.0.22000") >= 0 ? 11 : 10)
Hello() {
	Honey()
	if !Link()
		return
	get := (name) => LiveSettings.Get(name), keys := "", fields := ""
	Loop 6
		if !(get("HotbarWhile" A_Index + 1) ~= "^(Never)?$")
			keys .= (keys = "" ? "" : ", ") "#" A_Index + 1
	Loop 3
		if !(get("FieldName" A_Index) ~= "^(None)?$")
			fields .= (fields = "" ? "" : ", ") get("FieldName" A_Index)
	mode := get("PlanterMode")
	DiscordLink.Say("**[" A_Hour ":" A_Min ":" A_Sec "] The hourly reports begin**`nThe first one comes in " Countdown.Text(3600 - A_Min * 60 - A_Sec) ".`n"
		. (facts.honey.Length ? "Honey now: **" HourFacts.Short(facts.honey[1][2]) "**" : "The honey can't be read yet.") "`nFields: **" fields "**`nHotbar: **" (keys || "none") "**`nPlanters: **"
		. ((mode = 2) ? "automatic, at most " get("MaxAllowedPlanters") : (mode = 1) ? "by hand" : "off") "**`nHive place: **" get("HiveSlot") "**" (mark = "" ? "" : "`nMark: **" mark "**"), {color: 0xF7B733})
}
