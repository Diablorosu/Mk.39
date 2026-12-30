class GrowthBar {
	static grown := 0x86D570, rest := 0x567848
	static Read() {
		dm_GameFront(1), dm_GamePlace()
		if !windowWidth
			return 0
		view := Gdip_BitmapFromScreen(windowX "|" windowY "|" windowWidth "|" windowHeight), share := 0
		if !Gdip_LockBits(view, 0, 0, windowWidth, windowHeight, &stride, &pixels, &data, 1)
			share := this.In(pixels, stride, windowWidth, windowHeight), Gdip_UnlockBits(view, &data)
		Gdip_DisposeImage(view)
		return share
	}
	static In(pixels, stride, w, h) {
		y := 4
		while (y < h - 8) {
			row := pixels + y * stride, x := 0
			while (x < w) {
				if (Color(x) = this.grown) {
					from := x
					while (from > 0 && Color(from - 1) = this.grown)
						from--
					while (x < w && Color(x) = this.grown)
						x++
					middle := x
					while (x < w && Color(x) = this.rest)
						x++
					if (x - middle > 1 && x - from > 20 && (NumGet(row + 4 * stride + from * 4, "UInt") & 0xFFFFFF = this.grown || NumGet(row - 4 * stride + from * 4, "UInt") & 0xFFFFFF = this.grown))
						return (middle - from) / (x - from)
				}
				x += 2
			}
			y += 4
		}
		return 0
		Color(x) => NumGet(row + x * 4, "UInt") & 0xFFFFFF
	}
}
dm_PlanterTimeUpdate(field, say := 1) {
	Loop 3 {
		slot := A_Index
		if (PlanterField%slot% != field || !((PlanterMode = 2 && HarvestFullGrown) || (PlanterMode = 1 && PlanterHarvestFull%slot% = "Full")))
			continue
		hours := 0
		for kind in dm_FieldPlanters(field)
			if (kind[1] = PlanterName%slot%)
				hours := kind[4]
		if !hours
			continue
		expected := 1 - (PlanterHarvestTime%slot% - nowUnix()) / 3600 / hours, turned := 0, share := 0
		dm_SendInput "{" RotUp " 4}"
		Sleep 200
		Loop 20 {
			first := GrowthBar.Read()
			if (first && Abs(first - expected) <= 0.1) {
				share := first
				break
			}
			if first {
				Sleep 2000
				dm_SendInput "{" RotRight " 2}"
				Sleep 100
				second := GrowthBar.Read()
				dm_SendInput "{" RotLeft " 2}"
				Sleep 100
				if (second && Abs(second - first) <= 0.1) {
					share := (first + second) / 2
					break
				}
			}
			Sleep 100
			dm_SendInput "{" ZoomOut "}"
			if (A_Index = 10)
				turned := 1, dm_SendInput("{" RotLeft " 2}")
		}
		if share {
			dm_KeepSetting("PlanterHarvestTime" slot, nowUnix() + Round((1 - share) * hours * 3600))
			if say
				dm_setStatus("Detected", PlanterName%slot% "`nField: " field " - Est. Progress: " Round(share * 100) "%")
		}
		dm_SendInput "{" RotDown " 4}" (turned ? "{" RotRight " 2}" : "")
		Sleep 500
	}
}
