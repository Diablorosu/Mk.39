; A small window that stays in front of the game: when planters, blender, shrine, strong enemies and the next reconnect are due, and what the macro does.
#SingleInstance Force
#NoTrayIcon
#Include "%A_ScriptDir%\..\lib"
#Include "ErrorHandling.ahk"
#Include "Gdip_All.ahk"
#Include "ui_theme.ahk"
#Include "Form.ahk"
#Include "LiveSettings.ahk"
#Include "Countdown.ahk"
#Include "GameFacts.ahk"
#Include "TimerWindow.ahk"
SetWorkingDir(A_ScriptDir "\..")
drawing := Gdip_Startup(), dm_LoadTheme()
UiGui.S := 1
LiveSettings.Read()
view := TimerWindow()
OnMessage(Signals.setting, (which, value, *) => (which = Signals.settings["night for the planter window"] && view.Sky(value), 0), 255)
OnExit((*) => view.Remember())
Loop {
	LiveSettings.Read()
	try view.Update()
	catch as e
		dm_NoteError(e)
	Sleep(1100 - A_MSec) ; just after the clock changed
}
