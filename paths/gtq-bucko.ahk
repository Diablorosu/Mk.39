if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(88.875, BackKey, LeftKey)
	dm_Walk(27, LeftKey)
	HyperSleep(50)
	send "{" RotLeft " 2}"
	HyperSleep(50)
	dm_Walk(50, FwdKey)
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
	dm_Walk(4, BackKey, LeftKey)
	dm_Walk(8, FwdKey, LeftKey)
	dm_Walk(6, FwdKey)
	dm_Walk(5, BackKey)
	dm_Walk(8, RightKey)
	;inside
	dm_Walk(30, FwdKey)
}
send "{space down}"
HyperSleep(100)
send "{space up}"
dm_Walk(6, FwdKey)
dm_Walk(5, RightKey)
dm_Walk(9, RightKey, BackKey)
dm_Walk(4, RightKey)
dm_Walk(2, LeftKey)
dm_Walk(28, BackKey)
dm_Walk(1.75, FwdKey)
dm_Walk(9.5, LeftKey)
dm_Walk(6.5, FwdKey)
sleep 100
send "{space down}"
Hypersleep(300)
send "{space up}"
dm_Walk(5, FwdKey)
;path 230630 noobyguy
