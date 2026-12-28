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
dm_Walk(4, FwdKey)
send "{" RotLeft " 1}"
dm_Walk(30, FwdKey)
sleep 100
send "{" RotRight " 1}"
dm_Walk(15.7, LeftKey)
dm_Walk(8, FwdKey)
;paths 230629 noobyguy
