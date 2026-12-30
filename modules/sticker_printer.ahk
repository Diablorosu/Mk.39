dm_StickerPrinter() {
	if !dm_ClaimStart("StickerPrinter")
		return
	Loop 2 {
		dm_updateAction("Collect"), dm_Reset(), dm_VisitNote("Sticker Printer", A_Index), dm_gotoCollect("stickerprinter")
		found := dm_imgSearch("e_button.png", 30, "high")[1] = 0
		if ((!found || dm_SignRed()) && dm_ClaimBlocked("StickerPrinter"))
			break
		if (found && !dm_WrongSign()) {
			dm_PressE()
			Sleep 500
			PrinterWindow.Print()
			break
		}
	}
	if StickerPrinterCheck
		dm_ClaimEnd("StickerPrinter")
}
