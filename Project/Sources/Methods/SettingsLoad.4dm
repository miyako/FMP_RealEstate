// SettingsLoad — copies the settings row into the form data source.
#DECLARE($params : Object)

var $e : cs.SettingsEntity

$e:=ds.Settings.all().first()

If ($e=Null)
	Form.d:=New object("ID"; Null; "companyName"; ""; "zip"; ""; "address"; ""; "streetNumber"; ""; "building"; ""; "phone"; ""; "fax"; ""; "website"; ""; "email"; ""; "invoiceRegNo"; ""; "baseTaxRate"; Null; "baseTaxRatePct"; Null; "bankAccount"; "")
Else
	Form.d:=New object("ID"; $e.ID; "companyName"; NzText($e.companyName); "zip"; NzText($e.zip); "address"; NzText($e.address); "streetNumber"; NzText($e.streetNumber); "building"; NzText($e.building); "phone"; NzText($e.phone); "fax"; NzText($e.fax); "website"; NzText($e.website); "email"; NzText($e.email); "invoiceRegNo"; NzText($e.invoiceRegNo); "baseTaxRate"; $e.baseTaxRate; "baseTaxRatePct"; ($e.baseTaxRate*100); "bankAccount"; NzText($e.bankAccount))
End if
