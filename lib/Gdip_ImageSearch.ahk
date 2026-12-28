/*
Diablo Macro - image search
Based on Gdip_ImageSearch by MasterFocus (AHK v2 port by SP), CC BY-SA 3.0; Copyright (C) their authors.
Rewritten for Diablo Macro on 2026-12-23: same parameters, results and search orders as the original, with a new search
engine (its C source is in lib\src\search.c) and without copying the whole picture before each search.
*/

;**********************************************************************************
;
; Gdip_ImageSearch()
; by MasterFocus - 02/APRIL/2013 00:30h BRT
; Thanks to guest3456 for helping me ponder some ideas
; Requires GDIP, Gdip_SetBitmapTransColor() and Gdip_MultiLockedBitsSearch()
; http://www.autohotkey.com/board/topic/71100-gdip-imagesearch/
; Ported to AHK v2 by SP
;
; Licensed under CC BY-SA 3.0 -> http://creativecommons.org/licenses/by-sa/3.0/
; I waive compliance with the "Share Alike" condition of the license EXCLUSIVELY
; for these users: tic , Rseding91 , guest3456
;
;==================================================================================
;
; This function searches for pBitmapNeedle within pBitmapHaystack
; The returned value is the number of instances found (negative = error)
;
; ++ PARAMETERS ++
;
; pBitmapHaystack and pBitmapNeedle
;   Self-explanatory bitmap pointers, are the only required parameters
;
; OutputList
;   ByRef variable to store the list of coordinates where a match was found
;
; OuterX1, OuterY1, OuterX2, OuterY2
;   Equivalent to ImageSearch's X1,Y1,X2,Y2
;   Default: 0 for all (which searches the whole haystack area)
;
; Variation
;   Just like ImageSearch, a value from 0 to 255
;   Default: 0
;
; Trans
;   Needle RGB transparent color, should be a numerical value from 0 to 0xFFFFFF
;   Default: blank (does not use transparency)
;
; SearchDirection
;   Haystack search direction
;     Vertical preference:
;       1 = top->left->right->bottom [default]
;       2 = bottom->left->right->top
;       3 = bottom->right->left->top
;       4 = top->right->left->bottom
;     Horizontal preference:
;       5 = left->top->bottom->right
;       6 = left->bottom->top->right
;       7 = right->bottom->top->left
;       8 = right->top->bottom->left
;
; Instances
;   Maximum number of instances to find when searching (0 = find all)
;   Default: 1 (stops after one match is found)
;
; LineDelim and CoordDelim
;   Outer and inner delimiters for the list of coordinates (OutputList)
;   Defaults: "`n" and ","
;
; ++ RETURN VALUES ++
;
; -1001 ==> invalid haystack and/or needle bitmap pointer
; -1002 ==> invalid variation value
; -1003 ==> X1 and Y1 cannot be negative
; -1004 ==> unable to lock haystack bitmap bits
; -1005 ==> unable to lock needle bitmap bits
; any non-negative value ==> the number of instances found
;
;==================================================================================
;
;**********************************************************************************

#Include "%A_LineFile%\..\TextSearch.ahk"
#Include "%A_LineFile%\..\ColorShare.ahk"
#Include "%A_LineFile%\..\OwnPictures.ahk"

