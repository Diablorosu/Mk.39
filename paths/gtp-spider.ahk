if (MoveMethod = "walk") {
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(37.5, FwdKey)
    dm_Walk(38, LeftKey, FwdKey)
    dm_Walk(9, BackKey, RightKey)
}
else {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}{" BackKey " down}"
    HyperSleep(1050)
    send "{space 2}"
    HyperSleep(300)
    send "{" BackKey " up}{space}{" RotLeft " 4}"
    Sleep 1500
    dm_Walk(20, FwdKey)
    dm_Walk(10, FwdKey, LeftKey)
    dm_Walk(10, LeftKey)
    dm_Walk(9, BackKey, RightKey)
}
;path 230729 noobyguy
