// TextPad — pads text to a display width (right-aligns when requested) for
// the monospace invoice body.
#DECLARE($text : Text; $width : Integer; $rightAlign : Boolean) -> $padded : Text

$padded:=NzText($text)
If (Length($padded)>$width)
	$padded:=Substring($padded; 1; $width)
End if
If ($rightAlign)
	While (Length($padded)<$width)
		$padded:=" "+$padded
	End while
Else
	While (Length($padded)<$width)
		$padded:=$padded+" "
	End while
End if
