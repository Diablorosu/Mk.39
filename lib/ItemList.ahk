class ItemList {
	static window := 0, height := 0, passed := 0
	static Find(key, down, first, firstDown, ends, most) {
		this.passed := 0, above := (!down && ends && key ~= "i)Planter") ? this.AbovePlanters() : 0
		dm_OpenMenu("itemmenu")
		if !this.Measure()
			return 0
		this.key := key, looks := 0, left := first
		Loop 3 {
			if (A_Index > 1)
				above := 0
			if (A_Index = 2)
				dm_SendEvent("{Click " windowX + windowWidth // 2 " " windowY + windowHeight // 2 " 0}"), Sleep(200)
			else if (A_Index = 3)
				down := !down, dm_OpenMenu("itemmenu", 1), dm_OpenMenu("itemmenu"), this.ToEnd(down)
			before := 0, same := moved := 0
			while (looks++ < most || A_Index < 3 && looks < most * 2) {
				if !this.Look()
					return 0
				if (y := this.Seen())
					return y
				if (left > 0) {
					left--, this.Turn(firstDown)
				} else if (left = 0) {
					left := -1
					if ends
						this.ToEnd(down)
				} else {
					if above { ; planters stand near the end: once what lies above them shows, they have all gone by
						high := dm_Text.Best(this.view, bitmaps, above, 0, 0, 306, this.height, 420) != ""
						if !before
							high ? above := 0 : seen := 0
						else if (high && ++seen = 2)
							return (this.passed := 1, 0)
					}
					now := this.Names()
					if before
						this.Differ(before, now) ? (moved++, same := 0) : same++
					before := now
					if (same >= 5)
						break
					this.Turn(down)
				}
				Sleep 500
			}
			if (same < 5 || moved > 1)
				return 0
		}
		return 0
	}
	static AbovePlanters() {
		static list := 0
		if !list {
			list := [], items := InventoryItems()
			for i, name in items
				if (name ~= "Planter$") {
					Loop 16
						list.Push(dm_ItemKey(items[i - A_Index]))
					break
				}
		}
		return list
	}
	static Turn(down) {
		dm_SendEvent "{Click " windowX + 30 " " windowY + this.top + 50 " 0}"
		dm_SendInput down ? "{WheelDown}" : "{WheelUp}"
		Sleep 50
	}
	static ToEnd(down) {
		Loop 100
			this.Turn(!down)
	}
	static Measure() {
		if !(game := dm_Game())
			return 0
		dm_GameFront()
		dm_GamePlace(game), this.top := dm_GameTop(game) + 150
		if (game = this.window)
			return 1
		Loop 40 {
			view := this.Picture(windowHeight - this.top)
			found := dm_Seen(view, bitmaps["item"], &spot, , , 6, , 2, , 2) = 1
			Gdip_DisposeImage(view)
			if found
				return (this.window := game, this.height := StrSplit(spot, ",")[2] - 60, 1)
			Sleep 50
		}
		return 0
	}
	static Picture(height) => Gdip_BitmapFromScreen(windowX "|" windowY + this.top "|306|" height)
	static Look() {
		dm_GameFront(), dm_GamePlace(this.window)
		Loop 40 {
			if this.HasOwnProp("view")
				Gdip_DisposeImage(this.view)
			this.view := this.Picture(this.height)
			if (dm_Seen(this.view, bitmaps["item"], , , , 6, , 2) = 1)
				return 1
			Sleep 50
		}
		return 0
	}
	static Seen() {
		if !(y := this.Row()) || dm_Text.Mistaken(this.view, bitmaps, this.key, y - 1)
			return 0
		same := 0
		Loop 20 {
			Sleep 100
			Gdip_DisposeImage(this.view), this.view := this.Picture(this.height)
			now := this.Row(), same := (now = y) ? same + 1 : 0, y := now
			if (same = 2)
				break
		}
		return y ? y - 1 + this.top + 40 : 0
	}
	static Row() => dm_Seen(this.view, bitmaps[this.key], &spot, , , , , 10, , 5) = 1 ? Integer(StrSplit(spot, ",")[2]) + 1 : 0
	static Names() {
		small := Gdip_CreateBitmap(60, 60), canvas := Gdip_GraphicsFromImage(small)
		Gdip_DrawImage(canvas, this.view, 0, 0, 60, 60, 90, 0, 200, this.height), Gdip_DeleteGraphics(canvas)
		copy := Buffer(14400, 0)
		if !Gdip_LockBits(small, 0, 0, 60, 60, &stride, &pixels, &data)
			DllCall("RtlMoveMemory", "Ptr", copy, "Ptr", pixels, "UPtr", 14400), Gdip_UnlockBits(small, &data)
		Gdip_DisposeImage(small)
		return copy
	}
	static Differ(a, b) {
		changed := 0
		Loop 3600
			changed += Abs(NumGet(a, A_Index * 4 - 3, "UChar") - NumGet(b, A_Index * 4 - 3, "UChar")) > 40
		return changed >= 180
	}
}
dm_InventorySearch(item, direction := "down", prescroll := 0, prescrolldir := "", scrolltoend := 1, max := 70) {
	down := direction = "down"
	y := ItemList.Find(item, down, prescroll, prescrolldir ? prescrolldir = "down" : down, scrolltoend, max)
	return y ? [30, y] : 0
}
