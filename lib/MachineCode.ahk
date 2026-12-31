dm_MachineCode(code) {
	DllCall("crypt32\CryptStringToBinary", "Str", code, "UInt", 0, "UInt", 1, "Ptr", 0, "UInt*", &size := 0, "Ptr", 0, "Ptr", 0)
	p := DllCall("VirtualAlloc", "Ptr", 0, "UPtr", size, "UInt", 0x3000, "UInt", 0x04, "Ptr")
	DllCall("crypt32\CryptStringToBinary", "Str", code, "UInt", 0, "UInt", 1, "Ptr", p, "UInt*", &size, "Ptr", 0, "Ptr", 0)
	DllCall("VirtualProtect", "Ptr", p, "UPtr", size, "UInt", 0x20, "UInt*", &old := 0)
	return p
}
