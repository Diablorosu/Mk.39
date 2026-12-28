/*
Diablo Macro - page names, Appearance page and About page
Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.
*/

; ---- page names: "nav" down the left side, "menu" along the top ----
dm_AddNav(label, page, look, &x, y, hidden := 0)
{
	big := (look = "nav")
	MainGui.SetFont(big ? "s12 cDefault w600" : "s8 cDefault Norm", "Tahoma")
	w := big ? 169 : 200
	c := MainGui.Add("Button", "x" x " y" y " w" w " h" (big ? 40 : 37) " -Wrap" (hidden ? " Hidden" : ""), label)
	c.UiLook := look, c.UiPage := page, c.UiSplit := 0, c.OnEvent("Click", (ctrl, *) => dm_ShowPage(ctrl.UiPage))
	x += w + 12
	return c
}
; give the boxes their room, then place the frame around them. Returns the height of the window
dm_FitWindow()
{
	u := MainGui.ui, height := MainGui.Arrange() + 14 + u.bottomBar
	MainGui["VersionText"].Move(, height - 24), dm_PlaceMenu()
	; the page names share the whole height of the side bar
	list := []
	for c in NavButtons
		if (c.UiLook = "nav")
			list.Push(c)
	area := height - u.bottomBar - u.top
	for i, c in list
		c.Move(0, y := u.top + Round(area*(i - 1)/list.Length), , u.top + Round(area*i/list.Length) - y)
	MainGui.SetMarks(1) ; the highlight goes where the names are now
	return height
}
; the names along the top share the whole width
dm_PlaceMenu(width := 1062)
{
	list := []
	for c in NavButtons
		if (c.UiLook = "menu" && (c.Visible || c.UiPage != "Advanced"))
			list.Push(c)
	for i, c in list
		c.UiSplit := (i > 1), c.Move(x := Round(width*(i - 1)/list.Length), , Round(width*i/list.Length) - x)
}
dm_ShowPage(page)
{
	if (page = MainGui.ui.page)
		return
	MainGui.Veil()
	for c in NavButtons
		if (c.UiSelected := (c.UiPage = (page = "Priority" ? "Quests" : page)))
			c.Visible := 1
	(page = "Advanced") ? dm_PlaceMenu() : 0
	MainGui.SetMarks() ; the highlight moves to the new name while the page fades in
	if !DllCall("IsWindowVisible", "Ptr", MainGui.Hwnd) ; at the start. WM_SETREDRAW would make Windows think that the window is shown already
		return (TabCtrl.Choose(page), MainGui.ui.page := page, 0)
	SendMessage(0xB, 0, 0, MainGui) ; WM_SETREDRAW: swap the whole page in one go
	TabCtrl.Choose(page), MainGui.ui.page := page
	SendMessage(0xB, 1, 0, MainGui)
	MainGui.Refresh(1)
}

; ---- Appearance page ----
dm_AddAppearancePage()
{
	global
	local names, i, item, c, y
	TabCtrl.UseTab("Appearance")
	MainGui.SetFont("w700")
	MainGui.Add("GroupBox", "x5 y25 w245 h50", "Theme")
	MainGui.Add("GroupBox", "x5 y77 w245 h180", "Colours")
	MainGui.Add("GroupBox", "x255 y25 w240 h232", "Background image")
	MainGui.SetFont("s8 cDefault Norm", "Tahoma")

	for i, item in [["Mk39", "Mk.39"], ["Steam", "Steam"], ["Charcoal", "Charcoal"], ["Paper", "Paper"]]
	{
		c := MainGui.Add("Button", "x" (15 + (i-1)*57) " y48 w57 h18 vTheme" item[1], item[2])
		c.UiLook := "segment", c.OnEvent("Click", dm_ThemeButton)
	}

	names := [["Accent", "Highlights"], ["Page", "Background"], ["Sidebar", "Sidebar"], ["Panel", "Cards"], ["Text", "Text"], ["Play", "Start button"], ["Buttons", "Other buttons"]]
	for i, item in names
	{
		y := 97 + (i-1)*20
		MainGui.Add("Text", "x15 y" y " w88", item[2])
		c := MainGui.Add("Button", "x106 y" y-3 " w34 h17 vSwatch" item[1])
		c.UiLook := "swatch", c.UiColor := item[1], c.OnEvent("Click", dm_PickColor)
		MainGui.Add("Edit", "x146 y" y-3 " w52 h18 Limit7 vHex" item[1]).OnEvent("LoseFocus", dm_TypeColor)
		MainGui.Add("Button", "x203 y" y-3 " w40 h17 vReset" item[1], "Reset").OnEvent("Click", dm_ResetColor)
	}
	MainGui.Add("Button", "x15 y236 w228 h17 vResetLook", "Reset all colours").OnEvent("Click", dm_ResetColor)

	MainGui.Add("Button", "x265 y48 w108 h18 vChooseImage", "Choose image").OnEvent("Click", dm_ChooseImage)
	MainGui.Add("Button", "x377 y48 w108 h18 vRemoveImage", "Remove").OnEvent("Click", dm_RemoveImage)
	MainGui.Add("Text", "x265 y76 w220 h32 vImageName")
	MainGui.Add("Text", "x265 y112 w170", "Image strength")
	MainGui.Add("Text", "x445 y112 w40 +Right vImageStrengthText")
	MainGui.Add("Slider", "x262 y126 w226 h18 Range10-100 NoTicks vImageStrength", UiImageStrength).OnEvent("Change", dm_ImageSliders)
	MainGui.Add("Text", "x265 y156 w170", "Card opacity")
	MainGui.Add("Text", "x445 y156 w40 +Right vPanelOpacityText")
	MainGui.Add("Slider", "x262 y170 w226 h18 Range50-100 NoTicks vPanelOpacity", UiPanelOpacity).OnEvent("Change", dm_ImageSliders)
	MainGui.Add("Text", "x265 y200 w220 h30 cMuted", "PNG, JPG, BMP or GIF. The picture fills the window and is cropped to fit.")
	dm_ShowAppearance()
}

