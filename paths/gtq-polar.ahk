if (MoveMethod = "walk"){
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
	dm_Walk(9, FwdKey)
}else{
	dm_gotoramp()
	dm_gotocannon()
	send "{" RotLeft " 4}"
	sleep 100
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" FwdKey " down}"
	HyperSleep(800)
	send "{" FwdKey " up}{space 2}"
	HyperSleep(2100)
	send "{space}"
	sleep 1000
	dm_Walk(7, BackKey, LeftKey)
	dm_Walk(9, LeftKey, FwdKey)
	dm_Walk(5, FwdKey)	
}
dm_Walk(5, BackKey)
dm_Walk(2, RightKey)
