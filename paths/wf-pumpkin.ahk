dm_Walk(9, RightKey)
send "{" RotLeft " 4}"
dm_Walk(9, BackKey)
send "{" BackKey " down}"
send "{" LeftKey " down}"
HyperSleep(2000)
send "{space down}"
HyperSleep(200)
send "{space up}"
HyperSleep(2000)
send "{" BackKey " up}"
send "{" LeftKey " up}"
dm_Walk(36, FwdKey)
dm_Walk(4.5, FwdKey, RightKey)
dm_Walk(4.5, FwdKey, LeftKey)
dm_Walk(27, FwdKey)
dm_Walk(3, FwdKey, LeftKey)
dm_Walk(85.5, FwdKey, , 77)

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