; bring the page in line with the current look
dm_ShowAppearance()
{
	for name in UiTheme.Presets
		MainGui["Theme" name].Enabled := (UiTheme.Mode != name)
	for name in UiTheme.Choices
	{
		MainGui["Hex" name].Value := "#" UiTheme.Chosen[name]
		MainGui["Reset" name].Enabled := (IniRead("settings\dm_config.ini", "Appearance", dm_LookKey(name), "") != "")
	}
	if (UiTheme.ImagePath = "")
		text := "No image chosen."
	else
	{
		SplitPath UiTheme.ImagePath, &file
		text := UiTheme.pImage ? file : file " can't be opened. It may have been moved or deleted."
	}
	MainGui["ImageName"].Text := text
	for name in ["ImageStrength", "PanelOpacity"]
		MainGui[name].Enabled := !!UiTheme.pImage, MainGui[name "Text"].Text := UiTheme.%name% "%"
	MainGui["RemoveImage"].Enabled := (UiTheme.ImagePath != "")
}
dm_ApplyTheme()
{
	dm_LoadTheme()
	MainGui.Recolor()
	dm_ShowAppearance()
}
dm_SetColor(name, value) => IniWrite(value, "settings\dm_config.ini", "Appearance", dm_LookKey(name))

dm_ThemeButton(ctrl, *)
{
	global GuiTheme := SubStr(ctrl.Name, 6)
	IniWrite GuiTheme, "settings\dm_config.ini", "Settings", "GuiTheme"
	dm_ApplyTheme()
}
dm_PickColor(ctrl, *)
{
	static custom := Buffer(64, 0xFF) ; the 16 "custom colours" boxes, remembered while the macro is open
	name := ctrl.UiColor
	cc := Buffer(9*A_PtrSize, 0) ; CHOOSECOLOR
	NumPut("UInt", cc.Size, cc, 0), NumPut("Ptr", MainGui.Hwnd, cc, A_PtrSize)
	NumPut("UInt", UiTheme.BGR(UiTheme.Chosen[name]), cc, 3*A_PtrSize), NumPut("Ptr", custom.Ptr, cc, 4*A_PtrSize)
	NumPut("UInt", 0x103, cc, 5*A_PtrSize) ; start from the current colour, full dialog, any colour
	if !DllCall("comdlg32\ChooseColorW", "Ptr", cc)
		return
	v := NumGet(cc, 3*A_PtrSize, "UInt")
	dm_SetColor(name, Format("#{:02X}{:02X}{:02X}", v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF))
	dm_ApplyTheme()
}
dm_TypeColor(ctrl, *)
{
	name := SubStr(ctrl.Name, 4)
	if (RegExMatch(ctrl.Value, "i)^\s*#?([0-9a-f]{6})\s*$", &m) && StrUpper(m[1]) != UiTheme.Chosen[name])
		dm_SetColor(name, "#" StrUpper(m[1])), dm_ApplyTheme()
	else
		ctrl.Value := "#" UiTheme.Chosen[name]
}
dm_ResetColor(ctrl, *)
{
	for name in (ctrl.Name = "ResetLook") ? UiTheme.Choices : [SubStr(ctrl.Name, 6)]
		dm_SetColor(name, "")
	dm_ApplyTheme()
}
dm_ChooseImage(*)
{
	MainGui.Opt("+OwnDialogs")
	if (path := FileSelect(1, UiTheme.pImage ? UiTheme.ImagePath : "", "Choose a background image", "Images (*.png; *.jpg; *.jpeg; *.bmp; *.gif; *.tif; *.tiff)"))
		dm_UseImage(path)
}
dm_UseImage(path)
{
	previous := UiTheme.ImagePath
	if !UiTheme.SetImage(path)
	{
		UiTheme.SetImage(previous)
		MsgBox "That file can't be opened as an image.", "Background image", 0x30 " Owner" MainGui.Hwnd
		return 0
	}
	file := FileOpen(dm_LookImage(), "w", "UTF-8"), file.Write(path), file.Close()
	dm_ApplyTheme()
	return 1
}
dm_RemoveImage(*)
{
	try FileDelete dm_LookImage()
	dm_ApplyTheme()
}
dm_ImageSliders(ctrl, *)
{
	UiTheme.%ctrl.Name% := ctrl.Value
	MainGui[ctrl.Name "Text"].Text := ctrl.Value "%"
	UiTick.Set(dm_SliderRefresh, -60)
}
dm_SliderRefresh() ; when the slider stands still: written once, not at each step
{
	for name in ["ImageStrength", "PanelOpacity"]
		if (IniRead("settings\dm_config.ini", "Appearance", "Ui" name, "") != MainGui[name].Value)
			IniWrite MainGui[name].Value, "settings\dm_config.ini", "Appearance", "Ui" name
	dm_LoadTheme(), MainGui.Recolor() ; how well text can be read depends on the picture behind it
}

