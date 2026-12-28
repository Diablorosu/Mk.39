; Reads and writes JSON.
; JSON.parse(text, trueAsObject := false, asMap := true): objects become a Map, or plain objects with asMap = false; lists become an Array.
; true, false and null become 1, 0 and "". With trueAsObject they become JSON.true, JSON.false and JSON.null, so that writing them back gives the same words.
; JSON.stringify(value) gives the text on one line.
class JSON {
	static true := {word: "true"}, false := {word: "false"}, null := {word: "null"}

	static parse(text, trueAsObject := false, asMap := true) {
		reader := JSON.Reader(text, trueAsObject, asMap)
		value := reader.Value()
		if (reader.Peek() != "")
			reader.Fail("more text after the end")
		return value
	}

	static stringify(value) {
		if !IsObject(value)
			return (value is Number) ? String(value) : JSON.Quote(value)
		if (value == JSON.true || value == JSON.false || value == JSON.null)
			return value.word
		parts := ""
		if (value is Array) {
			for item in value
				parts .= "," (IsSet(item) ? JSON.stringify(item) : "null")
			return "[" SubStr(parts, 2) "]"
		}
		for name, item in ((value is Map) ? value : value.OwnProps())
			parts .= "," JSON.Quote(String(name)) ":" JSON.stringify(item)
		return "{" SubStr(parts, 2) "}"
	}

	static Quote(text) {
		static short := Map(8, "\b", 9, "\t", 10, "\n", 12, "\f", 13, "\r", 34, '\"', 92, "\\")
		out := '"', from := 1
		while (at := RegExMatch(text, '[\x00-\x1F"\\]', , from)) {
			code := Ord(SubStr(text, at, 1))
			out .= SubStr(text, from, at - from) (short.Has(code) ? short[code] : Format("\u{:04x}", code))
			from := at + 1
		}
		return out SubStr(text, from) '"'
	}

	class Reader {
		__New(text, trueAsObject, asMap) {
			this.text := text, this.at := 1, this.asMap := asMap
			this.words := trueAsObject ? Map("true", JSON.true, "false", JSON.false, "null", JSON.null) : Map("true", 1, "false", 0, "null", "")
		}

		Fail(why) {
			throw ValueError("JSON: " why, -2, "at character " this.at)
		}

		; the next character that isn't a space, without passing it
		Peek() {
			this.at := RegExMatch(this.text, "[^ \t\r\n]", , this.at) || StrLen(this.text) + 1
			return SubStr(this.text, this.at, 1)
		}

		Take(sign) {
			if (this.Peek() != sign)
				this.Fail("expected " sign)
			this.at++
		}

		Value() {
			switch this.Peek() {
				case "{": return this.Members()
				case "[": return this.Items()
				case '"': return this.Word()
			}
			if RegExMatch(this.text, "A)-?\d+(\.\d+)?([eE][+-]?\d+)?", &m, this.at)
				return (this.at += m.Len, (m[1] = "" && m[2] = "") ? Integer(m[0]) : Float(m[0]))
			if RegExMatch(this.text, "A)(true|false|null)\b", &m, this.at)
				return (this.at += m.Len, this.words[m[0]])
			this.Fail("no value here")
		}

		Members() {
			found := this.asMap ? Map() : {}
			this.Take("{")
			if (this.Peek() != "}")
				Loop {
					if (this.Peek() != '"')
						this.Fail("expected a name")
					name := this.Word(), this.Take(":"), item := this.Value()
					if this.asMap
						found[name] := item
					else
						found.%name% := item
					if (this.Peek() != ",")
						break
					this.at++
				}
			this.Take("}")
			return found
		}

		Items() {
			found := []
			this.Take("[")
			if (this.Peek() != "]")
				Loop {
					found.Push(this.Value())
					if (this.Peek() != ",")
						break
					this.at++
				}
			this.Take("]")
			return found
		}

		Word() {
			static marks := Map("b", "`b", "f", "`f", "n", "`n", "r", "`r", "t", "`t", '"', '"', "\", "\", "/", "/")
			this.Take('"')
			out := ""
			Loop {
				if !(stop := RegExMatch(this.text, '["\\]', &m, this.at))
					this.Fail("a text has no end")
				out .= SubStr(this.text, this.at, stop - this.at), this.at := stop + 1
				if (m[0] = '"')
					return out
				mark := SubStr(this.text, this.at, 1)
				if (mark == "u" && RegExMatch(this.text, "A)[0-9A-Fa-f]{4}", &hex, this.at + 1))
					out .= Chr("0x" hex[0]), this.at += 5
				else if marks.Has(mark)
					out .= marks[mark], this.at++
				else
					this.Fail("unknown mark after \")
			}
		}
	}
}
