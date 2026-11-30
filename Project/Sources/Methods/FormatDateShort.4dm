// FormatDateShort — compact 2026/12/1 form for list box columns; empty text
// for a null date (the parameter is a Variant: passing NULL to a Date
// parameter raises error 54).
#DECLARE($day : Variant) -> $text : Text

If ($day=Null) || ($day=!00-00-00!)
	$text:=""
Else
	$text:=String(Year of($day))+"/"+String(Month of($day))+"/"+String(Day of($day))
End if
