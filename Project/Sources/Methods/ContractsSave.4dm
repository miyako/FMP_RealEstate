// ContractsSave — writes the detail pane back into an entity.
// 手数料 is recomputed from 賃料 × 手数料率 (rounded down to 100 yen) on save;
// the seeded rows keep the values dumped from the original file.
#DECLARE($params : Object)

var $e : cs.ContractsEntity
var $status : Object
var $i : Integer
var $found : Boolean

If (Form.d=Null)
	return
End if

If (Form.d.isNew)
	$e:=ds.Contracts.new()
Else
	$e:=ds.Contracts.get(Form.d.ID)
	If ($e=Null)
		return
	End if
End if

// the property picker writes the FK and derives the owner
If (Form.propertyDrop.index>=0)
	$e.propertyID:=Form.propertyIDs[Form.propertyDrop.index]
	$e.customerID:=ds.Properties.get($e.propertyID).customerID
End if

$e.name:=Form.d.name
$e.startDate:=Form.d.startDate
$e.endDate:=Form.d.endDate
$e.rent:=Form.d.rent
If (Form.d.feeRatePct#Null)
	$e.feeRate:=(Form.d.feeRatePct/100)
Else
	$e.feeRate:=Form.d.feeRate
End if
If ($e.rent#Null) && ($e.feeRate#Null)
	$e.fee:=ContractsFeeOf($e.rent; $e.feeRate)
	Form.d.fee:=$e.fee
End if
$e.note:=Form.d.note

$status:=$e.save()
If ($status.success)
	Form.d.isNew:=False
	Form.d.ID:=$e.ID
	Form.d.feeRatePct:=($e.feeRate*100)
	Form.d.fee:=$e.fee
	Form.d.remainingDays:=$e.remainingDays
	ContractsRefresh
	$i:=0
	$found:=False
	While (($i<Form.contractRows.length) && Not($found))
		If (Form.contractRows[$i].ID=$e.ID)
			Form.selectedRow:=Form.contractRows[$i]
			$found:=True
		End if
		$i:=$i+1
	End while
	ContractsLoadDetail($e.ID)
End if
