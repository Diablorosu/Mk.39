send "{" RotRight " 2}"
dm_Walk(13.5, FwdKey)
dm_Walk(35, RightKey) ; far enough to pass the board, short of the gap between hive 1 and the ramp
dm_Walk(28, FwdKey)
dm_Walk(1.5, BackKey) ;walk backwards to avoid thicker hives
dm_Walk(35, RightKey) ;walk to ramp
dm_Walk(2.7, BackKey) ;center with hive pads

; [2024-01-15/rpertusio] Avoid using corner (Hive 1 and ramp) where character gets stuck after 2024-01-12 BSS update
; [2024-01-15/rpertusio] Aligns with default SpawnLocation, saves walking if player chose Hive 3
; [2024-02-08/misc] Modified to improve compatibility with variable return path start locations, e.g. planter
