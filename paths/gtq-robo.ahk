; to robo, written for Diablo Macro 2026-12-26
dm_gotoramp()
dm_gotocannon()
send "{e down}"
HyperSleep(100)
send "{e up}{" RightKey " down}"
HyperSleep(530)
send "{space 2}"
send "{" RightKey " up}"
HyperSleep(3500)
send "{space}"
Sleep 1200
dm_Walk(20, RightKey, FwdKey)
dm_Walk(8.5, BackKey)
send "{space down}"
HyperSleep(200)
send "{space up}{" RightKey " down}"
HyperSleep(250)
send "{" RightKey " up}"
Sleep 1000
dm_Walk(2, BackKey)
send "{space down}{" RightKey " down}"
HyperSleep(200)
send "{space up}"
Walk(6)
send "{space down}"
HyperSleep(200)
send "{space up}"
Walk(5)
send "{space down}"
HyperSleep(200)
send "{space up}"
Walk(3)
send "{" RightKey " up}"
dm_Walk(4, BackKey)
Sleep 700
