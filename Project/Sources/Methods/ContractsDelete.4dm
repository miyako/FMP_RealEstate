// ContractsDelete — drops the contract shown in the detail pane.
#DECLARE($params : Object)

var $e : cs.ContractsEntity
var $status : Object

If (Form.d=Null) || (Form.d.isNew) || (Form.d.ID=Null)
	return
End if

$e:=ds.Contracts.get(Form.d.ID)
If ($e=Null)
	return
End if

CONFIRM("この契約を削除しますか？"; "削除"; "キャンセル")
If (OK=1)
	$status:=$e.drop()
	If ($status.success)
		ContractsRefresh
		ContractsLoadDetail(Null)
		If (Form.contractRows.length>0)
			Form.selectedRow:=Form.contractRows[0]
			ContractsLoadDetail(Form.contractRows[0].ID)
		End if
	End if
End if
