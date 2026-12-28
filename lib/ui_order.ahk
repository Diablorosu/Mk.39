/*
Diablo Macro - a list whose rows are dragged into order
Copyright (C) 2026 D. New code, not part of Natro Macro. Licensed under the GNU GPL v3 or later, see LICENSE.md.

UiOrder(ctrl, moved, ticked) turns a text control into the list. Set() gives it its rows: [{key, text, note, on, tick}]. With ticked every row has
a tick box, and a click on it calls ticked(key, on). While a row is dragged the others
glide out of its way, and when it is let go moved(key, after) is called, after being the key of the row above it or "" at the top.
*/

class UiOrder
{
	static Row := 30, Box := 26, Lists := Map(), Proc := 0

	__New(c, moved, ticked := 0)
	{
		if !UiOrder.Proc
			UiOrder.Proc := CallbackCreate(UiOrder_Message, "Fast", 6), OnMessage(0x20A, UiOrder_Wheel)
		c.UiKind := "order", this.c := c, this.Moved := moved, this.Ticked := ticked, this.rows := [], this.drag := 0, this.hot := 0
		this.top := 0.0, this.goal := 0.0, this.grab := 0, this.my := 0, this.tracked := 0, this.bar := 0, this.Tick := ObjBindMethod(this, "Step")
		UiOrder.Lists[c.Hwnd] := this
		DllCall("comctl32\SetWindowSubclass", "Ptr", c.Hwnd, "Ptr", UiOrder.Proc, "UPtr", 1, "UPtr", 0)
	}

	Height => NumGet(UiGui_Client(this.c.Hwnd), 12, "Int")
	Most => Max(0, this.rows.Length*UiOrder.Row - this.Height)

	; new rows. What is being dragged stays in the hand, the list is given again afterwards
	Set(rows)
	{
		if this.drag
			return
		at := Map()
		for r in this.rows
			at[r.key] := r.y
		for i, r in rows
			r.y := at.Has(r.key) ? at[r.key] : (i-1)*UiOrder.Row + 0.0
		this.rows := rows, this.goal := Min(this.goal, this.Most), this.Run()
	}
	Run() => UiTick.Set(this.Tick, 10)
	; the bar at the right side: its height, and the list follows it
	Tall => Max(30, this.Height**2/(this.rows.Length*UiOrder.Row))
	BarTo(y) => (this.goal := Max(0, Min(this.Most, (y - this.bar)*this.Most/(this.Height - this.Tall))), this.top := this.goal + 0.0, this.Redraw())
	Redraw() => DllCall("InvalidateRect", "Ptr", this.c.Hwnd, "Ptr", 0, "Int", 0)
	At(y) => ((i := Floor((y + this.top)/UiOrder.Row) + 1) >= 1 && i <= this.rows.Length) ? i : 0

