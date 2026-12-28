if (MoveMethod = "walk")
{
    dm_gotoramp()
    dm_Walk(67.5, BackKey, LeftKey)
    send "{" RotRight " 4}"
    dm_Walk(31.5, FwdKey)
    dm_Walk(9, LeftKey)
    dm_Walk(9, BackKey)
    dm_Walk(58.5, LeftKey)
    dm_Walk(49.5, FwdKey)
    dm_Walk(3.375, LeftKey)
    dm_Walk(36, FwdKey)
    dm_Walk(54, RightKey)
    dm_Walk(54, BackKey)
    dm_Walk(58.5, RightKey)
    dm_Walk(3, LeftKey)
    dm_Walk(57, FwdKey)
    dm_Walk(16, LeftKey)
}
else
{
    dm_gotoramp()
    dm_gotocannon()
    send "{" SC_E " down}"
    HyperSleep(100)
    send "{" SC_E " up}{" LeftKey " down}{" BackKey " down}"
    HyperSleep(1400)
    send "{" SC_Space " 2}"
    HyperSleep(1100)
    send "{" LeftKey " up}"
    HyperSleep(650)
    send "{" BackKey " up}{" SC_Space "}{" RotRight " 4}"
    Sleep 1500
    dm_Walk(4, RightKey, FwdKey)
    dm_Walk(23, FwdKey)
    dm_Walk(9, LeftKey)
}
dm_Walk(3, FwdKey)
dm_Walk(8, LeftKey)
dm_Walk(3.6, RightKey)
dm_Walk(41, FwdKey)
send "{" SC_Space " down}"
HyperSleep(100)
send "{" SC_Space " up}"
dm_Walk(8.8, FwdKey)
send "{" RotRight " 2}"
dm_Walk(25.6, FwdKey)

; moon jumps
Jump([5, FwdKey])
send "{" RotRight "}"
dm_Walk(2, FwdKey)
Jump([5, FwdKey])
send "{" RotRight "}"
dm_Walk(1.5, FwdKey, LeftKey)
dm_Walk(2, FwdKey)
Jump([2.5, FwdKey], [2.5, FwdKey, LeftKey])
dm_Walk(2, FwdKey)
Jump([5, FwdKey])
dm_Walk(2, FwdKey)
Jump([2, FwdKey, RightKey], [3, FwdKey])
send "{" RotRight "}"
dm_Walk(2, FwdKey)
Jump([2.5, FwdKey, LeftKey], [2, FwdKey])
dm_Walk(2, FwdKey)
Jump([5, FwdKey])
dm_Walk(2, FwdKey)
Jump([4, FwdKey])
send "{" RotRight "}"
dm_Walk(2, FwdKey)
Jump([8, FwdKey])
dm_Walk(4, FwdKey)
dm_Walk(8, FwdKey, LeftKey)
dm_Walk(4.9, RightKey)
send "{" RotLeft " 2}"
; the middle is a little higher than the round tops beside it: step on and off it at the back, where they are level,
; and go round the front of the pillar and the list of names that stands there in winter
dm_Walk(3, RightKey)
dm_Walk(4.2, BackKey)
dm_Walk(12, RightKey)
dm_Walk(4.2, FwdKey)
dm_Walk(2, RightKey)
Jump([3, FwdKey, RightKey], [1, RightKey])
Sleep 500

; jump function
Jump(movements*) {
    DllCall("GetSystemTimeAsFileTime", "int64p", &jumped:=0)
    send "{" SC_Space " down}"
    Sleep 100
    send "{" SC_Space " up}"
    for params in movements
        dm_Walk(params*)
    DllCall("GetSystemTimeAsFileTime", "int64p", &current:=0)
    Sleep Max(1400-(current-jumped)//10000, -1)
}

; [3 Mar 2024 / SP] First version of gtc-nightmm, first half from gtc-lidart zaappiix
