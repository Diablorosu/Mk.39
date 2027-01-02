Send(keys) => (dm_KeysAllowed(keys) && !dm_Turns(keys) && ((A_SendMode = "Event") ? SendEvent(keys) : SendInput(keys)))
dm_SendInput(keys) => (dm_KeysAllowed(keys) && !dm_Turns(keys) && SendInput(keys))
; camera keys go one at a time: of several at once the game can lose some in a field full of effects, and every later way goes wrong
dm_Turns(keys)
{
	static camera := "^(.*?)\{(sc033|sc034|sc149|sc151) (\d+)\}"
	if !RegExMatch(keys, camera)
		return 0
	while RegExMatch(keys, camera, &m)
	{
		if (m[1] != "")
			SendInput m[1]
		Loop Integer(m[3])
		{
			SendInput "{" m[2] " down}"
			Sleep 40
			SendInput "{" m[2] " up}"
			Sleep 40
		}
		keys := SubStr(keys, m.Len + 1)
	}
	if (keys != "")
		SendInput keys
	return 1
}
dm_SendEvent(keys) => (dm_KeysAllowed(keys) && SendEvent(keys))
Click(options*)
{
	text := ""
	for option in options
		text .= " " (option ?? "")
	if (InStr(text, "up") || (dm_GameInFront() && (dm_MouseOverGame() || (dm_GameOnTop() && dm_MouseOverGame()))))
		((A_SendMode = "Event") ? SendEvent : SendInput)("{Click" text "}")
}
dm_Drag(x1, y1, x2, y2, speed := 5) => (dm_GameInFront() && MouseClickDrag("Left", x1, y1, x2, y2, speed))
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
	static harmless := "i)^(\{\w+ up\}|\{F1[3-6]( down)?\}|\{Click [\d ]+ 0\})+$"
	return RegExMatch(keys, harmless) || dm_GameInFront()
}
dm_GameInFront()
{
	static game := 0
	if (game && (DllCall("GetForegroundWindow", "Ptr") = game))
		return 1
	if !(hwnd := dm_Game())
		return 0
	Loop 20
	{
		if (DllCall("GetForegroundWindow", "Ptr") = hwnd)
			return (game := hwnd, 1)
		if (Mod(A_Index, 5) = 1)
			dm_GameFront()
		Sleep 100
	}
	return 0
}
dm_GameOnTop()
{
	global MainGui, AlwaysOnTop
	if (!IsSet(MainGui) || !IsSet(AlwaysOnTop) || AlwaysOnTop || !(hwnd := dm_Game()) || DllCall("GetForegroundWindow", "Ptr") != hwnd)
		return 0
	try return DllCall("SetWindowPos", "Ptr", MainGui.Hwnd, "Ptr", hwnd, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)
	return 0
}
dm_MouseOverGame()
{
	DllCall("GetCursorPos", "Int64*", &point := 0)
	return dm_IsGameAt(point)
}
dm_GameCovered()
{
	if !(hwnd := dm_Game()) || !dm_GamePlace(hwnd)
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
; F14 is down while a walk script walks. Asked of Windows itself: what AutoHotkey's GetKeyState and KeyWait go by is a copy of this
; program's own, which once stayed behind for hours, and every walk was ended after 5 seconds
dm_Walks() => (DllCall("GetAsyncKeyState", "Int", 0x7D, "Short") & 0x8000) ? 1 : 0
; the options of KeyWait: D for down instead of up, T for the longest wait in seconds
dm_WalkWait(options := "")
{
	down := InStr(options, "D") ? 1 : 0, limit := RegExMatch(options, "T([\d.]+)", &most) ? most[1] * 1000 : 0, began := A_TickCount
	while (dm_Walks() != down)
	{
		if (limit && A_TickCount - began >= limit)
			return 0
		Sleep 10
	}
	return 1
}