	Down(x, y)
	{
		if (this.Most > 0 && x >= NumGet(UiGui_Client(this.c.Hwnd), 8, "Int") - 12)
		{
			at := (this.Height - this.Tall)*this.top/this.Most
			this.bar := (y >= at && y <= at + this.Tall) ? Max(1, y - at) : this.Tall/2
			DllCall("SetCapture", "Ptr", this.c.Hwnd), this.BarTo(y)
			return
		}
		if !(i := this.At(y))
			return
		if (this.Ticked && x >= UiOrder.Box - 3 && x < UiOrder.Box + 18)
		{
			r := this.rows[i], r.tick := !r.tick, this.Redraw(), UiTick.Set(this.Ticked.Bind(r.key, r.tick), -1)
			return
		}
		this.drag := this.rows[i], this.grab := y + this.top - this.drag.y, this.my := y, this.was := i
		DllCall("SetCapture", "Ptr", this.c.Hwnd), this.Run()
	}
	Up()
	{
		if this.bar
			return (this.bar := 0, DllCall("ReleaseCapture"), this.Redraw())
		if !(r := this.drag)
			return
		this.drag := 0, DllCall("ReleaseCapture"), this.Run()
		for i, row in this.rows
			if (row = r && i != this.was)
				UiTick.Set(this.Moved.Bind(r.key, (i > 1) ? this.rows[i-1].key : ""), -1)
	}
	; one step of the movement, every 10 ms until everything is where it belongs
	Step()
	{
		static busy := 0
		if (busy || !DllCall("IsWindow", "Ptr", this.c.Hwnd))
			return busy ? 0 : UiTick.Set(this.Tick, 0)
		busy := 1, size := UiOrder.Row, moving := 0
		if (r := this.drag)
		{
			h := this.Height, before := r.y "|" this.goal
			if (this.my < size && this.goal > 0) ; at the edge the list moves on
				this.goal := Max(0, this.goal - 4)
			else if (this.my > h - size && this.goal < this.Most)
				this.goal := Min(this.Most, this.goal + 4)
			r.y := Max(0.0, Min((this.rows.Length-1)*size + 0.0, this.my + this.top - this.grab))
			if (before != r.y "|" this.goal) ; the hand is still: nothing to do until it moves
				moving := 1
			to := Round(r.y/size) + 1
			for i, row in this.rows
				if (row = r && i != to)
				{
					this.rows.RemoveAt(i), this.rows.InsertAt(to, r)
					break
				}
		}
		this.top += (gap := this.goal - this.top)*0.3
		if (Abs(gap) < 0.5)
			this.top := this.goal + 0.0
		else
			moving := 1
		for i, row in this.rows
			if (row != r)
			{
				gap := (i-1)*size - row.y
				if (Abs(gap) < 0.5)
					row.y := (i-1)*size + 0.0
				else
					row.y += gap*0.3, moving := 1
			}
		if !moving
			UiTick.Set(this.Tick, 0)
		this.Redraw(), busy := 0
	}