Gdip_ImageSearch(pBitmapHaystack, pBitmapNeedle, &OutputList := "", OuterX1 := 0, OuterY1 := 0, OuterX2 := 0, OuterY2 := 0
	, Variation := 0, Trans := "", SearchDirection := 1, Instances := 1, LineDelim := "`n", CoordDelim := ",")
{
	if !(pBitmapHaystack && pBitmapNeedle)
		return -1001
	if !((Variation >= 0) && (Variation <= 255))
		return -1002
	if ((OuterX1 < 0) || (OuterY1 < 0))
		return -1003
	if !((SearchDirection >= 1) && (SearchDirection <= 8))
		SearchDirection := 1
	if (Instances < 0)
		Instances := 0

	; a screen capture has no alpha. Locking it in its own format gives direct access instead of a converted copy
	DllCall("gdiplus\GdipGetImagePixelFormat", "UPtr", pBitmapHaystack, "Int*", &format := 0)
	Gdip_GetImageDimensions(pBitmapHaystack, &hWidth, &hHeight)
	if (Gdip_LockBits(pBitmapHaystack, 0, 0, hWidth, hHeight, &hStride, &hScan, &hBitmapData, 1, (format = 0x22009) ? 0x22009 : 0x26200a)
		|| !hWidth || !hHeight)
		return -1004

	Gdip_GetImageDimensions(pBitmapNeedle, &nWidth, &nHeight)
	copy := 0, original := pBitmapNeedle
	if (IsNumber(Trans) && (Trans >= 0) && (Trans <= 0xFFFFFF))
		copy := pBitmapNeedle := Gdip_CloneBitmapArea(pBitmapNeedle, 0, 0, nWidth, nHeight), Gdip_SetBitmapTransColor(copy, Trans)

	if (Gdip_LockBits(pBitmapNeedle, 0, 0, nWidth, nHeight, &nStride, &nScan, &nBitmapData, 1) || !nWidth || !nHeight)
	{
		if copy
			Gdip_DisposeImage(copy)
		Gdip_UnlockBits(pBitmapHaystack, &hBitmapData)
		return -1005
	}

	; the last position where the needle's first pixel can be, plus one
	OuterX2 := (OuterX2 ? OuterX2 : hWidth) - nWidth + 1
	OuterY2 := (OuterY2 ? OuterY2 : hHeight) - nHeight + 1

	if (Instances = 1)
	{
		found := !Gdip_LockedBitsSearch(hStride, hScan, hWidth, hHeight, nStride, nScan, nWidth, nHeight, &x, &y
			, OuterX1, OuterY1, OuterX2, OuterY2, Variation, SearchDirection)
		; a word that is drawn a little differently now
		if (!found && dm_Text.Needles.Has(pBitmapNeedle))
			found := dm_Text.Find({scan: hScan, stride: hStride, w: hWidth, h: hHeight}, {scan: nScan, stride: nStride, w: nWidth, h: nHeight}
				, &x, &y, OuterX1, OuterY1, OuterX2 + nWidth - 1, OuterY2 + nHeight - 1, dm_Text.Needles[pBitmapNeedle])
		OutputList := found ? x CoordDelim y : ""
		if found
			seenX := x, seenY := y
	}
	else
		found := Gdip_MultiLockedBitsSearch(hStride, hScan, hWidth, hHeight, nStride, nScan, nWidth, nHeight, &OutputList
			, OuterX1, OuterY1, OuterX2, OuterY2, Variation, SearchDirection, Instances, LineDelim, CoordDelim)

	Gdip_UnlockBits(pBitmapHaystack, &hBitmapData)
	Gdip_UnlockBits(pBitmapNeedle, &nBitmapData)
	if IsSet(seenX)
		OwnPictures.Keep(pBitmapHaystack, original, seenX, seenY)
	if copy
		Gdip_DisposeImage(copy)
	return found
}

; Makes every pixel of one colour transparent. Returns the number of pixels changed, or a negative number
Gdip_SetBitmapTransColor(pBitmap, TransColor)
{
	if !pBitmap
		return -2001
	if !((TransColor >= 0) && (TransColor <= 0xFFFFFF))
		return -2002
	Gdip_GetImageDimensions(pBitmap, &W, &H)
	if !(W && H)
		return -2003
	if Gdip_LockBits(pBitmap, 0, 0, W, H, &Stride, &Scan, &Data)
		return -2004
	count := 0
	Loop H
	{
		p := Scan + (A_Index - 1) * Stride
		Loop W
		{
			if ((NumGet(p, "UInt") & 0xFFFFFF) = TransColor)
				NumPut("UInt", TransColor, p), count++
			p += 4
		}
	}
	Gdip_UnlockBits(pBitmap, &Data)
	return count
}

