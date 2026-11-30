// CustomersDelete — drops the customer shown in the detail pane.
#DECLARE($params : Object)

var $e : cs.CustomersEntity
var $status : Object

If (Form.d=Null) || (Form.d.isNew) || (Form.d.ID=Null)
	return
End if

$e:=ds.Customers.get(Form.d.ID)
If ($e=Null)
	return
End if

CONFIRM("この顧客を削除しますか？"; "削除"; "キャンセル")
If (OK=1)
	$status:=$e.drop()
	If ($status.success)
		CustomersRefresh
		CustomersLoadDetail(Null)
		If (Form.customerRows.length>0)
			Form.selectedRow:=Form.customerRows[0]
			CustomersLoadDetail(Form.customerRows[0].ID)
		End if
	End if
End if
