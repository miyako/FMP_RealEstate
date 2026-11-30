// InvoicesRefresh — reloads the list rows, keeping the current filter text.
#DECLARE($params : Object)

Form.invoiceRows:=InvoicesListRows(NzText(Form.search))
