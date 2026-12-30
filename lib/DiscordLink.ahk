#Include "%A_LineFile%\..\JsonText.ahk"
class DiscordLink {
	static home := "https://discord.com/api/v10/"
	static bot := false, webhook := "", token := "", channel := ""
	static unreached := false
	static hurry := false
	static largest := 10485760
	static Say(text, more := {}) {
		has := (name, otherwise) => more.HasOwnProp(name) ? more.%name% : otherwise
		frame := Map("description", SubStr(text, 1, 4096), "color", has("color", 0x313338)), files := []
		if (picture := has("picture", 0))
			frame["image"] := Map("url", "attachment://picture.png"), files.Push({name: "picture.png", bytes: picture.Bytes("png")})
		return this.Send(this.Reply(Map("content", has("ping", ""), "embeds", [frame]), has("reply", "")), files, has("channel", ""))
	}
	static Reply(message, id) {
		if id
			message["allowed_mentions"] := Map("parse", []), message["message_reference"] := Map("message_id", String(id), "fail_if_not_exists", JSON.false)
		return message
	}
	static Send(message, files := [], channel := "", address := "") {
		if (address = "" && (address := this.Address(channel)) = "")
			return ""
		body := this.Body(message, files, &kind), this.unreached := false
		Loop 3 {
			answer := this.Request("POST", address, body, kind, this.hurry ? 1 : 60)
			if (answer.status = 429 && !this.hurry && A_Index < 3) {
				seconds := RegExMatch(answer.text, '"retry_after":\s*([\d.]+)', &after) ? Number(after[1]) : 5
				if (seconds <= 30) {
					Sleep(seconds * 1000 + 100)
					continue
				}
			}
			break
		}
		this.unreached := (answer.status = 0 || answer.status = 429 || answer.status >= 500)
		return (answer.status = 200) ? this.IdIn(answer.text) : ""
	}
	static Change(id, message, files := []) {
		if this.bot
			return (this.channel != "") && this.Request("PATCH", this.home "channels/" this.channel "/messages/" id, this.Body(message, files, &kind), kind).status = 200
		return (this.webhook != "") && this.Request("PATCH", this.webhook "/messages/" id, this.Body(message, files, &kind), kind).status = 200
	}
	static SendFile(path, reply := "") {
		path := RTrim(path, "\/ "), shown := "``" path "``", made := ""
		if !(kind := FileExist(path))
			return shown " doesn't exist or can't be read."
		SplitPath(path, &name)
		if InStr(kind, "D") {
			made := A_Temp "\" name ".zip"
			try FileDelete(made)
			try RunWait('tar.exe -a -c -f "' made '" -C "' path '" .', , "Hide")
			if !FileExist(made)
				return "The folder " shown " can't be made into a zip."
			path := made, name .= ".zip"
		}
		try {
			if (FileGetSize(path) > this.largest)
				return shown " is larger than the 10 MB that Discord takes."
			this.Send(this.Reply(Map(), reply), [{name: name, bytes: FileRead(path, "RAW")}])
		}
		catch
			return shown " can't be read."
		finally {
			if made
				try FileDelete(made)
		}
		return this.unreached ? "Discord can't be reached." : ""
	}
	static Address(channel) {
		if !this.bot
			return (this.webhook = "") ? "" : this.webhook "?wait=true"
		if (channel = "")
			channel := this.channel
		return (channel = "") ? "" : this.home "channels/" channel "/messages"
	}
	static News(channel) {
		static last := Map()
		answer := this.Request("GET", this.home "channels/" channel "/messages" (last.Has(channel) ? "?after=" last[channel] : "?limit=1"), , , 30)
		list := []
		if (answer.status != 200)
			return list
		for one in JSON.parse(answer.text)
			list.InsertAt(1, {id: one["id"], text: Trim(one["content"]), writer: one["author"]["id"]
				, file: one["attachments"].Length ? one["attachments"][1]["url"] : "", first: !last.Has(channel)})
		if list.Length
			last[channel] := list[list.Length].id
		return list
	}
	static Ask(path) => this.Request("GET", this.home path, , , 20)
	static WrittenAt(id) => (Integer(id) >> 22) // 1000 + 1420070400
	static Request(verb, address, body := "", kind := "application/json", seconds := 60) {
		static kept := 0
		try {
			line := (verb = "GET" && kept) ? kept : ComObject("WinHttp.WinHttpRequest.5.1")
			line.Open(verb, address, true)
			line.SetTimeouts(15000, 15000, 30000, 30000)
			line.SetRequestHeader("User-Agent", "DiscordBot (Mk.39 Macro)")
			if (this.bot && InStr(address, this.home) = 1)
				line.SetRequestHeader("Authorization", "Bot " this.token)
			if (verb != "GET")
				line.SetRequestHeader("Content-Type", kind), line.Send(body)
			else
				line.Send()
			if !line.WaitForResponse(seconds)
				throw TimeoutError()
			if (verb = "GET")
				kept := line
			return {status: line.Status, text: line.ResponseText}
		}
		if (verb = "GET")
			kept := 0
		return {status: 0, text: ""}
	}
	static IdIn(text) {
		try return JSON.parse(text)["id"]
		return ""
	}
	static Body(message, files, &kind) {
		if !files.Length {
			kind := "application/json"
			return this.Bytes([this.Utf8(JSON.stringify(message))])
		}
		border := "mk39-" Format("{:08x}{:08x}", Random(0, 0x7FFFFFFF), Random(0, 0x7FFFFFFF)), parts := []
		kind := "multipart/form-data; boundary=" border
		if (message.Count)
			parts.Push(this.Utf8("--" border '`r`nContent-Disposition: form-data; name="payload_json"`r`nContent-Type: application/json`r`n`r`n' JSON.stringify(message) "`r`n"))
		for place, one in files {
			parts.Push(this.Utf8("--" border '`r`nContent-Disposition: form-data; name="files[' place - 1 ']"; filename="' StrReplace(one.name, '"', "'") '"`r`nContent-Type: '
				this.KindOf(one.name) "`r`n`r`n"), one.bytes, this.Utf8("`r`n"))
		}
		parts.Push(this.Utf8("--" border "--`r`n"))
		return this.Bytes(parts)
	}
	static KindOf(name) {
		static kinds := Map("png", "image/png", "jpg", "image/jpeg", "jpeg", "image/jpeg", "gif", "image/gif", "bmp", "image/bmp", "webp", "image/webp", "txt", "text/plain", "ini", "text/plain")
		SplitPath(name, , , &ending)
		return kinds.Get(StrLower(ending), "application/octet-stream")
	}
	static Utf8(text) => (bytes := Buffer(StrPut(text, "UTF-8") - 1), bytes.Size && StrPut(text, bytes, "UTF-8"), bytes)
	static Bytes(parts) {
		size := 0
		for part in parts
			size += part.Size
		whole := ComObjArray(0x11, size), DllCall("oleaut32\SafeArrayAccessData", "Ptr", ComObjValue(whole), "Ptr*", &place := 0)
		for part in parts
			DllCall("RtlMoveMemory", "Ptr", place, "Ptr", part, "UPtr", part.Size), place += part.Size
		DllCall("oleaut32\SafeArrayUnaccessData", "Ptr", ComObjValue(whole))
		return whole
	}
}
