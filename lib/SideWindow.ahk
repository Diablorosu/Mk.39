#Include "%A_LineFile%\..\Form.ahk"
class SideWindow {
	static window := 0, page := 0
	static Make(owner, title) {
		this.Close()
		w := this.window := UiGui("+AlwaysOnTop -MinimizeBox +Owner" owner.Hwnd, title)
		w.OnEvent("Close", (*) => this.Close())
		return this.page := Form(w, 10, UiGui.Cap + 10, true)
	}
	static Fit(w, h) => (this.page.Refresh(), this.window.Show("w" w / this.window.ui.S " h" h / this.window.ui.S))
	static Update(name) => (this.window && this.page.views.Has(name)) ? (this.page.views[name](Form.Value(name)), this.page.Refresh()) : 0
	static Close() {
		if this.window
			this.window.Destroy(), this.window := this.page := 0
	}
}
