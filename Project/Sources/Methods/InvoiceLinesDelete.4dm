// InvoiceLinesDelete — drops the line selected in the 請求書_項目 list box.
#DECLARE($params : Object)

var $line : cs.InvoiceLinesEntity

If (Form.selectedLine=Null)
	return
End if

$line:=ds.InvoiceLines.get(Form.selectedLine.ID)
If ($line=Null)
	return
End if

CONFIRM("この項目を削除しますか？"; "削除"; "キャンセル")
If (OK=1)
	$line.drop()
	Form.selectedLine:=Null
	InvoicesLoadLineRows
End if
