; The macro's settings: one file with parts, [Gather] for example, and lines Name=value.
#Include "%A_LineFile%\..\SettingDefaults.ahk"

; One settings file. parts: Map of part -> Map of name -> value, holding what is in use now
class SettingFile {
	; path: the file; parts: the defaults, which also say what belongs in it; keep: a pattern for other lines that must survive, with their part
	__New(path, parts, keep := "") {
		this.path := path, this.parts := parts, this.keep := keep, this.extra := Map()
	}

	; reads the file over the defaults and writes it back, so that new settings are in it too. fix(this) may correct values in between
	Open(fix := 0) {
		SettingFile.Protect(this.path)
		if FileExist(this.path)
			this.Read()
		if fix
			fix(this)
		this.Save()
		return this
	}

	Read() {
		here := ""
		for line in StrSplit(FileRead(this.path), "`n", "`r `t") {
			if RegExMatch(line, "^\[(.*)\]$", &name)
				here := name[1]
			else if (line != "" && SubStr(line, 1, 1) != ";" && (at := InStr(line, "=")))
				this.Take(here, SubStr(line, 1, at - 1), SubStr(line, at + 1), line)
		}
	}

	; a setting that moved to another part in a later Mark is still found, by its name
	Take(here, name, value, line) {
		part := (this.parts.Has(here) && this.parts[here].Has(name)) ? here : this.PartOf(name)
		if part
			this.parts[part][name] := SettingFile.Value(value)
		else if (this.keep && line ~= this.keep)
			this.extra[here] := this.extra.Get(here, "") line "`r`n"
	}

	PartOf(name) {
		for part, values in this.parts
			if values.Has(name)
				return part
		return ""
	}

	Get(name) => this.parts[this.PartOf(name)][name]
	Set(name, value) => this.parts[this.PartOf(name)][name] := value

	; changes one setting here and in the file
	Store(name, value) {
		part := this.PartOf(name)
		this.parts[part][name] := value
		IniWrite(value, this.path, part, name)
	}

	Save() {
		text := ""
		for part, values in this.parts {
			text .= "[" part "]`r`n"
			for name, value in values
				text .= name "=" value "`r`n"
			text .= this.extra.Get(part, "") "`r`n"
		}
		SettingFile.WriteSafely(this.path, text)
	}

	; whole numbers become numbers, everything else stays text
	static Value(text) => IsInteger(text) ? Integer(text) : text

	; makes the parts from the text in SettingDefaults.ahk
	static Defaults(text) {
		parts := Map(), parts.CaseSense := false
		for line in StrSplit(text, "`n", "`r `t") {
			if RegExMatch(line, "^\[(.*)\]$", &name) {
				values := parts[name[1]] := Map(), values.CaseSense := false
				continue
			}
			for one in StrSplit(line, " | ") {
				at := InStr(one, "="), name := SubStr(one, 1, at - 1), value := this.Value(SubStr(one, at + 1))
				if RegExMatch(name, "(.+)#(\d+)$", &many) {
					Loop many[2]
						values[many[1] A_Index] := value
				} else if name
					values[name] := value
			}
		}
		return parts
	}

	; ---- care for the file ----

	; before reading: a good file is copied to settings\backup, a damaged one (empty or with zeros, as after a power cut) is replaced by that copy
	static Protect(path) {
		if !FileExist(path)
			return
		SplitPath(path, &name, &folder)
		spare := folder "\backup\" name
		try {
			good := this.Sound(path)
			if (FileExist(spare) && this.Sound(spare) && (!good || FileGetSize(path) * 2 < FileGetSize(spare)))
				FileCopy(path, folder "\backup\damaged " name, true), FileCopy(spare, path, true)
			else if good
				DirCreate(folder "\backup"), FileCopy(path, spare, true)
		}
	}

	static Sound(path) {
		data := FileRead(path, "RAW")
		return data.Size > 0 && !DllCall("msvcrt\memchr", "Ptr", data, "Int", 0, "Ptr", data.Size, "CDecl Ptr")
	}

