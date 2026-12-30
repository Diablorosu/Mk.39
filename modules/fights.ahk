dm_MobBack(names, full)
{
	if (youDied || !dm_Ocr.Ready())
		return 0
	named := "", turned := 0
	dm_GamePlace()
	Loop 10
	{
		look := A_Index
		if (look = 7)
		{
			if named
				break
			Turn(-1)
		}
		else if (look = 9)
			Turn(1)
		else if (look > 1)
			Sleep 400
		if (look = 3)
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth*3//10 "|" windowY+windowHeight*3//20 "|" windowWidth*2//5 "|" windowHeight//4), zoom := 3.3, above := windowHeight*3//20
		else if (look = 6)
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth*7//20 "|" windowY+windowHeight//5 "|" windowWidth*3//10 "|" windowHeight//5), zoom := 5, above := windowHeight//5
		else if Mod(look, 2)
			pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+150 "|" windowWidth "|" windowHeight-150), zoom := 1.3, above := 150
		else
			pBMScreen := Gdip_BitmapFromScreen(windowX+windowWidth//4 "|" windowY+windowHeight//6 "|" windowWidth*3//4 "|" windowHeight*3//5), zoom := 1.8, above := windowHeight//6
		if (look = 2 || look = 5 || look = 8 || look = 10)
			pSeen := pBMScreen, pBMScreen := dm_WhiteToBlack(pSeen), Gdip_DisposeImage(pSeen), zoom := 1.8
		lines := dm_Ocr.Lines(pBMScreen, zoom), Gdip_DisposeImage(pBMScreen)
		dm_JoinName(lines)
		for line in lines
		{
			left := 0
			if RegExMatch(line.text, "i)Defeated\W+(" names ")", &m)
				left := full
			else if (above + line.y < windowHeight*17//20 && line.text ~= "i)^\W?(\d{1,2}\s?:\s?\d\d|\d{1,2}\s?s)\W?$")
				left := dm_MobTime(line.text), m := ["The enemy"]
			else if RegExMatch(line.text, "i)^\W*(" names ")s?\W{0,3}(.*)$", &m)
			{
				if (m[2] = "")
					named := m[1]
				if !(left := dm_MobTime(m[2]))
					for other in lines
						if (Abs(other.x+other.w/2 - line.x-line.w/2) < line.w && other.y > line.y && other.y - line.y < 3*line.h && (left := dm_MobTime(other.text)))
							break
			}
			else if (!named && (part := dm_PartOfName(line.text, names)))
				named := part
			if (left && left <= full+5)
			{
				Turn(0)
				dm_setStatus("Detected", m[1] (left >= full-20 ? " was defeated on arrival" : " is back in " left//60 ":" Format("{:02}", Mod(left, 60))))
				return left
			}
		}
	}
	Turn(0)
	if named
		return (dm_setStatus("Detected", named " isn't back yet"), Min(300, full))
	dm_SaveDiagnostics("mob-time-not-read")
	return 0
	Turn(place)
	{
		if (place != turned)
			dm_SendInput("{" (place < turned ? RotLeft : RotRight) " " Abs(place - turned) "}"), turned := place, Sleep(300)
	}
}
dm_MobTime(text)
{
	if RegExMatch(text, "^\W*(\d{1,2})\s?[:.;]\s?(\d\d)\b", &t)
		return t[1]*60 + t[2]
	return RegExMatch(text, "i)^[^\w+]*(?|(\d{1,2})\s?s|([1-5]\d)5)\W*$", &t) ? Integer(t[1]) : 0
}
dm_PartOfName(text, names)
{
	letters := dm_Letters(text)
	for name in StrSplit(names, "|")
		if (StrLen(letters) >= 5 && StrLen(letters) < StrLen(whole := dm_Letters(name)) + 1 && SubStr(letters, 1, same := Max(5, StrLen(letters) - 1)) = SubStr(whole, 1, same))
			return name
	return ""
}
dm_WhiteToBlack(pBM)
{
	Gdip_GetImageDimensions(pBM, &w, &h), pNew := Gdip_CreateBitmap(w, h), G := Gdip_GraphicsFromImage(pNew)
	Gdip_DrawImage(G, pBM, 0, 0, w, h, 0, 0, w, h, "-2|-2|-2|0|0|-2|-2|-2|0|0|-2|-2|-2|0|0|0|0|0|1|0|5.2|5.2|5.2|0|1"), Gdip_DeleteGraphics(G)
	return pNew
}
dm_JoinName(lines)
{
	for line in lines
		if RegExMatch(line.text, "i)^\W*Rhino\W*$")
			for other in lines
				if (RegExMatch(other.text, "i)^\W*(Beetles?\b.*)$", &m) && Abs(other.x+other.w/2 - line.x-line.w/2) < Max(line.w, other.w) && other.y > line.y && other.y - line.y < 3*line.h)
				{
					other.text := "Rhino " m[1]
					break
				}
}
dm_FightMobs(maxSec, turn := 1, pace := 0, clearMs := 1500){
	global youDied
	turned := 0, steps := 0, start := lastSeen := A_TickCount
	keys := (pace = 2) ? [FwdKey, RightKey, BackKey, LeftKey] : [FwdKey, LeftKey, BackKey, RightKey], stepMs := Round(16000 / MoveSpeedNum)
	Loop
	{
		alive := 0
		for percent in HealthBars()
			if (percent > 0)
			{
				alive := 1
				break
			}
		if alive
			lastSeen := A_TickCount
		else
		{
			if (A_TickCount - lastSeen > clearMs)
				break
			if (turn && !turned && (A_TickCount - lastSeen > clearMs // 2))
				back(), dm_SendInput("{" RotLeft " 2}"), turned := 1
			dm_SendInput("{" ZoomOut "}")
		}
		if (youDied || (A_TickCount - start > maxSec * 1000))
			break
		if (pace && alive)
			dm_Move(stepMs, keys[Mod(steps++, 4) + 1])
		else
			Sleep 100
	}
	back()
	if turned
		dm_SendInput("{" RotRight " 2}")
	return !youDied
	back()
	{
		if !youDied
			switch Mod(steps, 4)
			{
				case 1: dm_Move(stepMs, keys[3])
				case 2: dm_Move(stepMs, keys[3], keys[4])
				case 3: dm_Move(stepMs, keys[4])
			}
		steps := 0
	}
}
