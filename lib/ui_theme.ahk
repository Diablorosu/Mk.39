/*
Diablo Macro - window theme
Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.

UiGui is a Gui that lays out the original compact coordinates with more room, and paints its own background, cards,
buttons and check boxes from one palette. Colours and the background image can be changed while it is open.
Requires Gdip_All.ahk and a running Gdip_Startup().
*/

#Include "%A_LineFile%\..\ui_dropdown.ahk"
#Include "%A_LineFile%\..\ui_order.ahk"

class UiTheme
{
	; Mk39: the Mark 39 suit. White armour plates (cards, title bar) over dark hexagons (the rest), with gold for what is chosen
	static Presets := Map(
		"Mk39",     Map("Page","2B2F36", "Sidebar","1E2126", "Panel","E6EAEE", "Text","1A1D22", "Accent","A87A32", "Play","CDA04F", "Buttons","30353D"),
		"Steam",    Map("Page","1B2838", "Sidebar","171A21", "Panel","16202D", "Text","C7D5E0", "Accent","1A9FFF", "Play","5F9C1C", "Glow","2A475E", "Key","67C1F5"),
		"Charcoal", Map("Page","262624", "Sidebar","1F1E1D", "Panel","30302E", "Text","FAF9F5", "Accent","D97757"),
		"Paper",    Map("Page","FAF9F5", "Sidebar","F0EEE6", "Panel","FFFFFF", "Text","1F1E1D", "Accent","C6613F"))
	static Choices := ["Accent", "Page", "Sidebar", "Panel", "Text", "Play", "Buttons"] ; what can be changed on the Appearance page
	static Mode := "Mk39", Flat := 1, Suit := 1 ; Flat: buttons filled with their colour. Suit: corners cut off, hexagons
	static Radius := 3 ; corners are never rounder than this
	static Colors := Map()
	static ImagePath := "", ImageStrength := 100, PanelOpacity := 90
	static pImage := 0, ImageTone := "000000"
	; the macro brings its own two types (dm_image_assets\fonts): one with cut corners like the armour for titles, and a narrow one for small text.
	; They have no hinting, so Windows draws them with smooth edges. The scale makes each fill the same room
	static OwnFonts := UiGui_LoadFonts()
	static PlainFont := UiGui_HasFont("Bahnschrift SemiCondensed") ? "Bahnschrift SemiCondensed" : "Segoe UI" ; for the scripts of their own, which only know the fonts of Windows
	static PlainScale := (this.PlainFont = "Segoe UI") ? 1 : 1.13
	static Font := UiGui_HasFont("Mk39 Text") ? "Mk39 Text" : this.PlainFont
	static FontScale := (this.Font = "Mk39 Text") ? 1.31 : this.PlainScale
	static TitleFont := UiGui_HasFont("Mk39 Title") ? "Mk39 Title" : this.Font
	static TitleScale := (this.TitleFont = "Mk39 Title") ? 1 : this.FontScale
	static Serial := 0 ; another number each time the look has changed
	static Chosen := Map() ; the colours as they were picked: text is drawn lighter or darker where it would be hard to read

