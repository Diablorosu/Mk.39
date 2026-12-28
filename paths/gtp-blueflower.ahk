if (MoveMethod = "walk" ) {
	dm_gotoramp()
	dm_Walk(88.875, BackKey, LeftKey)
	dm_Walk(27, LeftKey)
	HyperSleep(50)
	send "{" RotLeft " 2}"
	dm_Walk(15, FwdKey) 
	dm_Walk(20, LeftKey)
	dm_Walk(20, FwdKey)
	dm_Walk(10, BackKey)
}
else {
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
	dm_Walk(20, LeftKey)
	dm_Walk(20, FwdKey)
	dm_Walk(10, BackKey)
}
;path 230729 noobyguy
; edited by Lorddrak