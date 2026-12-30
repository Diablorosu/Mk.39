bitmaps := GamePictures.All()
class ItemIcons {
	static made := 0
	static Of(item) {
		static others := Map("sunflowerseed", "Sunflower", "bluberry", "Blueberry", "enzymes", "Enzyme", "gumdrops", "Gumdrop")
		if !this.made
			this.made := Map(), this.made.CaseSense := false
		if !this.made.Has(item) {
			file := GamePictures.folder "prizes\" others.Get(StrLower(item), item) ".png"
			this.made[item] := (FileExist(file) && (picture_ := Gdip_CreateBitmapFromFile(file)) > 0) ? Gdip_CreateHBITMAPFromBitmap(picture_) : 0
		}
		return this.made[item]
	}
}
dm_TrayMenu()
dm_TrayMenu() {
	try TraySetIcon("dm_image_assets\diablo.ico")
	A_IconTip := "Mk.39 Macro"
	menu := A_TrayMenu, menu.Delete()
	for row in [["Show the window", (*) => (Desk.main.window.Restore(), WinActivate(Desk.main.window))], [], ["Start", start], ["Pause", dm_Pause], ["Stop", stop], []
		, ["Planter times", timers], ["Copy the log", dm_copyDebugLog], [], ["Close", (*) => ExitApp()]]
		menu.Add(row*)
	menu.Default := "Show the window"
}
