; What the scripts of the macro tell each other while they run. A script is a window with its file name in the title; it gets either two
; numbers (fast, nobody waits) or a line of text. The numbers are only known here.
class Signals {
	static main := "diablo_macro", watcher := "backgroundDiablo.ahk", messenger := "StatusDiablo.ahk", guard := "HeartbeatDiablo.ahk"
	static report := "StatMonitorDiablo.ahk", planters := "PlanterTimersDiablo.ahk"

	; the window messages, and for some of them what the first number stands for
	static setting := 0x5552, number := 0x5554, event := 0x5555, alive := 0x5556, sample := 0x5557, text := 0x004A
	; to the main script: 1 start, 2 pause, 3 stop; shift lock on or off; the amulet 1 keep, 2 replace; an item to look for; a question
	static key := 0x5550, shiftLock := 0x5551, amulet := 0x5558, item := 0x5559, ask := 0x5561
	static changed := 39 ; kind of a line that is the name of a setting: it has a new value in the settings file
	static events := Map("died", 1, "bag", 4, "bag average", 5, "guiding star", 6, "pop star ready", 7, "pop star", 8) ; to the main script
	static settings := Map("MacroState", 23, "night for the planter window", 367, "night", 368)
	static numbers := Map("resetTime", 1, "StingerCheck", 4, "LastConvertBalloon", 6, "NightMemoryMatchCheck", 7)
	static senders := ["main", "watcher", "messenger"] ; who says "I am alive"

	; the window of a script, or 0
	static Window(script) {
		before := A_DetectHiddenWindows
		DetectHiddenWindows(true)
		found := WinExist(script " ahk_class AutoHotkey")
		DetectHiddenWindows(before)
		return found
	}

	; two numbers. Returns 1 when there was somebody to get them
	static Post(script, message, first := 0, second := 0) {
		if !(window := this.Window(script))
			return 0
		return DllCall("PostMessage", "Ptr", window, "UInt", message, "Ptr", first, "Ptr", second)
	}
	; the same, but waits for the answer. "" when nobody answers
	static Wait(script, message, first := 0, second := 0, longest := 2000) {
		if !(window := this.Window(script))
			return ""
		return DllCall("SendMessageTimeout", "Ptr", window, "UInt", message, "Ptr", first, "Ptr", second, "UInt", 2, "UInt", longest, "Ptr*", &answer := 0, "Ptr") ? answer : ""
	}
	static Owner(window) => (DllCall("GetWindowThreadProcessId", "Ptr", window, "UInt*", &process := 0), process)
	static Tell(name, value) => this.Post(this.main, this.event, this.events[name], value)

	; a line of text; waits until it was read, but never longer than two seconds. kind: a number that goes with it
	static Say(script, line, kind := 0) {
		if !(window := this.Window(script))
			return 0
		letter := Buffer(3 * A_PtrSize, 0)
		NumPut("Ptr", (StrLen(line) + 1) * 2, "Ptr", StrPtr(line), letter, A_PtrSize)
		return DllCall("SendMessageTimeout", "Ptr", window, "UInt", this.text, "Ptr", kind, "Ptr", letter, "UInt", 2, "UInt", 2000, "Ptr*", &answer := 0, "Ptr")
	}
}
