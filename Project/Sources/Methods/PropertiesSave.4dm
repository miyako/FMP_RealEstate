// PropertiesSave — writes the detail pane back into an entity.
#DECLARE($params : Object)

var $e : cs.PropertiesEntity
var $status : Object
var $i : Integer
var $found : Boolean

If (Form.d=Null)
	return
End if

If (Form.d.isNew)
	$e:=ds.Properties.new()
Else
	$e:=ds.Properties.get(Form.d.ID)
	If ($e=Null)
		return
	End if
End if

// the owner picker writes the FK
If (Form.customerDrop.index>=0)
	$e.customerID:=Form.customerIDs[Form.customerDrop.index]
End if

$e.name:=Form.d.name
$e.zip:=Form.d.zip
$e.address:=Form.d.address
$e.streetNumber:=Form.d.streetNumber
$e.building:=Form.d.building
$e.propertyForm:=Form.d.propertyForm
$e.note:=Form.d.note
$e.tenantName:=Form.d.tenantName
$e.tenantZip:=Form.d.tenantZip
$e.tenantAddress:=Form.d.tenantAddress
$e.tenantStreetNumber:=Form.d.tenantStreetNumber
$e.tenantBuilding:=Form.d.tenantBuilding
$e.tenantPhone:=Form.d.tenantPhone
$e.tenantFax:=Form.d.tenantFax
$e.tenantMobile:=Form.d.tenantMobile
$e.tenantNote:=Form.d.tenantNote

$status:=$e.save()
If ($status.success)
	Form.d.isNew:=False
	Form.d.ID:=$e.ID
	PropertiesRefresh
	$i:=0
	$found:=False
	While (($i<Form.propertyRows.length) && Not($found))
		If (Form.propertyRows[$i].ID=$e.ID)
			Form.selectedRow:=Form.propertyRows[$i]
			$found:=True
		End if
		$i:=$i+1
	End while
	PropertiesLoadDetail($e.ID)
End if
