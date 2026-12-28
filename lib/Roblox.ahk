; Modified for Diablo Macro on 2026-12-23: ActivateRoblox() targets the game window only
/***********************************************************
* @description: Functions for automating the Roblox window
* @author SP
***********************************************************/

; Updates global variables windowX, windowY, windowWidth, windowHeight
; Optionally takes a known window handle to skip GetRobloxHWND call
; Returns: 1 = successful; 0 = TargetError
GetRobloxClientPos(hwnd?)
{
    global windowX, windowY, windowWidth, windowHeight
    if !IsSet(hwnd)
        hwnd := GetRobloxHWND()

    try
        WinGetClientPos &windowX, &windowY, &windowWidth, &windowHeight, "ahk_id " hwnd
    catch TargetError
        return windowX := windowY := windowWidth := windowHeight := 0
    else
        return 1
}

; Returns: hWnd = successful; 0 = window not found
GetRobloxHWND()
{
	; looking through all windows and their programs takes long, so for a second the last answer only has to still be there
	static last := 0, checked := 0
	if (last && A_TickCount - checked < 1000 && WinExist("ahk_id " last))
		return last
	if (last := WinExist("Roblox ahk_exe RobloxPlayerBeta.exe"))
		return (checked := A_TickCount, last)
	else if (WinExist("Roblox ahk_exe ApplicationFrameHost.exe"))
    {
        try
            hwnd := ControlGetHwnd("ApplicationFrameInputSinkWindow1")
        catch TargetError
		    hwnd := 0
        return hwnd
    }
	else
		return 0
}

; Finds the y-offset of GUI elements in the current Roblox window
; Image is specific to BSS but can be altered for use in other games
; Optionally takes a known window handle to skip GetRobloxHWND call
; Returns: offset (integer), defaults to 0 on fail (ByRef param fail is then set to 1, else 0)
GetYOffset(hwnd?, &fail?)
{
	static hRoblox := 0, offset := 0
    if !IsSet(hwnd)
        hwnd := GetRobloxHWND()

	if (hwnd = hRoblox)
	{
		fail := 0
		return offset
	}
	else if WinExist("ahk_id " hwnd)
	{
		ActivateRoblox()
		GetRobloxClientPos(hwnd)
		pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2 "|" windowY "|60|100")

		Loop 20 ; for red vignette effect
		{ 
			if FindPollenCounter(pBMScreen, &y)
			{
				Gdip_DisposeImage(pBMScreen)
				hRoblox := hwnd, fail := 0
				return offset := y - 14
			}
			else
			{
				if (A_Index = 20)
				{
					Gdip_DisposeImage(pBMScreen), fail := 1
					return 0 ; default offset, change this if needed
				}
				else
				{
					Sleep 50
					Gdip_DisposeImage(pBMScreen)
					pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//2 "|" windowY "|60|100")
				}				
			}
		}
	}
	else
		return 0
}

; Returns: 1 = successful; 0 = TargetError
ActivateRoblox(check := 0)
{
	; activate the game window itself. A title search for "Roblox" can pick a browser tab instead, which then covers the game
	try
	{
		if (hwnd := WinExist("Roblox ahk_exe RobloxPlayerBeta.exe"))
		{
			; WinActivate always waits 100 ms afterwards, also when there was nothing to do. The checks that run all the time skip that (check = 1),
			; everything that clicks or types keeps the wait, because menus may need it
			if (!check || DllCall("GetForegroundWindow", "Ptr") != hwnd || DllCall("IsIconic", "Ptr", hwnd))
				WinActivate "ahk_id " hwnd
		}
		else
			WinActivate "Roblox ahk_exe ApplicationFrameHost.exe"
	}
	catch
		return 0
	else
		return 1
}

; Looks for the word "Pollen" in a picture of the top of the game. Returns 1 if found; y (out) is its height
FindPollenCounter(pBitmap, &y := 0, variation := 20)
{
	for name in ["toppollen2", "toppollen"] ; how Roblox draws it now, and how it did before December 2026
	{
		if (Gdip_ImageSearch(pBitmap, bitmaps[name], &pos, , , , , variation) != 1)
			continue
		x := SubStr(pos, 1, (comma := InStr(pos, ",")) - 1), y := SubStr(pos, comma + 1)
		; a plain dark area would match too, so it must not be a solid block
		if (Gdip_ImageSearch(pBitmap, bitmaps["toppollenfill"], , x, y, x + 41, y + 10, variation) = 0)
			return 1
	}
	return 0
}
