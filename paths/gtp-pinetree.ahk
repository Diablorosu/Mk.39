If (MoveMethod = "walk")
{
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(31, FwdKey)
    dm_Walk(7.8, LeftKey)
    dm_Walk(10, BackKey)
    dm_Walk(5, RightKey)
    dm_Walk(1.5, FwdKey)
    dm_Walk(60, LeftKey)
    dm_Walk(45, FwdKey)
    dm_walk(3, BackKey)
    dm_Walk(3, LeftKey)
    dm_Walk(47, LeftKey, FwdKey)
    send "{" RotLeft " 2}"
    dm_Walk(9, RightKey)
    dm_Walk(9, FwdKey)
    dm_walk(3, LeftKey)
    dm_walk(3, BackKey)
}
else {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}{" RightKey " down}{" BackKey " down}"
    HyperSleep(925)
    send "{space 2}"
    HyperSleep(5000)
    send "{" BackKey " up}{" RightKey " up}{space}"
    Sleep 1000
    send "{" RotRight " 3}{" FwdKey " down}{space down}"
    HyperSleep(300)
    send "{space up}"
    send "{space}"
    HyperSleep(2000)
    send "{" FwdKey " up}{" RotLeft " 1}"
    dm_Walk(15, RightKey)
    dm_Walk(15, FwdKey)
    dm_walk(3, LeftKey)
    dm_walk(3, BackKey)
}
;path 230212 zaappiix
;path 230729 noobyguy
; edited by Lorddrak