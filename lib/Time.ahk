; Clock helpers.

; the current time in UTC, in whole seconds since 1 January 1970
nowUnix() => DateDiff(A_NowUTC, 19700101000000, "Seconds")

; writes a number of seconds as text. In the picture d, h, m and s stand for days, hours, minutes and seconds; doubled they get a leading zero.
; What is between single quotes is copied as it is. The largest unit in the picture also counts what is above it: 3660 as "mm:ss" is "61:00".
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

; the same without the units that aren't needed: "1h 05m 09s", "5m 09s", "9s"
hmsFromSeconds(seconds) => DurationFromSeconds(seconds, (seconds >= 3600 ? "h'h' mm'm' ss's'" : seconds >= 60 ? "m'm' ss's'" : "s's'"))

; waits a number of milliseconds more exactly than Sleep can: Sleep for the long part, then watching the processor's own clock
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
