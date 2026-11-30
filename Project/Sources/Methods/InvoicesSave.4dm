// InvoicesSave — writes the detail pane back into an entity; the pickers
// write the customer / property / contract FKs.
#DECLARE($params : Object)

var $e : cs.InvoicesEntity
var $status : Object
var $i : Integer
var $found : Boolean

If (Form.d=Null)
	return
End if

If (Form.d.isNew)
	$e:=ds.Invoices.new()
Else
	$e:=ds.Invoices.get(Form.d.ID)
	If ($e=Null)
		return
	End if
End if

If (Form.customerDrop.index>=0)
	$e.customerID:=Form.customerIDs[Form.customerDrop.index]
End if
If (Form.propertyDrop.index>=0)
	$e.propertyID:=Form.propertyIDs[Form.propertyDrop.index]
End if
If (Form.contractDrop.index>=0)
	$e.contractID:=Form.contractIDs[Form.contractDrop.index]
End if

$e.title:=Form.d.title
$e.createdDate:=Form.d.createdDate
$e.sentDate:=Form.d.sentDate
If (Form.d.taxRatePct#Null)
	$e.taxRate:=(Form.d.taxRatePct/100)
Else
	$e.taxRate:=Form.d.taxRate
End if
$e.note:=Form.d.note
$e.message:=Form.d.message

$status:=$e.save()
If ($status.success)
	Form.d.isNew:=False
	Form.d.ID:=$e.ID
	Form.d.taxRatePct:=($e.taxRate*100)
	InvoicesRefresh
	InvoicesLoadLineRows
	$i:=0
	$found:=False
	While (($i<Form.invoiceRows.length) && Not($found))
		If (Form.invoiceRows[$i].ID=$e.ID)
			Form.selectedRow:=Form.invoiceRows[$i]
			$found:=True
		End if
		$i:=$i+1
	End while
	InvoicesLoadDetail($e.ID)
End if
