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
	dm_Walk(15.75, FwdKey, LeftKey)
	dm_Walk(13.5, FwdKey)
	send "{" RotRight " 4}"
	dm_Walk(27, RightKey)
	dm_Walk(18, BackKey)
	dm_Walk(27, RightKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}"
	Sleep 3000
	dm_Walk(40.5, RightKey)
}
