; to the Yellow Cannon: the way to Science Bear, and up to the cannon beside him
if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(67.5, BackKey, LeftKey)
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
	dm_Walk(17, FwdKey, LeftKey)
	dm_Walk(3, FwdKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" LeftKey " down}"
	HyperSleep(1810)
	send "{space 2}"
	HyperSleep(1925)
	send "{" LeftKey " up}{space}{" RotRight " 4}"
	Sleep 1500
}
;path 230630 noobyguy - walk updated
dm_Walk(3, BackKey)
dm_Walk(18, RightKey)
dm_Walk(9, FwdKey)
dm_Walk(11, RightKey)
dm_Walk(36, BackKey)
dm_Walk(5, LeftKey)
dm_Walk(5.5, BackKey)
dm_Walk(4, LeftKey)
dm_Walk(4, BackKey)
dm_Walk(1, LeftKey)
Sleep 500
dm_Walk(8, FwdKey)
send "{" FwdKey " down}"
HyperSleep(100)
send "{space down}"
HyperSleep(150)
send "{space up}"
Walk(5)
send "{" FwdKey " up}"
HyperSleep(700)
