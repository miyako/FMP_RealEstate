If (FORM Event.code=On Selection Change)
	If (Form.selectedRow#Null)
		PropertiesLoadDetail(Form.selectedRow.ID)
	End if
End if
