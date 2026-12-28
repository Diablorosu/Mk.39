; Diablo Macro - saves a picture of the game every few seconds, to find out why something isn't recognised
; Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.
; Off by default. Turn on with RecordScreens=<seconds> under [Settings] in settings\dm_config.ini. Keeps the last 150 pictures
#SingleInstance Force
#NoTrayIcon
#Include "%A_ScriptDir%\..\lib"
#Include "Gdip_All.ahk"
#Include "Gdip_ImageSearch.ahk"
#Include "Roblox.ahk"
SetWorkingDir A_ScriptDir "\.."
ProcessSetPriority "BelowNormal"
if (A_Args.Length = 0)
	ExitApp
pToken := Gdip_Startup(), bitmaps := Map(), saved := [], dir := "settings\diagnostics\recording"
DirCreate dir
Loop Files dir "\*.png"
	saved.Push(A_LoopFileFullPath)
DetectHiddenWindows 1
while WinExist("ahk_id " A_Args[1])
{
	DetectHiddenWindows 0
	hwnd := GetRobloxHWND()
	; only while the game is in front, so nothing else on the screen is saved
	if (hwnd && WinActive("ahk_id " hwnd) && GetRobloxClientPos(hwnd) && (windowWidth > 0))
	{
		pBM := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight)
		Gdip_SaveBitmapToFile(pBM, path := dir "\" FormatTime(, "HHmmss") ".png"), Gdip_DisposeImage(pBM)
		saved.Push(path)
		if (saved.Length > 150)
			try FileDelete saved.RemoveAt(1)
	}
	Sleep Max(1, A_Args[2]) * 1000
	DetectHiddenWindows 1
}
Gdip_Shutdown(pToken)
ExitApp