	; base: one of the presets. custom: Map of colour name to "#RRGGBB" ("" keeps the preset)
	static Load(base, custom := Map(), imagePath := "", imageStrength := 100, panelOpacity := 90)
	{
		this.Serial++, this.Mode := this.Presets.Has(base) ? base : "Mk39", this.Suit := (this.Mode = "Mk39"), this.Flat := this.Suit || this.Mode = "Steam"
		this.Colors := this.Presets[this.Mode].Clone()
		for name, value in custom
			if RegExMatch(value, "i)^#?([0-9a-f]{6})$", &m)
				this.Colors[name] := StrUpper(m[1])
		c := this.Colors, this.Radius := this.Suit ? 6 : (this.Mode = "Steam") ? 3 : 12, this.Chosen := c.Clone()
		this.ImageStrength := imageStrength, this.PanelOpacity := panelOpacity, loaded := this.SetImage(imagePath, 1)
		; what a card really looks like: the picture behind it shines through
		under := this.pImage ? this.Mix(this.Mix(c["Page"], this.ImageTone, imageStrength/100), c["Panel"], panelOpacity/100) : c["Panel"]
		c["Text"] := this.Readable(c["Text"], under, 5)
		c["Line"]     := this.Mix(c["Panel"], c["Text"], 0.13)
		c["Border"]   := this.Mix(c["Panel"], c["Text"], 0.26)
		c["Hover"]    := this.Mix(c["Panel"], c["Text"], 0.06)
		c["Press"]    := this.Mix(c["Panel"], c["Text"], 0.12)
		c["Muted"]    := this.Readable(this.Mix(under, c["Text"], 0.66), under, 4)
		c["Off"]      := this.Readable(this.Mix(under, c["Text"], 0.45), under, 2.9) ; locked while the macro runs, but still to be read
		c["NavOn"]    := this.Mix(c["Sidebar"], c["Text"], 0.09)
		c["NavHover"] := this.Mix(c["Sidebar"], c["Text"], 0.05)
		c["AccentHover"] := this.Mix(c["Accent"], "000000", 0.12)
		; Play: the Start button. Glow: light at the top of the window. Key: text of ordinary buttons, which are a thin layer of it
		for name in ["Play", "Glow", "Key"]
			if !c.Has(name)
				c[name] := c[(name = "Play") ? "Accent" : (name = "Glow") ? "Page" : "Text"]
		steam := this.Flat
		c["Arrow"]    := c["Accent"] ; all small arrows follow the highlight colour
		c["ArrowHot"] := this.Mix(c["Accent"], c["Text"], 0.5)
		c["PlayHover"] := this.Mix(c["Play"], (steam && this.Luma(c["Play"]) < 0.7) ? "FFFFFF" : "000000", 0.14)
		c["OnPlay"]    := (this.Luma(c["Play"]) > 0.68) ? "1F1E1D" : "FFFFFF"
		c["Button"]      := steam ? this.Mix(c["Panel"], c["Key"], 0.18) : c["Panel"]
		c["ButtonHover"] := steam ? this.Mix(c["Panel"], c["Key"], 0.42) : c["Hover"]
		c["Field"]       := steam ? this.Mix(c["Panel"], c["Key"], 0.14) : c["Panel"]
		c["FieldHot"]    := this.Mix(c["Field"], c["Key"], 0.14)
		c["Menu"]        := steam ? this.Mix(c["Panel"], c["Key"], 0.16) : c["Panel"]
		c["MenuHot"]     := steam ? this.Mix(c["Panel"], c["Key"], 0.42) : c["Press"]
		c["MenuHotText"] := steam ? "FFFFFF" : c["Text"]
		c["Header"]      := steam ? this.Mix(c["Panel"], c["Key"], 0.10) : c["Panel"]
		c["KeyHot"]      := steam ? "FFFFFF" : c["Key"]
		if (this.Mode = "Steam" && c["Page"] != this.Presets["Steam"]["Page"]) ; the light at the top belongs to the background
			c["Glow"] := this.Mix(c["Page"], "FFFFFF", 0.1)
		if !c.Has("Buttons")
			c["Buttons"] := c["Button"]
		else ; a colour of the player's own: buttons have it, and the boxes to type in, lists and title strips a touch of it
		{
			own := c["Buttons"], light := this.Luma(own)
			c["Key"]         := (Abs(light - this.Luma(c["Text"])) > 0.35) ? c["Text"] : (light > 0.55) ? "1F1E1D" : "FFFFFF"
			c["KeyHot"]      := c["MenuHotText"] := c["Key"]
			c["Button"]      := own
			c["ButtonHover"] := this.Mix(own, (light > 0.55) ? "000000" : "FFFFFF", 0.16)
			c["Field"]       := this.Mix(c["Panel"], own, 0.3)
			c["FieldHot"]    := this.Mix(c["Field"], c["Text"], 0.12)
			c["Menu"]        := this.Mix(c["Panel"], own, 0.35)
			c["MenuHot"]     := own
			c["Header"]      := this.Mix(c["Panel"], own, 0.25)
		}
		c["HeadText"] := c["Text"], c["NavOff"] := c["Off"]
		if this.Suit
		{
			c["Header"] := c["Sidebar"], c["HeadText"] := this.Readable("F4F7FA", c["Sidebar"], 7), c["NavOff"] := this.Mix(c["Sidebar"], c["HeadText"], 0.55)
			c["Field"] := this.Mix(c["Panel"], (this.Luma(c["Panel"]) > 0.5) ? "FFFFFF" : "000000", 0.65), c["FieldHot"] := this.Mix(c["Field"], c["Accent"], 0.15)
			c["Menu"] := c["Field"], c["OnPlay"] := this.Readable("1A1D22", c["Play"], 4.5)
		}
		c["OnAccent"] := (this.Luma(c["Accent"]) > 0.68) ? "1F1E1D" : "FFFFFF"
		c["Title"] := this.Suit ? c["HeadText"] : this.Readable(c["Text"], c["Sidebar"], 5) ; the page names
		dark := (this.Light(under) < 0.18)
		for name, pair in Map("Red", ["F08A7E", "B53333"], "Green", ["8FBF7A", "467A34"], "Orange", ["E5A84B", "A56A12"], "Link", [c["Accent"], c["Accent"]])
			c[name] := this.Readable(pair[dark ? 1 : 2], under, 4)
		for name in this.Choices
			if !this.Chosen.Has(name)
				this.Chosen[name] := c[name]
		return loaded
	}
	; the colour, or one lighter or darker until it stands out enough. By the measure of the web's rules for readable text: 4.5 is good, 3 enough for large text
	static Readable(hex, back, want)
	{
		light := this.Light(back), to := (light < 0.18) ? "FFFFFF" : "000000", out := hex
		Loop 18
		{
			a := this.Light(out)
			if ((Max(a, light) + 0.05)/(Min(a, light) + 0.05) >= want)
				break
			out := this.Mix(hex, to, A_Index*0.05)
		}
		return out
	}
	static Light(hex)
	{
		sum := 0
		for i, part in [0.2126, 0.7152, 0.0722]
			v := Integer("0x" SubStr(hex, 2*i-1, 2))/255, sum += part*((v <= 0.03928) ? v/12.92 : ((v + 0.055)/1.055)**2.4)
		return sum
	}
	; returns 0 if there is a path but it can't be loaded as an image
	static SetImage(path, same := 0)
	{
		if (same && this.pImage && path = this.ImagePath) ; only the colours have changed
			return 1
		if this.pImage
			Gdip_DisposeImage(this.pImage), this.pImage := 0
		this.ImagePath := path
		if (path = "")
			return 1
		if !FileExist(path)
			return 0
		p := Gdip_CreateBitmapFromFile(path)
		if (!p || (p <= 0) || Gdip_GetImageWidth(p) < 1)
			return 0
		; copy it at no more than screen size, so the file isn't locked and painting stays quick
		w := Gdip_GetImageWidth(p), h := Gdip_GetImageHeight(p), k := Min(1, 1920/w, 1920/h)
		nw := Max(1, Round(w*k)), nh := Max(1, Round(h*k))
		this.pImage := Gdip_CreateBitmap(nw, nh), G := Gdip_GraphicsFromImage(this.pImage)
		Gdip_SetInterpolationMode(G, 7), Gdip_DrawImage(G, p, 0, 0, nw, nh, 0, 0, w, h)
		Gdip_DeleteGraphics(G), Gdip_DisposeImage(p)
		; its average colour
		tiny := Gdip_CreateBitmap(8, 8), G := Gdip_GraphicsFromImage(tiny), Gdip_SetInterpolationMode(G, 7), Gdip_DrawImage(G, this.pImage, 0, 0, 8, 8, 0, 0, nw, nh)
		red := green := blue := 0
		Loop 64
			v := Gdip_GetPixel(tiny, Mod(A_Index - 1, 8), (A_Index - 1)//8), red += (v >> 16) & 0xFF, green += (v >> 8) & 0xFF, blue += v & 0xFF
		this.ImageTone := Format("{:02X}{:02X}{:02X}", red//64, green//64, blue//64), Gdip_DeleteGraphics(G), Gdip_DisposeImage(tiny)
		return 1
	}
	static IsDark() => this.Luma(this.Colors[this.Suit ? "Panel" : "Page"]) < 0.4
	static Luma(hex) => (0.299*("0x" SubStr(hex,1,2)) + 0.587*("0x" SubStr(hex,3,2)) + 0.114*("0x" SubStr(hex,5,2)))/255
	static Mix(a, b, t)
	{
		out := ""
		Loop 3
			va := Integer("0x" SubStr(a, 2*A_Index-1, 2)), vb := Integer("0x" SubStr(b, 2*A_Index-1, 2)), out .= Format("{:02X}", Round(va + (vb-va)*t))
		return out
	}
	; between two named colours
	static Blend(a, b, t) => (t <= 0) ? a : (t >= 1) ? b : this.Mix(this.Colors.Has(a) ? this.Colors[a] : a, this.Colors.Has(b) ? this.Colors[b] : b, t)
	static ARGB(name, alpha := 255) => (alpha << 24) | Integer("0x" (this.Colors.Has(name) ? this.Colors[name] : name))
	static BGR(name) => (v := Integer("0x" (this.Colors.Has(name) ? this.Colors[name] : name)), ((v & 0xFF) << 16) | (v & 0xFF00) | (v >> 16))
}

; read the saved look. Returns 0 if a background image is set but can't be used
dm_LoadTheme()
{
	static ini := "settings\dm_config.ini"
	; the suit became the look of the macro with Mark XXV. Once: another one that is chosen later stays, and the earlier colours are kept for it
	if (IniRead(ini, "Appearance", "UiSuitShown", 0) = 0)
	{
		IniWrite 1, ini, "Appearance", "UiSuitShown"
		IniWrite "Mk39", ini, "Settings", "GuiTheme"
		global GuiTheme := "Mk39", UiSuitShown := 1
	}
	mode := IniRead(ini, "Settings", "GuiTheme", "Mk39"), custom := Map()
	for name in UiTheme.Choices
		custom[name] := IniRead(ini, "Appearance", dm_LookKey(name, mode), "")
	try image := Trim(FileRead(dm_LookImage(mode), "UTF-8"), " `t`r`n")
	catch
		image := ""
	return UiTheme.Load(mode, custom, image
		, IniRead(ini, "Appearance", "UiImageStrength", 100), IniRead(ini, "Appearance", "UiPanelOpacity", 90))
}

; the suit has its own colours and picture, so the other looks keep theirs
dm_LookKey(name, mode := UiTheme.Mode) => ((mode = "Mk39") ? "Suit" : "Ui") name
dm_LookImage(mode := UiTheme.Mode) => (mode = "Mk39") ? "settings\background_image_suit.txt" : "settings\background_image.txt"

; SetTimer for the window. The timers of AutoHotkey stand still while the macro is paused, and then lists didn't scroll and menus didn't
; open. These are timers of Windows, so they go on. Set(fn, ms) repeats, Set(fn, -ms) runs once, Set(fn, 0) stops
class UiTick
{
	static Ids := Map(), Fns := Map(), Proc := 0
	static Set(fn, ms)
	{
		if !this.Proc
			this.Proc := CallbackCreate(UiTick_Run, , 4)
		id := this.Ids.Has(fn) ? this.Ids[fn] : 0
		if !ms
			return id ? this.Stop(id) : 0
		id := DllCall("SetTimer", "Ptr", 0, "UPtr", id, "UInt", Max(10, Abs(ms)), "Ptr", this.Proc, "UPtr")
		this.Ids[fn] := id, this.Fns[id] := {fn: fn, once: ms < 0, busy: 0}
	}
	static Stop(id) => (DllCall("KillTimer", "Ptr", 0, "UPtr", id), this.Ids.Delete(this.Fns[id].fn), this.Fns.Delete(id))
}
UiTick_Run(hwnd, msg, id, time)
{
	if (!UiTick.Fns.Has(id) || (t := UiTick.Fns[id]).busy)
		return
	if t.once
		UiTick.Stop(id)
	t.busy := 1
	try
		t.fn.Call()
	finally
		t.busy := 0
}

class UiGui extends Gui
{
	static S := 1.7 ; room given to the original coordinates
	static Windows := Map()
	static Hooked := 0

	static Cap := 38 ; height of the title bar, which is drawn like the rest of the window

	__New(opts := "", title := "", scale?)
	{
		super.__New("-DPIScale -Caption +0x20000 " RegExReplace(opts, "i)[+-]border\b"), title)
		this.ui := {hwnd: this.Hwnd, S: IsSet(scale) ? scale : UiGui.S, OX: 0, OY: 0, Y0: 0, raw: 0, cards: [], items: [], ink: "Text", bold: 0
			, p: {x:10, y:6, w:0, h:0}, sec: {x:10, y:6}, dc: 0, maxY: 0, right: 0, bottom: 0, hbm: 0, key: "", bg: {key: "", p: 0}, frame: {key: "", hbm: 0, dc: 0}, top: 0, side: 0, play: 0, bottomBar: 0, page: "", tab: "", sub: 0, placed: Map(), arranged: 0, busy: 0, again: 0, quiet: 0, veil: 0, soon: 0}
		UiGui.Windows[this.Hwnd] := this
		if !UiGui.Hooked
		{
			UiGui.Hooked := 1
			OnMessage(0x14, UiGui_Erase, 255)    ; WM_ERASEBKGND
			OnMessage(0x2B, UiGui_DrawItem, 255) ; WM_DRAWITEM
			OnMessage(0x138, UiGui_CtlColor, 255) ; WM_CTLCOLORSTATIC
			OnMessage(0x201, UiGui_Grab, 255) ; WM_LBUTTONDOWN
		}
		this.BackColor := UiTheme.Colors["Page"]
		this.TitleBar()
		super.SetFont("s" UiGui_Size(9) " q4 c" UiTheme.Colors["Text"], UiTheme.Font)
		this.ui.raw := 1, this.ui.capButtons := [], this.ui.marks := Map(), this.ui.part := "" ; part: a name for the boxes that follow, when one tab has several pages
		for look in InStr(opts, "-MinimizeBox") ? ["close"] : ["minimise", "close"]
		{
			c := this.Add("Button", "x0 y0 w46 h" UiGui.Cap - 1 " -TabStop"), c.UiLook := look
			c.OnEvent("Click", (look = "close") ? (ctrl, *) => PostMessage(0x112, 0xF060, 0, , ctrl.Gui) : (ctrl, *) => ctrl.Gui.Minimize()) ; WM_SYSCOMMAND, SC_CLOSE
			this.ui.capButtons.Push(c)
		}
		this.ui.raw := 0, this.ui.OY := UiGui.Cap, this.ui.right := this.ui.bottom := this.ui.maxY := 0
		this.ui.p := {x: 10, y: 6, w: 0, h: 0}
	}

	; the shadow around the window and, on Windows 11, its round corners and edge
	TitleBar()
	{
		try
		{
			DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", this.Hwnd, "UInt", 2, "Int*", 2, "UInt", 4)
			edges := Buffer(16, 0), NumPut("Int", 1, edges, 12), DllCall("dwmapi\DwmExtendFrameIntoClientArea", "Ptr", this.Hwnd, "Ptr", edges)
			DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", this.Hwnd, "UInt", 33, "Int*", 2, "UInt", 4)
			DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", this.Hwnd, "UInt", 34, "UInt*", UiTheme.BGR("Border"), "UInt", 4)
		}
	}

	; one type family, sizes stepped up, colours taken from the palette
	SetFont(opts := "", name := "")
	{
		out := "", u := this.ui
		for tok in StrSplit(opts, " ")
		{
			if RegExMatch(tok, "i)^s(\d+)$", &m)
				out .= " s" UiGui_Size(m[1])
			else if RegExMatch(tok, "i)^c(\w+)$", &m)
				u.ink := UiGui_Ink(m[1]), out .= " c" UiGui_Hex(u.ink)
			else
			{
				if (tok ~= "i)^(bold|w[6-9]\d\d|w1000)$")
					out .= " w600"
				else if (tok != "underline" && !(tok ~= "i)^q\d$"))
					out .= " " tok
			}
		}
		super.SetFont(LTrim(out " q4"), (name = "Tahoma" || name = "") ? UiTheme.Font : name)
	}

	Add(type, opts := "", value?)
	{
		u := this.ui, p := u.p, sec := u.sec, S1 := u.S
		ink := ""
		if RegExMatch(opts, "(?:^|\s)c(Muted|Accent|Off|Title|HeadText)(?=\s|$)", &m) ; colours named after the palette
			ink := m[1], opts := StrReplace(opts, m[0])
		if u.raw
			return this.Track(super.Add(type, opts, value?), type, opts, value?, ink)

		x := y := w := h := "", rest := "", plus := 0
		for tok in StrSplit(opts, [" ", "`t"])
		{
			if RegExMatch(tok, "i)^x([psm]?)([+-]?[\d.]*)$", &m) && (m[1] m[2] != "")
			{
				if (m[1] = "" && SubStr(m[2], 1, 1) = "+")
					x := p.x + p.w + m[2], plus := 1
				else
					x := ((m[1] = "p") ? p.x : (m[1] = "s") ? sec.x : (m[1] = "m") ? 10 : 0) + (m[2] = "" ? 0 : m[2])
			}
			else if RegExMatch(tok, "i)^y([psm]?)([+-]?[\d.]*)$", &m) && (m[1] m[2] != "")
			{
				if (m[1] = "" && SubStr(m[2], 1, 1) = "+")
					y := p.y + p.h + m[2]
				else
					y := ((m[1] = "p") ? p.y : (m[1] = "s") ? sec.y : (m[1] = "m") ? 6 : 0) + (m[2] = "" ? 0 : m[2])
			}
			else if RegExMatch(tok, "i)^w(p?)([+-]?[\d.]*)$", &m) && (m[1] m[2] != "")
				w := (m[1] ? p.w : 0) + (m[2] = "" ? 0 : m[2])
			else if RegExMatch(tok, "i)^h(p?)([+-]?[\d.]*)$", &m) && (m[1] m[2] != "")
				h := (m[1] ? p.h : 0) + (m[2] = "" ? 0 : m[2])
			else
				rest .= " " tok
		}
		t := StrLower(type)

		; an UpDown without a position attaches itself to the control before it
		if (t = "updown" && x = "" && y = "")
			return this.Track(super.Add(type, rest, value?), type, rest, value?)

		if (x = "" && y = "")
			x := p.x, y := p.y + p.h + 5
		else if (y = "")
			y := plus ? p.y : u.maxY + 5
		else if (x = "")
			x := 10

		px := u.OX + x*S1, py := u.OY + (y - u.Y0)*S1, pw := (w = "") ? "" : w*S1, ph := (h = "") ? "" : h*S1
		line := (t = "text") && InStr(rest, "0x7")
		if line
		{
			rest := StrReplace(rest, "0x7")
			if (w <= 2 || h <= 2)
				(w <= 2) ? pw := 1 : ph := 1, rest .= " Background" UiTheme.Colors["Line"], kind := "line"
			else
				rest .= " 0xD", kind := "box"
		}
		else switch t
		{
			case "groupbox":
				type := "Text", rest .= " 0xD", kind := "card"
			case "text":
				if !(rest ~= "i)background")
					rest .= " BackgroundTrans"
				; keep one-line labels level with the taller controls beside them
				(ph != "" && ph < 20) ? ph := 20 : 0
				kind := "text"
			case "edit":
				if (ph != "")
					py += (ph - 26)/2, ph := 26
				kind := "edit", rest .= " Background" UiTheme.Colors["Field"]
			case "dropdownlist", "ddl":
				ph := "", py += 3, kind := "ddl", rest .= " Background" UiTheme.Colors["Field"]
			case "updown":
				(pw = "" || pw < 18) ? pw := 18 : 0, kind := "updown"
				(ph != "") ? (py += (ph - 22)/2, ph := 22) : 0
			case "picture", "pic":
				if (pw != "" && ph != "")
					k := 1.25, px += (pw - w*k)/2, py += (ph - h*k)/2, pw := w*k, ph := h*k
				kind := "picture"
			case "button":
				(w != "" && w <= 12) ? (px += (pw - 22)/2, pw := 22) : 0
				(ph != "" && ph > (k := (h <= 24) ? 32 : 50)) ? (py += (ph - k)/2, ph := k) : 0
				kind := "button"
			default:
				kind := t
		}
		pos := "x" Round(px) " y" Round(py) (pw = "" ? "" : " w" Max(1, Round(pw))) (ph = "" ? "" : " h" Max(1, Round(ph)))
		c := super.Add(type, pos rest, value?)
		if (t = "checkbox" && pw = "")
			c.GetPos(, , &cw), c.Move(, , cw + 14)

		; remember the original-size rectangle for the relative positions that follow
		c.GetPos(, , &aw, &ah)
		p.x := x, p.y := y, p.w := (w = "") ? aw/S1 : w, p.h := (h = "" || kind = "ddl") ? ((kind = "text") ? ah/S1 : Min(ah/S1, 21)) : h
		u.maxY := Max(u.maxY, y + p.h)
		c.GetPos(&ax, &ay, &aw, &ah), u.right := Max(u.right, ax + aw), u.bottom := Max(u.bottom, ay + Min(ah, (kind = "ddl") ? 26 : ah))
		if (rest ~= "i)(^|\s)section(\s|$)")
			sec.x := x, sec.y := y
		c.UiKind := kind
		if (kind = "card" || kind = "box")
			(kind = "card") ? u.sub := (u.part != "") ? u.part : (rest ~= "i)(^|\s)hidden(\s|$)") ? 1 : 0 : 0, u.cards.Push({c: c, page: u.tab "|" u.sub, x: Round(px), y: Round(py), w: Round(pw), h: Round(ph), box: kind = "box"})
		return this.Track(c, t, rest, value?, ink)
	}

	AddText(opts := "", value?) => this.Add("Text", opts, value?)
	AddEdit(opts := "", value?) => this.Add("Edit", opts, value?)
	AddButton(opts := "", value?) => this.Add("Button", opts, value?)
	AddCheckBox(opts := "", value?) => this.Add("CheckBox", opts, value?)
	AddUpDown(opts := "", value?) => this.Add("UpDown", opts, value?)
	AddDropDownList(opts := "", value?) => this.Add("DropDownList", opts, value?)
	AddGroupBox(opts := "", value?) => this.Add("GroupBox", opts, value?)
	AddPicture(opts := "", value?) => this.Add("Picture", opts, value?)
	AddSlider(opts := "", value?) => this.Add("Slider", opts, value?)

	Track(c, type, opts, value?, ink := "")
	{
		u := this.ui
		if !c.HasOwnProp("UiKind")
			c.UiKind := StrLower(type)
		c.UiInk := (ink != "") ? ink : RegExMatch(opts, "i)(?:^|\s)c(red|green|blue|white|default|0x[0-9a-f]{6}|[0-9a-f]{6})(?=\s|$)", &m) ? UiGui_Ink(m[1]) : u.ink
		if (c.UiInk != u.ink || (c.UiKind = "text"))
			c.SetFont("c" UiGui_Hex(c.UiInk))
		switch c.UiKind
		{
			case "button":
				v := IsSet(value) ? value : ""
				c.UiLook := (v = "<" || v = ">" || v = "?") ? "icon" : "normal"
				c.OnNotify(-12, UiGui_Paint)
			case "slider":
				c.OnNotify(-12, UiGui_PaintSlider)
			case "checkbox":
				c.OnNotify(-12, UiGui_Paint), UiGui_CheckTheme(c)
			case "edit":
				UiGui_NativeTheme(c), UiGui_NoFrame(c)
			case "ddl", "updown":
				UiDrop.Attach(c)
		}
		c.UiPlace := u.raw ? "" : u.tab "|" u.sub ; the page it is on. Controls of the frame are not moved
		u.items.Push(c)
		return c
	}

	; give every card room below its title bar and along its edges, and move what is below it down. The original boxes had thin
	; titles that their contents touched. Returns the bottom of the lowest card
	Arrange()
	{
		static Title := 24, Space := 10
		u := this.ui
		if u.arranged
			return u.bottom
		u.arranged := 1, pages := Map(), last := 0
		for k in u.cards
			if (!k.box && !u.placed.Has(k.page))
				(pages.Has(k.page) ? 0 : pages[k.page] := {cards: [], items: [], rows: Map()}), pages[k.page].cards.Push(k)
		for c in u.items
			if (c.UiPlace != "" && c.UiKind != "card" && pages.Has(c.UiPlace) && !(c.UiPlace ~= "^Advanced"))
				c.GetPos(&x, &y, &w, &h), pages[c.UiPlace].items.Push({c: c, x: x, y: y, w: w, h: (c.UiKind = "ddl") ? 26 : h, card: 0, head: 0, wide: 0})
		for name, page in pages
		{
			for k in page.cards
			{
				k.top := k.y, k.tall := k.h, k.pad := k.dx := 0, k.titled := (ControlGetText(k.c) != "")
				low := 9999, left := 9999, deep := 0, edge := 0
				for i in page.items
				{
					mid := i.y + i.h/2, across := i.x + Min(i.w, 40)/2
					if (i.card || across < k.x || across > k.x + k.w || mid < k.y || mid > k.y + k.h)
						continue
					i.card := k
					if (k.titled && i.y - k.y < 9 && i.h <= 32)
						i.head := 1
					else if (i.c.UiKind != "line")
						(i.wide := i.c.UiKind ~= "text|edit" || (i.c.UiKind = "button" && i.w > 60)) ? 0 : edge := Max(edge, i.x + i.w - k.x)
						, low := Min(low, i.y - k.y), left := Min(left, i.x - k.x), deep := Max(deep, i.y + i.h - k.y)
				}
				if (k.titled && low < 9999)
					k.pad := Max(0, Title + Space - low), k.dx := Max(0, Min(8, 13 - left, k.w - 7 - edge))
				k.need := Max(k.h + (k.pad ? k.pad : 0), deep ? deep + k.pad + Space : 0)
				page.rows[Format("{:05}", k.y)] := k.y
			}
			; from the top down. Cards that started or ended level still do
			for row, at in page.rows
			{
				to := at
				for k in page.cards
					if (k.y = at)
						for a in page.cards
							if (a.y + a.h <= at + 6 && a.y < at && a.x < k.x + k.w && k.x < a.x + a.w)
								to := Max(to, a.top + a.tall + Space)
				for k in page.cards
					if (k.y = at)
						k.top := to, k.tall := k.need
				for k in page.cards
					if (k.y = at)
						for a in page.cards
							if (a.y <= at && Abs(a.y + a.h - k.y - k.h) <= 4)
								end := Max(a.top + a.tall, k.top + k.tall), a.tall := end - a.top, k.tall := end - k.top
			}
			page.was := 0
			for k in page.cards
				last := Max(last, k.top + k.tall), page.was := Max(page.was, k.y + k.h)
		}
		for name, page in pages
		{
			if (name ~= "^Gather" && (room := (last - page.cards[page.cards.Length].top - page.cards[page.cards.Length].tall)//page.cards.Length) > 0) ; its three boxes share what is left
				for n, k in page.cards
					k.top += (n - 1)*room, k.tall += room, k.pad += room//2
			for k in page.cards
				if (u.side && k.y + k.h >= page.was - 14 && page.was > 394) ; every page fills the window
					k.tall := last - k.top
			for i in page.items
			{
				down := right := 0, w := i.w
				if (k := i.card)
				{
					down := k.top - k.y + (i.head ? k.y + (Title - i.h)//2 - i.y : k.pad), right := i.head ? 0 : k.dx
					if (right && i.wide && (over := i.x + right + w - (k.x + k.w - 13)) > 0)
						w := Max(8, w - Min(over, 2*right))
					if (i.head && i.c.UiKind = "button" && i.h > 20)
						i.c.Move(, , , i.h := 20), down := k.top - k.y + k.y + (Title - 20)//2 - i.y
				}
				else
					for a in page.cards
						if (a.y + a.h <= i.y + 6 && a.x < i.x + i.w && i.x < a.x + a.w)
							down := Max(down, a.top + a.tall - a.y - a.h)
				if (down || right)
					(w != i.w) ? i.c.Move(i.x + right, i.y + down, w) : i.c.Move(i.x + right, i.y + down)
				u.bottom := Max(u.bottom, i.y + down + i.h)
			}
			for k in page.cards
				k.y := k.top, k.h := k.tall, k.c.Move(k.x, k.y, k.w, k.h), u.bottom := Max(u.bottom, k.y + k.h)
		}
		u.key := ""
		return last ? last : u.bottom
	}

	Show(opts := "")
	{
		if !this.ui.raw
		{
			this.Arrange()
			; the original sizes are a little short: always fit what is in the window
			for side, inside in Map("w", this.ui.right, "h", this.ui.bottom)
				if RegExMatch(opts, "i)(?<![a-z])" side "(\d+)", &m)
					opts := StrReplace(opts, m[0], " " side Round(Max(m[1]*this.ui.S + (side = "h" ? UiGui.Cap : 0), inside + 14)))
		}
		if !DllCall("IsWindowVisible", "Ptr", this.Hwnd)
		{
			; made ready out of sight, so it appears complete
			super.Show(RegExReplace(opts, "i)\b(NA|NoActivate|Restore|Minimize|Maximize)\b") " Hide")
			this.PlaceCaption()
		}
		super.Show(opts), this.PlaceCaption()
		this.Soon(120) ; buttons drawn while the script was busy could not take their style yet
	}

	Destroy()
	{
		if UiGui.Windows.Has(this.ui.hwnd)
			UiGui.Windows.Delete(this.ui.hwnd)
		for hwnd, g in UiGui.Windows.Clone() ; Windows closes the windows that belong to this one, but their pictures would stay in memory
			if (DllCall("GetWindow", "Ptr", hwnd, "UInt", 4, "Ptr") = this.ui.hwnd) ; GW_OWNER
				g.Destroy()
		this.Unveil()
		if this.ui.soon
			UiTick.Set(this.ui.soon, 0), this.ui.soon := 0
		if this.ui.hbm
			DeleteDC(this.ui.dc), DeleteObject(this.ui.hbm), this.ui.hbm := this.ui.dc := 0
		if this.ui.bg.p
			Gdip_DisposeImage(this.ui.bg.p), this.ui.bg := {key: "", p: 0}
		this.DropFrame()
		super.Destroy()
	}

	; the small buttons at the right end of the title bar
	PlaceCaption()
	{
		rc := Buffer(16), DllCall("GetClientRect", "Ptr", this.Hwnd, "Ptr", rc), x := NumGet(rc, 8, "Int")
		Loop n := this.ui.capButtons.Length
			this.ui.capButtons[n + 1 - A_Index].Move(x - 46*A_Index)
	}

	; a picture of the window as it is now is laid over it and fades away, while everything below changes at once. So a page turns into the
	; next one, and nobody sees its controls being drawn one after the other
	Veil(ms := 150)
	{
		if (!DllCall("IsWindowVisible", "Ptr", this.Hwnd) || DllCall("IsIconic", "Ptr", this.Hwnd))
			return
		u := this.ui, rc := this.PageArea(), x := NumGet(rc, 0, "Int"), y := NumGet(rc, 4, "Int"), w := NumGet(rc, 8, "Int") - x, h := NumGet(rc, 12, "Int") - y
		if (w < 1 || h < 1)
			return
		if (u.veil && !u.veil.start) ; the one before is still hiding a change
			return
		this.Unveil()
		dc := CreateCompatibleDC(), hbm := CreateDIBSection(w, h), old := SelectObject(dc, hbm)
		own := DllCall("GetDC", "Ptr", this.Hwnd, "Ptr"), BitBlt(dc, 0, 0, w, h, own, x, y), DllCall("ReleaseDC", "Ptr", this.Hwnd, "Ptr", own)
		at := Buffer(8), NumPut("Int", x, "Int", y, at), DllCall("ClientToScreen", "Ptr", this.Hwnd, "Ptr", at)
		full := WinGetTransparent(this), full := (full = "") ? 255 : full
		g := Gui("-Caption -DPIScale +ToolWindow +E0x80000 +E0x20 +E0x8000000 +Owner" this.Hwnd) ; clicks go through it
		size := Buffer(8), NumPut("Int", w, "Int", h, size), zero := Buffer(8, 0)
		DllCall("UpdateLayeredWindow", "Ptr", g.Hwnd, "Ptr", 0, "Ptr", at, "Ptr", size, "Ptr", dc, "Ptr", zero, "UInt", 0, "UInt*", full << 16, "UInt", 2)
		DllCall("ShowWindow", "Ptr", g.Hwnd, "Int", 8)
		SelectObject(dc, old), DeleteObject(hbm), DeleteDC(dc)
		try DllCall("dwmapi\DwmFlush") ; it is on the screen before anything below it changes
		u.veil := {gui: g, made: A_TickCount, start: 0, last: 0, done: 0, ms: ms, full: full, tick: ObjBindMethod(this, "Fade")}
		UiTick.Set(u.veil.tick, 10)
	}
	; where the pages are: the frame around them stays as it is. Windows without a side bar are all page
	PageArea()
	{
		u := this.ui, rc := UiGui_Client(this.Hwnd)
		if u.side
			NumPut("Int", u.side, "Int", u.play ? u.play.y + u.play.h : u.top, rc), NumPut("Int", NumGet(rc, 12, "Int") - u.bottomBar, rc, 12)
		return rc
	}
	Fade()
	{
		if !(v := this.ui.veil)
			return
		if !v.start
		{
			if (A_TickCount - v.made < 700 || (this.ui.busy && A_TickCount - this.ui.busy < 3000))
				return
			v.start := A_TickCount
		}
		v.done += Min(A_TickCount - v.last, 40), v.last := A_TickCount ; a busy moment makes the fade longer, it doesn't skip it
		t := v.done/v.ms
		if (t >= 1 || !UiGui.Windows.Has(this.ui.hwnd))
			return this.Unveil()
		DllCall("UpdateLayeredWindow", "Ptr", v.gui.Hwnd, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Ptr", 0, "Ptr", 0, "UInt", 0, "UInt*", Round(v.full*(1 - t*t*(3 - 2*t))) << 16, "UInt", 2)
	}
	; the whole fade in one go, a step for every picture the screen shows, and with it the highlight that moves to the new page name.
	; By timer it would stutter whenever the macro is busy
	FadeNow()
	{
		UiTick.Set(this.ui.veil.tick, 0), this.ui.veil.start := this.ui.veil.last := A_TickCount
		Loop 120
		{
			at := A_TickCount
			this.Fade(), more := this.Slide()
			if (!this.ui.veil && !more)
				return
			try DllCall("dwmapi\DwmFlush")
			if (A_TickCount - at < 4)
				DllCall("Sleep", "UInt", 8)
		}
		this.Unveil(), this.SetMarks(1)
	}
	; where the highlight of the side bar and the one of the top bar belong. In the bar without the open page it waits out of sight:
	; above the side bar, or left of the top bar. jump: put them there at once, otherwise Slide() moves them
	SetMarks(jump := 0)
	{
		u := this.ui
		if !u.side
			return
		for look in ["nav", "menu"]
		{
			to := 0
			for c in u.items
				if (c.HasOwnProp("UiLook") && c.UiLook = look)
				{
					c.GetPos(&x, &y, &w, &h), last := {x: x, y: y, w: w, h: h}
					if (c.HasOwnProp("UiSelected") && c.UiSelected && c.Visible)
						to := last
				}
			if !IsSet(last)
				continue
			if !to
				to := (look = "nav") ? {x: last.x, y: u.top - last.h, w: last.w, h: last.h} : {x: -last.w, y: last.y, w: last.w, h: last.h}
			at := u.marks.Has(look) ? u.marks[look].at : to
			u.marks[look] := {at: jump ? to : at, from: at, to: to, done: jump ? 1 : 0, last: 0}
			if (jump && (at.x != to.x || at.y != to.y || at.w != to.w || at.h != to.h))
				this.PaintMarks(look, at, to)
			last := unset
		}
	}
	; one step of the highlights. Returns 1 while one of them is still on its way
	Slide(ms := 240)
	{
		more := 0
		for look, m in this.ui.marks
		{
			if (m.done >= 1)
				continue
			m.done := Min(1, m.done + (m.last ? Min(A_TickCount - m.last, 40) : 8)/ms), m.last := A_TickCount
			was := m.at, k := 1 - (1 - m.done)**3, m.at := {}
			for side in ["x", "y", "w", "h"]
				m.at.%side% := (m.done >= 1) ? m.to.%side% : m.from.%side% + (m.to.%side% - m.from.%side%)*k
			if (m.from.x != m.to.x || m.from.y != m.to.y || m.from.w != m.to.w || m.from.h != m.to.h)
				this.PaintMarks(look, was, m.at)
			(m.done < 1) ? more := 1 : 0
		}
		return more
	}
	; the page names that the highlight has left or reached
	PaintMarks(look, a, b)
	{
		if !UiGui.Windows.Has(this.ui.hwnd)
			return
		for c in this.ui.items
			if (c.HasOwnProp("UiLook") && c.UiLook = look && c.Visible)
			{
				c.GetPos(&x, &y, &w, &h)
				if ((x < a.x + a.w && a.x < x + w && y < a.y + a.h && a.y < y + h) || (x < b.x + b.w && b.x < x + w && y < b.y + b.h && b.y < y + h))
					DllCall("RedrawWindow", "Ptr", c.Hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x101)
			}
	}
	Unveil()
	{
		if !(v := this.ui.veil)
			return
		this.ui.veil := 0, UiTick.Set(v.tick, 0), v.gui.Destroy()
	}

	; Refresh in a moment. Asked for again before that, it is still done only once
	Soon(ms)
	{
		if !this.ui.soon
			this.ui.soon := ObjBindMethod(this, "Refresh")
		UiTick.Set(this.ui.soon, -ms)
	}
	; rebuild the background and repaint everything
	Refresh(page := 0)
	{
		if !UiGui.Windows.Has(this.ui.hwnd) ; closed in the meantime
			return
		this.ui.key := ""
		this.Refreshed(page)
	}

	; take over a changed palette
	Recolor()
	{
		this.BackColor := UiTheme.Colors["Page"], this.TitleBar()
		for c in this.ui.items
			switch c.UiKind
			{
				case "text": (c.Name ~= "HealthText$") ? 0 : c.SetFont("c" UiGui_Hex(c.UiInk)) ; health colours follow the number
				case "line": c.Opt("Background" UiTheme.Colors["Line"])
				case "edit", "ddl": c.Opt("Background" UiTheme.Colors["Field"]), c.SetFont("c" UiTheme.Colors["Text"]), (c.UiKind = "edit") ? UiGui_NativeTheme(c) : 0
				case "checkbox": UiGui_CheckTheme(c)
			}
		this.Refresh()
	}

	; what is already drawn is good enough for the controls: a card that appears or changes repaints itself first
	Drawn() => (this.ui.hbm && this.ui.key != "") ? this.ui.hbm : this.Backdrop()

	; the window background with image, sidebar and cards, kept as one bitmap that every control paints over
	Backdrop()
	{
		u := this.ui
		rc := Buffer(16), DllCall("GetClientRect", "Ptr", this.Hwnd, "Ptr", rc)
		cw := NumGet(rc, 8, "Int"), ch := NumGet(rc, 12, "Int")
		key := cw "x" ch "|" u.page
		for k in u.cards
			if (WinGetStyle(k.c) & 0x10000000)
				key .= "|" A_Index ControlGetText(k.c)
		if (key == u.key && u.hbm)
			return u.hbm
		if (cw < 1 || ch < 1)
			return 0
		; on a slow or busy computer other controls ask for the background while it is still being drawn. One drawing is enough: they are painted again afterwards
		if (u.busy && A_TickCount - u.busy < 3000)
		{
			u.again := 1
			return u.hbm
		}
		was := A_IsCritical, u.busy := A_TickCount, u.again := 0
		Critical 1000 ; don't look at waiting messages in between
		changed := (u.key != "")

		hbm := CreateDIBSection(cw, ch), hdc := CreateCompatibleDC(), obm := SelectObject(hdc, hbm)
		BitBlt(hdc, 0, 0, cw, ch, this.Frame(cw, ch), 0, 0)
		G := Gdip_GraphicsFromHDC(hdc), Gdip_SetSmoothingMode(G, 4), Gdip_SetInterpolationMode(G, 7)
		pa := UiTheme.pImage ? Round(UiTheme.PanelOpacity*2.55) : 255
		for k in u.cards
			if (WinGetStyle(k.c) & 0x10000000)
			{
				UiGui_Round(G, k.x - 1, k.y - 1, k.w + 2, k.h - 3, k.box ? 8 : 12, UiTheme.ARGB("Panel", pa), UiTheme.ARGB(k.box ? "Line" : "Border"), k.box ? 1 : 2)
				if (!k.box && UiTheme.Colors["Header"] != UiTheme.Colors["Panel"] && ControlGetText(k.c) != "") ; title strip
					if UiTheme.Suit
						UiGui_SuitHead(G, k.x - 1, k.y - 1, k.w + 1, 25)
					else
						UiGui_Fill(G, k.x + 1, k.y + 1, k.w - 3, 23, UiTheme.ARGB("Header")), UiGui_Fill(G, k.x + 1, k.y + 24, k.w - 3, 1, UiTheme.ARGB("Line"))
			}
		Gdip_DeleteGraphics(G)

		DllCall("SetBkMode", "Ptr", hdc, "Int", 1)
		for k in u.cards
			if ((WinGetStyle(k.c) & 0x10000000) && !k.box)
				UiGui_Text(hdc, ControlGetText(k.c), k.x + 10, k.y + 1, k.w - 20, 22, "Title", 14, 400, "HeadText", 0x24)
		; only swapped once complete. The bitmap stays in its own DC, because a bitmap can't be selected into two at once
		old := u.hbm, oldDC := u.dc, u.hbm := hbm, u.dc := hdc, u.key := key
		if old
			DeleteDC(oldDC), DeleteObject(old)
		u.busy := 0
		Critical was
		if ((changed && !u.quiet) || u.again)
			UiTick.Set(ObjBindMethod(this, "Refreshed", !u.again), -1)
		return hbm
	}
	; everything behind the cards: background, title bar, side bar and the other bars. It only changes with the size and the look, so it is kept
	; and changing pages doesn't draw it again
	Frame(cw, ch)
	{
		u := this.ui
		if (u.frame.key == (key := cw "x" ch "|" UiTheme.Serial "|" this.Title "|" u.top "|" u.side "|" u.bottomBar "|" (u.play ? u.play.y "|" u.play.h : "")))
			return u.frame.dc
		this.DropFrame()
		hbm := CreateDIBSection(cw, ch), hdc := CreateCompatibleDC(), SelectObject(hdc, hbm), G := Gdip_GraphicsFromHDC(hdc)
		Gdip_SetSmoothingMode(G, 4), Gdip_SetInterpolationMode(G, 7)
		UiGui_Fill(G, 0, 0, cw, ch, UiTheme.ARGB("Page"))
		if UiTheme.pImage
		{
			; cover the window, cropping the longer side. The result is kept, so changing pages doesn't scale it again
			if (u.bg.key != (bgKey := cw "x" ch "|" UiTheme.pImage "|" UiTheme.ImageStrength "|" UiTheme.Colors["Page"]))
			{
				if u.bg.p
					Gdip_DisposeImage(u.bg.p)
				u.bg := {key: bgKey, p: Gdip_CreateBitmap(cw, ch)}, G2 := Gdip_GraphicsFromImage(u.bg.p), Gdip_SetInterpolationMode(G2, 7)
				UiGui_Fill(G2, 0, 0, cw, ch, UiTheme.ARGB("Page"))
				iw := Gdip_GetImageWidth(UiTheme.pImage), ih := Gdip_GetImageHeight(UiTheme.pImage), k := Max(cw/iw, ch/ih)
				Gdip_DrawImage(G2, UiTheme.pImage, 0, 0, cw, ch, (iw - cw/k)/2, (ih - ch/k)/2, cw/k, ch/k, UiTheme.ImageStrength/100)
				Gdip_DeleteGraphics(G2)
			}
			Gdip_DrawImage(G, u.bg.p, 0, 0, cw, ch, 0, 0, cw, ch)
		}
		else if UiTheme.Suit
		{
			Comb("page", 0, 0, cw, ch, "Page")
			if !u.side ; a small window: one plate for everything in it
				UiGui_Round(G, 4, UiGui.Cap + 3, cw - 8, ch - UiGui.Cap - 7, 6, UiTheme.ARGB("Panel"), UiTheme.ARGB("Border"))
		}
		else if (UiTheme.Colors["Glow"] != UiTheme.Colors["Page"])
			UiGui_Gradient(G, u.side, u.top, cw - u.side, Min(ch - u.top, 260), UiTheme.ARGB("Glow"), UiTheme.ARGB("Page"))
		pa := UiTheme.pImage ? Round(UiTheme.PanelOpacity*2.55) : 255
		if UiTheme.Suit
			UiGui_SuitBar(G, cw, UiGui.Cap)
		else
		{
		; title bar: the colour of the side bar with a little of the highlight colour on the left, and a thin line of it below
		UiGui_Fill(G, 0, 0, cw, UiGui.Cap, UiTheme.ARGB("Sidebar", pa))
		UiGui_Sweep(G, 0, 0, Min(cw, 520), UiGui.Cap, UiTheme.ARGB("Accent", 90), UiTheme.ARGB("Accent", 0))
		UiGui_Fill(G, 0, UiGui.Cap - 1, cw, 1, UiTheme.ARGB("Line"))
		UiGui_Sweep(G, 0, UiGui.Cap - 1, cw, 1, UiTheme.ARGB("Accent"), UiTheme.ARGB("Accent", 0))
		}
		if u.top
			UiGui_Fill(G, 0, UiGui.Cap, cw, u.top - UiGui.Cap, UiTheme.ARGB("Sidebar", pa)), UiGui_Fill(G, 0, u.top - 1, cw, 1, UiTheme.ARGB("Line", pa))
		if u.side
			UiGui_Fill(G, 0, u.top, u.side, ch - u.top, UiTheme.ARGB("Sidebar", pa)), UiGui_Fill(G, u.side - 1, u.top, 1, ch - u.top, UiTheme.ARGB("Line", pa))
		if (UiTheme.Suit && !UiTheme.pImage)
		{
			if u.top
				Comb("top", 0, UiGui.Cap, cw, u.top - UiGui.Cap, "Sidebar")
			if u.side
				Comb("side", 0, u.top, u.side, ch - u.top, "Sidebar"), UiGui_Fill(G, u.side - 1, u.top, 1, ch - u.top, UiTheme.ARGB("Accent"))
			if u.bottomBar
				Comb("bottom", 0, ch - u.bottomBar, cw, u.bottomBar, "Sidebar")
		}
		if u.play
			UiGui_Fill(G, u.side, u.play.y, cw - u.side, u.play.h, UiTheme.ARGB("Panel", UiTheme.pImage ? pa : Abs(UiTheme.Luma(UiTheme.Colors["Page"]) - UiTheme.Luma(UiTheme.Colors["Panel"])) > 0.35 ? 255 : 150)) ; a dark box half over a light page would be a grey on which the text can't be read
		if (u.bottomBar && (!UiTheme.Suit || UiTheme.pImage))
			UiGui_Fill(G, 0, ch - u.bottomBar, cw, u.bottomBar, UiTheme.ARGB("Sidebar", pa)), UiGui_Fill(G, 0, ch - u.bottomBar, cw, 1, UiTheme.ARGB("Line", pa))
		UiGui_Outlined(G, this.Title, 40, UiGui.Cap/2 - 1, 18, 400, UiTheme.ARGB(UiTheme.Suit ? "Text" : "Title"))
		Gdip_DeleteGraphics(G)
		static icon := 0
		if !icon
			icon := DllCall("LoadImage", "Ptr", 0, "Str", A_LineFile "\..\..\dm_image_assets\diablo.ico", "UInt", 1, "Int", 20, "Int", 20, "UInt", 0x10, "Ptr")
		DllCall("DrawIconEx", "Ptr", hdc, "Int", 12, "Int", (UiGui.Cap - 20)//2, "Ptr", icon, "Int", 20, "Int", 20, "UInt", 0, "Ptr", 0, "UInt", 3)
		u.frame := {key: key, hbm: hbm, dc: hdc}
		return hdc

		; a field of hexagons. It is drawn once and kept, so a small window opens quickly the next time
		Comb(part, x, y, w, h, colour)
		{
			static kept := Map()
			if (w < 1 || h < 1)
				return
			if (kept.Has(one := part "|" w "|" h) && kept[one].colour != UiTheme.Colors[colour])
				Gdip_DisposeImage(kept.Delete(one).p)
			if !kept.Has(one)
				kept[one] := {colour: UiTheme.Colors[colour], p: UiGui_Comb(w, h, UiTheme.Colors[colour])}
			Gdip_SetInterpolationMode(G, 5), Gdip_DrawImage(G, kept[one].p, x, y, w, h, 0, 0, w, h), Gdip_SetInterpolationMode(G, 7) ; the same size, so nothing to smooth
		}
	}
	DropFrame()
	{
		if (f := this.ui.frame).hbm
			this.ui.frame := {key: "", hbm: 0, dc: 0}, DeleteDC(f.dc), DeleteObject(f.hbm)
	}
	; paint the visible controls again, without the background. Windows draws a control in its own white style when it has to be drawn while the script can't be interrupted
	Repaint()
	{
		if (!UiGui.Windows.Has(this.ui.hwnd) || !DllCall("IsWindowVisible", "Ptr", this.ui.hwnd) || DllCall("IsIconic", "Ptr", this.ui.hwnd))
			return
		Thread "NoTimers"
		for c in this.ui.items
			if (c.UiKind != "text" && c.UiKind != "card" && DllCall("IsWindowVisible", "Ptr", c.Hwnd)) ; not text: its soft edges would be drawn over themselves and get rough
				DllCall("RedrawWindow", "Ptr", c.Hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x585)
	}
	; called every second while the macro runs: Repaint every 5 seconds. Not while the game or another window lies over all of it: nobody
	; sees it then, and painting some hundred controls holds up the macro. As soon as it shows again it is painted
	Upkeep()
	{
		static hidden := 0, last := 0
		if (!DllCall("IsWindowVisible", "Ptr", this.ui.hwnd) || DllCall("IsIconic", "Ptr", this.ui.hwnd) || this.Covered())
			return hidden := 1
		if (hidden || A_TickCount - last > 4500)
			hidden := 0, last := A_TickCount, this.Repaint()
	}
	; does one other window lie over the whole of this one?
	Covered()
	{
		mine := Buffer(16, 0), other := Buffer(16, 0), above := this.ui.hwnd
		DllCall("GetWindowRect", "Ptr", above, "Ptr", mine)
		Loop 300
		{
			if !(above := DllCall("GetWindow", "Ptr", above, "UInt", 3, "Ptr")) ; GW_HWNDPREV: the next one towards the front
				return 0
			if (!DllCall("IsWindowVisible", "Ptr", above) || DllCall("IsIconic", "Ptr", above) || (DllCall("GetWindowLong", "Ptr", above, "Int", -20) & 0x80020)) ; layered or see-through
				continue
			DllCall("GetWindowRect", "Ptr", above, "Ptr", other)
			if (NumGet(other, 0, "Int") > NumGet(mine, 0, "Int") || NumGet(other, 4, "Int") > NumGet(mine, 4, "Int")
				|| NumGet(other, 8, "Int") < NumGet(mine, 8, "Int") || NumGet(other, 12, "Int") < NumGet(mine, 12, "Int"))
				continue
			cloaked := 0 ; on another desktop, or a sleeping app of Windows: "visible", but not on the screen
			try DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", above, "UInt", 14, "UInt*", &cloaked, "UInt", 4)
			if !cloaked
				return 1
		}
		return 0
	}
	; paint everything now. The drawing functions below only run while this thread can be interrupted
	; page: only what is on the page, not the frame around it
	Refreshed(page := 0)
	{
		page := page && this.ui.side
		was := A_IsCritical
		Critical "Off"
		Thread "NoTimers" ; a timer that updates a label half-way would leave the rest unpainted
		if UiGui.Windows.Has(this.ui.hwnd)
		{
			this.ui.quiet := 1 ; everything is painted right here, so a changed background needn't ask for it once more
			; what still waits to be painted would be painted in between and then once more: its text would lie over itself and look rough
			DllCall("RedrawWindow", "Ptr", this.ui.hwnd, "Ptr", page ? this.PageArea() : 0, "Ptr", 0, "UInt", 0xA8)
			; background first, then every visible control
			DllCall("RedrawWindow", "Ptr", this.ui.hwnd, "Ptr", page ? this.PageArea() : 0, "Ptr", 0, "UInt", 0x145)
			for c in this.ui.items
				if ((!page || c.UiPlace != "") && UiGui.Windows.Has(this.ui.hwnd) && DllCall("IsWindowVisible", "Ptr", c.Hwnd))
					DllCall("RedrawWindow", "Ptr", c.Hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185)
			this.ui.quiet := 0
			if this.ui.veil ; everything below is ready
				this.FadeNow()
			else
				this.SetMarks(1)
		}
		Thread "NoTimers", 0
		Critical was
	}
}

; the layout is in pixels, so text must not grow with the Windows display scale
UiGui_Size(n) => Max(1, Round(((n <= 6) ? 8 : (n <= 7) ? 9 : (n <= 9) ? 10 : (n <= 11) ? 12 : n)*UiTheme.FontScale*96/A_ScreenDPI))
UiGui_Ink(name)
{
	switch name, 0
	{
		case "default", "black": return "Text"
		case "red", "0xAA0000": return "Red"
		case "green", "0a7e00": return "Green"
		case "blue", "0x0000FF": return "Link"
		case "white": return "Text"
		case "0xFF9200": return "Orange"
	}
	return UiTheme.Colors.Has(name) ? name : StrReplace(name, "0x")
}
UiGui_Hex(ink) => UiTheme.Colors.Has(ink) ? UiTheme.Colors[ink] : ink
; edit boxes follow light or dark
UiGui_NativeTheme(c) => DllCall("uxtheme\SetWindowTheme", "Ptr", c.Hwnd, "Str", UiTheme.IsDark() ? "DarkMode_Explorer" : "Explorer", "Ptr", 0)

; Windows draws a bright frame around a locked box. Take the frame away and keep the text where it was
UiGui_NoFrame(c)
{
	c.GetPos(&x, &y, &w, &h), c.Opt("-E0x200"), c.Move(x + 2, y + 2, w - 4, h - 4)
}

; AutoHotkey switches the Windows theme off for check boxes with their own text colour, and Windows then never asks how to draw them
UiGui_CheckTheme(c) => DllCall("uxtheme\SetWindowTheme", "Ptr", c.Hwnd, "Ptr", 0, "Ptr", 0)

; ---- drawing helpers ----
UiGui_Fill(G, x, y, w, h, argb) => (b := Gdip_BrushCreateSolid(argb), Gdip_FillRectangle(G, b, x, y, w, h), Gdip_DeleteBrush(b))
UiGui_Gradient(G, x, y, w, h, top, bottom)
{
	rc := Buffer(16), NumPut("Float", x, "Float", y-1, "Float", w, "Float", h+1, rc)
	DllCall("gdiplus\GdipCreateLineBrushFromRect", "Ptr", rc, "Int", top, "Int", bottom, "Int", 1, "Int", 3, "Ptr*", &b := 0)
	Gdip_FillRectangle(G, b, x, y, w, h), Gdip_DeleteBrush(b)
}
; from one colour on the left to another on the right
UiGui_Sweep(G, x, y, w, h, left, right)
{
	rc := Buffer(16), NumPut("Float", x-1, "Float", y, "Float", w+1, "Float", h, rc)
	DllCall("gdiplus\GdipCreateLineBrushFromRect", "Ptr", rc, "Int", left, "Int", right, "Int", 0, "Int", 3, "Ptr*", &b := 0)
	Gdip_FillRectangle(G, b, x, y, w, h), Gdip_DeleteBrush(b)
}
; how much a button is lit up, 0 to 1: it follows the mouse within a moment instead of at once
UiGui_Heat(c, hot)
{
	if !c.HasOwnProp("UiHot")
		c.UiHot := 0, c.UiHotAt := 0, c.UiHeat := 0
	k := Min(1, (A_TickCount - c.UiHotAt)/110), heat := c.UiHeat + (c.UiHot - c.UiHeat)*k
	if (c.UiHot != !!hot)
	{
		c.UiHeat := heat, c.UiHot := !!hot, c.UiHotAt := A_TickCount
		UiGui_Warm(c)
	}
	return heat
}
UiGui_Warm(c := 0)
{
	static warm := Map()
	if c
		return (warm[c] := 1, UiTick.Set(UiGui_Warm, 15))
	for c in warm.Clone()
	{
		try
			DllCall("InvalidateRect", "Ptr", c.Hwnd, "Ptr", 0, "Int", 0), done := (A_TickCount - c.UiHotAt > 130)
		catch
			done := 1
		if done
			warm.Delete(c)
	}
	if !warm.Count
		UiTick.Set(UiGui_Warm, 0)
}
UiGui_Round(G, x, y, w, h, r, fill := 0, border := 0, thick := 1)
{
	r := Min(r, w/2, h/2, UiTheme.Radius), d := 2*r, x += 0.0, y += 0.0
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path := 0)
	if (UiTheme.Suit && r >= 2) ; cut off, like the edges of the armour
	{
		k := r*0.8, r1 := x+w-1, b1 := y+h-1
		for l in [[x, y+k, x+k, y], [r1-k, y, r1, y+k], [r1, b1-k, r1-k, b1], [x+k, b1, x, b1-k]]
			DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", l[1], "Float", l[2], "Float", l[3], "Float", l[4])
	}
	else for a in [[x, y, 180], [x+w-1-d, y, 270], [x+w-1-d, y+h-1-d, 0], [x, y+h-1-d, 90]]
		DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", a[1], "Float", a[2], "Float", Max(d, 1), "Float", Max(d, 1), "Float", a[3], "Float", 90)
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", path)
	if fill
		b := Gdip_BrushCreateSolid(fill), DllCall("gdiplus\GdipFillPath", "Ptr", G, "Ptr", b, "Ptr", path), Gdip_DeleteBrush(b)
	if border
		pen := Gdip_CreatePen(border, thick), DllCall("gdiplus\GdipDrawPath", "Ptr", G, "Ptr", pen, "Ptr", path), Gdip_DeletePen(pen)
	DllCall("gdiplus\GdipDeletePath", "Ptr", path)
}
UiGui_Triangle(G, x, cy, size, argb)
{
	pts := Buffer(24), NumPut("Float", x, "Float", cy - size/2, "Float", x + size*0.9, "Float", cy, "Float", x, "Float", cy + size/2, pts)
	DllCall("gdiplus\GdipFillPolygon", "Ptr", G, "Ptr", b := Gdip_BrushCreateSolid(argb), "Ptr", pts, "Int", 3, "Int", 0), Gdip_DeleteBrush(b)
}
; a floppy disk with its top right corner cut off: the shutter above, the label below
UiGui_Disk(G, x, y, size, fill, ink)
{
	x := Round(x), y := Round(y), u := size/22, pts := Buffer(40), corner := 5*u, at := [x, y, x+size-corner, y, x+size, y+corner, x+size, y+size, x, y+size]
	for v in at
		NumPut("Float", v, pts, 4*(A_Index-1))
	DllCall("gdiplus\GdipFillPolygon", "Ptr", G, "Ptr", b := Gdip_BrushCreateSolid(fill), "Ptr", pts, "Int", 5, "Int", 0), Gdip_DeleteBrush(b)
	pen := Gdip_CreatePen(ink, 1.3)
	DllCall("gdiplus\GdipDrawPolygon", "Ptr", G, "Ptr", pen, "Ptr", pts, "Int", 5)
	Gdip_DrawLines(G, pen, [[x+4*u, y+size], [x+4*u, y+12*u], [x+18*u, y+12*u], [x+18*u, y+size]])
	Gdip_DrawLines(G, pen, [[x+7*u, y+15.5*u], [x+15*u, y+15.5*u]]), Gdip_DrawLines(G, pen, [[x+7*u, y+18.5*u], [x+15*u, y+18.5*u]]), Gdip_DeletePen(pen)
	UiGui_Fill(G, x+6*u, y, 10*u, 7.5*u, ink), UiGui_Fill(G, x+12*u, y+1.5*u, 2.5*u, 4.5*u, fill)
}
UiGui_Font(name, px, weight)
{
	static cache := Map()
	if (name = "Segoe UI")
		name := UiTheme.Font, px := Round(px*UiTheme.FontScale)
	else if (name = "Title")
		name := UiTheme.TitleFont, px := Round(px*UiTheme.TitleScale)
	key := name "|" px "|" weight
	if !cache.Has(key)
		cache[key] := DllCall("CreateFont", "Int", -px, "Int", 0, "Int", 0, "Int", 0, "Int", weight, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 4, "UInt", 0, "Str", name, "Ptr")
	return cache[key]
}
; Windows gives another font when it doesn't have the one asked for
UiGui_HasFont(name)
{
	hdc := GetDC(), face := Buffer(256, 0)
	font := DllCall("CreateFont", "Int", -20, "Int", 0, "Int", 0, "Int", 0, "Int", 400, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 4, "UInt", 0, "Str", name, "Ptr")
	of := SelectObject(hdc, font), DllCall("GetTextFace", "Ptr", hdc, "Int", 127, "Ptr", face), SelectObject(hdc, of)
	DeleteObject(font), ReleaseDC(hdc)
	return StrGet(face) = name
}
; ---- the Mark 39 suit ----
; the types of the macro itself, only for this program: nothing is installed
UiGui_LoadFonts()
{
	for name in ["title", "text", "text-bold"]
		try DllCall("gdi32\AddFontResourceExW", "Str", A_LineFile "\..\..\dm_image_assets\fonts\" name ".ttf", "UInt", 0x10, "Ptr", 0)
	return 1
}
; does this control lie on the title strip of a card?
UiGui_OnHead(c)
{
	c.GetPos(&x, &y, , &h)
	for k in UiGui.Windows[c.Gui.Hwnd].ui.cards
		if (!k.box && x >= k.x && x < k.x + k.w && y + h/2 > k.y && y + h/2 < k.y + 25 && (WinGetStyle(k.c) & 0x10000000) && ControlGetText(k.c) != "")
			return 1
	return 0
}
; a plate with its corners cut off, lit from above
UiGui_Plate(G, x, y, w, h, cut, top, bottom, edge := 0)
{
	pts := Buffer(64), i := 0
	for v in [x+cut, y, x+w-cut, y, x+w, y+cut, x+w, y+h-cut, x+w-cut, y+h, x+cut, y+h, x, y+h-cut, x, y+cut]
		NumPut("Float", v, pts, 4*(i++))
	rc := Buffer(16), NumPut("Float", x, "Float", y-1, "Float", w, "Float", h+2, rc)
	DllCall("gdiplus\GdipCreateLineBrushFromRect", "Ptr", rc, "Int", top, "Int", bottom, "Int", 1, "Int", 3, "Ptr*", &b := 0)
	DllCall("gdiplus\GdipFillPolygon", "Ptr", G, "Ptr", b, "Ptr", pts, "Int", 8, "Int", 0), Gdip_DeleteBrush(b)
	if edge
		pen := Gdip_CreatePen(edge, 1), DllCall("gdiplus\GdipDrawPolygon", "Ptr", G, "Ptr", pen, "Ptr", pts, "Int", 8), Gdip_DeletePen(pen)
}
; the dark skin of the suit: a picture of hexagons, each with a lighter upper edge. The light falls in from the top left
UiGui_Comb(w, h, colour, small := 0)
{
	; a tile of 4 by 4 hexagons of slightly different brightness, then the whole field is filled with it
	dx := small ? 12 : 16, dy := small ? 10.5 : 14, kx := dx/2 - 0.9, ky := kx*1.155, tw := 4*dx, th := Round(4*dy), pts := Buffer(48)
	tile := Gdip_CreateBitmap(tw, th), G := Gdip_GraphicsFromImage(tile)
	UiGui_Fill(G, 0, 0, tw, th, UiTheme.ARGB(UiTheme.Mix(colour, "000000", 0.4))) ; with hard edges: a soft one shows as a light line between the tiles
	Gdip_SetSmoothingMode(G, 4)
	Loop 6
	{
		row := A_Index - 1
		Loop 6
		{
			cx := (A_Index - 1)*dx + (row & 1)*dx/2, cy := row*dy, n := Mod(Mod(row, 4)*3 + Mod(A_Index - 1, 4)*5 + 1, 7)
			for i, a in [[-1, -0.5], [0, -1], [1, -0.5], [1, 0.5], [0, 1], [-1, 0.5]]
				NumPut("Float", cx + a[1]*kx, "Float", cy + a[2]*ky, pts, 8*(i-1))
			DllCall("gdiplus\GdipFillPolygon", "Ptr", G, "Ptr", b := Gdip_BrushCreateSolid(UiTheme.ARGB(UiTheme.Mix(colour, "FFFFFF", 0.008*n))), "Ptr", pts, "Int", 6, "Int", 0), Gdip_DeleteBrush(b)
			pen := Gdip_CreatePen(UiTheme.ARGB(UiTheme.Mix(colour, "FFFFFF", 0.1 + 0.012*n)), 1), DllCall("gdiplus\GdipDrawLines", "Ptr", G, "Ptr", pen, "Ptr", pts, "Int", 3), Gdip_DeletePen(pen)
		}
	}
	Gdip_DeleteGraphics(G)
	p := Gdip_CreateBitmap(w, h), G := Gdip_GraphicsFromImage(p)
	DllCall("gdiplus\GdipCreateTexture", "Ptr", tile, "Int", 0, "Ptr*", &b := 0), Gdip_FillRectangle(G, b, 0, 0, w, h), Gdip_DeleteBrush(b), Gdip_DisposeImage(tile)
	UiGui_Sweep(G, 0, 0, w, h, 0x16FFFFFF, 0x00FFFFFF), UiGui_Gradient(G, 0, 0, w, h, 0x0AFFFFFF, 0x30000000)
	Gdip_DeleteGraphics(G)
	return p
}
; the title bar: a white plate with a gold edge
UiGui_SuitBar(G, w, h)
{
	UiGui_Gradient(G, 0, 0, w, h, UiTheme.ARGB(UiTheme.Mix(UiTheme.Colors["Panel"], "FFFFFF", 0.6)), UiTheme.ARGB(UiTheme.Mix(UiTheme.Colors["Panel"], "000000", 0.1)))
	UiGui_Fill(G, 0, h - 2, w, 2, UiTheme.ARGB("Accent"))
}
; the title strip of a card: the dark skin between the plates, with a gold line below
UiGui_SuitHead(G, x, y, w, h)
{
	static comb := 0, made := ""
	if (made != (key := UiTheme.Colors["Header"]))
	{
		if comb
			Gdip_DisposeImage(comb)
		comb := UiGui_Comb(1100, h, key, 1), made := key
	}
	; the two upper corners follow the cut of the card
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path := 0), k := 5
	for l in [[x, y + h, x, y + k], [x + k, y, x + w - k, y], [x + w, y + k, x + w, y + h]]
		DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", l[1], "Float", l[2], "Float", l[3], "Float", l[4])
	DllCall("gdiplus\GdipCreateTexture", "Ptr", comb, "Int", 0, "Ptr*", &b := 0), DllCall("gdiplus\GdipTranslateTextureTransform", "Ptr", b, "Float", x, "Float", y, "Int", 0)
	DllCall("gdiplus\GdipFillPath", "Ptr", G, "Ptr", b, "Ptr", path), Gdip_DeleteBrush(b), DllCall("gdiplus\GdipDeletePath", "Ptr", path)
	UiGui_Fill(G, x, y + h, w + 1, 2, UiTheme.ARGB("Accent"))
}
; a title. x is its left side, or its middle when center is set. The shapes of the letters come from
; Windows itself, eight times as large as needed, so they are the same as in all other text and stay smooth
UiGui_Outlined(G, text, x, cy, px, weight, fill, center := 0)
{
	; placed by the height of a capital letter, so that every title stands on the same line
	if (path := Shape("E", &left, &top, &wide, &tall))
		DllCall("gdiplus\GdipDeletePath", "Ptr", path)
	capTop := top, capTall := tall
	if !(path := Shape(text, &left, &top, &wide, &tall))
		return
	DllCall("gdiplus\GdipCreateMatrix2", "Float", 0.125, "Float", 0, "Float", 0, "Float", 0.125, "Float", (center ? x - wide/16 : x) - left/8, "Float", Round(cy + capTall/16) - (capTop + capTall)/8, "Ptr*", &m := 0)
	DllCall("gdiplus\GdipTransformPath", "Ptr", path, "Ptr", m), DllCall("gdiplus\GdipDeleteMatrix", "Ptr", m)
	DllCall("gdiplus\GdipFillPath", "Ptr", G, "Ptr", b := Gdip_BrushCreateSolid(fill), "Ptr", path), Gdip_DeleteBrush(b)
	DllCall("gdiplus\GdipDeletePath", "Ptr", path)

	; a copy of the shape of these letters. Each is made only once
	Shape(text, &left, &top, &wide, &tall)
	{
		static made := Map()
		if !made.Has(key := text "|" px "|" weight)
			path := Make(text, &left, &top, &wide, &tall), made[key] := [path, left, top, wide, tall]
		k := made[key], left := k[2], top := k[3], wide := k[4], tall := k[5], path := 0
		if k[1]
			DllCall("gdiplus\GdipClonePath", "Ptr", k[1], "Ptr*", &path)
		return path
	}
	Make(text, &left, &top, &wide, &tall)
	{
		left := top := wide := tall := 0
		hdc := CreateCompatibleDC(), of := SelectObject(hdc, UiGui_Font("Title", px*8, weight))
		DllCall("SetBkMode", "Ptr", hdc, "Int", 1), DllCall("SetTextCharacterExtra", "Ptr", hdc, "Int", 2)
		DllCall("BeginPath", "Ptr", hdc)
		DllCall("TextOut", "Ptr", hdc, "Int", 0, "Int", 0, "Str", text, "Int", StrLen(text)), DllCall("EndPath", "Ptr", hdc)
		n := DllCall("GetPath", "Ptr", hdc, "Ptr", 0, "Ptr", 0, "Int", 0), path := 0
		if (n > 0)
		{
			points := Buffer(8*n), types := Buffer(n), floats := Buffer(8*n), box := Buffer(16, 0)
			DllCall("GetPath", "Ptr", hdc, "Ptr", points, "Ptr", types, "Int", n)
			Loop n
			{
				k := A_Index - 1, t := NumGet(types, k, "UChar")
				NumPut("Float", NumGet(points, 8*k, "Int"), "Float", NumGet(points, 8*k + 4, "Int"), floats, 8*k)
				NumPut("UChar", ((t & 6) = 6 ? 0 : (t & 4) ? 3 : 1) | ((t & 1) ? 0x80 : 0), types, k)
			}
			DllCall("gdiplus\GdipCreatePath2", "Ptr", floats, "Ptr", types, "Int", n, "Int", 1, "Ptr*", &path)
			DllCall("gdiplus\GdipGetPathWorldBounds", "Ptr", path, "Ptr", box, "Ptr", 0, "Ptr", 0)
			left := NumGet(box, 0, "Float"), top := NumGet(box, 4, "Float"), wide := NumGet(box, 8, "Float"), tall := NumGet(box, 12, "Float")
		}
		SelectObject(hdc, of), DeleteDC(hdc)
		return path
	}
}
UiGui_Text(hdc, text, x, y, w, h, font, px, weight, color, flags)
{
	of := SelectObject(hdc, UiGui_Font(font, px, weight)), DllCall("SetTextColor", "Ptr", hdc, "UInt", UiTheme.BGR(color))
	rc := Buffer(16), NumPut("Int", x, "Int", y, "Int", x+w, "Int", y+h, rc)
	DllCall("DrawText", "Ptr", hdc, "Str", text, "Int", -1, "Ptr", rc, "UInt", flags | 0x800) ; 0x800 = show & as it is
	SelectObject(hdc, of)
}
UiGui_TextWidth(text, font, px, weight := 400)
{
	hdc := GetDC(), of := SelectObject(hdc, UiGui_Font(font, px, weight)), sz := Buffer(8, 0)
	DllCall("GetTextExtentPoint32", "Ptr", hdc, "Str", text, "Int", StrLen(text), "Ptr", sz)
	SelectObject(hdc, of), ReleaseDC(hdc)
	return NumGet(sz, 0, "Int")
}

; ---- window messages ----
; the title bar moves the window, as one from Windows would
UiGui_Grab(wParam, lParam, msg, hwnd)
{
	if (UiGui.Windows.Has(hwnd) && (lParam << 32 >> 48) < UiGui.Cap)
		PostMessage(0xA1, 2, , , "ahk_id " hwnd) ; WM_NCLBUTTONDOWN, HTCAPTION
}
UiGui_Erase(wParam, lParam, msg, hwnd)
{
	Critical ; a second paint must not start inside this one
	if !UiGui.Windows.Has(hwnd)
		return
	g := UiGui.Windows[hwnd]
	if !g.Backdrop()
		return
	rc := UiGui_Client(hwnd), BitBlt(wParam, 0, 0, NumGet(rc, 8, "Int"), NumGet(rc, 12, "Int"), g.ui.dc, 0, 0)
	return 1
}
UiGui_Client(hwnd) => (rc := Buffer(16), DllCall("GetClientRect", "Ptr", hwnd, "Ptr", rc), rc)
; a card has just become visible: make sure the background shows it
UiGui_DrawItem(wParam, lParam, msg, hwnd)
{
	Critical
	if UiGui.Windows.Has(hwnd)
	{
		UiGui.Windows[hwnd].Backdrop()
		return 1
	}
}
; sliders ask for a background brush: give them the part of the backdrop they cover
UiGui_CtlColor(wParam, lParam, msg, hwnd)
{
	static brush := 0
	Critical
	if (!UiGui.Windows.Has(hwnd) || WinGetClass(lParam) != "msctls_trackbar32" || !(hbm := UiGui.Windows[hwnd].Drawn()))
		return
	if brush
		DllCall("DeleteObject", "Ptr", brush)
	pt := Buffer(8, 0), DllCall("MapWindowPoints", "Ptr", lParam, "Ptr", hwnd, "Ptr", pt, "UInt", 1)
	rc := UiGui_Client(lParam), w := NumGet(rc, 8, "Int"), h := NumGet(rc, 12, "Int")
	mdc := CreateCompatibleDC(wParam), part := CreateDIBSection(w, h, mdc), ob := SelectObject(mdc, part)
	BitBlt(mdc, 0, 0, w, h, UiGui.Windows[hwnd].ui.dc, NumGet(pt, 0, "Int"), NumGet(pt, 4, "Int"))
	SelectObject(mdc, ob), DeleteDC(mdc)
	brush := DllCall("CreatePatternBrush", "Ptr", part, "Ptr"), DeleteObject(part)
	return brush
}

; buttons and check boxes (NM_CUSTOMDRAW)
UiGui_Paint(c, lParam)
{
	Critical
	hdr := 3*A_PtrSize
	if (NumGet(lParam, hdr, "UInt") != 1 || !UiGui.Windows.Has(c.Gui.Hwnd)) ; CDDS_PREPAINT only
		return 0
	o := hdr + A_PtrSize, hdc := NumGet(lParam, o, "Ptr"), o += A_PtrSize
	w := NumGet(lParam, o+8, "Int") - NumGet(lParam, o, "Int"), h := NumGet(lParam, o+12, "Int") - NumGet(lParam, o+4, "Int")
	st := NumGet(lParam, o+16+A_PtrSize, "UInt")
	if (w < 1 || h < 1)
		return 4
	on := c.Enabled, hot := on && (st & 0x40), heat := UiGui_Heat(c, hot), down := on && (st & 1), check := (c.UiKind = "checkbox")

	mdc := CreateCompatibleDC(hdc), hbm := CreateDIBSection(w, h, mdc), ob := SelectObject(mdc, hbm)
	if UiGui.Windows[c.Gui.Hwnd].Drawn()
	{
		pt := Buffer(8, 0), DllCall("MapWindowPoints", "Ptr", c.Hwnd, "Ptr", c.Gui.Hwnd, "Ptr", pt, "UInt", 1)
		BitBlt(mdc, 0, 0, w, h, UiGui.Windows[c.Gui.Hwnd].ui.dc, NumGet(pt, 0, "Int"), NumGet(pt, 4, "Int"))
	}
	G := Gdip_GraphicsFromHDC(mdc), Gdip_SetSmoothingMode(G, 4)
	DllCall("SetBkMode", "Ptr", mdc, "Int", 1)
	text := ControlGetText(c), ink := on ? "Text" : "Off", flags := 0x10 | 1, tx := 4, tw := w - 8
	of := SelectObject(mdc, SendMessage(0x31, 0, 0, c))

	if check
	{
		b := Min(16, h, w), by := (h - b)//2, v := c.Value
		if v
		{
			UiGui_Round(G, 0, by, b, b, 4, UiTheme.ARGB(on ? (hot ? "AccentHover" : "Accent") : "Off"))
			pen := Gdip_CreatePen(UiTheme.ARGB(on ? "OnAccent" : "Panel"), 1.8)
			Gdip_DrawLines(G, pen, (v = -1) ? [[b*0.26, by+b*0.5], [b*0.74, by+b*0.5]] : [[b*0.24, by+b*0.5], [b*0.42, by+b*0.68], [b*0.74, by+b*0.3]]), Gdip_DeletePen(pen)
		}
		else
			UiGui_Round(G, 0, by, b, b, 4, UiTheme.ARGB(hot ? "Hover" : "Panel"), UiTheme.ARGB(on ? "Off" : "Line"))
		tx := b + 6, tw := w - tx, flags := 0x10
		if (UiTheme.Suit && UiGui_OnHead(c))
			ink := on ? "HeadText" : "NavOff"
	}
	else switch c.UiLook
	{
		case "nav", "menu": ; page names down the left side, and along the top over the whole width
			menu := (c.UiLook = "menu"), sel := c.HasOwnProp("UiSelected") && c.UiSelected, marks := UiGui.Windows[c.Gui.Hwnd].ui.marks
			if (heat && !sel)
				if UiTheme.Suit
					UiGui_Plate(G, 3, 3, w - 7, h - 7, 8, UiTheme.ARGB("FFFFFF", Round(60*heat)), UiTheme.ARGB("FFFFFF", Round(25*heat)))
				else
					UiGui_Fill(G, 0, 0, w, h, UiTheme.ARGB("NavHover", Round(heat*(UiTheme.pImage ? 200 : 255))))
			; the highlight of the open page. On its way to another name it covers only a part of this one
			mx := my := mw := mh := 0, over := 0
			if marks.Has(c.UiLook)
			{
				c.GetPos(&x, &y), m := marks[c.UiLook].at
				if (m.x < x + w && x < m.x + m.w && m.y < y + h && y < m.y + m.h)
					mx := m.x - x, my := m.y - y, mw := m.w, mh := m.h, over := 1
			}
			if over
				if UiTheme.Suit ; the gold of the helmet
					UiGui_Plate(G, mx + 3, my + 3, mw - 7, mh - 7, 8, UiTheme.ARGB(UiTheme.Mix(UiTheme.Colors["Play"], "FFFFFF", 0.3)), UiTheme.ARGB("Play"), UiTheme.ARGB("Accent"))
				else
				{
					UiGui_Fill(G, mx, my, mw, mh, UiTheme.ARGB("NavOn", UiTheme.pImage ? 200 : 255))
					if !menu
						UiGui_Fill(G, 0, my, 3, mh, UiTheme.ARGB("Accent"))
				}
			if (menu && c.UiSplit) ; a thin line between them
				UiGui_Fill(G, 0, 8, 1, h - 16, UiTheme.ARGB("Border"))
			tx := menu ? w/2 : 24, size := menu ? 17 : 20, whole := over && mx <= 0 && my <= 0 && mx + mw >= w && my + mh >= h
			if over ; each part of the name is drawn once, in the colour that suits what is behind it
				DllCall("gdiplus\GdipSetClipRect", "Ptr", G, "Float", mx + 3, "Float", my + 3, "Float", mw - 7, "Float", mh - 7, "Int", 0)
				, UiGui_Outlined(G, text, tx, h/2, size, 400, UiTheme.ARGB(UiTheme.Suit ? "OnPlay" : "Accent"), menu)
				, DllCall("gdiplus\GdipResetClip", "Ptr", G)
				, DllCall("gdiplus\GdipSetClipRect", "Ptr", G, "Float", mx + 3, "Float", my + 3, "Float", mw - 7, "Float", mh - 7, "Int", 4)
			if !whole
				UiGui_Outlined(G, text, tx, h/2, size, 400, UiTheme.ARGB("Title"), menu)
			if over
				DllCall("gdiplus\GdipResetClip", "Ptr", G)
			text := ""
		case "minimise", "close": ; at the end of the title bar
			if (heat || down)
				UiGui_Fill(G, 0, 0, w, h, (c.UiLook = "close") ? UiTheme.ARGB("C42B1C", Round(255*(down ? 0.8 : heat))) : UiTheme.ARGB("Text", Round(down ? 50 : 30*heat)))
			pen := Gdip_CreatePen(UiTheme.ARGB(UiTheme.Blend("Muted", (c.UiLook = "close") ? "FFFFFF" : "Text", heat)), 1.4), cx := w/2, cy := h/2
			if (c.UiLook = "close")
				Gdip_DrawLines(G, pen, [[cx-5, cy-5], [cx+5, cy+5]]), Gdip_DrawLines(G, pen, [[cx+5, cy-5], [cx-5, cy+5]])
			else
				Gdip_DrawLines(G, pen, [[cx-5, cy+0.5], [cx+5, cy+0.5]])
			Gdip_DeletePen(pen), text := ""
		case "icon":
			if (hot || down)
				UiGui_Round(G, 0, (h - 22)//2, w, 22, 6, UiTheme.ARGB(down ? "Press" : "Hover"))
			ink := on ? (hot ? "Text" : "Muted") : "Off"
			if (text = "<" || text = ">")
			{
				k := (text = "<") ? 1 : -1, cx := (w-1)/2, cy := (h-1)/2, text := ""
				pen := Gdip_CreatePen(UiTheme.ARGB(!on ? "Off" : hot ? "ArrowHot" : "Arrow"), 1.8)
				Gdip_DrawLines(G, pen, [[cx+2*k, cy-4], [cx-2*k, cy], [cx+2*k, cy+4]]), Gdip_DeletePen(pen)
			}
			tx := 0, tw := w
		case "save": ; a floppy disk in the colours of the buttons
			UiGui_Disk(G, (w - 23)/2, (h - 23)/2, 22, UiTheme.ARGB(!on ? "Panel" : (hot || down) ? "ButtonHover" : "Button"), UiTheme.ARGB(!on ? "Off" : hot ? "KeyHot" : "Key")), text := ""
		case "primary":
			if (UiTheme.Suit && on)
				UiGui_Plate(G, 0, 0, w - 1, h - 1, 7, UiTheme.ARGB(UiTheme.Blend("Play", "FFFFFF", down ? 0 : 0.3 + 0.15*heat)), UiTheme.ARGB("Play"), UiTheme.ARGB("Accent"))
			else
				UiGui_Round(G, 0, 0, w, h, 9, UiTheme.ARGB(!on ? "Press" : down ? "PlayHover" : UiTheme.Blend("Play", "PlayHover", heat)))
			ink := on ? "OnPlay" : "Off"
			; a triangle, like on a play button
			UiGui_Triangle(G, 18, h/2, 13, UiTheme.ARGB(ink)), tx := 34, tw := w - 40
		case "segment": ; the page you are on is the disabled one
			UiGui_Round(G, 0, 0, w, h, 8, UiTheme.ARGB(on ? UiTheme.Blend("Panel", "Hover", heat) : "NavOn"), UiTheme.ARGB("Line"))
			ink := on ? "Muted" : "Text"
			if (UiTheme.Suit && !on)
				UiGui_Plate(G, 0, 0, w - 1, h - 1, 5, UiTheme.ARGB(UiTheme.Mix(UiTheme.Colors["Play"], "FFFFFF", 0.3)), UiTheme.ARGB("Play"), UiTheme.ARGB("Accent")), ink := "OnPlay"
		case "swatch":
			UiGui_Round(G, 0, 0, w, h, 8, UiTheme.ARGB(UiTheme.Chosen[c.UiColor]), UiTheme.ARGB(hot ? "Muted" : "Line")), text := ""
		default:
			UiGui_Round(G, 0, 0, w, h, Min(8, h/3), UiTheme.ARGB(!on ? "Panel" : down ? "ButtonHover" : UiTheme.Blend("Button", "ButtonHover", heat)), UiTheme.ARGB(UiTheme.Flat ? (on ? "Button" : "Line") : (hot && on) ? "Off" : "Line"))
			ink := on ? UiTheme.Blend("Key", "KeyHot", heat) : "Off"
	}
	Gdip_DeleteGraphics(G)
	if (text != "")
	{
		DllCall("SetTextColor", "Ptr", mdc, "UInt", UiTheme.BGR(ink))
		rc := Buffer(16), NumPut("Int", 0, "Int", 0, "Int", tw, "Int", h, rc)
		DllCall("DrawText", "Ptr", mdc, "Str", text, "Int", -1, "Ptr", rc, "UInt", flags | 0x400) ; measure
		th := NumGet(rc, 12, "Int"), ty := Max(0, (h - th)//2)
		NumPut("Int", tx, "Int", ty, "Int", tx + tw, "Int", h, rc)
		DllCall("DrawText", "Ptr", mdc, "Str", text, "Int", -1, "Ptr", rc, "UInt", flags)
	}
	SelectObject(mdc, of)
	BitBlt(hdc, 0, 0, w, h, mdc, 0, 0)
	SelectObject(mdc, ob), DeleteObject(hbm), DeleteDC(mdc)
	return 4 ; CDRF_SKIPDEFAULT
}

; a slider in the colours of the window: Windows draws its handle blue
UiGui_PaintSlider(c, lParam)
{
	P := A_PtrSize, stage := NumGet(lParam, 3*P, "UInt")
	if (stage = 1)
		return 0x20 ; tell about every part
	if (stage != 0x10001)
		return 0
	part := NumGet(lParam, 5*P + 16, "UPtr") ; 1 = ticks, 2 = handle, 3 = groove
	x := NumGet(lParam, 5*P, "Int"), y := NumGet(lParam, 5*P + 4, "Int"), w := NumGet(lParam, 5*P + 8, "Int") - x, h := NumGet(lParam, 5*P + 12, "Int") - y
	if (part = 2 || part = 3)
	{
		G := Gdip_GraphicsFromHDC(NumGet(lParam, 4*P, "Ptr")), Gdip_SetSmoothingMode(G, 4), on := c.Enabled
		if (part = 2)
			UiGui_RoundTo(G, x, y, w - 1, h - 1, 3, UiTheme.ARGB(on ? "Accent" : "Off"))
		else
			UiGui_RoundTo(G, x, y, w - 1, Max(3, h - 1), 2, UiTheme.ARGB("Border"))
		Gdip_DeleteGraphics(G)
	}
	return 4 ; drawn
}
