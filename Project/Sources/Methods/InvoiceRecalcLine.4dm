// InvoiceRecalcLine — recomputes the per-line tax columns of one 請求書_項目:
// 消費税_商品単価あたり = round(税抜単価 × 消費税率),
// 税込単価 = 税抜単価 + 消費税_商品単価あたり,
// 税抜金額 = 税抜単価 × 数量, 税込金額 = 税込単価 × 数量.
#DECLARE($line : cs.InvoiceLinesEntity)

If ($line=Null)
	return
End if

If ($line.taxRate=Null)
	$line.taxRate:=0
End if
If ($line.unitPriceEx=Null)
	$line.unitPriceEx:=0
End if
If ($line.qty=Null)
	$line.qty:=0
End if

$line.taxPerUnit:=Round($line.unitPriceEx*$line.taxRate; 0)
$line.unitPriceInc:=$line.unitPriceEx+$line.taxPerUnit
$line.amountEx:=$line.unitPriceEx*$line.qty
$line.amountInc:=$line.unitPriceInc*$line.qty
