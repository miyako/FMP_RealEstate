// CustomersLoadDetail — copies one customer into the detail data source.
#DECLARE($id : Variant)

var $e : cs.CustomersEntity

If ($id#Null)
	$e:=ds.Customers.get($id)
End if

If ($e=Null)
	Form.d:=New object("ID"; Null; "name"; ""; "zip"; ""; "address"; ""; "streetNumber"; ""; "building"; ""; "phone"; ""; "fax"; ""; "mobile"; ""; "email"; ""; "note"; ""; "isNew"; False)
Else
	Form.d:=New object("ID"; $e.ID; "name"; NzText($e.name); "zip"; NzText($e.zip); "address"; NzText($e.address); "streetNumber"; NzText($e.streetNumber); "building"; NzText($e.building); "phone"; NzText($e.phone); "fax"; NzText($e.fax); "mobile"; NzText($e.mobile); "email"; NzText($e.email); "note"; NzText($e.note); "isNew"; False)
End if
