// ContractsRefresh — reloads the list rows, keeping the current filter text.
#DECLARE($params : Object)

Form.contractRows:=ContractsListRows(NzText(Form.search))
