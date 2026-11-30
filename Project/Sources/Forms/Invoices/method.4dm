// 請求書一覧 form method — list-detail screen with line items.

If (FORM Event.code=On Load)
	SeedIfNeeded
	Form.search:=""
	Form.invoiceRows:=InvoicesListRows("")
	Form.selectedRow:=Null
	Form.lineRows:=New collection()
	Form.selectedLine:=Null
	Form.totalExTax:=""
	Form.totalTax:=""
	Form.totalIncTax:=""
	InvoicesLoadDetail(Null)
	If (Form.invoiceRows.length>0)
		Form.selectedRow:=Form.invoiceRows[0]
		InvoicesLoadDetail(Form.invoiceRows[0].ID)
	End if
	If (Form.selectedID#Null)
		// opened by 請求書を作成 with a target invoice
		InvoicesSelect(Form.selectedID)
	End if
End if
