if (MoveMethod = "walk") {
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(31, FwdKey)
    dm_Walk(7, FwdKey, LeftKey)
    dm_Walk(30.25, LeftKey)
    dm_Walk(35, FwdKey, LeftKey)
    dm_Walk(3, BackKey, RightKey)
}
else {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}{" RightKey " down}{" BackKey " down}"
    HyperSleep(750)
    send "{space 2}"
    HyperSleep(1000)
    send "{" RightKey " up}{" BackKey " up}"
    HyperSleep(800)
    send "{space}{" RotRight " 2}"
    Sleep 2000
    dm_Walk(10, FwdKey, RightKey)
    dm_Walk(15, RightKey)
    dm_Walk(15, FwdKey)
    dm_Walk(3, BackKey, LeftKey)
}
;path 230729 noobyguy
; edited by Lorddrak
