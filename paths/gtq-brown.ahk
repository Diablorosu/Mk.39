if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(44.75, BackKey, LeftKey)
	dm_Walk(42.5, LeftKey)
	dm_Walk(8.5, BackKey)
	dm_Walk(22.5, LeftKey)
	send "{" RotLeft " 2}"
	dm_Walk(40, FwdKey)
	dm_Walk(1.2, BackKey)
	dm_Walk(15, RightKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	Send "{e down}"
	HyperSleep(100)
	Send "{e up}{" FwdKey " down}{" LeftKey " down}"
	HyperSleep(1500)
	send "{space 2}"
	Sleep 8000
	Send "{" FwdKey " up}{" LeftKey " up}"
	dm_Walk(20, RightKey)
	dm_Walk(8, LeftKey)
	dm_Walk(3, RightKey, BackKey)
	dm_Walk(2, BackKey)
}
