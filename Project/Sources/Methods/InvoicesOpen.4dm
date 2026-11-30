// InvoicesOpen — opens the invoice screen and selects one invoice.
// Called by 請求書を作成 on the contract screen (4dstartup pattern: one
// non-modal child window per screen, reused by title).
#DECLARE($invoiceID : Integer)

var $data : Object
var $window; $left; $top; $right; $bottom : Integer
var $i : Integer

ARRAY LONGINT($windows; 0)
WINDOW LIST($windows)
For ($i; 1; Size of array($windows))
	$window:=$windows{$i}
	If (Window process($window)=Current process) && (Get window title($window)="請求書一覧")
		GET WINDOW RECT($left; $top; $right; $bottom; $window)
		SET WINDOW RECT($left; $top; $right; $bottom; $window)
		CALL FORM($window; Formula(InvoicesSelect(Form.selectedID)))
		return
	End if
End for

$data:=New object("selectedID"; $invoiceID)
$window:=Open form window("Invoices"; Plain form window; Horizontally centered; Vertically centered)
SET WINDOW TITLE("請求書一覧"; $window)
DIALOG("Invoices"; $data; *)
