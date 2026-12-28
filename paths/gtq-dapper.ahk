; to dapper, written for Diablo Macro 2026-12-26
if (MoveMethod = "walk")
{
	dm_gotoramp()
	dm_Walk(67.5, BackKey, LeftKey)
	send "{" RotRight " 4}"
	dm_Walk(45, FwdKey)
	send "{" RotRight " 2}"
	dm_Walk(58.5, FwdKey)
	dm_Walk(18, RightKey)
	send "{" FwdKey " down}"
	HyperSleep(200)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	HyperSleep(800)
	send "{" FwdKey " up}{" RotLeft " 2}"
	dm_Walk(63, FwdKey)
	send "{" RotRight " 2}"
	dm_Walk(45, FwdKey)
	send "{" RotLeft " 2}"
	dm_Walk(27, FwdKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(3, FwdKey)
	dm_Walk(10, FwdKey, RightKey)
	dm_Walk(8, FwdKey, LeftKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(3.5, FwdKey, LeftKey)
	send "{" RotRight " 1}"
	dm_Walk(3, FwdKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(6, FwdKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{" RotLeft " 2}{e down}"
	HyperSleep(100)
	send "{e up}{" FwdKey " down}"
	HyperSleep(2000)
	send "{space 2}"
	HyperSleep(2800)
	send "{" LeftKey " down}"
	HyperSleep(900)
	send "{" LeftKey " up}"
	HyperSleep(1000)
	send "{" FwdKey " up}"
	HyperSleep(650)
	send "{space}"
	HyperSleep(1000)
	send "{" RotLeft " 2}"
	dm_Walk(36, FwdKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(3, FwdKey)
	dm_Walk(10, FwdKey, RightKey)
	dm_Walk(8, FwdKey, LeftKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(3.5, FwdKey, LeftKey)
	send "{" RotRight " 1}"
	dm_Walk(3, FwdKey)
	send "{space down}"
	HyperSleep(100)
	send "{space up}"
	dm_Walk(6, FwdKey)
}
dm_Walk(3, BackKey)
dm_Walk(11.3, RightKey)
dm_Walk(16, FwdKey)
Sleep 1500
dm_Walk(9, FwdKey)
dm_Walk(6.5, RightKey)
send "{space down}"
HyperSleep(100)
send "{space up}"
dm_Walk(6, FwdKey)
Sleep 700
