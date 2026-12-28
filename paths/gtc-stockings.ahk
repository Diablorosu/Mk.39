if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(47.25, BackKey, LeftKey)
	dm_Walk(40.5, LeftKey)
	dm_Walk(8.5, BackKey)
	dm_Walk(43, LeftKey)
	dm_Walk(13, FwdKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" LeftKey " down}{" FwdKey " down}"
	HyperSleep(1180)
	send "{space 2}"
	HyperSleep(4950)
	send "{" FwdKey " up}{" LeftKey " up}{space}"
	Sleep 1500
}