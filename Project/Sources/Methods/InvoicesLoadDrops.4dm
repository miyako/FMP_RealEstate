// InvoicesLoadDrops — fills the customer / property / contract pickers of the
// invoice screen (object-based dropdowns).
#DECLARE($params : Object)

var $sel : cs.CustomersSelection
var $e : cs.CustomersEntity

Form.customerDrop:=New object
Form.customerDrop.values:=New collection()
Form.customerIDs:=New collection()
$sel:=ds.Customers.all().orderBy("ID asc")
For each ($e; $sel)
	Form.customerDrop.values.push(NzText($e.name))
	Form.customerIDs.push($e.ID)
End for each
Form.customerDrop.index:=-1

Form.propertyDrop:=New object
Form.propertyDrop.values:=New collection()
Form.propertyIDs:=New collection()
var $psel : cs.PropertiesSelection
var $p : cs.PropertiesEntity
$psel:=ds.Properties.all().orderBy("ID asc")
For each ($p; $psel)
	Form.propertyDrop.values.push(NzText($p.name))
	Form.propertyIDs.push($p.ID)
End for each
Form.propertyDrop.index:=-1

Form.contractDrop:=New object
Form.contractDrop.values:=New collection()
Form.contractIDs:=New collection()
var $csel : cs.ContractsSelection
var $c : cs.ContractsEntity
$csel:=ds.Contracts.all().orderBy("ID asc")
For each ($c; $csel)
	Form.contractDrop.values.push(NzText($c.name))
	Form.contractIDs.push($c.ID)
End for each
Form.contractDrop.index:=-1
