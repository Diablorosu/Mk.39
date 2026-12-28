if (MoveMethod = "walk")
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
    dm_Walk(3.75, RightKey)
    dm_Walk(38, FwdKey)
    send "{" RotLeft " 4}"
    dm_Walk(14, RightKey)
    dm_Walk(15, FwdKey, LeftKey)
    dm_Walk(1, BackKey)
    HyperSleep(200)
    dm_Walk(16, RightKey)
    dm_Walk(49, FwdKey)
    send "{" RotLeft " 4}"
    dm_Walk(10, RightKey)
    dm_Walk(12, RightKey, FwdKey)
    dm_Walk(7, BackKey, LeftKey)
    send "{" RotLeft " 2}"
}
else {
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}{" RightKey " down}"
    HyperSleep(550)
    send "{space 2}"
    HyperSleep(2500)
    send "{" RightKey " up}{space}{" RotLeft " 4}"
    HyperSleep(1000)
    dm_Walk(17, FwdKey)
    dm_Walk(10, RightKey)
    dm_Walk(8, FwdKey, RightKey)
    dm_Walk(8, FwdKey)
    dm_Walk(7, BackKey, LeftKey)
    send "{" RotLeft " 2}"
}
;path 230729 noobyguy
