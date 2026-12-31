dm_KeepNewest(pattern, keep)
{
	files := "", count := 0
	Loop Files pattern
		files .= A_LoopFileTimeModified "|" A_LoopFileFullPath "`n", count++
	if (count > keep)
		Loop Parse Sort(RTrim(files, "`n"), "R"), "`n"
			if (A_Index > keep)
				try FileDelete StrSplit(A_LoopField, "|")[2]
}
