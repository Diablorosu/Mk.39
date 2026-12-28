; Saves a picture of the game every few seconds, to find out later why something wasn't recognised. Off, unless RecordScreens=<seconds> stands
; under [Settings]. Started by the macro with its window and the seconds; ends with it. The newest 150 pictures stay.
#SingleInstance Force
#NoTrayIcon
#Include "%A_ScriptDir%\..\lib"
#Include "GameWindow.ahk"
#Include "Picture.ahk"
SetWorkingDir(A_ScriptDir "\..")
if (A_Args.Length < 2)
	ExitApp()
ProcessSetPriority("BelowNormal"), DirCreate(folder := "settings\diagnostics\recording"), kept := []
Loop Files folder "\*.png"
	kept.Push(A_LoopFileFullPath)
while DllCall("IsWindow", "Ptr", A_Args[1]) {
	try SaveGame()
	Sleep(Max(1, A_Args[2]) * 1000)
}
ExitApp()

; only while the game is in front, so that nothing else on the screen is saved
SaveGame() {
	handle := GameWindow.Handle(), area := GameWindow.Area(handle)
	if (!handle || !WinActive("ahk_id " handle) || area.w < 1)
		return
	seen := Shot(area.w, area.h).Take(area.x, area.y), copy := Picture(area.w, area.h)
	Loop area.w * area.h
		NumPut("UInt", NumGet(seen.pixels, A_Index * 4 - 4, "UInt") | 0xFF000000, copy.pixels, A_Index * 4 - 4)
	copy.Save(path := folder "\" FormatTime(, "HHmmss") ".png"), kept.Push(path)
	if (kept.Length > 150)
		try FileDelete(kept.RemoveAt(1))
}
