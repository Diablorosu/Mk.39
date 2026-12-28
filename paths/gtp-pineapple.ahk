If (HiveBees >= 25) && (MoveMethod = "cannon")
{
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}"
    HyperSleep(500)
    send "{" RotRight " 4}{" RightKey " down}"
    HyperSleep(1000)
    send "{space}"
    HyperSleep(500)
    send "{space}"
    HyperSleep(2900)
    send "{" RightKey " up}{" FwdKey " down}{" LeftKey " down}"
    HyperSleep(1600)
    send "{space}"
    HyperSleep(1000)
    dm_Walk(14, FwdKey, LeftKey)
    dm_Walk(10, FwdKey)
    dm_Walk(7, BackKey, RightKey)
}
else {
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(30, FwdKey)
    dm_Walk(20, FwdKey, RightKey)
    send "{" RotRight " 2}"
    dm_Walk(43.5, FwdKey)
    dm_Walk(18, RightKey)
    dm_Walk(6, FwdKey)
    send "{" RotLeft " 2}"
    dm_Walk(66, FwdKey)
    dm_Walk(19, FwdKey, LeftKey)
    dm_Walk(7, BackKey, RightKey)
}
;path 230212 zaappiix
;path 230729 noobyguy: If (HiveBees < 25) && (MoveMethod = "cannon") & walk path
;path ferox7274: cannon path
