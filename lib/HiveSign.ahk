class HiveSign {
	__New() {
		dm_GamePlace()
		this.x := windowX + windowWidth // 2 - 200, this.y := windowY + dm_GameTop() + 36
		this.view := dm_Picture(this.x, this.y, windowWidth // 2 + 200, windowY + windowHeight - this.y)
		this.e := this.view.Find(bitmaps["e_button"], this.x, this.y, 400, 120, 30)
	}
	Balloon => this.view.Find(bitmaps["hiveballoon"], windowX + windowWidth - 200, windowY + windowHeight - 400, 200, 400, 40, 3)
	Start() {
		if !(this.view.Find(bitmaps["makehoney"], this.x, this.y, 400, 120, 2, 2) || (this.e && dm_HiveWords("Make Honey")))
			return
		dm_SendInput "{" SC_E " down}"
		Sleep 100
		dm_SendInput "{" SC_E " up}"
	}
}
