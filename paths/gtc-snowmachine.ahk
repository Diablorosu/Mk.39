if (MoveMethod = "walk")
{
	switch HiveSlot
	{
		case 2:
			dm_gotoramp()
			dm_Walk(41, BackKey, LeftKey)
			dm_Walk(48, LeftKey)
			dm_Walk(10, FwdKey)
			dm_Walk(1, RightKey)
			dm_Walk(6, BackKey)

		case 3:
			dm_Walk(36, BackKey, LeftKey)
			dm_Walk(22, LeftKey)
			dm_Walk(10, FwdKey)
			dm_Walk(1, RightKey)
			dm_Walk(6, BackKey)

		case 4:
			dm_Walk(9, LeftKey)
			dm_Walk(23, BackKey)
			dm_Walk(30, LeftKey)
			dm_Walk(10, FwdKey)
			dm_Walk(1, RightKey)
			dm_Walk(6, BackKey)

		case 5:
			dm_Walk(23, BackKey)
			dm_Walk(30, LeftKey)
			dm_Walk(10, FwdKey)
			dm_Walk(1, RightKey)
			dm_Walk(6, BackKey)

		case 6:
			dm_Walk(8, RightKey)
			dm_Walk(23, BackKey)
			dm_Walk(30, LeftKey)
			dm_Walk(10, FwdKey)
			dm_Walk(1, RightKey)
			dm_Walk(6, BackKey)

		default:
			dm_gotoramp()
			dm_Walk(41, LeftKey, BackKey)
			dm_Walk(48, LeftKey)
			dm_Walk(10, FwdKey)
			dm_Walk(1, RightKey)
			dm_Walk(6, BackKey)
	}
	
	HyperSleep(800)
	send "{space down}{" LeftKey " down}"
	HyperSleep(250)
	send "{space up}"
	Walk(17)
	send "{" LeftKey " up}"
	HyperSleep(800)
	send "{space down}{" LeftKey " down}"
	HyperSleep(250)
	send "{space up}"
	Walk(40)
	Send "{" LeftKey " up}"
	dm_Walk(8, FwdKey)
	HyperSleep(250)
	send "{space down}{" LeftKey " down}"
	HyperSleep(150)
	send "{space up}"
	Walk(15)
	Send "{" LeftKey " up}"
	dm_Walk(16.5, BackKey)
	send "{" RotLeft " 4}{" FwdKey " down}"
	HyperSleep(150)
	send "{space down}"
	HyperSleep(300)
	send "{space up}"
	HyperSleep(300)
	send "{space down}"
	HyperSleep(500)
	send "{space up}"
	HyperSleep(500)
	Walk(9)
	Send "{" FwdKey " up}{" RotLeft " 2}"
	dm_Walk(3, FwdKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{" RotLeft " 2}{e down}"
	HyperSleep(100)
	send "{e up}{" FwdKey " down}"
	HyperSleep(1250)
	send "{space 2}"
	HyperSleep(2200)
	send "{" RightKey " down}"
	HyperSleep(2650)
	send "{space}{" FwdKey " up}{" RightKey " up}{" RotLeft " 4}"
	Sleep 1500
}
