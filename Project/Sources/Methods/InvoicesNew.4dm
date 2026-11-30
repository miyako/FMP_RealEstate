// InvoicesNew — clears the detail pane for a new invoice (draft, dated today,
// taxed at the settings' 基本税率 like the FileMaker 新規作成 flow).
#DECLARE($params : Object)

var $settings : cs.SettingsEntity

$settings:=ds.Settings.all().first()

Form.selectedRow:=Null
InvoicesLoadDetail(Null)
If ($settings#Null)
	Form.d.taxRate:=$settings.baseTaxRate
End if
Form.d.createdDate:=Current date
