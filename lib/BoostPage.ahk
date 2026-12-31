#Include "%A_LineFile%\..\Form.ahk"
#Include "%A_LineFile%\..\ItemSlots.ahk"
#Include "%A_LineFile%\..\SideWindow.ahk"
class BoostPage {
	static ShrineItems := ["RedExtract", "BlueExtract", "BlueBerry", "Pineapple", "StrawBerry", "Sunflower", "Enzymes", "Oil", "Glue", "TropicalDrink", "Gumdrops", "MoonCharms"
		, "Glitter", "StarJelly", "PurplePotion", "CloudVial", "AntPass", "SoftWax", "HardWax", "SwirledWax", "CausticWax", "FieldDice", "SmoothDice", "LoadedDice", "Turpentine"]
	static Moments := ["Never", "Always", "At Hive", "Gathering", "Attacking", "Microconverter", "Whirligig", "Enzymes", "GatherStart", "Snowflake"]
	static Fixed := Map("Microconverter", "when the bag is full", "Whirligig", "to go back to the hive", "Enzymes", "while the balloon converts")
	__New(window, left, top, icon := (*) => 0, winter := () => false, boosted := false, field := () => Form.Value("FieldName1")) {
		this.window := window, this.winter := winter, this.boosted := boosted, this.field := field, this.sticker := Form.Value("StickerStackItem")
		page := this.form := Form(window, left, top)
		page.Card("Field boosters", 0, 0, 470, 132)
		page.Rank(["FieldBooster1", "FieldBooster2", "FieldBooster3"], ["Blue", "Red", "Mountain"], (place) => [12 + (place - 1) * 150, 36, 140])
		page.Label("Minutes between", 12, 68, 150), page.Scale("FieldBoosterMins", this.Steps(), 166, 68, 56)
		page.Check("BoostChaserCheck", "Gather in the boosted field", 12, 98, 218, (on) => on ? this.StopAuto() : 0)
		page.Button("BoostedFieldSelectButton", "Which fields", 236, 66, 104, 54, () => FieldWindow.Open(window))
		this.auto := page.Button("AutoFieldBoostButton", "", 350, 66, 108, 54, () => AutoBoostWindow.Open(window, this))
		this.ShowAuto()
		page.Card("Hotbar", 0, 142, 470, 230)
		Loop 6
			this.Slot(A_Index + 1, 174 - 142 + (A_Index - 1) * 32)
		page.Card("Wind Shrine", 480, 0, 370, 186)
		this.shrine := ItemSlots(page, "Shrine", 2, 370, BoostPage.ShrineItems, icon)
		page.Card("Stickers", 480, 196, 370, 176)
		stacking := () => Form.Value("StickerStackCheck"), selling := () => stacking() && InStr(Form.Value("StickerStackItem"), "Sticker")
		page.Check("StickerStackCheck", "Sticker Stack", 12, 34, 124)
		page.Turn("StickerStackItem", ["Tickets", "Sticker", "Sticker+Tickets"], 140, 36, 190, (item) => this.ItemChosen(item), stacking)
		page.Help("StickerStackItemHelp", "What to pay with", "Tickets: 25 tickets for each boost.`n`nSticker: always your first sticker. Without stickers the Sticker Stack is left out.`n`nSticker+Tickets: first all your stickers, then tickets.", 340, 34)
		page.Label("also", 32, 66, 36)
		for at, kind in ["Hive", "Cub", "Voucher"]
			page.Check("StickerStack" kind, (kind = "Voucher") ? "vouchers" : kind " skins", 68 + (at - 1) * 94, 64, 94, page.Ask("StickerStack" kind, "Sticker Stack", "The Sticker Stack will then use up your " ((kind = "Voucher") ? "vouchers" : kind " skins") " as well.`n`nAre you sure?"), selling)
		page.Help("StickerStackSkinsHelp", "Also use", "These go last, when no ordinary sticker is left: first hive skins, then cub skins, then vouchers. What isn't ticked is never used.`n`nThe macro doesn't know what cub skins and vouchers look like in the list yet, so it leaves them alone even when they are ticked.", 346, 64)
		page.Check("StickerStackMode", "Wait a fixed time:", 32, 94, 152, , stacking)
		page.Only(() => Form.Value("StickerStackMode"), () => (page.Digits("StickerStackTimer", 5, 186, 92, 60, , stacking, 86400, 900), page.Label("seconds", 252, 94, 70)))
		page.Only(() => !Form.Value("StickerStackMode"), () => page.Label("when the boost is over", 186, 94, 152, "cMuted"))
		page.Help("StickerStackModeHelp", "When to go again", "Normally the macro reads how long the boost lasts and goes back when it is over.`n`nWith a fixed time it goes back after that many seconds, from 900 (15 minutes) to 86400 (a day).`n`nWhen you switch the fixed time off, the visit that was already planned still comes at its old time.", 340, 92)
		page.Check("StickerPrinterCheck", "Sticker Printer", 12, 132, 130)
		page.Label("egg", 150, 134, 30), page.Turn("StickerPrinterEgg", ["Basic", "Silver", "Gold", "Diamond", "Mythic"], 180, 134, 150, , () => Form.Value("StickerPrinterCheck"))
		page.Refresh()
	}
	Steps() {
		list := []
		Loop 13
			list.Push((A_Index - 1) * 5)
		return list
	}
	Slot(slot, y) {
		page := this.form, chosen := () => Form.Value("HotbarWhile" slot)
		page.Label(slot, 12, y + 2, 16)
		page.Pick("HotbarWhile" slot, BoostPage.Moments, 32, y - 2, 136, (moment) => this.MomentChosen(slot, moment))
		page.Only(() => chosen() = "Never", () => page.Label("not used", 184, y + 2, 120, "cMuted"))
		page.Only(() => chosen() = "Glitter" || BoostPage.Fixed.Has(chosen()), () => this.moment%slot% := page.Label("", 184, y + 2, 270))
		page.Only(() => chosen() != "Never" && !BoostPage.Fixed.Has(chosen()), () => (page.Label("every", 184, y + 2, 38), page.Digits("HotbarTime" slot, 5, 224, y, 54, , , , 1), page.Label("seconds", 282, y + 2, 60)))
		page.Only(() => chosen() = "Snowflake", () => (page.Label("until", 344, y + 2, 36), page.Count("HotbarMax" slot, 1, 100, 382, y + 2, 50), page.Label("%", 434, y + 2, 16)))
		this.ShowMoment(slot)
	}
	MomentChosen(slot, moment) {
		if (moment = "Snowflake" && !this.winter.Call()) {
			MsgBox("Snowflakes can only be used while it is Beesmas.", "Hotbar", 0x1030 " T60 Owner" this.window.Hwnd)
			this.form.Set("HotbarWhile" slot, "Never")
		}
		this.ShowMoment(slot)
	}
	ShowMoment(slot) => this.moment%slot%.Text := this.boosted ? "in a boosted field" : BoostPage.Fixed.Get(Form.Value("HotbarWhile" slot), "")
	ItemChosen(item) {
		if (this.sticker = "Tickets" && item != "Tickets" && MsgBox("The Sticker Stack takes your stickers, valuable ones too. Give those to another account first.`n`nUse stickers?", "Sticker Stack", 0x1034 " T60 Owner" this.window.Hwnd) != "Yes")
			this.form.Set("StickerStackItem", item := "Tickets")
		this.sticker := item
	}
	StopAuto() {
		Form.Keep("AutoFieldBoostActive", 0), this.ShowAuto(), AutoBoostWindow.Update("AutoFieldBoostActive")
	}
	ShowAuto() => this.auto.Text := "Auto Field`nBoost: " (Form.Value("AutoFieldBoostActive") ? "on" : "off")
}
class FieldWindow extends SideWindow {
	static Groups := Map("Blue Booster", ["Blue Flower", "Bamboo", "Pine Tree", "Stump"], "Mountain Booster", ["Dandelion", "Sunflower", "Clover", "Spider", "Pineapple", "Cactus", "Pumpkin"]
		, "Red Booster", ["Mushroom", "Strawberry", "Rose", "Pepper"])
	static Open(owner) {
		page := this.Make(owner, "Boosted fields"), column := 0
		page.Label("Gather in these fields when they are boosted. Others are left alone.", 0, 0, 568)
		for booster, fields in FieldWindow.Groups {
			page.Card(booster, column++ * 190, 32, 180, 240)
			for at, field in fields
				page.Check(StrReplace(field, " ") "BoosterCheck", field, 12, 34 + (at - 1) * 28, 150)
			if (booster = "Blue Booster")
				page.Head("Coconut Dispenser", 0, 166, 180), page.Check("CoconutBoosterCheck", "Coconut", 12, 190, 150, (on) => this.Coconut(on))
		}
		this.Fit(590, UiGui.Cap + 292)
	}
	static Coconut(on) {
		if !(on && Form.Value("BoostChaserCheck"))
			return
		Form.SetAnywhere("CoconutDisCheck", 1)
		MsgBox("The Coconut Dispenser is now on too, on the Collect page: that is what boosts the Coconut field, every four hours.", "Coconut", 0x40000 " Owner" this.window.Hwnd)
	}
}
class AutoBoostWindow extends SideWindow {
	static Open(owner, boost) {
		page := this.Make(owner, "Auto Field Boost"), minutes := [], slots := ["None", 2, 3, 4, 5, 6, 7]
		Loop 15
			minutes.Push((A_Index + 15) / 2)
		for at, item in minutes
			minutes[at] := (item = Floor(item)) ? Integer(item) : Round(item, 1)
		page.Check("AutoFieldBoostActive", "Keep my field boosted. Now: " boost.field.Call(), 0, 0, 400, (on) => this.Switch(on, boost))
		page.Help("AFBHelp", "Auto Field Boost", "Boosts the field you gather in again and again, so that the boost doesn't end. It takes the free booster first, and otherwise dice and glitter in turn, so that they add up.`n`nIt doesn't build a boost up to x4 quickly: do that by hand first. Dice and glitter have to be on your hotbar, in the slots you choose here.`n`nIt pays most when the macro does little else than gather.", 530, 0)
		page.Label("Boost again every", 0, 34, 130), page.Pick("AutoFieldBoostRefresh", minutes, 134, 30, 80), page.Label("minutes", 218, 34, 70)
		page.Card("With", 0, 66, 270, 136)
		page.Card("Stop after", 280, 66, 270, 136)
		for at, kind in ["Dice", "Glitter"] {
			on := ((kind) => () => Form.Value("AFB" kind "Enable"))(kind), limited := ((kind) => () => Form.Value("AFB" kind "Enable") && Form.Value("AFB" kind "LimitEnable"))(kind)
			page.x := 0, y := 34 + (at - 1) * 32
			page.Check("AFB" kind "Enable", (kind = "Dice") ? "Field Dice" : "Glitter", 12, y, 100, ((kind, on) => on ? Form.Keep("AFB" kind "Used", 0) : 0).Bind(kind))
			page.Label("in slot", 118, y + 2, 46), page.Pick("AFB" kind "Hotbar", slots, 168, y - 2, 86, , on)
			page.x := 280
			page.Check("AFB" kind "LimitEnable", "", 12, y, 24, , on)
			page.Digits("AFB" kind "Limit", 6, 40, y - 2, 60, , limited), page.Label((kind = "Dice") ? "dice" : "glitter", 108, y + 2, 50)
			page.Button("AFB" kind "Reset", "From 0", 164, y - 2, 94, 26, ((kind, *) => Form.Keep("AFB" kind "Used", 0)).Bind(kind))
		}
		page.x := 0, page.Check("AFBFieldEnable", "The free booster of the field", 12, 98, 230)
		page.x := 280, page.Check("AFBHoursLimitEnable", "", 12, 98, 24)
		hours := page.Put("Edit", 40, 96, 60, 24, "Limit6 vAFBHoursLimit"), page.Label("hours of playing", 108, 100, 120)
		hours.OnEvent("Change", (*) => IsNumber(StrReplace(hours.Value, ",", ".")) ? Form.Keep("AFBHoursLimit", StrReplace(hours.Value, ",", ".")) : 0)
		page.Bind("AFBHoursLimit", hours, (value) => hours.Value := value, () => Form.Value("AFBHoursLimitEnable"))
		page.x := page.y := 0
		page.Label("Dice are rolled until the right field is boosted, which can take many. Without a limit it goes on until they are gone.", 0, 212, 550, "h40 cMuted")
		this.Fit(570, UiGui.Cap + 268)
	}
	static Switch(on, boost) {
		if on {
			if (MsgBox("The macro will use up the dice and glitter you chose here. Without a limit it goes on until nothing is left.`n`nIs everything set as you want it?", "Auto Field Boost", 0x40031 " Owner" this.window.Hwnd) != "OK")
				this.page.Set("AutoFieldBoostActive", 0)
			else
				Form.Keep("AFBDiceUsed", 0), Form.Keep("AFBGlitterUsed", 0), Form.SetAnywhere("BoostChaserCheck", 0)
		}
		boost.ShowAuto()
	}
}
