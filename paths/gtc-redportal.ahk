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
	dm_Walk(20.25, LeftKey)
	send "{" RotRight " 4}"
	dm_Walk(60.75, FwdKey)
	send "{" RotRight " 2}"
	dm_Walk(9, BackKey)
	dm_Walk(15.75, BackKey, RightKey)
	dm_Walk(29.7, LeftKey)
	dm_Walk(11.25, FwdKey)
	dm_Walk(13.5, LeftKey)
}
else
{
	dm_gotoramp()
	Send "{space down}{" RightKey " down}"
	Sleep 100
	Send "{space up}"
	Walk(2)
	Send "{" FwdKey " down}"
	Walk(1.8)
	Send "{" FwdKey " up}"
	Walk(30)
	send "{" RightKey " up}{space down}"
	HyperSleep(300)
	send "{space up}"
	dm_Walk(4, RightKey)
	dm_Walk(4, FwdKey)
	dm_Walk(3, RightKey)
	HyperSleep(500)
	send "{" RotRight " 2}{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(3, FwdKey)
	HyperSleep(1000)
	send "{space down}{" RightKey " down}"
	HyperSleep(100)
	send "{space up}"
	HyperSleep(300)
	send "{space}{" RightKey " up}"
	HyperSleep(1000)
	dm_Walk(8, FwdKey, RightKey)
	dm_Walk(1, FwdKey)
	dm_Walk(6.75, RightKey)
	HyperSleep(1000)
	send "{" RotRight " 4}"
	HyperSleep(100)
	dm_Walk(9, FwdKey)
	dm_Walk(3, FwdKey, LeftKey)
	dm_Walk(5, FwdKey, RightKey)
}
; from the Red Booster along the wall to the portal in the corner
dm_Walk(26, BackKey)
dm_Walk(9, LeftKey)
dm_Walk(1.5, FwdKey)
dm_Walk(16, LeftKey)
Sleep 500
dm_Walk(5.5, FwdKey)
Sleep 500
;path 230629 noobyguy, the last part Mk.39 Macro
