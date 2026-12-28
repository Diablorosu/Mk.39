dm_Walk(13.5, FwdKey)   ;move to rear of mushroom field
dm_Walk(27, LeftKey)    ;walk to corner near fence
send "{" RotLeft " 4}"
dm_Walk(11.5, LeftKey)  ;align with SpawnLocation
dm_Walk(72, FwdKey, , 67)     ;walk towards hives

switch HiveSlot
    {
    case 3:
    dm_Walk(2.7, BackKey) ;center on hive pad 3

    case 4, 5, 6:
    dm_Walk(4.2, BackKey) ;in line with the hive pads. These are to the left, so there is no need to go to the ramp first

    default:
    dm_Walk(1.5, BackKey) ;walk backwards to avoid thicker hives
    dm_Walk(35, RightKey) ;walk to ramp
    dm_Walk(2.7, BackKey) ;center with hive pads
    }

; [2024-01-15/rpertusio] Avoid using corner (Hive 1 and ramp) where character gets stuck after 2024-01-12 BSS update
; [2024-01-15/rpertusio] Aligns with default SpawnLocation, saves walking if player chose Hive 3
