if (MoveMethod = "Cannon") {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}{" RightKey " down}{" BackKey " down}"
    HyperSleep(950)
    send "{space 2}"
    HyperSleep(2700)
    send "{" RightKey " up}"
    HyperSleep(500)
    send "{" BackKey " up}"
    HyperSleep(600)
    send "{space}{" RotLeft " 4}"
    Sleep 1500
} else {
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(31, FwdKey)
    dm_Walk(7.8, LeftKey)
    dm_Walk(10, BackKey)
    dm_Walk(5, RightKey)
    dm_Walk(1.5, FwdKey)
    dm_Walk(60, LeftKey)
    dm_Walk(3.75, RightKey)
    dm_Walk(38, FwdKey)
    dm_Walk(18, RightKey, FwdKey)
    dm_Walk(10, FwdKey)
    ;path 230630 noobyguy
}
