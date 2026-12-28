; to the Blue Cannon on the rock between Rose and gate 15: with the Red Cannon and the parachute
dm_gotoramp()
dm_gotocannon()
send "{" RotRight " 2}"
send "{e down}{" FwdKey " down}"
HyperSleep(100)
send "{e up}"
HyperSleep(580)
send "{space 2}{" FwdKey " up}"
HyperSleep(2100)
send "{" RightKey " down}"
HyperSleep(1300)
send "{space}{" RightKey " up}"
HyperSleep(2000)
dm_Walk(2.5, FwdKey)
dm_Walk(20, RightKey) ; to the rock beside the cannon
dm_Walk(7, LeftKey)
Sleep 500
