if (MoveMethod = "walk") 
{
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(23.5, FwdKey)
    dm_Walk(31.5, FwdKey, RightKey)
    dm_Walk(10, RightKey)
    send "{" RotRight " 2}"
    dm_Walk(30, FwdKey)
    dm_Walk(15, LeftKey)
    dm_Walk(3, FwdKey)
    dm_Walk(1, RightKey)
    dm_Walk(3, BackKey)
}
else {
    dm_gotoramp()
    dm_gotocannon()
    send "{" RotLeft " 2}{e down}"
    HyperSleep(100)
    send "{e up}{" FwdKey " down}"
    HyperSleep(800)
    send "{" SC_space " 2}"
    HyperSleep(3000)
    send "{" FwdKey " up}{" LeftKey " down}"
    HyperSleep(1000)
    send "{" SC_space "}"
    send "{" LeftKey " up}"
    HyperSleep(1000)
    dm_Walk(25, LeftKey)
    dm_Walk(30, FwdKey)
    dm_Walk(1, RightKey)
    dm_Walk(3, BackKey)
}
;path 230729 noobyguy
; edit by Lorddrak
