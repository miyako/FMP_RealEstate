// InvoiceExportPDF — renders one invoice as a 請求書 PDF with the classic
// printing engine (SET PRINT OPTION destination = PDF file + InvoicePrint
// form). 4D Write Pro (WP New) is deliberately NOT used: it crashes tool4d
// headless builds (SIGSEGV in WriteImportInternal — see FMP_SimpleCashRegister
// ExportDailyReportPDF), and the invoice must be testable headless.
#DECLARE($invoiceID : Integer; $path : Text) -> $ok : Boolean

var $e : cs.InvoicesEntity
var $settings : cs.SettingsEntity
var $lines : cs.InvoiceLinesSelection
var $l : cs.InvoiceLinesEntity
var $totals : Object
var $data : Object
var $body : Text

$e:=ds.Invoices.get($invoiceID)
If ($e=Null)
	return False
End if

$settings:=ds.Settings.all().first()
$totals:=InvoiceTotals($e)

$body:=TextPad("項目名"; 24; False)+TextPad("数量"; 6; True)+TextPad("税抜単価"; 12; True)+TextPad("税率"; 7; True)+TextPad("税抜金額"; 14; True)+Char(Carriage return)+Char(Line feed)
$lines:=ds.InvoiceLines.query("invoiceID = :1"; $invoiceID).orderBy("ID asc")
For each ($l; $lines)
	$body:=$body+TextPad(NzText($l.itemName); 24; False)+TextPad(String($l.qty); 6; True)+TextPad(FormatYen($l.unitPriceEx); 12; True)+TextPad(String($l.taxRate*100)+"%"; 7; True)+TextPad(FormatYen($l.amountEx); 14; True)+Char(Carriage return)+Char(Line feed)
End for each
$body:=$body+Char(Carriage return)+Char(Line feed)
$body:=$body+TextPad("税抜合計"; 40; False)+TextPad(FormatYen($totals.exTax); 23; True)+Char(Carriage return)+Char(Line feed)
$body:=$body+TextPad("消費税額（"+String($e.taxRate*100)+"%）"; 40; False)+TextPad(FormatYen($totals.tax); 23; True)+Char(Carriage return)+Char(Line feed)
$body:=$body+TextPad("税込合計"; 40; False)+TextPad(FormatYen($totals.incTax); 23; True)+Char(Carriage return)+Char(Line feed)
If (NzText($e.message)#"")
	$body:=$body+Char(Carriage return)+Char(Line feed)+NzText($e.message)+Char(Carriage return)+Char(Line feed)
End if

$data:=New object()
$data.sellerText:=NzText($settings.companyName)+Char(Carriage return)+Char(Line feed)+NzText($settings.zip)+" "+NzText($settings.address)+NzText($settings.streetNumber)+NzText($settings.building)+Char(Carriage return)+Char(Line feed)+"TEL "+NzText($settings.phone)+"　FAX "+NzText($settings.fax)+Char(Carriage return)+Char(Line feed)+"請求書登録番号 "+NzText($settings.invoiceRegNo)
$data.dateText:=FormatDateJP($e.createdDate)
$data.customerText:=NzText($e.invoiceCustomer.name)+" 御中"
$data.bankText:=NzText($settings.bankAccount)
$data.titleText:=NzText($e.title)
$data.bodyText:=$body
$data.footerText:="不動産管理（4D移植版）"

SET PRINT OPTION(Destination option; 3; $path)
OPEN PRINTING JOB
FORM LOAD("InvoicePrint"; $data)
PRINT FORM("InvoicePrint")
CLOSE PRINTING JOB

$ok:=Test path name($path)=Is a document