; ---- windows that draw themselves ----
; Discord Settings, Priority List and Auto-Jelly run as separate scripts with fixed colours, and contain pictures of white
; text. They get the current palette if it is dark, otherwise the Steam one with the current accent
dm_ThemeScript(script)
{
	c := (UiTheme.Luma(UiTheme.Colors["Panel"]) < 0.4 && UiTheme.IsDark()) ? UiTheme.Colors : UiTheme.Suit ? Map("Page","1E2126", "Panel","2B2F36", "Text","F2F5F8", "Accent","CDA04F") : UiTheme.Presets["Steam"]
	line := UiTheme.Mix(c["Panel"], c["Text"], 0.13), off := UiTheme.Mix(c["Panel"], c["Text"], 0.38), accent := UiTheme.Suit ? c["Accent"] : UiTheme.Colors["Accent"]
	script := StrReplace(script, "FillEllipse(G, pBrush := Gdip_BrushCreateSolid(0xffffffff)", "FillEllipse(G, pBrush := Gdip_BrushCreateSolid(0xfffffffe)") ; knobs stay white
	for from, to in Map("131416", c["Page"], "222932", c["Panel"], "262832", c["Panel"], "323942", line, "0xffffffff", "0xff" c["Text"]
		, "5865f2", accent, "4bb543", accent, "FEC6DF", accent, "ff3333", off, "808080", off)
		script := StrReplace(script, from, to)
	; the list items were shades of red
	for shade in ["F24646", "F34F4F", "F45858", "F56161", "F66A6A", "F77373", "F87C7C", "F98585", "FA8E8E", "FB9797", "F9B5B5"]
		script := StrReplace(script, shade, accent)
	if (UiTheme.PlainScale != 1) ; the sizes in the lines that write text
	{
		out := ""
		Loop Parse script, "`n"
		{
			line := A_LoopField
			if (InStr(line, "Gdip_TextToGraphics") && RegExMatch(line, '["\s]s(\d+)[\s"]', &m))
				line := SubStr(line, 1, m.Pos[1]-1) Round(m[1]*UiTheme.PlainScale) SubStr(line, m.Pos[1]+m.Len[1])
			out .= (A_Index > 1 ? "`n" : "") line
		}
		script := out
	}
	return StrReplace(StrReplace(script, "Comic Sans MS", UiTheme.PlainFont), '"Arial"', '"' UiTheme.PlainFont '"')
}

dm_Pick(ctrl, value) ; the choice of a drop-down. Settings from another Mark can name one that isn't there: then its first
{
	try ctrl.Text := value
	catch
		try ctrl.Choose(1)
}
; the name of a version: 1.18.0 is Mark XVIII.O, 1.18.1 is Mark XVIII.I. The 1 in front is left out, O stands for 0
dm_Mark(version)
{
	part := StrSplit(version, "."), mark := (part[1] = 1) ? "" : Roman(part[1]) "."
	return "Mark " mark Roman(part[2]) "." Roman(part[3])

	Roman(n)
	{
		text := ""
		for i, value in [100, 90, 50, 40, 10, 9, 5, 4, 1]
			while (n >= value)
				text .= ["C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"][i], n -= value
		return (text = "") ? "O" : text
	}
}

; ---- About page ----
dm_AddAboutPage()
{
	global
	TabCtrl.UseTab("About")
	MainGui.SetFont("w700")
	MainGui.Add("GroupBox", "x5 y25 w490 h122", "Mk.39 Macro, " dm_Mark(VersionID))
	MainGui.SetFont("s8 cDefault Norm", "Tahoma")
	MainGui.Add("Text", "x15 y48 w470 h95", "Built from Natro Macro v1.1.2 by the Natro Team. Its game routines, routes, patterns and images are reused here, and most of the credit is theirs.`n`nNew in Mk.39 Macro: this window, a faster screen search, lighter walking and background checks, the Appearance page, game detection checks and calmer reconnecting.`n`nFree software under the GNU General Public License v3. It comes with no warranty.")
	MainGui.Add("Button", "x5 y155 w150 h20", "Natro Macro on GitHub").OnEvent("Click", GitHubRepoLink)
	MainGui.Add("Button", "x162 y155 w150 h20", "Read the licence").OnEvent("Click", (*) => Run('notepad.exe "' A_WorkingDir '\LICENSE.md"'))
}
