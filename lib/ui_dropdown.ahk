/*
Diablo Macro - smooth drop-down lists and small up/down buttons
Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.

The Windows controls stay in place and keep their values and events. Only their drawing is replaced, and the list opens as
a window of its own that fades and slides in, with a highlight that glides along with the mouse. Included by ui_theme.ahk.
*/

class UiDrop
{
	static Row := 28, Most := 10, Edge := 12 ; row height, rows shown at once, room for the shadow
	static Proc := 0, Controls := Map(), Open := 0, ClosedAt := 0, ClosedFor := 0

	static Attach(c)
	{
		if !this.Proc
			this.Proc := CallbackCreate(UiDrop_Message, "Fast", 6), OnMessage(0x20A, UiDrop_Wheel), OnMessage(0x201, UiDrop_Click), OnMessage(0x21, UiDrop_NoFocus)
		this.Controls[c.Hwnd] := {c: c, hot: 0, tracked: 0}
		DllCall("comctl32\SetWindowSubclass", "Ptr", c.Hwnd, "Ptr", this.Proc, "UPtr", 1, "UPtr", 0)
	}

	static Items(hwnd)
	{
		list := []
		Loop SendMessage(0x146, 0, 0, hwnd) ; CB_GETCOUNT
		{
			text := Buffer(2*SendMessage(0x149, A_Index-1, 0, hwnd) + 2, 0) ; CB_GETLBTEXTLEN
			SendMessage(0x148, A_Index-1, text, hwnd), list.Push(StrGet(text)) ; CB_GETLBTEXT
		}
		return list
	}

