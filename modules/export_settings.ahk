dm_ExportSettings(to, shared := 0)
{
	DirCreate to "\settings"
	for name in ["dm_config.ini", "field_config.ini", "manual_planters.ini", "mutations.ini"]
		if FileExist("settings\" name)
			if shared
				dm_ExportShared("settings\" name, to "\settings\" name)
			else
				FileCopy "settings\" name, to "\settings\" name, 1
	if !shared
	{
		if FileExist("settings\claim_times.ini")
			FileCopy "settings\claim_times.ini", to "\settings\claim_times.ini", 1
		if (UiTheme.ImagePath != "" && FileExist(UiTheme.ImagePath))
		{
			SplitPath UiTheme.ImagePath, , , &ext
			image := "settings\background_image." ext
			FileCopy UiTheme.ImagePath, to "\" image, 1
			FileAppend image, to "\" dm_LookImage(), "UTF-8"
		}
	}
	for folder in ["patterns", "paths"]
		Loop Files folder "\*.ahk"
			if ((folder = "patterns" || A_LoopFileName ~= "i)^(gt[bcfpq]|wf)-") && dm_OwnFile(A_LoopFileFullPath))
				DirCreate(to "\" folder), FileCopy(A_LoopFileFullPath, to "\" folder "\" A_LoopFileName, 1)
	FileAppend dm_ExportGuide(shared), to "\How to use these settings.txt", "UTF-8"
	return to
}
dm_ExportShared(from, to)
{
	text := ""
	Loop Parse FileRead(from), "`n", "`r"
	{
		if (p := InStr(A_LoopField, "="))
		{
			key := SubStr(A_LoopField, 1, p-1), value := SubStr(A_LoopField, p+1)
			if (key ~= "i)webhook|token$|channel|discord|^NightAnnouncement|^PrivServer|^FallbackServer|PingID"
				|| key ~= "^(Last|Total|Session)[A-Z]|^HoneyAverage$|^Gui[XY]$|^Planter(Name|Field|HarvestTime|HarvestFull|Nectar|EstPercent|GlitterC?|HarvestNow|SS)\d$|Quest(Progress|Aside)|^QuestLog"
				|| value ~= "i)://|\d{16,}|^[a-z]:[\\/]|\\\\|[\w-]{20,}\.[\w-]{5,}\.[\w-]{20,}")
				continue
		}
		text .= A_LoopField "`r`n"
	}
	FileAppend RTrim(text, "`r`n") "`r`n", to
}
dm_OwnFile(path)
{
	if InStr(FileRead(path), "nm_")
		return 1
	return FileExist("build.txt") && Abs(DateDiff(FileGetTime(path), FileGetTime("build.txt"), "Seconds")) > 300
}
dm_ExportGuide(shared) => "Settings from Mk.39 Macro, " dm_Mark(VersionID) ", " FormatTime(, "d MMMM yyyy HH:mm") "`r`n`r`n"
	. "1. Open the other Mk.39 Macro once, so that it makes its `"app`" folder. Then close it.`r`n"
	. "2. Copy everything in this folder and paste it into that `"app`" folder. Choose to replace the files.`r`n"
	. "3. Open the macro. If it asks about a pattern that came along, say yes only if you trust the person it is from.`r`n`r`n"
	. "The other macro can be the same Mark or a later one.`r`n"
	. (shared ? "Discord settings, private server links and claim times were left out. Set your own move speed, number of bees, hive slot and sprinkler on the Settings page.`r`n"
		: "Don't share this folder: it can hold your Discord bot token, webhook and private server link.`r`n")
dm_ExportButton(*)
{
	answer := MsgBox("Are these settings for yourself?`n`nYes: everything comes along, also your Discord bot token, webhook and private server link.`nNo, for somebody else: those are left out.", "Export Settings", 0x40123 " Owner" Desk.main.window.Hwnd)
	if (answer != "Yes" && answer != "No")
		return
	SplitPath A_WorkingDir, , &beside
	to := beside "\Mk.39 Settings " FormatTime(, "yyyy-MM-dd HH.mm.ss") (answer = "No" ? " (to share)" : "")
	try
		dm_ExportSettings(to, answer = "No")
	catch as e
	{
		MsgBox "The folder could not be made:`n" to "`n`n" e.Message, "Export Settings", 0x40030 " Owner" Desk.main.window.Hwnd
		return
	}
	Run 'explorer.exe "' to '"'
}
