// 契約一覧 form method — list-detail screen.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.contractRows:=ContractsListRows("")
	Form.selectedRow:=Null
	ContractsLoadDetail(Null)
	If (Form.contractRows.length>0)
		Form.selectedRow:=Form.contractRows[0]
		ContractsLoadDetail(Form.contractRows[0].ID)
	End if
End if