	static Show(hwnd)
	{
		this.Close(1)
		if ((hwnd = this.ClosedFor) && (A_TickCount - this.ClosedAt < 200)) ; the click that closed it
			return
		items := this.Items(hwnd)
		if (items.Length = 0)
			return
		rc := Buffer(16), DllCall("GetWindowRect", "Ptr", hwnd, "Ptr", rc)
		x := NumGet(rc, 0, "Int"), y := NumGet(rc, 4, "Int"), w := NumGet(rc, 8, "Int") - x, bottom := NumGet(rc, 12, "Int")
		for text in items ; long names get the room they need
			w := Max(w, UiGui_TextWidth(text, "Segoe UI", 13) + 34)
		rows := Min(items.Length, this.Most), h := rows*this.Row + 8
		mi := Buffer(40, 0), NumPut("UInt", 40, mi), DllCall("GetMonitorInfo", "Ptr", DllCall("MonitorFromWindow", "Ptr", hwnd, "UInt", 2, "Ptr"), "Ptr", mi)
		up := (bottom + 4 + h > NumGet(mi, 32, "Int")) && (y - 4 - h > NumGet(mi, 24, "Int"))
		selected := SendMessage(0x147, 0, 0, hwnd) << 32 >> 32 ; CB_GETCURSEL, -1 if there is none
		root := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
		g := Gui("-Caption +ToolWindow +AlwaysOnTop -DPIScale +E0x8080000 +Owner" root) ; layered, never takes the focus
		o := {gui: g, hwnd: g.Hwnd, ctl: hwnd, root: root, items: items, sel: selected, hover: Max(selected, 0), w: w, h: h, rows: rows, up: up
			, x: x, y: up ? y - 4 - h : bottom + 4, cx: x, cy: y, start: A_TickCount, closing: 0, drawn: ""
			, top: 0.0, mx: -1, my: -1, down: GetKeyState("LButton", "P")}
		o.goal := Max(0, Min(items.Length - rows, o.hover - rows//2)), o.top := o.goal + 0.0, o.bar := o.hover + 0.0
		this.W := w + 2*this.Edge, this.H := h + 2*this.Edge
		o.hbm := CreateDIBSection(this.W, this.H), o.dc := CreateCompatibleDC(), o.old := SelectObject(o.dc, o.hbm)
		this.Open := o
		DllCall("ShowWindow", "Ptr", g.Hwnd, "Int", 8) ; SW_SHOWNA
		this.Draw(o, 0.0), UiTick.Set(UiDrop_Tick, 10)
		DllCall("InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 0)
	}

	; now: without fading out
	static Close(now := 0)
	{
		if !(o := this.Open)
			return
		if (!now && !o.closing)
		{
			o.closing := A_TickCount, this.ClosedAt := A_TickCount, this.ClosedFor := o.ctl
			return
		}
		if !now
			return
		this.Open := 0, UiTick.Set(UiDrop_Tick, 0)
		SelectObject(o.dc, o.old), DeleteObject(o.hbm), DeleteDC(o.dc), o.gui.Destroy()
		; paint what was under it
		if DllCall("IsWindow", "Ptr", o.root)
		{
			rc := Buffer(16), NumPut("Int", o.x - this.Edge, "Int", o.y - this.Edge, "Int", o.x + o.w + this.Edge, "Int", o.y + o.h + this.Edge, rc)
			DllCall("MapWindowPoints", "Ptr", 0, "Ptr", o.root, "Ptr", rc, "UInt", 2), DllCall("RedrawWindow", "Ptr", o.root, "Ptr", rc, "Ptr", 0, "UInt", 0x85)
			DllCall("InvalidateRect", "Ptr", o.ctl, "Ptr", 0, "Int", 0)
		}
	}

	static Choose(index)
	{
		if !(o := this.Open)
			return
		this.Close()
		if (index = o.sel || index < 0 || index >= o.items.Length)
			return
		SendMessage(0x14E, index, 0, o.ctl) ; CB_SETCURSEL
		; tell the window, as Windows does when a person picks something
		PostMessage(0x111, (1 << 16) | (DllCall("GetDlgCtrlID", "Ptr", o.ctl) & 0xFFFF), o.ctl, , DllCall("GetParent", "Ptr", o.ctl, "Ptr"))
	}

	static Move(step)
	{
		o := this.Open, o.hover := Max(0, Min(o.items.Length - 1, o.hover + step))
		if (o.hover < o.goal)
			o.goal := o.hover
		else if (o.hover >= o.goal + o.rows)
			o.goal := o.hover - o.rows + 1
	}

	static Draw(o, shown)
	{
		e := this.Edge, row := this.Row, W := this.W, H := this.H, shift := Round((1 - shown)*8)*(o.up ? 1 : -1)
		part := 0.55 + 0.45*shown, ph := Round(o.h*part), py := e + (o.up ? o.h - ph : 0)
		G := Gdip_GraphicsFromHDC(o.dc), Gdip_GraphicsClear(G), Gdip_SetSmoothingMode(G, 4)
		Loop 6 ; soft shadow
			UiGui_RoundTo(G, e - A_Index, py - A_Index + 3, o.w + 2*A_Index, ph + 2*A_Index, 6 + A_Index, 0x0C000000)
		UiGui_RoundTo(G, e, py, o.w, ph, 6, UiTheme.ARGB("Menu"), UiTheme.ARGB("Line"))
		DllCall("gdiplus\GdipSetClipRect", "Ptr", G, "Float", e + 1, "Float", py + 4, "Float", o.w - 2, "Float", Max(1, ph - 8), "Int", 0)
		base := e + 4 - o.top*row
		if (o.hover >= 0)
			UiGui_RoundTo(G, e + 4, base + o.bar*row, o.w - 8, row, 4, UiTheme.ARGB("MenuHot"))
		DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", G, "Int", 3)
		first := Max(0, Floor(o.top)), scroll := o.items.Length > o.rows
		Loop Min(o.rows + 1, o.items.Length - first)
		{
			i := first + A_Index - 1
			UiGui_String(G, o.items[i+1], e + 14, base + i*row, o.w - (scroll ? 34 : 24), row, UiTheme.ARGB((i = o.sel) ? "Accent" : (i = o.hover) ? "MenuHotText" : "Text"))
		}
		if scroll
		{
			track := o.h - 12, size := Max(24, track*o.rows/o.items.Length)
			UiGui_RoundTo(G, e + o.w - 9, e + 6 + (track - size)*o.top/(o.items.Length - o.rows), 5, size, 2.5, UiTheme.ARGB("Off"))
		}
		DllCall("gdiplus\GdipResetClip", "Ptr", G), Gdip_DeleteGraphics(G)
		pos := Buffer(8), NumPut("Int", o.x - e, "Int", o.y - e + shift, pos), size := Buffer(8), NumPut("Int", W, "Int", H, size), zero := Buffer(8, 0)
		DllCall("UpdateLayeredWindow", "Ptr", o.hwnd, "Ptr", 0, "Ptr", pos, "Ptr", size, "Ptr", o.dc, "Ptr", zero, "UInt", 0
			, "UInt*", (Round(shown*255) << 16) | 0x1000000, "UInt", 2)
	}
}

; runs every 10 ms while a list is open
UiDrop_Tick()
{
	static busy := 0
	if (busy || !(o := UiDrop.Open))
		return
	busy := 1
	try
	{
		if (!WinExist("ahk_id " o.ctl) || !DllCall("IsWindowVisible", "Ptr", o.ctl) || !DllCall("IsWindowEnabled", "Ptr", o.ctl))
			return UiDrop.Close(1)
		rc := Buffer(16), DllCall("GetWindowRect", "Ptr", o.ctl, "Ptr", rc)
		if (NumGet(rc, 0, "Int") != o.cx || NumGet(rc, 4, "Int") != o.cy) ; the window moved
			return UiDrop.Close(1)
		if ((front := DllCall("GetForegroundWindow", "Ptr")) != o.root && front != o.hwnd)
			UiDrop.Close()

		pt := Buffer(8), DllCall("GetCursorPos", "Ptr", pt), mx := NumGet(pt, 0, "Int"), my := NumGet(pt, 4, "Int")
		inside := (mx >= o.x && mx < o.x + o.w && my >= o.y && my < o.y + o.h)
		down := GetKeyState("LButton", "P")
		if !o.closing
		{
			; the mouse only takes over from the keyboard when it moves
			row := inside ? Floor((my - o.y - 4)/UiDrop.Row + o.top) : -1, row := (row >= 0 && row < o.items.Length) ? row : -1
			if (row >= 0 && (mx != o.mx || my != o.my || o.top != o.goal))
				o.hover := row
			o.mx := mx, o.my := my
			if (down && !o.down)
			{
				if (!inside && DllCall("WindowFromPoint", "Int64", NumGet(pt, 0, "Int64"), "Ptr") != o.ctl)
					UiDrop.Close()
			}
			o.down := down
		}

		; glide towards where things should be
		o.top += (Abs(o.goal - o.top) < 0.01) ? o.goal - o.top : (o.goal - o.top)*0.28
		o.bar += (Abs(o.hover - o.bar) < 0.01) ? o.hover - o.bar : (o.hover - o.bar)*0.38
		t := o.closing ? 1 - (A_TickCount - o.closing)/100 : Min(1, (A_TickCount - o.start)/150)
		if (t <= 0)
			return UiDrop.Close(1)
		shown := o.closing ? t : 1 - (1 - t)**3
		if (o.drawn != (key := Round(shown, 3) "|" Round(o.top, 3) "|" Round(o.bar, 3) "|" o.hover))
			o.drawn := key, UiDrop.Draw(o, shown)
	}
	finally
		busy := 0
}

; a click in the open list, however short
UiDrop_Click(wParam, lParam, msg, hwnd)
{
	if (!(o := UiDrop.Open) || hwnd != o.hwnd)
		return
	row := Floor(((lParam << 32 >> 48) - UiDrop.Edge - 4)/UiDrop.Row + o.top)
	if (!o.closing && row >= 0 && row < o.items.Length)
		UiDrop.Choose(row)
	return 0
}
; WM_MOUSEACTIVATE: the window with the list keeps the focus
UiDrop_NoFocus(wParam, lParam, msg, hwnd)
{
	if (UiDrop.Open && hwnd = UiDrop.Open.hwnd)
		return 3
}
; mouse wheel over an open list
UiDrop_Wheel(wParam, lParam, msg, hwnd)
{
	if !(o := UiDrop.Open)
		return
	step := (wParam << 32 >> 48) > 0 ? -3 : 3
	o.goal := Max(0, Min(o.items.Length - o.rows, o.goal + step))
	return 0
}

; "Fast": it runs inside whatever the script is doing, so a busy script can't refuse to draw. It must not change thread settings
UiDrop_Message(hwnd, msg, wParam, lParam, id, ref)
{
	next() => DllCall("comctl32\DefSubclassProc", "Ptr", hwnd, "UInt", msg, "Ptr", wParam, "Ptr", lParam, "Ptr")
	redraw() => DllCall("InvalidateRect", "Ptr", hwnd, "Ptr", 0, "Int", 0)
	if !UiDrop.Controls.Has(hwnd)
		return next()
	k := UiDrop.Controls[hwnd], list := (k.c.UiKind = "ddl"), open := list && UiDrop.Open && (UiDrop.Open.ctl = hwnd) && !UiDrop.Open.closing
	switch msg
	{
		case 0x0F: ; WM_PAINT
			ps := Buffer(72, 0), hdc := DllCall("BeginPaint", "Ptr", hwnd, "Ptr", ps, "Ptr")
			try list ? UiDrop_Face(k, hdc, open) : UiDrop_Spin(k, hdc)
			DllCall("EndPaint", "Ptr", hwnd, "Ptr", ps)
			return 0
		case 0x14: ; WM_ERASEBKGND
			return 1
		case 0x82: ; WM_NCDESTROY
			UiDrop.Controls.Delete(hwnd), DllCall("comctl32\RemoveWindowSubclass", "Ptr", hwnd, "Ptr", UiDrop.Proc, "UPtr", 1)
			return next()
		case 0x200: ; WM_MOUSEMOVE
			if !k.hot
			{
				k.hot := 1, tme := Buffer(8 + 2*A_PtrSize, 0), NumPut("UInt", tme.Size, "UInt", 2, "Ptr", hwnd, tme)
				DllCall("TrackMouseEvent", "Ptr", tme), redraw()
			}
			if !list
				redraw()
		case 0x2A3: ; WM_MOUSELEAVE
			k.hot := 0, redraw()
	}
	if !list
	{
		r := next()
		if (msg = 0x201 || msg = 0x202 || msg = 0x0A)
			redraw()
		; the number beside it is written over the old one unless what is behind it is painted first
		if ((msg = 0x201 || msg = 0x113 || msg = 0x467 || msg = 0x471) && (label := SendMessage(0x46A, 0, 0, hwnd)) && WinGetClass(label) = "Static") ; UDM_GETBUDDY
		{
			rc := Buffer(16), DllCall("GetWindowRect", "Ptr", label, "Ptr", rc)
			parent := DllCall("GetParent", "Ptr", hwnd, "Ptr"), DllCall("MapWindowPoints", "Ptr", 0, "Ptr", parent, "Ptr", rc, "UInt", 2)
			DllCall("RedrawWindow", "Ptr", parent, "Ptr", rc, "Ptr", 0, "UInt", 0x85) ; erase, with the controls in it
		}
		return r
	}
	switch msg
	{
		case 0x201, 0x203: ; WM_LBUTTONDOWN, WM_LBUTTONDBLCLK
			DllCall("SetFocus", "Ptr", hwnd)
			open ? UiDrop.Close() : UiDrop.Show(hwnd)
			return 0
		case 0x202: ; WM_LBUTTONUP
			return 0
		case 0x20A: ; WM_MOUSEWHEEL
			if open
				return UiDrop_Wheel(wParam, lParam, msg, hwnd)
		case 0x87: ; WM_GETDLGCODE: arrows and letters, and Enter and Esc while the list is open
			return open ? 0x85 : 0x81
		case 0x100, 0x104: ; WM_KEYDOWN, WM_SYSKEYDOWN
			if open
			{
				switch wParam
				{
					case 0x26: UiDrop.Move(-1)
					case 0x28: UiDrop.Move(1)
					case 0x21: UiDrop.Move(-UiDrop.Most)
					case 0x22: UiDrop.Move(UiDrop.Most)
					case 0x24: UiDrop.Move(-9999)
					case 0x23: UiDrop.Move(9999)
					case 0x0D: UiDrop.Choose(UiDrop.Open.hover)
					case 0x1B, 0x73, 0x09: UiDrop.Close()
					default: return next()
				}
				return 0
			}
			if (wParam = 0x73 || wParam = 0x20 || (msg = 0x104 && (wParam = 0x28 || wParam = 0x26))) ; F4, space, Alt+arrow
			{
				UiDrop.Show(hwnd)
				return 0
			}
		case 0x102: ; WM_CHAR: next item that starts with it
			if open
			{
				o := UiDrop.Open
				Loop o.items.Length
					if (SubStr(o.items[(n := Mod(o.hover + A_Index, o.items.Length)) + 1], 1, 1) = Chr(wParam))
					{
						UiDrop.Move(n - o.hover)
						break
					}
				return 0
			}
			if (wParam = 0x20)
				return 0
		case 0x14F: ; CB_SHOWDROPDOWN
			wParam ? UiDrop.Show(hwnd) : open ? UiDrop.Close() : 0
			return 1
		case 0x08: ; WM_KILLFOCUS
			if open
				UiDrop.Close()
	}
	r := next()
	switch msg
	{
		case 0x07, 0x08, 0x0A, 0x0C, 0x30, 0x100, 0x102, 0x14D, 0x14E: redraw() ; focus, enabled, text, font, keys and a new selection
	}
	return r
}

; picture of the window behind the control, to draw on
UiDrop_Canvas(k, hdc, &w, &h, &hbm, &ob)
{
	rc := UiGui_Client(k.c.Hwnd), w := NumGet(rc, 8, "Int"), h := NumGet(rc, 12, "Int")
	mdc := CreateCompatibleDC(hdc), hbm := CreateDIBSection(w, h, mdc), ob := SelectObject(mdc, hbm)
	if (UiGui.Windows.Has(p := k.c.Gui.Hwnd) && UiGui.Windows[p].Drawn())
		pt := Buffer(8, 0), DllCall("MapWindowPoints", "Ptr", k.c.Hwnd, "Ptr", p, "Ptr", pt, "UInt", 1)
			, BitBlt(mdc, 0, 0, w, h, UiGui.Windows[p].ui.dc, NumGet(pt, 0, "Int"), NumGet(pt, 4, "Int"))
	return mdc
}
UiDrop_Chevron(G, cx, cy, size, up, ink)
{
	d := up ? -1 : 1, pen := Gdip_CreatePen(UiTheme.ARGB(ink), 1.8)
	Gdip_DrawLines(G, pen, [[cx - size, cy - d*size/2], [cx, cy + d*size/2], [cx + size, cy - d*size/2]]), Gdip_DeletePen(pen)
}
; the closed list
UiDrop_Face(k, hdc, open)
{
	c := k.c, on := c.Enabled, hot := on && (k.hot || open), mdc := UiDrop_Canvas(k, hdc, &w, &h, &hbm, &ob)
	G := Gdip_GraphicsFromHDC(mdc), Gdip_SetSmoothingMode(G, 4)
	focus := on && (DllCall("GetFocus", "Ptr") = c.Hwnd)
	UiGui_RoundTo(G, 0, 0, w, h, 5, UiTheme.ARGB(!on ? "Panel" : hot ? "FieldHot" : "Field"), UiTheme.ARGB((open || focus) ? "Accent" : "Line"))
	UiDrop_Chevron(G, w - 13, h/2, 4, open, !on ? "Off" : hot ? "ArrowHot" : "Arrow"), Gdip_DeleteGraphics(G)
	DllCall("SetBkMode", "Ptr", mdc, "Int", 1)
	UiGui_Text(mdc, c.Text, 9, 0, w - 32, h - 1, "Segoe UI", 13, 400, on ? "Text" : "Off", 0x8024) ; one line, centred, "..." if too long
	BitBlt(hdc, 0, 0, w, h, mdc, 0, 0), SelectObject(mdc, ob), DeleteObject(hbm), DeleteDC(mdc)
}
; the small up and down buttons
UiDrop_Spin(k, hdc)
{
	c := k.c, on := c.Enabled, mdc := UiDrop_Canvas(k, hdc, &w, &h, &hbm, &ob)
	G := Gdip_GraphicsFromHDC(mdc), Gdip_SetSmoothingMode(G, 4), half := h/2
	UiGui_RoundTo(G, 0, 0, w, h, 4, UiTheme.ARGB(on ? "Field" : "Panel"), UiTheme.ARGB("Line"))
	pt := Buffer(8), DllCall("GetCursorPos", "Ptr", pt), DllCall("ScreenToClient", "Ptr", c.Hwnd, "Ptr", pt), my := NumGet(pt, 4, "Int")
	over := (on && k.hot) ? ((my < half) ? 1 : 2) : 0
	if over
		UiGui_RoundTo(G, 1, (over = 1) ? 1 : half, w - 2, half - 1, 3, UiTheme.ARGB(GetKeyState("LButton", "P") ? "ButtonHover" : "FieldHot"))
	UiDrop_Chevron(G, w/2 - 0.5, half/2, 3, 1, !on ? "Off" : (over = 1) ? "ArrowHot" : "Arrow")
	UiDrop_Chevron(G, w/2 - 0.5, h - half/2 - 1, 3, 0, !on ? "Off" : (over = 2) ? "ArrowHot" : "Arrow")
	Gdip_DeleteGraphics(G)
	BitBlt(hdc, 0, 0, w, h, mdc, 0, 0), SelectObject(mdc, ob), DeleteObject(hbm), DeleteDC(mdc)
}

; UiGui_Round without the limit of the current look
UiGui_RoundTo(G, x, y, w, h, r, fill := 0, border := 0)
{
	was := UiTheme.Radius, UiTheme.Radius := 99
	UiGui_Round(G, x, y, w, h, r, fill, border), UiTheme.Radius := was
}
; text on a see-through picture, which the GDI functions can't do
UiGui_String(G, text, x, y, w, h, argb)
{
	static font := 0, fmt := 0
	if !font
	{
		DllCall("gdiplus\GdipNewPrivateFontCollection", "Ptr*", &own := 0)
		DllCall("gdiplus\GdipPrivateAddFontFile", "Ptr", own, "WStr", A_LineFile "\..\..\dm_image_assets\fonts\text.ttf")
		if DllCall("gdiplus\GdipCreateFontFamilyFromName", "WStr", UiTheme.Font, "Ptr", (UiTheme.Font = "Mk39 Text") ? own : 0, "Ptr*", &family := 0)
			DllCall("gdiplus\GdipGetGenericFontFamilySansSerif", "Ptr*", &family)
		DllCall("gdiplus\GdipCreateFont", "Ptr", family, "Float", Round(13*UiTheme.FontScale), "Int", 0, "Int", 2, "Ptr*", &font)
		DllCall("gdiplus\GdipCreateStringFormat", "Int", 0x1000, "Int", 0, "Ptr*", &fmt)
		DllCall("gdiplus\GdipSetStringFormatLineAlign", "Ptr", fmt, "Int", 1), DllCall("gdiplus\GdipSetStringFormatTrimming", "Ptr", fmt, "Int", 3)
	}
	rc := Buffer(16), NumPut("Float", x, "Float", y, "Float", w, "Float", h, rc), b := Gdip_BrushCreateSolid(argb)
	DllCall("gdiplus\GdipDrawString", "Ptr", G, "WStr", text, "Int", -1, "Ptr", font, "Ptr", rc, "Ptr", fmt, "Ptr", b), Gdip_DeleteBrush(b)
}
