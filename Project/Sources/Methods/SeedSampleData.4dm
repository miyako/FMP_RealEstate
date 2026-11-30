// SeedSampleData — creates the sample records from Resources/seed.json.
// Source of truth: fm/不動産管理.fmp12 dumped with tools/4dfmp12/fmp2json
// (fmp.json in the repository root). Text is preserved verbatim, including
// the U+3000 ideographic spaces in 契約名 "富士山工房　2023" and 振込先
// "イオン銀行　本店". Dates are shifted by SeedAnchorOffset so the demo is
// live on first launch (the draft invoice opens on "today").
//
// Data note: the dump's third invoice (Id 29) references a contract UUID
// that does not exist in 契約 (an orphan left in the original sample). The
// port repairs it to the contract of the same property (富士山駐車場), which
// is the behaviour the original screen showed; see README.

#DECLARE($params : Object)

var $seed : Object
$seed:=JSON Parse(File("/RESOURCES/seed.json").getText())

var $offset : Integer
$offset:=SeedAnchorOffset

var $i : Integer
var $eS : cs.SettingsEntity
var $eC : cs.CustomersEntity
var $eP : cs.PropertiesEntity
var $eK : cs.ContractsEntity
var $eI : cs.InvoicesEntity
var $eL : cs.InvoiceLinesEntity
var $customerIDs; $propertyIDs; $contractIDs; $invoiceIDs : Collection
$customerIDs:=New collection()
$propertyIDs:=New collection()
$contractIDs:=New collection()
$invoiceIDs:=New collection()

// 設定 (one row)
$eS:=ds.Settings.new()
$eS.companyName:=$seed.settings.companyName
$eS.zip:=$seed.settings.zip
$eS.address:=$seed.settings.address
$eS.streetNumber:=$seed.settings.streetNumber
$eS.building:=$seed.settings.building
$eS.phone:=$seed.settings.phone
$eS.fax:=$seed.settings.fax
$eS.website:=$seed.settings.website
$eS.email:=$seed.settings.email
$eS.invoiceRegNo:=$seed.settings.invoiceRegNo
$eS.baseTaxRate:=$seed.settings.baseTaxRate
$eS.bankAccount:=$seed.settings.bankAccount
$eS.save()

// 顧客
For ($i; 0; $seed.customers.length-1)
	$eC:=ds.Customers.new()
	$eC.name:=$seed.customers[$i].name
	$eC.zip:=$seed.customers[$i].zip
	$eC.address:=$seed.customers[$i].address
	$eC.streetNumber:=$seed.customers[$i].streetNumber
	$eC.building:=$seed.customers[$i].building
	$eC.phone:=$seed.customers[$i].phone
	$eC.fax:=$seed.customers[$i].fax
	$eC.mobile:=$seed.customers[$i].mobile
	$eC.email:=$seed.customers[$i].email
	$eC.note:=$seed.customers[$i].note
	$eC.save()
	$customerIDs.push($eC.ID)
End for

// 物件
For ($i; 0; $seed.properties.length-1)
	$eP:=ds.Properties.new()
	$eP.customerID:=$customerIDs[$seed.properties[$i].customerRef]
	$eP.name:=$seed.properties[$i].name
	$eP.zip:=$seed.properties[$i].zip
	$eP.address:=$seed.properties[$i].address
	$eP.streetNumber:=$seed.properties[$i].streetNumber
	$eP.building:=$seed.properties[$i].building
	$eP.propertyForm:=$seed.properties[$i].propertyForm
	$eP.note:=$seed.properties[$i].note
	$eP.tenantName:=$seed.properties[$i].tenantName
	$eP.tenantZip:=$seed.properties[$i].tenantZip
	$eP.tenantAddress:=$seed.properties[$i].tenantAddress
	$eP.tenantStreetNumber:=$seed.properties[$i].tenantStreetNumber
	$eP.tenantBuilding:=$seed.properties[$i].tenantBuilding
	$eP.tenantPhone:=$seed.properties[$i].tenantPhone
	$eP.tenantFax:=$seed.properties[$i].tenantFax
	$eP.tenantMobile:=$seed.properties[$i].tenantMobile
	$eP.tenantNote:=$seed.properties[$i].tenantNote
	$eP.save()
	$propertyIDs.push($eP.ID)
End for

// 契約
For ($i; 0; $seed.contracts.length-1)
	$eK:=ds.Contracts.new()
	$eK.propertyID:=$propertyIDs[$seed.contracts[$i].propertyRef]
	$eK.customerID:=ds.Properties.get($propertyIDs[$seed.contracts[$i].propertyRef]).customerID
	$eK.name:=$seed.contracts[$i].name
	$eK.startDate:=(Date($seed.contracts[$i].startDate))+$offset
	$eK.endDate:=(Date($seed.contracts[$i].endDate))+$offset
	$eK.rent:=$seed.contracts[$i].rent
	$eK.feeRate:=$seed.contracts[$i].feeRate
	$eK.fee:=$seed.contracts[$i].fee
	$eK.note:=$seed.contracts[$i].note
	$eK.save()
	$contractIDs.push($eK.ID)
End for

// 請求書
For ($i; 0; $seed.invoices.length-1)
	$eI:=ds.Invoices.new()
	$eI.customerID:=$customerIDs[$seed.invoices[$i].customerRef]
	$eI.propertyID:=$propertyIDs[$seed.invoices[$i].propertyRef]
	$eI.contractID:=$contractIDs[$seed.invoices[$i].contractRef]
	$eI.title:=$seed.invoices[$i].title
	$eI.createdDate:=(Date($seed.invoices[$i].createdDate))+$offset
	If ($seed.invoices[$i].sentDate#Null)
		$eI.sentDate:=(Date($seed.invoices[$i].sentDate))+$offset
	End if
	$eI.taxRate:=$seed.invoices[$i].taxRate
	$eI.note:=$seed.invoices[$i].note
	$eI.message:=$seed.invoices[$i].message
	$eI.save()
	$invoiceIDs.push($eI.ID)
End for

// 請求書_項目
For ($i; 0; $seed.invoiceLines.length-1)
	$eL:=ds.InvoiceLines.new()
	$eL.invoiceID:=$invoiceIDs[$seed.invoiceLines[$i].invoiceRef]
	$eL.itemName:=$seed.invoiceLines[$i].itemName
	$eL.qty:=$seed.invoiceLines[$i].qty
	$eL.unitPriceEx:=$seed.invoiceLines[$i].unitPriceEx
	$eL.taxRate:=$seed.invoiceLines[$i].taxRate
	$eL.taxPerUnit:=$seed.invoiceLines[$i].taxPerUnit
	$eL.unitPriceInc:=$seed.invoiceLines[$i].unitPriceInc
	$eL.amountEx:=$seed.invoiceLines[$i].amountEx
	$eL.amountInc:=$seed.invoiceLines[$i].amountInc
	$eL.save()
End for
