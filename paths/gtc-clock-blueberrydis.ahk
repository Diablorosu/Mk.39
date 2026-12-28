; from the Wealth Clock down past the Blue Flower Field, through the door of the Blue HQ and to the Blueberry Dispenser
dm_Walk(25, RightKey)
dm_Walk(45, BackKey)
dm_Walk(8, FwdKey)
send "{" RotLeft " 2}"
HyperSleep(100)
;inside
dm_Walk(17, FwdKey)
dm_Walk(16, RightKey)
dm_Walk(5, LeftKey)
dm_Walk(8, FwdKey)
send "{" RotRight " 1}" ; the way its own route ends
Sleep 500