; Finds several matches (Instances = 0 finds all). By MasterFocus, unchanged
Gdip_MultiLockedBitsSearch(hStride,hScan,hWidth,hHeight,nStride,nScan,nWidth,nHeight
,&OutputList:="",OuterX1:=0,OuterY1:=0,OuterX2:=0,OuterY2:=0,Variation:=0
,SearchDirection:=1,Instances:=0,LineDelim:="`n",CoordDelim:=",")
{
    OutputList := ""
    OutputCount := !Instances
    InnerX1 := OuterX1 , InnerY1 := OuterY1
    InnerX2 := OuterX2 , InnerY2 := OuterY2

    ; The following part is a rather ugly but working hack that I
    ; came up with to adjust the variables and their increments
    ; according to the specified Haystack Search Direction
    /*
    Mod(SD,4) = 0 --> iX = 2 , stepX = +0 , iY = 1 , stepY = +1
    Mod(SD,4) = 1 --> iX = 1 , stepX = +1 , iY = 1 , stepY = +1
    Mod(SD,4) = 2 --> iX = 1 , stepX = +1 , iY = 2 , stepY = +0
    Mod(SD,4) = 3 --> iX = 2 , stepX = +0 , iY = 2 , stepY = +0
    SD <= 4   ------> Vertical preference
    SD > 4    ------> Horizontal preference
    */
    ; Set the index and the step (for both X and Y) to +1
    iX := 1, stepX := 1, iY := 1, stepY := 1
    ; Adjust Y variables if SD is 2, 3, 6 or 7
    Modulo := Mod(SearchDirection,4)
    If ( Modulo > 1 )
        iY := 2, stepY := 0
    ; adjust X variables if SD is 3, 4, 7 or 8
    If !Mod(Modulo,3)
        iX := 2, stepX := 0
    ; Set default Preference to vertical and Nonpreference to horizontal
    P := "Y", N := "X"
    ; adjust Preference and Nonpreference if SD is 5, 6, 7 or 8
    If ( SearchDirection > 4 )
        P := "X", N := "Y"
    ; Set the Preference Index and the Nonpreference Index
    i_P := i%P%, i_N := i%N%

    While (!(OutputCount == Instances) && (0 == Gdip_LockedBitsSearch(hStride,hScan,hWidth,hHeight,nStride
    ,nScan,nWidth,nHeight,&FoundX,&FoundY,OuterX1,OuterY1,OuterX2,OuterY2,Variation,SearchDirection)))
    {
        OutputCount++
        OutputList .= LineDelim FoundX CoordDelim FoundY
        Outer%P%%i_P% := Found%P%+step%P%
        Inner%N%%i_N% := Found%N%+step%N%
        Inner%P%1 := Found%P%
        Inner%P%2 := Found%P%+1
        While (!(OutputCount == Instances) && (0 == Gdip_LockedBitsSearch(hStride,hScan,hWidth,hHeight,nStride
        ,nScan,nWidth,nHeight,&FoundX,&FoundY,InnerX1,InnerY1,InnerX2,InnerY2,Variation,SearchDirection)))
        {
            OutputCount++
            OutputList .= LineDelim FoundX CoordDelim FoundY
            Inner%N%%i_N% := Found%N%+step%N%
        }
    }
    OutputList := SubStr(OutputList,1+StrLen(LineDelim))
    OutputCount -= !Instances
    Return OutputCount
}

