if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(69, BackKey, LeftKey)
	send "{" RotRight " 4}"
	dm_Walk(30, FwdKey)
	dm_Walk(20, FwdKey, RightKey)
	send "{" RotRight " 2}"
	dm_Walk(43.5, FwdKey)
	dm_Walk(16, RightKey)
	send "{" FwdKey " down}"
	HyperSleep(200)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	HyperSleep(800)
	send "{" FwdKey " up}{" RotLeft " 2}"
	dm_Walk(29.25, FwdKey)
	dm_Walk(15, FwdKey, LeftKey)
	dm_Walk(8, LeftKey)
	dm_Walk(15, FwdKey, LeftKey)
	dm_Walk(3.5, RightKey)
	dm_Walk(11, BackKey)
	send "{" RotLeft " 2}"
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}"
	HyperSleep(2500)
	dm_Walk(30, FwdKey)
	dm_Walk(2, BackKey)
	dm_Walk(22, LeftKey)
	dm_Walk(12, RightKey)
	dm_Walk(3, LeftKey)
	dm_Walk(5, FwdKey)
	send "{" RotRight " 2}"
}
Sleep 1000
;path 230630 noobyguy - walk updated
;adjusted for memory match OAC
