nowUnix() => DateDiff(A_NowUTC, 19700101000000, "Seconds")
DurationFromSeconds(seconds, picture := "hh:mm:ss") {
	static size := Map("d", 86400, "h", 3600, "m", 60, "s", 1)
	left := Max(0, Floor(seconds)), amount := Map()
	units := RegExReplace(picture, "'[^']*'")
	for unit in ["d", "h", "m", "s"]
		if InStr(units, unit, true)
			amount[unit] := left // size[unit], left := Mod(left, size[unit])
	text := "", at := 1
	while RegExMatch(picture, "A)(?:'(?<plain>[^']*)'|(?<unit>([dhms])\3*)|(?<other>.))", &part, at) {
		at += part.Len
		if (part["unit"] != "")
			text .= Format("{:0" StrLen(part["unit"]) "}", amount[SubStr(part["unit"], 1, 1)])
		else
			text .= part["plain"] part["other"]
	}
	return text
}
hmsFromSeconds(seconds) => DurationFromSeconds(seconds, (seconds >= 3600 ? "h'h' mm'm' ss's'" : seconds >= 60 ? "m'm' ss's'" : "s's'"))
HyperSleep(ms) {
	static perMs := (DllCall("QueryPerformanceFrequency", "Int64*", &hz := 0), hz / 1000)
	DllCall("QueryPerformanceCounter", "Int64*", &at := 0)
	finish := at + ms * perMs
	while (at < finish) {
		if ((finish - at) / perMs > 25) {
			DllCall("winmm\timeBeginPeriod", "UInt", 1)
			DllCall("Sleep", "UInt", 1)
			DllCall("winmm\timeEndPeriod", "UInt", 1)
		}
		DllCall("QueryPerformanceCounter", "Int64*", &at)
	}
}
