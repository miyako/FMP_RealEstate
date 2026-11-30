// NzText — Null-safe Text coercion. Assigning a Null Form property straight
// into a Text attribute would store the string "null".

#DECLARE($v : Variant) -> $t : Text

If ($v=Null)
	$t:=""
Else
	$t:=String($v)
End if
