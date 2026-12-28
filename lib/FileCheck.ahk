; The SHA-256 or SHA-512 fingerprint of a file as lower case hex, from Windows' own cryptography. "" when the file cannot be read.
FileFingerprint(path, kind := "SHA512") {
	try data := FileRead(path, "RAW")
	catch
		return ""
	length := (kind = "SHA256") ? 32 : 64
	if DllCall("bcrypt\BCryptOpenAlgorithmProvider", "Ptr*", &provider := 0, "Str", kind, "Ptr", 0, "UInt", 0)
		return ""
	digest := Buffer(length, 0), text := ""
	failed := DllCall("bcrypt\BCryptHash", "Ptr", provider, "Ptr", 0, "UInt", 0, "Ptr", data, "UInt", data.Size, "Ptr", digest, "UInt", length)
	DllCall("bcrypt\BCryptCloseAlgorithmProvider", "Ptr", provider, "UInt", 0)
	if failed
		return ""
	Loop length
		text .= Format("{:02x}", NumGet(digest, A_Index - 1, "UChar"))
	return text
}
