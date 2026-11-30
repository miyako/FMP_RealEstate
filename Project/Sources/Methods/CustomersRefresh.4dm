// CustomersRefresh — reloads the list rows, keeping the current filter text.
#DECLARE($params : Object)

Form.customerRows:=CustomersListRows(NzText(Form.search))
