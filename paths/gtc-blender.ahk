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
    dm_Walk(25, RightKey)
    Hypersleep(200)
    send "{" RotRight " 2}"
    Hypersleep(200)
    ;inside badge shop
    dm_Walk(15, FwdKey)
    dm_Walk(1, FwdKey, RightKey)
    ;align with corner
    dm_Walk(7, FwdKey)
    dm_Walk(8, BackKey) ; past the front of the Mega Memory Match, its board holds the character
    dm_Walk(26, LeftKey)
    dm_Walk(6, FwdKey)
    dm_Walk(1, FwdKey, LeftKey)
    HyperSleep(300)
}
else
{
    dm_gotoramp()
    dm_gotocannon()
    send "{e down}"
    HyperSleep(100)
    send "{e up}{" RightKey " down}{" BackKey " down}"
    HyperSleep(925)
    send "{space 2}"
    HyperSleep(2850)
    send "{" BackKey " up}"
    HyperSleep(1450)
    send "{space}{" RightKey " up}"
    HyperSleep(600)
    ;corner align
    dm_Walk(10, FwdKey, LeftKey)
    dm_Walk(10, LeftKey, FwdKey)
    dm_Walk(1, BackKey)
    HyperSleep(200)
    dm_Walk(25, RightKey)
    Hypersleep(200)
    send "{" RotRight " 2}"
    Hypersleep(200)
    ;inside badge shop
    dm_Walk(15, FwdKey)
    dm_Walk(1, FwdKey, RightKey)
    ;align with corner
    dm_Walk(7, FwdKey)
    dm_Walk(8, BackKey) ; past the front of the Mega Memory Match, its board holds the character
    dm_Walk(26, LeftKey)
    dm_Walk(6, FwdKey)
    dm_Walk(1, FwdKey, LeftKey)
    HyperSleep(300)
}