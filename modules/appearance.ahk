dm_AddAppearancePage()
{
	global
	local names, i, item, c, y
	MainGui.SetFont("w700")
	MainGui.Add("GroupBox", "x5 y25 w245 h50", "Theme")
	MainGui.Add("GroupBox", "x5 y77 w245 h180", "Colours of Mk.39")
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
	MainGui["RemoveImage"].Enabled := (UiTheme.ImagePath != ""), dm_LockLook()
}
dm_LockLook()
{
	static locked := 0
	if Form.Locked
	{
		for part, names in Map("Theme", UiTheme.Presets, "Hex", UiTheme.Choices, "Reset", UiTheme.Choices, "Swatch", UiTheme.Choices)
			for name in names
				MainGui[part name].Enabled := 0
		for name in ["ResetLook", "ChooseImage", "RemoveImage", "ImageStrength", "PanelOpacity"]
			MainGui[name].Enabled := 0
	}
	else if locked
	{
		for name in UiTheme.Choices
			MainGui["Hex" name].Enabled := MainGui["Swatch" name].Enabled := 1
		MainGui["ResetLook"].Enabled := MainGui["ChooseImage"].Enabled := 1, locked := 0
		return dm_ShowAppearance()
	}
	locked := Form.Locked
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
	static custom := Buffer(64, 0xFF)
	name := ctrl.UiColor
	cc := Buffer(9*A_PtrSize, 0)
	NumPut("UInt", cc.Size, cc, 0), NumPut("Ptr", MainGui.Hwnd, cc, A_PtrSize)
	NumPut("UInt", UiTheme.BGR(UiTheme.Chosen[name]), cc, 3*A_PtrSize), NumPut("Ptr", custom.Ptr, cc, 4*A_PtrSize)
	NumPut("UInt", 0x103, cc, 5*A_PtrSize)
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
dm_SliderRefresh()
{
	for name in ["ImageStrength", "PanelOpacity"]
		if (IniRead("settings\dm_config.ini", "Appearance", "Ui" name, "") != MainGui[name].Value)
			IniWrite MainGui[name].Value, "settings\dm_config.ini", "Appearance", "Ui" name
	dm_LoadTheme(), MainGui.Recolor()
}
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
dm_AddAboutPage()
{
	MainGui.SetFont("w700")
	MainGui.Add("GroupBox", "x5 y25 w490 h100", "Mk.39 Macro, " dm_Mark(VersionID))
	MainGui.SetFont("s8 cDefault Norm", "Tahoma")
	MainGui.Add("Text", "x15 y48 w470 h70", "Plays Bee Swarm Simulator: gathers, collects, fights, plants, and does the quests.`n`nMade by D and Claude. What is new in each Mark is in CHANGES.md, and what comes from others is in NOTICES.md.")
	MainGui.Add("Button", "x5 y133 w150 h20", "What is new").OnEvent("Click", (*) => Run('notepad.exe "' A_WorkingDir '\CHANGES.md"'))
	MainGui.Add("Button", "x162 y133 w150 h20", "Notices").OnEvent("Click", (*) => Run('notepad.exe "' A_WorkingDir '\NOTICES.md"'))
}
