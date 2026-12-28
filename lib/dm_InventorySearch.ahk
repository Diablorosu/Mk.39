dm_InventorySearch(item, direction:="down", prescroll:=0, prescrolldir:="", scrolltoend:=1, max:=70){ ;~ item: string of item; direction: down or up; prescroll: number of scrolls before direction switch; prescrolldir: direction to prescroll, set blank for same as direction; scrolltoend: set 0 to omit scrolling to top/bottom after prescrolls; max: number of scrolls in total
	global bitmaps
	static hRoblox:=0, l:=0

	dm_OpenMenu("itemmenu")

	; detect inventory end for current hwnd
	if (hwnd := GetRobloxHWND())
	{
		if (hwnd != hRoblox)
		{
			ActivateRoblox()
			offsetY := GetYOffset(hwnd)
			GetRobloxClientPos(hwnd)
			pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" windowHeight-offsetY-150)

			Loop 40
			{
				if (Gdip_ImageSearch(pBMScreen, bitmaps["item"], &lpos, , , 6, , 2, , 2) = 1)
				{
					Gdip_DisposeImage(pBMScreen)
					l := SubStr(lpos, InStr(lpos, ",")+1)-60 ; image 20px, item 80px => y+20-80 = y-60
					hRoblox := hwnd
					break
				}
				else
				{
					if (A_Index = 40)
					{
						Gdip_DisposeImage(pBMScreen)
						return 0
					}
					else
					{
						Sleep 50
						Gdip_DisposeImage(pBMScreen)
						pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" windowHeight-offsetY-150)
					}
				}
			}
		}
	}
	else
		return 0 ; no roblox
	offsetY := GetYOffset(hwnd)

	; search inventory
	same := moved := freed := 0, last := ""
	Loop max*2
	{
		if (A_Index > max && freed < 2)
			return 0
		ActivateRoblox()
		GetRobloxClientPos(hwnd)
		pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" l)

		; wait for red vignette effect to disappear
		Loop 40
		{
			if (Gdip_ImageSearch(pBMScreen, bitmaps["item"], , , , 6, , 2) = 1)
				break
			else
			{
				if (A_Index = 40)
				{
					Gdip_DisposeImage(pBMScreen)
					return 0
				}
				else
				{
					Sleep 50
					Gdip_DisposeImage(pBMScreen)
					pBMScreen := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" l)
				}
			}
		}

		if (Gdip_ImageSearch(pBMScreen, bitmaps[item], &pos, , , , , 10, , 5) = 1) {
			if (!dm_Text.Mistaken(pBMScreen, bitmaps, item, Integer(StrSplit(pos, ",")[2])) && Still())
			{
				Gdip_DisposeImage(pBMScreen)
				break ; item found
			}
			pos := "" ; another item, or it slid out of sight at the edge of the list: go on scrolling
		}

		; does the list still move? The game ignores the wheel now and then, and after the last item there is nothing left to look at
		if (A_Index > prescroll+1)
		{
			now := Rows(pBMScreen)
			if (last && Changed(last, now))
				same := 0, moved++
			else if last
				same++
			last := now
		}
		Gdip_DisposeImage(pBMScreen)
		if (same >= 5)
		{
			if (moved > 1 || freed = 2)
				return 0
			same := moved := 0, last := "", freed++
			dm_SendEvent "{Click " windowX+windowWidth//2 " " windowY+windowHeight//2 " 0}"
			Sleep 200
			if (freed = 2) ; the other way still works: open the list again and go through it from the other end
			{
				direction := (direction = "down") ? "up" : "down"
				dm_OpenMenu("itemmenu", 1), dm_OpenMenu("itemmenu")
				Loop 100
				{
					dm_SendEvent "{Click " windowX+30 " " windowY+offsetY+260 " 0}"
					dm_SendInput "{Wheel" ((direction = "down") ? "Up" : "Down") "}"
					Sleep 50
				}
				Sleep 500
			}
		}

		switch A_Index
		{
			case (prescroll+1): ; scroll entire inventory on (prescroll+1)th search
			if (scrolltoend = 1)
			{
				Loop 100
				{
					dm_SendEvent "{Click " windowX+30 " " windowY+offsetY+200 " 0}"
					dm_SendInput "{Wheel" ((direction = "down") ? "Up" : "Down") "}"
					Sleep 50
				}
			}
			default: ; scroll once
			dm_SendEvent "{Click " windowX+30 " " windowY+offsetY+200 " 0}"
			dm_SendInput "{Wheel" ((A_Index <= prescroll) ? (prescrolldir ? ((prescrolldir = "Down") ? "Down" : "Up") : ((direction = "down") ? "Down" : "Up")) : ((direction = "down") ? "Down" : "Up")) "}"
			Sleep 50
		}
		Sleep 500 ; wait for scroll to finish
	}
	return (pos ? [30, SubStr(pos, InStr(pos, ",")+1)+190] : 0) ; return list of coordinates for dragging

	; The list glides, and on a slow computer it still does after the wait. Whoever drags then takes the item in the next row, such as
	; the Blue Clay Planter for the Red Clay Planter. Waits until the item stays in its place, 0 if it is gone
	Still()
	{
		local same := 0, now, pBMList ; pos is the one of the search
		Loop 20
		{
			Sleep 100
			pBMList := Gdip_BitmapFromScreen(windowX "|" windowY+offsetY+150 "|306|" l), now := ""
			Gdip_ImageSearch(pBMList, bitmaps[item], &now, , , , , 10, , 5)
			Gdip_DisposeImage(pBMList)
			same := (now = pos) ? same + 1 : 0, pos := now
			if (same = 2)
				break
		}
		return pos ? 1 : 0
	}

	; the names of the items, 60 x 60 pixels
	Rows(pBMList)
	{
		pixels := Buffer(14400, 0)
		pBM := Gdip_CreateBitmap(60, 60), G := Gdip_GraphicsFromImage(pBM)
		Gdip_DrawImage(G, pBMList, 0, 0, 60, 60, 90, 0, 200, l), Gdip_DeleteGraphics(G)
		Gdip_LockBits(pBM, 0, 0, 60, 60, &stride, &scan, &data)
		DllCall("RtlMoveMemory", "Ptr", pixels, "Ptr", scan, "UPtr", 14400)
		Gdip_UnlockBits(pBM, &data), Gdip_DisposeImage(pBM)
		return pixels
	}
	Changed(a, b)
	{
		n := 0
		Loop 3600
			if (Abs(NumGet(a, 4*A_Index-3, "UChar") - NumGet(b, 4*A_Index-3, "UChar")) > 40)
				n++
		return n >= 180 ; 5%
	}
}
