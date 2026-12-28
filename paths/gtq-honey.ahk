if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(67.5, BackKey, LeftKey)
	send "{" RotRight " 4}"
	dm_Walk(31.5, FwdKey)
	dm_Walk(9, LeftKey)
	dm_Walk(9, BackKey)
	dm_Walk(58.5, LeftKey)
	dm_Walk(49.5, FwdKey)
	dm_Walk(2.25, BackKey, LeftKey)
	dm_Walk(36, LeftKey)
	send "{" RotLeft " 2}"
	send "{" FwdKey " down}"
	send "{space down}"
	HyperSleep(300)
	send "{space up}"
	HyperSleep(500)
	send "{" RotRight " 2}"
	HyperSleep(1000)
	send "{space down}"
	HyperSleep(300)
	send "{space up}"
	Walk(6)
	send "{" FwdKey " up}"
	dm_Walk(6, RightKey)
	dm_Walk(7, FwdKey)
	dm_Walk(6, LeftKey)
	dm_Walk(3, RightKey)
	dm_Walk(32, FwdKey)
	dm_Walk(8.5, BackKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" RightKey " down}{" BackKey " down}"
	HyperSleep(1150)
	send "{space 2}"
	HyperSleep(4050)
	send "{" BackKey " up}"
	HyperSleep(1000)
	send "{" RightKey " up}"
	Sleep 2200
	send "{" RotRight " 4}"
	dm_Walk(14, LeftKey)
	dm_Walk(4, FwdKey)
	dm_Walk(3, BackKey)
	dm_Walk(11, RightKey)
}
