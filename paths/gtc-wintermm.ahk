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
	dm_Walk(42, FwdKey)
	send "{" LeftKey " down}"
	Walk(7)
	send "{space down}"
	Sleep(100)
	send "{space up}"
	Walk(7)
	send "{space down}"
	Sleep(100)
	send "{space up}"
	Walk(10)
	send "{" LeftKey " up}"
	dm_Walk(3.75, RightKey)
	dm_Walk(6, BackKey)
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
	dm_Walk(4, FwdKey, LeftKey)
	send "{space down}"
	Sleep 500
	send "{space up}{" LeftKey "	down}"
	Walk(8.5)
	send "{" LeftKey " up}"
}
