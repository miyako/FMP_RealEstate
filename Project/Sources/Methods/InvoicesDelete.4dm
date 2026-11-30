// InvoicesDelete — drops the invoice shown in the detail pane and its lines.
#DECLARE($params : Object)

var $e : cs.InvoicesEntity
var $status : Object

If (Form.d=Null) || (Form.d.isNew) || (Form.d.ID=Null)
	return
End if

$e:=ds.Invoices.get(Form.d.ID)
If ($e=Null)
	return
End if

CONFIRM("この請求書を削除しますか？"; "削除"; "キャンセル")
If (OK=1)
	$e.lines.forEach(Formula(This.drop()))
	$status:=$e.drop()
	If ($status.success)
		InvoicesRefresh
		InvoicesLoadDetail(Null)
		If (Form.invoiceRows.length>0)
			Form.selectedRow:=Form.invoiceRows[0]
			InvoicesLoadDetail(Form.invoiceRows[0].ID)
		End if
	End if
End if
