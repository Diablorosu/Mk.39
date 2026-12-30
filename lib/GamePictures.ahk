class GamePictures {
	static cuts := Map(), words := Map()
	static folder => A_WorkingDir "\dm_image_assets\own\"
	static Cut(name) {
		if !this.cuts.Has(name := StrLower(name))
			if (this.cuts[name] := made := this.Read(name ".png", name)) && this.Word(name).Length
				dm_Text.Needles[made] := Min(400, this.Limit(name))
		return this.cuts[name]
	}
	static Known(name) => this.Cut(name) || this.Word(name).Length
	static Word(name) {
		if !this.words.Has(name := StrLower(name)) {
			this.words[name] := sizes := []
			for more in ["", " small"]
				if (made := this.Read("words\" name more ".png", name))
					dm_Text.Needles[made] := this.Limit(name), sizes.Push(made)
		}
		return this.words[name]
	}
	static Read(file, name) {
		if (!FileExist(this.folder file) || (made := Gdip_CreateBitmapFromFile(this.folder file)) <= 0)
			return 0
		return (OwnPictures.Files[made] := name, made)
	}
	static Limit(name) => (SubStr(name, 1, 5) = "item ") ? 420 : (name ~= "^(yes|no|keep|feed|cancel|claimhive)$") ? 450 : 530
	static All() {
		all := Map(), all.CaseSense := false, all.Default := 0
		all["vbfield"] := places := Map(), places.CaseSense := false
		Loop Files this.folder "words\*.png" {
			name := SubStr(A_LoopFileName, 1, -4)
			if (name ~= " small$" || !this.Word(name).Length)
				continue
			made := this.Word(name)[1]
			if (SubStr(name, 1, 5) = "item ")
				all[key := RegExReplace(SubStr(name, 6), "[^A-Za-z0-9]")] := made, dm_Text.items[key] := made
			else if (SubStr(name, 1, 3) = "vb ")
				places[SubStr(name, 4)] := made
			else
				all[name] := made
		}
		Loop Files this.folder "*.png"
			if (made := this.Cut(name := SubStr(A_LoopFileName, 1, -4)))
				all[name] := made, (name ~= "i)^(makehoney|collectpollen|passnone|yes)$") && dm_Text.Needles[made] := 180
					, (name ~= "i)^pass(cooldown|full)$") && dm_Text.Needles[made] := 240, (name = "MMTitle") && dm_Text.Needles[made] := 300
					, (name = "vbattack") && dm_Text.Needles[made] := 420, (name ~= "i)^Chances\d$") && dm_Text.Needles[made] := 220
		all["saturator"] := this.Plain(0x00D8FF, 11, 13), all["saturatorWS"] := this.Plain(0x28F3F0, 11, 13)
		return all
	}
	static Plain(color, w, h) {
		made := Gdip_CreateBitmap(w, h), g := Gdip_GraphicsFromImage(made), Gdip_GraphicsClear(g, 0xFF000000 | color), Gdip_DeleteGraphics(g)
		return made
	}
	static Prize(tile) {
		static known := 0
		if !known {
			known := Map()
			Loop Files this.folder "prizes\*.png" {
				whole := Gdip_CreateBitmapFromFile(A_LoopFileFullPath)
				known[SubStr(A_LoopFileName, 1, -4)] := Gdip_CloneBitmapArea(whole, 10, 6, 28, 26), Gdip_DisposeImage(whole)
			}
		}
		for item, part in known
			if (dm_Seen(tile, part, , , , , , 20) = 1)
				return item
		return ""
	}
}
