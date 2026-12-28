/*
Diablo Macro - keep running
Written for Diablo Macro on 2026-12-27. Licensed under GPL-3.0, see LICENSE.md.

Lets the macro go on for days without anybody looking:
	- when an error ends the main loop, the macro starts itself again and goes on playing. The more often that happens, the longer it waits
	- a part of the main loop that keeps failing, such as Quests, is left out for two hours, so that the rest goes on
	- the same when nothing has happened for a very long time
	- the helper scripts (background checks, Discord and log, heartbeat) are started again when they are gone
	- a program that has used up a lot of memory after days or weeks starts afresh, the macro itself only between two tasks
	- settings files that were damaged, for example when the computer lost power, are put back from the copy of the last good start
The times are in settings\keep_running.ini, the errors in settings\diagnostics\errors.txt.
*/

; memory and drawings of a program: Windows allows a 32-bit program about 2000 MB and any program 10000 drawings
class dm_Memory
{
	static Full := 0 ; this program is nearly out of memory: start afresh before the next task, see dm_Start
		, MaxMB := 900, MaxDrawings := 6000

	; every ten minutes. One line an hour goes to settings\diagnostics\memory.txt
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
				try WinClose(hwnd), line .= " (started afresh)", noted := 0 ; dm_KeepRunning opens it again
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
; starts the program afresh when its memory is nearly full. Called between two tasks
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

; goes with the thread that plays. If that ends without having said that it is done, an error ended it
class dm_LoopGuard
{
	done := 0
	__Delete()
	{
		if (!this.done && dm_Unattended())
			SetTimer(() => dm_StartAgain("an error"), -100)
	}
}

; restarts the macro, which then goes on playing. why: for the log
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
		SetTimer Restart, -60000 ; should this one still be here in a minute
		Run '"' A_AhkPath '" "' A_ScriptFullPath '" "1" "' heartbeat '"'
	}
	; notes that it happened now, and returns how often it did in the last seconds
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
; is this part of the main loop left out for now?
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

; called every two seconds while the program is open
dm_KeepRunning()
{
	global LastProgress, MacroState
	static last := 0, missing := Map(), reports := 0
	if (A_TickCount - last < 30000)
		return
	if (last && A_TickCount - last > 300000) ; the computer was asleep
		LastProgress := A_TickCount
	last := A_TickCount
	try dm_Memory.Look()
	if (MacroState = 2)
	{
		limit := 5400 ; an hour and a half without a new line in the status, or half an hour more than the longest time in a field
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
		else if ((missing[name] := missing.Get(name, 0) + 1) >= 2) ; twice in a row: it isn't only just starting
		{
			missing[name] := 0
			if (name = "StatMonitor") ; it only makes the hourly report: not more often than every 20 minutes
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
; the hourly report for Discord: only when a place to send it to is set
dm_ReportWanted()
{
	global ; the settings
	return discordCheck && (((discordMode = 0) && RegExMatch(webhook, "i)^https:\/\/(canary\.|ptb\.)?(discord|discordapp)\.com\/api\/webhooks\/([\d]+)\/([a-z0-9_-]+)$"))
		|| ((discordMode = 1) && (ReportChannelCheck = 1) && (ReportChannelID || MainChannelID)))
}
dm_RunReport() => Run('"' exe_path64 '" /script "' A_WorkingDir '\submacros\StatMonitorDiablo.ahk" "' VersionID '"')
dm_RunBackground()
{
	global ; the settings
	Run '"' exe_path32 '" /script "' A_WorkingDir '\submacros\backgroundDiablo.ahk" "' 0 '" "' 0 '" "' StingerCheck '" "' 0 '" "'
		. AnnounceGuidingStar '" "' ReconnectInterval '" "' ReconnectHour '" "' ReconnectMin '" "' EmergencyBalloonPingCheck '" "' ConvertBalloon '" "' NightMemoryMatchCheck '" "' 0 '"'
}

; before a settings file is read: a good one is copied, a damaged one is replaced by that copy. A file that isn't there stays away, so deleting it
; still means starting over
dm_GuardFile(name)
{
	path := A_WorkingDir "\settings\" name, folder := A_WorkingDir "\settings\backup", copy := folder "\" name
	try
	{
		if !FileExist(path)
			return
		good := IsWhole(path)
		if (FileExist(copy) && IsWhole(copy) && (!good || FileGetSize(path) < FileGetSize(copy)*0.5))
		{
			FileCopy path, folder "\damaged " name, 1
			FileCopy copy, path, 1
		}
		else if good
			DirCreate(folder), FileCopy(path, copy, 1)
	}

	IsWhole(file) ; a file that Windows couldn't finish is empty, or full of zeros
	{
		data := FileRead(file, "RAW")
		Loop Min(data.Size, 200000)
			if !NumGet(data, A_Index-1, "UChar")
				return 0
		return data.Size > 20 && InStr(StrGet(data, "CP0"), "=")
	}
}
; writes a whole settings file, so that there is always a complete one, whatever happens to the computer in between
dm_WriteWhole(path, text)
{
	whole := 0
	try
	{
		file := FileOpen(path ".new", "w-d"), file.Write(text), file.Close()
		if !(whole := FileGetSize(path ".new") >= StrPut(text, A_FileEncoding) - 1) ; the disk is full, which Write doesn't say: keep the old file
			return FileDelete(path ".new")
		FileMove path ".new", path, 1
	}
	catch
		if (whole || !FileExist(path)) ; the old file can't be replaced, for example because it is open somewhere
			file := FileOpen(path, "w-d"), file.Write(text), file.Close()
}
