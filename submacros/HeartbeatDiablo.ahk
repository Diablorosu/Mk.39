; Watches over the macro from outside. When a script of it stops answering, or the game is gone for ten minutes, everything is closed and started again.
#NoTrayIcon
#SingleInstance Force
#Include "%A_ScriptDir%\..\lib\Time.ahk"
#Include "%A_ScriptDir%\..\lib\ErrorHandling.ahk"
#Include "%A_ScriptDir%\..\lib\Signals.ahk"
#Include "%A_ScriptDir%\..\lib\Watchdog.ahk"
SetWorkingDir(A_ScriptDir)

dog := Watchdog(nowUnix())
OnMessage(Signals.setting, (first, second, *) => (first = Signals.settings["MacroState"] && dog.state := second, 0))
OnMessage(Signals.alive, (who, *) => (Signals.senders.Has(who) && dog.Alive(Signals.senders[who], nowUnix()), 0))

Loop {
	for script in [Signals.main, Signals.messenger, Signals.watcher]
		Signals.Post(script, Signals.alive)
	if GameIsOpen()
		dog.Alive("game", nowUnix())
	if (reason := dog.Look(nowUnix()))
		StartAgain(reason)
	Sleep(5000)
}

GameIsOpen() {
	DetectHiddenWindows(false)
	return WinExist("Roblox ahk_exe RobloxPlayerBeta.exe") || WinExist("Roblox ahk_exe ApplicationFrameHost.exe")
}

StartAgain(reason) {
	played := (dog.state = 2), dog.state := 0
	Loop {
		CloseMacro(), CloseGame()
		try Run('"' A_AhkPath '" "' A_ScriptDir '\diablo_macro.ahk" "' played '" "' A_ScriptHwnd '"') ; the second number tells it to leave this script alone
		catch as e
			dm_NoteError(e)
		if WinWait("Mk.39 Macro ahk_class AutoHotkeyGUI", , 300)
			break
	}
	Sleep(2000)
	Signals.Say(Signals.main, "Error: " reason "`nSuccessfully restarted macro!")
	Sleep(1000)
	dog.Forgive(nowUnix())
}

CloseMacro() {
	Loop 50 {
		if !(window := Signals.Window(Signals.main))
			return
		DetectHiddenWindows(true)
		try ProcessClose(WinGetPID("ahk_id " window))
		Sleep(100)
	}
}

; only the game of this Windows account: another one can be logged in on the same computer, with a macro of its own
CloseGame() {
	own := AccountOf(DllCall("GetCurrentProcessId"))
	try {
		for process in ComObjGet("winmgmts:").ExecQuery("SELECT ProcessId, Name, CommandLine FROM Win32_Process")
			if ((InStr(process.Name, "Roblox") || InStr(process.CommandLine "", "ROBLOXCORPORATION")) && AccountOf(process.ProcessId) = own)
				ProcessClose(process.ProcessId)
	}
	catch as e
		dm_NoteError(e)
}
AccountOf(process) => DllCall("ProcessIdToSessionId", "UInt", process, "UInt*", &session := 0) ? session : -1
