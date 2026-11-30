// CustomersSave — writes the detail pane back into an entity.
#DECLARE($params : Object)

var $e : cs.CustomersEntity
var $status : Object
var $i : Integer
var $found : Boolean

If (Form.d=Null)
	return
End if

If (Form.d.isNew)
	$e:=ds.Customers.new()
Else
	$e:=ds.Customers.get(Form.d.ID)
	If ($e=Null)
		return
	End if
End if

$e.name:=Form.d.name
$e.zip:=Form.d.zip
$e.address:=Form.d.address
$e.streetNumber:=Form.d.streetNumber
$e.building:=Form.d.building
$e.phone:=Form.d.phone
$e.fax:=Form.d.fax
$e.mobile:=Form.d.mobile
$e.email:=Form.d.email
$e.note:=Form.d.note

$status:=$e.save()
If ($status.success)
	Form.d.isNew:=False
	Form.d.ID:=$e.ID
	CustomersRefresh
	// reselect the saved row
	$i:=0
	$found:=False
	While (($i<Form.customerRows.length) && Not($found))
		If (Form.customerRows[$i].ID=$e.ID)
			Form.selectedRow:=Form.customerRows[$i]
			$found:=True
		End if
		$i:=$i+1
	End while
	CustomersLoadDetail($e.ID)
End if
