if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(44.75, BackKey, LeftKey) ; 47.25
	dm_Walk(28, LeftKey)
	dm_Walk(10, BackKey)
	dm_Walk(6, LeftKey)
	dm_Walk(12, BackKey, LeftKey) ;corner align
	sleep 500
	dm_Walk(1.5, RightKey)
	dm_Walk(12.2, FwdKey)
	dm_Walk(14, LeftKey) ; ladder 1 ; 12.5
	dm_Walk(1.5, RightKey, BackKey)
	dm_Walk(15, BackKey)
	dm_Walk(7.5, LeftKey) ;corner align 2
	sleep 500
	dm_Walk(1.75, RightKey)
	dm_Walk(4, FwdKey)
	dm_Walk(22.5, LeftKey) ; ladder 2
	send "{" RotLeft " 2}"
	dm_Walk(40, FwdKey)
	dm_Walk(1, BackKey)
	dm_Walk(20, RightKey) ; additional corner align for haste
	dm_Walk(5, FwdKey)
	dm_Walk(16, LeftKey) ; 5
	dm_Walk(15, FwdKey)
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
	dm_Walk(15, BackKey)
	dm_Walk(3.5, RightKey)
	dm_Walk(2, RightKey, BackKey)
	dm_Walk(1, BackKey)
}
