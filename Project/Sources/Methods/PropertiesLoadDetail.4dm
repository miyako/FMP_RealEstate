// PropertiesLoadDetail — copies one property into the detail data source and
// loads the owner/tenant pickers.
#DECLARE($id : Variant)

var $e : cs.PropertiesEntity

If ($id#Null)
	$e:=ds.Properties.get($id)
End if

If ($e=Null)
	Form.d:=New object("ID"; Null; "customerID"; Null; "name"; ""; "zip"; ""; "address"; ""; "streetNumber"; ""; "building"; ""; "propertyForm"; ""; "note"; ""; "tenantName"; ""; "tenantZip"; ""; "tenantAddress"; ""; "tenantStreetNumber"; ""; "tenantBuilding"; ""; "tenantPhone"; ""; "tenantFax"; ""; "tenantMobile"; ""; "tenantNote"; ""; "isNew"; True)
Else
	Form.d:=New object("ID"; $e.ID; "customerID"; $e.customerID; "name"; NzText($e.name); "zip"; NzText($e.zip); "address"; NzText($e.address); "streetNumber"; NzText($e.streetNumber); "building"; NzText($e.building); "propertyForm"; NzText($e.propertyForm); "note"; NzText($e.note); "tenantName"; NzText($e.tenantName); "tenantZip"; NzText($e.tenantZip); "tenantAddress"; NzText($e.tenantAddress); "tenantStreetNumber"; NzText($e.tenantStreetNumber); "tenantBuilding"; NzText($e.tenantBuilding); "tenantPhone"; NzText($e.tenantPhone); "tenantFax"; NzText($e.tenantFax); "tenantMobile"; NzText($e.tenantMobile); "tenantNote"; NzText($e.tenantNote); "isNew"; False)
End if

PropertiesLoadCustomerDrop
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

Form.contractRows:=PropertiesContractRows($id)
PropertiesLoadOwnerDisplay(New object())
