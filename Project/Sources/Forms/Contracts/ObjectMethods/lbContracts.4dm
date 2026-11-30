If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		ContractsLoadDetail(Form.selectedRow.ID)
	End if
End if
