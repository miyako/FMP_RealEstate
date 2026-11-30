// ContractsLoadDetail — copies one contract into the detail data source and
// loads the property picker.
#DECLARE($id : Variant)

var $e : cs.ContractsEntity

If ($id#Null)
	$e:=ds.Contracts.get($id)
End if

If ($e=Null)
	Form.d:=New object("ID"; Null; "propertyID"; Null; "customerID"; Null; "name"; ""; "startDate"; Null; "endDate"; Null; "rent"; Null; "feeRate"; Null; "feeRatePct"; Null; "fee"; Null; "remainingDays"; Null; "lastInvoicedDate"; Null; "note"; ""; "isNew"; True)
Else
	Form.d:=New object("ID"; $e.ID; "propertyID"; $e.propertyID; "customerID"; $e.customerID; "name"; NzText($e.name); "startDate"; $e.startDate; "endDate"; $e.endDate; "rent"; $e.rent; "feeRate"; $e.feeRate; "feeRatePct"; ($e.feeRate*100); "fee"; $e.fee; "remainingDays"; $e.remainingDays; "lastInvoicedDate"; $e.lastInvoicedDate; "note"; NzText($e.note); "isNew"; False)
End if

ContractsLoadPropertyDrop
If (Form.d.propertyID#Null)
	var $i : Integer
	var $found : Boolean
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
