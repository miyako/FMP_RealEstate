// InvoiceLinesAdd — adds one blank 管理料 line to the invoice shown in the
// detail pane (the FileMaker 新規作成 flow on the invoice's item portal).
#DECLARE($params : Object)

var $line : cs.InvoiceLinesEntity
var $settings : cs.SettingsEntity

If (Form.d=Null) || (Form.d.isNew) || (Form.d.ID=Null)
	return
End if

$settings:=ds.Settings.all().first()

$line:=ds.InvoiceLines.new()
$line.invoiceID:=Form.d.ID
$line.itemName:=""
$line.qty:=1
If ($settings#Null)
	$line.taxRate:=$settings.baseTaxRate
End if
InvoiceRecalcLine($line)
$line.save()

InvoicesLoadLineRows
