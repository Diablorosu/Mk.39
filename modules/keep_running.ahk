class dm_Memory
{
	static Full := 0
		, MaxMB := 900, MaxDrawings := 6000
	static Look()
	{
		static last := 0, noted := 0
		if (last && A_TickCount - last < 600000)
			return
		last := A_TickCount, line := ""
		if (use := this.Use(DllCall("GetCurrentProcessId")))
			line := "macro " use.mb " MB " use.drawings " drawings", this.Full := this.TooMuch(use)
		DetectHiddenWindows 1
		for name in ["Heartbeat", "Status", "background", "StatMonitor"]
		{
			if (!(hwnd := WinExist(name "Diablo.ahk ahk_class AutoHotkey")) || !(use := this.Use(WinGetPID(hwnd))))
				continue
			line .= ", " name " " use.mb " MB " use.drawings " drawings"
			if this.TooMuch(use)
				try WinClose(hwnd), line .= " (started afresh)", noted := 0
		}
		DetectHiddenWindows 0
		if (line != "" && (!noted || this.Full || A_TickCount - noted >= 3600000))
			noted := A_TickCount, dm_AppendFile("settings\diagnostics\memory.txt", FormatTime(, "yyyy-MM-dd HH:mm") " " line "`n", 100000)
	}
	static TooMuch(use) => use.mb > this.MaxMB || use.drawings > this.MaxDrawings
	static Use(pid)
	{
		if !(process := DllCall("OpenProcess", "UInt", 0x1000, "Int", 0, "UInt", pid, "Ptr"))
			if !(process := DllCall("OpenProcess", "UInt", 0x400, "Int", 0, "UInt", pid, "Ptr"))
				return 0
		size := A_PtrSize = 8 ? 72 : 40, info := Buffer(size, 0), NumPut("UInt", size, info), use := 0
		if DllCall("psapi\GetProcessMemoryInfo", "Ptr", process, "Ptr", info, "UInt", size)
			use := {mb: NumGet(info, A_PtrSize = 8 ? 56 : 32, "UPtr")//1048576, drawings: DllCall("GetGuiResources", "Ptr", process, "UInt", 0, "UInt")}
		DllCall("CloseHandle", "Ptr", process)
		return use
	}
}
dm_FreshStart()
{
	if !dm_Memory.Full
		return
	dm_setStatus("Startup", "The macro has used a lot of memory and starts afresh"), Sleep(2000)
	DetectHiddenWindows 1
	heartbeat := WinExist("HeartbeatDiablo.ahk ahk_class AutoHotkey")
	DetectHiddenWindows 0
	Run '"' A_AhkPath '" "' A_ScriptFullPath '" "1" "' heartbeat '"'
	Sleep 60000
}
class dm_LoopGuard
{
	done := 0
	__Delete()
	{
		if (!this.done && dm_Unattended())
			SetTimer(() => dm_StartAgain("an error"), -100)
	}
}
dm_StartAgain(why)
{
	global QueueGroup
	static busy := 0
	if busy
		return
	busy := 1
	failed := QueueGroup, now := nowUnix()
	recent := HowOften("Restarts", "Times", 3600), wait := recent < 3 ? 5 : recent < 6 ? 300 : 1200
	note := ""
	if (failed != "" && HowOften("Failed", failed, 10800) >= 3)
	{
		try IniWrite now + 7200, "settings\keep_running.ini", "Rest", failed
		note := "`n" failed " failed three times and is left out for two hours"
	}
	try dm_endWalk()
	try dm_SendInput("{" FwdKey " up}{" BackKey " up}{" LeftKey " up}{" RightKey " up}{" SC_Space " up}"), Click("Up")
	dm_setStatus("Error", "The macro stopped after " why (failed = "" ? "" : " in " failed) " and starts itself again" (wait > 5 ? " in " wait//60 " minutes" : "") note)
	SetTimer Restart, -wait*1000
	Restart()
	{
		DetectHiddenWindows 1
		heartbeat := WinExist("HeartbeatDiablo.ahk ahk_class AutoHotkey")
		SetTimer Restart, -60000
		Run '"' A_AhkPath '" "' A_ScriptFullPath '" "1" "' heartbeat '"'
	}
	HowOften(section, key, seconds)
	{
		times := now, count := 1
		try Loop Parse IniRead("settings\keep_running.ini", section, key, ""), ","
			if (IsInteger(A_LoopField) && A_LoopField > now - seconds && A_LoopField <= now)
				times .= "," A_LoopField, count++
		try IniWrite times, "settings\keep_running.ini", section, key
		return count
	}
}
dm_GroupRests(group)
{
	static rests := 0
	if !rests
	{
		rests := Map()
		try Loop Parse IniRead("settings\keep_running.ini", "Rest"), "`n", "`r"
			if (RegExMatch(A_LoopField, "^(\w+)=(\d+)$", &m) && m[2] < nowUnix() + 7300)
				rests[m[1]] := Integer(m[2])
	}
	return rests.Has(group) && rests[group] > nowUnix()
}
dm_KeepRunning()
{
	global LastProgress, MacroState
	static last := 0, missing := Map(), reports := 0
	if (A_TickCount - last < 30000)
		return
	if (last && A_TickCount - last > 300000)
		LastProgress := A_TickCount
	last := A_TickCount
	try dm_Memory.Look()
	if (MacroState = 2)
	{
		limit := 5400
		Loop 3
			try limit := Max(limit, FieldUntilMins%A_Index%*60 + 1800)
		if (A_TickCount - LastProgress > limit*1000)
			return (LastProgress := A_TickCount, dm_StartAgain("nothing happened for " limit//60 " minutes"))
	}
	DetectHiddenWindows 1
	for name, run in Map("Heartbeat", dm_RunHeartbeat, "Status", dm_RunStatus, "background", dm_RunBackground, "StatMonitor", dm_RunReport)
	{
		if (WinExist(name "Diablo.ahk ahk_class AutoHotkey") || (name = "background" && MacroState != 2)
			|| (name = "StatMonitor" && (MacroState != 2 || A_TickCount < reports || !dm_ReportWanted())))
			missing[name] := 0
		else if ((missing[name] := missing.Get(name, 0) + 1) >= 2)
		{
			missing[name] := 0
			if (name = "StatMonitor")
				reports := A_TickCount + 1200000
			try run()
			SetTimer Tell, -4000
		}
	}
	DetectHiddenWindows 0
	Tell()
	{
		DetectHiddenWindows 1
		for name in ["Heartbeat", "Status", "background"]
			if WinExist(name "Diablo.ahk ahk_class AutoHotkey")
				try PostMessage 0x5552, 23, MacroState
		DetectHiddenWindows 0
	}
}
dm_RunHeartbeat() => Run('"' exe_path32 '" /script "' A_WorkingDir '\submacros\HeartbeatDiablo.ahk"')
dm_ReportWanted()
{
	global
	return discordCheck && (((discordMode = 0) && RegExMatch(webhook, "i)^https:\/\/(canary\.|ptb\.)?(discord|discordapp)\.com\/api\/webhooks\/([\d]+)\/([a-z0-9_-]+)$"))
		|| ((discordMode = 1) && (ReportChannelCheck = 1) && (ReportChannelID || MainChannelID)))
}
dm_RunReport() => Run('"' exe_path64 '" /script "' A_WorkingDir '\submacros\StatMonitorDiablo.ahk" "' VersionID '"')
dm_RunBackground() => Run('"' exe_path32 '" /script "' A_WorkingDir '\submacros\backgroundDiablo.ahk" 1')
