// InvoicesSelect — selects one invoice in the open invoice screen.
#DECLARE($invoiceID : Variant)

var $i : Integer
var $found : Boolean

$i:=0
$found:=False
While (($i<Form.invoiceRows.length) && Not($found))
	If (Form.invoiceRows[$i].ID=$invoiceID)
		Form.selectedRow:=Form.invoiceRows[$i]
		InvoicesLoadDetail($invoiceID)
		$found:=True
	End if
	$i:=$i+1
End while
