dm_Walk(42, RightKey)
send "{" RotLeft " 4}"
dm_Walk(45, FwdKey)
dm_Walk(50, LeftKey)
dm_Walk(49, FwdKey, , 49)
send "{" RotRight " 2}"
dm_Walk(13.5, FwdKey)
dm_Walk(1.5, BackKey) ;walk backwards to avoid thicker hives
dm_Walk(10, RightKey) ;walk to ramp
dm_Walk(2.7, BackKey) ;center with hive pads

; [2024-01-15/rpertusio] Avoid using corner (Hive 1 and ramp) where character gets stuck after 2024-01-12 BSS update
; [2024-01-15/rpertusio] Updated camera angle to 'follow' user to hive, less disorienting
