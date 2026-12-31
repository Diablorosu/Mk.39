#Include "%A_LineFile%\..\Form.ahk"
class SideWindow {
	static window := 0, page := 0, opened := Map()
	static Make(owner, title) {
		this.Close()
		w := this.window := UiGui("+AlwaysOnTop -MinimizeBox +Owner" owner.Hwnd, title)
		w.OnEvent("Close", (*) => this.Close())
		SideWindow.opened[this.Prototype.__Class] := this
		return this.page := Form(w, 10, UiGui.Cap + 10, true)
	}
	static Fit(w, h) => (this.page.Refresh(), this.window.Show("w" w / this.window.ui.S " h" h / this.window.ui.S))
	static Update(name) {
		for , one in SideWindow.opened
			if (one.window && one.page.views.Has(name))
				one.page.views[name](Form.Value(name)), one.page.Refresh()
	}
	static CloseAll() {
		for , one in SideWindow.opened
			one.Close()
	}
	static Close() {
		if this.window
			this.window.Destroy(), this.window := this.page := 0
	}
}