	Paint(hdc)
	{
		mdc := UiDrop_Canvas(this, hdc, &w, &h, &hbm, &ob), size := UiOrder.Row
		G := Gdip_GraphicsFromHDC(mdc), Gdip_SetSmoothingMode(G, 4), DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", G, "Int", 3)
		scroll := this.Most > 0, wide := w - (scroll ? 12 : 1), place := 0
		for i, row in this.rows
		{
			row.place := row.on ? ++place : 0
			if (row != this.drag && row.y - this.top > -size && row.y - this.top < h)
				this.DrawRow(G, row, wide, i = this.hot && !this.drag)
		}
		if this.drag
			this.DrawRow(G, this.drag, wide, 2)
		if scroll
			UiGui_RoundTo(G, w - 7, (h - this.Tall)*this.top/this.Most, 5, this.Tall, 2.5, UiTheme.ARGB(this.bar ? "Accent" : "Off"))
		Gdip_DeleteGraphics(G)
		BitBlt(hdc, 0, 0, w, h, mdc, 0, 0), SelectObject(mdc, ob), DeleteObject(hbm), DeleteDC(mdc)
	}
	DrawRow(G, row, w, hot)
	{
		y := row.y - this.top, h := UiOrder.Row - 4
		if (hot = 2)
			Loop 4 ; soft shadow
				UiGui_RoundTo(G, 1 - A_Index, y + 2 - A_Index, w - 2 + 2*A_Index, h + 2*A_Index, 5 + A_Index, 0x14000000)
		UiGui_RoundTo(G, 0, y, w - 1, h - 1, 5, UiTheme.ARGB((hot = 2) ? "MenuHot" : hot ? "FieldHot" : "Field"), UiTheme.ARGB((hot = 2) ? "Accent" : "Line"))
		b := Gdip_BrushCreateSolid(UiTheme.ARGB(hot ? "Accent" : "Muted"))
		Loop 6 ; the grip
			Gdip_FillEllipse(G, b, 10 + 5*Mod(A_Index-1, 2), y + h/2 - 7 + 5*((A_Index-1)//2), 2.6, 2.6)
		Gdip_DeleteBrush(b)
		left := 50
		if this.Ticked
		{
			UiGui_RoundTo(G, UiOrder.Box, y + h/2 - 7.5, 14, 14, 3, UiTheme.ARGB(row.tick ? "Accent" : "Field"), UiTheme.ARGB(row.tick ? "Accent" : "Muted"))
			if row.tick
			{
				pen := Gdip_CreatePen(UiTheme.ARGB("OnAccent"), 1.8), top := y + h/2 - 7.5
				Gdip_DrawLine(G, pen, UiOrder.Box + 3.2, top + 7, UiOrder.Box + 6, top + 10), Gdip_DrawLine(G, pen, UiOrder.Box + 6, top + 10, UiOrder.Box + 11, top + 4)
				Gdip_DeletePen(pen)
			}
			left := 70
		}
		if row.place
			UiGui_String(G, row.place, left - 25, y, 30, h, UiTheme.ARGB("Accent"))
		room := row.note = "" ? 0 : UiGui_TextWidth(row.note, "Segoe UI", 13) + 18
		UiGui_String(G, row.text, left, y, w - left - 8 - room, h, UiTheme.ARGB(!row.on ? "Off" : (hot = 2) ? "MenuHotText" : "Text"))
		if room
			UiGui_String(G, row.note, w - room, y, room, h, UiTheme.ARGB(row.on ? "Muted" : "Off"))
	}
}
UiOrder_Wheel(wParam, lParam, msg, hwnd)
{
	pt := Buffer(8), DllCall("GetCursorPos", "Ptr", pt), over := DllCall("WindowFromPoint", "Int64", NumGet(pt, 0, "Int64"), "Ptr")
	if !UiOrder.Lists.Has(over)
		return
	o := UiOrder.Lists[over], o.goal := Max(0, Min(o.Most, o.goal - ((wParam << 32 >> 48) > 0 ? 3 : -3)*UiOrder.Row)), o.Run()
	return 0
}
; "Fast", like the drop-down lists: it runs inside whatever the script is doing
UiOrder_Message(hwnd, msg, wParam, lParam, id, ref)
{
	if !UiOrder.Lists.Has(hwnd)
		return DllCall("comctl32\DefSubclassProc", "Ptr", hwnd, "UInt", msg, "Ptr", wParam, "Ptr", lParam, "Ptr")
	o := UiOrder.Lists[hwnd], y := lParam << 32 >> 48, x := lParam << 48 >> 48
	switch msg
	{
		case 0x0F: ; WM_PAINT
			ps := Buffer(72, 0), hdc := DllCall("BeginPaint", "Ptr", hwnd, "Ptr", ps, "Ptr")
			try o.Paint(hdc)
			DllCall("EndPaint", "Ptr", hwnd, "Ptr", ps)
			return 0
		case 0x14: ; WM_ERASEBKGND
			return 1
		case 0x84: ; WM_NCHITTEST: a text lets the mouse through otherwise
			return 1
		case 0x20: ; WM_SETCURSOR
			DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32645, "Ptr")) ; up and down
			return 1
		case 0x201, 0x203: ; WM_LBUTTONDOWN, WM_LBUTTONDBLCLK
			o.Down(x, y)
			return 0
		case 0x200: ; WM_MOUSEMOVE
			if o.bar
				return (o.BarTo(y), 0)
			o.my := y, hot := o.At(y)
			if !o.tracked
				o.tracked := 1, tme := Buffer(8 + 2*A_PtrSize, 0), NumPut("UInt", tme.Size, "UInt", 2, "Ptr", hwnd, tme), DllCall("TrackMouseEvent", "Ptr", tme)
			if o.drag
				o.Run()
			if (hot != o.hot)
				o.hot := hot, o.Redraw()
			return 0
		case 0x2A3: ; WM_MOUSELEAVE
			o.tracked := 0, o.hot := 0, o.Redraw()
		case 0x202: ; WM_LBUTTONUP
			o.Up()
			return 0
		case 0x215: ; WM_CAPTURECHANGED: something else has taken the mouse
			o.Up()
		case 0x82: ; WM_NCDESTROY
			UiOrder.Lists.Delete(hwnd), DllCall("comctl32\RemoveWindowSubclass", "Ptr", hwnd, "Ptr", UiOrder.Proc, "UPtr", 1)
	}
	return DllCall("comctl32\DefSubclassProc", "Ptr", hwnd, "UInt", msg, "Ptr", wParam, "Ptr", lParam, "Ptr")
}
