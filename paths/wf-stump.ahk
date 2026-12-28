dm_Walk(40.5, RightKey)
send "{" RotRight " 2}"
dm_Walk(22.5, RightKey)
dm_Walk(22.5, BackKey)
dm_Walk(13, RightKey)
dm_Walk(40.5, FwdKey)
dm_Walk(5.5, BackKey)
dm_Walk(10, RightKey)
if (HiveBees < 12) { ;walk
	dm_Walk(12, FwdKey)
	dm_Walk(8, RightKey)
	send "{" RotRight " 2}"
	send "{" FwdKey " down}"
	send "{space down}"
	Hypersleep(200)
	send "{space up}"
	send "{" FwdKey " up}"
	dm_walk(30, FwdKey)
	dm_walk(3, BackKey)
	send "{" RotLeft " 2}"
	dm_walk(30, FwdKey)
	dm_Walk(4.5, BackKey)
	dm_Walk(40.5, RightKey)
	dm_Walk(40.5, FwdKey)
	dm_Walk(34.5, RightKey)
	dm_Walk(27, FwdKey)
	}
else { ;use yellow cannon
    send "{space down}"
    Hypersleep(50)
    send "{space up}"
    dm_walk(4, rightkey)
    Hypersleep(1100)
    send "{e down}"
    HyperSleep(100)
    send "{e up}"
    Hypersleep(3000)
    dm_Walk(34, FwdKey)
    }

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
; [2024-01-15/rpertusio] Now can walk without yellow cannon if < 12 bees
; [2024-01-15/rpertusio] Aligns with default SpawnLocation, saves walking if player chose Hive 3
