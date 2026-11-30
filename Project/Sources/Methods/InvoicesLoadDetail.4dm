// InvoicesLoadDetail — copies one invoice into the detail data source, loads
// the pickers and the line rows, and shows the recomputed totals.
#DECLARE($id : Variant)

var $e : cs.InvoicesEntity

If ($id#Null)
	$e:=ds.Invoices.get($id)
End if

If ($e=Null)
	Form.d:=New object("ID"; Null; "customerID"; Null; "propertyID"; Null; "contractID"; Null; "title"; ""; "createdDate"; Null; "sentDate"; Null; "taxRate"; Null; "taxRatePct"; Null; "note"; ""; "message"; ""; "isNew"; True)
Else
	Form.d:=New object("ID"; $e.ID; "customerID"; $e.customerID; "propertyID"; $e.propertyID; "contractID"; $e.contractID; "title"; NzText($e.title); "createdDate"; $e.createdDate; "sentDate"; $e.sentDate; "taxRate"; $e.taxRate; "taxRatePct"; ($e.taxRate*100); "note"; NzText($e.note); "message"; NzText($e.message); "isNew"; False)
End if

InvoicesLoadDrops
InvoicesLoadLineRows

If (Form.d.customerID#Null)
	var $i : Integer
	var $found : Boolean
	$i:=0
	$found:=False
	While (($i<Form.customerIDs.length) && Not($found))
		If (Form.customerIDs[$i]=Form.d.customerID)
			Form.customerDrop.index:=$i
			$found:=True
		End if
		$i:=$i+1
	End while
Else
	Form.customerDrop.index:=-1
End if

If (Form.d.propertyID#Null)
	$i:=0
	$found:=False
	While (($i<Form.propertyIDs.length) && Not($found))
		If (Form.propertyIDs[$i]=Form.d.propertyID)
			Form.propertyDrop.index:=$i
			$found:=True
		End if
		$i:=$i+1
	End while
Else
	Form.propertyDrop.index:=-1
End if

If (Form.d.contractID#Null)
	$i:=0
	$found:=False
	While (($i<Form.contractIDs.length) && Not($found))
		If (Form.contractIDs[$i]=Form.d.contractID)
			Form.contractDrop.index:=$i
			$found:=True
		End if
		$i:=$i+1
	End while
Else
	Form.contractDrop.index:=-1
End if
