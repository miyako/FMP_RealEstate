// SettingsSave — writes the form data source back into the settings row.
#DECLARE($params : Object)

var $e : cs.SettingsEntity
var $status : Object

If (Form.d=Null)
	return
End if

$e:=ds.Settings.get(Form.d.ID)
If ($e=Null)
	return
End if

$e.companyName:=Form.d.companyName
$e.zip:=Form.d.zip
$e.address:=Form.d.address
$e.streetNumber:=Form.d.streetNumber
$e.building:=Form.d.building
$e.phone:=Form.d.phone
$e.fax:=Form.d.fax
$e.website:=Form.d.website
$e.email:=Form.d.email
$e.invoiceRegNo:=Form.d.invoiceRegNo
If (Form.d.baseTaxRatePct#Null)
	$e.baseTaxRate:=(Form.d.baseTaxRatePct/100)
Else
	$e.baseTaxRate:=Form.d.baseTaxRate
End if
$e.bankAccount:=Form.d.bankAccount

$status:=$e.save()
If ($status.success)
	ALERT("設定を保存しました。")
End if
