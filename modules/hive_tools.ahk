class BeeTools {
	static going := 0
	static Begin(title, about) {
		this.title := title
		if (MacroState = 2)
			return this.Tell("Stop the macro first.")
		if !dm_Game()
			return this.Tell("Open Bee Swarm Simulator first.")
		if (about && MsgBox(about "`n`nDon't move or resize the game while this goes on. Shift, Escape or the right mouse button ends it.", title, 0x40041) != "OK")
			return 0
		dm_GameFront(), dm_GamePlace(), this.top := dm_GameTop(), this.going := 1
		for key in ["Shift", "Escape", "RButton"]
			try Hotkey("~*" key, (*) => this.going := 0, "On")
		return 1
	}
	static End(said := "") {
		this.going := 0
		for key in ["Shift", "Escape", "RButton"]
			try Hotkey("~*" key, "Off")
		ToolTip()
		return said ? this.Tell(said) : 0
	}
	static Tell(text) => (MsgBox(text, this.title, 0x40040 " T60"), 0)
	static Keep(what) => (MsgBox(what "`n`nKeep it?", this.title, 0x40024) = "Yes") ? 1 : (dm_GameFront(), Sleep(200), 0)
	static ShowMe() {
		KeyWait "LButton"
		while (this.going && !GetKeyState("LButton", "P"))
			ToolTip("Click the slot of the bee"), Sleep(20)
		ToolTip()
		if !this.going
			return 0
		MouseGetPos &x, &y
		KeyWait "LButton"
		if (x < windowX || x > windowX + windowWidth || y < windowY || y > windowY + windowHeight)
			return (this.Tell("That was outside the game."), 0)
		this.bee := [x, y]
		return 1
	}
	static Give(item, down, first) {
		if !(from := first ? dm_InventorySearch(item, down) : dm_InventorySearch(item, down, , , 0, 7)) && !(from := dm_InventorySearch(item, down))
			return 0
		dm_GamePlace()
		dm_Drag(windowX + from[1], windowY + from[2], this.bee[1], this.bee[2], 5)
		return 1
	}
	static Bee() {
		dm_GamePlace()
		view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 160 "|" windowY + this.top + Round(windowHeight * 0.4) - 160 "|320|220")
		words := dm_Letters(dm_Ocr.Text(view, 3)), Gdip_GetImageDimensions(view, &w, &h), gold := 0
		if !Gdip_LockBits(view, 0, 0, w, h, &stride, &scan, &data, 1) {
			Loop h // 2 {
				row := (A_Index - 1) * 2
				Loop w // 2
					gold += (NumGet(scan, row * stride + (A_Index - 1) * 8, "UInt") & 0xFFFFFF) = 0xFFAC33
			}
			Gdip_UnlockBits(view, &data)
		}
		Gdip_DisposeImage(view)
		name := ""
		for bee in JellyWindow.Bees
			if InStr(words, StrLower(bee) "bee")
				name := bee
		if (name = "" && InStr(words, "basicbee"))
			name := "Basic"
		return {name: name, words: words, gifted: gold >= 12 || InStr(words, "gifted") > 0}
	}
	static IsMythic(name) => name ~= "^(Buoyant|Fuzzy|Precise|Spicy|Tadpole|Vector)$"
	static SayYes(tries := 1) {
		Loop tries {
			if !this.going
				return 0
			dm_GamePlace(), left := windowX + windowWidth // 2 - 250, top := windowY + windowHeight // 2 - 52
			view := Gdip_BitmapFromScreen(left "|" top "|500|150")
			asked := dm_Seen(view, bitmaps["yes"], &spot, , , , , 2, , 2) = 1, Gdip_DisposeImage(view)
			if asked {
				at := StrSplit(spot, ",")
				dm_SendEvent "{Click " left + at[1] " " top + at[2] "}"
				Sleep 750
				return 1
			}
			Sleep 100
		}
		return 0
	}
	static Feed() {
		if !this.Begin("Bitterberries", "The macro feeds Bitterberries to one bee until it mutates. The bee has to be radioactive all the time, and its slot has to be in view.")
			return
		answer := InputBox("How many Bitterberries each time?", this.title, "w300 h120", 30)
		if (answer.Result != "OK" || !IsInteger(answer.Value) || answer.Value < 1)
			return this.End()
		if (answer.Value > 100 && MsgBox(answer.Value " each time?", this.title, 0x40034) != "Yes")
			return this.End()
		dm_GameFront(), failed := 0
		if !this.ShowMe()
			return this.End()
		while this.going {
			if !this.Give("bitterberry", "down", A_Index = 1)
				return this.End("There are no Bitterberries left.")
			found := 0
			Loop 15 {
				Sleep 100
				if (found := dm_FeedBox(&x, &y))
					break
			}
			if !found {
				if (++failed = 5)
					return this.End("The food doesn't reach the bee. Is its slot still in view?")
				continue
			}
			failed := 0
			dm_FeedClick(x + 200, y)
			Send "{Text}" answer.Value
			Sleep 150
			dm_FeedClick(x + 60, y)
			Sleep 800
			if (this.Changed() && this.Keep("The bee has a mutation!"))
				return this.End()
			this.CloseBee()
		}
		this.End()
	}
	static Changed() {
		dm_GamePlace()
		view := Gdip_BitmapFromScreen(windowX + windowWidth // 2 - 320 "|" windowY + this.top + Round(windowHeight * 0.4) - 20 "|230|130")
		words := dm_Letters(dm_Ocr.Text(view, 3)), Gdip_DisposeImage(view)
		this.said := words
		return InStr(words, "mutation") > 0
	}
	static CloseBee() {
		dm_SendEvent "{Click " windowX + windowWidth // 2 - 132 " " windowY + this.top + Round(windowHeight * 0.4) - 150 "}"
	}
	static Hatch() {
		if !this.Begin("Gifted Basic Bee", "The macro uses Basic Eggs on one slot until a gifted Basic Bee comes out. THE BEE IN THAT SLOT IS LOST. Between two eggs it uses a Royal Jelly, because an egg can't replace a Basic Bee.")
			return
		dm_GameFront()
		if !this.ShowMe()
			return this.End()
		jelly := 0
		while this.going {
			if !this.Give(jelly ? "royaljelly" : "basicegg", jelly ? "down" : "up", A_Index = 1)
				return this.End("There are no " (jelly ? "Royal Jellies" : "Basic Eggs") " left.")
			if !this.SayYes(12) {
				jelly := !jelly, failed := IsSet(failed) ? failed + 1 : 1
				if (failed = 6)
					return this.End("Nothing reaches the slot. Is it still in view?")
				continue
			}
			failed := 0, bee := this.Bee()
			if (bee.gifted && bee.name = "Basic")
				return this.End("There it is: a gifted Basic Bee!")
			if (this.IsMythic(bee.name) && this.Keep("A mythic bee: " bee.name (bee.gifted ? ", and gifted!" : "!")) || bee.gifted && this.Keep("A gifted " bee.name " Bee!"))
				return this.End()
			jelly := bee.name = "Basic"
		}
		this.End()
	}
	static Jelly(wanted) {
		if !dm_Ocr.Ready()
			return (this.title := "Royal Jelly", this.Tell("Windows can't read text on this computer: " dm_Ocr.Error))
		if !this.Begin("Royal Jelly", "")
			return
		looked := 0
		while this.going {
			dm_GameFront(), dm_GamePlace()
			dm_SendEvent "{Click " windowX + windowWidth // 2 + 10 " " windowY + this.top + Round(windowHeight * 0.4) + 230 "}"
			Sleep 800
			if !this.going
				break
			bee := this.Bee()
			if (bee.name = "") {
				if (++looked = 5)
					return this.End("The macro can't read the name of the bee. Use the first Royal Jelly by hand and leave its window open.")
				continue
			}
			looked := 0, right := 0
			if (wanted.mythic && this.IsMythic(bee.name))
				return this.End("A mythic bee: " bee.name "!")
			if (wanted.gifted && bee.gifted)
				return this.End("A gifted " bee.name " Bee!")
			for name in wanted.bees
				right |= name = bee.name
			if (right && wanted.changes.Length)
				right := this.Changed() && this.Names(wanted.changes)
			if (right && this.Keep((bee.gifted ? "A gifted " : "") bee.name " Bee"))
				return this.End()
		}
		this.End()
	}
	static Names(changes) {
		static words := Map("Ability", "ability|token", "Gather", "gather", "Convert", "convertamount|convertrate", "Instant", "instant", "Crit", "crit", "Attack", "attack"
			, "Energy", "energy", "Movespeed", "movespeed|movement")
		for name in changes
			if (this.said ~= words.Get(name, StrLower(name)))
				return 1
		return 0
	}
	static List() {
		static all := "Basic Bomber Brave Bumble Cool Hasty Looker Rad Rascal Stubborn Bubble Bucko Commander Demo Exhausted Fire Frosty Honey Rage Riley Shocked "
			. "Baby Carpenter Demon Diamond Lion Music Ninja Shy Buoyant Fuzzy Precise Spicy Tadpole Vector Bear Cobalt Crimson Digital Festive Gummy Photon Puppy Tabby Vicious Windy"
		if !dm_Ocr.Ready()
			return (this.title := "My bees", this.Tell("Windows can't read text on this computer: " dm_Ocr.Error))
		if !this.Begin("My bees", "")
			return
		dm_OpenMenu(), dm_OpenMenu("beemenu"), found := Map(), same := 0, before := ""
		Loop 60
			dm_SendInput "{WheelUp}"
		Sleep 600
		while (this.going && same < 3 && A_Index < 60) {
			view := Gdip_BitmapFromScreen(windowX "|" windowY + this.top + 150 "|306|" windowHeight - this.top - 150), read := ""
			lines := dm_Ocr.Lines(view, 2), Gdip_DisposeImage(view), here := ""
			for line in lines {
				read .= line.text "`n"
				for bee in StrSplit(all, " ")
					if InStr(dm_Letters(line.text), StrLower(bee) "bee")
						here := bee, found[bee] := found.Get(bee, {many: 1, gifted: 0}), found[bee].gifted |= InStr(line.text, "gifted") > 0
				if (here != "" && RegExMatch(line.text, "i)\bx\s?(\d{1,2})\b", &many))
					found[here].many := Integer(many[1])
			}
			same := (read = before) ? same + 1 : 0, before := read
			MouseMove windowX + 30, windowY + this.top + 200, 5
			Loop 2
				dm_SendInput("{WheelDown}"), Sleep(50)
			Sleep 500
		}
		text := "", kinds := 0
		for bee in StrSplit(all, " ")
			if found.Has(bee)
				text .= found[bee].many " x " (found[bee].gifted ? "Gifted " : "") bee " Bee`n", kinds++
		dm_OpenMenu()
		if kinds
			A_Clipboard := text
		return this.End(kinds ? kinds " kinds of bees are on the clipboard." : "The macro could not read the list of bees.")
	}
}
