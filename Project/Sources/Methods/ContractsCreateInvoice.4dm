// ContractsCreateInvoice — creates a new draft invoice for the contract shown
// in the detail pane: one 管理料 line priced at the contract's 手数料, taxed at
// the settings' 基本税率. Updates 最終請求日. Opens the invoice screen.
// (The original sample's seeded 管理料 18000 line was entered by hand; see README.)
#DECLARE($params : Object)

var $contract : cs.ContractsEntity
var $settings : cs.SettingsEntity
var $invoice : cs.InvoicesEntity
var $line : cs.InvoiceLinesEntity

If (Form.d=Null) || (Form.d.isNew) || (Form.d.ID=Null)
	return
End if

$contract:=ds.Contracts.get(Form.d.ID)
If ($contract=Null)
	return
End if

$settings:=ds.Settings.all().first()
If ($settings=Null)
	return
End if

$invoice:=ds.Invoices.new()
$invoice.customerID:=$contract.customerID
$invoice.propertyID:=$contract.propertyID
$invoice.contractID:=$contract.ID
$invoice.title:=NzText($contract.property.name)+"管理費用"
$invoice.createdDate:=Current date
$invoice.taxRate:=$settings.baseTaxRate
$invoice.save()

$line:=ds.InvoiceLines.new()
$line.invoiceID:=$invoice.ID
$line.itemName:="管理料"
$line.qty:=1
$line.unitPriceEx:=$contract.fee
$line.taxRate:=$settings.baseTaxRate
InvoiceRecalcLine($line)
$line.save()

$contract.lastInvoicedDate:=Current date
$contract.save()

InvoicesOpen($invoice.ID)
