// PropertiesLoadCustomerDrop — fills the owner picker (object-based dropdown).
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
