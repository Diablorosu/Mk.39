#Include "%A_LineFile%\..\KeepNewest.ahk"
class ViciousBee {
	static Fields := [["Pepper", 35, 13.5], ["MountainTop", 25, 21], ["Rose", 15, 24], ["Cactus", 15, 11], ["Spider", 5, 21], ["Clover", 0, 21]]
	static Night := 300
	static Open(field) {
		for entry in this.Fields
			if (entry[1] = field)
				return Stinger%field%Check && HiveBees > entry[2]
		return 0
	}
	static Wanted() => StingerCheck && !(StingerDailyBonusCheck && nowUnix() - VBLastKilled < 79200)
	static Hunt() {
		if !this.Wanted()
			return
		list := []
		for entry in this.Fields
			if this.Open(entry[1])
				list.Push(entry)
		if !list.Length
			return
		this.began := nowUnix(), this.found := this.fought := this.ignoreDead := this.quiet := 0, this.checked := 0, this.moved := ""
		dm_setStatus("Starting", "Vicious Bee Cycle")
		dm_OpenChat()
		Sleep 500
		news := this.Chat(), this.ignoreDead := (news.what = "defeated")
		if (news.what = "attacking")
			for i, entry in list
				if (entry[1] = news.field) {
					list.InsertAt(1, list.RemoveAt(i))
					break
				}
		result := ["Not Found", "All fields checked"]
		while list.Length {
			entry := list.RemoveAt(1)
			if (nowUnix() - this.began > this.Night) {
				result := ["Not Found", "The night is over (5 minutes)"]
				break
			}
			this.checked++, this.since := nowUnix()
			if (over := this.Field(entry)) {
				result := over
				break
			}
			if (field := this.moved) {
				this.moved := ""
				if !this.Open(field) {
					result := ["Not Found", "It is in a field that is turned off (" field ")"]
					break
				}
				dm_setStatus("Detected", "Vicious Bee (" field ")")
				for other in this.Fields
					if (other[1] = field)
						list := [other]
				this.found := 1
			}
		}
		Click "Up"
		dm_setStatus("Completed", "Vicious Bee: " result[1] ", " result[2] "`nTime: " DurationFromSeconds(nowUnix() - this.began, "mm:ss") "`nFields Checked: " this.checked)
		if (result[1] = "Killed") {
			global VBLastKilled := nowUnix()
			IniWrite VBLastKilled, "settings\dm_config.ini", "Collect", "VBLastKilled"
			dm_CountUp("ViciousKills")
		}
	}
	static Field(entry) {
		global BeesAsleep
		field := entry[1]
		while (A_Index <= 3 || this.found) {
			dm_Reset(0, 2000, 0)
			dm_setStatus("Traveling", "Vicious Bee (" field ")" (A_Index > 1 ? ", attempt " A_Index : ""))
			if !this.found
				BeesAsleep := 0
			Loop 2 {
				if (this.found && !this.fought && this.Chat().what = "defeated") {
					dm_setStatus("Detected", "Vicious Bee - Killed")
					return ["Dead", "Killed by other player"]
				}
				if (A_Index = 1)
					dm_gotoField(field)
			}
			if !this.found {
				dm_setStatus("Searching", "Vicious Bee (" field ")")
				if !DisableToolUse
					Click "Down"
				again := 0
				for way in this.Lanes(field, entry[3]) {
					seen := this.Walk(way)
					if (seen.what = "defeated") {
						dm_setStatus("Detected", "Vicious Bee - Killed")
						return ["Dead", "Killed by other player"]
					}
					if (seen.what = "attacking") {
						if (seen.field != "" && seen.field != field)
							return (this.moved := seen.field, 0)
						this.found := 1
						break
					}
					if (seen.what = "died" || (seen.what = "no honey" && ++this.quiet >= 5)) {
						if (seen.what != "died")
							this.quiet := 0, dm_setStatus("Warning", "Vicious Bee: no honey, retrying")
						again := 1
						break
					}
				}
				if again
					continue
				Click "Up"
				if !this.found
					return 0
			}
			this.fought := 1
			if (over := this.Battle(field))
				return over
		}
		return 0
	}
	static Lanes(field, high) {
		size := Sprinklers.sizes[StrLower(RegExReplace(field, "(?<=[a-z])(?=[A-Z])", " "))]
		wide := Round(size[2] * 2), rows := Max(1, Round(high / 6)), gap := Round(high / rows, 1)
		ways := [Legs("r" wide / 2 " f" Round(high / 2, 1))]
		Loop Ceil(rows / 2)
			ways.Push(Legs("l" wide " b" gap " r" wide " b" gap))
		ways.Push(Legs("l" wide))
		return ways
	}
	static Walk(way, vars := "", fighting := 0) {
		dm_OpenChat(), dm_createWalk(way, , vars), KeyWait("F14", "D T5 L")
		end := A_TickCount + 20000, empty := 0, seen := {what: "", field: ""}
		while (GetKeyState("F14") && A_TickCount < end) {
			news := this.Chat()
			if (news.what = "defeated" || (news.what = "attacking" && !fighting && !youDied)) {
				seen := news
				break
			}
			if youDied {
				seen.what := "died"
				break
			}
			if (!dm_activeHoney() && ++empty > 10) {
				seen.what := "no honey"
				break
			}
		}
		dm_endWalk()
		return seen
	}
	static Battle(field) {
		global state := "Attacking"
		dm_setStatus("Attacking", "Vicious Bee (" field ")")
		square := "for key in [FwdKey, RightKey, BackKey, LeftKey] {`ndm_Walk(4, key)`nif (A_Index < 4)`nSleep 1000`n}", vars := ""
		if (SpikeAI && dm_AiReady())
			square := "if dm_Ai.Dodge(12000) {`nSend '{F14 up}'`nreturn`n}`n" square, vars := dm_AiVars({front: 0, side: 0, frontMax: 7, sideMax: 7, turn: 0})
		while (nowUnix() - this.since <= this.Night) {
			seen := this.Walk(square, vars, 1)
			if (seen.what = "defeated") {
				dm_setStatus("Killed", "Vicious Bee (" field ")")
				return ["Killed", "Killed"]
			}
			if (seen.what != "") {
				dm_setStatus("Retrying", "Vicious Bee (" field ")")
				return 0
			}
		}
		dm_setStatus("Aborting", "Vicious Bee - Timeout")
		return ["Failed", "Timeout"]
	}
	static Chat() {
		static opened := 0
		dm_GamePlace()
		if (nowUnix() - opened >= 40) {
			if GetKeyState("F14")
				this.Hover()
			else
				dm_OpenChat()
			opened := nowUnix()
			Sleep 50
		}
		news := this.Pictures()
		if (news.what = "attacking" && !this.found && dm_Ocr.Ready()) {
			if ((words := this.Words(2000)) != "attacking")
				news.what := words
		} else if ((news.what = "attacking" || this.found) && this.Words(8000) = "defeated")
			news.what := "defeated"
		if (news.what = "attacking") {
			this.ignoreDead := 0
			if (news.field = "") {
				this.Hover()
				Sleep 400
				if ((again := this.Pictures()).what = "attacking")
					news := again
			}
		} else if (news.what = "defeated" && this.ignoreDead)
			news.what := ""
		return news
	}
	static Hover() {
		top := windowY + dm_GameTop()
		MouseMove windowX + windowWidth - 22, top + 60
		Sleep 50
		MouseMove windowX + 350, top + 100
	}
	static Place() {
		w := (windowWidth >= 1195) ? 475 : Round(windowWidth * 0.4), h := (windowHeight >= 1156) ? 334 : Max(320, Round(windowHeight * 0.289))
		return {x: windowX + windowWidth - 8 - w, y: windowY + dm_GameTop() + 40, w: w, h: h}
	}
	static Pictures() {
		p := this.Place(), view := dm_Picture(p.x, p.y, p.w, p.h), from := p.y, news := {what: "", field: ""}
		Loop 20 {
			if !view.Find(bitmaps["vbdefeated"], p.x, from, p.w, p.y + p.h - from, 0, 1, , &y)
				break
			news.what := "defeated", from := y + 8
		}
		if view.Find(bitmaps["vbattack"], p.x, from, p.w, p.y + p.h - from, 0, 1, &x, &y) {
			left := x - p.x + 133, top := y - p.y, names := [], news.what := "attacking"
			for entry in this.Fields
				names.Push(entry[1])
			news.field := dm_Text.Best(view.bitmap, bitmaps["vbfield"], names, left, Max(0, top - 1), 0, top + 16, 650)
		}
		return news
	}
	static Words(rest) {
		static verdict := "", last := 0, folder := "settings\diagnostics\vicious bee"
		if (A_TickCount - last < rest || !dm_Ocr.Ready())
			return verdict
		this.Hover()
		Sleep 300
		p := this.Place(), view := dm_Picture(p.x, p.y, p.w, p.h), now := ""
		for line in dm_Ocr.Lines(view.bitmap) {
			text := dm_Letters(line.text)
			if InStr(text, "viciousbee")
				now := InStr(text, "defeat") ? "defeated" : InStr(text, "attack") ? "attacking" : now
		}
		if (now != verdict)
			try DirCreate(folder), Gdip_SaveBitmapToFile(view.bitmap, folder "\" FormatTime(, "MMdd-HHmmss") " " (now = "" ? "nothing" : now) ".png"), dm_KeepNewest(folder "\*.png", 40)
		last := A_TickCount
		return verdict := now
	}
}
