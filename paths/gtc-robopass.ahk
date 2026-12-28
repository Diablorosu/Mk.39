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
	dm_Walk(3.375, LeftKey)
	dm_Walk(36, FwdKey)
	dm_Walk(54, RightKey)
	dm_Walk(54, BackKey)
	dm_Walk(58.5, RightKey)
	dm_Walk(3, LeftKey)
	dm_Walk(57, FwdKey)
	dm_Walk(16, LeftKey)
	dm_Walk(3, FwdKey)
	dm_Walk(8, LeftKey)
	dm_Walk(2, RightKey)
	dm_Walk(13, FwdKey)
	send "{" RotLeft " 2}"
	dm_Walk(1.5, FwdKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(8.5, FwdKey)
	dm_Walk(3, LeftKey)
	dm_Walk(20, FwdKey)
	Sleep 500
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" LeftKey " down}{" BackKey " down}"
	HyperSleep(1400)
	send "{space 2}"
	HyperSleep(1100)
	send "{" LeftKey " up}"
	HyperSleep(650)
	send "{" BackKey " up}{space}{" RotRight " 4}"
	Sleep 1500
	dm_Walk(4, RightKey, FwdKey)
	dm_Walk(23, FwdKey)
	dm_Walk(9, LeftKey)
	dm_Walk(3, FwdKey)
	dm_Walk(8, LeftKey)
	dm_Walk(2, RightKey)
	dm_Walk(13, FwdKey)
	send "{" RotLeft " 2}"
	dm_Walk(1.5, FwdKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(8.5, FwdKey)
	dm_Walk(3, LeftKey)
	dm_Walk(20, FwdKey)
	Sleep 500
}
;path 230629 noobyguy | 230909 reverted cannon path -noobyguy
