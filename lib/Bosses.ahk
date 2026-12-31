class Bosses {
	static List := Map("TunnelBear", {again: 7200, tries: 3, shown: "Tunnel Bear"}, "KingBeetle", {again: 21600, shown: "King Beetle"}
		, "StumpSnail", {again: 7200, shown: "Stump Snail"}, "Commando", {again: 1800, tries: 3, shown: "Commando Chick"}
		, "CoconutCrab", {again: 7200, lost: 14400, shown: "Coconut Crab"})
	static Rest(name) => Floor((Countdown.Of(name) || 1800) * dm_RespawnShare())
	static Due(name) => %name%Check && nowUnix() - Last%name% > this.Rest(name)
	static Note(name, again?) {
		global LastTunnelBear, LastKingBeetle, LastStumpSnail, LastCommando, LastCoconutCrab
		IniWrite Last%name% := nowUnix() - (IsSet(again) ? this.Rest(name) - again : 0), "settings\dm_config.ini", "Collect", "Last" name
	}
	static Fight(name) {
		boss := this.List[name], tries := boss.HasOwnProp("tries") ? 3 : 2
		Loop tries {
			dm_Reset(1, Max(0, Min(20, 50 - HiveBees)) * 1000)
			dm_setStatus("Traveling", boss.shown)
			result := this.%name%()
			if (result = "won") {
				this.Note(name), dm_CountUp("BossKills")
				return
			}
			if (result = "missing" && !youDied && (tries = 2 || A_Index = 3)) {
				dm_KeepPicture("missing " name), left := this.Back(name)
				dm_setStatus("Missing", boss.shown (left ? ", back in " dm_ClaimSpan(left) : "")), this.Note(name, left ? left + 5 : boss.again)
				return
			}
			if (result = "later" || ((result = "" || result = "missing") && A_Index = tries)) {
				this.Note(name, boss.HasOwnProp("lost") ? boss.lost : 1800)
				return
			}
			if (result = "stop")
				return
		}
	}
	static Back(name) { ; the time over the place where it comes back, such as 21:04:33
		if (youDied || !dm_Ocr.Ready())
			return 0
		Loop 4 {
			dm_GamePlace(), view := Gdip_BitmapFromScreen(windowX "|" windowY + 150 "|" windowWidth "|" windowHeight * 17 // 20 - 150)
			if (A_Index > 2)
				seen := view, view := dm_WhiteToBlack(seen), Gdip_DisposeImage(seen)
			lines := dm_Ocr.Lines(view, Mod(A_Index, 2) ? 1.3 : 2), Gdip_DisposeImage(view)
			for line in lines
				if (left := this.Time(line.text, this.Rest(name)))
					return left
			Sleep 300
		}
		return 0
	}
	static Time(text, most) => (RegExMatch(text, "(?<![\d:])(\d{1,2})\s?[:.]\s?([0-5]\d)\s?[:.]\s?([0-5]\d)(?!\d)", &t) && (left := t[1] * 3600 + t[2] * 60 + t[3]) <= most) ? left : 0
	static Seen(seconds, right := 0) {
		end := A_TickCount + seconds * 1000
		Loop {
			if HealthBars(right).Length
				return 1
			Sleep 200
		} until A_TickCount > end
		return 0
	}
	static Says(picture, near := 25) => dm_imgSearch(picture, near, "lowright")[1] = 0
	static Tells(name) {
		; the game's lines at the lower right: "Defeated ..." and "+5 Royal Jellies (from ...)"
		if !dm_Ocr.Ready()
			return 0
		dm_GamePlace(), view := Gdip_BitmapFromScreen(windowX + windowWidth * 3 // 4 "|" windowY + windowHeight * 3 // 5 "|" windowWidth // 4 "|" windowHeight * 2 // 5), lines := dm_Ocr.Lines(view, 2), Gdip_DisposeImage(view)
		for line in lines
			if InStr(line.text, name)
				return 1
		return 0
	}
	static BabyLove() {
		dm_setStatus("Waiting", "BabyLove Buff")
		Sleep 1500
		Loop 30 {
			if dm_Buff("babylove")
				return
			Sleep 1000
		}
	}
	static Way(name) => (dm_WaitForBees(), dm_gotoCollect(name))
	static Walk(way, limit := 60) => dm_WalkAll(Legs(way), limit)
	static TunnelBear() {
		this.Way("tunnelbear")
		dm_SendInput "{" RotLeft " 2}{" RotDown " 3}"
		Sleep 200
		if TunnelBearBabyCheck
			this.BabyLove()
		dm_setStatus("Searching", "Tunnel Bear")
		; the bear appears about 5 tiles past the line that wakes it (some 10 tiles down the tunnel), a second later, and kills at a touch.
		; On foot the character was just there, so it glides past; going back instead makes the bear go away
		this.Walk("b5 g:b1 b14 l2.5")
		if !this.Seen(5)
			return "missing"
		dm_setStatus("Attacking", "Tunnel Bear")
		dm_SendInput "{" RotUp " 3}"
		; the bear walks on slowly and never stops. Its bar tells how far it is: a 17th of the picture when it touches, a 28th where the bees
		; no longer attack it. So the character gives way in small steps, only as far as needed
		began := next := A_TickCount, gone := wide := 0
		while (A_TickCount - began < 160000 && !youDied) {
			bars := HealthBars().Length, gone := bars ? 0 : gone || A_TickCount
			if (this.Says("tunnelbeardead.png") || (gone && A_TickCount - gone > 1000 && this.Tells("Tunnel Bear"))) {
				dm_SendInput "{" RotDown " 3}"
				this.Note("TunnelBear"), dm_setStatus("Looting", "Tunnel Bear"), this.Walk("f54 b81")
				return "won"
			}
			if (gone && A_TickCount - gone > 15000)
				break
			if bars
				wide := BossHealth.widest / windowWidth
			if (wide > 1 / 22 && (bars || A_TickCount >= next))
				next := A_TickCount + 1500, this.Walk(wide > 1 / 19 ? "b5" : "b2.5", 5)
			else
				Sleep 100
		}
		return ""
	}
	static KingBeetle() {
		dm_gotoField("Blue Flower")
		this.Walk("fr22.5 f18")
		dm_SendInput "{" RotRight " 2}"
		Sleep 1000
		if KingBeetleBabyCheck
			this.Walk("b9"), this.BabyLove(), this.Walk("f6.75 l6.75")
		dm_WalkAll(Legs("r5") "Hop()`n" Legs("r3 fr5"), 30)
		dm_SendInput "{" RotLeft " 2}"
		dm_setStatus("Searching", "King Beetle")
		if !this.Seen(5, 1)
			return "missing"
		dm_setStatus("Attacking", "King Beetle")
		Sleep 2000
		at := [0, 0], won := 0
		for step in [[0, 0], [0, 9], [9, 0], [0, 9], [9, 0], [6.4, 6.4], [6.4, 6.4]] {
			Sprinklers.Step(-step[2], step[1]), at[1] += step[1], at[2] += step[2]
			Sleep 800
			if (won := this.Says("king.png"))
				break
		}
		if !won {
			dm_SendInput "{" RotLeft "}"
			Loop 300 {
				if (won := this.Says("king.png")) || youDied
					break
				Sleep 1000
			}
			dm_SendInput "{" RotRight "}"
		}
		if !won
			return ""
		this.Note("KingBeetle") ; now, not after looting: a restart in between made it come back every two hours
		if !dm_AmuletPrompt((KingBeetleAmuletMode = 1) ? 1 : 3, "King Beetle") {
			dm_setStatus("Looting", "King Beetle")
			Sprinklers.Step(at[2] - 15, 0), Sprinklers.Step(0, 5 - at[1])
			dm_loot(13.5, 7, "right", 1)
		}
		return "won"
	}
	static StumpSnail() {
		dm_gotoField("Stump")
		dm_setStatus("Searching", "Stump Snail")
		if !this.Seen(3)
			return "missing"
		this.Walk("f1")
		dm_setStatus("Attacking", "Stump Snail")
		Send "{" SC_1 "}"
		; the snail circles along the rim and only its head hurts, so the AI keeps to the round middle; it knows the usual camera only.
		; Without a sprinkler to go back to (round: 2) it stands still whenever it can't tell its place by the door behind the field
		ai := TokenAI != "Off" && dm_AiReady(), supreme := (SprinklerType = "Supreme"), paces := ai || supreme
		if !ai
			dm_SendInput "{" RotUp " 2}"
		health := BossHealth("Snail"), result := "", looks := empty := 0
		way := (ai ? "if dm_Ai.Roam(30000)`n	return`n" : "") Legs("r2.5 f2.5 l2.5 b2.5 l2.5 f2.5 r2.5 b2.5 l2.5 b2.5 r2.5 f2.5 r2.5 b2.5 l2.5 f2.5")
		Loop {
			if (paces && !GetKeyState("F14")) {
				if supreme
					dm_fieldDriftCompensation()
				if (currentWalk.name = "snail")
					Send "{F13}"
				else
					dm_createWalk(way, "snail", ai ? dm_AiVars({front: 0, side: 0, frontMax: 4, sideMax: 4, turn: 0, round: supreme ? 1 : 2}) : "")
				KeyWait "F14", "D T5 L"
			}
			Click "Down"
			Sleep 50
			if (Mod(++looks, 4) = 0 && dm_AmuletPrompt((ShellAmuletMode = 1) ? 1 : 3, "Shell") = 1)
				result := "won"
			else if youDied
				break
			else if dm_NightInterrupt()
				result := "stop"
			else if (Mod(looks, 10) = 0) {
				empty := dm_activeHoney() ? 0 : empty + 1
				if (empty >= 10)
					break
			}
			if (Mod(looks, 20) = 0 && (DisconnectCheck() || dm_MondoInterrupt()))
				result := "stop"
			if (result = "" && SnailTime != "Kill" && health.Minutes > SnailTime)
				dm_setStatus("Time Limit", "Stump Snail"), result := "later"
			health.Look()
		} until result != ""
		dm_endWalk()
		Click "Up"
		if !ai
			dm_SendInput "{" RotDown " 2}"
		if (result = "won")
			health.Over()
		return result
	}
	static CoconutCrab() {
		; the AI needs the usual camera, straight ahead. Leaving the field heals the crab, so only a lost connection stops the fight
		if !(dm_AiReady() && FileExist("lib\data\crab.bin"))
			return "later"
		dm_gotoField("Coconut")
		if youDied
			return ""
		dm_setStatus("Attacking", "Coconut Crab")
		if FileExist(fell := "settings\crab fallen.txt")
			FileDelete fell
		began := A_TickCount, seen := 0, left := 100, result := "", way := "dm_Crab.Fight(60000)", vars := dm_AiVars({front: 0, side: 0, frontMax: 10, sideMax: 14, turn: 0, loot: 1}) "`n#Include `"CrabMind.ahk`"`n"
		Loop {
			if !GetKeyState("F14") {
				if (currentWalk.name = "crab")
					Send "{F13}"
				else
					dm_createWalk(way, "crab", vars)
				KeyWait "F14", "D T5 L"
			}
			Click "Down"
			Sleep 100
			if youDied
				break
			if (bars := HealthBars()).Length
				left := bars[1], seen := A_TickCount
			gone := A_TickCount - (seen || began)
			; beaten: the bar was nearly empty and stays away. The AI goes on picking up tokens meanwhile, that is the loot
			if (seen && left < 25 && gone > 25000)
				result := "won"
			else if (!seen && gone > 25000)
				result := "missing"
			else if (gone > 60000 || FileExist(fell)) {
				if (FileExist(fell) && FileRead(fell) = "died")
					global youDied := 1
				break
			}
			else if (A_TickCount - began > 1800000)
				dm_setStatus("Time Limit", "Coconut Crab"), result := "later"
			else if (Mod(A_Index, 30) = 0 && DisconnectCheck())
				result := "stop"
		} until result != ""
		dm_endWalk()
		Click "Up"
		if (result = "won")
			dm_setStatus("Defeated", "Coconut Crab")
		return result
	}
	; switched off since Mark XXXI.X: nothing calls it, only "boss|Commando" in a test plan. Crossing the stones went well in 11 of 14 tries
	static Commando() {
		this.Way("commando")
		dm_WalkAll("Stones.Cross()", 90, '#Include "Stones.ahk"')
		if youDied
			return ""
		Loop {
			if !this.Says("ChickFled.png", 50)
				break
			if (A_Index = 5)
				return ""
			dm_WalkAll(dm_Walk(5, BackKey) "`nSleep 4000`n" dm_Walk(6, FwdKey) "`nHop()`nHyperSleep(1500)", 20)
		}
		dm_setStatus("Searching", "Commando Chick")
		dm_SendInput "{" ZoomIn " 4}"
		if !(won := this.Says("ChickDead.png", 50)) {
			if !this.Seen(5)
				return this.Says("ChickDead.png", 50) ? this.ChickLoot() : "missing"
			dm_setStatus("Attacking", "Commando Chick")
			health := BossHealth("Chick"), gone := 0
			; the AI picks up tokens meanwhile. It needs the usual camera, and the wall ahead tells it every 20 seconds how far the lava behind is
			if (ai := TokenAI != "Off" && dm_AiReady())
				dm_SendInput "{" ZoomOut " 4}"
			way := dm_Walk(16, FwdKey) "`n" dm_Walk(6, BackKey) "`ndm_Ai.x := dm_Ai.y := 0`ndm_Ai.Roam(20000)"
			Loop {
				if (ai && !GetKeyState("F14")) {
					if (currentWalk.name = "chick")
						Send "{F13}"
					else
						dm_createWalk(way, "chick", dm_AiVars({front: 0, side: 0, frontMax: 4, sideMax: 5, turn: 0}))
					KeyWait "F14", "D T5 L"
				}
				Click
				Sleep 100
				if this.Says("ChickDead.png", 50)
					break
				if youDied
					return (dm_endWalk(), "")
				if (Mod(A_Index, 20) = 0 && (DisconnectCheck() || dm_MondoInterrupt()))
					return (dm_endWalk(), "stop")
				if (ChickTime != "Kill" && health.Minutes > ChickTime) {
					dm_setStatus("Time Limit", "Commando Chick")
					return (dm_endWalk(), "later")
				}
				health.Look()
				gone := HealthBars().Length ? 0 : gone || A_TickCount
			} until (gone && A_TickCount - gone > 60000)
			health.Over(), dm_endWalk()
			if ai
				this.Walk("f16 b6")
		}
		return this.ChickLoot()
	}
	static ChickLoot() {
		dm_setStatus("Looting", "Commando Chick"), this.Walk("r5"), dm_loot(9, 4, "left"), dm_setStatus("Defeated", "Commando Chick")
		return "won"
	}
}
