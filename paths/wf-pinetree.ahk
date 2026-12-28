If ((HiveBees < 25) || (MoveMethod = "Walk")) {
	dm_Walk(31, FwdKey)
	dm_Walk(75, RightKey)
	send "{" RotLeft " 4}"
	Sleep(50)
	dm_Walk(20, FwdKey)
	dm_Walk(3, FwdKey, LeftKey)
	dm_Walk(18, FwdKey)
	dm_Walk(6, FwdKey, RightKey)
	dm_Walk(10, RightKey)
	dm_Walk(2, LeftKey)
	send "{" FwdKey " down}"
	Walk(6)
	send "{" SC_Space " down}"
	HyperSleep(200)
	send "{" SC_Space " up}"
	Walk(108)
	send "{" FwdKey " up}"

	switch HiveSlot
		{
		case 3:
		dm_Walk(2.7, BackKey) ;center on hive pad 3

		case 4, 5, 6:
		dm_Walk(4.2, BackKey) ;in line with the hive pads. These are to the left, so there is no need to go to the ramp first

		default:
		dm_Walk(1.5, BackKey) ;walk backwards to avoid thicker hives
		dm_Walk(35, RightKey) ;walk to ramp
		dm_Walk(2.7, BackKey) ;center with hive pads
		}
	}
else {
	dm_Walk(30, FwdKey)
	dm_Walk(25, LeftKey)
	dm_Walk(2, FwdKey)
	dm_Walk(30, BackKey)
	dm_Walk(23, BackKey, RightKey)
	dm_Walk(7, BackKey)
	dm_Walk(5, RightKey)
	dm_Walk(12, BackKey)
	dm_SendInput "{" SC_Space " down}"
	Sleep(100)
	dm_SendInput "{" SC_Space " up}"
	dm_Walk(9.5, BackKey)
	dm_Walk(4, RightKey)
	HyperSleep(200)

	; cannon
	SetKeyDelay 150+A_KeyDelay
	send "{" SC_LShift "}"
	loop 4
		send("{" RotRight "}"), Sleep(50)
	SetKeyDelay A_KeyDelay
	sleep(100)
	send("{" SC_E " down}"), HyperSleep(10)
	send("{" SC_E " up}"), HyperSleep(10)

	; glider
	loop 2
		send("{" SC_Space " down}"), HyperSleep(200), send("{" SC_Space " up}"), HyperSleep(200)
	Sleep(3800)
	send("{" SC_Space " down}"), hypersleep(100)
	send("{" SC_Space " up}"), sleep(500)

	send "{" SC_LShift "}"
	; hive
	dm_Walk(3.3, BackKey)
	dm_Walk(3, RightKey)
	dm_Walk(1, FwdKey)
	dm_Walk(32, RightKey)
	dm_Walk(5, FwdKey)
	dm_Walk(4, BackKey)
}

;added MoveMethod condition to no-glider option misc 181123
;slightly altered tile measurements and optimised glider deployment SP 230405
;path with and without glider zaappiix 230212
; [2024-01-15/rpertusio] Avoid using corner (Hive 1 and ramp) where character gets stuck after 2024-01-12 BSS update - deleted on new path
; [2024-01-15/rpertusio] Aligns with default SpawnLocation, saves walking if player chose Hive 3 - deleted on new path

; fast cannon path by Lorddrak
; ty dully for keydelay idea