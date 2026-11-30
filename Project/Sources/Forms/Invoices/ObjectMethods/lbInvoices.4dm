If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		InvoicesLoadDetail(Form.selectedRow.ID)
	End if
End if
