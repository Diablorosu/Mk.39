if (MoveMethod = "cannon")
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" RightKey " down}"
	HyperSleep(1200)
	send "{space 2}"
	send "{" RightKey " up}"
	HyperSleep(6000)
	dm_Walk(22, RightKey)
	dm_Walk(7, LeftKey)
	dm_Walk(11, BackKey)
	send "{space down}"
	dm_Walk(1.5, BackKey)
	send "{space up}"
	dm_Walk(1.5, BackKey)
	send "{space down}"
	dm_Walk(1.5, BackKey)
	send "{space up}"
	dm_Walk(14, BackKey) ; up against the stand, wherever the cannon landed
	dm_Walk(4.5, FwdKey) ; past the front of the plate, then beside its middle
	dm_Walk(6.2, LeftKey)
	HyperSleep(400)
	; the plate is a step up. One jump only: a second one in the air opens the glider
	send "{space down}"
	dm_Walk(1.5, BackKey)
	send "{space up}"
	dm_Walk(2, BackKey)
	HyperSleep(2000)
}
else
{
	dm_gotoramp()
	dm_Walk(67.5, BackKey, LeftKey)
	send "{" RotRight " 4}"
	dm_Walk(31.5, FwdKey)
	dm_Walk(9, LeftKey)
	dm_Walk(9, BackKey)
	dm_Walk(58.5, LeftKey)
	dm_Walk(49.5, FwdKey)
	dm_Walk(2.25, BackKey, LeftKey)
	dm_Walk(36, LeftKey)
	send "{" RotLeft " 2}"
	send "{" FwdKey " down}"
	send "{space down}"
	HyperSleep(300)
	send "{space up}"
	HyperSleep(500)
	send "{" RotRight " 2}"
	HyperSleep(1000)
	send "{space down}"
	HyperSleep(300)
	send "{space up}"
	Walk(6)
	send "{" FwdKey " up}"
	dm_Walk(6, RightKey)
	dm_Walk(7, FwdKey)
	dm_Walk(6, LeftKey)
	dm_Walk(3, RightKey)
	dm_Walk(32, FwdKey)
	dm_Walk(4, BackKey)
    dm_Walk(8, LeftKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(4, LeftKey)
    Sleep 500
    send "{space down}"
	HyperSleep(100)
	send "{space up}"
    dm_Walk(6, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(12, FwdKey)
    send "{space down}"
	HyperSleep(100)
	send "{space up}"
    dm_Walk(14, FwdKey, LeftKey)
    dm_Walk(3, FwdKey)
}

; edited by Lorddrak