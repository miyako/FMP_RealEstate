// 顧客一覧 form method — list-detail screen.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.customerRows:=CustomersListRows("")
	Form.selectedRow:=Null
	CustomersLoadDetail(Null)
	If (Form.customerRows.length>0)
		Form.selectedRow:=Form.customerRows[0]
		CustomersLoadDetail(Form.customerRows[0].ID)
	End if
End if