; Finds one match between already locked bitmaps.
; Returns 0 when found (position in x and y), -4001 when not, -3001 to -3006 when the search area is wrong
Gdip_LockedBitsSearch(hStride, hScan, hWidth, hHeight, nStride, nScan, nWidth, nHeight
	, &x := "", &y := "", sx1 := 0, sy1 := 0, sx2 := 0, sy2 := 0, Variation := 0, sd := 1)
{
	static engine := LoadEngine()
	if (sx2 < sx1)
		return -3001
	if (sy2 < sy1)
		return -3002
	if (sx2 > hWidth - nWidth + 1)
		return -3003
	if (sy2 > hHeight - nHeight + 1)
		return -3004
	if (sx2 = sx1)
		return -3005
	if (sy2 = sy1)
		return -3006
	return DllCall(engine, "Int*", &x := 0, "Int*", &y := 0, "Ptr", hScan, "Ptr", nScan, "Int", nWidth, "Int", nHeight
		, "Int", hStride, "Int", nStride, "Int", sx1, "Int", sy1, "Int", sx2, "Int", sy2, "Int", Variation, "Int", sd, "CDecl Int")

	LoadEngine()
	{
		code := (A_PtrSize = 8)
			? (
			"VUiJ5UFXQVZBVUFUV1ZTSInLSIPsQEiD5PBIgezAAAAARItdOA8RtCTAAAAADxG8JNAAAABEDxGEJOAAAABEDxGMJPAAAABMiU0oRItNeMcB/////0iJVRhMiUUgxwL/////RYXbD45UBgAAi0Uwi1VIMclFMcCFwA+OMQYAAExjXTBIi30oSGPRMcBMjRQX6xNmDx9EAABIg8ABSTnDD4TDBQAAQYsUgonWwe4YdOhFMe2JVCRQRTHSQb//////x0QkQAAAAAAx/0Ux5EGJ1kSJrCSwAAAARImEJJwAAABIiYQkkAAAAEiJ2EiLdShJY8pEiZQkoAAAADHSSAHO6xAPH4AAAAAASIPCAUk503RfRIsUlkSJ08HrGHTrMdsxyUWJ0EWJ9UHT6EHT"
			. "7UUPtu1FD7bARSnoRYnFQffdRQ9I6IPBCEQB64P5GHXURDn7fraJlCSwAAAASIPCAUGJ30GJ/ESJVCRASTnTdaQPHwBEi5QkoAAAAIPHAUQDVUg5fTgPhWP///9Ei4QknAAAAEiJw0QPr0VASIuEJJAAAABED69lQESLrCSwAAAAZg9uVCRQweACSWPQZg9uZCRASJhIAdBCjRStAAAAAEgDRSBIiYQkgAAAAEhj0kljxEgBwkgDVSBIiVQkOESJyYt9aCt9WGYPcNIAg+EDibwkmAAAAGYPcOQAjUH+iYQknAAAALgJAAAASNPoSYnCSInGaUVwAQEBAEGD4gFmD27IuP///wBmD27Yi0VgK0VQZg9wyQBmD3DbAIXAD47fBwAAhf8PjtcHAACL"
			. "TCRQg8ADwfgCQYP5BA+2/USNDIX8////iXwkRA+OegQAAI08hQAAAACLRTBIiV0Q8w9v+0SJvCSQAAAARYnIg+gEiXwkDMHoAkiJdCQQTInWg8ACTI0khQAAAAAPH0AAi0QkDESLbWBEiUQkLEmJ88dEJBwAAAAAQbkBAAAAu/////+D6AREKcBIhfaLdVhBD0XAA0VQQSnFiceJhCSIAAAAuAQAAABBOcVFiehBD07FQYnHjQS9AAAAAEiYRIn5QY1X/0iJRCRIuAEAAADT4IPoAYlEJFQxwPZEJBABD0XCQYnGSGPHSMHgAkSJtCSgAAAASIlEJDDpvgAAAA8fAEGD+AMPjg4HAACLRUBIi0wkSPMPb+oPr8dImEgByEiLjCSAAAAA8w9vNAEP"
			. "EbQksAAAAPMPb4QksAAAAGYP2KwksAAAAGYP2MJmD+vFZg/v7WYP2MFmD9vDZg92xQ9Q0IXSdDNIi0wkOPMPb/TzD28EAWYP2PBmD9jEZg/rxmYP2MFmD9vDZg92xQ9QwCHCQYnSRYXSdV2LhCSgAAAAOcMPhBIGAABBjUEBRDmMJJgAAAAPjgAGAABBicGLRWhBjVQx/4uMJJAAAABEKciDvCScAAAAAQ9HwonHhckPiR7///+LVCRUhdJ0rUWFwH6oRItUJFSLRUCJfCQoQYn2uQEAAABEicYPr8dEic9MY+hIY0VASIlEJCDrFGYPH0QAAI1BAUE5zw+ObAUAAInBRIn6jUH/KcpNhdsPRNA52g+EVAUAAEEPo9Jz1ouEJIgAAABEjQQCi0U4"
			. "QcHgAk1jwE0B6IXAD46LCQAASGNFSEyLTSiJVCRox4QksAAAAAAAAABMA0UgSIlEJHCDfTADD45aCQAA8w9v8bgEAAAAZg/v7esIDx9EAABIidDzRQ9vTIHw80EPb0SA8PNFD2/BZkQP2MBmQQ/YwWZBD+vA80UPb8FmD9jGZkEPctAYZg/bx2ZED3bFZg92xWZBD+vAZg/X0IH6//8AAA+FIv///0iNUARJOdR1oTlFMA+OxwAAAIl0JGRImEyJbCRYiVwkYEyJRCR4QYsUgYnWwe4YD4SFAAAASIt0JHhED7bCixyGD7bzQYn1RSnFRDltcA+MJgQAAEEp8EQ5RXAPjBkEAAAPtveJdCQYD7b2QYnwD7b3RCnGOXVwD4z9AwAAD7b3QSnwRDlF"
			. "cA+M7QMAAMHrEMHqEA+22w+20kGJ2EEp0EQ5RXAPjNEDAAAp2jlVcA+MxgMAAGYPH0QAAEiDwAE5RTAPj1////+LdCRkTItsJFiLXCRgTItEJHhIi1QkIIOEJLAAAAABi4QksAAAAEkB0EiLVCRwSQHROUU4D4WL/v//i1QkaEGJ8OntBwAADx9EAABBg8ABA01IRDtFOA+FDvr//0iLRSBFMdKJdCRAZg/v5ESJVCRQZg/v0kGDz/9IiUQkOEiJhCSAAAAA6UP7//9mDx+EAAAAAABBg8ABAdFEOUU4D4W3+f//SItFIMdEJFAAAAAAZg/v5GYP79LHRCRAAAAAAEG//////0iJRCQ4SImEJIAAAADp9vr//0G4AQAAAEiJXRBFif5NidSNNIUA"
			. "AAAAi0UwRYnFRItFcIm0JJAAAADzRA9vw4PoBMHoAoPAAkjB4AJIiYQkiAAAAIt9WItFaESJbCQoTYnnRIlMJCxFifREKehBjVQ9/0WJxYt9UIO8JJwAAAABRYnID0bQi0VAD6/CiVQkMEiYSImEJLAAAADprwAAAA8fgAAAAACD+AMPjlUFAABIi7QksAAAAI0EnQAAAADzD2/CSJhIAfBIi7QkgAAAAPMPbzwGDxG8JKAAAADzD2+sJKAAAABmD9iEJKAAAABmD9jqZg/rxWYP7+1mD9jBZg/bw2YPdsUPUNCF0nQzSIt0JDjzD2/08w9vBAZmD9jwZg/YxGYP68ZmD9jBZg/bw2YPdsUPUMAh0EGJw0WF23VWQYPoBEGD+PwPhHUBAACLhCSQ"
			. "AAAAugQAAACD6AREKcBNhf9BD0XAjRw4i0VgKdg50A9O0EGJ1kWF5A+JJv///7oBAAAARInx0+KD6gFBidN0roXAfqpBiflEiWQkVDHSRY1W/0SJRCRIRInv6wyDwgFBOdYPjusAAABEidAp0E2F/w9EwkEPo8Nz40SNJBhEi0U4SIuEJLAAAABCjQylAAAAAEhjyUgBwUWFwA+OtgUAAEhjRUhMY21AMfZEiWQkcEyLRShBifRIA00gid5IiUQkeEyJbCRoRYndTIucJIgAAACDfTADD47cAgAA8w9v+bgEAAAAZg/v9usSZpBIjVgETDnbD4TDAgAASInY80EPb2yA8PMPb0SB8PNED2/NZkQP2MhmD9jFZg9y1RhmQQ/rwWYPdu5mD9jHZkEP"
			. "28BmD3bGZg/rxWYP19iB+///AAB0qoPCAUWJ64nzQTnWD48V////RItEJEhBif1Ei2QkVESJz0GD6ARBg/j8D4WL/v//RYnoRItsJChFieZEi0wkLE2J/EGNRQFEOawkmAAAAH5oQYnF6Wj9//9mkIt0JGRMi2wkWI1BAYtcJGBBOc8Pj5v6//8PH4AAAAAAi4QkoAAAAEGJ8EGJ+USJ9jnDD4X2+f//Dx+EAAAAAABEi0QkLEyJ3oXbD4lFBAAAQYPoBEGD+PwPhYr4//+4X/D//w8QtCTAAAAADxC8JNAAAABEDxCEJOAAAABEDxCMJPAAAABIjWXIW15fQVxBXUFeQV9dw2YuDx+EAAAAAABFhcAPjnb5//+LVUBIi0wkMESJRCR4RTHSD7ZE"
			. "JFBEi3VwiVwkcA+v10hj0kgB0UiLlCSAAAAASIlMJGhIAcoxyUiJlCSwAAAADx+AAAAAAEiLnCSwAAAAixyLRA+2w0WJxUEpxUU57g+M8gAAAEGJxUUpxUU57g+M4wAAAA+210GJ1UGJ0ItUJERBKdVFOe4PjMoAAABEKcJBOdYPjL4AAABEi0QkUMHrEA+220HB6BBBid1FD7bARSnFRTnuD4ycAAAAQSnYRTnGD4yQAAAASItcJDhIi1QkaEyNBBNBixSIRA+2RCRAD7baQYndRSnFRTnufGpBKdhFOcZ8Yg+23olUJGSLVCRAQYndD7bWQSnVQYnQRTnufEZBKdhFOcZ8PotcJGSLVCRAwesQweoQRA+260QPtsJEietEKcNBOd58HUUp6EU5"
			. "xnwVQbgBAAAAQdPgRQnCZg8fhAAAAAAASIPBAUE5zw+P4/7//0SLRCR4i1wkcOn/9///McAPHwA5RTAPjqYAAABEiWwkZEiYiXQkWESJZCRgSImMJKAAAABBiwyAic7B7hh0ZEiLtCSgAAAAD7bZizSGRA+25kWJ5UEp3UQ57w+MmwAAAEQp4znfD4yQAAAAifMPtt9BidwPtt1FieVBKd1EOe98ekQp4znffHPB7hDB6RBAD7b2D7bJifMpyznffF4p8TnPfFhIg8ABOUUwf4hEi2wkZIt0JFhEi2QkYEiLjCSgAAAASItEJGhBg8QBSAHBSItEJHhJAcBEOWU4D4VI/P//i0QkMESLdCRwSItdEIlEJBzpowEAAA8fRAAARItcJGSLXCRY6ar7"
			. "//+FwA+ONPv//0hj0w+2RCRQiVwkeEUx20iLtCSwAAAASIuMJIAAAABEiaQkoAAAAEiNNJZIjRQxSIl0JHAxyYnGiwSKRA+20EWJ1EEp9EU55Q+M7AAAAEGJ9EUp1EU55Q+M3QAAAA+23EGJ3EGJ2otcJERBKdxFOeUPjMQAAABEKdNBOd0PjLgAAADB6BBED7bQi0QkUEWJ1MHoEA+2wEEpxEU55Q+MmAAAAEQp0EE5xQ+MjAAAAEiLXCRwSItEJDhEi0wkQEgB2IsciEEPtsFED7bTRYnUQSnERTnlfGREKdBBOcV8XIlcJGgPtt9BidpEicsPtsdFidRBKcRFOeV8QUQp0EE5xXw5i0QkaEWJykHB6hDB6BBFD7bSD7bAQYnERSnURTnlfBlB"
			. "KcJFOdV8EbgBAAAA0+BBCcMPH4AAAAAASIPBAUE5zg+P8f7//0SLpCSgAAAAi1wkeOnX+f//McDpEvf//0GJ8EGJ+Yt8JChEifaJ04l8JBzpivX//4uEJIgAAABBid5Ii10QQQHGSItFGIt8JBxEiTOJODHA6an7//+LRCQwSItdEEWJ5olEJBzr25CQkJCQ"
			) : (
			"VYnlV1ZTg+TwgezgAAAAi0UIi3Uci308xwD/////i0UMxwD/////hfYPjqMFAACLXRiLRRSF2w+OlQUAAImEJNAAAACLfRiJwjHbLo10JgAx9usPjXQmAIPGATn3D4RdBQAAiwSyicHB6Rh06w+vXSCJwcdEJBgAAAAAx4QkuAAAAP////9mD27Rx4QkvAAAAAAAAADHhCSQAAAAAAAAAMeEJKAAAAAAAAAAibQktAAAAImEJLAAAACLhCTQAAAAiZwkgAAAAItdGI22AAAAADHS6w+NdCYAg8IBOdMPhI0AAACLNJCJ8cHpGHTriZQk0AAAADH/McmJhCTAAAAAi5QksAAAAInw0+jT6g+2wA+20inQicL32g9I0IPBCAHXg/kYddqLjCS4AAAA"
			. "i5Qk0AAAAIuEJMAAAAA5z36ai4wkvAAAAImUJKAAAACDwgGJdCQYibwkuAAAAImMJJAAAAA50w+Fev///420JgAAAACDhCS8AAAAAQNFJIuMJLwAAAA5TRwPhUX///+LtCS0AAAAi5wkgAAAAIuMJKAAAACLfTyNBLMDRRBmD25EJBiJRCQ0i4QkkAAAAA+vRSCNBIgDRRCJRCQciflmD3DSAGYPcMAAg+EDjUH+iUQkaLgJAAAA0+iLTTQrTSyJxoPgAYlMJGCJhCS8AAAAaUU4AQEBAGYPbui4////AGYPbtiLRTArRShmD3DtAGYPcMsAhcAPjogDAACFyQ+OgAMAAIucJLAAAACDwAPB+AIPts+JTCQkg/8ED468AwAAjRSF/P///4l0JASJ"
			. "VCQIidONdgCLlCS8AAAAi0QkCMdEJAwAAAAAx4Qk0AAAAP////8p2IXSi1UwiVwkFA9FwwNFKCnCicGJRCQ4uAQAAAA5wonGjQSNAAAAAIlUJFAPTvKJRCQsuAEAAAAx0onx0+CD6AH2RCQEAYlEJCiNRv8PRMK6AQAAAIlEJGyJ8Om6AAAAkIN8JFADD45VBwAAi00gi1wkLPMPb/IPr84B2YtcJDTzD288Cw8RvCTAAAAA8w9vpCTAAAAAZg/YtCTAAAAAZg/Y4mYP6+ZmD+/2Zg/Y5WYP2+FmD3bmD1Dchdt0PIt8JBzzD2/48w9vJA9mD9j8Zg/Y4GYP6+dmD9jlZg/b4WYPduYPUMwhy4mcJMAAAACLjCTAAAAAhcl1YItMJGw5jCTQAAAA"
			. "D4QGAgAAjUoBOVQkYA+O+QEAAInKi000i10si7wkuAAAACnRjVwa/4N8JGgBD0fLic6F/w+JIv///4tMJCiFyXSzi3wkUIX/fquLTCQoiYwkwAAAAItdIPMPb/iJVCQg8w9vwol0JBCLjCTAAAAAicLzD2/XD6/eZg9+XCRkiVwkPLsBAAAA6xCNdgCNQwE52g+ORQEAAInDi7QkvAAAAInXjUP/Kd+F9g9Fx4u8JNAAAACJhCTAAAAAOfgPhBoBAAAPo8FzxYt0JDiLfCQ8Zg9udCRkAfCNBIeLfRxmD3D+AIX/D46fCQAAx0QkMAAAAAADRRDzD2/Y8w9vx4mMJJAAAACLdRSJx4mUJKAAAACJnCS0AAAAZg9+84N9GAMPjl0JAACLRRjzD2/9"
			. "8w9v8GYP7+QPEZwkgAAAAIPoBA8RTCRwg+D8DxFEJECNSAQxwOsULo20JgAAAACQg8AEOcgPhCUEAADzD28Eh/MPbxyG8w9vDIZmD9jYZg/YwWYP68PzD28chmYP2MdmD3LTGGYP28ZmD3bEZg923GYP68NmD9fQgfr//wAAdLCLnCS0AAAAi5QkoAAAAIuMJJAAAADzD29MJHDzD2+EJIAAAACNQwE52g+PvP7//5DzD2/6idDzD2/Qi1QkIGYPblwkZItMJGzzD2/HOYwk0AAAAA+FAf7//420JgAAAACLtCTQAAAAi1wkFIX2D4mkCAAAg+sEg/v8D4Wx/P//jWX0uF/w//9bXl9dw410JgCDwwEDVSQ5XRwPhYH6//+LfTyLRRBmD+/Ax4Qk"
			. "sAAAAAAAAABmD+/Sx0QkGAAAAACJRCQciUQkNMeEJLgAAAD/////6cD7//+NPIX8////weACvgEAAACJRCRAi0U0i00siXQkKIl8JCAp8I1UDv+DfCRoAYt1KA9Hwon6icMPr0UgiVwkLIlEJGzppgAAAJCD+AMPjlIGAACLRCRsi5wkwAAAAPMPb+KNDJiLRCQ08w9vPAgPEbwk0AAAAPMPb7Qk0AAAAGYP2KQk0AAAAGYP2PJmD+vmZg/v9mYP2OVmD9vhZg925g9QxIXAdDyLXCQc8w9v+PMPbyQLZg/Y/GYP2OBmD+vnZg/Y5WYP2+FmD3bmD1DMIcGJjCSgAAAAi5wkoAAAAIXbdWWD6gSD+vwPhPwBAACLRCRAi7wkvAAAALkEAAAAg+gE"
			. "KdCF/w9FwgHwicOJhCTAAAAAi0UwKdg5yA9OyInPi4wkuAAAAIXJD4kb////uwEAAACJ+dPjg+sBiZwkoAAAAHSfhcB+m/MPb/iJVCQw8w9vwrsBAAAAiXUoi4wkvAAAAPMPb9eJvCTQAAAAi5QkoAAAAGYPflwkZOsXLo10JgCNQwE5nCTQAAAAD440AQAAicOLhCTQAAAAjXP/KdiFyQ9Exg+jwnPYi7QkwAAAAIt8JGxmD250JGQB8It1HIlEJDxmD3D+AI0Eh4X2D46lBAAAA0UQi3UUiVwkcPMPb9jHRCQ4AAAAAInH8w9vx2YPfvOJlCS0AAAAiYwkgAAAAIN9GAMPji4GAACLRRjzD2/98w9v8GYP7+QPEZwkoAAAAIPoBA8RjCSQAAAA"
			. "g+D8DxFEJFCNSAQxwOsQLo10JgCDwAQ5yA+ETQMAAPMPbwSH8w9vHIbzD28MhmYP2NhmD9jBZg/rw/MPbxyGZg/Yx2YPctMYZg/bxmYPdsRmD3bcZg/rw2YP19CB+v//AAB0sItcJHCLlCS0AAAA8w9vhCSgAAAAi4wkgAAAAPMPb4wkkAAAAI1DATmcJNAAAAAPj8z+//+LVCQw8w9v+ot1KPMPb9BmD25cJGTzD2/Hg+oEg/r8D4UE/v//i3QkKIt8JCCNRgE5dCRgD46p/P//icbpDv3//412APMPb5wkgAAAAPMPb0wkcPMPb0QkQDlNGA+OpgAAAIl8JHBmD277iwSOicfB7xgPhHwAAACLXCRwixSLiZQkgAAAAA+2vCSAAAAAD7bQifsp"
			. "0zldOA+MtgAAACn6OVU4D4yrAAAAi5QkgAAAAA+2/g+21In7KdM5XTgPjJEAAAAp+jlVOA+MhgAAAIuUJIAAAADB6BAPtsDB6hAPtvqJ+inCOVU4fGop+DlFOHxjjXYAg8EBOU0YD4Vq////i3wkcGYPfvuDRCQwAQN9IItEJDADdSQ5RRwPhbP6//+LdCQQ8w9vwotUJCDzD2/Ti7wkwAAAAIuEJKAAAABmD27biXQkDIm8JNAAAADpW/n//2aQi4wkkAAAAIuUJKAAAADzD2/Di5wktAAAAOnS+f//ZpCLXCRQhdsPji35//8PtowksAAAAItcJCyJVCRwx4QkwAAAAAAAAACJjCS0AAAAi00gibQkgAAAAA+vzomEJKAAAAABy4tMJDSJXCRk"
			. "AdmLXTiJjCSQAAAAMcmNtgAAAACLhCSQAAAAixSIi4QktAAAAA+28on3Kcc5+w+MuAAAACnwOcMPjK4AAACLRCQkD7b2ifcpxzn7D4ybAAAAKfA5ww+MkQAAAIu0JLAAAADB6hAPttLB7hCJ14nwD7bwKfc5+3x0KdY583xui0QkHIt8JGSNFDiLBIoPtlQkGA+28In3Kdc5+3xQKfI503xKi1QkGA+29In3D7bWKdc5+3w4KfI503wyi1QkGMHoEA+2+MHqEIn+D7bSKdY583waKfo503wUugEAAADT4gmUJMAAAACNtgAAAACDwQE5jCSgAAAAD48Y////i7QkgAAAAIuEJKAAAACLVCRw6c/3//+Q8w9vnCSgAAAA8w9vRCRQ8w9vjCSQAAAA"
			. "OU0YD46mAAAAibwkkAAAAGYPbvuLBI6JwsHqGHR6i5wkkAAAAIsUi4mUJKAAAAAPtrwkoAAAAA+20In7KdM5XTgPjJEAAAAp+jlVOA+MhgAAAIuUJKAAAAAPtv4PttSJ+ynTOV04fHAp+jlVOHxpi5QkoAAAAMHoEA+2wMHqEA+2+on6KcI5VTh8TSn4OUU4fEaNtgAAAACDwQE5TRgPhXD///+LvCSQAAAAZg9++4NEJDgBA30gi0QkOAN1JDlFHA+Fifv//4tEJCyJRCQM6cwBAACNdCYAi5QktAAAAIuMJIAAAADzD2/Di1wkcOnd+v//hcAPjjb6//+LjCTAAAAAi0QkbMeEJKAAAAAAAAAAD7acJLAAAACJvCTQAAAAjQSIi0wkNIl1KIlE"
			. "JHAByImcJLQAAAAxyYmEJJAAAACJlCSAAAAAi1U4i4QkkAAAAIu8JLQAAACLBIgPttiJ3in+OfIPjL4AAACJ/ineOfIPjLIAAACLdCQkD7bcid8p9zn6D4yfAAAAi3QkJCneOfIPjJEAAACLnCSwAAAAwegQD7bAwesQicYPttsp3jnyfHYpwznafHCLXCRwi0QkHAHYizyIifgPttgPtkQkGIneKcY58nxRKdg5wnxLifgPttyLRCQYid4PtsQpxjnyfDcp2DnCfDGJ+MHoEA+28ItEJBiJ88HoEA+2wCnDOdp8FynwOcJ8EbgBAAAA0+AJhCSgAAAAjXYAg8EBOYwk0AAAAA+PEv///4u8JNAAAACLlCSAAAAAi3Uo6dj4//8xyekY+///i3Qk"
			. "EPMPb/qJ0PMPb9CLvCTAAAAAi1QkIPMPb8eJdCQMZg9uXCRkibwk0AAAAOk59f//Mcnpcf3//4uEJNAAAACLTCQ4AciJRCQ8i0UIi0wkPIkIi0UMi0wkDIkIjWX0McBbXl9dw5CQkJCQkJCQkJCQkA=="
			)
		DllCall("crypt32\CryptStringToBinary", "Str", code, "UInt", 0, "UInt", 1, "Ptr", 0, "UInt*", &size := 0, "Ptr", 0, "Ptr", 0)
		p := DllCall("VirtualAlloc", "Ptr", 0, "UPtr", size, "UInt", 0x3000, "UInt", 0x04, "Ptr")
		DllCall("crypt32\CryptStringToBinary", "Str", code, "UInt", 0, "UInt", 1, "Ptr", p, "UInt*", &size, "Ptr", 0, "Ptr", 0)
		DllCall("VirtualProtect", "Ptr", p, "UPtr", size, "UInt", 0x20, "UInt*", &old := 0) ; run only, no longer writable
		return p
	}
}
