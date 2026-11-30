// InvoicesListRows — rows for the invoice list box; optional live filter on
// title, customer name and property name.
#DECLARE($search : Text) -> $rows : Collection

var $sel : cs.InvoicesSelection
var $e : cs.InvoicesEntity

If ($search="")
	$sel:=ds.Invoices.all()
Else
	$sel:=ds.Invoices.query("title = :1 || invoiceCustomer.name = :1 || invoiceProperty.name = :1"; "@"+$search+"@")
End if
$sel:=$sel.orderBy("createdDate desc, ID desc")

$rows:=New collection()
For each ($e; $sel)
	$rows.push(New object("ID"; $e.ID; "title"; NzText($e.title); "customerName"; NzText($e.invoiceCustomer.name); "createdDate"; FormatDateShort($e.createdDate); "sentDate"; FormatDateShort($e.sentDate); "totalIncTax"; FormatYen(InvoiceTotals($e).incTax)))
End for each
