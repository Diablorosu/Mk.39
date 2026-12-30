class SecretCheck {
	static largest := 52428800
	static keys := "im`a)^[ \t]*(BotToken|\w*Webhook|PrivServer|FallbackServer[#\d]*)[ \t]*=[ \t]*[^\s|]"
	static shapes := "\b[MNO][\w-]{22,27}\.[\w-]{6}\.[\w-]{27,}|(?i)discord(app)?\.com/api/(v\d+/)?webhooks/\d{15,}/[\w-]{20,}"
	static Refuses(path) {
		path := RTrim(path, "\/ ")
		if !FileExist(path)
			return ""
		try secret := this.Settings(path) || this.Holds(path)
		catch
			return "Not everything in it could be checked for the key to your bot, so it isn't sent to Discord."
		return secret ? "This holds the key to your bot or other secret settings, so it isn't sent to Discord." : ""
	}
	static Settings(path) {
		long := this.Whole(path)
		return InStr(long, "dm_config") || (InStr(FileExist(path), "D") && InStr(A_WorkingDir "\settings\", long "\") = 1)
	}
	static Whole(path) {
		full := path
		Loop Files path, "FD"
			full := A_LoopFileFullPath
		size := DllCall("GetFullPathName", "Str", full, "UInt", 0, "Ptr", 0, "Ptr", 0), long := Buffer(size * 2 + 2, 0)
		DllCall("GetFullPathName", "Str", full, "UInt", size, "Ptr", long, "Ptr", 0)
		return RTrim(StrGet(long), "\")
	}
	static Holds(path, depth := 0) {
		if !InStr(FileExist(path), "D")
			return this.InFile(path, depth)
		Loop Files path "\*", "FR"
			if this.InFile(A_LoopFileFullPath, depth)
				return true
		return false
	}
	static InFile(path, depth) {
		if !(size := FileGetSize(path))
			return false
		if (size > this.largest)
			throw Error("Too large to check")
		if this.InText(FileRead(path, "UTF-8"))
			return true
		return this.Packed(path) && this.InPacked(path, depth)
	}
	static InText(text) => (DiscordLink.token != "" && InStr(text, DiscordLink.token, true)) || text ~= this.keys || text ~= this.shapes
	static Packed(path) {
		file := FileOpen(path, "r"), file.Pos := 0, start := Buffer(6, 0), file.RawRead(start), file.Close()
		first := NumGet(start, "UInt")
		return first = 0x04034B50 || first = 0xAFBC7A37 || first = 0x21726152 || (first & 0xFFFF) = 0x8B1F || path ~= "i)\.(tar|tgz|tbz2?|txz|bz2|xz|cab)$"
	}
	static InPacked(path, depth) {
		if (depth > 2)
			throw Error("Packed too deep to check")
		folder := A_Temp "\mk39-check-" A_TickCount "-" Random(1, 0x7FFFFFFF)
		DirCreate(folder)
		try {
			if RunWait('tar.exe -x -f "' path '" -C "' folder '"', , "Hide")
				throw Error("Can't be unpacked")
			return this.Holds(folder, depth + 1)
		}
		finally
			try DirDelete(folder, true)
	}
}
