/*
Diablo Macro - input guard
Written for Diablo Macro on 2026-12-23. Licensed under GPL-3.0, see LICENSE.md.

Keys and clicks go to whichever window is in front, so these make sure that it is the game. Send and Click replace the
built-in functions, which covers paths and patterns too. If the game can't be brought to the front, the input is dropped:
better a missed step, which the macro notices and repeats, than typing in someone's chat.
*/

Send(keys) => (dm_KeysAllowed(keys) && ((A_SendMode = "Event") ? SendEvent(keys) : SendInput(keys)))
dm_SendInput(keys) => (dm_KeysAllowed(keys) && SendInput(keys))
dm_SendEvent(keys) => (dm_KeysAllowed(keys) && SendEvent(keys))

Click(options*)
{
	text := ""
	for option in options
		text .= " " (option ?? "")
	; letting go of the button is always fine. A click must also land on the game and not on a window lying over it
	if (InStr(text, "up") || (dm_GameInFront() && (dm_MouseOverGame() || (dm_GameOnTop() && dm_MouseOverGame()))))
		((A_SendMode = "Event") ? SendEvent : SendInput)("{Click" text "}")
}

dm_Drag(x1, y1, x2, y2, speed := 5) => (dm_GameInFront() && MouseClickDrag("Left", x1, y1, x2, y2, speed))

; Reset the character: the menu, "Respawn", confirm. Stops halfway if another window takes over
dm_PressReset()
{
	for key in [SC_Esc, SC_R, SC_Enter]
	{
		if !dm_GameInFront()
			return 0
		SendEvent "{" key "}"
	}
	return 1
}

dm_KeysAllowed(keys)
{
	; keys being released, F13-F16 (signals between the macro's own scripts) and moving the mouse
	static harmless := "i)^(\{\w+ up\}|\{F1[3-6]( down)?\}|\{Click [\d ]+ 0\})+$"
	return RegExMatch(keys, harmless) || dm_GameInFront()
}

dm_GameInFront()
{
	static game := 0
	if (game && (DllCall("GetForegroundWindow", "Ptr") = game))
		return 1
	if !(hwnd := GetRobloxHWND())
		return 0
	Loop 20
	{
		if (DllCall("GetForegroundWindow", "Ptr") = hwnd)
			return (game := hwnd, 1)
		if (Mod(A_Index, 5) = 1)
			ActivateRoblox()
		Sleep 100
	}
	return 0
}

; The macro's own window can lie over the game although the game is the active window. Put it behind the game, unless it is meant to stay on top
dm_GameOnTop()
{
	global MainGui, AlwaysOnTop
	if (!IsSet(MainGui) || !IsSet(AlwaysOnTop) || AlwaysOnTop || !(hwnd := GetRobloxHWND()) || DllCall("GetForegroundWindow", "Ptr") != hwnd)
		return 0
	try return DllCall("SetWindowPos", "Ptr", MainGui.Hwnd, "Ptr", hwnd, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13) ; same place and size, not activated
	return 0
}

dm_MouseOverGame()
{
	DllCall("GetCursorPos", "Int64*", &point := 0)
	return dm_IsGameAt(point)
}

; Is anything lying over the top middle of the game, where the prompts appear?
dm_GameCovered()
{
	if !(hwnd := GetRobloxHWND()) || !GetRobloxClientPos(hwnd)
		return 0
	for x in [0.35, 0.5, 0.65]
		if !dm_IsGameAt((Round(windowX + windowWidth * x) & 0xFFFFFFFF) | (windowY + 90) << 32)
			return 1
	return 0
}

dm_IsGameAt(point)
{
	try return WinGetProcessName("ahk_id " DllCall("GetAncestor", "Ptr", DllCall("WindowFromPoint", "Int64", point, "Ptr"), "UInt", 2, "Ptr")) ~= "i)^Roblox"
	return 0
}
