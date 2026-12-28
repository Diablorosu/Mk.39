if (MoveMethod = "Cannon") {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}{" BackKey " down}"
    HyperSleep(100)
    send "{e up}"
    HyperSleep(1075)
    send "{space 2}{" BackKey " up}"
    HyperSleep(300)
    send "{space}{" RotRight " 4}"
    sleep 2000
} else {
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(31.5, FwdKey)
    dm_Walk(13, LeftKey, FwdKey)
    ;path 230630 noobyguy adjusted line 7
    ;path 250927 dully176 - calibrated cannon path
}
