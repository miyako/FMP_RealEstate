// PropertiesLoadOwnerDisplay — copies the owner picked in 所有者情報 into the
// read-only display fields (owner editing happens on the 顧客 screen).
#DECLARE($params : Object)

var $e : cs.CustomersEntity

Form.owner:=New object("name"; ""; "zip"; ""; "address"; ""; "streetNumber"; ""; "building"; ""; "phone"; ""; "fax"; ""; "mobile"; ""; "email"; "")

If (Form.customerDrop#Null) && (Form.customerDrop.index>=0) && (Form.customerDrop.index<Form.customerIDs.length)
	$e:=ds.Customers.get(Form.customerIDs[Form.customerDrop.index])
	If ($e#Null)
		Form.owner:=New object("name"; NzText($e.name); "zip"; NzText($e.zip); "address"; NzText($e.address); "streetNumber"; NzText($e.streetNumber); "building"; NzText($e.building); "phone"; NzText($e.phone); "fax"; NzText($e.fax); "mobile"; NzText($e.mobile); "email"; NzText($e.email))
	End if
End if
