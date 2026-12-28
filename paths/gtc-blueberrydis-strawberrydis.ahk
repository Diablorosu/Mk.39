; from the Blueberry Dispenser through the portal beside it, which comes out behind the Red Cannon, and on to the Strawberry Dispenser
send "{" RotLeft " 1}"
HyperSleep(100)
dm_Walk(3, FwdKey)
dm_Walk(5, LeftKey)
dm_Walk(6, FwdKey)
send "{" RotRight " 2}"
Loop 2 { ; the portal needs a moment before it answers to E
	HyperSleep(700)
	send "{" SC_E " down}"
	HyperSleep(100)
	send "{" SC_E " up}"
}
HyperSleep(1500)
; the portal comes out behind the Honey Wreath of Beesmas: first past its left side, then right to the block that the Strawberry
; Dispenser route climbs, and on like that route
dm_Walk(4, LeftKey)
dm_Walk(8, BackKey)
dm_Walk(22, RightKey)
send "{space down}"
HyperSleep(300)
send "{space up}"
dm_Walk(6, RightKey)
HyperSleep(500)
send "{" RotRight " 2}"
send "{space down}"
HyperSleep(100)
send "{space up}"
dm_Walk(3, FwdKey)
HyperSleep(1000)
send "{space down}{" RightKey " down}"
HyperSleep(100)
send "{space up}"
HyperSleep(300)
send "{space}{" RightKey " up}"
HyperSleep(1000)
dm_Walk(7.5, BackKey, RightKey)
