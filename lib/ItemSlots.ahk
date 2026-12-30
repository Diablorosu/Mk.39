#Include "%A_LineFile%\..\Form.ahk"
class ItemSlots {
	__New(page, kind, count, w, order, icon, clear := (slot) => 0) {
		this.page := page, this.kind := kind, this.order := order, this.icon := icon, this.clear := clear
		this.adding := 0, this.at := 1, this.shown := []
		page.Only(() => !this.adding, Places)
		page.Only(() => this.adding, Choosing)
		Places() {
			step := w // count
			Loop count {
				slot := A_Index, x := (slot - 1) * step
				text := page.Label("", x, 34, step, "Center v" kind "Data" slot)
				picture := page.Put("Picture", x + (step - 44) // 2, 62, 44, 44, "BackgroundTrans 0xE v" kind "Item" slot "Picture")
				name := page.Label("", x, 116, step, "Center cMuted")
				button := page.Button(kind "Add" slot, "Add", x + (step - 64) // 2, 146, 64, 26, this.Press.Bind(this, slot))
				this.shown.Push({text: text, picture: picture, name: name, button: button})
				this.Draw(slot)
			}
		}
		Choosing() {
			this.picture := page.Put("Picture", 58, 44, 44, 44, "BackgroundTrans 0xE v" kind "Item")
			this.name := page.Label("", 10, 96, 140, "Center cMuted")
			page.Button(kind "Left", "<", 20, 54, 24, 24, () => this.Look(-1))
			page.Button(kind "Right", ">", 116, 54, 24, 24, () => this.Look(1))
			page.Label("Amount", 160, 36, 60)
			page.Put("Text", 222, 36, 50, 20, "0x201 Center"), page.made.Push(this.amount := page.window.Add("UpDown", "Range1-999 v" kind "Amount", 1))
			page.Label("Times", 160, 64, 60)
			page.Put("Text", 222, 64, 50, 20, "0x201 Center"), page.made.Push(this.times := page.window.Add("UpDown", "Range1-999 v" kind "Index", 1))
			this.always := page.Put("CheckBox", 160, 94, 110, 20, "v" kind "IndexOption", "Endlessly")
			this.always.OnEvent("Click", (*) => this.times.Enabled := !this.always.Value)
			page.Button(kind "AddSlot", "Add", 20, 146, 110, 26, () => this.Add())
			page.Button(kind "Back", "Back", 140, 146, 110, 26, () => this.Close())
		}
	}
	Setting(part, slot) => Form.Value(this.kind part slot)
	Draw(slot) {
		item := this.Setting("Item", slot), empty := (item = "None" || item = ""), times := this.Setting("Index", slot), here := this.shown[slot]
		here.text.Text := empty ? "" : this.Setting("Amount", slot) " x, " ((times = "Infinite") ? "always" : times " times")
		here.name.Text := empty ? "Empty" : ItemSlots.Words(item)
		here.picture.Value := (!empty && (image := this.icon.Call(item))) ? "HBITMAP:*" image : ""
		here.button.Text := empty ? "Add" : "Clear"
	}
	Press(slot) {
		item := this.Setting("Item", slot)
		if (item = "None" || item = "")
			return this.Open(slot)
		this.Fill(slot, "None", 0, 1)
		this.clear.Call(slot)
	}
	Open(slot) {
		this.adding := slot, this.amount.Value := Max(1, this.Setting("Amount", slot)), this.times.Value := 1, this.always.Value := 0, this.times.Enabled := true
		this.Look(0), this.page.Refresh(), this.page.window.Refresh()
	}
	Close() => (this.adding := 0, this.page.Refresh(), this.page.window.Refresh())
	Look(by) {
		this.at := Mod(this.at - 1 + by + this.order.Length, this.order.Length) + 1
		this.name.Text := ItemSlots.Words(this.order[this.at])
		this.picture.Value := (image := this.icon.Call(this.order[this.at])) ? "HBITMAP:*" image : ""
	}
	Add() {
		slot := this.adding
		this.Fill(slot, this.order[this.at], this.amount.Value, this.always.Value ? "Infinite" : this.times.Value)
		this.Close()
	}
	Fill(slot, item, amount, times) {
		for part, value in Map("Item", item, "Amount", amount, "Index", times)
			Form.Keep(this.kind part slot, value)
		this.Draw(slot)
	}
	static Words(item) => RegExReplace(item, "(?<=[a-z])(?=[A-Z])", " ")
}
