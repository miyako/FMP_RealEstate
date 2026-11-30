// PropertiesDelete — drops the property shown in the detail pane.
#DECLARE($params : Object)

var $e : cs.PropertiesEntity
var $status : Object

If (Form.d=Null) || (Form.d.isNew) || (Form.d.ID=Null)
	return
End if

$e:=ds.Properties.get(Form.d.ID)
If ($e=Null)
	return
End if

CONFIRM("この物件を削除しますか？"; "削除"; "キャンセル")
If (OK=1)
	$status:=$e.drop()
	If ($status.success)
		PropertiesRefresh
		PropertiesLoadDetail(Null)
		If (Form.propertyRows.length>0)
			Form.selectedRow:=Form.propertyRows[0]
			PropertiesLoadDetail(Form.propertyRows[0].ID)
		End if
	End if
End if
