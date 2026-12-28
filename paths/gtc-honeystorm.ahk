if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(44.75, BackKey, LeftKey) ; 47.25
	dm_Walk(52.5, LeftKey)
	dm_Walk(2.8, BackKey, RightKey)
	dm_Walk(6.7, BackKey)
	dm_Walk(40.5, LeftKey)
	dm_Walk(5, BackKey)
	send "{" RotRight " 2}"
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
	HyperSleep(5000)
	send "{" FwdKey " up}{" LeftKey " up}{space}"
	Sleep 1500
	dm_Walk(10, FwdKey, LeftKey)
	dm_Walk(10, BackKey)
	dm_Walk(7, BackKey, RightKey)
	dm_Walk(9, BackKey)
	send "{" RotRight " 2}"
}
Sleep 250
;path 230630 noobyguy
