; to onett, written for Diablo Macro 2026-12-26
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
	dm_Walk(3.375, LeftKey)
	dm_Walk(36, FwdKey)
	dm_Walk(54, RightKey)
	dm_Walk(54, BackKey)
	dm_Walk(58.5, RightKey)
	dm_Walk(3, LeftKey)
	dm_Walk(57, FwdKey)
	dm_Walk(16, LeftKey)
}
else
{
	dm_gotoramp()
	dm_gotocannon()
	send "{e down}"
	HyperSleep(100)
	send "{e up}{" LeftKey " down}{" BackKey " down}"
	HyperSleep(1400)
	send "{space 2}"
	HyperSleep(1100)
	send "{" LeftKey " up}"
	HyperSleep(650)
	send "{" BackKey " up}{space}{" RotRight " 4}"
	Sleep 1500
	dm_Walk(4, RightKey, FwdKey)
	dm_Walk(23, FwdKey)
	dm_Walk(9, LeftKey)
}
dm_Walk(3, FwdKey)
dm_Walk(8, LeftKey)
dm_Walk(3.6, RightKey)
dm_Walk(41, FwdKey)
send "{space down}"
HyperSleep(100)
send "{space up}"
dm_Walk(21, FwdKey)
send "{space down}"
HyperSleep(100)
send "{space up}"
dm_Walk(3, FwdKey)
Sleep 1000
;path 230212 zaappiix
dm_Walk(10, LeftKey)
dm_Walk(1, FwdKey)
Sleep 500
