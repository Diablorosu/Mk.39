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
send "{" RotRight " 2}"
Sleep 200
send "{space down}"
HyperSleep(100)
send "{space up}"
dm_Walk(3, FwdKey)
Sleep 1000
send "{space down}{" RightKey " down}"
HyperSleep(100)
send "{space up}"
HyperSleep(300)
send "{space}{" RightKey " up}"
HyperSleep(1000)
dm_Walk(4, RightKey)
dm_Walk(14, FwdKey)
dm_Walk(8, RightKey)
dm_Walk(5, LeftKey)
