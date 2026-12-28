if (MoveMethod = "Cannon") {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}{" RightKey " down}{" BackKey " down}"
    HyperSleep(700)
    send "{space 2}"
    HyperSleep(1700)
    send "{" RightKey " up}{" BackKey " up}{space}{" RotRight " 2}"
    Sleep 2000
} else {
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(31, FwdKey)
    dm_Walk(7, FwdKey, LeftKey)
    dm_Walk(33.25, LeftKey)
    dm_Walk(6.75, FwdKey, LeftKey)
    send "{" RotLeft " 2}"
    ;path 230630 noobyguy adjusted line 7
}
