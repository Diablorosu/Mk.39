; going to blue portal
dm_Walk(15, LeftKey)
dm_Walk(25, FwdKey)
dm_Walk(7, RightKey)
dm_Walk(5, BackKey)
dm_Walk(15, RightKey)
dm_Walk(3, FwdKey)
dm_Walk(17, RightKey)
dm_Walk(8, LeftKey)
dm_Walk(8, RightKey)
dm_Walk(45, FwdKey)
dm_Walk(10, RightKey)
dm_Walk(4, BackKey)
dm_Walk(3, LeftKey)

; blue portal
send("{" RotRight " 2}")
Sleep(200)
send("{" SC_E " down}")
Sleep(50)
send("{" SC_E " up}")
HyperSleep(1500)

; going to hive
dm_Walk(5, RightKey)
dm_walk(2, LeftKey)
dm_Walk(5, BackKey, LeftKey)
dm_Walk(22, LeftKey)
dm_Walk(3, RightKey)
dm_Walk(8, BackKey)
dm_Walk(10, LeftKey)

; hive
dm_Walk(10, RightKey)
dm_Walk(5, FwdKey)
dm_Walk(4, BackKey)

; made by Lorddrak