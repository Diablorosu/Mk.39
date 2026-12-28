if (MoveMethod = "Cannon") {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}"
    Sleep 2800
    dm_Walk(6, FwdKey)
    dm_Walk(1, RightKey)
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
    dm_Walk(85, FwdKey)
    dm_Walk(45, RightKey)
    dm_Walk(50, BackKey)
    dm_Walk(60, RightKey)
    dm_Walk(15.75, FwdKey, LeftKey)
    dm_Walk(13.5, FwdKey)
    send "{" RotRight " 4}"
    ;path 230630 noobyguy -added corneralign and tweaked slightly 
    ;path 250927 dully176 - removed glider at end of cannon
}
