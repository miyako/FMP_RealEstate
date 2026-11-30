// InvoicesLoadLineRows — the 請求書_項目 rows of the invoice shown in the
// detail pane, plus the recomputed totals display.
#DECLARE($params : Object)

var $id : Variant
var $e : cs.InvoicesEntity
var $lines : cs.InvoiceLinesSelection
var $l : cs.InvoiceLinesEntity
var $totals : Object

$id:=Null
If (Form.d#Null)
	$id:=Form.d.ID
End if

Form.lineRows:=New collection()
Form.totalExTax:=""
Form.totalTax:=""
Form.totalIncTax:=""

If ($id#Null)
	$e:=ds.Invoices.get($id)
	If ($e#Null)
		$lines:=ds.InvoiceLines.query("invoiceID = :1"; $id).orderBy("ID asc")
		For each ($l; $lines)
			Form.lineRows.push(New object("ID"; $l.ID; "itemName"; NzText($l.itemName); "qty"; String($l.qty); "unitPriceEx"; FormatYen($l.unitPriceEx); "amountEx"; FormatYen($l.amountEx)))
		End for each
		$totals:=InvoiceTotals($e)
		Form.totalExTax:=FormatYen($totals.exTax)
		Form.totalTax:=FormatYen($totals.tax)
		Form.totalIncTax:=FormatYen($totals.incTax)
	End if
End if
