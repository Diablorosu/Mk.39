; to spirit, written for Diablo Macro 2026-12-26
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
dm_Walk(5, FwdKey)
dm_Walk(3, RightKey)
send "{space down}"
HyperSleep(300)
send "{space up}"
dm_Walk(6, FwdKey)
dm_Walk(2, LeftKey, FwdKey)
dm_Walk(8, FwdKey)
Send "{" FwdKey " down}{" RightKey " down}"
Walk(11)
send "{space down}{" RightKey " up}"
HyperSleep(200)
send "{space up}"
HyperSleep(1100)
send "{space down}"
HyperSleep(200)
send "{space up}"
Walk(18)
; along the foot of the bears' ledge to the right first: at its left end, by the palm tree, a gift stands in the way during Beesmas
Send "{" FwdKey " up}{" RightKey " down}"
Walk(6)
Send "{" RightKey " up}{" FwdKey " down}"
send "{space down}"
HyperSleep(200)
send "{space up}"
Walk(26)
Send "{" FwdKey " up}"
dm_Walk(11, BackKey)
dm_Walk(6, RightKey)
dm_Walk(4, BackKey)
Sleep 500
