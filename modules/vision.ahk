global TokenAI, PetalAI, SpikeAI, StarAI, AiPictures
dm_AiReady() => (exe_path64 != A_AhkPath && FileExist("lib\data\vision.bin"))
dm_AiWay(next := 0)
{
	static turn := 0
	if (TokenAI = "Off" || !dm_AiReady())
		return ""
	if (TokenAI = "Compare")
	{
		if next
			IniWrite(turn := !IniRead("settings\diagnostics\ai.ini", "Compare", "Turn", 1), "settings\diagnostics\ai.ini", "Compare", "Turn")
		return turn ? "without" : "with"
	}
	return (TokenAI = "Without path") ? "without" : "with"
}
dm_AiVars(f)
{
	return
	(
	'
	#Include "Vision.ahk"
	#Include "GroundLook.ahk"
	#Include "EdgeLook.ahk"
	#Include "AiWalk.ahk"
	' (NewWalk ? '' : 'global LookTime := 0') '
	AiField := {front: ' Round(f.front, 2) ', side: ' Round(f.side, 2) ', frontMax: ' Round(f.frontMax, 2) ', sideMax: ' Round(f.sideMax, 2) ', turn: ' Round(f.turn, 4) ', loot: ' (f.HasProp("loot") ? 1 : 0) ', round: ' (f.HasProp("round") ? f.round : 0) ', edge: ' (f.HasProp("edge") ? f.edge : 0) '}
	AiGreen := ' StarAI ', AiSave := ' AiPictures ', AiNote := 1
	AiSpeed() => ' (NewWalk ? 'SpeedNow()/4' : MoveSpeedNum/4) '
	'
	)
}
dm_AiPattern(pattern, way)
{
	if (way = "without")
		return 'if dm_Ai.Roam(45000)`n{`nSend "{F14 up}"`nreturn`n}`n' pattern
	if (way = "with" && NewWalk)
		return 'dm_Ai.Beside()`n' pattern '`ndm_Ai.Beside(0)'
	return pattern
}
dm_AiTrip(start, way := "", field := "", secs := 0, bag := 0)
{
	static before := 0
	if (TokenAI = "Off" || !dm_AiReady())
		return
	if start
	{
		honey := dm_AiHoney(), now := A_TickCount
		if (before && honey > before.honey && now - before.at < 3600000)
			dm_AppendFile("settings\diagnostics\ai trips.txt", FormatTime(, "MM-dd HH:mm") "`tround`t" before.way "`t" before.field "`t" Round((now - before.at)/1000) " s`t" Round((honey - before.honey)/(now - before.at)*3.6) " M honey an hour`n")
		before := honey ? {honey: honey, at: now, way: way, field: field} : 0
	}
	else if (secs > 20)
		dm_AppendFile("settings\diagnostics\ai trips.txt", FormatTime(, "MM-dd HH:mm") "`ttrip`t" way "`t" field "`t" secs " s`t" bag "% bag`n")
}
dm_AiHoney()
{
	if !dm_Ocr.Ready()
		return 0
	dm_GamePlace(), pBM := Gdip_BitmapFromScreen(windowX+windowWidth//2-241 "|" windowY+dm_GameTop() "|140|36"), honey := 0
	for line in dm_Ocr.Lines(pBM, 3)
		if (StrLen(n := RegExReplace(line.text, "\D")) > 5 && StrLen(n) < 19 && RegExMatch(line.text, "^\D{0,3}\d{1,3}([,. ]\d{3})+\D{0,3}$"))
			honey := Integer(n)
	Gdip_DisposeImage(pBM)
	return honey
}
