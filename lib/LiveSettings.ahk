; The settings file as the helper scripts see it: read again whenever somebody wrote it, and changed one setting at a time.
#Include "%A_LineFile%\..\SettingRules.ahk"
#Include "%A_LineFile%\..\Signals.ahk"

class LiveSettings {
	static file := "settings\dm_config.ini", all := Map(), stamp := ""

	static Again() => this.stamp := ""
	; returns whether the file was read now. The time of a file has whole seconds: one of the last three may have been written again since
	static Read() {
		written := FileExist(this.file) ? FileGetTime(this.file) : ""
		if (written = "" || (written = this.stamp && DateDiff(A_Now, written, "Seconds") > 3))
			return false
		fresh := Map(), fresh.CaseSense := false
		for line in StrSplit(FileRead(this.file), "`n", "`r `t")
			if (at := InStr(line, "=")) && !(SubStr(line, 1, 1) ~= "[\[;]")
				fresh[SubStr(line, 1, at - 1)] := SettingFile.Value(SubStr(line, at + 1))
		this.all := fresh, this.stamp := written
		return true
	}
	static Get(name, otherwise := "") => this.all.Get(name, otherwise)

	; stores one setting and tells the macro, which reads the new value from the file
	static Change(name, value) {
		found := SettingRules.Find(name)
		IniWrite(value, this.file, found ? found.part : "Settings", found ? found.name : name), this.all[name] := value
		Signals.Say(Signals.main, found ? found.name : name, Signals.changed)
	}
}
