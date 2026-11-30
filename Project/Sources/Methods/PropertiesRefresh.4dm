// PropertiesRefresh — reloads the list rows, keeping the current filter text.
#DECLARE($params : Object)

Form.propertyRows:=PropertiesListRows(NzText(Form.search))
