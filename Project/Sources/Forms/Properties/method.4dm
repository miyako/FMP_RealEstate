// 物件一覧 form method — list-detail screen with five detail tabs.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.propertyRows:=PropertiesListRows("")
	Form.selectedRow:=Null
	Form.owner:=New object("name"; ""; "zip"; ""; "address"; ""; "streetNumber"; ""; "building"; ""; "phone"; ""; "fax"; ""; "mobile"; ""; "email"; "")
	PropertiesLoadDetail(Null)
	If (Form.propertyRows.length>0)
		Form.selectedRow:=Form.propertyRows[0]
		PropertiesLoadDetail(Form.propertyRows[0].ID)
	End if
End if
