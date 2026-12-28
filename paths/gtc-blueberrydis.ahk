if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(88.875, BackKey, LeftKey)
	dm_Walk(27, LeftKey)
	HyperSleep(50)
	send "{" RotLeft " 2}"
	HyperSleep(50)
	dm_Walk(30, FwdKey)
	dm_Walk(11.5, FwdKey, RightKey)
	dm_Walk(2, RightKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" LeftKey " down}"
	HyperSleep(700)
	send "{space 2}"
	HyperSleep(4450)
	send "{" LeftKey " up}{space}"
	HyperSleep(1000)
	send "{" RotLeft " 2}"
	dm_Walk(10, LeftKey)
	dm_Walk(8, RightKey)
	;inside
	dm_Walk(10, FwdKey)
	send "{" RotRight " 1}"
	HyperSleep(100)
	dm_Walk(1.6, FwdKey)
	send "{FwdKey down}{space down}"
	HyperSleep(300)
	send "{space up}"
	send "{space}"
	HyperSleep(1300)
}
;path 230629 noobyguy