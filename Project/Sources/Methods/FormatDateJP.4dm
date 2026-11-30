// FormatDateJP — formats a date as 2026年12月1日; empty text for a null date.
// The parameter is a Variant because NULL dates (e.g. an unsent invoice's
// 送付日) are common; passing NULL to a Date parameter raises error 54.
#DECLARE($day : Variant) -> $text : Text

If ($day=Null) || ($day=!00-00-00!)
	$text:=""
Else
	$text:=String(Year of($day))+"年"+String(Month of($day))+"月"+String(Day of($day))+"日"
End if
