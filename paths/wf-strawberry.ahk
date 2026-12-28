Send "{" RotLeft " 2}"
dm_Walk(12, BackKey)            ;walk back against wall
dm_Walk(15, BackKey, LeftKey)   ;move to corner (betwen strawberry & vicious bee)
dm_Walk(18, LeftKey)            ;ensure against vicious bee platform
dm_Walk(15, FwdKey)             ;move forward past vicious bee platform
dm_Walk(6, LeftKey)             ;align with SpawnLocation
dm_Walk(95, FwdKey, , 79)             ;walk towards hives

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

;zaappiix 230203
; [2024-01-15/rpertusio] Avoid using corner (Hive 1 and ramp) where character gets stuck after 2024-01-12 BSS update
; [2024-01-15/rpertusio] No longer uses the Instant Converter corner to align
; [2024-01-15/rpertusio] Aligns with default SpawnLocation, saves walking if player chose Hive 3
