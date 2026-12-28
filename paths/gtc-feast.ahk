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
	dm_Walk(60, RightKey)
	dm_Walk(60, BackKey)
	dm_Walk(9, LeftKey)
	dm_Walk(3.5, FwdKey, RightKey)
	dm_Walk(8.5, FwdKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{" RotLeft " 4}"
	HyperSleep(100)
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" FwdKey " down}"
	HyperSleep(760)
	send "{space 2}"
	HyperSleep(2100)
	send "{" LeftKey " down}"
	HyperSleep(100)	
	send "{space}{" FwdKey " up}{" LeftKey " up}"
	dm_Walk(10, LeftKey)
	dm_Walk(6, FwdKey)	
	dm_Walk(2.2, RightKey)
	dm_Walk(2, FwdKey)
}
Send "{space down}"
HyperSleep(100)
Send "{space up}"
dm_Walk(5, FwdKey)
Sleep 1000
