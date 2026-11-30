//%attributes = {"invisible":true}
// OpenAppWindow — opens a project form in its own non-blocking window, or
// brings an already open window of the same title to the front instead of
// opening a duplicate (4dstartup pattern).
#DECLARE($formName : Text; $title : Text)

var $window; $left; $top; $right; $bottom : Integer
var $i : Integer

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)=$title)
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		return
	End if
End for

$window:=Open form window($formName; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG($formName; *)
