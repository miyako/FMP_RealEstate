If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		CustomersLoadDetail(Form.selectedRow.ID)
	End if
End if
