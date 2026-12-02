// Test_All — headless acceptance test.
// Run: tool4d --project=... --skip-onstartup --startup-method=Test_All
// Gates on the "PASS Test_All" stdout marker; the exit code proves nothing
// (a failed ASSERT still exits 0 on 21.2 LTS).
//
// The test WIPES and re-seeds the demo data first: the seed shifts every
// date by "Current date - 2023-10-09" at seed time, so assertions like
// "the draft invoice is dated today" only hold against a fresh seed —
// on a data file seeded yesterday they fail. Demo data only; never point
// this at a data file you care about.

var $settings : 4D.Entity
var $customers : 4D.EntitySelection
var $properties : 4D.EntitySelection
var $contracts : 4D.EntitySelection
var $invoices : 4D.EntitySelection
var $lines : 4D.EntitySelection
var $customer : 4D.Entity
var $property : 4D.Entity
var $contract : 4D.Entity
var $invoice : 4D.Entity
var $totals : Object
var $path : Text
var $ok : Boolean
var $status : Object

// ---- wipe and re-seed (fresh anchor shift) ----
// (entitySelection.drop() returns the selection, not a status object —
// no success attribute to check here, unlike entity.drop())
ds.InvoiceLines.all().drop()
ds.Invoices.all().drop()
ds.Contracts.all().drop()
ds.Properties.all().drop()
ds.Customers.all().drop()
ds.Settings.all().drop()
ASSERT(ds.Settings.all().length=0; "tables wiped")
SeedSampleData(New object())
$settings:=ds.Settings.all().first()
ASSERT($settings#Null; "settings seeded")
ASSERT($settings.companyName="株式会社データファーム"; "companyName verbatim")
ASSERT($settings.invoiceRegNo="T123456789"; "invoiceRegNo verbatim")
ASSERT($settings.baseTaxRate=0.1; "baseTaxRate")
ASSERT(Position("イオン銀行　本店"; $settings.bankAccount)>0; "bankAccount line 1 verbatim (ideographic space)")
ASSERT(Position("2023456"; $settings.bankAccount)>0; "bankAccount line 2 verbatim")

$customers:=ds.Customers.all()
ASSERT($customers.length=2; "2 customer records")
$customer:=$customers.query("name = :1"; "株式会社データファーム").first()
ASSERT($customer#Null; "customer 株式会社データファーム exists")
ASSERT($customer.zip="4190202"; "customer zip")
ASSERT($customer.phone="0545-32-7876"; "customer phone verbatim")
ASSERT($customer.note="備考入力欄になります。"; "customer note verbatim")

$properties:=ds.Properties.all()
ASSERT($properties.length=2; "2 property records")
$property:=$properties.query("name = :1"; "富士山駐車場").first()
ASSERT($property#Null; "property 富士山駐車場 exists")
ASSERT($property.propertyForm="駐車場契約"; "property form verbatim")
ASSERT($property.tenantName="富士山運送株式会社"; "tenant name verbatim")
ASSERT($property.tenantStreetNumber="59"; "tenant street number")
ASSERT($property.customer.name="株式会社データファーム"; "property → customer relation")

$contracts:=ds.Contracts.all()
ASSERT($contracts.length=2; "2 contract records")
$contract:=$contracts.query("name = :1"; "契約書テスト").first()
ASSERT($contract#Null; "contract 契約書テスト exists")
ASSERT($contract.rent=198000; "contract rent")
ASSERT($contract.feeRate=0.04; "contract fee rate")
ASSERT($contract.fee=7900; "contract fee verbatim (198000×0.04=7920 rounded down to 100)")
ASSERT($contract.property.name="富士山駐車場"; "contract → property relation")
ASSERT($contract.remainingDays<0; "contract 1 already expired (date-shifted)")
$contract:=$contracts.query("name = :1"; "富士山工房　2023").first()
ASSERT($contract#Null; "contract 富士山工房　2023 exists verbatim (ideographic space)")
ASSERT($contract.rent=250000; "contract 2 rent")
ASSERT($contract.fee=12500; "contract 2 fee verbatim")
ASSERT($contract.remainingDays>0; "contract 2 still live (date-shifted)")

$invoices:=ds.Invoices.all()
ASSERT($invoices.length=3; "3 invoice records")
$invoice:=$invoices.query("title = :1"; "富士山駐車場管理費用").first()
ASSERT($invoice#Null; "invoice 富士山駐車場管理費用 exists")
ASSERT($invoice.sentDate#Null; "invoice 1 was sent")
ASSERT($invoice.contract.name="契約書テスト"; "invoice → contract relation")
$invoice:=$invoices.query("createdDate = :1"; Current date).first()
ASSERT($invoice#Null; "draft invoice (dated today) exists")
ASSERT(NzText($invoice.title)=""; "draft invoice has no title (empty text round-trips as NULL)")
ASSERT($invoice.sentDate=Null; "draft invoice not sent")
ASSERT($invoice.createdDate=Current date; "draft invoice dated today (anchor shift)")

$lines:=ds.InvoiceLines.all()
ASSERT($lines.length=2; "2 invoice line records")
ASSERT($lines.query("itemName = :1"; "管理料").length=2; "both lines are 管理料")
ASSERT($lines[0].unitPriceEx=18000; "line unit price ex tax verbatim")
ASSERT($lines[0].taxPerUnit=1800; "line tax per unit verbatim")
ASSERT($lines[0].unitPriceInc=19800; "line unit price inc tax verbatim")

// ---- recomputed totals (the FileMaker unstored calculations) ----
$invoice:=$invoices.query("title = :1"; "富士山駐車場管理費用").first()
$totals:=InvoiceTotals($invoice)
ASSERT($totals.exTax=18000; "invoice 1 税抜合計 recomputed")
ASSERT($totals.tax=1800; "invoice 1 消費税額 recomputed")
ASSERT($totals.incTax=19800; "invoice 1 税込合計 recomputed")

// ---- helpers ----
ASSERT(FormatYen(198000)="¥198,000"; "yen format")
ASSERT(FormatDateJP(!2023-09-04!)="2023年9月4日"; "date format")
ASSERT(ContractsFeeOf(198000; 0.04)=7900; "fee rounds down to 100 yen")
ASSERT(ContractsFeeOf(250000; 0.05)=12500; "fee exact stays exact")
ASSERT(NzText(Null)=""; "NzText null")

// ---- invoice creation path: contract → 請求書を作成 ----
$contract:=$contracts.query("name = :1"; "契約書テスト").first()
$invoice:=ds.Invoices.new()
$invoice.customerID:=$contract.customerID
$invoice.propertyID:=$contract.propertyID
$invoice.contractID:=$contract.ID
$invoice.title:=NzText($contract.property.name)+"管理費用"
$invoice.createdDate:=Current date
$invoice.taxRate:=$settings.baseTaxRate
$status:=$invoice.save()
ASSERT($status.success; "created invoice saved")
$lines:=ds.InvoiceLines.query("invoiceID = :1"; $invoice.ID)
ASSERT($lines.length=0; "created invoice starts without lines")

// ---- PDF export (classic printing engine, headless-safe) ----
$path:=Folder(fk database folder).platformPath+"請求書_test.pdf"
$ok:=InvoiceExportPDF($invoice.ID; $path)
ASSERT($ok; "invoice PDF written")
ASSERT(Test path name($path)=Is a document; "invoice PDF exists")
DELETE DOCUMENT($path)

$status:=$invoice.drop()
ASSERT($status.success; "created invoice dropped")

$invoices:=ds.Invoices.all()
ASSERT($invoices.length=3; "back to 3 invoice records")

LOG EVENT(Into system standard outputs; "PASS Test_All")
QUIT 4D
