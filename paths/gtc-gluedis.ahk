if (MoveMethod = "walk")
{
	dm_Walk(3, FwdKey)
	dm_Walk(52, LeftKey)
	dm_Walk(3, FwdKey)
	send "{" FwdKey " down}{space down}"
	HyperSleep(300)
	send "{space up}"
	dm_Walk(5, RightKey)
	send "{space down}"
	HyperSleep(300)
	send "{space up}{" FwdKey " up}"
	HyperSleep(500)
	dm_Walk(2, FwdKey)
	dm_Walk(15, RightKey)
	dm_Walk(6, FwdKey, RightKey)
	dm_Walk(7, FwdKey)
	dm_Walk(5, BackKey, LeftKey)
	dm_Walk(23, FwdKey)
	dm_Walk(12, LeftKey)
	dm_Walk(8, LeftKey, FwdKey) ; 1.3
	dm_Walk(10, FwdKey) ; 1.3
	dm_Walk(5, RightKey) ; 1.3
	dm_Walk(25, FwdKey, RightKey) ; 31
	dm_Walk(50, LeftKey)
	dm_Walk(2, RightKey)
	dm_Walk(40, FwdKey)
	send "{" RotRight " 2}"
	dm_Walk(55, FwdKey)
	dm_Walk(10, LeftKey)
	send "{" RotRight " 2}"
	dm_Walk(5.79, FwdKey, RightKey)
	dm_Walk(50, FwdKey)
	send "{space down}"
	Hypersleep(300)
	send "{space up}"
	dm_Walk(6, FwdKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(4, FwdKey, RightKey)
	send "{" RotLeft " 4}"
	Sleep 1500
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" FwdKey " down}"
	HyperSleep(1170)
	send "{space 2}{" FwdKey " up}"
	HyperSleep(6750)
	dm_Walk(18, FwdKey)
	dm_Walk(8.5, LeftKey)
	dm_Walk(3, LeftKey, FwdKey)
	Sleep 1500
}
;path 230630 noobyguy - walk updated