	; first writes a new file beside it, then swaps them: a crash or a full disk leaves the old one as it was
	static WriteSafely(path, text) {
		beside := path ".new", complete := false
		try {
			(file := FileOpen(beside, "w-d")).Write(text), file.Close()
			complete := FileGetSize(beside) >= StrPut(text, A_FileEncoding) - 1
			if complete
				FileMove(beside, path, true)
			else
				FileDelete(beside)
		} catch {
			if (complete || !FileExist(path)) ; the old file can't be swapped, for example because it is open somewhere
				(file := FileOpen(path, "w-d")).Write(text), file.Close()
		}
	}
}

; The three files of the macro. After Settings.Open(patterns): Settings.main, Settings.fields and Settings.planters
class Settings {
	; patterns: the names of the gather patterns there are
	static Open(patterns, folder := A_WorkingDir "\settings") {
		this.main := SettingFile(folder "\dm_config.ini", SettingFile.Defaults(SettingDefaults())
			, "^(PlanterPlaced[1-3]|PlanterPending|Where\w+)=.")
		this.fields := SettingFile(folder "\field_config.ini", this.FieldParts()), this.standard := this.FieldParts()
		this.planters := SettingFile(folder "\manual_planters.ini", this.PlanterParts())
		this.main.Open((file) => (this.CarryOver(file), 0))
		this.fields.Open(BlueFlowerPattern)
		this.CheckGathering(patterns)
		this.planters.Open()

		; until 1.27.5 Blue Flower came with a pattern that walks out of the field. Whoever still has that gets the new one
		BlueFlowerPattern(file) {
			field := file.parts["Blue Flower"]
			if (field["pattern"] = "CornerXSnake" && field["sprinkler"] = "Center" && !field["drift"])
				for name, value in Map("pattern", "Diamonds", "size", "S", "width", 3, "camera", "None", "turns", 1)
					field[name] := value
		}
	}

	; settings that didn't exist before Mark XXIII take over what their forerunners said
	static CarryOver(file) {
		if (file.Get("LogQuestCheck") = "")
			file.Set("LogQuestCheck", file.Get("BeesmasQuestCheck"))
		if (file.Get("QuestStuckMins") = "")
			file.Set("QuestStuckMins", file.Get("QuestTries") ? 10 : 0)
	}

	; settings can come from another Mark, with fields or patterns that aren't here
	static CheckGathering(patterns) {
		known := Map(), known.CaseSense := false
		for name in patterns
			known[name] := true
		Loop 3 {
			field := this.main.Get("FieldName" A_Index)
			if (field != "None" && !this.standard.Has(field))
				this.main.Set("FieldName" A_Index, field := (A_Index = 1) ? "Sunflower" : "None")
			if (field = "None" || known.Has(this.main.Get("FieldPattern" A_Index)))
				continue
			pattern := this.fields.parts[field]["pattern"]
			this.main.Set("FieldPattern" A_Index, known.Has(pattern) ? pattern : this.standard[field]["pattern"])
		}
	}

	static FieldParts() {
		static columns := ["pattern", "size", "width", "camera", "turns", "sprinkler", "distance", "invertLR"]
		parts := Map(), parts.CaseSense := false
		for line in StrSplit(FieldDefaults(), "`n", "`r `t") {
			row := StrSplit(line, ": "), values := FieldShared()
			for place, value in StrSplit(row[2], ", ")
				values[columns[place]] := SettingFile.Value(value)
			parts[row[1]] := values
		}
		return parts
	}

	static PlanterParts() {
		parts := Map("General", Map("MHarvestInterval", "2 hours"))
		Loop 3 {
			slot := A_Index, values := parts["Slot " slot] := Map()
			Loop 9 {
				cycle := A_Index
				for ending, value in Map("Planter", "", "Field", "", "Glitter", 0, "AutoFull", "Timed")
					values["MSlot" slot "Cycle" cycle ending] := value
			}
		}
		return parts
	}
}
