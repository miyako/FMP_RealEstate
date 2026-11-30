// InvoiceTotals — recomputes the FileMaker unstored calculations
// 税抜合計 / 消費税額 / 税込合計 from the invoice's 請求書_項目 lines.
// (fmp2json drops unstored calculations per record; the port recomputes them —
// see the 4dfmp12 skill.)
#DECLARE($invoice : cs.InvoicesEntity) -> $totals : Object

var $exTax; $incTax : Integer

$exTax:=0
$incTax:=0

If ($invoice#Null)
	If ($invoice.lines.length>0)
		$exTax:=Int($invoice.lines.sum("amountEx"))
		$incTax:=Int($invoice.lines.sum("amountInc"))
	End if
End if

$totals:=New object("exTax"; $exTax; "tax"; $incTax-$exTax; "incTax"; $incTax)
